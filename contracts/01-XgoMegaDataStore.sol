// Copyright © 2026 Joel Garland / Xgo — All Rights Reserved.
// Do not copy, redistribute or use commercially without permission.
// SPDX-License-Identifier: MIT
// XgoMegaDataStore — chunked data registry for very large datasets.
// Original Xgo code. UNAUDITED / EDUCATIONAL ONLY.
// Test on a testnet before any real funds. No security or audit claims.
// No deployment has been made.
//
// HONEST DESIGN: on-chain storage is expensive. This contract does NOT
// store gigabytes on-chain. It stores only a small registry entry per
// dataset: chunk hashes, chunk count, total size, a Merkle root and a
// content-addressed pointer (e.g. an IPFS CID). The bulk data lives
// off-chain (IPFS / content-addressed storage). Anyone can verify a
// chunk against its hash, and the whole dataset against the Merkle root.
pragma solidity ^0.8.20;

/// @title XgoMegaDataStore
/// @notice Registry for large datasets, split into chunks.
/// @dev Only hashes and metadata are stored on-chain.
contract XgoMegaDataStore {
    address public owner;
    bool public paused;

    struct DataSet {
        bytes32 merkleRoot;
        uint256 chunkCount;
        uint256 totalSize;
        address dataOwner;
        uint256 version;
        uint256 createdAt;
        uint256 updatedAt;
        bool exists;
        string contentHash; // e.g. IPFS CID of the bulk data, off-chain
    }

    mapping(bytes32 => DataSet) public dataSets;
    mapping(bytes32 => mapping(uint256 => bytes32)) public chunkHashes;
    mapping(bytes32 => uint256) public registeredChunkCount;

    event DataRegistered(bytes32 indexed dataId, address indexed dataOwner, bytes32 merkleRoot, uint256 totalSize, string contentHash);
    event ChunkAdded(bytes32 indexed dataId, uint256 indexed chunkIndex, bytes32 chunkHash);
    event DataUpdated(bytes32 indexed dataId, uint256 newVersion, bytes32 merkleRoot);
    event DataRemoved(bytes32 indexed dataId, address indexed dataOwner);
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

    /// @notice Register a new dataset. Chunk hashes are added afterwards.
    function registerData(
        bytes32 dataId,
        bytes32 merkleRoot,
        uint256 totalSize,
        string calldata contentHash
    ) external whenNotPaused {
        require(!dataSets[dataId].exists, "already registered");
        require(totalSize > 0, "empty dataset");
        dataSets[dataId] = DataSet({
            merkleRoot: merkleRoot,
            chunkCount: 0,
            totalSize: totalSize,
            dataOwner: msg.sender,
            version: 1,
            createdAt: block.timestamp,
            updatedAt: block.timestamp,
            exists: true,
            contentHash: contentHash
        });
        emit DataRegistered(dataId, msg.sender, merkleRoot, totalSize, contentHash);
    }

    /// @notice Add one chunk hash to a dataset, in order.
    function addChunk(bytes32 dataId, bytes32 chunkHash) external whenNotPaused {
        DataSet storage ds = dataSets[dataId];
        require(ds.exists, "unknown dataset");
        require(msg.sender == ds.dataOwner, "not data owner");
        uint256 index = ds.chunkCount;
        chunkHashes[dataId][index] = chunkHash;
        ds.chunkCount += 1;
        registeredChunkCount[dataId] += 1;
        ds.updatedAt = block.timestamp;
        emit ChunkAdded(dataId, index, chunkHash);
    }

    /// @notice Check a chunk's bytes match the stored hash.
    function verifyChunk(bytes32 dataId, uint256 chunkIndex, bytes calldata chunkData) external view returns (bool) {
        require(dataSets[dataId].exists, "unknown dataset");
        require(chunkIndex < dataSets[dataId].chunkCount, "chunk out of range");
        return keccak256(chunkData) == chunkHashes[dataId][chunkIndex];
    }

    /// @notice Bump the version and point at a new Merkle root / content hash.
    function updateData(bytes32 dataId, bytes32 newMerkleRoot, string calldata newContentHash) external whenNotPaused {
        DataSet storage ds = dataSets[dataId];
        require(ds.exists, "unknown dataset");
        require(msg.sender == ds.dataOwner, "not data owner");
        ds.merkleRoot = newMerkleRoot;
        ds.contentHash = newContentHash;
        ds.version += 1;
        ds.updatedAt = block.timestamp;
        emit DataUpdated(dataId, ds.version, newMerkleRoot);
    }

    /// @notice Remove a dataset record. Off-chain bulk data is not deleted by this call.
    function removeData(bytes32 dataId) external whenNotPaused {
        DataSet storage ds = dataSets[dataId];
        require(ds.exists, "unknown dataset");
        require(msg.sender == ds.dataOwner || msg.sender == owner, "not authorised");
        delete dataSets[dataId];
        emit DataRemoved(dataId, ds.dataOwner);
    }

    function getDataSet(bytes32 dataId) external view returns (DataSet memory) {
        require(dataSets[dataId].exists, "unknown dataset");
        return dataSets[dataId];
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
