.DEFAULT_GOAL := help

# A release is a vX.Y.Z tag cut by rel (.rel.yaml holds what it verifies):
#   go install github.com/assanoff/cmd/rel@latest
#   rel version, rel changes   the latest release, and the commits since
# Its version is the one in plugin.json, so release it with make release, not
# with rel auto. tools/release has what rel does not do: the bump, the check of
# the changelog and the update of the install. ORIGIN and DRY pass through:
# DRY=1 make release checks everything and prints what it would tag, push and
# update.
RELEASE := tools/release
ORIGIN  ?= origin
export ORIGIN DRY

.PHONY: help
help: ## Show the targets
	@grep -E '^[a-z-]+:.*## ' $(MAKEFILE_LIST) | awk -F':.*## ' '{printf "  %-12s %s\n", $$1, $$2}'
	@echo
	@echo "  A release: make bump-minor, write its CHANGELOG.md entry, commit it all as"
	@echo "  \"go-style X.Y.Z: what changed\", push it, then make release."

.PHONY: check
check: ## Run what CI runs: manifests, legal files, catalogs, unit tests, fixture, zip
	@$(RELEASE) check

.PHONY: bump-patch bump-minor bump-major
bump-patch: ## Start a patch release: plugin.json and a CHANGELOG.md entry
	@$(RELEASE) bump patch
bump-minor: ## Start a minor release
	@$(RELEASE) bump minor
bump-major: ## Start a major release
	@$(RELEASE) bump major

.PHONY: release
release: ## Check, tag and push v<plugin.json version> with rel, update the install
	@$(RELEASE) release
