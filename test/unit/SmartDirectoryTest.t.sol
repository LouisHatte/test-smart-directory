// SPDX-License-Identifier: MIT
pragma solidity ^0.8.17;

import {Test} from "@forge-std/Test.sol";

import {DeploySmartDirectory} from "../../script/DeploySmartDirectory.s.sol";
import {SmartDirectory} from "../../src/SmartDirectory.sol";
import {SmartDirectoryLib} from "../../src/SmartDirectoryLib.sol";
import {ISmartDirectoryLib} from "../../src/interfaces/ISmartDirectoryLib.sol";

contract SmartDirectoryTest is Test {
    address private constant PARENT_1 = 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266;
    address private constant PARENT_2 = 0x70997970C51812dc3A010C7d01b50e0d17dc79C8;
    string private constant CONTRACT_URI = "https://www.contract-uri.com";

    string private constant REFERANT_URI = "https://www.referant-uri.com";

    string private constant PROJECT_ID_1 = "id-1";
    string private constant PROJECT_ID_2 = "id-2";
    string private constant REFERENCE_TYPE = "ERC20";
    string private constant REFERENCE_VERSION = "v1.0.0";
    string private constant REFERENCE_STATUS = "active";
    string private constant NEW_REFERENCE_STATUS = "paused";

    address private USER_1 = makeAddr("USER_1");
    address private USER_2 = makeAddr("USER_2");
    address private REFERENCE_ADDRESS_1 = makeAddr("REFERENCE_ADDRESS_1");
    address private REFERENCE_ADDRESS_2 = makeAddr("REFERENCE_ADDRESS_2");

    DeploySmartDirectory deployer;
    SmartDirectory privateSmartDirectory;
    SmartDirectory publicSmartDirectory;

    function setUp() external {
        deployer = new DeploySmartDirectory();
        privateSmartDirectory = deployer.run(ISmartDirectoryLib.AdminCode.parentsAuthorized);
        publicSmartDirectory = deployer.run(ISmartDirectoryLib.AdminCode.selfDeclaration);
    }

    // ============================== MODIFIERS ==============================

    modifier activateSmartDirectory(address parent, SmartDirectory smartDirectory) {
        vm.prank(parent);
        smartDirectory.setActivationCode(ISmartDirectoryLib.ActivationCode.active);
        _;
    }

    // ============================== CONSTRUCTOR ==============================

    function test_parent1MustNotBeAddressZero() external {
        vm.expectRevert("Parent1 must not be address 0");
        new SmartDirectory(address(0), PARENT_2, CONTRACT_URI, uint8(ISmartDirectoryLib.AdminCode.parentsAuthorized));
    }

    function test_parent2MustNotBeAddressZero() external {
        vm.expectRevert("Parent2 must not be address 0");
        new SmartDirectory(PARENT_1, address(0), CONTRACT_URI, uint8(ISmartDirectoryLib.AdminCode.parentsAuthorized));
    }

    function test_parent1AndParent2MustBeDifferent() external {
        vm.expectRevert("Parent1 and Parent2 must be different addresses");
        new SmartDirectory(PARENT_1, PARENT_1, CONTRACT_URI, uint8(ISmartDirectoryLib.AdminCode.parentsAuthorized));
    }

    function test_AdminCodeMustBeLessThanTwo() external {
        vm.expectRevert("adminCode value too large");
        new SmartDirectory(PARENT_1, PARENT_2, CONTRACT_URI, 2);
    }

    function test_constructorIsOk() external {
        vm.expectEmit(true, true, false, true);
        emit SmartDirectoryLib.SmartDirectoryCreated(PARENT_1, PARENT_2, block.timestamp);
        SmartDirectory smartDirectory =
            new SmartDirectory(PARENT_1, PARENT_2, CONTRACT_URI, uint8(ISmartDirectoryLib.AdminCode.parentsAuthorized));

        assertEq(smartDirectory.version(), "SD 1.09SDL 1.17");
        assertEq(uint8(smartDirectory.getContractType()), 42);

        assertEq(smartDirectory.getParent1(), PARENT_1);
        assertEq(smartDirectory.getParent2(), PARENT_2);
        assertEq(smartDirectory.getContractUri(), CONTRACT_URI);

        assertEq(uint8(smartDirectory.getActivationCode()), uint8(ISmartDirectoryLib.ActivationCode.pending));
        assertEq(uint8(smartDirectory.getAdminCode()), uint8(ISmartDirectoryLib.AdminCode.parentsAuthorized));
    }

    // ============================== ACTIVATION CODE ==============================

    function test_onlyParentsCanModifyTheActivationCode() external {
        vm.expectRevert("unauthorized access: only a parent may call this function");
        vm.prank(USER_1);
        privateSmartDirectory.setActivationCode(ISmartDirectoryLib.ActivationCode.active);
    }

    function test_cannotModifyActivationCodeWhenClosed() external {
        vm.prank(PARENT_1);
        privateSmartDirectory.setActivationCode(ISmartDirectoryLib.ActivationCode.closed);

        vm.expectRevert("SmartDirectory activation code cannot be modified");
        vm.prank(PARENT_1);
        privateSmartDirectory.setActivationCode(ISmartDirectoryLib.ActivationCode.active);
    }

    function test_cannotSetActivationCodeToPending() external {
        vm.expectRevert("invalid activation value");
        vm.prank(PARENT_1);
        privateSmartDirectory.setActivationCode(ISmartDirectoryLib.ActivationCode.pending);
    }

    function test_setActivationCodeFromPrendingToActiveIsOk() external {
        vm.expectEmit(true, false, false, true);
        emit SmartDirectoryLib.SmartDirectoryActivationUpdated(
            PARENT_1, ISmartDirectoryLib.ActivationCode.active, block.timestamp
        );
        vm.prank(PARENT_1);
        privateSmartDirectory.setActivationCode(ISmartDirectoryLib.ActivationCode.active);
    }

    function test_setActivationCodeFromPrendingToClosedIsOk() external {
        vm.expectEmit(true, false, false, true);
        emit SmartDirectoryLib.SmartDirectoryActivationUpdated(
            PARENT_1, ISmartDirectoryLib.ActivationCode.closed, block.timestamp
        );
        vm.prank(PARENT_1);
        privateSmartDirectory.setActivationCode(ISmartDirectoryLib.ActivationCode.closed);
    }

    function test_setActivationCodeFromActiveToClosedIsOk() external {
        vm.prank(PARENT_1);
        privateSmartDirectory.setActivationCode(ISmartDirectoryLib.ActivationCode.active);

        vm.expectEmit(true, false, false, true);
        emit SmartDirectoryLib.SmartDirectoryActivationUpdated(
            PARENT_1, ISmartDirectoryLib.ActivationCode.closed, block.timestamp
        );
        vm.prank(PARENT_1);
        privateSmartDirectory.setActivationCode(ISmartDirectoryLib.ActivationCode.closed);
    }

    // ============================== CREATE REGISTRANT ==============================

    function test_mustBeAParentToCreateARegistrant() external {
        vm.expectRevert("unauthorized access: only a parent may call this function");
        vm.prank(USER_1);
        privateSmartDirectory.createRegistrant(USER_1);
    }

    function test_smartDirectoryMustBeInActiveModeToCreateARegistrant() external {
        vm.expectRevert("SmartDirectory is not active");
        vm.prank(PARENT_1);
        privateSmartDirectory.createRegistrant(USER_1);
    }

    function test_smartDirectoryMustBeInParentsAuthorizedModeToCreateARegistrantManually()
        external
        activateSmartDirectory(PARENT_1, publicSmartDirectory)
    {
        vm.expectRevert("in selfDeclaration mode, just create a reference, registrant will be create from msg.sender");
        vm.prank(PARENT_1);
        publicSmartDirectory.createRegistrant(USER_1);
    }

    function test_newRegistrantAddedMustBeUnknown() external activateSmartDirectory(PARENT_1, privateSmartDirectory) {
        vm.prank(PARENT_1);
        privateSmartDirectory.createRegistrant(USER_1);

        vm.expectRevert("registrant already known");
        vm.prank(PARENT_1);
        privateSmartDirectory.createRegistrant(USER_1);
    }

    function test_createRegistrantIsOk() external activateSmartDirectory(PARENT_1, privateSmartDirectory) {
        vm.expectEmit(true, false, false, true);
        emit SmartDirectoryLib.RegistrantCreated(USER_1, PARENT_1, block.timestamp);
        vm.prank(PARENT_1);
        privateSmartDirectory.createRegistrant(USER_1);

        uint256 registrantIndex = privateSmartDirectory.getRegistrantIndex(USER_1);
        (address registrant, string memory uri) = privateSmartDirectory.getRegistrantAtIndex(registrantIndex);
        string memory uri_ = privateSmartDirectory.getRegistrantUri(registrant);
        uint256 registrantReferencesCount = privateSmartDirectory.getRegistrantReferencesCount(registrant);
        uint256 registrantLastIndex = privateSmartDirectory.getRegistrantLastIndex();
        bool registrantShouldBeValid = privateSmartDirectory.isValidRegistrant(USER_1);
        bool registrantShouldNotBeValid = privateSmartDirectory.isValidRegistrant(USER_2);

        assertEq(registrantIndex, 1);
        assertEq(registrant, USER_1);
        assertEq(uri, "");
        assertEq(uri_, "");
        assertEq(registrantReferencesCount, 0);
        assertEq(registrantLastIndex, 1);
        assertEq(registrantShouldBeValid, true);
        assertEq(registrantShouldNotBeValid, false);
    }

    // ============================== UPDATE REGISTRANT ==============================

    function test_smartDirectoryMustBeInActiveModeToUpdateRegistrantUri()
        external
        activateSmartDirectory(PARENT_1, privateSmartDirectory)
    {
        vm.startPrank(PARENT_1);
        privateSmartDirectory.createRegistrant(USER_1);
        privateSmartDirectory.setActivationCode(ISmartDirectoryLib.ActivationCode.closed);
        vm.stopPrank();

        vm.expectRevert("SmartDirectory is not active");
        privateSmartDirectory.updateRegistrantUri(REFERANT_URI);
    }

    function test_onlyTheRegistrantCanModifyHisUri() external activateSmartDirectory(PARENT_1, privateSmartDirectory) {
        vm.prank(PARENT_1);
        privateSmartDirectory.createRegistrant(USER_1);

        vm.expectRevert("unknown registrant");
        vm.prank(USER_2);
        privateSmartDirectory.updateRegistrantUri(REFERANT_URI);
    }

    function test_updateRegistrantUriIsOk() external activateSmartDirectory(PARENT_1, privateSmartDirectory) {
        vm.prank(PARENT_1);
        privateSmartDirectory.createRegistrant(USER_1);

        vm.expectEmit(true, true, false, true);
        emit SmartDirectoryLib.RegistrantUriUpdated(USER_1, REFERANT_URI, block.timestamp);
        vm.prank(USER_1);
        bool isSuccess = privateSmartDirectory.updateRegistrantUri(REFERANT_URI);

        (address registrant, string memory uri) = privateSmartDirectory.getRegistrantAtIndex(1);

        assertEq(isSuccess, true);
        assertEq(registrant, USER_1);
        assertEq(uri, REFERANT_URI);
    }

    // ============================== DISABLE REGISTRANT ==============================

    function test_mustBeAParentToDisableARegistrant() external activateSmartDirectory(PARENT_1, privateSmartDirectory) {
        vm.prank(PARENT_1);
        privateSmartDirectory.createRegistrant(USER_1);

        vm.expectRevert("unauthorized access: only a parent may call this function");
        vm.prank(USER_2);
        privateSmartDirectory.disableRegistrant(USER_1);
    }

    function test_smartDirectoryMustBeInActiveModeToDisableARegistrant()
        external
        activateSmartDirectory(PARENT_1, privateSmartDirectory)
    {
        vm.startPrank(PARENT_1);
        privateSmartDirectory.createRegistrant(USER_1);
        privateSmartDirectory.setActivationCode(ISmartDirectoryLib.ActivationCode.closed);
        vm.stopPrank();

        vm.expectRevert("SmartDirectory is not active");
        vm.prank(PARENT_1);
        privateSmartDirectory.disableRegistrant(USER_1);
    }

    function test_smartDirectoryMustBeInParentsAuthorizedModeToDisableARegistrant()
        external
        activateSmartDirectory(PARENT_1, publicSmartDirectory)
    {
        vm.prank(USER_1);
        publicSmartDirectory.createReference(
            REFERENCE_ADDRESS_1, PROJECT_ID_1, REFERENCE_TYPE, REFERENCE_VERSION, REFERENCE_STATUS
        );

        vm.expectRevert("SmartDirectory must be in parentsAuthorized mode");
        vm.prank(PARENT_1);
        publicSmartDirectory.disableRegistrant(USER_1);
    }

    function test_cannotDisableUnknownRegistrant() external activateSmartDirectory(PARENT_1, privateSmartDirectory) {
        vm.expectRevert("Registrant not found or disabled");
        vm.prank(PARENT_1);
        privateSmartDirectory.disableRegistrant(USER_1);
    }

    function test_cannotDisableDisabledRegistrant() external activateSmartDirectory(PARENT_1, privateSmartDirectory) {
        vm.startPrank(PARENT_1);
        privateSmartDirectory.createRegistrant(USER_1);
        privateSmartDirectory.disableRegistrant(USER_1);
        vm.stopPrank();

        vm.expectRevert("Registrant not found or disabled");
        vm.prank(PARENT_1);
        privateSmartDirectory.disableRegistrant(USER_1);
    }

    function test_disableRegistrantIsOk() external activateSmartDirectory(PARENT_1, privateSmartDirectory) {
        vm.prank(PARENT_1);
        privateSmartDirectory.createRegistrant(USER_1);

        vm.expectEmit(true, false, false, true);
        emit SmartDirectoryLib.RegistrantDisabled(USER_1, block.timestamp);
        vm.prank(PARENT_1);
        privateSmartDirectory.disableRegistrant(USER_1);

        // Bad behaviour, it reverts only because it's trying to fetch the URI at a wrong location
        // Maybe the combination of a referant list with a referantData mapping is not the best solutuion
        vm.expectRevert("unknown registrant");
        (address registrant,) = privateSmartDirectory.getRegistrantAtIndex(1);
        uint256 registrantIndex = privateSmartDirectory.getRegistrantIndex(registrant);

        assertEq(registrantIndex, 0);
    }

    function test_getDisabledRegistrantsIsOk() external activateSmartDirectory(PARENT_1, privateSmartDirectory) {
        vm.startPrank(PARENT_1);
        privateSmartDirectory.createRegistrant(USER_1);
        privateSmartDirectory.createRegistrant(USER_2);
        privateSmartDirectory.disableRegistrant(USER_1);
        privateSmartDirectory.disableRegistrant(USER_2);
        vm.stopPrank();

        address[] memory disabledRegistrants = privateSmartDirectory.getDisabledRegistrants();

        assertEq(disabledRegistrants.length, 2);
        assertEq(disabledRegistrants[0], USER_1);
        assertEq(disabledRegistrants[1], USER_2);
    }

    // ============================== CREATE REFERENCE (parentsAuthorized) ==============================

    function test_unknownRegistrantCannotCreateReference()
        external
        activateSmartDirectory(PARENT_1, privateSmartDirectory)
    {
        vm.expectRevert("unknown or disabled registrant");
        vm.prank(USER_1);
        privateSmartDirectory.createReference(
            REFERENCE_ADDRESS_1, PROJECT_ID_1, REFERENCE_TYPE, REFERENCE_VERSION, REFERENCE_STATUS
        );
    }

    function test_disabledRegistrantCannotCreateReference()
        external
        activateSmartDirectory(PARENT_1, privateSmartDirectory)
    {
        vm.startPrank(PARENT_1);
        privateSmartDirectory.createRegistrant(USER_1);
        privateSmartDirectory.disableRegistrant(USER_1);
        vm.stopPrank();

        vm.expectRevert("unknown or disabled registrant");
        vm.prank(USER_1);
        privateSmartDirectory.createReference(
            REFERENCE_ADDRESS_1, PROJECT_ID_1, REFERENCE_TYPE, REFERENCE_VERSION, REFERENCE_STATUS
        );
    }

    // ============================== CREATE REFERENCE (selfDeclaration) ==============================

    function test_createReferenceWithSelfDeclarationModeIsOk()
        external
        activateSmartDirectory(PARENT_1, publicSmartDirectory)
    {
        vm.prank(USER_1);
        bool isSuccess = publicSmartDirectory.createReference(
            REFERENCE_ADDRESS_1, PROJECT_ID_1, REFERENCE_TYPE, REFERENCE_VERSION, REFERENCE_STATUS
        );

        uint256 registrantIndex = publicSmartDirectory.getRegistrantIndex(USER_1);
        (address registrant, string memory uri) = publicSmartDirectory.getRegistrantAtIndex(registrantIndex);
        (
            address registrantAddress,
            uint256 registrantIndex_,
            address referenceAddress,
            string memory projectId,
            string memory referenceType,
            string memory referenceVersion,
            string memory status,
            uint256 timeStamp
        ) = publicSmartDirectory.getReference(REFERENCE_ADDRESS_1);

        assertEq(isSuccess, true);

        assertEq(registrant, USER_1);
        assertEq(uri, "");

        assertEq(registrantAddress, USER_1);
        assertEq(registrantIndex, 1);
        assertEq(registrantIndex_, 1);
        assertEq(referenceAddress, REFERENCE_ADDRESS_1);
        assertEq(projectId, PROJECT_ID_1);
        assertEq(referenceType, REFERENCE_TYPE);
        assertEq(referenceVersion, REFERENCE_VERSION);
        assertEq(status, REFERENCE_STATUS);
        assertEq(timeStamp, block.timestamp);

        vm.prank(USER_1);
        isSuccess = publicSmartDirectory.createReference(
            REFERENCE_ADDRESS_2, PROJECT_ID_2, REFERENCE_TYPE, REFERENCE_VERSION, REFERENCE_STATUS
        );

        (address[] memory referenceAddressesList, string[] memory projectIDsList) =
            publicSmartDirectory.getReferencesLists(USER_1);

        assertEq(isSuccess, true);

        assertEq(referenceAddressesList.length, 2);
        assertEq(projectIDsList.length, 2);
        assertEq(referenceAddressesList[0], REFERENCE_ADDRESS_1);
        assertEq(referenceAddressesList[1], REFERENCE_ADDRESS_2);
        assertEq(projectIDsList[0], PROJECT_ID_1);
        assertEq(projectIDsList[1], PROJECT_ID_2);
    }

    // ============================== CREATE REFERENCE ==============================

    function test_referenceAddressCannotBeZero() external activateSmartDirectory(PARENT_1, privateSmartDirectory) {
        vm.prank(PARENT_1);
        privateSmartDirectory.createRegistrant(USER_1);

        vm.expectRevert("reference must not be address 0");
        vm.prank(USER_1);
        privateSmartDirectory.createReference(
            address(0), PROJECT_ID_1, REFERENCE_TYPE, REFERENCE_VERSION, REFERENCE_STATUS
        );
    }

    function test_newReferenceAddressMustBeUnknown() external activateSmartDirectory(PARENT_1, privateSmartDirectory) {
        vm.prank(PARENT_1);
        privateSmartDirectory.createRegistrant(USER_1);

        vm.startPrank(USER_1);
        privateSmartDirectory.createReference(
            REFERENCE_ADDRESS_1, PROJECT_ID_1, REFERENCE_TYPE, REFERENCE_VERSION, REFERENCE_STATUS
        );
        vm.expectRevert("reference already known");
        privateSmartDirectory.createReference(
            REFERENCE_ADDRESS_1, PROJECT_ID_1, REFERENCE_TYPE, REFERENCE_VERSION, REFERENCE_STATUS
        );
        vm.stopPrank();
    }

    function test_createReferenceIsOk() external activateSmartDirectory(PARENT_1, privateSmartDirectory) {
        vm.prank(PARENT_1);
        privateSmartDirectory.createRegistrant(USER_1);

        vm.expectEmit(true, true, false, true);
        emit SmartDirectoryLib.ReferenceCreated(USER_1, REFERENCE_ADDRESS_1, block.timestamp);
        vm.prank(USER_1);
        privateSmartDirectory.createReference(
            REFERENCE_ADDRESS_1, PROJECT_ID_1, REFERENCE_TYPE, REFERENCE_VERSION, REFERENCE_STATUS
        );

        (
            address registrantAddress,
            uint256 registrantIndex,
            address referenceAddress,
            string memory projectId,
            string memory referenceType,
            string memory referenceVersion,
            string memory status,
            uint256 timeStamp
        ) = privateSmartDirectory.getReference(REFERENCE_ADDRESS_1);
        uint256 lastStatusIndex = privateSmartDirectory.getReferenceLastStatusIndex(REFERENCE_ADDRESS_1);
        (string memory status_, uint256 timeStamp_) =
            privateSmartDirectory.getReferenceStatusAtIndex(REFERENCE_ADDRESS_1, 1);
        (string memory status__, uint256 timeStamp__) = privateSmartDirectory.getReferenceStatus(REFERENCE_ADDRESS_1);
        (address[] memory referenceAddressesList, string[] memory projectIDsList) =
            privateSmartDirectory.getReferencesLists(USER_1);

        assertEq(registrantAddress, USER_1);
        assertEq(registrantIndex, 1);
        assertEq(referenceAddress, REFERENCE_ADDRESS_1);
        assertEq(projectId, PROJECT_ID_1);
        assertEq(referenceType, REFERENCE_TYPE);
        assertEq(referenceVersion, REFERENCE_VERSION);
        assertEq(status, REFERENCE_STATUS);
        assertEq(timeStamp, block.timestamp);

        assertEq(lastStatusIndex, 1);
        assertEq(status_, REFERENCE_STATUS);
        assertEq(timeStamp_, block.timestamp);
        assertEq(status__, REFERENCE_STATUS);
        assertEq(timeStamp__, block.timestamp);

        assertEq(referenceAddressesList.length, 1);
        assertEq(projectIDsList.length, 1);
        assertEq(referenceAddressesList[0], REFERENCE_ADDRESS_1);
        assertEq(projectIDsList[0], PROJECT_ID_1);
    }

    // ============================== UPDATE REFERENCE ==============================

    function test_smartDirectoryMustBeInActiveModeToUpdateReferenceStatus()
        external
        activateSmartDirectory(PARENT_1, privateSmartDirectory)
    {
        vm.prank(PARENT_1);
        privateSmartDirectory.createRegistrant(USER_1);

        vm.prank(USER_1);
        privateSmartDirectory.createReference(
            REFERENCE_ADDRESS_1, PROJECT_ID_1, REFERENCE_TYPE, REFERENCE_VERSION, REFERENCE_STATUS
        );

        vm.prank(PARENT_1);
        privateSmartDirectory.setActivationCode(ISmartDirectoryLib.ActivationCode.closed);

        vm.expectRevert("SmartDirectory is not active");
        vm.prank(USER_1);
        privateSmartDirectory.updateReferenceStatus(REFERENCE_ADDRESS_1, NEW_REFERENCE_STATUS);
    }

    function test_mustBeAKnownRegistrantToUpdateReferenceStatus()
        external
        activateSmartDirectory(PARENT_1, privateSmartDirectory)
    {
        vm.prank(PARENT_1);
        privateSmartDirectory.createRegistrant(USER_1);

        vm.prank(USER_1);
        privateSmartDirectory.createReference(
            REFERENCE_ADDRESS_1, PROJECT_ID_1, REFERENCE_TYPE, REFERENCE_VERSION, REFERENCE_STATUS
        );

        vm.expectRevert("unknown or disabled registrant");
        vm.prank(USER_2);
        privateSmartDirectory.updateReferenceStatus(REFERENCE_ADDRESS_1, NEW_REFERENCE_STATUS);
    }

    function test_mustBeAValidRegistrantToUpdateReferenceStatus()
        external
        activateSmartDirectory(PARENT_1, privateSmartDirectory)
    {
        vm.prank(PARENT_1);
        privateSmartDirectory.createRegistrant(USER_1);

        vm.prank(USER_1);
        privateSmartDirectory.createReference(
            REFERENCE_ADDRESS_1, PROJECT_ID_1, REFERENCE_TYPE, REFERENCE_VERSION, REFERENCE_STATUS
        );

        vm.prank(PARENT_1);
        privateSmartDirectory.disableRegistrant(USER_1);

        vm.expectRevert("unknown or disabled registrant");
        vm.prank(USER_1);
        privateSmartDirectory.updateReferenceStatus(REFERENCE_ADDRESS_1, NEW_REFERENCE_STATUS);
    }

    function test_referenceMustExistToUpdateReferenceStatus()
        external
        activateSmartDirectory(PARENT_1, privateSmartDirectory)
    {
        vm.prank(PARENT_1);
        privateSmartDirectory.createRegistrant(USER_1);

        vm.prank(USER_1);
        privateSmartDirectory.createReference(
            REFERENCE_ADDRESS_1, PROJECT_ID_1, REFERENCE_TYPE, REFERENCE_VERSION, REFERENCE_STATUS
        );

        vm.expectRevert("unknown reference");
        vm.prank(USER_1);
        privateSmartDirectory.updateReferenceStatus(REFERENCE_ADDRESS_2, NEW_REFERENCE_STATUS);
    }

    function test_onlyTheReferenceReferantOrAParentCanUpdateReferenceStatus()
        external
        activateSmartDirectory(PARENT_1, privateSmartDirectory)
    {
        vm.startPrank(PARENT_1);
        privateSmartDirectory.createRegistrant(PARENT_1);
        privateSmartDirectory.createRegistrant(PARENT_2);
        privateSmartDirectory.createRegistrant(USER_1);
        privateSmartDirectory.createRegistrant(USER_2);
        vm.stopPrank();

        vm.prank(USER_1);
        privateSmartDirectory.createReference(
            REFERENCE_ADDRESS_1, PROJECT_ID_1, REFERENCE_TYPE, REFERENCE_VERSION, REFERENCE_STATUS
        );

        vm.expectRevert("Unauthorized access: only reference owner or parents can call this function");
        vm.prank(USER_2);
        privateSmartDirectory.updateReferenceStatus(REFERENCE_ADDRESS_1, NEW_REFERENCE_STATUS);

        vm.prank(USER_1);
        privateSmartDirectory.updateReferenceStatus(REFERENCE_ADDRESS_1, NEW_REFERENCE_STATUS);
        vm.prank(PARENT_1);
        privateSmartDirectory.updateReferenceStatus(REFERENCE_ADDRESS_1, NEW_REFERENCE_STATUS);
        vm.prank(PARENT_2);
        privateSmartDirectory.updateReferenceStatus(REFERENCE_ADDRESS_1, NEW_REFERENCE_STATUS);
    }

    function test_updateReferenceStatusIsOk() external activateSmartDirectory(PARENT_1, privateSmartDirectory) {
        vm.prank(PARENT_1);
        privateSmartDirectory.createRegistrant(USER_1);

        vm.startPrank(USER_1);
        privateSmartDirectory.createReference(
            REFERENCE_ADDRESS_1, PROJECT_ID_1, REFERENCE_TYPE, REFERENCE_VERSION, REFERENCE_STATUS
        );
        privateSmartDirectory.createReference(
            REFERENCE_ADDRESS_2, PROJECT_ID_2, REFERENCE_TYPE, REFERENCE_VERSION, REFERENCE_STATUS
        );

        vm.expectEmit(true, true, false, true);
        emit SmartDirectoryLib.ReferenceStatusUpdated(USER_1, REFERENCE_ADDRESS_1, block.timestamp);
        privateSmartDirectory.updateReferenceStatus(REFERENCE_ADDRESS_1, NEW_REFERENCE_STATUS);
        privateSmartDirectory.updateReferenceStatus(REFERENCE_ADDRESS_1, REFERENCE_STATUS);
        vm.stopPrank();

        (
            address registrantAddress,
            uint256 registrantIndex,
            address referenceAddress,
            string memory projectId,
            string memory referenceType,
            string memory referenceVersion,
            string memory status,
            uint256 timeStamp
        ) = privateSmartDirectory.getReference(REFERENCE_ADDRESS_1);
        uint256 lastStatusIndex = privateSmartDirectory.getReferenceLastStatusIndex(REFERENCE_ADDRESS_1);
        (string memory status_, uint256 timeStamp_) =
            privateSmartDirectory.getReferenceStatusAtIndex(REFERENCE_ADDRESS_1, 1);
        (string memory status__, uint256 timeStamp__) = privateSmartDirectory.getReferenceStatus(REFERENCE_ADDRESS_1);
        (address[] memory referenceAddressesList, string[] memory projectIDsList) =
            privateSmartDirectory.getReferencesLists(USER_1);

        assertEq(registrantAddress, USER_1);
        assertEq(registrantIndex, 1);
        assertEq(referenceAddress, REFERENCE_ADDRESS_1);
        assertEq(projectId, PROJECT_ID_1);
        assertEq(referenceType, REFERENCE_TYPE);
        assertEq(referenceVersion, REFERENCE_VERSION);
        assertEq(status, REFERENCE_STATUS);
        assertEq(timeStamp, block.timestamp);

        assertEq(lastStatusIndex, 3);
        assertEq(status_, REFERENCE_STATUS);
        assertEq(timeStamp_, block.timestamp);
        assertEq(status__, REFERENCE_STATUS);
        assertEq(timeStamp__, block.timestamp);

        assertEq(referenceAddressesList.length, 2);
        assertEq(projectIDsList.length, 2);
        assertEq(referenceAddressesList[0], REFERENCE_ADDRESS_1);
        assertEq(referenceAddressesList[1], REFERENCE_ADDRESS_2);
        assertEq(projectIDsList[0], PROJECT_ID_1);
        assertEq(projectIDsList[1], PROJECT_ID_2);
    }
}
