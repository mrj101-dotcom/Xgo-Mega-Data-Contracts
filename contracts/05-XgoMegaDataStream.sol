// Copyright © 2026 Joel Garland / Xgo — All Rights Reserved.
// Do not copy, redistribute or use commercially without permission.
// SPDX-License-Identifier: MIT
// XgoMegaDataStream — streaming / append-only log for large datasets.
// Original Xgo code. UNAUDITED / EDUCATIONAL ONLY.
// Test on a testnet before any real funds. No security or audit claims.
// No deployment has been made.
//
// A stream is an ordered, append-only log. Each entry stores only a
// hash of the streamed chunk, a sequence number and a timestamp — the
// bulk data stays off-chain. Checkpoints pin the log's state root so
// anyone can verify nothing was rewritten.
pragma solidity ^0.8.20;

/// @title XgoMegaDataStream
/// @notice Append-only streaming log with checkpoints.
contract XgoMegaDataStream {
    address public owner;
    bool public paused;

    struct StreamEntry {
        bytes32 dataHash;
        uint256 sequence;
        uint256 timestamp;
        address writer;
    }

    struct Checkpoint {
        bytes32 stateRoot;
        uint256 sequence;
        uint256 timestamp;
    }

    mapping(bytes32 => StreamEntry[]) public entries;
    mapping(bytes32 => address) public streamOwners;
    mapping(bytes32 => Checkpoint[]) public checkpoints;

    event StreamCreated(bytes32 indexed streamId, address indexed streamOwner);
    event EntryAppended(bytes32 indexed streamId, uint256 indexed sequence, bytes32 dataHash, address indexed writer);
    event CheckpointCreated(bytes32 indexed streamId, uint256 indexed sequence, bytes32 stateRoot);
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

    /// @notice Create a new stream. The creator owns it.
    function createStream(bytes32 streamId) external whenNotPaused {
        require(streamOwners[streamId] == address(0), "stream exists");
        streamOwners[streamId] = msg.sender;
        emit StreamCreated(streamId, msg.sender);
    }

    /// @notice Append one entry (a chunk hash) to a stream, in order.
    function append(bytes32 streamId, bytes32 dataHash) external whenNotPaused {
        require(streamOwners[streamId] != address(0), "unknown stream");
        require(msg.sender == streamOwners[streamId], "not stream owner");
        uint256 sequence = entries[streamId].length;
        entries[streamId].push(StreamEntry({dataHash: dataHash, sequence: sequence, timestamp: block.timestamp, writer: msg.sender}));
        emit EntryAppended(streamId, sequence, dataHash, msg.sender);
    }

    /// @notice Pin a checkpoint (state root) at the current end of a stream.
    function createCheckpoint(bytes32 streamId, bytes32 stateRoot) external whenNotPaused {
        require(streamOwners[streamId] == msg.sender, "not stream owner");
        uint256 sequence = entries[streamId].length;
        checkpoints[streamId].push(Checkpoint({stateRoot: stateRoot, sequence: sequence, timestamp: block.timestamp}));
        emit CheckpointCreated(streamId, sequence, stateRoot);
    }

    /// @notice How many entries a stream holds.
    function entryCount(bytes32 streamId) external view returns (uint256) {
        return entries[streamId].length;
    }

    /// @notice Read one entry by sequence number.
    function getEntry(bytes32 streamId, uint256 sequence) external view returns (StreamEntry memory) {
        require(sequence < entries[streamId].length, "out of range");
        return entries[streamId][sequence];
    }

    /// @notice How many checkpoints a stream has.
    function checkpointCount(bytes32 streamId) external view returns (uint256) {
        return checkpoints[streamId].length;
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
