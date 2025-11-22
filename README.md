# LaborVote

A transparent, blockchain-based voting system for union officer elections and collective bargaining approvals with member-weighted voting and decentralized oracle-based result tabulation.

## Overview

LaborVote is a Clarity smart contract built on the Stacks blockchain that enables democratic decision-making for labor unions. The contract provides a secure, transparent, and tamper-proof system for conducting officer elections and collective bargaining votes with weighted voting based on member seniority, role, or other configurable factors.

## Features

### Member Management
- **Weighted Voting System**: Each member is assigned a voting weight that reflects their seniority, role, or other union-specific criteria
- **Active Status Tracking**: Members can be activated or deactivated, ensuring only current members can participate
- **Centralized Registration**: Contract owner maintains the member registry with full administrative control
- **Weight Adjustments**: Member voting weights can be updated to reflect changes in status or seniority

### Union Officer Elections
- **Flexible Election Creation**: Create elections with customizable titles, descriptions, and voting periods defined by block heights
- **Candidate Registration**: Add multiple candidates with platform statements and principal addresses
- **Weighted Vote Casting**: Member votes are weighted according to their registered voting power
- **Double-Voting Prevention**: Cryptographic assurance that each member can only vote once per election
- **Transparent Vote Tracking**: All votes are recorded on-chain with timestamps and weights
- **Decentralized Result Verification**: Multiple independent oracles must attest to election results before finalization

### Collective Bargaining Proposals
- **Proposal System**: Create yes/no votes for collective bargaining agreements and policy decisions
- **For/Against Voting**: Members cast weighted votes supporting or opposing proposals
- **Vote Tallying**: Real-time tracking of votes-for and votes-against with member weights applied
- **Oracle-Based Finalization**: Multiple oracles verify and attest to final results before proposals are finalized

### Decentralized Oracle Network
- **Trusted Oracle Registry**: Contract owner maintains a list of authorized oracles for result verification
- **Configurable Consensus Threshold**: Set the minimum number of oracle attestations required for finalization
- **Independent Verification**: Oracles independently verify results and submit attestations
- **Automatic Finalization**: Elections and proposals are automatically finalized when the oracle threshold is met
- **Attestation Tracking**: Complete transparency of oracle attestations with block height timestamps

## Technical Specifications

### Blockchain Platform
- **Network**: Stacks blockchain
- **Language**: Clarity (version 3)
- **Epoch**: Latest

### Contract Architecture

#### Data Structures

**Members Map**
- Principal address (key)
- Voting weight (uint)
- Joined-at block height (uint)
- Active status (bool)

**Elections Map**
- Election ID (uint, key)
- Title (string-ascii 100)
- Description (string-utf8 500)
- Creator principal
- Start/end block heights
- Finalized status
- Winner candidate ID (optional)

**Election Candidates Map**
- Composite key: election-id + candidate-id
- Candidate name (string-ascii 50)
- Platform statement (string-utf8 300)
- Candidate principal address
- Accumulated vote weight

**Proposals Map**
- Proposal ID (uint, key)
- Title (string-ascii 100)
- Description (string-utf8 500)
- Creator principal
- Start/end block heights
- Finalized and passed status
- Vote tallies (votes-for, votes-against)

**Vote Tracking Maps**
- Election votes: Composite key (election-id + voter)
- Proposal votes: Composite key (proposal-id + voter)
- Records candidate/position, weight, and block height

**Oracle System Maps**
- Oracle registry (principal -> bool)
- Election attestations (election-id + oracle)
- Proposal attestations (proposal-id + oracle)
- Attestation count tracking

### Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | ERR-NOT-AUTHORIZED | Caller lacks required permissions |
| u101 | ERR-ALREADY-VOTED | Member has already voted in this election/proposal |
| u102 | ERR-INVALID-ELECTION | Election ID does not exist |
| u103 | ERR-ELECTION-CLOSED | Voting period has not started or has ended |
| u104 | ERR-ELECTION-ACTIVE | Election is currently active (cannot modify) |
| u105 | ERR-NOT-MEMBER | Caller is not an active member |
| u106 | ERR-ALREADY-MEMBER | Member is already registered |
| u107 | ERR-INVALID-WEIGHT | Voting weight must be greater than zero |
| u108 | ERR-INVALID-CANDIDATE | Candidate ID does not exist |
| u109 | ERR-NOT-ORACLE | Caller is not an authorized oracle |
| u110 | ERR-ALREADY-FINALIZED | Election/proposal has already been finalized |
| u111 | ERR-INSUFFICIENT-ORACLES | Not enough oracle attestations |
| u112 | ERR-INVALID-PROPOSAL | Proposal ID does not exist |

## Installation

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity runtime for development and testing
- Node.js (v14 or higher) - For running tests and scripts
- npm or yarn - Package manager

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd LaborVote
```

2. Install dependencies:
```bash
cd LaborVote_contract
npm install
```

3. Verify installation:
```bash
clarinet --version
```

4. Check contract syntax:
```bash
clarinet check
```

## Usage Examples

### Member Management

#### Register a New Member
```clarity
(contract-call? .LaborVote register-member 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM u10)
```
Registers a member with a voting weight of 10.

#### Update Member Weight
```clarity
(contract-call? .LaborVote update-member-weight 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM u15)
```
Updates the member's voting weight to 15.

#### Deactivate a Member
```clarity
(contract-call? .LaborVote deactivate-member 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```
Deactivates a member, preventing them from voting.

### Oracle Management

#### Add an Oracle
```clarity
(contract-call? .LaborVote add-oracle 'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG)
```

#### Set Oracle Threshold
```clarity
(contract-call? .LaborVote set-oracle-threshold u5)
```
Requires 5 oracle attestations for finalization.

### Elections

#### Create an Election
```clarity
(contract-call? .LaborVote create-election
    "Union President 2024"
    u"Election for union president position for the 2024-2025 term"
    u1000  ;; start-block
    u2000  ;; end-block
)
```

#### Add a Candidate
```clarity
(contract-call? .LaborVote add-candidate
    u0  ;; election-id
    "Jane Smith"
    u"Experienced organizer committed to better working conditions and fair wages"
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
)
```

#### Vote in an Election
```clarity
(contract-call? .LaborVote vote-election
    u0  ;; election-id
    u0  ;; candidate-id
)
```

#### Oracle Attests to Election Result
```clarity
(contract-call? .LaborVote attest-election-result
    u0  ;; election-id
    u0  ;; winner-candidate-id
)
```

### Proposals

#### Create a Proposal
```clarity
(contract-call? .LaborVote create-proposal
    "Wage Increase Agreement"
    u"Approve 5% wage increase across all positions effective January 2025"
    u1000  ;; start-block
    u2000  ;; end-block
)
```

#### Vote on a Proposal
```clarity
(contract-call? .LaborVote vote-proposal
    u0    ;; proposal-id
    true  ;; vote-for (true = yes, false = no)
)
```

#### Oracle Attests to Proposal Result
```clarity
(contract-call? .LaborVote attest-proposal-result
    u0    ;; proposal-id
    true  ;; passed
)
```

### Read-Only Queries

#### Get Member Information
```clarity
(contract-call? .LaborVote get-member 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

#### Get Election Details
```clarity
(contract-call? .LaborVote get-election u0)
```

#### Get Candidate Information
```clarity
(contract-call? .LaborVote get-candidate u0 u0)
```

#### Get Proposal Details
```clarity
(contract-call? .LaborVote get-proposal u0)
```

#### Check How Someone Voted
```clarity
(contract-call? .LaborVote get-election-vote u0 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

## Contract Functions Documentation

### Public Functions

#### Member Management Functions

**register-member**
```clarity
(define-public (register-member (member principal) (weight uint)))
```
Registers a new union member with specified voting weight. Only callable by contract owner.
- Parameters: member principal, voting weight (must be > 0)
- Returns: `(ok true)` on success
- Errors: ERR-NOT-AUTHORIZED, ERR-INVALID-WEIGHT, ERR-ALREADY-MEMBER

**update-member-weight**
```clarity
(define-public (update-member-weight (member principal) (new-weight uint)))
```
Updates an existing member's voting weight. Only callable by contract owner.
- Parameters: member principal, new weight (must be > 0)
- Returns: `(ok true)` on success
- Errors: ERR-NOT-AUTHORIZED, ERR-NOT-MEMBER, ERR-INVALID-WEIGHT

**deactivate-member**
```clarity
(define-public (deactivate-member (member principal)))
```
Deactivates a member, preventing them from voting. Only callable by contract owner.
- Parameters: member principal
- Returns: `(ok true)` on success
- Errors: ERR-NOT-AUTHORIZED, ERR-NOT-MEMBER

#### Oracle Management Functions

**add-oracle**
```clarity
(define-public (add-oracle (oracle principal)))
```
Adds a trusted oracle to the network. Only callable by contract owner.
- Parameters: oracle principal
- Returns: `(ok true)` on success
- Errors: ERR-NOT-AUTHORIZED

**remove-oracle**
```clarity
(define-public (remove-oracle (oracle principal)))
```
Removes an oracle from the trusted network. Only callable by contract owner.
- Parameters: oracle principal
- Returns: `(ok true)` on success
- Errors: ERR-NOT-AUTHORIZED

**set-oracle-threshold**
```clarity
(define-public (set-oracle-threshold (new-threshold uint)))
```
Sets the minimum number of oracle attestations required for finalization. Only callable by contract owner.
- Parameters: threshold value
- Returns: `(ok true)` on success
- Errors: ERR-NOT-AUTHORIZED

#### Election Functions

**create-election**
```clarity
(define-public (create-election
    (title (string-ascii 100))
    (description (string-utf8 500))
    (start-block uint)
    (end-block uint)))
```
Creates a new union officer election. Callable by any active member.
- Parameters: title, description, start block, end block
- Returns: `(ok election-id)` on success
- Errors: ERR-NOT-MEMBER, ERR-INVALID-ELECTION

**add-candidate**
```clarity
(define-public (add-candidate
    (election-id uint)
    (name (string-ascii 50))
    (platform (string-utf8 300))
    (candidate-address principal)))
```
Adds a candidate to an election before it starts. Callable by any active member.
- Parameters: election ID, candidate name, platform statement, candidate principal
- Returns: `(ok candidate-id)` on success
- Errors: ERR-NOT-MEMBER, ERR-INVALID-ELECTION, ERR-ELECTION-ACTIVE

**vote-election**
```clarity
(define-public (vote-election (election-id uint) (candidate-id uint)))
```
Casts a weighted vote for a candidate in an active election. Callable by any active member.
- Parameters: election ID, candidate ID
- Returns: `(ok true)` on success
- Errors: ERR-NOT-MEMBER, ERR-INVALID-ELECTION, ERR-INVALID-CANDIDATE, ERR-ELECTION-CLOSED, ERR-ALREADY-VOTED

**attest-election-result**
```clarity
(define-public (attest-election-result (election-id uint) (winner-candidate-id uint)))
```
Oracle attests to the election winner. Automatically finalizes when threshold is met.
- Parameters: election ID, winner candidate ID
- Returns: `(ok {finalized: bool, winner: uint})` on success
- Errors: ERR-NOT-ORACLE, ERR-INVALID-ELECTION, ERR-ELECTION-ACTIVE, ERR-ALREADY-FINALIZED

#### Proposal Functions

**create-proposal**
```clarity
(define-public (create-proposal
    (title (string-ascii 100))
    (description (string-utf8 500))
    (start-block uint)
    (end-block uint)))
```
Creates a new collective bargaining proposal. Callable by any active member.
- Parameters: title, description, start block, end block
- Returns: `(ok proposal-id)` on success
- Errors: ERR-NOT-MEMBER, ERR-INVALID-PROPOSAL

**vote-proposal**
```clarity
(define-public (vote-proposal (proposal-id uint) (vote-for bool)))
```
Casts a weighted vote for or against a proposal. Callable by any active member.
- Parameters: proposal ID, vote-for (true=yes, false=no)
- Returns: `(ok true)` on success
- Errors: ERR-NOT-MEMBER, ERR-INVALID-PROPOSAL, ERR-ELECTION-CLOSED, ERR-ALREADY-VOTED

**attest-proposal-result**
```clarity
(define-public (attest-proposal-result (proposal-id uint) (passed bool)))
```
Oracle attests to the proposal result. Automatically finalizes when threshold is met.
- Parameters: proposal ID, passed status
- Returns: `(ok {finalized: bool, passed: bool})` on success
- Errors: ERR-NOT-ORACLE, ERR-INVALID-PROPOSAL, ERR-ELECTION-ACTIVE, ERR-ALREADY-FINALIZED

### Read-Only Functions

**get-member**
```clarity
(define-read-only (get-member (member principal)))
```
Returns member data including weight, joined-at block, and active status.

**is-member**
```clarity
(define-read-only (is-member (member principal)))
```
Returns true if the principal is an active member, false otherwise.

**is-oracle**
```clarity
(define-read-only (is-oracle (oracle principal)))
```
Returns true if the principal is an authorized oracle, false otherwise.

**get-election**
```clarity
(define-read-only (get-election (election-id uint)))
```
Returns complete election data including title, description, voting period, and results.

**get-candidate**
```clarity
(define-read-only (get-candidate (election-id uint) (candidate-id uint)))
```
Returns candidate information including name, platform, address, and vote weight.

**get-candidate-count**
```clarity
(define-read-only (get-candidate-count (election-id uint)))
```
Returns the total number of candidates registered for an election.

**get-election-vote**
```clarity
(define-read-only (get-election-vote (election-id uint) (voter principal)))
```
Returns how a specific member voted in an election, including candidate choice and weight.

**get-proposal**
```clarity
(define-read-only (get-proposal (proposal-id uint)))
```
Returns complete proposal data including title, description, voting period, and results.

**get-proposal-vote**
```clarity
(define-read-only (get-proposal-vote (proposal-id uint) (voter principal)))
```
Returns how a specific member voted on a proposal, including position and weight.

**get-election-attestation-count**
```clarity
(define-read-only (get-election-attestation-count (election-id uint) (candidate-id uint)))
```
Returns the number of oracle attestations for a specific candidate winning an election.

**get-proposal-attestation-count**
```clarity
(define-read-only (get-proposal-attestation-count (proposal-id uint) (result bool)))
```
Returns the number of oracle attestations for a specific proposal result.

**get-oracle-threshold**
```clarity
(define-read-only (get-oracle-threshold))
```
Returns the current oracle consensus threshold.

**get-election-nonce**
```clarity
(define-read-only (get-election-nonce))
```
Returns the next election ID to be created.

**get-proposal-nonce**
```clarity
(define-read-only (get-proposal-nonce))
```
Returns the next proposal ID to be created.

## Deployment Guide

### Development Environment

1. Start Clarinet console for interactive testing:
```bash
cd LaborVote_contract
clarinet console
```

2. Run contract checks:
```bash
clarinet check
```

3. Run unit tests:
```bash
npm test
```

### Testnet Deployment

1. Configure testnet settings in `settings/Testnet.toml`

2. Deploy to testnet:
```bash
clarinet deployments apply --testnet
```

3. Verify deployment on [Stacks Explorer](https://explorer.stacks.co/)

### Mainnet Deployment

1. Review and configure mainnet settings in `settings/Mainnet.toml`

2. Ensure thorough testing on testnet before proceeding

3. Deploy to mainnet:
```bash
clarinet deployments apply --mainnet
```

4. Document the deployed contract address for member access

### Post-Deployment Setup

1. **Register Initial Members**: Call `register-member` for each union member with appropriate voting weights

2. **Add Oracles**: Call `add-oracle` for each trusted oracle in the network (recommend at least 3-5)

3. **Set Oracle Threshold**: Call `set-oracle-threshold` with the minimum number of required attestations

4. **Verify Configuration**: Use read-only functions to confirm all settings are correct

## Workflow Examples

### Running a Union Officer Election

1. **Preparation Phase**
   - Contract owner registers all eligible voting members with weights
   - Contract owner adds 3-5 trusted oracles
   - Contract owner sets oracle threshold to 3

2. **Election Setup**
   - Union member creates election with title, description, and voting period
   - Candidates or members add candidates with platform statements
   - All candidate registration must complete before start-block

3. **Voting Period**
   - Election becomes active at start-block
   - Members cast votes for their preferred candidate
   - Each member can vote only once
   - Votes are weighted according to member weight
   - Vote tallies are updated in real-time on-chain

4. **Result Verification**
   - Election closes at end-block
   - Oracles independently verify vote counts
   - Each oracle submits attestation for the winner
   - When threshold is reached, election auto-finalizes

5. **Completion**
   - Election marked as finalized
   - Winner is recorded on-chain
   - Results are transparent and immutable

### Collective Bargaining Vote

1. **Proposal Creation**
   - Member creates proposal for bargaining agreement
   - Sets clear title and detailed description
   - Defines voting period (start/end blocks)

2. **Voting Phase**
   - Members vote for or against the proposal
   - Votes weighted by member status
   - Real-time tallying of votes-for and votes-against

3. **Result Determination**
   - After end-block, oracles verify the outcome
   - Oracles attest whether proposal passed or failed
   - Automatic finalization at threshold

4. **Implementation**
   - Final result recorded immutably on-chain
   - Union leadership can proceed with implementation

## Security Considerations

### Access Control
- **Contract Owner Privileges**: Only the deployer can register members, manage oracles, and adjust system parameters. Ensure the owner key is properly secured.
- **Member Verification**: All voting functions verify active member status before allowing participation.
- **Oracle Authorization**: Only registered oracles can submit attestations.

### Vote Integrity
- **Double-Voting Prevention**: Cryptographic guarantees prevent members from voting twice in the same election or proposal.
- **Vote Immutability**: Once cast, votes cannot be changed or deleted.
- **Transparent Tallying**: All vote counts are publicly verifiable on-chain.

### Time-Based Constraints
- **Voting Windows**: Elections and proposals only accept votes within defined block height ranges.
- **Candidate Registration**: Candidates can only be added before elections start.
- **Oracle Timing**: Oracles can only attest after voting periods end.

### Oracle Security
- **Multi-Oracle Consensus**: Requires multiple independent oracles to agree before finalizing results.
- **Attestation Tracking**: All oracle attestations are recorded with timestamps for audit trails.
- **Threshold Flexibility**: Owner can adjust oracle threshold based on network size and security requirements.

### Best Practices
1. **Key Management**: Use hardware wallets or multi-signature wallets for contract owner and oracle keys.
2. **Oracle Selection**: Choose diverse, independent oracles to prevent collusion.
3. **Member Weight Review**: Regularly review and update member weights to reflect current union structure.
4. **Voting Period Planning**: Set voting periods long enough for all members to participate but short enough to be practical.
5. **Testing**: Thoroughly test all election and proposal workflows on testnet before mainnet deployment.
6. **Audit Trail**: Monitor all contract events and maintain off-chain records for compliance.

### Known Limitations
- **No Vote Changes**: Members cannot change their vote after submission. Consider this when setting voting periods.
- **Block Height Timing**: Voting periods are defined by block heights, not absolute timestamps. Account for potential variations in block production.
- **Weight Updates**: Changing a member's weight does not affect votes already cast in active elections/proposals.
- **Finalization Irreversibility**: Once finalized by oracles, results cannot be changed even if errors are discovered.

## License

This project is provided as-is for use by labor unions and worker organizations. Please review and ensure compliance with local regulations regarding electronic voting and union governance.

## Contributing

Contributions to improve the LaborVote contract are welcome. Please ensure all changes include:
- Comprehensive unit tests
- Documentation updates
- Security considerations
- Testnet verification

## Support

For questions, issues, or feature requests, please open an issue in the project repository.

## Acknowledgments

Built on the Stacks blockchain using Clarity smart contract language for transparency, security, and decentralization in union democratic processes.
