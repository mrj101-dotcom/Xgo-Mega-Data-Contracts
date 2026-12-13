# Mega-Data Contracts Dictionary — Index

One file per contract, written from the actual contract files. Plus a
plain-English A–Z glossary.

## Entries

- `01-data-store.md` — Data Store — chunked data registry: chunk hashes, chunk count, total size, Merkle root, owner, versioning.
- `02-data-vault.md` — Data Vault — access-controlled vault: read/write grants, revocation, expiry.
- `03-data-index.md` — Data Index — searchable index: tags, categories, timestamps, owner lookup.
- `04-data-archive.md` — Data Archive — archival / cold storage: retention periods, deletion requests.
- `05-data-stream.md` — Data Stream — streaming / append-only log: sequence numbers, checkpoints.
- `06-data-proof.md` — Data Proof — proof of storage / integrity: Merkle proofs, challenge-response, audit trail.
- `07-data-market.md` — Data Market — marketplace: listings, price, purchase, access on payment (demo prices).
- `08-data-backup.md` — Data Backup — backup / redundancy: replica locations, replica count, health checks, restore requests.
- `glossary-a-z.md` — A–Z glossary in plain English.

## How the system fits together

1. **Store** registers a dataset: chunk hashes + Merkle root + IPFS CID.
2. **Vault** decides who may read or write it, and until when.
3. **Index** makes it findable by tag, category or owner.
4. **Stream** appends new chunks in order as a dataset grows.
5. **Proof** challenges storage providers to prove they still hold it.
6. **Archive** moves old datasets to cold storage with a retention clock.
7. **Market** lists access for sale; a purchase is recorded on-chain.
8. **Backup** tracks replicas and whether enough healthy copies exist.

On-chain: hashes and metadata only. Off-chain: the bulk data, addressed
by content hash (IPFS). Nothing here claims the chain stores gigabytes
cheaply.
