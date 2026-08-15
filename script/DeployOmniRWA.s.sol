// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {Script} from "forge-std/Script.sol";
import {OmniRWA} from "../src/OmniRWA.sol";

contract DeployOmniRWA is Script {
    function run() external {
        // Start broadcasting transactions to the network
        vm.startBroadcast();

        // Deploy the OmniRWA contract with the deployer's address as the initial owner
        OmniRWA omniRWA = new OmniRWA(msg.sender);

        // Stop broadcasting transactions
        vm.stopBroadcast();
    }
}