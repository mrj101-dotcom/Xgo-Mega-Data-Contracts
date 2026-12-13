# Data Archive — XgoMegaDataArchive

- **Contract:** XgoMegaDataArchive
- **File:** `contracts/04-XgoMegaDataArchive.sol`
- **Purpose in plain English:** Archival / cold-storage records. It records
  where a dataset is kept cold, how long it must be retained, and the state of
  any deletion request. It stores records only — the bulk data stays off-chain.

## Key functions

- `archiveData(dataId, storageLocation, retentionDays)` — move a dataset
  record into the archive with a retention deadline. `retentionDays` must be
  more than zero.
- `extendRetention(dataId, extraDays)` — extend the retention period. Only
  the dataset owner.
- `requestDeletion(dataId)` — ask for a dataset to be deleted. Only after
  the retention period has passed, and only the dataset owner.
- `approveDeletion(dataId)` — approve a deletion request. Contract owner /
  archivist only. Marks the record Deleted.
- `rejectDeletion(dataId)` — reject a deletion request; the record returns
  to Archived. Contract owner only.
- `pause()` / `unpause()` — contract owner only.

## Key data

- `ArchiveStatus` enum: `Active`, `Archived`, `DeletionRequested`, `Deleted`.
- `ArchiveRecord` struct: `dataId`, `dataOwner`, `storageLocation`
  (off-chain label, e.g. `ipfs://…` or `cold://vault-3`), `retentionUntil`,
  `status`, `archivedAt`.

## Events

`Archived`, `DeletionRequested`, `DeletionApproved`, `DeletionRejected`,
`RetentionExtended`, `Paused`, `Unpaused`.

## Errors

Plain `require` messages: "already archived", "retention required",
"not archived", "not data owner", "retention not over",
"no deletion request", "paused", "not owner".

## Terms defined

- **Cold storage** — slow, cheap storage for data that is rarely read.
- **Retention period** — how long a dataset must be kept before it may be
  deleted; `retentionUntil` is the timestamp when that period ends.
- **Deletion request** — a formal ask to delete, which must be approved
  after retention has passed.

## Links to other contracts

- **Store (01)** — the datasets being archived.
- **Backup (08)** — replicas are the live copies; the archive is the cold copy.
- **Vault (02)** — access rules still apply to archived datasets.
