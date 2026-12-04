# Compatibility entrypoints for make -C example.
.DEFAULT_GOAL := help
JUST := mise exec -- just --justfile ../justfile

.PHONY: help doctor version format fix clean-cache clean get l10n generate gen \
	codegen analyze check coverage test-unit diff build-runner splash-screen

help:
	@$(JUST) --list

doctor version clean-cache l10n diff splash-screen:
	@$(JUST) $@

format fix clean get coverage build-runner:
	@$(JUST) example-$@

generate gen codegen:
	@$(JUST) example-gen

analyze: get
	@$(JUST) example-analyze

check: analyze
	@$(JUST) example-test-unit

test-unit:
	@$(JUST) example-test-unit-report
