# =============================================================================
# Makefile for Blueprint.Common
#
# Shortcuts for the common development commands. Run `make` or `make help`
# to list all targets.
#
# Replace each $(TODO) with the command for your stack. CI runs `make check`.
# =============================================================================

TODO = @echo "make $@: not configured yet, add the command to the Makefile"

.DEFAULT_GOAL := help

.PHONY: help
help: ## Show this help
	@awk 'BEGIN {FS = ":.*##"; printf "Usage: make \033[36m<target>\033[0m\n\nTargets:\n"} \
		/^[a-zA-Z_-]+:.*##/ { printf "  \033[36m%-15s\033[0m %s\n", $$1, $$2 }' $(MAKEFILE_LIST)

.PHONY: restore
restore: ## Install dependencies
	$(TODO)

.PHONY: build
build: ## Build the project
	$(TODO)

.PHONY: test
test: ## Run all tests
	$(TODO)

.PHONY: format
format: ## Apply code formatting
	$(TODO)

.PHONY: lint
lint: ## Check code style without changing files
	$(TODO)

.PHONY: clean
clean: ## Remove build output
	$(TODO)

.PHONY: version
version: ## Show the GitVersion-calculated version (needs the .NET SDK)
	dotnet tool restore
	dotnet tool run dotnet-gitversion -- --show-variable SemVer

.PHONY: check
check: restore lint build test ## Run all pre-PR checks (restore, lint, build, test)
