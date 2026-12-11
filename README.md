# DMalpot — Blockchain-Based Land Registration System 🇳🇵

<p align="center">
  <strong>Making land ownership records more transparent, secure, and verifiable through blockchain technology.</strong>
</p>

<p align="center">
  🏆 <strong>Top 5 Project — Build Nepal Hackathon 2026</strong>
  <br/>
  Ranked among the Top 5 out of 21 participating teams.
</p>

<p align="center">
  <a href="https://github.com/Anjan-thedestroyer/Build-Nepal-Hackathon-2026">GitHub Repository</a>
</p>

---

## Overview

**DMalpot** is a blockchain-based land registration and cadastral management system designed to improve the transparency, integrity, and accessibility of land ownership records in Nepal.

Traditional land administration involves paper-based documentation, fragmented records, and challenges in verifying ownership and maintaining reliable historical information.

DMalpot explores how blockchain technology and a conventional backend database can work together to address these challenges.

The system combines an Ethereum-compatible smart contract with a backend and database to manage land registration, ownership transfers, cadastral information, document verification, and property status.

The project was developed for **Build Nepal Hackathon 2026**, where it achieved a **Top 5 ranking among 21 participating teams**.

## 🏆 Hackathon Achievement

<blockquote>
  **Top 5 — Build Nepal Hackathon 2026**

  DMalpot was selected among the Top 5 projects out of 21 participating teams at Build Nepal Hackathon 2026.

  The project addressed a real-world problem in Nepal by exploring blockchain-based land registration and more transparent property ownership management.
</blockquote>

## The Problem

Land administration faces several challenges:

- **Record Integrity:** Maintaining reliable records and preventing unauthorized changes.
- **Ownership Verification:** Verifying the ownership history of a registered property.
- **Document Authenticity:** Detecting inconsistencies or modifications in submitted documents.
- **Duplicate Records:** Preventing duplicate land registrations and conflicting cadastral identifiers.
- **Record Accessibility:** Making land information easier to retrieve and verify.
- **Administrative Control:** Ensuring that sensitive land operations are performed by authorized personnel.

## Our Solution

DMalpot introduces a hybrid architecture:

- **Blockchain layer:** Stores land registration records, ownership information, document hashes, and important property status changes.
- **Backend layer:** Handles application logic and communication between the client, database, and smart contracts.
- **Database layer:** Maintains cadastral and application-related records using MongoDB.
- **Client layer:** Provides the application interface for interacting with the system.

By combining blockchain-backed records with conventional application infrastructure, DMalpot aims to provide a more verifiable and structured approach to land administration.

## Key Features

### 1. Blockchain-Based Land Registration

- Register land parcels on an Ethereum-compatible blockchain.
- Assign unique land IDs.
- Record cadastral information and ownership details.
- Prevent duplicate registration using unique identifiers and document hashes.

### 2. Ownership Management

- Register individual and joint property owners.
- Associate land records with citizenship numbers.
- Execute ownership transfers through authorized officers.
- Maintain ownership-related events for transaction traceability.

### 3. Document Integrity Verification

- Store cryptographic document hashes instead of complete documents on-chain.
- Check document hashes against registered records.
- Detect document mismatches through hash verification.

### 4. Cadastral Record Management

Maintain structured land information, including:

- District
- Local government
- Ward number
- Kitta number
- Lalpurja number
- Land area
- Land category
- Geographical boundary coordinates

### 5. Land Freeze Mechanism

- Allow authorized officers to freeze registered properties.
- Prevent ownership transfers involving frozen properties.
- Restrict category changes while a property is frozen.

### 6. Land Categorization

Support the following property categories:

- Residential
- Agricultural
- Commercial
- Industrial
- Government

### 7. Land Record Retrieval

Retrieve registered land information through:

- Land ID
- Citizenship number
- Ward information
- Document hash verification

## System Architecture

```text
                 ┌──────────────────────┐
                 │      Client          │
                 │  User Application    │
                 └──────────┬───────────┘
                            │
                            ▼
                 ┌──────────────────────┐
                 │      Backend        │
                 │    Node.js API      │
                 └──────────┬───────────┘
                            │
                ┌───────────┴───────────┐
                │                       │
                ▼                       ▼
       ┌────────────────┐      ┌────────────────┐
       │    MongoDB     │      │ Smart Contract │
       │ Cadastral Data │      │ Ethereum / EVM │
       └────────────────┘      └────────────────┘
```

