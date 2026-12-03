# Compatibility entrypoints. Recipes live in justfile.
.DEFAULT_GOAL := all
JUST := mise exec -- just

.PHONY: all ci precommit setup help doctor version generate generate-json build-runner \
	l10n format fix clean-cache clean get update analyze check publish coverage \
	test-unit tag tag-add tag-remove diff

all ci precommit:
	@$(JUST) precommit

setup:
	@mise install

help:
	@$(JUST) --list

doctor version generate generate-json build-runner l10n clean-cache clean get update analyze check publish coverage tag diff:
	@$(JUST) $@

format:
	@$(JUST) format-check

fix: format
	@$(JUST) fix

test-unit:
	@$(JUST) test-unit-report

export TAG
tag-add tag-remove:
	@test -n "$$TAG" || { echo "TAG is not set" >&2; exit 1; }
	@$(JUST) $@ "$$TAG"
