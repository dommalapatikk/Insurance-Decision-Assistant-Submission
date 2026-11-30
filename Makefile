PYTHON ?= python3

test-week-2:
	PYTHONPATH=week-2/src $(PYTHON) -m unittest discover -s week-2/tests -v

check-week-2:
	$(PYTHON) -m compileall -q week-2/src week-2/tests
	$(MAKE) test-week-2

test-week-3:
	PYTHONPATH=week-3/src:week-2/src $(PYTHON) -m unittest discover -s week-3/tests -v

check-week-3:
	$(PYTHON) -m compileall -q week-3/src week-3/tests
	$(MAKE) test-week-3

check: check-week-2 check-week-3
