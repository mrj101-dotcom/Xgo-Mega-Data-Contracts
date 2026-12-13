// Copyright © 2026 Joel Garland / Xgo — All Rights Reserved.
// Do not copy, redistribute or use commercially without permission.
// SPDX-License-Identifier: MIT
// XgoMegaDataVault — access-controlled vault for large datasets.
// Original Xgo code. UNAUDITED / EDUCATIONAL ONLY.
// Test on a testnet before any real funds. No security or audit claims.
// No deployment has been made.
//
// The vault stores NO bulk data and NO personal data — only access
// grants (who may read/write which dataset, until when). Bulk data
// stays off-chain (IPFS / content-addressed storage); this contract
// is the on-chain gate that records who is allowed in.
pragma solidity ^0.8.20;

/// @title XgoMegaDataVault
/// @notice Access control for datasets registered in XgoMegaDataStore.
contract XgoMegaDataVault {
    address public owner;
    bool public paused;

    struct Grant {
        bool readAllowed;
        bool writeAllowed;
        uint256 expiresAt; // 0 = no expiry
        bool active;
    }

    // dataId => user => grant
    mapping(bytes32 => mapping(address => Grant)) public grants;
    mapping(bytes32 => address) public dataOwners;

    event DataOwnerSet(bytes32 indexed dataId, address indexed dataOwner);
    event AccessGranted(bytes32 indexed dataId, address indexed user, bool canRead, bool canWrite, uint256 expiresAt);
    event AccessRevoked(bytes32 indexed dataId, address indexed user);
    event Paused(address indexed by);
    event Unpaused(address indexed by);

    modifier onlyOwner() {
        require(msg.sender == owner, "not owner");
        _;
    }
    modifier whenNotPaused() {
        require(!paused, "paused");
        _;
    }

    constructor() {
        owner = msg.sender;
    }

    /// @notice Record who owns a dataset (called by the dataset owner).
    function setDataOwner(bytes32 dataId, address dataOwner) external whenNotPaused {
        require(dataOwners[dataId] == address(0) || dataOwners[dataId] == msg.sender, "owner already set");
        require(dataOwner != address(0), "zero address");
        dataOwners[dataId] = dataOwner;
        emit DataOwnerSet(dataId, dataOwner);
    }

    /// @notice Grant read/write access until `expiresAt` (0 = no expiry).
    function grantAccess(bytes32 dataId, address user, bool readAccess, bool writeAccess, uint256 expiresAt) external whenNotPaused {
        require(dataOwners[dataId] == msg.sender, "not data owner");
        require(user != address(0), "zero address");
        require(expiresAt == 0 || expiresAt > block.timestamp, "expiry in past");
        grants[dataId][user] = Grant({readAllowed: readAccess, writeAllowed: writeAccess, expiresAt: expiresAt, active: true});
        emit AccessGranted(dataId, user, readAccess, writeAccess, expiresAt);
    }

    /// @notice Revoke a user's access immediately.
    function revokeAccess(bytes32 dataId, address user) external whenNotPaused {
        require(dataOwners[dataId] == msg.sender, "not data owner");
        grants[dataId][user].active = false;
        emit AccessRevoked(dataId, user);
    }

    /// @notice True if the user currently holds a live read grant (or owns the data).
    function canRead(bytes32 dataId, address user) external view returns (bool) {
        if (dataOwners[dataId] == user) return true;
        Grant memory g = grants[dataId][user];
        if (!g.active || !g.readAllowed) return false;
        if (g.expiresAt != 0 && block.timestamp > g.expiresAt) return false;
        return true;
    }

    /// @notice True if the user currently holds a live write grant (or owns the data).
    function canWrite(bytes32 dataId, address user) external view returns (bool) {
        if (dataOwners[dataId] == user) return true;
        Grant memory g = grants[dataId][user];
        if (!g.active || !g.writeAllowed) return false;
        if (g.expiresAt != 0 && block.timestamp > g.expiresAt) return false;
        return true;
    }

    function pause() external onlyOwner {
        paused = true;
        emit Paused(msg.sender);
    }

    function unpause() external onlyOwner {
        paused = false;
        emit Unpaused(msg.sender);
    }
}
