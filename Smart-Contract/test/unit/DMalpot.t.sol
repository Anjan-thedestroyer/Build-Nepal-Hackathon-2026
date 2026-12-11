
 // SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {DMalpot} from "../../src/DMalpot.sol";

contract DMalpotTest is Test {
    DMalpot internal malpot;

    address internal admin = address(this);
    address internal officer = address(0xBEEF);
    address internal stranger = address(0xCAFE);

    uint256 internal constant LAND_ID = 1;
    bytes32 internal constant DOC_HASH = keccak256("document-1");

    string internal constant OWNER_1 = "CITIZEN-1";
    string internal constant OWNER_2 = "CITIZEN-2";
    string internal constant BUYER = "CITIZEN-3";

    function setUp() public {
        malpot = new DMalpot(admin);
    }

    function _cadastral(
        uint256 kitta
    ) internal pure returns (DMalpot.CadastralAddress memory) {
        return DMalpot.CadastralAddress({
            district: "Kathmandu",
            localGovernment: "Kathmandu-Metro",
            wardNumber: 10,
            kittaNumber: kitta
        });
    }

    function _owners1() internal pure returns (string[] memory owners) {
        owners = new string[](1);
        owners[0] = OWNER_1;
    }

    function _owners2() internal pure returns (string[] memory owners) {
        owners = new string[](2);
        owners[0] = OWNER_1;
        owners[1] = OWNER_2;
    }

    function _latitudes() internal pure returns (int32[] memory values) {
        values = new int32[](3);
        values[0] = 27000000;
        values[1] = 27001000;
        values[2] = 27000000;
    }

    function _longitudes() internal pure returns (int32[] memory values) {
        values = new int32[](3);
        values[0] = 85000000;
        values[1] = 85000000;
        values[2] = 85001000;
    }

    function _addLand(
        uint256 id,
        string memory lalpurja,
        bytes32 docHash,
        DMalpot.CadastralAddress memory cadastral,
        string[] memory owners
    ) internal {
        malpot.addLand(
            id,
            lalpurja,
            docHash,
            cadastral,
            DMalpot.LandCategory.Residential,
            1000,
            owners,
            _latitudes(),
            _longitudes()
        );
    }

    // ================================================
    // CONSTRUCTOR AND ACCESS CONTROL
    // ================================================

    function test_constructorSetsOwnerAndOfficer() public view {
        assertEq(malpot.owner(), admin);
        assertTrue(malpot.isOfficer(admin));
    }

    function test_constructorRejectsZeroAdmin() public {
        vm.expectRevert();
        new DMalpot(address(0));
    }

    function test_ownerCanGrantAndRevokeOfficer() public {
        malpot.setOfficerStatus(officer, true);
        assertTrue(malpot.isOfficer(officer));

        malpot.setOfficerStatus(officer, false);
        assertFalse(malpot.isOfficer(officer));
    }

    function test_rejectsZeroOfficerAddress() public {
        vm.expectRevert(DMalpot.InvalidAddress.selector);
        malpot.setOfficerStatus(address(0), true);
    }

    function test_nonOwnerCannotChangeOfficerStatus() public {
        vm.prank(stranger);
        vm.expectRevert();
        malpot.setOfficerStatus(officer, true);
    }

    function test_nonOfficerCannotRegisterLand() public {
        vm.prank(stranger);
        vm.expectRevert(DMalpot.NotAuthorizedOfficer.selector);

        _addLand(
            LAND_ID,
            "LP-1",
            DOC_HASH,
            _cadastral(1),
            _owners1()
        );
    }

    function test_authorizedOfficerCanRegisterLand() public {
        malpot.setOfficerStatus(officer, true);

        vm.prank(officer);
        _addLand(
            LAND_ID,
            "LP-1",
            DOC_HASH,
            _cadastral(1),
            _owners1()
        );

        (uint256 returnedId,,,,,,,,) = malpot.getLand(LAND_ID);
        assertEq(returnedId, LAND_ID);
    }

    // ================================================
    // LAND REGISTRATION VALIDATION
    // ================================================

    function test_addLandStoresAllCoreFields() public {
        _addLand(
            LAND_ID,
            "LP-1",
            DOC_HASH,
            _cadastral(1),
            _owners1()
        );

        (
            uint256 id,
            string memory lalpurja,
            bytes32 docHash,
            DMalpot.CadastralAddress memory cadastral,
            DMalpot.LandCategory category,
            uint256 area,
            bool frozen,
            string[] memory owners,
            DMalpot.Coordinate[] memory boundaries
        ) = malpot.getLand(LAND_ID);

        assertEq(id, LAND_ID);
        assertEq(lalpurja, "LP-1");
        assertEq(docHash, DOC_HASH);
        assertEq(cadastral.district, "Kathmandu");
        assertEq(cadastral.localGovernment, "Kathmandu-Metro");
        assertEq(cadastral.wardNumber, 10);
        assertEq(cadastral.kittaNumber, 1);
        assertEq(uint256(category), uint256(DMalpot.LandCategory.Residential));
        assertEq(area, 1000);
        assertFalse(frozen);
        assertEq(owners.length, 1);
        assertEq(owners[0], OWNER_1);
        assertEq(boundaries.length, 3);
        assertEq(boundaries[0].latitude, 27000000);
        assertEq(boundaries[0].longitude, 85000000);
    }

    function test_rejectsDuplicateLandId() public {
        _addLand(1, "LP-1", keccak256("doc-1"), _cadastral(1), _owners1());

        vm.expectRevert(DMalpot.LandAlreadyRegistered.selector);
        _addLand(1, "LP-2", keccak256("doc-2"), _cadastral(2), _owners1());
    }

    function test_rejectsZeroDocumentHash() public {
        vm.expectRevert(DMalpot.DocumentHashRequired.selector);
        _addLand(1, "LP-1", bytes32(0), _cadastral(1), _owners1());
    }

    function test_rejectsDuplicateDocumentHash() public {
        bytes32 hash = keccak256("same-document");

        _addLand(1, "LP-1", hash, _cadastral(1), _owners1());

        vm.expectRevert(DMalpot.DocumentHashExists.selector);
        _addLand(2, "LP-2", hash, _cadastral(2), _owners1());
    }

    function test_rejectsEmptyOwners() public {
        string[] memory owners = new string[](0);

        vm.expectRevert(DMalpot.NoOwnersProvided.selector);
        _addLand(1, "LP-1", keccak256("doc-1"), _cadastral(1), owners);
    }

    function test_rejectsLatitudeLongitudeLengthMismatch() public {
        int32[] memory lats = new int32[](3);
        int32[] memory longs = new int32[](2);

        vm.expectRevert(DMalpot.LatLongMismatch.selector);

        malpot.addLand(
            1,
            "LP-1",
            keccak256("doc-1"),
            _cadastral(1),
            DMalpot.LandCategory.Residential,
            1000,
            _owners1(),
            lats,
            longs
        );
    }

    function test_rejectsPolygonWithFewerThanThreePoints() public {
        int32[] memory lats = new int32[](2);
        int32[] memory longs = new int32[](2);

        vm.expectRevert(DMalpot.InvalidPolygonCoordinates.selector);

        malpot.addLand(
            1,
            "LP-1",
            keccak256("doc-1"),
            _cadastral(1),
            DMalpot.LandCategory.Residential,
            1000,
            _owners1(),
            lats,
            longs
        );
    }

    function test_rejectsDuplicateLalpurjaNumber() public {
        _addLand(1, "SAME-LP", keccak256("doc-1"), _cadastral(1), _owners1());

        vm.expectRevert(DMalpot.LalpurjaAlreadyExists.selector);
        _addLand(2, "SAME-LP", keccak256("doc-2"), _cadastral(2), _owners1());
    }

    function test_rejectsDuplicateCadastralIdentity() public {
        _addLand(1, "LP-1", keccak256("doc-1"), _cadastral(77), _owners1());

        vm.expectRevert(DMalpot.KittaAlreadyRegistered.selector);
        _addLand(2, "LP-2", keccak256("doc-2"), _cadastral(77), _owners1());
    }

    // ================================================
    // READ FUNCTIONS AND INDEXES
    // ================================================

    function test_getLandRevertsForUnknownLand() public {
        vm.expectRevert(DMalpot.LandDoesNotExist.selector);
        malpot.getLand(999);
    }

    function test_getLandBoundariesReturnsCoordinates() public {
        _addLand(1, "LP-1", keccak256("doc-1"), _cadastral(1), _owners1());

        DMalpot.Coordinate[] memory points = malpot.getLandBoundaries(1);

        assertEq(points.length, 3);
        assertEq(points[1].latitude, 27001000);
        assertEq(points[1].longitude, 85000000);
    }

    function test_citizenIndexAfterRegistration() public {
        _addLand(1, "LP-1", keccak256("doc-1"), _cadastral(1), _owners2());

        uint256[] memory first = malpot.getLandsByCitizen(OWNER_1);
        uint256[] memory second = malpot.getLandsByCitizen(OWNER_2);

        assertEq(first.length, 1);
        assertEq(first[0], 1);
        assertEq(second.length, 1);
        assertEq(second[0], 1);
    }

    function test_wardIndexAfterRegistration() public {
        _addLand(1, "LP-1", keccak256("doc-1"), _cadastral(1), _owners1());

        uint256[] memory ids = malpot.getLandsByWard(
            "Kathmandu",
            "Kathmandu-Metro",
            10
        );

        assertEq(ids.length, 1);
        assertEq(ids[0], 1);
    }

    function test_verifyDocumentHash() public {
        bytes32 hash = keccak256("doc-1");

        _addLand(1, "LP-1", hash, _cadastral(1), _owners1());

        assertTrue(malpot.verifyDocumentHash(1, hash));
        assertFalse(malpot.verifyDocumentHash(1, keccak256("wrong")));
    }

    // ================================================
    // FREEZE AND CATEGORY
    // ================================================

    function test_officerCanFreezeAndUnfreezeLand() public {
        _addLand(1, "LP-1", keccak256("doc-1"), _cadastral(1), _owners1());

        malpot.toggleLandFreeze(1, true);

        (,,,,,, bool frozenAfterFreeze,,) = malpot.getLand(1);
        assertTrue(frozenAfterFreeze);

        malpot.toggleLandFreeze(1, false);

        (,,,,,, bool frozenAfterUnfreeze,,) = malpot.getLand(1);
        assertFalse(frozenAfterUnfreeze);
    }

    function test_nonOfficerCannotFreezeLand() public {
        _addLand(1, "LP-1", keccak256("doc-1"), _cadastral(1), _owners1());

        vm.prank(stranger);
        vm.expectRevert(DMalpot.NotAuthorizedOfficer.selector);
        malpot.toggleLandFreeze(1, true);
    }

    function test_freezeUnknownLandReverts() public {
        vm.expectRevert(DMalpot.LandDoesNotExist.selector);
        malpot.toggleLandFreeze(999, true);
    }

    function test_categoryCanBeChanged() public {
        _addLand(1, "LP-1", keccak256("doc-1"), _cadastral(1), _owners1());

        malpot.setLandCategory(1, DMalpot.LandCategory.Commercial);

        (,,,, DMalpot.LandCategory updatedCategory,,,,) = malpot.getLand(1);

        assertEq(
            uint256(updatedCategory),
            uint256(DMalpot.LandCategory.Commercial)
        );
    }

    function test_sameCategoryChangeReverts() public {
        _addLand(1, "LP-1", keccak256("doc-1"), _cadastral(1), _owners1());

        vm.expectRevert(DMalpot.SameCategoryError.selector);
        malpot.setLandCategory(1, DMalpot.LandCategory.Residential);
    }

    function test_frozenLandCannotChangeCategory() public {
        _addLand(1, "LP-1", keccak256("doc-1"), _cadastral(1), _owners1());
        malpot.toggleLandFreeze(1, true);

        vm.expectRevert(DMalpot.PropertyIsFrozen.selector);
        malpot.setLandCategory(1, DMalpot.LandCategory.Commercial);
    }

    // ================================================
    // OWNERSHIP TRANSFERS
    // ================================================

    function test_singleOwnerTransfer() public {
        _addLand(1, "LP-1", keccak256("doc-1"), _cadastral(1), _owners1());

        malpot.transferLand(1, OWNER_1, BUYER, 50000);

        (,,,,,,, string[] memory owners,) = malpot.getLand(1);

        assertEq(owners.length, 1);
        assertEq(owners[0], BUYER);

        uint256[] memory sellerIds = malpot.getLandsByCitizen(OWNER_1);
        uint256[] memory buyerIds = malpot.getLandsByCitizen(BUYER);

        assertEq(sellerIds.length, 0);
        assertEq(buyerIds.length, 1);
        assertEq(buyerIds[0], 1);
    }

    function test_jointOwnerTransferReplacesSeller() public {
        _addLand(1, "LP-1", keccak256("doc-1"), _cadastral(1), _owners2());

        malpot.transferLand(1, OWNER_1, BUYER, 50000);

        (,,,,,,, string[] memory owners,) = malpot.getLand(1);

        assertEq(owners.length, 2);
        assertEq(owners[0], OWNER_2);
        assertEq(owners[1], BUYER);
    }

    function test_transferRejectsNonOwnerSeller() public {
        _addLand(1, "LP-1", keccak256("doc-1"), _cadastral(1), _owners1());

        vm.expectRevert(DMalpot.SellerDoesNotOwnLand.selector);
        malpot.transferLand(1, "NOT-AN-OWNER", BUYER, 1);
    }

    function test_transferRejectsFrozenLand() public {
        _addLand(1, "LP-1", keccak256("doc-1"), _cadastral(1), _owners1());
        malpot.toggleLandFreeze(1, true);

        vm.expectRevert(DMalpot.PropertyIsFrozen.selector);
        malpot.transferLand(1, OWNER_1, BUYER, 1);
    }

    function test_transferUnknownLandReverts() public {
        vm.expectRevert(DMalpot.LandDoesNotExist.selector);
        malpot.transferLand(999, OWNER_1, BUYER, 1);
    }

    // Documents existing behavior: transferring to an existing co-owner
    // currently creates a duplicate owner entry.
    function test_currentBehavior_transferToExistingCoOwnerDuplicatesOwner() public {
        _addLand(1, "LP-1", keccak256("doc-1"), _cadastral(1), _owners2());

        malpot.transferLand(1, OWNER_1, OWNER_2, 100);

        (,,,,,,, string[] memory owners,) = malpot.getLand(1);

        assertEq(owners.length, 2);
        assertEq(owners[0], OWNER_2);
        assertEq(owners[1], OWNER_2);
    }
}
