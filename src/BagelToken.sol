//SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ERC20} from "@openzeppelin-contracts/token/ERC20/ERC20.sol";
import {Ownable} from "@openzeppelin-contracts/access/Ownable.sol";

/**
 * @title Bagel Token
 * @author Alexander Scherbatyuk
 * @notice This is a simple ERC20 token used to reward users for their contributions to the Bagel ecosystem.
 * @notice These tokens will be distributed via a Merkle airdrop to whitelisted addresses.
 */
contract BagelToken is ERC20, Ownable {
    constructor() ERC20("Bagel", "BAGEL") Ownable(msg.sender) {}

    function mint(address to, uint256 amount) external onlyOwner {
        _mint(to, amount);
    }
}
