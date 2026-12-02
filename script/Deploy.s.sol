// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script} from "forge-std/Script.sol";
import {MockUSDC} from "../src/MockUSDC.sol";
import {Escrow} from "../src/Escrow.sol";

contract Deploy is Script {
    function run() external {
        // TODO 1: isi dengan alamat wallet arbiter (boleh wallet kedua milikmu)
        address arbiter = vm.envAddress("ARBITER");

        vm.startBroadcast();

        // TODO 2: deploy MockUSDC
        MockUSDC mockusdc = new MockUSDC();
        // TODO 3: deploy Escrow, beri alamat token dan arbiter
        Escrow escrow = new Escrow(mockusdc, arbiter);
        vm.stopBroadcast();
    }
}