The client communicates with the backend, which coordinates application operations and the relevant data sources.

MongoDB supports cadastral and application data, while the smart contract handles blockchain-based registration and ownership operations.

## Technology Stack

| Component | Technology |
|---|---|
| Smart Contracts | Solidity |
| Smart Contract Libraries | OpenZeppelin |
| Blockchain | Ethereum-compatible EVM |
| Backend | Node.js |
| Database | MongoDB |
| Frontend | Client application |
| Smart Contract Development | Foundry |

## Smart Contract Capabilities

The smart contract includes functionality for:

| Function | Purpose |
|---|---|
| `addLand()` | Register a new land parcel |
| `transferLand()` | Execute an ownership transfer |
| `toggleLandFreeze()` | Freeze or unfreeze a property |
| `setLandCategory()` | Update a property's category |
| `getLand()` | Retrieve land registration details |
| `getLandsByCitizen()` | Find land associated with a citizenship number |
| `getLandsByWard()` | Retrieve land records by ward |
| `getLandBoundaries()` | Retrieve geographical boundary coordinates |
| `verifyDocumentHash()` | Verify a registered document hash |

### Security and Data Integrity

The smart contract incorporates:

- OpenZeppelin ownership and reentrancy protection.
- Officer-based authorization for administrative operations.
- Duplicate land and document hash checks.
- Unique cadastral and Lalpurja record checks.
- Restrictions on transfers involving frozen properties.
- Event emission for important registration and ownership operations.

## Project Structure

The repository is organized into three main components:

```text
Build-Nepal-Hackathon-2026/
│
├── Smart-Contract/
│   └── Solidity smart contracts and Foundry tests
│
├── client/
│   └── Frontend application
│
├── server/
│   └── Backend API and database integration
│
└── README.md
```

## Getting Started

### Prerequisites

Install the following tools before setting up the project:

- Git
- Node.js and npm
- Foundry
- MongoDB
- An EVM-compatible wallet and network configuration, where required

### 1. Clone the Repository

```bash
git clone https://github.com/Anjan-thedestroyer/Build-Nepal-Hackathon-2026.git

cd Build-Nepal-Hackathon-2026
```

### 2. Set Up the Smart Contracts

```bash
cd Smart-Contract

forge install

forge build

forge test
```

### 3. Set Up the Backend

```bash
cd ../server

npm install
```

Configure the required environment variables using the backend's environment configuration and documentation.

Start the backend using the development script defined in its `package.json`.

### 4. Set Up the Client

```bash
cd ../client

npm install
```

Configure the required application settings and start the client using its development script.

> Note: Exact environment variable names, deployment configuration, and application start commands should be taken from the respective project configuration files.

## Testing

The smart contract development uses Foundry.

The testing approach includes:

- Unit testing for core contract functionality.
- Fuzz testing with generated inputs.
- Invariant testing for important registration and ownership-related properties.
- Access-control and property-freeze validation.

Run the smart contract tests:

```bash
cd Smart-Contract

forge test -vv
```

## Project Goals

DMalpot explores how blockchain can support:

1. More transparent land registration.
2. Verifiable property ownership records.
3. Improved document integrity.
4. Reduced opportunities for duplicate records.
5. More structured cadastral data management.
6. Controlled and traceable ownership transfers.

## Future Improvements

Potential areas for further development include:

- Integration with official land administration systems.
- More comprehensive ownership history and audit trails.
- Improved cadastral map visualization.
- Stronger identity verification and authorization workflows.
- Independent smart contract security audits.
- Production deployment and real-world institutional validation.

## Important Disclaimer

DMalpot is a prototype developed to explore blockchain-based land registration and cadastral management.

It does not replace Nepal's official land registration authorities, legal ownership verification, or government cadastral systems.

Blockchain records alone cannot establish the legal validity of a land claim. Real-world adoption would require institutional integration, legal recognition, operational safeguards, and independent security assessment.

## Hackathon Recognition

**Built at Build Nepal Hackathon 2026**

🏆 **Top 5 out of 21 participating teams**

A project focused on applying blockchain technology to a real-world challenge in Nepal.

## Contributors

Developed as a team project for Build Nepal Hackathon 2026.

See the repository's commit history for development contributions.

## License

Refer to the repository's license file for usage and distribution terms.