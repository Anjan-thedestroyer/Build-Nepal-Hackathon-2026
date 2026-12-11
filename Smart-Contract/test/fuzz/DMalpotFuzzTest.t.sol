
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {DMalpot} from "../../src/DMalpot.sol";

contract DMalpotFuzzTest is Test {
    DMalpot internal malpot;

    function setUp() public {
        malpot = new DMalpot(address(this));
    }

    function _polygon()
        internal
        pure
        returns (int32[] memory lats, int32[] memory longs)
    {
        lats = new int32[](3);
        longs = new int32[](3);

        lats[0] = 27000000;
        lats[1] = 27001000;
        lats[2] = 27000000;

        longs[0] = 85000000;
        longs[1] = 85000000;
        longs[2] = 85001000;
    }

    function _register(
        uint256 id,
        uint256 area,
        uint8 ward,
        uint8 category,
        bytes32 documentHash,
        string memory ownerId
    ) internal {
        (int32[] memory lats, int32[] memory longs) = _polygon();

        string[] memory owners = new string[](1);
        owners[0] = ownerId;

        DMalpot.CadastralAddress memory cadastral =
            DMalpot.CadastralAddress({
                district: "FuzzDistrict",
                localGovernment: "FuzzMunicipality",
                wardNumber: ward,
                kittaNumber: id
            });

        malpot.addLand(
            id,
            string(abi.encodePacked("FUZZ-LP-", id)),
            documentHash,
            cadastral,
            DMalpot.LandCategory(category),
            area,
            owners,
            lats,
            longs
        );
    }

    // ================================================
    // FUZZ 1: VALID LAND REGISTRATION
    // ================================================

    function testFuzz_registerLand(
        uint256 id,
        uint256 area,
        uint8 ward,
        uint8 category,
        bytes32 documentHash
    ) public {
        vm.assume(category < 5);
        vm.assume(documentHash != bytes32(0));

        string memory ownerId = string(
            abi.encodePacked("OWNER-", id)
        );

        _register(id, area, ward, category, documentHash, ownerId);

        (
            uint256 returnedId,
            ,
            bytes32 returnedHash,
            DMalpot.CadastralAddress memory cadastral,
            DMalpot.LandCategory returnedCategory,
            uint256 returnedArea,
            bool frozen,
            string[] memory owners,

        ) = malpot.getLand(id);

        assertEq(returnedId, id);
        assertEq(returnedHash, documentHash);
        assertEq(returnedArea, area);
        assertEq(cadastral.wardNumber, ward);
        assertEq(uint256(returnedCategory), category);
        assertFalse(frozen);
        assertEq(owners.length, 1);
        assertEq(owners[0], ownerId);
    }

    // ================================================
    // FUZZ 2: SINGLE-OWNER TRANSFER
    // ================================================

    function testFuzz_singleOwnerTransfer(
        uint256 id,
        uint256 area,
        uint8 ward,
        uint8 category,
        bytes32 documentHash,
        uint256 price
    ) public {
        vm.assume(category < 5);
        vm.assume(documentHash != bytes32(0));

        string memory seller = string(
            abi.encodePacked("SELLER-", id)
        );

        string memory buyer = string(
            abi.encodePacked("BUYER-", id)
        );

        _register(id, area, ward, category, documentHash, seller);

        malpot.transferLand(id, seller, buyer, price);

        (,,,,,,, string[] memory owners,) = malpot.getLand(id);

        assertEq(owners.length, 1);
        assertEq(owners[0], buyer);

        uint256[] memory sellerLands = malpot.getLandsByCitizen(seller);
        uint256[] memory buyerLands = malpot.getLandsByCitizen(buyer);

        assertEq(sellerLands.length, 0);
        assertEq(buyerLands.length, 1);
        assertEq(buyerLands[0], id);
    }

    // ================================================
    // FUZZ 3: FROZEN LAND REJECTS TRANSFER
    // ================================================

    function testFuzz_frozenLandRejectsTransfer(
        uint256 id,
        uint256 area,
        uint8 ward,
        uint8 category,
        bytes32 documentHash,
        uint256 price
    ) public {
        vm.assume(category < 5);
        vm.assume(documentHash != bytes32(0));

        string memory seller = string(
            abi.encodePacked("SELLER-", id)
        );

        _register(id, area, ward, category, documentHash, seller);

        malpot.toggleLandFreeze(id, true);

        vm.expectRevert(DMalpot.PropertyIsFrozen.selector);
        malpot.transferLand(id, seller, "FUZZ-BUYER", price);

        (,,,,,, bool frozen,,) = malpot.getLand(id);
        assertTrue(frozen);
    }

    // ================================================
    // FUZZ 4: FROZEN LAND REJECTS CATEGORY CHANGE
    // ================================================

    function testFuzz_frozenLandRejectsCategoryChange(
        uint256 id,
        uint256 area,
        uint8 ward,
        uint8 category,
        bytes32 documentHash,
        uint8 newCategory
    ) public {
        vm.assume(category < 5);
        vm.assume(newCategory < 5);
        vm.assume(newCategory != category);
        vm.assume(documentHash != bytes32(0));

        string memory ownerId = string(
            abi.encodePacked("OWNER-", id)
        );

        _register(id, area, ward, category, documentHash, ownerId);

        malpot.toggleLandFreeze(id, true);

        vm.expectRevert(DMalpot.PropertyIsFrozen.selector);
        malpot.setLandCategory(
            id,
            DMalpot.LandCategory(newCategory)
        );
    }

    // ================================================
    // FUZZ 5: DUPLICATE DOCUMENT HASH REJECTION
    // ================================================

    function testFuzz_duplicateDocumentHashAlwaysReverts(
        uint256 firstId,
        uint256 secondId,
        uint256 area,
        uint8 ward,
        uint8 category,
        bytes32 documentHash
    ) public {
        vm.assume(firstId != secondId);
        vm.assume(category < 5);
        vm.assume(documentHash != bytes32(0));

        string memory owner1 = string(
            abi.encodePacked("OWNER-A-", firstId)
        );

        string memory owner2 = string(
            abi.encodePacked("OWNER-B-", secondId)
        );

        _register(
            firstId,
            area,
            ward,
            category,
            documentHash,
            owner1
        );

        vm.expectRevert(DMalpot.DocumentHashExists.selector);

        _register(
            secondId,
            area,
            ward,
            category,
            documentHash,
            owner2
        );
    }
}
