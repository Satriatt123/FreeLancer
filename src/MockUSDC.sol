// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";

/// @notice Token tiruan untuk testnet. Siapa pun boleh mint, jangan dipakai di mainnet.
contract MockUSDC is ERC20 {
    constructor() ERC20("Mock USDC", "mUSDC") {}

    // USDC asli memakai 6 desimal, bukan 18
    function decimals() public pure override returns (uint8) {
        return 6;
    }

    function mint(address to, uint256 amount) external {
        require(amount <= 1000e6, "Tidak boleh lebih dari 1000");
        _mint(to, amount);
    }
    
}
