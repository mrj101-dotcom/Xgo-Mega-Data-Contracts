# Data Store — XgoMegaDataStore

- **Contract:** XgoMegaDataStore
- **File:** `contracts/01-XgoMegaDataStore.sol`
- **Purpose in plain English:** The registry for large datasets. A dataset is
  split into chunks; the chain stores only the chunk hashes, how many chunks
  there are, the total size, a Merkle root and a content hash (e.g. an IPFS
  CID) pointing at the bulk data off-chain. The chain never holds the data
  itself.

## Key functions

- `registerData(dataId, merkleRoot, totalSize, contentHash)` — register a new
  dataset. Fails if it already exists or the size is zero. Version starts at 1.
- `addChunk(dataId, chunkHash)` — add one chunk hash, in order. Only the
  dataset owner may call it.
- `verifyChunk(dataId, chunkIndex, chunkData)` — check chunk bytes against
  the stored hash (`keccak256(chunkData) == chunkHashes[dataId][chunkIndex]`).
  Returns true or false; read-only.
- `updateData(dataId, newMerkleRoot, newContentHash)` — point the dataset at
  a new Merkle root and content hash; bumps the version by 1.
- `removeData(dataId)` — delete the on-chain record. Only the dataset owner
  or the contract owner. Note: this does not delete the off-chain bulk data.
- `getDataSet(dataId)` — read the full `DataSet` record.
- `pause()` / `unpause()` — contract owner only.

## Key data

- `DataSet` struct: `merkleRoot`, `chunkCount`, `totalSize`, `dataOwner`,
  `version`, `createdAt`, `updatedAt`, `exists`, `contentHash`.
- `chunkHashes` — mapping from dataset id and chunk index to chunk hash.
- `registeredChunkCount` — how many chunks have been registered per dataset.

## Events

`DataRegistered`, `ChunkAdded`, `DataUpdated`, `DataRemoved`, `Paused`,
`Unpaused`.

## Errors

Plain `require` messages, not custom errors: "already registered",
"empty dataset", "unknown dataset", "not data owner", "chunk out of range",
"not authorised", "paused", "not owner".

## Terms defined

- **Chunk** — one piece of a dataset, addressed by its hash.
- **Chunk hash** — `keccak256` of a chunk's bytes; proves the chunk is unchanged.
- **Merkle root** — one hash that stands for the whole set of chunk hashes.
- **Content hash** — a content-addressed pointer (e.g. IPFS CID) to the bulk
  data off-chain.
- **Version** — increments each time the dataset is updated.

## Links to other contracts

- **Vault (02)** — decides who may read/write a dataset registered here.
- **Index (03)** — makes a registered dataset findable by tag or category.
- **Proof (06)** — proves chunks against the Merkle root stored here.
- **Archive (04)** — archives a registered dataset when it gets old.
