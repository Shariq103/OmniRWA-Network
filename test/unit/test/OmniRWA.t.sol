// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {Test} from "forge-std/Test.sol";
import {OmniRWA} from "src/OmniRWA.sol";
import {MockV3Aggregator} from "test/mocks/MockV3Aggregator.sol";
import {OracleLib} from "src/library/OracleLib.sol";
import {AggregatorV3Interface} from "@chainlink/contracts/src/v0.8/shared/interfaces/AggregatorV3Interface.sol";

/**
 * @title OmniRWATest
 * @author Mohd Shariq
 * @notice Comprehensive unit test suite for the OmniRWA protocol.
 */
contract OmniRWATest is Test {
    OmniRWA public omniRWA;

    address public owner = makeAddr("owner");
    address public user1 = makeAddr("user1");  
    address public user2 = makeAddr("user2");

    /**
     * @notice Sets up the testing environment before each test case execution.
     */
    function setUp() public {
        omniRWA = new OmniRWA(owner);
    }

    /**
     * @notice Verifies that the initial owner is set correctly upon deployment.
     */
    function testInitialOwner() public view {
        assertEq(omniRWA.owner(), owner);
    }

    /**
     * @notice Tests successful asset registration by the contract owner.
     */
    function testRegisterAsset() public {
        vm.prank(owner);
        omniRWA.registerAsset("Gold", "XAU", address(0x1234567890123456789012345678901234567890));
    }

    /**
     * @notice Ensures non-owners cannot register assets and transactions revert.
     */
    function testRegisterAssetRevertIfNonOwner() public {
        vm.prank(user1);
        vm.expectRevert();
        omniRWA.registerAsset("Silver", "XAG", address(0x1234567890123456789012345678901234567890));
    }

    /**
     * @notice Tests that registering with a zero address price feed triggers a revert.
     */
    function testRegisterAssetRevertIfInvalidAddress() public {
        vm.prank(owner);
        vm.expectRevert(OmniRWA.OmniRWA__InvalidAddress.selector);
        omniRWA.registerAsset("Platinum", "XPT", address(0));
    }

    /**
     * @notice Prevents duplicate asset symbol registrations.
     */
    function testRegisterAssetRevertIfAssetIdInvalid() public {
        vm.prank(owner);
        omniRWA.registerAsset("Gold", "XAU", address(0x1234567890123456789012345678901234567890));

        vm.prank(owner);
        vm.expectRevert(OmniRWA.OmniRWA__AssetAlreadyRegistered.selector);
        omniRWA.registerAsset("Gold Duplicate", "XAU", address(0x1234567890123456789012345678901234567890));
    }

    /**
     * @notice Ensures querying an unregistered asset reverts with proper error.
     */
    function testGetLatestPriceRevertIfAssetNotFound() public {
        vm.expectRevert(OmniRWA.OmniRWA__AssetNotFound.selector);
        omniRWA.getLatestPrice(keccak256(abi.encodePacked("XAU")));
    }

    /**
     * @notice Verifies that querying a deactivated asset reverts.
     */
    function testGetLatestPriceRevertIfAssetNotActive() public {
        vm.prank(owner);
        omniRWA.registerAsset("Gold", "XAU", address(0x1234567890123456789012345678901234567890));

        bytes32 assetId = keccak256(abi.encodePacked("XAU"));
        
        vm.prank(owner);
        omniRWA.setAssetStatus(assetId, false); 

        vm.expectRevert(OmniRWA.OmniRWA__AssetNotActive.selector);
        omniRWA.getLatestPrice(assetId);
    }

    /**
     * @notice Tests successful price retrieval using a mock Chainlink price feed.
     */
    function testGetLatestPriceSuccessfully() public {
        uint8 decimals = 8;
        int256 initialPrice = 2000e8;
        MockV3Aggregator mockAggregator = new MockV3Aggregator(decimals, initialPrice);

        vm.prank(owner);
        omniRWA.registerAsset("Gold", "XAU", address(mockAggregator));

        bytes32 assetId = keccak256(abi.encodePacked("XAU"));
        uint256 price = omniRWA.getLatestPrice(assetId);

        assertEq(price, uint256(initialPrice));
    }

    /**
     * @notice Tests that price retrieval reverts if the oracle data becomes stale.
     */
    function testGetLatestPriceRevertIfStalePrice() public {
        uint8 decimals = 8;
        int256 initialPrice = 2000e8;
        MockV3Aggregator mockAggregator = new MockV3Aggregator(decimals, initialPrice);

        vm.prank(owner);
        omniRWA.registerAsset("Gold", "XAU", address(mockAggregator));

        bytes32 assetId = keccak256(abi.encodePacked("XAU"));

        warpTimeAndCheckStale(mockAggregator, assetId);
    }

    /**
     * @dev Internal helper function to fast-forward blockchain time past the oracle timeout limit.
     */
    function warpTimeAndCheckStale(MockV3Aggregator /* mockAggregator */, bytes32 assetId) internal {
        vm.warp(block.timestamp + 3 hours + 1 seconds);

        vm.expectRevert(); 
        omniRWA.getLatestPrice(assetId);
    }

    /**
     * @notice Validates the OracleLib library timeout constant function.
     */
    function testOracleLibTimeout() public view {
        uint256 timeout = OracleLib.getTimeout(AggregatorV3Interface(address(0)));
        assertEq(timeout, 3 hours);
    }
}