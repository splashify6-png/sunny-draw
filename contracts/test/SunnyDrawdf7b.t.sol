// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test, Actor} from "@goodbuild/Test.sol";
import {SunnyDrawdf7b} from "../SunnyDrawdf7b.sol";

contract SunnyDrawdf7bTest is Test {
    SunnyDrawdf7b private app;
    uint256 public receiverCallbacks;

    // The wallet that owns the app is passed in (GoodBuild's daily contract deploys it, so it can't be msg.sender).
    function setUp() public { app = new SunnyDrawdf7b(address(this)); }

    function testOwnerIsTheWalletPassedIn() public {
        assertEq(app.owner(), address(this), "the wallet passed in owns the app");
        
    }

    function testExploitUnauthorizedCall() public {
        Actor guest = newActor();
        expectRevert(guest, address(app), abi.encodeWithSignature("withdraw(address)", address(guest)), "stranger cannot withdraw");
        expectRevert(guest, address(app), abi.encodeCall(app.reveal, ()), "cannot reveal before the draw block");
    }

    function testExploitReentrancy() public {
        app.mint();
        assertEq(receiverCallbacks, 0, "plain mint invokes no receiver callback");
        assertEq(app.totalMinted(), 1, "one free credential minted");
        assertEq(address(app.payToken()), address(0), "free mint invokes no payment token");
    }

    function onERC721Received(address, address, uint256, bytes calldata) external returns (bytes4) {
        ++receiverCallbacks;
        return this.onERC721Received.selector;
    }
}
