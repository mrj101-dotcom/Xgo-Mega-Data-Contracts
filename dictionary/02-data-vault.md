# Data Vault — XgoMegaDataVault

- **Contract:** XgoMegaDataVault
- **File:** `contracts/02-XgoMegaDataVault.sol`
- **Purpose in plain English:** The access-controlled vault. It stores no bulk
  data and no personal data — only access grants: who may read or write which
  dataset, and until when. The dataset owner grants and revokes; grants can
  expire.

## Key functions

- `setDataOwner(dataId, dataOwner)` — record who owns a dataset. Can only be
  set once (or by the current owner).
- `grantAccess(dataId, user, readAccess, writeAccess, expiresAt)` — grant read
  and/or write access until `expiresAt` (0 = no expiry). Only the dataset owner.
- `revokeAccess(dataId, user)` — revoke a user's access immediately. Only the
  dataset owner.
- `canRead(dataId, user)` — true if the user owns the data or holds a live
  read grant that has not expired. Read-only.
- `canWrite(dataId, user)` — same, for write access. Read-only.
- `pause()` / `unpause()` — contract owner only.

## Key data

- `Grant` struct: `readAllowed`, `writeAllowed`, `expiresAt` (0 = no expiry),
  `active`.
- `grants` — mapping from dataset id and user address to their grant.
- `dataOwners` — mapping from dataset id to its owner address.

## Events

`DataOwnerSet`, `AccessGranted`, `AccessRevoked`, `Paused`, `Unpaused`.

## Errors

Plain `require` messages: "owner already set", "zero address",
"not data owner", "expiry in past", "paused", "not owner".

## Terms defined

- **Grant** — a recorded permission to read and/or write a dataset.
- **Expiry** — a timestamp after which a grant stops working (0 = never).
- **Revocation** — cancelling a grant immediately, before its expiry.
- **Data owner** — the address recorded as owning a dataset; the only one
  who may grant or revoke access to it.

## Links to other contracts

- **Store (01)** — the datasets this vault guards.
- **Market (07)** — a purchase is recorded there; the seller then grants
  access here.
- **Proof (06)** — challenged providers are checked separately; the vault
  controls who may read in the first place.
