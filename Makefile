.DEFAULT_GOAL := help

# The release logic lives in tools/release, ordinary shell; these targets only
# name its commands. ORIGIN and DRY pass through: DRY=1 make release checks
# everything and prints what it would tag, push and update.
RELEASE := tools/release
ORIGIN  ?= origin
export ORIGIN DRY

.PHONY: help
help: ## Show the targets
	@grep -E '^[a-z-]+:.*## ' $(MAKEFILE_LIST) | awk -F':.*## ' '{printf "  %-12s %s\n", $$1, $$2}'
	@echo
	@echo "  A release: make bump-minor, write its CHANGELOG.md entry, commit it all as"
	@echo "  \"go-style X.Y.Z: what changed\", then make release."

.PHONY: check
check: ## Run what CI runs: manifests, legal files, catalogs, unit tests, fixture, zip
	@$(RELEASE) check

.PHONY: version
version: ## Print the version in plugin.json and the latest tag
	@$(RELEASE) version

.PHONY: changes
changes: ## Show the commits since the latest tag
	@$(RELEASE) changes

.PHONY: bump-patch bump-minor bump-major
bump-patch: ## Start a patch release: plugin.json and a CHANGELOG.md entry
	@$(RELEASE) bump patch
bump-minor: ## Start a minor release
	@$(RELEASE) bump minor
bump-major: ## Start a major release
	@$(RELEASE) bump major

.PHONY: release
release: ## Check, tag v<plugin.json version>, push it with master, update the install
	@$(RELEASE) release
