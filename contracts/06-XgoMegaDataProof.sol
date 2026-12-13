// Copyright © 2026 Joel Garland / Xgo — All Rights Reserved.
// Do not copy, redistribute or use commercially without permission.
// SPDX-License-Identifier: MIT
// XgoMegaDataProof — proof of storage / integrity for large datasets.
// Original Xgo code. UNAUDITED / EDUCATIONAL ONLY.
// Test on a testnet before any real funds. No security or audit claims.
// No deployment has been made.
//
// A storage provider proves it still holds a dataset by answering a
// challenge: submit a Merkle proof for a challenged chunk. The contract
// verifies the proof against the dataset's Merkle root and records an
// audit trail of passes and failures. Bulk data is never on-chain.
pragma solidity ^0.8.20;

/// @title XgoMegaDataProof
/// @notice Merkle-proof challenges and an integrity audit trail.
contract XgoMegaDataProof {
    address public owner;
    bool public paused;

    struct Challenge {
        bytes32 dataId;
        uint256 chunkIndex;
        address provider;
        uint256 deadline;
        bool answered;
        bool passed;
    }

    struct AuditRecord {
        bytes32 dataId;
        address provider;
        bool passed;
        uint256 timestamp;
    }

    mapping(bytes32 => bytes32) public datasetRoots; // dataId => Merkle root
    mapping(uint256 => Challenge) public challenges;
    mapping(bytes32 => AuditRecord[]) public auditTrail;
    uint256 public challengeCount;

    event RootRegistered(bytes32 indexed dataId, bytes32 merkleRoot);
    event ChallengeIssued(uint256 indexed challengeId, bytes32 indexed dataId, uint256 chunkIndex, address indexed provider, uint256 deadline);
    event ChallengeAnswered(uint256 indexed challengeId, bytes32 indexed dataId, bool passed);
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

    /// @notice Register the Merkle root a dataset will be proven against.
    function registerRoot(bytes32 dataId, bytes32 merkleRoot) external whenNotPaused {
        datasetRoots[dataId] = merkleRoot;
        emit RootRegistered(dataId, merkleRoot);
    }

    /// @notice Issue a challenge: prove you hold chunk `chunkIndex` of `dataId`.
    function issueChallenge(bytes32 dataId, uint256 chunkIndex, address provider, uint256 responseWindow) external whenNotPaused returns (uint256) {
        require(datasetRoots[dataId] != bytes32(0), "unknown dataset");
        require(provider != address(0), "zero address");
        uint256 challengeId = challengeCount;
        challengeCount++;
        challenges[challengeId] = Challenge({
            dataId: dataId,
            chunkIndex: chunkIndex,
            provider: provider,
            deadline: block.timestamp + responseWindow,
            answered: false,
            passed: false
        });
        emit ChallengeIssued(challengeId, dataId, chunkIndex, provider, block.timestamp + responseWindow);
        return challengeId;
    }

    /// @notice Answer a challenge with a Merkle proof for the chunk leaf.
    function answerChallenge(uint256 challengeId, bytes32 leaf, bytes32[] calldata proof) external whenNotPaused {
        Challenge storage c = challenges[challengeId];
        require(!c.answered, "already answered");
        require(msg.sender == c.provider, "not challenged provider");
        require(block.timestamp <= c.deadline, "challenge expired");
        bool ok = verifyProof(leaf, proof, datasetRoots[c.dataId]);
        c.answered = true;
        c.passed = ok;
        auditTrail[c.dataId].push(AuditRecord({dataId: c.dataId, provider: c.provider, passed: ok, timestamp: block.timestamp}));
        emit ChallengeAnswered(challengeId, c.dataId, ok);
    }

    /// @notice Standard Merkle proof check (leaf + proof => root).
    function verifyProof(bytes32 leaf, bytes32[] calldata proof, bytes32 root) public pure returns (bool) {
        bytes32 computed = leaf;
        for (uint256 i = 0; i < proof.length; i++) {
            bytes32 proofElement = proof[i];
            if (computed <= proofElement) {
                computed = keccak256(abi.encodePacked(computed, proofElement));
            } else {
                computed = keccak256(abi.encodePacked(proofElement, computed));
            }
        }
        return computed == root;
    }

    /// @notice How many audit records exist for a dataset.
    function auditCount(bytes32 dataId) external view returns (uint256) {
        return auditTrail[dataId].length;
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
