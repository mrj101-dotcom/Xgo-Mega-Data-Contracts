# Data Index — XgoMegaDataIndex

- **Contract:** XgoMegaDataIndex
- **File:** `contracts/03-XgoMegaDataIndex.sol`
- **Purpose in plain English:** The searchable index. It stores only tags,
  categories, timestamps and dataset ids — never bulk data and never personal
  data. Anyone can find a dataset by tag, category or owner without scanning
  the whole chain.

## Key functions

- `addEntry(dataId, category, tags)` — add a dataset to the index with a
  category and a list of tags. Fails if already indexed.
- `searchByTag(tag)` — return the dataset ids filed under a tag. Read-only.
- `searchByCategory(category)` — return the dataset ids in a category.
  Read-only.
- `searchByOwner(dataOwner)` — return the dataset ids owned by an address.
  Read-only.
- `removeEntry(dataId)` — remove a dataset from the index. Only the entry
  owner.
- `totalEntries()` — how many datasets have ever been indexed. Read-only.
- `pause()` / `unpause()` — contract owner only.

## Key data

- `Entry` struct: `dataId`, `dataOwner`, `category`, `createdAt`, `exists`.
- `byTag` — tag hash (`keccak256` of the tag text) to dataset ids.
- `byCategory` — category hash to dataset ids.
- `tagsOf` — dataset id to its tag hashes.
- `allDataIds` — every dataset id ever indexed (used by `searchByOwner`).

## Events

`EntryAdded`, `EntryTagged`, `EntryRemoved`, `Paused`, `Unpaused`.

## Errors

Plain `require` messages: "already indexed", "unknown entry",
"not entry owner", "paused", "not owner".

## Terms defined

- **Tag** — a keyword filed against a dataset so it can be found.
- **Category** — one broad grouping per dataset (e.g. "climate", "maps").
- **Tag hash** — `keccak256` of the tag text; tags are looked up by hash.
- **Entry** — one indexed dataset: id, owner, category, time added.

## Links to other contracts

- **Store (01)** — the datasets being indexed.
- **Vault (02)** — finding a dataset in the index does not grant access to it.
- **Market (07)** — buyers find listings through the index, then buy there.
