#!/usr/bin/env bash
# =============================================================================
# Script: setup.sh
#
# Purpose:
#   Turns a repository created from the Blueprint.Common template into a
#   ready-to-use project in one go. Removes itself when finished.
#
# Steps:
#   - Replaces the template name, repository URL, and description
#   - Updates the copyright year in LICENSE
#   - Enables the GitHub workflows (renames *.yml.disabled to *.yml)
#   - Removes the blueprint sections from README.md and renovate.json5
#   - Deletes this script
#
# Usage:
#   ./setup.sh                      # interactive, defaults from git remote and folder name
#   ./setup.sh --name my-project --description "My project" --yes
#   ./setup.sh --help
#
#   Execute the script, do not source it ("source setup.sh" / ". setup.sh"):
#   sourcing runs it in your current shell, where "exit" closes the terminal.
# =============================================================================

# Refuse to run when sourced: "exit" and "set -e" would kill the calling shell.
if [ "${BASH_SOURCE[0]}" != "$0" ]; then
  printf '\033[1;31merror:\033[0m Do not source setup.sh. Run it instead: ./setup.sh %s\n' "$*" >&2
  return 1
fi

set -euo pipefail

# ------------------------------------------------------------
# Template values (replaced in the new repository)
# ------------------------------------------------------------
TEMPLATE_NAME="Blueprint.Common"
TEMPLATE_OWNER="Neskatin"
TEMPLATE_SLUG="${TEMPLATE_OWNER}/${TEMPLATE_NAME}"
TEMPLATE_URL="https://github.com/${TEMPLATE_SLUG}"
TEMPLATE_DESCRIPTION="Blueprint/Boilerplate for general projects."

SCRIPT_PATH="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/$(basename "${BASH_SOURCE[0]}")"
ROOT_DIR="$(dirname "$SCRIPT_PATH")"
cd "$ROOT_DIR"

# ------------------------------------------------------------
# Helpers
# ------------------------------------------------------------
info() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
die() {
  printf '\033[1;31merror:\033[0m %s\n' "$*" >&2
  exit 1
}

usage() {
  cat <<EOF
Usage: ./setup.sh [options]

Options:
  -n, --name NAME              Project name (default: repository or folder name)
  -u, --url URL                Repository URL (default: git remote origin)
  -d, --description TEXT       Short project description
  -e, --environment NAME       GitHub environment for tagging (default: project name)
      --keep-script            Do not delete setup.sh at the end
  -y, --yes                    Do not ask; use options and defaults
  -h, --help                   Show this help
EOF
}

# Rename a file, keeping the git index in sync if it is tracked.
rename_file() {
  if git ls-files --error-unmatch "$1" >/dev/null 2>&1; then
    git mv "$1" "$2"
  else
    mv "$1" "$2"
  fi
}

# Read a value interactively with a default.
ask() {
  local var="$1" question="$2" default="$3" answer
  if [ "$ASSUME_YES" = true ] || [ ! -t 0 ]; then
    printf -v "$var" '%s' "$default"
    return
  fi
  read -r -p "$question [${default}]: " answer
  printf -v "$var" '%s' "${answer:-$default}"
}

ask_yes_no() {
  local question="$1" default="$2" answer
  if [ "$ASSUME_YES" = true ] || [ ! -t 0 ]; then
    [ "$default" = y ]
    return
  fi
  read -r -p "$question [$([ "$default" = y ] && echo Y/n || echo y/N)]: " answer
  answer="${answer:-$default}"
  [[ "$answer" =~ ^[Yy] ]]
}

# https://github.com/owner/repo(.git) | git@github.com:owner/repo(.git) -> https://github.com/owner/repo
normalize_url() {
  local url="$1"
  url="${url%.git}"
  url="${url%/}"
  if [[ "$url" =~ ^git@([^:]+):(.+)$ ]]; then
    url="https://${BASH_REMATCH[1]}/${BASH_REMATCH[2]}"
  elif [[ "$url" =~ ^ssh://git@([^/]+)/(.+)$ ]]; then
    url="https://${BASH_REMATCH[1]}/${BASH_REMATCH[2]}"
  fi
  # Strip credentials (https://user@github.com/...)
  url="$(sed -E 's|^(https?://)[^@/]+@|\1|' <<<"$url")"
  printf '%s' "$url"
}

# ------------------------------------------------------------
# Arguments
# ------------------------------------------------------------
NAME="" URL="" DESCRIPTION="" ENVIRONMENT=""
KEEP_SCRIPT=false ASSUME_YES=false

while [ "$#" -gt 0 ]; do
  case "$1" in
    -n | --name) NAME="${2:?missing value for $1}"; shift 2 ;;
    -u | --url) URL="${2:?missing value for $1}"; shift 2 ;;
    -d | --description) DESCRIPTION="${2:?missing value for $1}"; shift 2 ;;
    -e | --environment) ENVIRONMENT="${2:?missing value for $1}"; shift 2 ;;
    --keep-script) KEEP_SCRIPT=true; shift ;;
    -y | --yes) ASSUME_YES=true; shift ;;
    -h | --help) usage; exit 0 ;;
    *) usage >&2; die "Unknown option: $1" ;;
  esac
done

# ------------------------------------------------------------
# Preconditions
# ------------------------------------------------------------
command -v perl >/dev/null || die "perl is required."
grep -q '<!-- blueprint:start -->' README.md || die "Blueprint section not found in README.md. Was setup already run?"

