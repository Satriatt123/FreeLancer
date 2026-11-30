// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {MockUSDC} from "../src/MockUSDC.sol";

contract MockUSDCTest is Test {
    MockUSDC token;
    address alice = makeAddr("alice");
    address bob = makeAddr("bob");

    // Dijalankan ulang sebelum setiap test
    function setUp() public {
        token = new MockUSDC();
    }

    function test_MintMenambahSaldo() public {
        token.mint(alice, 100e6);

        assertEq(token.balanceOf(alice), 100e6);
        assertEq(token.totalSupply(), 100e6);
    }

        function test_TransferMemindahkanSaldo() public {
        token.mint(alice, 100e6);

        vm.prank(alice); // panggilan berikutnya dianggap dari alice
        bool sukses = token.transfer(bob, 40e6);

        assertTrue(sukses);
        assertEq(token.balanceOf(alice), 60e6);
        assertEq(token.balanceOf(bob), 40e6);
    }

    function test_ApproveDanTransferFrom() public {
        token.mint(alice, 100e6);

        vm.prank(alice);
        token.approve(bob, 50e6);

        vm.prank(bob);
        bool sukses = token.transferFrom(alice, bob, 30e6);

        assertTrue(sukses);
        assertEq(token.balanceOf(alice), 70e6);
        assertEq(token.balanceOf(bob), 30e6);
        assertEq(token.allowance(alice, bob), 20e6);
    }

    function test_RevertJikaSaldoKurang() public {
        vm.expectRevert(
            abi.encodeWithSignature(
                "ERC20InsufficientBalance(address,uint256,uint256)", alice, 0, 1e6
            )
        );

        vm.prank(alice);
        token.transfer(bob, 1e6);
    }

    function test_RevertJikaAllowanceKurang() public {
        token.mint(alice, 100e6);

        vm.prank(alice);
        token.approve(bob, 50e6);

        vm.expectRevert(
            abi.encodeWithSignature(
                 "ERC20InsufficientAllowance(address,uint256,uint256)",
                 bob, 50e6, 60e6
            )
        );

        vm.prank(bob);
        token.transferFrom(alice, bob, 60e6);
    }
}