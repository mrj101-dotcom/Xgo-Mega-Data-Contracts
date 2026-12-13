© 2026 Joel Garland / Xgo — All rights reserved. Do not copy, redistribute or use commercially without permission.

# Xgo Mega-Data Contracts

Smart contracts for very large datasets — original Xgo code.

**UNAUDITED / EDUCATIONAL ONLY. Test on a testnet before any real funds.
No mainnet deployment. No security or audit claims.**

## The honest design

On-chain storage is expensive. Storing gigabytes on-chain is not cheap,
and no contract here claims otherwise. These contracts store **hashes and
metadata on-chain** and keep the **bulk data off-chain** (IPFS /
content-addressed storage):

- **On-chain:** dataset ids, chunk hashes, Merkle roots, total size,
  owners, versions, tags, access grants, listings, audit records.
- **Off-chain:** the actual bytes — files, images, video, archives —
  addressed by content hash (e.g. an IPFS CID) so anyone can fetch them
  and verify them against the on-chain hash.

If a chunk does not match its hash, or a Merkle proof does not match the
root, the data is wrong — the chain tells you so, without ever holding
the data itself.

## Contracts (8)

| # | Contract | File | What it does |
|---|----------|------|--------------|
| 01 | XgoMegaDataStore | `contracts/01-XgoMegaDataStore.sol` | Chunked data registry: dataId, chunk hashes, chunk count, total size, Merkle root, owner, versioning |
| 02 | XgoMegaDataVault | `contracts/02-XgoMegaDataVault.sol` | Access-controlled vault: read/write grants, revocation, expiry |
| 03 | XgoMegaDataIndex | `contracts/03-XgoMegaDataIndex.sol` | Searchable index: tags, categories, timestamps, owner lookup |
| 04 | XgoMegaDataArchive | `contracts/04-XgoMegaDataArchive.sol` | Archival / cold-storage records, retention periods, deletion requests |
| 05 | XgoMegaDataStream | `contracts/05-XgoMegaDataStream.sol` | Streaming / append-only log, sequence numbers, checkpoints |
| 06 | XgoMegaDataProof | `contracts/06-XgoMegaDataProof.sol` | Proof of storage / integrity: Merkle proofs, challenge-response, audit trail |
| 07 | XgoMegaDataMarket | `contracts/07-XgoMegaDataMarket.sol` | Data marketplace: listings, price, purchase, access on payment (demo prices) |
| 08 | XgoMegaDataBackup | `contracts/08-XgoMegaDataBackup.sol` | Backup / redundancy: replica locations, replica count, health checks, restore requests |

## How the suite fits together

1. **Store** registers a dataset: chunk hashes + Merkle root + IPFS CID.
2. **Vault** decides who may read or write it, and until when.
3. **Index** makes it findable by tag, category or owner.
4. **Stream** appends new chunks in order as a dataset grows.
5. **Proof** challenges storage providers to prove they still hold it.
6. **Archive** moves old datasets to cold storage with a retention clock.
7. **Market** lists access for sale; a purchase is recorded on-chain.
8. **Backup** tracks replicas and whether enough healthy copies exist.

## Rules kept in every contract

- NatSpec on every contract.
- An event for every state change.
- Access control (owner / data owner) and pausable where sensible.
- No real personal data on-chain — hashes and ids only.
- No real funds — the Market takes demo-price payments only on a testnet.

## Dictionary

`dictionary/` holds one file per contract, plus `glossary-a-z.md` and
`INDEX.md` — the same pattern as the plasma and government dictionaries.
Each entry is written from the actual contract file.

## Compile report

`COMPILE-REPORT.md` — all 8 contracts compile clean with solc 0.8.26,
0 errors, 0 warnings, 942 lines total.

## Files

- `contracts/` — the 8 contracts
- `dictionary/` — one dictionary file per contract + glossary + index
- `README.md`, `INDEX.md`, `COMPILE-REPORT.md`

## Contribute

Want to help add to this project? See [CONTRIBUTING.md](CONTRIBUTING.md). Contributions are welcome via pull request and are licensed to Joel Garland / Xgo — see CONTRIBUTING.md for details.
