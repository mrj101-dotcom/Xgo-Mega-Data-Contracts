# Data Backup — XgoMegaDataBackup

- **Contract:** XgoMegaDataBackup
- **File:** `contracts/08-XgoMegaDataBackup.sol`
- **Purpose in plain English:** Backup / redundancy. Backups are recorded as
  replica locations (off-chain labels such as `ipfs://…` or `cold://vault-2`),
  a required replica count and health checks. The contract tracks whether
  enough healthy copies exist — it does not store the bulk data itself.

## Key functions

- `setRequiredReplicas(dataId, count)` — set how many healthy replicas a
  dataset must keep. At least one. Data owner only.
- `addReplica(dataId, location)` — register a new replica location. Data
  owner only. Starts healthy.
- `healthCheck(dataId, replicaIndex, healthy)` — record a health check result
  for one replica. Data owner or contract owner.
- `removeReplica(dataId, replicaIndex)` — remove a replica record (swap-and-
  pop). Data owner only.
- `healthyReplicaCount(dataId)` — count healthy replicas. Read-only.
- `isBackedUp(dataId)` — true when healthy replicas meet the required count.
  False if no requirement has been set. Read-only.
- `requestRestore(dataId)` — ask for a dataset to be restored from a replica.
  Returns a request id. Requires at least one replica.
- `fulfilRestore(requestId)` — mark a restore request as fulfilled. Data
  owner only.
- `replicaCount(dataId)` — total replicas recorded. Read-only.
- `pause()` / `unpause()` — contract owner only.

## Key data

- `Replica` struct: `location`, `healthy`, `lastChecked`.
- `RestoreRequest` struct: `dataId`, `requester`, `requestedAt`, `fulfilled`.
- `replicas` — mapping from dataset id to its replicas.
- `dataOwners` — mapping from dataset id to its owner.
- `requiredReplicas` — mapping from dataset id to its required replica count.
- `restoreRequests` — array of all restore requests.

## Events

`ReplicaAdded`, `ReplicaHealthChecked`, `ReplicaRemoved`,
`RestoreRequested`, `RestoreFulfilled`, `Paused`, `Unpaused`.

## Errors

Plain `require` messages: "at least one replica", "not data owner",
"replica out of range", "not authorised", "no replicas",
"unknown request", "paused", "not owner".

## Terms defined

- **Replica** — one copy of a dataset at a recorded off-chain location.
- **Required replicas** — the minimum number of healthy copies a dataset
  must keep.
- **Health check** — a recorded check of whether a replica is still good.
- **Restore request** — a formal ask to bring a dataset back from a replica.
- **Backed up** — the state of having at least the required healthy replicas.

## Links to other contracts

- **Store (01)** — the datasets being backed up.
- **Proof (06)** — a failed storage proof is a sign a replica is unhealthy.
- **Archive (04)** — the archive is the cold copy; replicas are the live copies.
