// SPDX-License-Identifier: MIT
pragma solidity ^0.8.17;

import {Script} from "@forge-std/Script.sol";

import {ISmartDirectoryLib} from "../src/interfaces/ISmartDirectoryLib.sol";

contract HelperConfig is Script {
    struct Config {
        address parent1;
        address parent2;
        string contractUri;
        uint8 adminCode;
    }

    Config public activeConfig;

    constructor(ISmartDirectoryLib.AdminCode adminCode) {
        activeConfig = getAnvilConfig(adminCode);
    }

    function getAnvilConfig(ISmartDirectoryLib.AdminCode adminCode) private pure returns (Config memory) {
        return Config({
            parent1: 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266,
            parent2: 0x70997970C51812dc3A010C7d01b50e0d17dc79C8,
            contractUri: "https://www.google.com",
            adminCode: uint8(adminCode)
        });
    }
}
