.PHONY: install test coverage

install:
	@forge install \
	foundry-rs/forge-std@v1.12.0 \
	OpenZeppelin/openzeppelin-contracts@v4.4.0

test:; @forge test -vv

coverage:; @forge coverage
