// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {Script, console} from "forge-std/Script.sol";
import {ProfessionalToken} from "../src/ProfessionalToken.sol";

/**
 * @title DeployProfessionalToken
 * @notice Deployment script for ProfessionalToken
 * @dev Use this script to deploy the token to any EVM-compatible network
 *
 * DEPLOYMENT COMMANDS:
 *
 * 1. LOCAL ANVIL (for testing):
 *    forge script script/DeployProfessionalToken.s.sol --rpc-url http://localhost:8545 --broadcast
 *
 * 2. SEPOLIA TESTNET:
 *    forge script script/DeployProfessionalToken.s.sol \
 *      --rpc-url $SEPOLIA_RPC_URL \
 *      --private-key $PRIVATE_KEY \
 *      --broadcast \
 *      --verify \
 *      --etherscan-api-key $ETHERSCAN_API_KEY
 *
 * 3. ETHEREUM MAINNET (use with caution):
 *    forge script script/DeployProfessionalToken.s.sol \
 *      --rpc-url $MAINNET_RPC_URL \
 *      --private-key $PRIVATE_KEY \
 *      --broadcast \
 *      --verify \
 *      --etherscan-api-key $ETHERSCAN_API_KEY
 *
 * ENVIRONMENT VARIABLES NEEDED:
 * - SEPOLIA_RPC_URL: RPC endpoint (get from Alchemy, Infura, etc.)
 * - MAINNET_RPC_URL: Mainnet RPC endpoint
 * - PRIVATE_KEY: Your wallet's private key (NEVER commit this!)
 * - ETHERSCAN_API_KEY: For contract verification
 *
 * IMPORTANT SECURITY NOTES:
 * - NEVER commit private keys to git
 * - Use .env files (add to .gitignore)
 * - Consider using hardware wallets for mainnet
 * - Always test on testnet first
 */
contract DeployProfessionalToken is Script {

    // =============================================================
    //                   DEPLOYMENT CONFIGURATION
    // =============================================================

    /// @notice Token name
    string public constant TOKEN_NAME = "Professional Token";

    /// @notice Token symbol
    string public constant TOKEN_SYMBOL = "PRO";

    /// @notice Initial supply (in token units, not wei)
    /// @dev This will be minted to the deployer address
    uint256 public constant INITIAL_SUPPLY = 1_000_000; // 1 million tokens

    // =============================================================
    //                      MAIN DEPLOYMENT
    // =============================================================

    /**
     * @notice Main deployment function
     * @dev This is called when you run `forge script`
     * @return token The deployed token contract
     */
    function run() external returns (ProfessionalToken token) {
        // Get deployer private key from environment or use default for local testing
        uint256 deployerPrivateKey = vm.envOr("PRIVATE_KEY", uint256(0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80));

        // Start broadcasting transactions
        vm.startBroadcast(deployerPrivateKey);

        // Deploy the token
        token = new ProfessionalToken(
            TOKEN_NAME,
            TOKEN_SYMBOL,
            INITIAL_SUPPLY
        );

        console.log("==============================================");
        console.log("ProfessionalToken deployed successfully!");
        console.log("==============================================");
        console.log("Contract address:", address(token));
        console.log("Token name:", token.name());
        console.log("Token symbol:", token.symbol());
        console.log("Decimals:", token.decimals());
        console.log("Initial supply:", token.totalSupply() / 10**token.decimals(), "tokens");
        console.log("Max supply:", token.MAX_SUPPLY() / 10**token.decimals(), "tokens");
        console.log("Owner:", token.owner());
        console.log("==============================================");

        // Stop broadcasting
        vm.stopBroadcast();

        return token;
    }

    // =============================================================
    //              ALTERNATIVE DEPLOYMENT FUNCTIONS
    // =============================================================

    /**
     * @notice Deploy with custom parameters
     * @param name Custom token name
     * @param symbol Custom token symbol
     * @param initialSupply Custom initial supply (in token units)
     * @return token The deployed token contract
     */
    function deployCustom(
        string memory name,
        string memory symbol,
        uint256 initialSupply
    ) public returns (ProfessionalToken token) {
        uint256 deployerPrivateKey = vm.envOr("PRIVATE_KEY", uint256(0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80));

        vm.startBroadcast(deployerPrivateKey);

        token = new ProfessionalToken(name, symbol, initialSupply);

        console.log("Custom ProfessionalToken deployed:");
        console.log("Address:", address(token));
        console.log("Name:", name);
        console.log("Symbol:", symbol);
        console.log("Initial Supply:", initialSupply);

        vm.stopBroadcast();

        return token;
    }

    /**
     * @notice Deploy with zero initial supply
     * @dev Useful if you want to mint tokens later
     * @return token The deployed token contract
     */
    function deployWithZeroSupply() public returns (ProfessionalToken token) {
        uint256 deployerPrivateKey = vm.envOr("PRIVATE_KEY", uint256(0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80));

        vm.startBroadcast(deployerPrivateKey);

        token = new ProfessionalToken(TOKEN_NAME, TOKEN_SYMBOL, 0);

        console.log("Zero-supply ProfessionalToken deployed:");
        console.log("Address:", address(token));
        console.log("Owner can mint up to:", token.MAX_SUPPLY() / 10**18, "tokens");

        vm.stopBroadcast();

        return token;
    }
}
