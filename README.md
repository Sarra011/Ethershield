# Ethershield
Ethereum smart contract security project (educational)
## Ethereum Smart Contract Security & Exploitation Lab

EtherShield is an educational Ethereum security laboratory.
The team develops deliberately vulnerable Solidity contracts,
demonstrates vulnerabilities on a local blockchain, fixes them,
and validates the fixes with automated tests and static analysis.

All experiments run locally using Anvil and fake accounts.
No public networks, real private keys, real assets, or third-party
contracts are used.

## 1. Objectives

- Understand Ethereum, EVM, transactions, storage and signatures.
- Study six smart contract vulnerabilities.
- Reproduce vulnerabilities with deterministic Forge tests.
- Implement and validate security fixes.
- Perform static analysis with Slither.
- Produce security audit entries and a final report.

## 2. Technology Stack

| Tool | Purpose |
|---|---|
| Solidity 0.8.24 | Smart contract language |
| Foundry | Development and testing framework |
| Anvil | Local Ethereum blockchain |
| Forge | Compilation, tests, fuzzing and invariants |
| Cast | Local blockchain interaction |
| OpenZeppelin Contracts 5.2.0 | Security libraries |
| Slither | Static analysis |
| Git and GitHub | Version control and collaboration |
| VS Code | Code editor |

## 3. Security Perimeter

- Ubuntu 24.04 virtual machines.
- Anvil local network only.
- Chain ID: 31337.
- Fake ETH and test accounts only.
- No real private keys.
- No public or third-party networks.
- Never commit `.env` files.

## 4. Project Architecture

```text
src/
├── vulnerable/
└── fixed/

test/
├── helpers/
└── invariants/

script/

lib/
├── forge-std/
└── openzeppelin-contracts/
```

Each module contains a vulnerable contract, an exploit test,
a fixed contract, and regression validation.

## 5. Vulnerability Modules

| Member | Vulnerability | Vulnerable contract | Fixed contract |
|---|---|---|---|
| 1 | Signature Replay | VulnerableSigVault | SafeSigVault |
| 1 | Access Control | VulnerableConfig | SafeConfig |
| 2 | Front-running / MEV | VulnerableGuessGame | SafeGuessGame |
| 2 | tx.origin | VulnerableWallet | SafeWallet |
| 3 | Reentrancy | VulnerableVault | SafeVault |
| 3 | Denial of Service | VulnerableAuction | SafeAuction |

## 6. Installation

Install Foundry on Ubuntu 24.04 and clone the repository with
its submodules.

```bash
git clone --recurse-submodules https://github.com/Sarra011/Ethershield
cd Ethershield
```

If the repository was cloned without submodules:

```bash
git submodule update --init --recursive
```

Install dependencies if needed:

```bash
forge install
```

## 7. Build and Test

Compile the project:

```bash
forge build
```

Run all tests:

```bash
forge test
```

Check formatting:

```bash
forge fmt --check
```

Run static analysis:

```bash
slither . --exclude-dependencies
```

## Documentation

- [Architecture](docs/architecture.md)
- Signature Replay : [explication](docs/signature-replay.md), [audit](audit/signature-replay.md)
- Access Control : [explication](docs/access-control.md), [audit](audit/access-control.md)

## 8. Local Blockchain

Start Anvil in a separate terminal:

```bash
anvil --chain-id 31337
```

The local RPC endpoint is:

```text
http://127.0.0.1:8545
```

Only use the test accounts and fake funds provided by Anvil.

## 9. Development Workflow

- Use short-lived branches.
- Follow Conventional Commits.
- Work on a feature branch, then merge it into `main`.
- A teammate review is recommended but not required.
- Require green CI before merging.
- Run `forge test` before merging and check that CI passes.

Branch examples:

```text
feat/reentrancy
fix/reentrancy
test/reentrancy
chore/scaffold-foundry
docs/project-readme
```

## 10. Definition of Done

A module is complete when:

1. The exploit test passes against the vulnerable contract.
2. The same exploit is blocked against the fixed contract.
3. Fuzz testing and/or invariants pass against the fix.
4. Slither findings are triaged.
5. The audit entry is written.
6. The branch is merged into `main` and CI passes.

## 11. Deliverables

- Vulnerable and fixed Solidity contracts.
- Local deployment scripts.
- Automated exploit and regression tests.
- Slither analysis and triage.
- Security audit report.
- Final technical presentation and live demonstration.

## 12. Team

EtherShield is developed by a team of three students.
Each member owns two vulnerability modules and contributes
to the shared security laboratory.

---

Educational project — local security laboratory only.
