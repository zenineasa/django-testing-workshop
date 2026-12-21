PYTHON ?= python3
VENV := .venv
PIP := $(VENV)/bin/pip
PY := $(VENV)/bin/python
MANAGE := $(PY) backend/manage.py

.PHONY: help setup setup-python setup-js migrate run test test-python test-js test-e2e coverage-python lint clean

help:
	@echo "setup, migrate, run, test, test-python, test-js, test-e2e, coverage-python, lint, clean"

setup: setup-python setup-js

setup-python:
	$(PYTHON) -m venv $(VENV)
	$(PIP) install -r backend/requirements.txt
	@if [ -f backend/requirements-dev.txt ]; then $(PIP) install -r backend/requirements-dev.txt; fi

setup-js:
	npm install

migrate:
	$(MANAGE) migrate

run:
	$(MANAGE) runserver

test: test-python test-js

test-python:
	$(PY) -m pytest backend

test-js:
	npm test

test-e2e:
	npm run test:e2e

coverage-python:
	$(PY) -m pytest --cov=tasks --cov-report=term-missing backend

lint:
	$(PY) -m compileall -q backend
	npm run lint

clean:
	rm -rf .pytest_cache .coverage htmlcov node_modules
