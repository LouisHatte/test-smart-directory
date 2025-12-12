// SPDX-License-Identifier: MIT
pragma solidity ^0.8.17;

import {Test} from "forge-std/Test.sol";

import {DeploySmartDirectory} from "../../script/DeploySmartDirectory.s.sol";
import {SmartDirectory} from "../../src/SmartDirectory.sol";
import {ISmartDirectoryLib} from "../../src/interfaces/ISmartDirectoryLib.sol";

contract SmartDirectoryTest is Test {
    DeploySmartDirectory deployer;
    SmartDirectory smartDirectory;

    function setUp() external {
        deployer = new DeploySmartDirectory();
        smartDirectory = deployer.run();
    }

    // ============================== Constructor ==============================

    function test_constructorIsCorrect() external view {
        assertEq(smartDirectory.getParent1(), 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266);
        assertEq(smartDirectory.getParent2(), 0x70997970C51812dc3A010C7d01b50e0d17dc79C8);
        assertEq(smartDirectory.getContractUri(), "https://www.google.com");
        assertEq(uint8(smartDirectory.getAdminCode()), 1);

        assertEq(smartDirectory.version(), "SD 1.09SDL 1.17");
        assertEq(uint8(smartDirectory.getActivationCode()), 0);
        assertEq(uint8(smartDirectory.getContractType()), 42);
    }
}

// ╭------------------------------------------------------+------------╮
// | Method                                               | Identifier |
// +===================================================================+
// | createReference(address,string,string,string,string) | 85d6668c   |
// |------------------------------------------------------+------------|
// | createRegistrant(address)                            | 093a1eed   |
// |------------------------------------------------------+------------|
// | disableRegistrant(address)                           | a92871f0   |
// |------------------------------------------------------+------------|
// | getDisabledRegistrants()                             | ab0f236a   |
// |------------------------------------------------------+------------|
// | getReference(address)                                | 41d57616   |
// |------------------------------------------------------+------------|
// | getReferenceLastStatusIndex(address)                 | 1edc4169   |
// |------------------------------------------------------+------------|
// | getReferenceStatus(address)                          | 72724da7   |
// |------------------------------------------------------+------------|
// | getReferenceStatusAtIndex(address,uint256)           | 7d5053a5   |
// |------------------------------------------------------+------------|
// | getReferencesLists(address)                          | 080ad4ba   |
// |------------------------------------------------------+------------|
// | getRegistrantAtIndex(uint256)                        | 3bfcb975   |
// |------------------------------------------------------+------------|
// | getRegistrantIndex(address)                          | e065b13c   |
// |------------------------------------------------------+------------|
// | getRegistrantLastIndex()                             | eb094a42   |
// |------------------------------------------------------+------------|
// | getRegistrantReferencesCount(address)                | e052c03e   |
// |------------------------------------------------------+------------|
// | getRegistrantUri(address)                            | 5e49960f   |
// |------------------------------------------------------+------------|
// | isValidRegistrant(address)                           | 52de1008   |
// |------------------------------------------------------+------------|
// | setActivationCode(uint8)                             | 9dcc85d3   |
// |------------------------------------------------------+------------|
// | updateReferenceStatus(address,string)                | c2a18aae   |
// |------------------------------------------------------+------------|
// | updateRegistrantUri(string)                          | 8aef636e   |
// ╰------------------------------------------------------+------------╯
