// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract ERC1967Proxy {
    bytes32 internal constant IMPLEMENTATION_SLOT =
        0x360894a13ba1a3210667c828492db98dca3e2076cc3735a920a3ca505d382bbc;

    constructor(address implementation_, bytes memory data) {
        require(implementation_ != address(0), "zero implementation");
        assembly {
            sstore(IMPLEMENTATION_SLOT, implementation_)
        }
        if (data.length > 0) {
            (bool success,) = implementation_.delegatecall(data);
            require(success, "initialize failed");
        }
    }

    function implementation() public view returns (address impl) {
        assembly {
            impl := sload(IMPLEMENTATION_SLOT)
        }
    }

    fallback() external payable {
        address impl = implementation();
        assembly {
            calldatacopy(0, 0, calldatasize())
            let success := delegatecall(gas(), impl, 0, calldatasize(), 0, 0)
            returndatacopy(0, 0, returndatasize())
            switch success
            case 0 { revert(0, returndatasize()) }
            default { return(0, returndatasize()) }
        }
    }

    receive() external payable {}
}

contract CounterV1 {
    bytes32 internal constant IMPLEMENTATION_SLOT =
        0x360894a13ba1a3210667c828492db98dca3e2076cc3735a920a3ca505d382bbc;

    address public owner;
    uint256 public value;
    bool private initialized;

    event ValueChanged(uint256 newValue);
    event Upgraded(address newImplementation);

    function initialize(address _owner) public {
        require(!initialized, "already initialized");
        initialized = true;
        owner = _owner;
    }

    function setValue(uint256 _value) public {
        value = _value;
        emit ValueChanged(_value);
    }

    function version() public pure virtual returns (uint256) {
        return 1;
    }

    function upgradeTo(address newImplementation) public {
        require(msg.sender == owner, "only owner can upgrade");
        require(newImplementation != address(0), "zero implementation");
        assembly {
            sstore(IMPLEMENTATION_SLOT, newImplementation)
        }
        emit Upgraded(newImplementation);
    }
}

contract CounterV2 is CounterV1 {
    function increment() public {
        value += 1;
        emit ValueChanged(value);
    }

    function decrement() public {
        require(value > 0, "value is zero");
        value -= 1;
        emit ValueChanged(value);
    }

    function version() public pure override returns (uint256) {
        return 2;
    }
}
