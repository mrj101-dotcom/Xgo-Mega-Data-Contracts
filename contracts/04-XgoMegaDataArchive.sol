// Copyright © 2026 Joel Garland / Xgo — All Rights Reserved.
// Do not copy, redistribute or use commercially without permission.
// SPDX-License-Identifier: MIT
// XgoMegaDataArchive — archival / cold-storage records for large datasets.
// Original Xgo code. UNAUDITED / EDUCATIONAL ONLY.
// Test on a testnet before any real funds. No security or audit claims.
// No deployment has been made.
//
// The archive records WHERE a dataset is kept cold, how long it must be
// retained, and the state of any deletion request. It stores records
// only — the bulk data stays off-chain.
pragma solidity ^0.8.20;

/// @title XgoMegaDataArchive
/// @notice Cold-storage records, retention periods and deletion requests.
contract XgoMegaDataArchive {
    address public owner;
    bool public paused;

    enum ArchiveStatus { Active, Archived, DeletionRequested, Deleted }

    struct ArchiveRecord {
        bytes32 dataId;
        address dataOwner;
        string storageLocation; // off-chain location label, e.g. "ipfs://…" or "cold://vault-3"
        uint256 retentionUntil;
        ArchiveStatus status;
        uint256 archivedAt;
    }

    mapping(bytes32 => ArchiveRecord) public records;

    event Archived(bytes32 indexed dataId, address indexed dataOwner, string storageLocation, uint256 retentionUntil);
    event DeletionRequested(bytes32 indexed dataId, address indexed requester);
    event DeletionApproved(bytes32 indexed dataId);
    event DeletionRejected(bytes32 indexed dataId);
    event RetentionExtended(bytes32 indexed dataId, uint256 newRetentionUntil);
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

    /// @notice Move a dataset record into the archive with a retention deadline.
    function archiveData(bytes32 dataId, string calldata storageLocation, uint256 retentionDays) external whenNotPaused {
        require(records[dataId].status == ArchiveStatus.Active || records[dataId].dataOwner == address(0), "already archived");
        require(retentionDays > 0, "retention required");
        records[dataId] = ArchiveRecord({
            dataId: dataId,
            dataOwner: msg.sender,
            storageLocation: storageLocation,
            retentionUntil: block.timestamp + retentionDays * 1 days,
            status: ArchiveStatus.Archived,
            archivedAt: block.timestamp
        });
        emit Archived(dataId, msg.sender, storageLocation, records[dataId].retentionUntil);
    }

    /// @notice Extend the retention period of an archived dataset.
    function extendRetention(bytes32 dataId, uint256 extraDays) external whenNotPaused {
        ArchiveRecord storage r = records[dataId];
        require(r.status == ArchiveStatus.Archived, "not archived");
        require(msg.sender == r.dataOwner, "not data owner");
        r.retentionUntil += extraDays * 1 days;
        emit RetentionExtended(dataId, r.retentionUntil);
    }

    /// @notice Ask for a dataset to be deleted. Only after retention has passed.
    function requestDeletion(bytes32 dataId) external whenNotPaused {
        ArchiveRecord storage r = records[dataId];
        require(r.status == ArchiveStatus.Archived, "not archived");
        require(msg.sender == r.dataOwner, "not data owner");
        require(block.timestamp >= r.retentionUntil, "retention not over");
        r.status = ArchiveStatus.DeletionRequested;
        emit DeletionRequested(dataId, msg.sender);
    }

    /// @notice Approve a deletion request (contract owner / archivist).
    function approveDeletion(bytes32 dataId) external onlyOwner whenNotPaused {
        ArchiveRecord storage r = records[dataId];
        require(r.status == ArchiveStatus.DeletionRequested, "no deletion request");
        r.status = ArchiveStatus.Deleted;
        emit DeletionApproved(dataId);
    }

    /// @notice Reject a deletion request and return the record to Archived.
    function rejectDeletion(bytes32 dataId) external onlyOwner whenNotPaused {
        ArchiveRecord storage r = records[dataId];
        require(r.status == ArchiveStatus.DeletionRequested, "no deletion request");
        r.status = ArchiveStatus.Archived;
        emit DeletionRejected(dataId);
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
