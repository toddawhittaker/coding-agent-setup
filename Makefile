.PHONY: verify

# The fast checks. The Stop hook runs this for agents that edit files.
verify:
	@scripts/check.sh
