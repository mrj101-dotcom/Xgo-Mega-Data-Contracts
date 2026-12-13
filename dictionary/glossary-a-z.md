# Mega-Data Glossary — A–Z

Plain-English definitions for the Xgo Mega-Data Contracts suite. All terms
are as used in the contracts in `contracts/`.

- **Access grant** — a recorded permission to read and/or write a dataset,
  held until it expires or is revoked (see Vault).
- **Append-only log** — a log that only grows; old entries are never edited
  (see Stream).
- **Archive** — cold storage for datasets that are rarely read, with a
  retention clock (see Archive).
- **Audit trail** — the on-chain record of every storage-proof answer, pass
  or fail (see Proof).
- **Backed up** — a dataset has at least its required number of healthy
  replicas (see Backup).
- **Bulk data** — the actual bytes of a dataset (files, images, video). Kept
  off-chain; the chain holds only hashes and metadata.
- **Challenge** — a demand to prove a specific chunk is still held, with a
  deadline (see Proof).
- **Challenge-response** — the pattern: challenge issued, proof submitted,
  result recorded.
- **Checkpoint** — a pinned state root at a given sequence in a stream, used
  to verify the log has not been rewritten (see Stream).
- **Chunk** — one piece of a dataset, addressed by its hash.
- **Chunk hash** — `keccak256` of a chunk's bytes; proves the chunk is unchanged.
- **Cold storage** — slow, cheap storage for data that is rarely read.
- **Content-addressed storage** — storage where data is found by its hash
  (e.g. IPFS); the hash is the address, so a wrong file cannot be returned.
- **Content hash** — a content-addressed pointer (e.g. an IPFS CID) to bulk
  data off-chain.
- **Data owner** — the address recorded as owning a dataset; the only one
  who may grant access, archive or back it up.
- **Dataset** — one large collection of data, registered by id with chunk
  hashes, size, Merkle root and owner.
- **Deletion request** — a formal ask to delete a dataset, approved only
  after its retention period has passed (see Archive).
- **Demo price** — a price in wei used for testing; not a real-world price
  (see Market).
- **Expiry** — a timestamp after which an access grant stops working
  (0 = never).
- **Grant** — a recorded permission to read and/or write a dataset.
- **Health check** — a recorded check of whether a replica is still good
  (see Backup).
- **Index** — the searchable register of datasets by tag, category or owner.
- **IPFS** — a content-addressed, peer-to-peer way to store and fetch files
  by their hash; used here only as an example off-chain store.
- **Leaf** — the hash of one chunk, the starting point of a Merkle proof.
- **Listing** — a dataset offered for sale, with a price and description
  (see Market).
- **Merkle proof** — the sibling hashes needed to recompute a root from a leaf.
- **Merkle root** — one hash that stands for a whole set of chunk hashes.
- **Off-chain** — stored outside the blockchain (e.g. IPFS); the chain holds
  only a hash pointing at it.
- **On-chain** — stored in the blockchain itself; expensive, so used here
  only for hashes and metadata.
- **Purchase** — a paid, on-chain record that a buyer bought access; access
  itself is granted separately by the seller in the Vault.
- **Replica** — one copy of a dataset at a recorded off-chain location.
- **Required replicas** — the minimum number of healthy copies a dataset
  must keep.
- **Restore request** — a formal ask to bring a dataset back from a replica.
- **Retention period** — how long a dataset must be kept before it may be
  deleted.
- **Revocation** — cancelling an access grant immediately, before expiry.
- **Sequence number** — a chunk's position in a stream, starting at 0.
- **State root** — one hash summarising a stream's state at a checkpoint.
- **Stream** — an ordered, append-only log of chunk hashes.
- **Tag** — a keyword filed against a dataset so it can be found.
- **Vault** — the access-control contract: who may read or write, and until when.
- **Version** — a dataset's revision number; increments on each update.
