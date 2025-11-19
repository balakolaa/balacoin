# Balacoin

Balacoin is a sample Stacks / Clarity fungible token project managed with [Clarinet](https://github.com/hirosystems/clarinet). It demonstrates how to implement a SIP-010–style fungible token and how to work with Clarinet locally.

## Project structure

- `Clarinet.toml` – Clarinet project configuration
- `contracts/` – Clarity smart contracts
  - `balacoin.clar` – Balacoin fungible token contract
- `tests/` – TypeScript tests for contracts
- `settings/` – Network configuration files (Devnet/Testnet/Mainnet)

## Prerequisites

- [Clarinet](https://docs.hiro.so/clarinet) (already installed on this system)
- Node.js and npm (for running TypeScript tests)

## Getting started

From the project root (`/home/anthony/Documents/GitHub/balacoin`):

```bash
cd /home/anthony/Documents/GitHub/balacoin
```

### Check contracts

Run Clarinet’s static checks against all contracts:

```bash
clarinet check
```

### Run tests

Install dependencies and run the generated tests:

```bash
npm install
npm test
```

## Balacoin contract overview

`contracts/balacoin.clar` implements a basic fungible token with:

- `mint` – contract-owner-only minting to any principal
- `transfer` – transfer tokens from the caller to a recipient
- `transfer-from` – delegated transfer using allowances
- `approve` – set an allowance for a spender
- View functions to query:
  - name, symbol, decimals
  - total supply
  - balances and allowances

### Authorization model

- The contract deployer is considered the `contract-owner` and is the only principal allowed to call `mint`.
- Balance and allowance bookkeeping is stored in on-chain data maps.

## Development workflow

1. Edit the contract in `contracts/balacoin.clar`.
2. Run `clarinet check` to validate syntax and types.
3. (Optional) Run `npm test` to execute unit tests.
4. Iterate until checks and tests pass, then deploy with your preferred Stacks deployment flow.
