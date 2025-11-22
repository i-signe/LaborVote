# LaborVote Smart Contract

## Overview
A transparent voting system for union officer elections and collective bargaining proposals with member-weighted voting and decentralized oracle-based result tabulation.

## Key Features

### 1. Member Management
- **Weighted Voting System**: Each member has a voting weight based on seniority, role, or other factors
- **Active Status Tracking**: Members can be activated/deactivated
- **Contract Owner Controls**: Only the contract owner can register/manage members

### 2. Union Officer Elections
- **Create Elections**: Set title, description, start/end blocks
- **Add Candidates**: Register candidates with platform statements
- **Member Voting**: Members vote for candidates with weighted votes
- **Vote Tracking**: Transparent tracking with double-voting prevention
- **Oracle Finalization**: Decentralized oracles attest to results

### 3. Collective Bargaining Proposals
- **Create Proposals**: Set up yes/no votes on collective bargaining items
- **Weighted Voting**: For/Against votes weighted by member status
- **Oracle Finalization**: Multiple oracles verify final results

### 4. Decentralized Oracle System
- **Oracle Registration**: Contract owner can add/remove trusted oracles
- **Attestation Threshold**: Configurable number of oracles needed to finalize
- **Result Verification**: Multiple oracles must agree on results before finalization

## Main Functions

### Member Management
- `register-member(member, weight)` - Register a new voting member
- `update-member-weight(member, new-weight)` - Adjust member's voting weight
- `deactivate-member(member)` - Deactivate a member

### Oracle Management
- `add-oracle(oracle)` - Add a trusted oracle
- `remove-oracle(oracle)` - Remove an oracle
- `set-oracle-threshold(new-threshold)` - Set minimum oracles needed

### Elections
- `create-election(title, description, start-block, end-block)` - Create new election
- `add-candidate(election-id, name, platform, candidate-address)` - Add candidate
- `vote-election(election-id, candidate-id)` - Cast vote in election
- `attest-election-result(election-id, winner-candidate-id)` - Oracle attestation

### Proposals
- `create-proposal(title, description, start-block, end-block)` - Create proposal
- `vote-proposal(proposal-id, vote-for)` - Vote for/against proposal
- `attest-proposal-result(proposal-id, passed)` - Oracle attestation

### Read-Only Functions
- `get-member(member)` - Get member details
- `is-member(member)` - Check if active member
- `get-election(election-id)` - Get election details
- `get-candidate(election-id, candidate-id)` - Get candidate info
- `get-proposal(proposal-id)` - Get proposal details
- `get-election-vote(election-id, voter)` - Check how someone voted
- And more...

## Workflow Example

### Running an Election
1. Contract owner registers union members with voting weights
2. Contract owner adds trusted oracles
3. Member creates an election with start/end blocks
4. Candidates are added before election starts
5. Members vote during the election period
6. After election ends, oracles attest to the winner
7. When threshold is met, election is automatically finalized

### Collective Bargaining Vote
1. Member creates a proposal
2. Members vote for/against during voting period
3. Oracles verify and attest to final result
4. Result is finalized when oracle threshold is met

## Security Features
- Double-voting prevention
- Active member verification
- Time-based voting windows
- Multi-oracle consensus for results
- Owner-only administrative functions
- Transparent vote tracking

## Error Codes
- `u100` - Not authorized
- `u101` - Already voted
- `u102` - Invalid election
- `u103` - Election closed
- `u104` - Election active
- `u105` - Not a member
- `u106` - Already a member
- `u107` - Invalid weight
- `u108` - Invalid candidate
- `u109` - Not an oracle
- `u110` - Already finalized
- `u111` - Insufficient oracles
- `u112` - Invalid proposal

## Testing
Run tests with:
```bash
npm install
npm test
```

## Deployment
Check contract syntax:
```bash
clarinet check
```

Deploy to testnet/mainnet using Clarinet deployment tools.
