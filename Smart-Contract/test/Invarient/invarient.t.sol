
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {StdInvariant} from "forge-std/StdInvariant.sol";

import "../../src/DMalpot.sol";
import "./handler.sol";

contract DMalpotInvariantTest is StdInvariant, Test {
    DMalpot public malpot;
    DMalpotHandler public handler;

    function setUp() public {
        // Deploy DMalpot.
        malpot = new DMalpot(address(this));

        // Deploy the handler.
        handler = new DMalpotHandler(malpot);

        // Authorize handler as an officer.
        malpot.setOfficerStatus(address(handler), true);

        // Only fuzz handler functions.
        targetContract(address(handler));
    }

    // ==================================================
    // INV-01: Every tracked land ID must be registered.
    // ==================================================

    function invariant_landIdUniqueness() public view {
        uint256 count = handler.landCount();

        for (uint256 i = 0; i < count; i++) {
            uint256 id = handler.landIds(i);

            assertTrue(
                handler.knownLand(id),
                "Land ID is not tracked"
            );

            (
                uint256 returnedId,
                ,
                ,
                ,
                ,
                ,
                ,
                ,
                
            ) = malpot.getLand(id);

            assertEq(
                returnedId,
                id,
                "Registered land ID mismatch"
            );
        }
    }

    // ==================================================
    // INV-02: Every tracked document hash must be
    // recorded in the contract.
    // Duplicate attempts are tested by the handler.
    // ==================================================

    function invariant_documentHashUniqueness() public view {
        uint256 count = handler.documentHashCount();

        for (uint256 i = 0; i < count; i++) {
            bytes32 hash = handler.usedDocumentHashes(i);

            assertTrue(
                malpot.documentHashes(hash),
                "Document hash not recorded"
            );
        }
    }

    // ==================================================
    // INV-03: Every registered land must have at least
    // one owner.
    // ==================================================

    function invariant_registeredLandHasOwner() public view {
        uint256 count = handler.landCount();

        for (uint256 i = 0; i < count; i++) {
            uint256 id = handler.landIds(i);

            (
                ,
                ,
                ,
                ,
                ,
                ,
                ,
                string[] memory owners,
                
            ) = malpot.getLand(id);

            assertGt(
                owners.length,
                0,
                "Registered land has no owner"
            );
        }
    }

    // ==================================================
    // INV-04: Frozen land must remain frozen until
    // explicitly unfrozen by the handler.
    // ==================================================

    function invariant_frozenLandState() public view {
        uint256 count = handler.landCount();

        for (uint256 i = 0; i < count; i++) {
            uint256 id = handler.landIds(i);

            if (handler.expectedFrozen(id)) {
                (
                    ,
                    ,
                    ,
                    ,
                    ,
                    ,
                    bool isFrozen,
                    ,
                    
                ) = malpot.getLand(id);

                assertTrue(
                    isFrozen,
                    "Frozen land unexpectedly unfrozen"
                );
            }
        }
    }
}
