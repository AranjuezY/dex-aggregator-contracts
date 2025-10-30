// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script, console2} from "forge-std/Script.sol";
import {DexAggregator} from "../src/DexAggregator.sol";

address constant UNISWAP_V2_ROUTER = 0x7a250d5630B4cF539739dF2C5dAcb4c659F2488D; // Example: Ethereum V2 Router

contract DeployAggregator is Script {
    function run() public returns (DexAggregator aggregator) {

        vm.startBroadcast(); 

        aggregator = new DexAggregator();
        console2.log("DexAggregator deployed at:", address(aggregator));

        aggregator.addRouter(UNISWAP_V2_ROUTER);
        console2.log("Router set to:", UNISWAP_V2_ROUTER);

        vm.stopBroadcast();
        
        return aggregator;
    }
}