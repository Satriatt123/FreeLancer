// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {Escrow} from "../src/Escrow.sol";
import {MockUSDC} from "../src/MockUSDC.sol";

contract EscrowTest is Test {
    MockUSDC token;
    Escrow escrow;
    address client = makeAddr("client");
    address freelancer = makeAddr("freelancer");

    function setUp() public {
        token = new MockUSDC();
        escrow = new Escrow(token);
        token.mint(client, 100e6);
    }

    function test_CreateProjectMenyetorDana() public {
        // 1. client memberi izin escrow untuk menarik 50 token
        vm.prank(client);
        token.approve(address(escrow), 50e6);

        // 2. client membuat proyek senilai 50 token
        vm.prank(client);
        escrow.createProject(freelancer, 50e6);

        // 3. cek hasilnya
        assertEq(token.balanceOf(address(escrow)), 50e6);
        assertEq(token.balanceOf(client), 50e6);
        assertEq(escrow.projectCount(), 1);
    }
}