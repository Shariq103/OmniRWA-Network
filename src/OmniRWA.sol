// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {AggregatorV3Interface} from "@chainlink/contracts/src/v0.8/shared/interfaces/AggregatorV3Interface.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {OracleLib} from "./library/OracleLib.sol";

/**
 * @title OmniRWA
 * @author Mohd Shariq
 * @notice This contract tracks Real-World Asset (RWA) prices securely using Chainlink Oracles.
 * @dev Inherits OpenZeppelin's Ownable for administrative access control and uses OracleLib for stale price safety.
 */
contract OmniRWA is Ownable {
    using OracleLib for AggregatorV3Interface;

    // Custom errors for gas efficiency and explicit failure states
    error OmniRWA__InvalidAddress();
    error OmniRWA__AssetAlreadyRegistered();
    error OmniRWA__AssetNotFound();
    error OmniRWA__AssetNotActive();

    // Struct to store asset metadata and oracle configurations
    struct Asset {
        string name;
        string symbol;
        address priceFeed;
        bool isActive;
    }

    // Mapping from unique asset identifier (keccak256 hash of symbol) to Asset struct
    mapping(bytes32 => Asset) public assets;

    // Event emitted when a new RWA asset is successfully registered
    event AssetRegistered(bytes32 indexed assetId, string name, string symbol, address priceFeed);

    /**
     * @notice Initializes the contract and sets the initial owner.
     * @param initialOwner The address of the contract administrator.
     */
    constructor(address initialOwner) Ownable(initialOwner) {}

    /**
     * @notice Registers a new Real-World Asset with its corresponding Chainlink price feed.
     * @param name The descriptive name of the asset (e.g., "Gold").
     * @param symbol The ticker symbol of the asset (e.g., "XAU").
     * @param priceFeed The Chainlink price feed contract address for the asset.
     */
    function registerAsset(string memory name, string memory symbol, address priceFeed) external onlyOwner {
        if (priceFeed == address(0)) {
            revert OmniRWA__InvalidAddress();
        }

        bytes32 assetId = keccak256(abi.encodePacked(symbol));
        if (assets[assetId].priceFeed != address(0)) {
            revert OmniRWA__AssetAlreadyRegistered();
        }

        assets[assetId] = Asset({
            name: name,
            symbol: symbol,
            priceFeed: priceFeed,
            isActive: true
        });

        emit AssetRegistered(assetId, name, symbol, priceFeed);
    }

    /**
     * @notice Fetches the latest verified price for a registered asset.
     * @param assetId The unique bytes32 hash identifier of the asset.
     * @return uint256 The latest price returned by the Chainlink oracle.
     */
    function getLatestPrice(bytes32 assetId) public view returns (uint256) {
        Asset memory asset = assets[assetId];

        if (asset.priceFeed == address(0)) {
            revert OmniRWA__AssetNotFound();
        }
        if (!asset.isActive) {
            revert OmniRWA__AssetNotActive();
        }

        AggregatorV3Interface priceFeedContract = AggregatorV3Interface(asset.priceFeed);

        // Fetch price securely using OracleLib to prevent stale data exploitation
        (, int256 price,,,) = priceFeedContract.staleCheckLatestRoundData();

        return uint256(price);
    }

    /**
     * @notice Allows the owner to activate or deactivate an asset feed.
     * @param assetId The unique bytes32 hash identifier of the asset.
     * @param isActive Boolean flag representing the active state.
     */
    function setAssetStatus(bytes32 assetId, bool isActive) external onlyOwner {
        assets[assetId].isActive = isActive;
    }
}