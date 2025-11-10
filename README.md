# Plastic Waste Bounty System

A decentralized Clarity smart contract that incentivizes plastic waste collection by rewarding collectors with STX tokens.

## Overview

This contract creates a transparent bounty system where individuals can submit proof of plastic waste collection, have it verified by authorized verifiers, and claim rewards based on the weight collected.

## Key Features

### For Collectors
- **Submit Collections**: Report plastic waste collected with weight (kg) and location
- **Track Progress**: View personal statistics including total weight collected and earnings
- **Claim Rewards**: Receive STX tokens after verification (default: 1 STX per kg)

### For Verifiers
- **Verify Submissions**: Authorized verifiers validate collection submissions
- **Prevent Fraud**: Only verified submissions can claim rewards

### For Contract Owner
- **Manage Verifiers**: Add or remove authorized verifiers
- **Adjust Bounty Rate**: Update reward rate per kilogram
- **Fund Management**: Deposit funds and withdraw excess
- **Monitor System**: Track total plastic collected globally

## How It Works

1. **Collector submits** a collection with weight and location
2. **Verifier reviews** and validates the submission
3. **Collector claims** their reward in STX tokens
4. **Statistics update** automatically for tracking impact

## Contract Functions

### Public Functions

#### `submit-collection`
```clarity
(submit-collection (weight uint) (location (string-ascii 100)))
```
Submit a new plastic waste collection. Returns submission ID.

#### `verify-submission`
```clarity
(verify-submission (submission-id uint))
```
Verify a submission (verifiers only). Marks submission as verified.

#### `claim-reward`
```clarity
(claim-reward (submission-id uint))
```
Claim reward for verified submission. Transfers STX to collector.

#### `add-verifier`
```clarity
(add-verifier (verifier principal))
```
Add authorized verifier (owner only).

#### `remove-verifier`
```clarity
(remove-verifier (verifier principal))
```
Remove verifier authorization (owner only).

#### `update-bounty-rate`
```clarity
(update-bounty-rate (new-rate uint))
```
Update reward rate per kg in microSTX (owner only).

#### `fund-contract`
```clarity
(fund-contract (amount uint))
```
Deposit STX into contract for rewards pool.

#### `withdraw-funds`
```clarity
(withdraw-funds (amount uint))
```
Withdraw STX from contract (owner only).

### Read-Only Functions

- `get-bounty-rate`: Returns current reward rate per kg
- `get-total-collected`: Returns total plastic collected (kg)
- `get-submission`: Returns details of specific submission
- `get-collector-stats`: Returns statistics for a collector
- `is-verifier`: Check if address is authorized verifier
- `calculate-reward`: Calculate reward for given weight
- `get-contract-balance`: Returns contract's STX balance

## Data Structures

### Submission
```clarity
{
  collector: principal,
  weight: uint,
  location: string-ascii,
  timestamp: uint,
  verified: bool,
  claimed: bool,
  verifier: optional principal
}
```

### Collector Stats
```clarity
{
  total-weight: uint,
  total-earned: uint,
  submission-count: uint
}
```

## Error Codes

- `u100`: Owner only operation
- `u101`: Submission not found
- `u102`: Already exists
- `u103`: Insufficient funds
- `u104`: Invalid amount
- `u105`: Already claimed
- `u106`: Not verified
- `u107`: Unauthorized

## Usage Example

### Deploy and Setup
1. Deploy contract (deployer becomes owner and first verifier)
2. Fund contract: `(contract-call? .plastic-bounty fund-contract u100000000)`
3. Add verifiers: `(contract-call? .plastic-bounty add-verifier 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)`

### Collector Workflow
```clarity
;; Submit collection
(contract-call? .plastic-bounty submit-collection u50 "Lagos Beach")
;; Returns: (ok u1) - submission ID

;; After verification, claim reward
(contract-call? .plastic-bounty claim-reward u1)
;; Returns: (ok u50000000) - reward amount in microSTX
```

### Verifier Workflow
```clarity
;; Verify submission
(contract-call? .plastic-bounty verify-submission u1)
;; Returns: (ok true)
```

## Security Features

- **Authorization checks**: Verifiers and owner permissions enforced
- **Double-claim prevention**: Submissions can only be claimed once
- **Verification requirement**: Must be verified before claiming
- **Input validation**: All amounts validated before processing
- **Safe transfers**: Uses Clarity's built-in STX transfer functions

## Economics

- **Default Rate**: 1 STX per kg (1,000,000 microSTX)
- **Funding**: Contract must be funded to pay rewards
- **Adjustable**: Owner can modify bounty rate as needed
- **Transparent**: All transactions and stats publicly viewable

## Environmental Impact Tracking

The contract automatically tracks:
- Total plastic waste collected (kg)
- Individual collector contributions
- Number of submissions processed
- Total rewards distributed

## Best Practices

1. **Fund adequately**: Ensure contract has sufficient STX for pending claims
2. **Verify promptly**: Process verification requests to maintain collector engagement
3. **Monitor stats**: Use read-only functions to track system performance
4. **Adjust rates**: Update bounty rates based on funding and participation

