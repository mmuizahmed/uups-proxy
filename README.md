# UUPS Proxy

A counter behind a UUPS upgradeable proxy, without OpenZeppelin.
V1 has setValue and upgradeTo, V2 adds increment and decrement.
After upgrading, the proxy address and stored value stay the same.

Run tests: `forge test`
