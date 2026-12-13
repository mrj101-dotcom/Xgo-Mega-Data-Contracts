# Data Market — XgoMegaDataMarket

- **Contract:** XgoMegaDataMarket
- **File:** `contracts/07-XgoMegaDataMarket.sol`
- **Purpose in plain English:** A data marketplace. Listings sell *access* to
  a dataset, not the bulk data itself: a buyer pays the listed price, the
  payment goes to the seller (overpayment is refunded), and the purchase is
  recorded on-chain — after which the seller grants access (see the Vault).
  Prices here are demo prices; no real funds should be sent on a live network
  until the contract is audited and the seller is verified.

## Key functions

- `listData(dataId, price, description)` — list a dataset for sale at `price`
  (in wei) with a description. Fails if already listed.
- `delistData(dataId)` — remove a listing. Seller only.
- `purchaseData(dataId)` — buy access to a listed dataset. Payable. Pays the
  seller the listed price, refunds any overpayment, records the purchase.
  The seller cannot buy their own listing, and a buyer cannot buy twice.
- `updatePrice(dataId, newPrice)` — change the price of your own active listing.
- `pause()` / `unpause()` — contract owner only.

## Key data

- `Listing` struct: `dataId`, `seller`, `price`, `description`, `active`,
  `createdAt`.
- `listings` — mapping from dataset id to its listing.
- `hasPurchased` — mapping from dataset id and buyer address to whether they
  have purchased.

## Events

`Listed`, `Delisted`, `Purchased`, `Paused`, `Unpaused`.

## Errors

Plain `require` messages: "already listed", "not listed", "not seller",
"seller cannot buy", "not enough paid", "already purchased",
"payment failed", "refund failed", "paused", "not owner".

## Terms defined

- **Listing** — a dataset offered for sale, with a price and description.
- **Demo price** — a price in wei used for testing; not a real-world price.
- **Purchase** — a paid, on-chain record that a buyer bought access; access
  itself is granted separately by the seller in the Vault.
- **Overpayment refund** — any amount paid above the price is sent back.

## Links to other contracts

- **Vault (02)** — the seller grants access there after a purchase here.
- **Index (03)** — buyers discover datasets through the index.
- **Store (01)** — the dataset being sold is registered there.
