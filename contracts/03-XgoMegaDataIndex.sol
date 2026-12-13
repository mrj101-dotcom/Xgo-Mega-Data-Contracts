// Copyright © 2026 Joel Garland / Xgo — All Rights Reserved.
// Do not copy, redistribute or use commercially without permission.
// SPDX-License-Identifier: MIT
// XgoMegaDataIndex — searchable index for large datasets.
// Original Xgo code. UNAUDITED / EDUCATIONAL ONLY.
// Test on a testnet before any real funds. No security or audit claims.
// No deployment has been made.
//
// The index stores only tags, categories, timestamps and dataset ids —
// never bulk data and never personal data. Lookup is by tag or category,
// so anyone can find a dataset without scanning the whole chain.
pragma solidity ^0.8.20;

/// @title XgoMegaDataIndex
/// @notice Tag and category index over dataset ids.
contract XgoMegaDataIndex {
    address public owner;
    bool public paused;

    struct Entry {
        bytes32 dataId;
        address dataOwner;
        string category;
        uint256 createdAt;
        bool exists;
    }

    mapping(bytes32 => Entry) public entries;
    mapping(bytes32 => bytes32[]) public byTag; // keccak256(tag) => dataIds
    mapping(bytes32 => bytes32[]) public byCategory; // keccak256(category) => dataIds
    mapping(bytes32 => bytes32[]) public tagsOf; // dataId => tag hashes
    bytes32[] public allDataIds;

    event EntryAdded(bytes32 indexed dataId, address indexed dataOwner, string category);
    event EntryTagged(bytes32 indexed dataId, string tag);
    event EntryRemoved(bytes32 indexed dataId);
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

    /// @notice Add a dataset to the index with a category and tags.
    function addEntry(bytes32 dataId, string calldata category, string[] calldata tags) external whenNotPaused {
        require(!entries[dataId].exists, "already indexed");
        entries[dataId] = Entry({dataId: dataId, dataOwner: msg.sender, category: category, createdAt: block.timestamp, exists: true});
        allDataIds.push(dataId);
        bytes32 catHash = keccak256(bytes(category));
        byCategory[catHash].push(dataId);
        for (uint256 i = 0; i < tags.length; i++) {
            bytes32 tagHash = keccak256(bytes(tags[i]));
            byTag[tagHash].push(dataId);
            tagsOf[dataId].push(tagHash);
            emit EntryTagged(dataId, tags[i]);
        }
        emit EntryAdded(dataId, msg.sender, category);
    }

    /// @notice Look up dataset ids by tag (pass the plain tag text).
    function searchByTag(string calldata tag) external view returns (bytes32[] memory) {
        return byTag[keccak256(bytes(tag))];
    }

    /// @notice Look up dataset ids by category.
    function searchByCategory(string calldata category) external view returns (bytes32[] memory) {
        return byCategory[keccak256(bytes(category))];
    }

    /// @notice Look up dataset ids by owner.
    function searchByOwner(address dataOwner) external view returns (bytes32[] memory) {
        uint256 count = 0;
        for (uint256 i = 0; i < allDataIds.length; i++) {
            if (entries[allDataIds[i]].dataOwner == dataOwner) count++;
        }
        bytes32[] memory result = new bytes32[](count);
        uint256 j = 0;
        for (uint256 i = 0; i < allDataIds.length; i++) {
            if (entries[allDataIds[i]].dataOwner == dataOwner) {
                result[j] = allDataIds[i];
                j++;
            }
        }
        return result;
    }

    /// @notice Remove a dataset from the index (owner of the entry only).
    function removeEntry(bytes32 dataId) external whenNotPaused {
        require(entries[dataId].exists, "unknown entry");
        require(entries[dataId].dataOwner == msg.sender, "not entry owner");
        delete entries[dataId];
        emit EntryRemoved(dataId);
    }

    function totalEntries() external view returns (uint256) {
        return allDataIds.length;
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
