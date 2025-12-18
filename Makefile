.PHONY: help test

help:
	@echo "Usage:"
	@echo "  make test dayN      # execute src/dayN.ipynb (e.g. day1)"
	@echo "  make test           # execute all src/*.ipynb"

# All notebooks to execute when no DAY is provided.
NOTEBOOKS := $(sort $(wildcard src/*.ipynb))

# Allow: `make test dayN` by parsing N from MAKECMDGOALS.
ifneq ($(filter day%,$(MAKECMDGOALS)),)
	DAY := $(patsubst day%,%,$(firstword $(filter day%,$(MAKECMDGOALS))))
endif

# Swallow extra goals like `dayN` so make doesn't try to build a file named `dayN`.
day%:
	@:

test:
	@if [ -n "$(DAY)" ]; then \
		test -f "src/day$(DAY).ipynb" || { echo "Not found: src/day$(DAY).ipynb"; exit 2; }; \
		uv run jupyter nbconvert --log-level=ERROR --execute --to notebook --stdout "src/day$(DAY).ipynb" > /dev/null; \
	else \
		test -n "$(NOTEBOOKS)" || { echo "No notebooks found at src/*.ipynb"; exit 2; }; \
		set -e; \
		for nb in $(NOTEBOOKS); do \
			echo "==> $$nb"; \
			uv run jupyter nbconvert --log-level=ERROR --execute --to notebook --stdout "$$nb" > /dev/null; \
		done; \
	fi
