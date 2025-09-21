# PolicyApproval

PolicyApproval is an educational governance platform for institutional rule-making and administrative decisions built on the Stacks blockchain using Clarity smart contracts.

## Overview

This smart contract enables institutions to create, manage, and vote on policy proposals in a transparent and decentralized manner. It provides a complete governance workflow from proposal creation to finalization, with role-based access control and secure voting mechanisms.

## Features

- **Role-Based Access Control**: Distinct roles for contract owner, administrators, and eligible voters
- **Proposal Management**: Create, activate, and finalize policy proposals
- **Secure Voting**: Time-bound voting periods with single-vote enforcement
- **Transparent Governance**: All proposals and votes are recorded on-chain
- **Flexible Configuration**: Adjustable voting periods and voter eligibility
- **Status Tracking**: Comprehensive proposal status management (pending, active, approved, rejected)

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Contract Version**: 1.0.0
- **Default Voting Period**: 1008 blocks (~1 week)
- **Proposal Title Limit**: 100 ASCII characters
- **Proposal Description Limit**: 500 ASCII characters

## Installation

### Prerequisites

- Node.js (v16 or higher)
- Clarinet CLI
- Stacks wallet for deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd PolicyApproval
```

2. Navigate to the contract directory:
```bash
cd PolicyApproval_contract
```

3. Install dependencies:
```bash
npm install
```

4. Run tests:
```bash
npm test
```

## Usage Examples

### Initialization

The contract must be initialized by the deployer to set up the first administrator:

```clarity
(contract-call? .PolicyApproval initialize)
```

### Adding Administrators

Only the contract owner can add administrators:

```clarity
(contract-call? .PolicyApproval add-administrator 'SP1HTBVD3JG9C05J7HBJTHGR0GGW7KX017W7DSTXF)
```

### Adding Eligible Voters

Administrators can add eligible voters:

```clarity
(contract-call? .PolicyApproval add-voter 'SP1HTBVD3JG9C05J7HBJTHGR0GGW7KX017W7DSTXF)
```

### Creating a Proposal

Administrators can create new proposals:

```clarity
(contract-call? .PolicyApproval create-proposal
  "Remote Work Policy"
  "Proposal to establish guidelines for remote work arrangements")
```

### Activating a Proposal

Administrators must activate proposals to enable voting:

```clarity
(contract-call? .PolicyApproval activate-proposal u1)
```

### Voting on a Proposal

Eligible voters can vote during the active period:

```clarity
;; Vote in favor
(contract-call? .PolicyApproval vote u1 true)

;; Vote against
(contract-call? .PolicyApproval vote u1 false)
```

### Finalizing a Proposal

Administrators can finalize proposals after the voting period ends:

```clarity
(contract-call? .PolicyApproval finalize-proposal u1)
```

## Contract Functions Documentation

### Public Functions

#### Administrative Functions

- **`initialize()`**: Initialize the contract and set the deployer as the first administrator
- **`add-administrator(admin: principal)`**: Add a new administrator (owner only)
- **`remove-administrator(admin: principal)`**: Remove an administrator (owner only, cannot remove owner)
- **`add-voter(voter: principal)`**: Add an eligible voter (admin only)
- **`remove-voter(voter: principal)`**: Remove an eligible voter (admin only)
- **`set-voting-period(new-period: uint)`**: Update the voting period in blocks (owner only)

#### Proposal Management

- **`create-proposal(title: string-ascii 100, description: string-ascii 500)`**: Create a new policy proposal (admin only)
- **`activate-proposal(proposal-id: uint)`**: Activate a proposal for voting (admin only)
- **`finalize-proposal(proposal-id: uint)`**: Finalize a proposal after voting ends (admin only)

#### Voting

- **`vote(proposal-id: uint, vote-for: bool)`**: Cast a vote on an active proposal (eligible voters only)

### Read-Only Functions

- **`get-proposal(proposal-id: uint)`**: Retrieve proposal details
- **`get-vote(proposal-id: uint, voter: principal)`**: Get a specific voter's vote on a proposal
- **`is-administrator(user: principal)`**: Check if a user is an administrator
- **`is-eligible-voter(user: principal)`**: Check if a user is an eligible voter
- **`get-proposal-counter()`**: Get the current proposal counter
- **`get-voting-period()`**: Get the current voting period in blocks
- **`is-voting-active(proposal-id: uint)`**: Check if voting is currently active for a proposal
- **`get-proposal-status(proposal-id: uint)`**: Get the current status of a proposal

### Error Codes

- **u100**: `ERR-OWNER-ONLY` - Action restricted to contract owner
- **u101**: `ERR-NOT-FOUND` - Proposal not found
- **u102**: `ERR-UNAUTHORIZED` - User lacks required permissions
- **u103**: `ERR-INVALID-PROPOSAL` - Invalid proposal parameters
- **u104**: `ERR-VOTING-ENDED` - Voting period has ended
- **u105**: `ERR-VOTING-NOT-STARTED` - Voting has not started yet
- **u106**: `ERR-ALREADY-VOTED` - User has already voted on this proposal
- **u107**: `ERR-INVALID-STATUS` - Invalid proposal status for the requested action

## Deployment Guide

### Local Development

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy the contract:
```clarity
::deploy_contract PolicyApproval contracts/PolicyApproval.clar
```

3. Initialize the contract:
```clarity
(contract-call? .PolicyApproval initialize)
```

### Testnet Deployment

1. Configure your Clarinet.toml for testnet deployment
2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Ensure thorough testing on testnet
2. Configure mainnet settings in Clarinet.toml
3. Deploy to mainnet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

## Security Notes

### Access Control

- The contract implements a three-tier permission system: Owner > Administrators > Eligible Voters
- Only the contract owner can manage administrators and critical settings
- Administrators control proposal lifecycle and voter eligibility
- Eligible voters can only participate in voting

### Voting Security

- Each voter can only vote once per proposal
- Voting is only allowed during the active period
- Vote counts are automatically updated and secured on-chain
- Proposals must be explicitly activated by administrators

### Best Practices

1. **Administrator Management**: Regularly review administrator list and remove inactive administrators
2. **Voter Eligibility**: Maintain up-to-date voter lists and remove ineligible participants
3. **Proposal Lifecycle**: Follow proper workflow: create → activate → vote → finalize
4. **Voting Periods**: Set appropriate voting periods based on institutional needs
5. **Monitoring**: Regularly monitor proposal statuses and vote participation

### Known Limitations

- Proposal titles and descriptions have character limits
- Voting periods are fixed once set and apply to all new proposals
- No mechanism for proposal amendments once created
- No abstention option (voters must vote for or against)

## Development

### Running Tests

```bash
cd PolicyApproval_contract
npm test
```

### Test Coverage

```bash
npm run test:report
```

### Continuous Testing

```bash
npm run test:watch
```

## License

ISC

## Contributing

This is an educational project. Feel free to fork and modify for your institutional needs.

## Support

For questions or issues, please review the contract documentation and error codes. This contract is designed for educational purposes and should be thoroughly tested before production use.