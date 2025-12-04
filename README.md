# 🚀 Sui Timeline

A progressive learning series of Sui Move smart contracts, from basic to advanced implementations on the Sui blockchain.

[![Sui](https://img.shields.io/badge/Sui-Blockchain-blue)](https://sui.io)
[![Move](https://img.shields.io/badge/Language-Move-orange)](https://docs.sui.io/concepts/sui-move-concepts)

## 📚 Modules Overview

This project contains multiple Sui Move modules, each representing a different complexity level:

### 🟢 Dasar (Basic)
- **Location**: `dasar/`
- **Description**: Fundamental Sui Move concepts with a simple Counter resource
- **Features**:
  - Basic object creation and management
  - Ownership transfer
  - Simple state mutations

### 🟡 Medium
- **Location**: `medium/`
- **Description**: Intermediate concepts and patterns

### 🟠 Hard
- **Location**: `hard/`
- **Description**: Advanced Move programming techniques

### 🔴 Ultra
- **Location**: `ultra/`
- **Description**: Cutting-edge Sui Move implementations

### ⚡ God (Advanced)
- **Location**: `god/`
- **Description**: Full-fledged Automated Market Maker (AMM) with liquidity pools
- **Features**:
  - Liquidity pool creation and management
  - Token swapping with constant product formula
  - LP token minting/burning
  - Event emission for transparency
  - Generic token support

## 🛠 Prerequisites

- [Sui CLI](https://docs.sui.io/guides/developer/getting-started/sui-install) installed
- Basic understanding of Move programming language
- Sui testnet/devnet access (optional for testing)

## 🚀 Getting Started

1. **Clone the repository**:
   ```bash
   git clone https://github.com/siabang35/sui_level.git
   cd sui_timeline
   ```

2. **Build a module** (replace `dasar` with any module name):
   ```bash
   cd dasar
   sui move build
   ```

3. **Test a module**:
   ```bash
   sui move test
   ```

4. **Publish to Sui network** (optional):
   ```bash
   sui client publish --gas-budget 10000000
   ```

## 📖 Usage Examples

### Basic Counter (Dasar)
```move
let counter = dasar::create(ctx, 0);
dasar::increment(&mut counter, 5);
let value = dasar::read(&counter);
dasar::transfer_to(counter, recipient);
```

### AMM Liquidity Pool (God)
```move
// Create a pool
god::create_pool<SUI, USDC>(ctx);

// Add liquidity
let lp_token = god::add_liquidity(pool, coin_sui, coin_usdc, ctx);

// Swap tokens
let output_coin = god::swap_a_to_b(pool, input_coin, min_output, ctx);
```

## 🏗 Project Structure

```
sui_timeline/
├── dasar/          # Basic module
│   ├── Move.toml
│   └── sources/
├── medium/         # Intermediate module
├── hard/           # Advanced module
├── ultra/          # Expert module
├── god/            # Master-level AMM
└── README.md
```

## 🤝 Contributing

Contributions are welcome! Feel free to:

- Add new modules or improve existing ones
- Fix bugs or optimize code
- Enhance documentation
- Submit issues for feature requests

## 📄 License

This project is open source and available under the [MIT License](LICENSE).

---

*Built with ❤️ for the Sui ecosystem*
