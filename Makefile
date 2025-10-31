PYTHON ?= python
VERSION := $(shell $(PYTHON) -c "print(open('VERSION','r', encoding='utf-8').read().strip())")

.PHONY: version docs package release ci deploy

version:
	@echo $(VERSION)

docs:
	$(PYTHON) scripts/update_docs_version.py

package:
	$(PYTHON) setup.py sdist

release:
	@echo Releasing v$(VERSION)
	git --no-pager tag -a v$(VERSION) -m "Release v$(VERSION)"

ci:
	@echo "Hook your CI to run: make docs package"

deploy:
	@echo "No deploy steps configured; integrate CI/CD to consume artifacts in dist/"
