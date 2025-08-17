// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {IERC20, SafeERC20} from "@openzeppelin-contracts/token/ERC20/utils/SafeERC20.sol";
import {MerkleProof} from "@openzeppelin-contracts/utils/cryptography/MerkleProof.sol";
import {EIP712} from "@openzeppelin-contracts/utils/cryptography/EIP712.sol";
import {ECDSA} from "@openzeppelin-contracts/utils/cryptography/ECDSA.sol";

/**
 * @title MerkleAirdrop
 * @author Alexander Scherbatyuk
 * @notice This contract is used to distribute tokens to a whitelist of addresses based on a Merkle root
 */
contract MerkleAirdrop is EIP712 {
    using SafeERC20 for IERC20;

    // errors
    error MerkleAirdrop__InvalidProof();
    error MerkleAirdrop__AlreadyClaimed();
    error MerkleAirdrop__InvalidSingature();

    // structs
    struct AirdropClaim {
        address account;
        uint256 amount;
    }

    // state variables
    address[] private s_whitelist;
    bytes32 private immutable i_merkleRoot;
    IERC20 private immutable i_airdropToken;

    mapping(address claimer => bool claimed) private s_hasClaimed;

    bytes32 private constant MESSAGE_TYPEHASH = keccak256("AirdropClaim(address account,uint256 amount)");

    // events
    event Claim(address account, uint256 amount);

    constructor(bytes32 merkleRoot, IERC20 airdropToken) EIP712("MerkleAirdrop", "1") {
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
    function claim(address account, uint256 amount, bytes32[] calldata merkleProof, uint8 v, bytes32 r, bytes32 s) external {
        if (s_hasClaimed[account]) {
            revert MerkleAirdrop__AlreadyClaimed();
        }
        // check the account signature
        if (!_isValidSignature(account, getMessageHash(account, amount), v, r, s)) {
            revert MerkleAirdrop__InvalidSingature();
        }
        bytes32 leaf = keccak256(bytes.concat(keccak256(abi.encode(account, amount))));
        if (!MerkleProof.verify(merkleProof, i_merkleRoot, leaf)) {
            revert MerkleAirdrop__InvalidProof();
        }
        s_hasClaimed[account] = true;
        emit Claim(account, amount);
        i_airdropToken.safeTransfer(account, amount);
    }

    /**
     * @notice Check if the signature is valid
     * @param account The address of the account
     * @param digest The message to be signed by the account
     * @param v The v component of the signature
     * @param r The r component of the signature
     * @param s The s component of the signature
     * @return isValid True if the signature is valid, false otherwise
     */
    function _isValidSignature(address account, bytes32 digest, uint8 v, bytes32 r, bytes32 s) internal pure returns (bool) {
        (address actualSignature,,) = ECDSA.tryRecover(digest, v, r, s);
        return actualSignature == account;
    }

    /**
     * @notice Get the message to be signed by the account
     * @param account The address of the account
     * @param amount The amount of tokens to claim
     * @return digest The message to be signed by the account
     * @dev digest is the hash of the account and the amount
     */
    function getMessageHash(address account, uint256 amount) public view returns (bytes32 digest) {
        return _hashTypedDataV4(keccak256(abi.encode(MESSAGE_TYPEHASH, AirdropClaim({account: account, amount: amount}))));
    }

    /**
     * @notice Get the Merkle root
     * @return merkleRoot The Merkle root
     */
    function getMerkleRoot() external view returns (bytes32) {
        return i_merkleRoot;
    }

    /**
     * @notice Get the airdrop token
     * @return airdropToken The airdrop token
     */
    function getAirdropToken() external view returns (IERC20) {
        return i_airdropToken;
    }

    /**
     * @notice Get the whitelist
     * @return whitelist The whitelist
     */
    function getWitelist() external view returns (address[] memory) {
        return s_whitelist;
    }
}

// Layout of Contract:
// version
// imports
// errors
// interfaces, libraries, contracts
// Type declarations
// State variables
// Events
// Modifiers
// Functions

// Layout of Functions:
// constructor
// receive function (if exists)
// fallback function (if exists)
// external
// public
// internal
// private
// internal & private view & pure functions
// external & public view & pure functions

// CEI:
// Check
// Effect
// Interaction
