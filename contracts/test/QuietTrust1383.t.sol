// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test, Actor} from "@goodbuild/Test.sol";
import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";

interface PaymentObserver { function onFixturePayment() external; }

contract CallbackDollar is ERC20 {
    PaymentObserver private observer;
    uint256 public callbacks;

    constructor() ERC20("Test Dollar", "TEST") {}
    function mint(address to, uint256 amount) external { _mint(to, amount); }
    function observe(PaymentObserver next) external { observer = next; }

    function _update(address from, address to, uint256 amount) internal override {
        super._update(from, to, amount);
        PaymentObserver next = observer;
        if (address(next) != address(0)) {
            delete observer;
            ++callbacks;
            next.onFixturePayment();
        }
    }
}

import {QuietTrust1383} from "../QuietTrust1383.sol";

contract QuietTrust1383Test is Test, PaymentObserver {
    CallbackDollar private gd;
    QuietTrust1383 private app;
    Actor private guest;
    Actor private another;
    bool private nestedBlocked;

    function setUp() public {
        gd = new CallbackDollar();
        app = new QuietTrust1383(gd);
        guest = newActor();
        another = newActor();
        gd.mint(address(this), 10000 ether);
        gd.mint(address(guest), 10000 ether);
        gd.approve(address(app), 10000 ether);
        app.createDeal(address(guest), address(0), 100 ether, uint64(block.timestamp + 7 days));
    }

    function testExploitUnauthorizedCall() public {
        expectRevert(another, address(app), abi.encodeWithSignature("release(uint256)", 1), "stranger cannot release");
        expectRevert(another, address(app), abi.encodeWithSignature("refund(uint256)", 1), "stranger cannot refund");
        assertEq(gd.balanceOf(address(app)), 100 ether, "deal stays funded");
    }

    function testExploitReentrancy() public {
        gd.observe(this);
        app.release(1);
        assertEq(gd.callbacks(), 1, "ERC20 observer ran during payment");
        assertTrue(nestedBlocked, "the nested operation was blocked");
        assertEq(gd.balanceOf(address(guest)), 10100 ether, "recipient paid once");
    }

    function onFixturePayment() external {
        require(msg.sender == address(gd));
        try app.release(1) {} catch { nestedBlocked = true; }
    }

    

    
}