# ------------------------------------------------------------
# Collect values
# ------------------------------------------------------------
DEFAULT_URL=""
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  DEFAULT_URL="$(git remote get-url origin 2>/dev/null || true)"
fi
DEFAULT_URL="$(normalize_url "${DEFAULT_URL}")"

if [ -z "$NAME" ]; then
  DEFAULT_NAME="$(basename "$ROOT_DIR")"
  if [ -n "$DEFAULT_URL" ]; then
    DEFAULT_NAME="$(basename "$DEFAULT_URL")"
  fi
  ask NAME "Project name" "$DEFAULT_NAME"
fi
[[ "$NAME" =~ ^[A-Za-z0-9][A-Za-z0-9._-]*$ ]] || die "Invalid project name '$NAME' (letters, digits, '.', '_', '-')."
[ "$NAME" != "$TEMPLATE_NAME" ] || die "Project name must differ from the template name '$TEMPLATE_NAME'."

[ -n "$URL" ] || ask URL "Repository URL" "${DEFAULT_URL:-https://github.com/${TEMPLATE_OWNER}/${NAME}}"
URL="$(normalize_url "$URL")"
[[ "$URL" =~ ^https://github\.com/([^/]+)/([^/]+)$ ]] || die "Repository URL must look like https://github.com/<owner>/<repo>: '$URL'"
SLUG="${BASH_REMATCH[1]}/${BASH_REMATCH[2]}"
[ "$SLUG" != "$TEMPLATE_SLUG" ] || die "This is the template repository itself. Create a new repository from the template first."

[ -n "$DESCRIPTION" ] || ask DESCRIPTION "Description" "$NAME"
[ -n "$ENVIRONMENT" ] || ask ENVIRONMENT "GitHub environment (tagging)" "$NAME"

cat <<EOF

  Project name:     $NAME
  Repository:       $URL
  Description:      $DESCRIPTION
  Environment:      $ENVIRONMENT

EOF
ask_yes_no "Apply?" y || die "Aborted. Nothing was changed."

# ------------------------------------------------------------
# 1. Enable workflows (<name>.yml.disabled -> <name>.yml)
# ------------------------------------------------------------
info "Enabling GitHub workflows"
for wf in .github/workflows/*.yml.disabled; do
  [ -e "$wf" ] || continue
  rename_file "$wf" "${wf%.disabled}"
done
# Drop the template-only Renovate block that covers the disabled files
perl -0pi -e 's|[ \t]*// blueprint:start.*?// blueprint:end\n\n?||s' renovate.json5

# ------------------------------------------------------------
# 2. README: remove the blueprint section
# ------------------------------------------------------------
info "Updating README.md"
perl -0pi -e 's/<!-- blueprint:start -->.*?<!-- blueprint:end -->\n\n?//s' README.md

# ------------------------------------------------------------
# 3. Replace template values
#    Literal strings, longest first, in a single pass, so new values that
#    contain the template name are not replaced again.
# ------------------------------------------------------------
info "Replacing template values"
export TEMPLATE_NAME TEMPLATE_URL TEMPLATE_DESCRIPTION NAME URL DESCRIPTION ENVIRONMENT
grep -rlIF --null --exclude-dir=.git --exclude="$(basename "$SCRIPT_PATH")" \
  -e "$TEMPLATE_NAME" -e "$TEMPLATE_DESCRIPTION" -e ".yml.disabled" . |
  xargs -0 perl -pi -e '
    BEGIN {
      my $name = $ENV{TEMPLATE_NAME};
      %map = (
        ".yml.disabled"            => ".yml",
        $ENV{TEMPLATE_URL}         => $ENV{URL},
        $ENV{TEMPLATE_DESCRIPTION} => $ENV{DESCRIPTION},
        "environment: $name"       => "environment: $ENV{ENVIRONMENT}",
        "Environment `$name`"      => "Environment `$ENV{ENVIRONMENT}`",
        $name                      => $ENV{NAME},
      );
      $pattern = join "|", map { quotemeta } sort { length $b <=> length $a } keys %map;
    }
    s/($pattern)/$map{$1}/g;
  '

# ------------------------------------------------------------
# 4. License
# ------------------------------------------------------------
info "Updating the year in LICENSE"
YEAR="$(date +%Y)" perl -pi -e 's/^(Copyright \(c\)) \d{4}/$1 $ENV{YEAR}/' LICENSE

# ------------------------------------------------------------
# 5. Remove this script
# ------------------------------------------------------------
if [ "$KEEP_SCRIPT" = true ]; then
  info "Keeping setup.sh (--keep-script)"
else
  info "Removing setup.sh"
  if git ls-files --error-unmatch "$(basename "$SCRIPT_PATH")" >/dev/null 2>&1; then
    git rm -q -f -- "$SCRIPT_PATH"
  else
    rm -f -- "$SCRIPT_PATH"
  fi
fi

cat <<EOF

Done. ${NAME} is ready.

Next steps:
  - Review the changes: git status && git diff
  - Commit and push: git add -A && git commit -m "Initialize ${NAME} from ${TEMPLATE_NAME}" && git push -u origin HEAD
  - Install the Mend Renovate GitHub App (https://github.com/apps/renovate) for ${SLUG}
  - Fill in the Makefile targets (restore, build, test, format, lint, clean) for your stack
  - Protect 'main' and require the "PR Validation" checks
EOF
