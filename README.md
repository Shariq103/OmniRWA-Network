# OmniRWA Network 🌐

> A production-grade, secure Real-World Asset (RWA) tracking protocol built on Ethereum using Foundry. It leverages Chainlink oracles with built-in stale price protection libraries to ensure reliable on-chain asset valuation.

---

## Author

- **Mohd Shariq** _(Smart Contract Engineer & Blockchain Developer)_

---

## 🚀 Overview

OmniRWA is designed to securely manage, register, and query real-world assets (such as Gold, Silver, and Ethereum) on-chain. To prevent security vulnerabilities associated with outdated or corrupted oracle data, the protocol integrates a custom safety library (`OracleLib`) that checks round completeness and freshness before returning pricing data.

### Key Features

- **Dynamic Asset Registration:** Permissioned asset onboarding mapping unique asset identifiers (`bytes32` keccak hashes of symbols) to dedicated Chainlink price feeds.
- **Stale Price Protection:** Custom `OracleLib` wrapper enforcing strict timeout limits on Chainlink feed updates.
- **Gas-Efficient Architecture:** Custom error handling and gas-optimized storage structures.
- **Foundry-Native:** Built, tested, and deployed entirely using Foundry with 100% test coverage.

---

## 🛠️ Tech Stack & Tools

- **Smart Contracts:** Solidity (`^0.8.30`)
- **Framework:** Foundry (Forge, Cast, Anvil)
- **Libraries:** OpenZeppelin Contracts (`Ownable`), Chainlink Brownie Contracts (`AggregatorV3Interface`)

---

## 📂 Project Architecture

```text
OmniRWANetwork_Project/
├── src/
│   ├── OmniRWA.sol          # Core protocol contract managing RWA registry & queries
│   └── library/
│       └── OracleLib.sol    # Stale price protection and oracle safety library
├── script/
│   └── DeployOmniRWA.s.sol  # Deployment automation script
├── test/
│   └── mocks/
│       └── MockV3Aggregator.sol # Mock Chainlink price feed for local testing
```

# ⚙️ Getting Started & Local Deployment

To run and test this project locally using Anvil:

1. Clone the Repository

```bash
git clone [https://github.com/Shariq103/OmniRWA-Network.git](https://github.com/Shariq103/OmniRWA-Network.git)
cd OmniRWANetwork
```

2. Build the Project

```bash
forge build
```

3. Run Tests

```bash
forge test
```

# 1. Local Deployment & Interaction Flow (Anvil)

Start Local Node:

```bash
anvil
```

Deploy Core Contract:

```bash
forge script script/DeployOmniRWA.s.sol --rpc-url [http://127.0.0.1:8545](http://127.0.0.1:8545) --private-key <YOUR_ANVIL_PRIVATE_KEY> --broadcast
```

## Deploy Mock Price Feeds & Register Assets (e.g., Gold - XAU):

# Deploy Mock Oracle (8 decimals, $2000 initial price)

```Bash
forge create --rpc-url [http://127.0.0.1:8545](http://127.0.0.1:8545) --private-key <PRIVATE_KEY> --broadcast test/mocks/MockV3Aggregator.sol:MockV3Aggregator --constructor-args 8 200000000000
```

# Register Asset in OmniRWA

```Bash
cast send <OMNIRWA_ADDRESS> "registerAsset(string,string,address)" "Gold" "XAU" <MOCK_ORACLE_ADDRESS> --rpc-url [http://127.0.0.1:8545](http://127.0.0.1:8545) --private-key <PRIVATE_KEY>
```

. Fetch Verified Live Price:

```Bash

cast call <OMNIRWA_ADDRESS> "getLatestPrice(bytes32)(uint256)" $(cast keccak "XAU") --rpc-url [http://127.0.0.1:8545](http://127.0.0.1:8545)
```
