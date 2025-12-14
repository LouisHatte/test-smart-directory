// SPDX-License-Identifier: MIT
pragma solidity ^0.8.17;

contract SmartDirectory {
    // ============================== CONSTANTS ==============================

    string private constant VERSION = "SD 1.09";
    uint8 private constant TYPE = 42;

    // ============================== IMMUTABLES ==============================

    address private immutable parent1;
    address private immutable parent2;

    // ============================== ENUMS ==============================

    enum ActivationCode {
        pending,
        active,
        closed
    }

    // ============================== STRUCTS ==============================

    // TODO: optimize storage layout
    struct ReferenceStatus {
        string status;
        uint256 timeStamp;
    }

    // TODO: optimize storage layout
    struct Reference {
        uint96 latestStatusIndex;
        address registrantAddress;
        address referenceAddress;
        string projectId;
        string referenceType;
        string referenceVersion;
        mapping(uint256 => ReferenceStatus) statusHistory;
    }

    // TODO: optimize storage layout
    struct Registrant {
        string uri;
        uint256 index;
        address[] references;
    }

    // ============================== STORAGE ==============================

    // TODO: optimize storage layout
    ActivationCode private activationCode;
    string private contractUri;
    address[] registrants;
    mapping(address => Registrant) registrantData;
    mapping(address => Reference) referenceData;

    // ============================== EVENTS ==============================

    event SmartDirectoryCreated(address indexed parent1, address indexed parent2, uint256 timeStamp);

    // ============================== ERRORS ==============================

    error PublicSmartDirectory__ZeroAddress();
    error PublicSmartDirectory__Parent1AndParent2MustBeDifferent();

    // ============================== CONSTRUCTOR ==============================

    constructor(address parent1_, address parent2_, string memory contractUri_) {
        if (parent1_ == address(0)) revert PublicSmartDirectory__ZeroAddress();
        if (parent2_ == address(0)) revert PublicSmartDirectory__ZeroAddress();
        if (parent1_ == parent2_) revert PublicSmartDirectory__Parent1AndParent2MustBeDifferent();

        parent1 = parent1_;
        parent2 = parent2_;
        contractUri = contractUri_;
        activationCode = ActivationCode.pending;
        registrants.push(address(0)); // TODO: bad practice?

        emit SmartDirectoryCreated(parent1_, parent2_, block.timestamp);
    }

    // ============================== MODIFIERS ==============================

    // modifier activeRegistrant() {
    //     require(isValidRegistrant(msg.sender), "unknown or disabled registrant");
    //     _;
    // }

    // //VALIDITY CHECK
    // function isValidRegistrant(address _registrantAddress) public view returns (bool) {
    //     return smartDirectoryStorage.isValidRegistrant(_registrantAddress);
    // }

    // ============================== REFERENCE ==============================

    function createReference(
        address referenceAddress,
        string memory projectId,
        string memory referenceType,
        string memory referenceVersion,
        string memory status
    ) external returns (bool) {
        // return smartDirectoryStorage.createReference(
        //     _referenceAddress, _projectId, _referenceType, _referenceVersion, _status
        // );
    }

    function updateReferenceStatus(address referenceAddress, string memory status) external {
        // smartDirectoryStorage.updateReferenceStatus(_referenceAddress, _status);
    }

    // ============================== REFERANT ==============================

    function updateRegistrantUri(string memory registrantUri) public returns (bool) {
        // return smartDirectoryStorage.updateRegistrantUri(_registrantUri);
    }

    // ============================== REFERENCE GETTERS ==============================

    function getReference(address _referenceAddress)
        public
        view
        returns (
            address registrantAddress,
            uint256 registrantIndex,
            address referenceAddress,
            string memory projectId,
            string memory referenceType,
            string memory referenceVersion,
            string memory status,
            uint256 timeStamp
        )
    {
        // return smartDirectoryStorage.getReference(_referenceAddress);
    }

    function getReferenceStatus(address referenceAddress)
        public
        view
        returns (string memory status, uint256 timeStamp)
    {
        // return smartDirectoryStorage.getReferenceStatus(_referenceAddress);
    }

    function getReferenceStatusAtIndex(address _referenceAddress, uint256 _index)
        public
        view
        returns (string memory status, uint256 timeStamp)
    {
        // return smartDirectoryStorage.getReferenceStatusAtIndex(_referenceAddress, _index);
    }

    function getReferenceLastStatusIndex(address _referenceAddress) external view returns (uint256 lastStatusIndex) {
        // return smartDirectoryStorage.getReferenceLastStatusIndex(_referenceAddress);
    }

    //smartDirectoryReferencesListsGet
    function getReferencesLists(address _registrantAddress)
        public
        view
        returns (address[] memory referenceAddresses, string[] memory projectIds)
    {
        // return smartDirectoryStorage.getReferencesLists(_registrantAddress);
    }

    // ============================== REFERANT GETTERS ==============================

    function getRegistrantUri(address registrantAddress) public view returns (string memory) {
        // return smartDirectoryStorage.getRegistrantUri(_registrantAddress);
    }

    function getRegistrantAtIndex(uint256 registrantIndex)
        public
        view
        returns (address registrantAddress, string memory registrantUri)
    {
        // return smartDirectoryStorage.getRegistrantAtIndex(_registrantIndex);
    }

    function getRegistrantIndex(address registrantAddress) public view returns (uint256) {
        // return smartDirectoryStorage.getRegistrantIndex(_registrantAddress);
    }

    function getRegistrantLastIndex() public view returns (uint256) {
        // return smartDirectoryStorage.getRegistrantLastIndex();
    }

    function getRegistrantReferencesCount(address registrantAddress) public view returns (uint256) {
        // return smartDirectoryStorage.getRegistrantReferencesCount(_registrantAddress);
    }

    function getDisabledRegistrants() public view returns (address[] memory disabledRegistrantsList) {
        // return smartDirectoryStorage.getDisabledRegistrants();
    }

    // ============================== GETTERS ==============================

    function version() public pure virtual returns (string memory) {
        // return string.concat(VERSION, SmartDirectoryLib.version());
    }

    function getParent1() public view returns (address) {
        // return smartDirectoryStorage.getParent1();
    }

    function getParent2() public view returns (address) {
        // return smartDirectoryStorage.getParent2();
    }

    function getContractType() public pure returns (uint8) {
        // return TYPE;
    }

    function getContractUri() public view returns (string memory) {
        // return smartDirectoryStorage.getContractUri();
    }

    function getActivationCode() public view returns (ActivationCode) {
        // return smartDirectoryStorage.getActivationCode();
    }

    //smartDirectoryActivationCodeEoaUpdate
    function setActivationCode(ActivationCode _activationCode) public {
        // smartDirectoryStorage.setActivationCode(_activationCode);
    }
}
