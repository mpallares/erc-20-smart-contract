// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/token/ERC20/extensions/ERC20Burnable.sol";
import "@openzeppelin/contracts/token/ERC20/extensions/ERC20Permit.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/Pausable.sol";

/**
 * @title ProfessionalToken
 * @author Your Organization
 * @notice A professional-grade ERC-20 token implementation
 * @dev This contract extends OpenZeppelin's secure implementations with additional features:
 *
 * FEATURES:
 * - Standard ERC-20 functionality (transfer, approve, allowance)
 * - Burnable: Token holders can destroy their own tokens
 * - Pausable: Emergency stop mechanism (owner only)
 * - Permit (EIP-2612): Gasless approvals via signatures
 * - Ownable: Access control for administrative functions
 * - Mintable: Owner can mint new tokens (optional, can be removed)
 *
 * SECURITY CONSIDERATIONS:
 * - Uses OpenZeppelin's audited contracts
 * - Implements checks-effects-interactions pattern
 * - Protected against reentrancy via OpenZeppelin patterns
 * - Owner can pause transfers in emergency situations
 * - Consider removing minting capability before mainnet deployment if fixed supply is desired
 *
 * USE CASES:
 * - Governance tokens
 * - Utility tokens
 * - Reward/loyalty programs
 * - Tokenized assets
 * - DeFi applications
 */
contract ProfessionalToken is ERC20, ERC20Burnable, ERC20Permit, Ownable, Pausable {

    // =============================================================
    //                          CONSTANTS
    // =============================================================

    /// @dev Maximum supply cap to prevent infinite inflation (100 million tokens with 18 decimals)
    uint256 public constant MAX_SUPPLY = 100_000_000 * 10**18;

    // =============================================================
    //                           EVENTS
    // =============================================================

    /// @notice Emitted when tokens are minted
    /// @param to Address receiving the minted tokens
    /// @param amount Amount of tokens minted
    event TokensMinted(address indexed to, uint256 amount);

    /// @notice Emitted when the contract is paused
    event ContractPaused(address indexed by);

    /// @notice Emitted when the contract is unpaused
    event ContractUnpaused(address indexed by);

    // =============================================================
    //                        CONSTRUCTOR
    // =============================================================

    /**
     * @notice Initializes the token with name, symbol, and initial supply
     * @param name_ The name of the token (e.g., "Professional Token")
     * @param symbol_ The symbol of the token (e.g., "PRO")
     * @param initialSupply_ The initial supply to mint to the deployer (in tokens, not wei)
     * @dev Initial supply is minted to the contract deployer (msg.sender)
     * @dev The deployer also becomes the initial owner
     */
    constructor(
        string memory name_,
        string memory symbol_,
        uint256 initialSupply_
    )
        ERC20(name_, symbol_)
        ERC20Permit(name_)
        Ownable(msg.sender)
    {
        uint256 initialSupplyInWei = initialSupply_ * 10**decimals();
        require(initialSupplyInWei <= MAX_SUPPLY, "Initial supply exceeds maximum supply");

        // Mint initial supply to the deployer
        if (initialSupply_ > 0) {
            _mint(msg.sender, initialSupplyInWei);
            emit TokensMinted(msg.sender, initialSupplyInWei);
        }
    }

    // =============================================================
    //                      MINTING FUNCTIONS
    // =============================================================

    /**
     * @notice Mints new tokens (owner only)
     * @param to Address to receive the newly minted tokens
     * @param amount Amount of tokens to mint (in token units, not wei)
     * @dev Can only be called by the contract owner
     * @dev Respects the MAX_SUPPLY cap
     * @dev Consider removing this function if you want a fixed supply token
     */
    function mint(address to, uint256 amount) external onlyOwner {
        require(to != address(0), "Cannot mint to zero address");

        uint256 amountInWei = amount * 10**decimals();
        require(totalSupply() + amountInWei <= MAX_SUPPLY, "Minting would exceed max supply");

        _mint(to, amountInWei);
        emit TokensMinted(to, amountInWei);
    }

    // =============================================================
    //                     PAUSE FUNCTIONS
    // =============================================================

    /**
     * @notice Pauses all token transfers (owner only)
     * @dev Use in emergency situations only
     * @dev Prevents all transfers, mints, and burns while paused
     */
    function pause() external onlyOwner {
        _pause();
        emit ContractPaused(msg.sender);
    }

    /**
     * @notice Unpauses token transfers (owner only)
     */
    function unpause() external onlyOwner {
        _unpause();
        emit ContractUnpaused(msg.sender);
    }

    // =============================================================
    //                    INTERNAL OVERRIDES
    // =============================================================

    /**
     * @dev Override required by Solidity when inheriting from Pausable
     * @dev Adds pause functionality to all transfers
     */
    function _update(
        address from,
        address to,
        uint256 value
    ) internal override whenNotPaused {
        super._update(from, to, value);
    }

    // =============================================================
    //                      VIEW FUNCTIONS
    // =============================================================

    /**
     * @notice Returns the remaining tokens that can be minted
     * @return The amount of tokens that can still be minted before hitting MAX_SUPPLY
     */
    function remainingMintableSupply() external view returns (uint256) {
        return MAX_SUPPLY - totalSupply();
    }

    /**
     * @notice Checks if the contract is currently paused
     * @return True if paused, false otherwise
     */
    function isPaused() external view returns (bool) {
        return paused();
    }
}
