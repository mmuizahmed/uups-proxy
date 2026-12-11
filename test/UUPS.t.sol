// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/UUPSProxy.sol";

contract UUPSTest is Test {
    CounterV1 counterV1;
    CounterV2 counterV2;
    ERC1967Proxy proxy;
    address owner = makeAddr("owner");
    address user = makeAddr("user");

    function setUp() public {
        counterV1 = new CounterV1();
        counterV2 = new CounterV2();
        bytes memory data = abi.encodeCall(CounterV1.initialize, (owner));
        proxy = new ERC1967Proxy(address(counterV1), data);
    }

    function testSetValueThroughProxy() public {
        CounterV1(address(proxy)).setValue(42);
        assertEq(CounterV1(address(proxy)).value(), 42);
        assertEq(CounterV1(address(proxy)).version(), 1);
    }

    function testUpgradeKeepsValueAndAddsFunction() public {
        CounterV1(address(proxy)).setValue(42);

        vm.prank(owner);
        CounterV1(address(proxy)).upgradeTo(address(counterV2));

        assertEq(proxy.implementation(), address(counterV2));
        assertEq(CounterV2(address(proxy)).value(), 42);
        assertEq(CounterV2(address(proxy)).version(), 2);

        CounterV2(address(proxy)).increment();
        assertEq(CounterV2(address(proxy)).value(), 43);
        CounterV2(address(proxy)).decrement();
        assertEq(CounterV2(address(proxy)).value(), 42);
    }

    function testNonOwnerCannotUpgrade() public {
        vm.prank(user);
        vm.expectRevert("only owner can upgrade");
        CounterV1(address(proxy)).upgradeTo(address(counterV2));
    }

    function testCannotInitializeTwice() public {
        vm.expectRevert("already initialized");
        CounterV1(address(proxy)).initialize(user);
    }
}
