# Professional ERC-20 Token

A production-ready, professional-grade ERC-20 token implementation built with Foundry and OpenZeppelin contracts.

## Features

- **Standard ERC-20**: Full compliance with the ERC-20 token standard
- **Burnable**: Token holders can destroy their tokens
- **Pausable**: Emergency stop mechanism for transfers
- **Permit (EIP-2612)**: Gasless approvals via off-chain signatures
- **Ownable**: Secure access control for admin functions
- **Mintable**: Owner can mint new tokens (optional, can be removed)
- **Supply Cap**: Maximum supply of 100 million tokens
- **Battle-tested**: Built on OpenZeppelin's audited contracts

## Prerequisites

- [Foundry](https://book.getfoundry.sh/getting-started/installation) installed
- Basic understanding of Solidity and ERC-20 tokens
- A wallet with testnet ETH for deployment

## Installation

```bash
# Clone the repository
git clone <your-repo-url>
cd erc-20-smart-contract

# Install dependencies (if not already installed)
forge install
```

## Project Structure

```
.
├── src/
│   └── ProfessionalToken.sol    # Main token contract
├── test/
│   └── ProfessionalToken.t.sol  # Comprehensive test suite
├── script/
│   └── DeployProfessionalToken.s.sol  # Deployment script
├── lib/                          # Dependencies (OpenZeppelin, forge-std)
├── foundry.toml                  # Foundry configuration
└── README.md                     # This file
```

## Testing

The project includes a comprehensive test suite with 32 tests covering:
- Deployment scenarios
- Token transfers and approvals
- Minting and burning
- Pause functionality
- Ownership management
- EIP-2612 Permit functionality
- Fuzz testing for edge cases

### Run all tests
```bash
forge test
```

### Run with verbose output
```bash
forge test -vv
```

### Run specific test
```bash
forge test --match-test test_Transfer -vvv
```

### Check test coverage
```bash
forge coverage
```

### Generate gas report
```bash
forge test --gas-report
```

## Deployment

### 1. Setup Environment Variables

```bash
# Copy the example environment file
cp .env.example .env

# Edit .env with your values
# - Add your private key (NEVER commit this!)
# - Add RPC URLs from providers like Alchemy or Infura
# - Add Etherscan API key for verification
```

### 2. Deploy to Local Network (Anvil)

```bash
# Terminal 1: Start local node
anvil

# Terminal 2: Deploy
forge script script/DeployProfessionalToken.s.sol \
  --rpc-url http://localhost:8545 \
  --broadcast
```

### 3. Deploy to Sepolia Testnet

```bash
forge script script/DeployProfessionalToken.s.sol \
  --rpc-url $SEPOLIA_RPC_URL \
  --private-key $PRIVATE_KEY \
  --broadcast \
  --verify \
  --etherscan-api-key $ETHERSCAN_API_KEY
```

### 4. Deploy to Mainnet (Production)

**⚠️ WARNING: Double-check everything before mainnet deployment!**

```bash
forge script script/DeployProfessionalToken.s.sol \
  --rpc-url $MAINNET_RPC_URL \
  --private-key $PRIVATE_KEY \
  --broadcast \
  --verify \
  --etherscan-api-key $ETHERSCAN_API_KEY
```

## Contract Customization

### Modify Token Parameters

Edit `script/DeployProfessionalToken.s.sol`:

```solidity
string public constant TOKEN_NAME = "Your Token Name";
string public constant TOKEN_SYMBOL = "SYMBOL";
uint256 public constant INITIAL_SUPPLY = 1_000_000; // in tokens
```

### Remove Minting Capability (Fixed Supply)

If you want a fixed supply token:

1. Remove the `mint()` function from `src/ProfessionalToken.sol`
2. Set desired initial supply in deployment script
3. Re-run tests to ensure nothing breaks

### Adjust Maximum Supply

Edit `src/ProfessionalToken.sol`:

```solidity
uint256 public constant MAX_SUPPLY = 100_000_000 * 10**18; // Change this
```

## Security Considerations

### Before Mainnet Deployment

- [ ] All tests passing
- [ ] Code reviewed by team
- [ ] Consider professional audit (recommended for serious projects)
- [ ] Test deployment on Sepolia testnet
- [ ] Verify contract source code on Etherscan
- [ ] Transfer ownership to multisig (recommended)
- [ ] Document emergency procedures

### Best Practices

1. **Never commit private keys** - Use `.env` (already in `.gitignore`)
2. **Use hardware wallet** - Ledger/Trezor for mainnet deployments
3. **Test thoroughly** - Run all tests and deploy to testnet first
4. **Verify contracts** - Always verify on Etherscan for transparency
5. **Multisig ownership** - Consider Gnosis Safe for production
6. **Monitor contracts** - Set up alerts for unusual activity
7. **Audit if needed** - For high-value tokens, get professional audit

## Common Operations

### After Deployment

#### Mint new tokens (owner only)
```bash
cast send <TOKEN_ADDRESS> \
  "mint(address,uint256)" \
  <RECIPIENT_ADDRESS> \
  1000 \
  --rpc-url $SEPOLIA_RPC_URL \
  --private-key $PRIVATE_KEY
```

#### Pause contract (emergency)
```bash
cast send <TOKEN_ADDRESS> \
  "pause()" \
  --rpc-url $SEPOLIA_RPC_URL \
  --private-key $PRIVATE_KEY
```

#### Transfer ownership
```bash
cast send <TOKEN_ADDRESS> \
  "transferOwnership(address)" \
  <NEW_OWNER_ADDRESS> \
  --rpc-url $SEPOLIA_RPC_URL \
  --private-key $PRIVATE_KEY
```

### Query Token Info

```bash
# Get token name
cast call <TOKEN_ADDRESS> "name()" --rpc-url $SEPOLIA_RPC_URL

# Get balance
cast call <TOKEN_ADDRESS> "balanceOf(address)" <WALLET_ADDRESS> --rpc-url $SEPOLIA_RPC_URL

# Get total supply
cast call <TOKEN_ADDRESS> "totalSupply()" --rpc-url $SEPOLIA_RPC_URL
```

## Use Cases

This token is suitable for:

- **Governance Tokens** - For DAOs and protocol voting
- **Utility Tokens** - Platform access and services
- **Stablecoins** - With appropriate price stabilization mechanisms
- **Reward Tokens** - Loyalty programs and incentives
- **Tokenized Assets** - Representing real-world assets
- **DeFi Applications** - Liquidity pools, staking, lending

## Technical Details

- **Solidity Version**: ^0.8.28
- **OpenZeppelin Version**: 5.5.0
- **Token Standard**: ERC-20
- **Additional Standards**: EIP-2612 (Permit)
- **Decimals**: 18 (standard)
- **License**: MIT

## Resources

- [OpenZeppelin ERC-20 Documentation](https://docs.openzeppelin.com/contracts/5.x/erc20)
- [Foundry Book](https://book.getfoundry.sh/)
- [EIP-2612: Permit Extension](https://eips.ethereum.org/EIPS/eip-2612)
- [Ethereum Development Documentation](https://ethereum.org/en/developers/)

## Contributing

Contributions are welcome! Please:

1. Fork the repository
2. Create a feature branch
3. Add tests for new functionality
4. Ensure all tests pass
5. Submit a pull request

## License

MIT License - see LICENSE file for details

## Disclaimer

This code is provided as-is for educational and development purposes. While built on audited OpenZeppelin contracts, this specific implementation has not been audited. Use at your own risk and consider a professional audit before deploying to mainnet with real value.

---

**Built with Foundry and OpenZeppelin**
