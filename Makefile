.PHONY: status check hooks

status:
	@sh scripts/status.sh

check:
	@sh scripts/check.sh

hooks:
	@git config core.hooksPath .githooks && echo "pre-commit privacy guard installed (core.hooksPath = .githooks)"
