// SPDX-License-Identifier: MIT
pragma solidity ^0.8.17;

import {Script} from "forge-std/Script.sol";

import {HelperConfig} from "./HelperConfig.s.sol";
import {SmartDirectory} from "../src/SmartDirectory.sol";

contract DeploySmartDirectory is Script {
    function run() external returns (SmartDirectory smartDirectory) {
        HelperConfig helperConfig = new HelperConfig();
        (address parent1, address parent2, string memory contractUri, uint8 adminCode) = helperConfig.activeConfig();

        vm.startBroadcast();
        smartDirectory = new SmartDirectory(parent1, parent2, contractUri, adminCode);
        vm.stopBroadcast();

        return smartDirectory;
    }
}
