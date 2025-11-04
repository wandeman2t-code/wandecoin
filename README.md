# WandeBit (WDB)

A simple fungible token smart contract for the Stacks blockchain, built with Clarinet.

## Overview

WandeBit is a minimal fungible token with 6 decimals and an owner-controlled mint. It supports mint, transfer, burn, metadata (name, symbol, decimals, optional URI), and ownership transfer.

- Name: WandeBit
- Symbol: WDB
- Decimals: 6
- Initial supply: 0 (owner can mint)
- File: `contracts/wandebit.clar`

## Prerequisites

- Clarinet CLI
  - Install via npm: `npm i -g @hirosystems/clarinet`
  - Or see docs: https://docs.hiro.so/clarinet

## Quickstart

```bash
# From repo root
clarinet check
clarinet console
```

Inside the console you can try:
```clarity
;; Mint 100.000000 WDB to the deployer
(contract-call? .wandebit mint tx-sender u100000000)

;; Transfer 1.000000 WDB to another principal
(contract-call? .wandebit transfer 'SP2C2HV0N7ZZZZZZZZZZZZZZZZZZZZZZZZZZZZZ u1000000)

;; Check balances
(contract-call? .wandebit get-balance tx-sender)
(contract-call? .wandebit get-balance 'SP2C2HV0N7ZZZZZZZZZZZZZZZZZZZZZZZZZZZZZ)
```

## Contract API

Public functions (all return `(response bool uint)` with `ok true` on success; errors use codes below):
- `mint (recipient principal) (amount uint)` — owner only
- `transfer (recipient principal) (amount uint)` — debits `tx-sender`
- `burn (amount uint)` — burns from `tx-sender`
- `set-token-uri (new-uri (optional (string-utf8 256)))` — owner only
- `transfer-ownership (new-owner principal)` — owner only

Read-only functions:
- `get-name () -> (response (string-utf8 32) uint)`
- `get-symbol () -> (response (string-utf8 16) uint)`
- `get-decimals () -> (response uint uint)`
- `get-total-supply () -> (response uint uint)`
- `get-balance (who principal) -> (response uint uint)`
- `get-token-uri () -> (optional (string-utf8 256))`
- `get-contract-owner () -> principal`

Error codes:
- `u100` — not authorized (owner-only)
- `u101` — insufficient balance
- `u102` — invalid amount (must be > u0)
- `u103` — same recipient as sender

## Project structure

- `Clarinet.toml` — project config with `[contracts.wandebit]`
- `contracts/wandebit.clar` — token contract implementation
- `tests/` — place Clarinet tests (optional)

## Common tasks

- Lint/type-check (syntax):
```bash
clarinet check
```

- Local REPL for manual calls:
```bash
clarinet console
```

- Integration environment (miners, stacks-node, etc.):
```bash
clarinet integrate
```

## Security notes

- The owner can mint new tokens and set the token URI. Rotate ownership with `transfer-ownership` when deploying if needed.
- No allowance/approval is implemented; transfers are initiated by the token holder.

## License

MIT
