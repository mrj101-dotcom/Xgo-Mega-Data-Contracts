# Data Stream — XgoMegaDataStream

- **Contract:** XgoMegaDataStream
- **File:** `contracts/05-XgoMegaDataStream.sol`
- **Purpose in plain English:** A streaming / append-only log for large
  datasets. Each entry stores only a hash of the streamed chunk, a sequence
  number and a timestamp — the bulk data stays off-chain. Entries can only be
  appended, never edited, and checkpoints pin the log's state root so anyone
  can verify nothing was rewritten.

## Key functions

- `createStream(streamId)` — create a new stream. The creator owns it.
- `append(streamId, dataHash)` — append one entry (a chunk hash) to a stream,
  in order. Only the stream owner. The sequence number is the entry count
  before appending.
- `createCheckpoint(streamId, stateRoot)` — pin a checkpoint (state root) at
  the current end of a stream. Only the stream owner.
- `entryCount(streamId)` — how many entries a stream holds. Read-only.
- `getEntry(streamId, sequence)` — read one entry by sequence number.
  Read-only.
- `checkpointCount(streamId)` — how many checkpoints a stream has. Read-only.
- `pause()` / `unpause()` — contract owner only.

## Key data

- `StreamEntry` struct: `dataHash`, `sequence`, `timestamp`, `writer`.
- `Checkpoint` struct: `stateRoot`, `sequence`, `timestamp`.
- `entries` — mapping from stream id to its ordered entries.
- `streamOwners` — mapping from stream id to its owner.
- `checkpoints` — mapping from stream id to its checkpoints.

## Events

`StreamCreated`, `EntryAppended`, `CheckpointCreated`, `Paused`, `Unpaused`.

## Errors

Plain `require` messages: "stream exists", "unknown stream",
"not stream owner", "out of range", "paused", "not owner".

## Terms defined

- **Stream** — an ordered log that only grows; old entries are never changed.
- **Sequence number** — a chunk's position in the stream, starting at 0.
- **Checkpoint** — a pinned state root at a given sequence, used to verify
  the log has not been rewritten.
- **State root** — one hash summarising the stream's state at a checkpoint.

## Links to other contracts

- **Store (01)** — a finished stream can be registered as a dataset there.
- **Proof (06)** — streamed chunks can be challenged against a Merkle root.
- **Index (03)** — a stream's dataset can be indexed for discovery.
