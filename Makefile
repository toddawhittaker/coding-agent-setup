.PHONY: verify render

render:
	@python3 scripts/render.py

verify:
	@scripts/check.sh
	@python3 scripts/render.py --check
	@python3 tests/test_team.py
