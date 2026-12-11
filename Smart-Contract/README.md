# DMalpot — Decentralized Land Registration Smart Contract

DMalpot is a blockchain-based land registration and cadastral management smart contract designed to support transparent, verifiable, and tamper-resistant land records.

The contract provides an on-chain system for registering land parcels, recording ownership, managing cadastral information, storing document hashes, tracking land boundaries, and handling ownership transfers through authorized officers.

## Key Features

- **Land Registration:** Register land parcels with unique land IDs and cadastral information.
- **Ownership Management:** Record one or multiple citizenship numbers as property owners.
- **Document Verification:** Store document hashes on-chain to support document integrity verification.
- **Cadastral Records:** Maintain district, local government, ward number, and Kitta number information.
- **Geographical Boundaries:** Store land boundary coordinates using latitude and longitude.
- **Ownership Transfers:** Allow authorized officers to execute land ownership transfers.
- **Land Freeze Mechanism:** Freeze properties to prevent transfers while a property is restricted.
- **Land Categorization:** Support Residential, Agricultural, Commercial, Industrial, and Government land categories.
- **Land Lookup:** Retrieve registered property details, ownership records, and boundary coordinates.
- **Search Indexes:** Maintain indexes for retrieving land by citizenship number and ward.

## Technology Stack

| Technology | Purpose |
|---|---|
| Solidity | Smart contract development |
| OpenZeppelin | Access control and reentrancy protection |
| Foundry | Development and testing |
| Ethereum-compatible networks | Smart contract deployment |

## Smart Contract Architecture

### 1. Land Registration

Each property contains:

- Land ID
- Lalpurja number
- Document hash
- Cadastral address
- Land category
- Area in square meters
- Ownership citizenship numbers
- Registration and freeze status
- Parent land ID, where applicable

The registration process validates important information, including duplicate land IDs, document hashes, Lalpurja records, cadastral identifiers, and boundary coordinates.

### 2. Ownership Management

A property can have one or multiple registered owners.

Ownership records are associated with citizenship numbers. The contract maintains an index that allows land records to be retrieved using an owner's citizenship number.

### 3. Document Integrity

Instead of storing complete documents directly on-chain, the contract stores document hashes.

The `verifyDocumentHash()` function allows a document hash to be checked against the registered records.

### 4. Land Freeze Mechanism

Authorized officers can freeze or unfreeze a registered property.

A frozen property cannot be transferred or have its category changed through the relevant contract functions.

### 5. Cadastral and Boundary Management

The contract stores cadastral information and geographical boundary coordinates for each registered property.

Land records can also be retrieved using ward information.

## Main Contract Functions

| Function | Description |
|---|---|
| `addLand()` | Registers a new land parcel |
| `transferLand()` | Transfers ownership through an authorized officer |
| `toggleLandFreeze()` | Freezes or unfreezes a property |
| `setLandCategory()` | Updates the category of a property |
| `getLand()` | Retrieves land registration details |
| `getLandsByCitizen()` | Retrieves land IDs associated with a citizenship number |
| `getLandsByWard()` | Retrieves land IDs registered under a ward |
| `getLandBoundaries()` | Retrieves the geographical boundary coordinates |
| `verifyDocumentHash()` | Checks a document hash against registered records |

## Access Control

The contract uses role-based authorization for administrative operations.

- **Contract Owner:** Manages authorized officer permissions.
- **Authorized Officers:** Register land, execute ownership transfers, and manage property freeze status.
- **Public Users:** Can access the contract's public read functions.

Administrative operations are restricted using access-control modifiers.

## Project Structure

The smart contract is located in:

```text
Smart-Contract/
├── src/
│   └── DMalpot.sol
├── test/
│   ├── DMalpotTest.t.sol
│   ├── DMalpotFuzzTest.t.sol
│   └── invariant/
│       ├── DMalpotHandler.sol
│       └── DMalpotInvariant.t.sol
└── foundry.toml
```

*Adjust the test paths if your repository uses a different folder structure.*

## Getting Started

### Prerequisites

- [Git](https://git-scm.com/)
- [Foundry](https://getfoundry.sh/)

### Clone the Repository

```bash
git clone <YOUR_REPOSITORY_URL>
cd <YOUR_PROJECT_DIRECTORY>
```

### Install Dependencies

```bash
forge install
```

### Compile the Contract

```bash
forge build
```

### Run Tests

Run the complete test suite:

```bash
forge test -vv
```

Run unit tests:

```bash
forge test --match-contract DMalpotTest -vvv
```

Run fuzz tests:

```bash
forge test --match-contract DMalpotFuzzTest --fuzz-runs 1000 -vv
```

Run invariant tests:

```bash
forge test --match-contract DMalpotInvariantTest -vv
```

## Testing Approach

The project uses Foundry to test contract behavior through:

- **Unit Testing:** Registration, access control, ownership transfers, property freezing, and data retrieval.
- **Fuzz Testing:** Testing functions against a range of generated inputs.
- **Invariant Testing:** Checking important system properties across sequences of contract interactions.

The invariant-testing objectives include:

1. Registered land IDs remain unique.
2. Document hashes cannot be registered more than once.
3. Registered properties have at least one owner.
4. Frozen properties reject ownership transfers and category changes.

## Important Considerations

- The contract stores document hashes and registration metadata, not complete legal documents.
- A valid on-chain registration does not independently establish the legal validity of an underlying land claim.
- Authorized officers remain responsible for executing administrative operations.
- Production deployment requires independent security review, testing, and integration with the relevant land administration processes.

## Disclaimer

DMalpot is a blockchain-based land registration prototype. It is not a replacement for government land registries, legal verification, or official cadastral procedures. Its use in a production environment requires appropriate legal, institutional, and security validation.

## License

This project is licensed under the MIT License.