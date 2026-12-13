// Copyright © 2026 Joel Garland / Xgo — All Rights Reserved.
// Do not copy, redistribute or use commercially without permission.
// SPDX-License-Identifier: MIT
// XgoMegaDataBackup — backup / redundancy for large datasets.
// Original Xgo code. UNAUDITED / EDUCATIONAL ONLY.
// Test on a testnet before any real funds. No security or audit claims.
// No deployment has been made.
//
// Backups are recorded as replica locations (off-chain labels such as
// "ipfs://…" or "s3://…"), a replica count and health checks. The
// contract tracks whether enough healthy copies exist — it does not
// store the bulk data itself.
pragma solidity ^0.8.20;

/// @title XgoMegaDataBackup
/// @notice Replica tracking, health checks and restore requests.
contract XgoMegaDataBackup {
    address public owner;
    bool public paused;

    struct Replica {
        string location; // off-chain location label, e.g. "ipfs://…" or "cold://vault-2"
        bool healthy;
        uint256 lastChecked;
    }

    struct RestoreRequest {
        bytes32 dataId;
        address requester;
        uint256 requestedAt;
        bool fulfilled;
    }

    mapping(bytes32 => Replica[]) public replicas;
    mapping(bytes32 => address) public dataOwners;
    mapping(bytes32 => uint256) public requiredReplicas;
    RestoreRequest[] public restoreRequests;

    event ReplicaAdded(bytes32 indexed dataId, string location);
    event ReplicaHealthChecked(bytes32 indexed dataId, uint256 indexed replicaIndex, bool healthy);
    event ReplicaRemoved(bytes32 indexed dataId, uint256 indexed replicaIndex);
    event RestoreRequested(uint256 indexed requestId, bytes32 indexed dataId, address indexed requester);
    event RestoreFulfilled(uint256 indexed requestId, bytes32 indexed dataId);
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

    /// @notice Set how many healthy replicas a dataset must keep.
    function setRequiredReplicas(bytes32 dataId, uint256 count) external whenNotPaused {
        require(count > 0, "at least one replica");
        if (dataOwners[dataId] == address(0)) dataOwners[dataId] = msg.sender;
        require(msg.sender == dataOwners[dataId], "not data owner");
        requiredReplicas[dataId] = count;
    }

    /// @notice Register a new replica location for a dataset.
    function addReplica(bytes32 dataId, string calldata location) external whenNotPaused {
        if (dataOwners[dataId] == address(0)) dataOwners[dataId] = msg.sender;
        require(msg.sender == dataOwners[dataId], "not data owner");
        replicas[dataId].push(Replica({location: location, healthy: true, lastChecked: block.timestamp}));
        emit ReplicaAdded(dataId, location);
    }

    /// @notice Record a health check result for one replica.
    function healthCheck(bytes32 dataId, uint256 replicaIndex, bool healthy) external whenNotPaused {
        require(replicaIndex < replicas[dataId].length, "replica out of range");
        require(msg.sender == dataOwners[dataId] || msg.sender == owner, "not authorised");
        replicas[dataId][replicaIndex].healthy = healthy;
        replicas[dataId][replicaIndex].lastChecked = block.timestamp;
        emit ReplicaHealthChecked(dataId, replicaIndex, healthy);
    }

    /// @notice Remove a replica record (data owner only).
    function removeReplica(bytes32 dataId, uint256 replicaIndex) external whenNotPaused {
        require(msg.sender == dataOwners[dataId], "not data owner");
        require(replicaIndex < replicas[dataId].length, "replica out of range");
        replicas[dataId][replicaIndex] = replicas[dataId][replicas[dataId].length - 1];
        replicas[dataId].pop();
        emit ReplicaRemoved(dataId, replicaIndex);
    }

    /// @notice Count healthy replicas for a dataset.
    function healthyReplicaCount(bytes32 dataId) external view returns (uint256) {
        uint256 count = 0;
        for (uint256 i = 0; i < replicas[dataId].length; i++) {
            if (replicas[dataId][i].healthy) count++;
        }
        return count;
    }

    /// @notice True when the dataset has at least its required healthy replicas.
    function isBackedUp(bytes32 dataId) external view returns (bool) {
        uint256 required = requiredReplicas[dataId];
        if (required == 0) return false;
        uint256 count = 0;
        for (uint256 i = 0; i < replicas[dataId].length; i++) {
            if (replicas[dataId][i].healthy) count++;
        }
        return count >= required;
    }

    /// @notice Ask for a dataset to be restored from a replica.
    function requestRestore(bytes32 dataId) external whenNotPaused returns (uint256) {
        require(replicas[dataId].length > 0, "no replicas");
        uint256 requestId = restoreRequests.length;
        restoreRequests.push(RestoreRequest({dataId: dataId, requester: msg.sender, requestedAt: block.timestamp, fulfilled: false}));
        emit RestoreRequested(requestId, dataId, msg.sender);
        return requestId;
    }

    /// @notice Mark a restore request as fulfilled (data owner only).
    function fulfilRestore(uint256 requestId) external whenNotPaused {
        require(requestId < restoreRequests.length, "unknown request");
        RestoreRequest storage r = restoreRequests[requestId];
        require(msg.sender == dataOwners[r.dataId], "not data owner");
        r.fulfilled = true;
        emit RestoreFulfilled(requestId, r.dataId);
    }

    function replicaCount(bytes32 dataId) external view returns (uint256) {
        return replicas[dataId].length;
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
