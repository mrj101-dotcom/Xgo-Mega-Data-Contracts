# Data Proof — XgoMegaDataProof

- **Contract:** XgoMegaDataProof
- **File:** `contracts/06-XgoMegaDataProof.sol`
- **Purpose in plain English:** Proof of storage / integrity. A storage
  provider proves it still holds a dataset by answering a challenge: submit
  a Merkle proof for a challenged chunk. The contract verifies the proof
  against the dataset's Merkle root and records an audit trail of passes and
  failures. Bulk data is never on-chain.

## Key functions

- `registerRoot(dataId, merkleRoot)` — register the Merkle root a dataset
  will be proven against.
- `issueChallenge(dataId, chunkIndex, provider, responseWindow)` — issue a
  challenge: prove you hold chunk `chunkIndex` of `dataId`. Returns a
  challenge id. The provider must answer before the deadline.
- `answerChallenge(challengeId, leaf, proof)` — answer with a Merkle proof
  for the chunk leaf. Only the challenged provider, before the deadline,
  once only. Records pass/fail in the audit trail.
- `verifyProof(leaf, proof, root)` — standard Merkle proof check: hash the
  leaf with each proof element (smaller hash first) and compare with the
  root. Pure function, read-only.
- `auditCount(dataId)` — how many audit records exist for a dataset.
  Read-only.
- `pause()` / `unpause()` — contract owner only.

## Key data

- `Challenge` struct: `dataId`, `chunkIndex`, `provider`, `deadline`,
  `answered`, `passed`.
- `AuditRecord` struct: `dataId`, `provider`, `passed`, `timestamp`.
- `datasetRoots` — mapping from dataset id to its Merkle root.
- `challenges` — mapping from challenge id to its challenge.
- `auditTrail` — mapping from dataset id to its audit records.
- `challengeCount` — total challenges issued.

## Events

`RootRegistered`, `ChallengeIssued`, `ChallengeAnswered`, `Paused`,
`Unpaused`.

## Errors

Plain `require` messages: "unknown dataset", "zero address",
"already answered", "not challenged provider", "challenge expired",
"paused", "not owner".

## Terms defined

- **Merkle proof** — the sibling hashes needed to recompute a root from a leaf.
- **Leaf** — the hash of one chunk, the starting point of a proof.
- **Challenge** — a demand to prove a specific chunk is still held, with a
  deadline.
- **Challenge-response** — the pattern: challenge issued, proof submitted,
  result recorded.
- **Audit trail** — the on-chain record of every challenge answer, pass or fail.

## Links to other contracts

- **Store (01)** — the Merkle root proven against lives in the dataset record.
- **Backup (08)** — a failed proof is a sign a replica is unhealthy.
- **Vault (02)** — only authorised readers should be able to fetch the
  challenged chunk in the first place.
