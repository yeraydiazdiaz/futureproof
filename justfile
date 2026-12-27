install-dev:
	pip install -U pip wheel
	pip install .[dev]

format:
	pyproject-fmt pyproject.toml
	ruff check --fix src tests
	ruff format src tests

lint:
	pyproject-fmt --check pyproject.toml
	ruff check src tests
	ruff format --check src tests
	ty check src tests

tests:
	coverage run --parallel-mode -m pytest -x -m 'not slow' && \
	coverage run --parallel-mode -m pytest -x -m 'slow' && \
	EXECUTOR_TYPE=process coverage run --parallel-mode -m pytest -x -m 'not slow' && \
	EXECUTOR_TYPE=process coverage run --parallel-mode -m pytest -x -m 'slow' && \
	coverage combine && \
	coverage report

tests-process:
	EXECUTOR_TYPE=process pytest -x -m 'not slow' && \
	EXECUTOR_TYPE=process pytest -x -m 'slow'

package:
	rm -fr dist/*
	python -m build

release-test: package
	@echo "Are you sure you want to release to test.pypi.org? [y/N]" && \
		read ans && \
		[ $${ans:-N} = y ] && \
		twine upload --repository testpypi dist/*

release-pypi: package
	@echo "Are you sure you want to release to pypi.org? [y/N]" && \
		read ans && \
		[ $${ans:-N} = y ] && \
		twine upload dist/*

docs-server:
	sphinx-autobuild docs docs/_build/html
