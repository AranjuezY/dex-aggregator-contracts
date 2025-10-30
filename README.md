# 🚀 DEX Aggregator - Smart Contracts Module (MVP Focus)

## 📋 Overview

This module contains the core **smart contracts** for the DEX Aggregator project, built using **Foundry** and **Solidity**. The contracts are primarily responsible for **on-chain token swap execution** and **multi-DEX routing logic**.

-----

## 🏗️ Core Architecture

| Contract | Purpose |
| :--- | :--- |
| **`DexAggregator.sol`** | The **main aggregator contract**. It receives the optimal path calculated by the backend and executes the swap across registered DEX routers. |
| **`IUniswapV2Router.sol`** | The **Uniswap V2 Interface**. Used to interact directly with the official Uniswap V2 Router contract. |

### Core Features (MVP)

  - **Atomic Swap Execution**: Executes a token swap based on the provided route in a single transaction.
  - **Security**: Uses **OpenZeppelin SafeERC20** for secure token handling and **ReentrancyGuard** for preventing reentrancy attacks.
  - **Extensibility**: The base structure is designed to allow easy integration of additional DEX protocols (e.g., SushiSwap, Uniswap V3) in future phases.
  - **Access Control**: Uses **`Ownable`** for administrative functions like managing router addresses.

-----

## 🛠️ Tech Stack & Dependencies

  - **Framework**: **Foundry** (Forge/Cast/Anvil)
  - **Language**: **Solidity 0.8.19+**
  - **Core Libraries**: **OpenZeppelin Contracts** (for SafeERC20, ReentrancyGuard, and Ownable)

### 📁 Project Structure (Contracts Only)

```
contracts/
├── src/                    # Source contracts
│   ├── DexAggregator.sol   # Main aggregator contract
│   └── IUniswapV2Router.sol # Uniswap V2 interface
├── test/                   # Test files
│   └── DexAggregator.t.sol # Core contract tests
└── lib/                    # External dependencies (Foundry submodules)
```

-----

## 💻 Quick Start

### Prerequisites

  - **Foundry** must be installed (`foundryup`).

### 1\. Installation

Navigate to the `contracts` directory and install dependencies:

```bash
# Navigate to the contracts directory
cd contracts 

# Install OpenZeppelin library as a git submodule
forge install OpenZeppelin/openzeppelin-contracts
```

### 2\. Development Commands

| Task | Command | Description |
| :--- | :--- | :--- |
| **Build** | `forge build` | Compiles all smart contracts. |
| **Test** | `forge test` | Runs all unit and integration tests. |
| **Verbose Test** | `forge test -vvv` | Runs tests and shows detailed logs and execution traces. |
| **Gas Report**| `forge test --gas-report` | Runs tests and generates a gas consumption report. |
| **Format** | `forge fmt` | Formats code according to style standards. |

-----

## 🔧 Deployment & Configuration

### Environment Configuration

Create a `.env` file in the `contracts` directory for deployment credentials:

```bash
# Deployer private key (use a dedicated test key for non-mainnet)
PRIVATE_KEY=your_deployer_private_key

# Network RPC URLs
SEPOLIA_RPC_URL=your_sepolia_rpc_url
MAINNET_RPC_URL=your_mainnet_rpc_url

# Etherscan API Key (Required for contract verification)
ETHERSCAN_API_KEY=your_etherscan_api_key
```

### Deployment Commands

```bash
# Deploy to Sepolia testnet and verify the contract
forge script script/Deploy.s.sol \
    --rpc-url $SEPOLIA_RPC_URL \
    --private-key $PRIVATE_KEY \
    --broadcast \
    --verify
```

-----

## 📊 Core Contract Functions

### `DexAggregator.sol`

| Function | Type | Description |
| :--- | :--- | :--- |
| `swapExactTokensForTokens()` | Core | Executes the swap, sending an exact input amount for a minimum expected output amount. |
| `getAmountsOut()` | View (Backend Query) | Used by the **backend service** to query the expected output amount for a given input, which forms the basis of the quote. |
| `addRouter()` / `removeRouter()` | Owner Only | Administrative functions to manage which DEX Router addresses the aggregator can use. |
| `getActiveRouters()` | View | Retrieves the list of currently registered DEX Router addresses. |

-----

## 🔒 Security & Quality

  - **Security Libraries**: Utilizes **OpenZeppelin Contracts** for battle-tested security patterns (`ReentrancyGuard`, `SafeERC20`).
  - **Error Handling**: Implements gas-efficient **Solidity Custom Errors** (e.g., `InsufficientOutputAmount()`) for robust and clear failure conditions.
  - **Code Quality**: Enforced via `forge fmt` and validated through extensive test coverage.

-----

## 📄 License

MIT License (See main project LICENSE file for details)