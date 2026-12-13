// Copyright © 2026 Joel Garland / Xgo — All Rights Reserved.
// Do not copy, redistribute or use commercially without permission.
// SPDX-License-Identifier: MIT
// XgoMegaDataMarket — data marketplace for large datasets.
// Original Xgo code. UNAUDITED / EDUCATIONAL ONLY.
// Test on a testnet before any real funds. No security or audit claims.
// No deployment has been made.
//
// Listings sell ACCESS to a dataset, not the bulk data itself: a buyer
// pays the listed price and the purchase is recorded on-chain, after
// which the seller grants access (see XgoMegaDataVault). Prices here
// are demo prices — no real funds should be sent on a live network
// until the contract is audited and the seller is verified.
pragma solidity ^0.8.20;

/// @title XgoMegaDataMarket
/// @notice Listings, purchase and access grants for datasets.
contract XgoMegaDataMarket {
    address public owner;
    bool public paused;

    struct Listing {
        bytes32 dataId;
        address seller;
        uint256 price;
        string description;
        bool active;
        uint256 createdAt;
    }

    mapping(bytes32 => Listing) public listings;
    mapping(bytes32 => mapping(address => bool)) public hasPurchased;

    event Listed(bytes32 indexed dataId, address indexed seller, uint256 price, string description);
    event Delisted(bytes32 indexed dataId, address indexed seller);
    event Purchased(bytes32 indexed dataId, address indexed buyer, uint256 price);
    event Paused(address indexed by);
    event Unpaused(address indexed by);

    modifier onlyOwner() {
        require(msg.sender == owner, "not owner");
        _;
    }
    modifier whenNotPaused() {
        require(!paused, "paused");
        _;
    }

    constructor() {
        owner = msg.sender;
    }

    /// @notice List a dataset for sale at `price` (demo price, in wei).
    function listData(bytes32 dataId, uint256 price, string calldata description) external whenNotPaused {
        require(!listings[dataId].active, "already listed");
        listings[dataId] = Listing({dataId: dataId, seller: msg.sender, price: price, description: description, active: true, createdAt: block.timestamp});
        emit Listed(dataId, msg.sender, price, description);
    }

    /// @notice Remove a listing (seller only).
    function delistData(bytes32 dataId) external whenNotPaused {
        Listing storage l = listings[dataId];
        require(l.active, "not listed");
        require(msg.sender == l.seller, "not seller");
        l.active = false;
        emit Delisted(dataId, msg.sender);
    }

    /// @notice Buy access to a listed dataset. Payment goes to the seller.
    function purchaseData(bytes32 dataId) external payable whenNotPaused {
        Listing storage l = listings[dataId];
        require(l.active, "not listed");
        require(msg.sender != l.seller, "seller cannot buy");
        require(msg.value >= l.price, "not enough paid");
        require(!hasPurchased[dataId][msg.sender], "already purchased");
        hasPurchased[dataId][msg.sender] = true;
        (bool sent, ) = payable(l.seller).call{value: l.price}("");
        require(sent, "payment failed");
        if (msg.value > l.price) {
            (bool refunded, ) = payable(msg.sender).call{value: msg.value - l.price}("");
            require(refunded, "refund failed");
        }
        emit Purchased(dataId, msg.sender, l.price);
    }

    /// @notice Change the price of your own active listing.
    function updatePrice(bytes32 dataId, uint256 newPrice) external whenNotPaused {
        Listing storage l = listings[dataId];
        require(l.active, "not listed");
        require(msg.sender == l.seller, "not seller");
        l.price = newPrice;
    }

    function pause() external onlyOwner {
        paused = true;
        emit Paused(msg.sender);
    }

    function unpause() external onlyOwner {
        paused = false;
        emit Unpaused(msg.sender);
    }
}
