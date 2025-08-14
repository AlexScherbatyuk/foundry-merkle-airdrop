// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {IERC20, SafeERC20} from "@openzeppelin-contracts/token/ERC20/utils/SafeERC20.sol";
import {MerkleProof} from "@openzeppelin-contracts/utils/cryptography/MerkleProof.sol";

/**
 * @title MerkleAirdrop
 * @author Alexander Scherbatyuk
 * @notice This contract is used to distribute tokens to a whitelist of addresses based on a Merkle root
 */
contract MerkleAirdrop {
    using SafeERC20 for IERC20;
    // whitelist of addresses
    // allow someone from the list to claim ERC-20 tokens

    error MerkleAirdrop__InvalidProof();
    error MerkleAirdrop__AlreadyClaimed();

    address[] private s_whitelist;
    bytes32 private immutable i_merkleRoot;
    IERC20 private immutable i_airdropToken;
    mapping(address claimer => bool claimed) private s_hasClaimed;

    event Claim(address account, uint256 amount);

    constructor(bytes32 merkleRoot, IERC20 airdropToken) {
        i_merkleRoot = merkleRoot;
        i_airdropToken = airdropToken;
    }

    /**
     * @notice Claim tokens from the airdrop
     * @param account The address of the account claiming the tokens
     * @param amount The amount of tokens to claim
     * @param merkleProof The Merkle proof for the account
     * @dev Calculate the leaf node by hashing the account and the amount
     * @dev Double hashing prevents collisions and provides mitigation for second-preimage attacks
     * @dev https://rareskills.io/post/merkle-tree-second-preimage-attack
     */
    function claim(address account, uint256 amount, bytes32[] calldata merkleProof) external {
        if (s_hasClaimed[account]) {
            revert MerkleAirdrop__AlreadyClaimed();
        }
        bytes32 leaf = keccak256(bytes.concat(keccak256(abi.encode(account, amount))));
        if (!MerkleProof.verify(merkleProof, i_merkleRoot, leaf)) {
            revert MerkleAirdrop__InvalidProof();
        }
        s_hasClaimed[account] = true;
        emit Claim(account, amount);
        i_airdropToken.safeTransfer(account, amount);
    }

    function getMerkleRoot() external view returns (bytes32) {
        return i_merkleRoot;
    }

    function getAirdropToken() external view returns (IERC20) {
        return i_airdropToken;
    }

    function getWitelist() external view returns (address[] memory) {
        return s_whitelist;
    }
}
