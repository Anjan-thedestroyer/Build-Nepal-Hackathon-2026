
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "../../src/DMalpot.sol";

contract DMalpotHandler {
    DMalpot public immutable malpot;

    uint256 public nextLandId = 1;

    uint256[] public landIds;
    bytes32[] public usedDocumentHashes;

    mapping(uint256 => bool) public knownLand;
    mapping(uint256 => bool) public expectedFrozen;

    constructor(DMalpot _malpot) {
        malpot = _malpot;
    }

    function landCount() external view returns (uint256) {
        return landIds.length;
    }

    function documentHashCount() external view returns (uint256) {
        return usedDocumentHashes.length;
    }

    // --------------------------------------------------
    // 1. Register valid land
    // --------------------------------------------------

    function registerLand(uint256 seed) external {
        uint256 landId = nextLandId++;

        bytes32 docHash = keccak256(
            abi.encode("DOCUMENT", landId, seed)
        );

        string[] memory owners = new string[](1);
        owners[0] = string(
            abi.encodePacked("CITIZEN-", landId)
        );

        int32[] memory latitudes = new int32[](3);
        int32[] memory longitudes = new int32[](3);

        latitudes[0] = 27000000;
        latitudes[1] = 27001000;
        latitudes[2] = 27000000;

        longitudes[0] = 85000000;
        longitudes[1] = 85000000;
        longitudes[2] = 85001000;

        DMalpot.CadastralAddress memory cadastral =
            DMalpot.CadastralAddress({
                district: "TestDistrict",
                localGovernment: "TestMunicipality",
                wardNumber: uint8((landId % 255) + 1),
                kittaNumber: landId
            });

        malpot.addLand(
            landId,
            string(abi.encodePacked("LALPURJA-", landId)),
            docHash,
            cadastral,
            DMalpot.LandCategory.Residential,
            1000,
            owners,
            latitudes,
            longitudes
        );

        landIds.push(landId);
        usedDocumentHashes.push(docHash);

        knownLand[landId] = true;
        expectedFrozen[landId] = false;
    }

    // --------------------------------------------------
    // 2. Attempt duplicate land ID registration
    // --------------------------------------------------

    function attemptDuplicateLandId(uint256 seed) external {
        uint256 count = landIds.length;
        if (count == 0) return;

        uint256 existingId = landIds[seed % count];

        bytes32 newDocHash = keccak256(
            abi.encode("DUPLICATE_ID", existingId, seed)
        );

        string[] memory owners = new string[](1);
        owners[0] = "DUPLICATE-ID-OWNER";

        int32[] memory latitudes = new int32[](3);
        int32[] memory longitudes = new int32[](3);

        latitudes[0] = 27000000;
        latitudes[1] = 27001000;
        latitudes[2] = 27000000;

        longitudes[0] = 85000000;
        longitudes[1] = 85000000;
        longitudes[2] = 85001000;

        DMalpot.CadastralAddress memory cadastral =
            DMalpot.CadastralAddress({
                district: "DuplicateDistrict",
                localGovernment: "DuplicateMunicipality",
                wardNumber: 1,
                kittaNumber: uint256(
                    keccak256(abi.encode("DUPLICATE-KITTA", seed))
                )
            });

        (bool success, ) = address(malpot).call(
            abi.encodeCall(
                DMalpot.addLand,
                (
                    existingId,
                    string(abi.encodePacked("DUPLICATE-LALPURJA-", seed)),
                    newDocHash,
                    cadastral,
                    DMalpot.LandCategory.Residential,
                    1000,
                    owners,
                    latitudes,
                    longitudes
                )
            )
        );

        require(!success, "Duplicate land ID was accepted");
    }

    // --------------------------------------------------
    // 3. Attempt duplicate document hash registration
    // --------------------------------------------------

    function attemptDuplicateDocumentHash(uint256 seed) external {
        uint256 count = landIds.length;
        if (count == 0) return;

        bytes32 existingHash =
            usedDocumentHashes[seed % count];

        uint256 newLandId = nextLandId++;

        string[] memory owners = new string[](1);
        owners[0] = "DUPLICATE-HASH-OWNER";

        int32[] memory latitudes = new int32[](3);
        int32[] memory longitudes = new int32[](3);

        latitudes[0] = 27000000;
        latitudes[1] = 27001000;
        latitudes[2] = 27000000;

        longitudes[0] = 85000000;
        longitudes[1] = 85000000;
        longitudes[2] = 85001000;

        DMalpot.CadastralAddress memory cadastral =
            DMalpot.CadastralAddress({
                district: "NewDistrict",
                localGovernment: "NewMunicipality",
                wardNumber: uint8((newLandId % 255) + 1),
                kittaNumber: newLandId
            });

        (bool success, ) = address(malpot).call(
            abi.encodeCall(
                DMalpot.addLand,
                (
                    newLandId,
                    string(abi.encodePacked("NEW-LALPURJA-", newLandId)),
                    existingHash,
                    cadastral,
                    DMalpot.LandCategory.Residential,
                    1000,
                    owners,
                    latitudes,
                    longitudes
                )
            )
        );

        require(!success, "Duplicate document hash was accepted");
    }

    // --------------------------------------------------
    // 4. Freeze / unfreeze land
    // --------------------------------------------------

    function freezeLand(uint256 seed) external {
        uint256 count = landIds.length;
        if (count == 0) return;

        uint256 id = landIds[seed % count];

        malpot.toggleLandFreeze(id, true);
        expectedFrozen[id] = true;
    }

    function unfreezeLand(uint256 seed) external {
        uint256 count = landIds.length;
        if (count == 0) return;

        uint256 id = landIds[seed % count];

        malpot.toggleLandFreeze(id, false);
        expectedFrozen[id] = false;
    }

    // --------------------------------------------------
    // 5. Frozen land must reject transfers
    // --------------------------------------------------

    function attemptFrozenTransfer(uint256 seed) external {
        uint256 count = landIds.length;
        if (count == 0) return;

        uint256 id = landIds[seed % count];

        if (!expectedFrozen[id]) return;

        string memory seller = string(
            abi.encodePacked("CITIZEN-", id)
        );

        (bool success, ) = address(malpot).call(
            abi.encodeCall(
                DMalpot.transferLand,
                (
                    id,
                    seller,
                    "NEW-BUYER",
                    100
                )
            )
        );

        require(!success, "Frozen land transfer succeeded");
    }

    // --------------------------------------------------
    // 6. Frozen land must reject category changes
    // --------------------------------------------------

    function attemptFrozenCategoryChange(uint256 seed) external {
        uint256 count = landIds.length;
        if (count == 0) return;

        uint256 id = landIds[seed % count];

        if (!expectedFrozen[id]) return;

        (bool success, ) = address(malpot).call(
            abi.encodeCall(
                DMalpot.setLandCategory,
                (
                    id,
                    DMalpot.LandCategory.Commercial
                )
            )
        );

        require(!success, "Frozen category change succeeded");
    }
}
