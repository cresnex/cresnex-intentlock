.PHONY: fmt build test gas coverage experiments web-install sdk-check web-check check
fmt:
	cd contracts && forge fmt src test script
build:
	cd contracts && forge build
test:
	cd contracts && forge test
gas:
	cd contracts && forge snapshot
experiments:
	cd contracts && forge test --match-contract AcademicBaselinesTest --fuzz-runs 30 -vv
coverage:
	cd contracts && forge coverage --ir-minimum
web-install:
	cd web && npm ci
sdk-check:
	cd sdk && npm run typecheck && npm test && npm run test:exports
web-check: sdk-check
	cd web && npm run test:sdk && npm run test:markets && npm run lint && npm run typecheck && npm run build
check: fmt build test sdk-check web-check
