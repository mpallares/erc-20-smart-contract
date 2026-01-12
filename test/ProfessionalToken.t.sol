// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {Test, console} from "forge-std/Test.sol";
import {ProfessionalToken} from "../src/ProfessionalToken.sol";

/**
 * @title ProfessionalTokenTest
 * @notice Comprehensive test suite for ProfessionalToken
 * @dev Tests all functionality including edge cases and security scenarios
 */
contract ProfessionalTokenTest is Test {
    // =============================================================
    //                       TEST SETUP
    // =============================================================

    ProfessionalToken public token;

    // Test addresses
    address public owner;
    address public alice;
    address public bob;
    address public charlie;

    // Token configuration
    string constant TOKEN_NAME = "Professional Token";
    string constant TOKEN_SYMBOL = "PRO";
    uint256 constant INITIAL_SUPPLY = 1_000_000; // 1 million tokens
    uint256 constant MAX_SUPPLY = 100_000_000 * 10**18; // 100 million with decimals

    // Events to test
    event TokensMinted(address indexed to, uint256 amount);
    event ContractPaused(address indexed by);
    event ContractUnpaused(address indexed by);

    /// @dev Runs before each test
    function setUp() public {
        // Create test addresses
        owner = address(this); // Test contract is owner
        alice = makeAddr("alice");
        bob = makeAddr("bob");
        charlie = makeAddr("charlie");

        // Deploy token with initial supply
        token = new ProfessionalToken(TOKEN_NAME, TOKEN_SYMBOL, INITIAL_SUPPLY);
    }

    // =============================================================
    //                   DEPLOYMENT TESTS
    // =============================================================

    function test_DeploymentSuccess() public view {
        assertEq(token.name(), TOKEN_NAME);
        assertEq(token.symbol(), TOKEN_SYMBOL);
        assertEq(token.decimals(), 18);
        assertEq(token.totalSupply(), INITIAL_SUPPLY * 10**18);
        assertEq(token.balanceOf(owner), INITIAL_SUPPLY * 10**18);
        assertEq(token.owner(), owner);
        assertFalse(token.paused());
    }

    function test_DeploymentWithZeroSupply() public {
        ProfessionalToken newToken = new ProfessionalToken(TOKEN_NAME, TOKEN_SYMBOL, 0);
        assertEq(newToken.totalSupply(), 0);
        assertEq(newToken.balanceOf(address(this)), 0);
    }

    function test_RevertDeploymentExceedsMaxSupply() public {
        vm.expectRevert("Initial supply exceeds maximum supply");
        new ProfessionalToken(TOKEN_NAME, TOKEN_SYMBOL, 100_000_001);
    }

    // =============================================================
    //                    TRANSFER TESTS
    // =============================================================

    function test_Transfer() public {
        uint256 transferAmount = 1000 * 10**18;

        vm.expectEmit(true, true, false, true);
        emit IERC20.Transfer(owner, alice, transferAmount);

        bool success = token.transfer(alice, transferAmount);

        assertTrue(success);
        assertEq(token.balanceOf(alice), transferAmount);
        assertEq(token.balanceOf(owner), (INITIAL_SUPPLY * 10**18) - transferAmount);
    }

    function test_TransferFrom() public {
        uint256 transferAmount = 1000 * 10**18;

        // Owner approves Alice to spend tokens
        token.approve(alice, transferAmount);

        // Alice transfers tokens from owner to bob
        vm.prank(alice);
        bool success = token.transferFrom(owner, bob, transferAmount);

        assertTrue(success);
        assertEq(token.balanceOf(bob), transferAmount);
        assertEq(token.allowance(owner, alice), 0);
    }

    function test_RevertTransferInsufficientBalance() public {
        vm.prank(alice); // Alice has no tokens
        vm.expectRevert();
        token.transfer(bob, 1000 * 10**18);
    }

    function test_RevertTransferToZeroAddress() public {
        vm.expectRevert();
        token.transfer(address(0), 1000 * 10**18);
    }

    // =============================================================
    //                    APPROVAL TESTS
    // =============================================================

    function test_Approve() public {
        uint256 approvalAmount = 5000 * 10**18;

        vm.expectEmit(true, true, false, true);
        emit IERC20.Approval(owner, alice, approvalAmount);

        bool success = token.approve(alice, approvalAmount);

        assertTrue(success);
        assertEq(token.allowance(owner, alice), approvalAmount);
    }

    function test_ModifyAllowance() public {
        uint256 initialAllowance = 1000 * 10**18;
        uint256 newAllowance = 1500 * 10**18;

        token.approve(alice, initialAllowance);
        assertEq(token.allowance(owner, alice), initialAllowance);

        // Change allowance to new value
        token.approve(alice, newAllowance);
        assertEq(token.allowance(owner, alice), newAllowance);
    }

    function test_RevokeAllowance() public {
        uint256 initialAllowance = 1000 * 10**18;

        token.approve(alice, initialAllowance);
        assertEq(token.allowance(owner, alice), initialAllowance);

        // Revoke by setting to zero
        token.approve(alice, 0);
        assertEq(token.allowance(owner, alice), 0);
    }

    // =============================================================
    //                      BURN TESTS
    // =============================================================

    function test_Burn() public {
        uint256 burnAmount = 500 * 10**18;
        uint256 initialBalance = token.balanceOf(owner);
        uint256 initialSupply = token.totalSupply();

        token.burn(burnAmount);

        assertEq(token.balanceOf(owner), initialBalance - burnAmount);
        assertEq(token.totalSupply(), initialSupply - burnAmount);
    }

    function test_BurnFrom() public {
        uint256 burnAmount = 500 * 10**18;

        // Transfer tokens to Alice
        token.transfer(alice, burnAmount);

        // Alice approves owner to burn her tokens
        vm.prank(alice);
        token.approve(owner, burnAmount);

        uint256 initialSupply = token.totalSupply();

        // Owner burns Alice's tokens
        token.burnFrom(alice, burnAmount);

        assertEq(token.balanceOf(alice), 0);
        assertEq(token.totalSupply(), initialSupply - burnAmount);
    }

    function test_RevertBurnExceedsBalance() public {
        vm.prank(alice); // Alice has no tokens
        vm.expectRevert();
        token.burn(100 * 10**18);
    }

    // =============================================================
    //                     MINTING TESTS
    // =============================================================

    function test_Mint() public {
        uint256 mintAmount = 10_000;
        uint256 mintAmountWei = mintAmount * 10**18;

        vm.expectEmit(true, false, false, true);
        emit TokensMinted(alice, mintAmountWei);

        token.mint(alice, mintAmount);

        assertEq(token.balanceOf(alice), mintAmountWei);
        assertEq(token.totalSupply(), (INITIAL_SUPPLY * 10**18) + mintAmountWei);
    }

    function test_RevertMintByNonOwner() public {
        vm.prank(alice);
        vm.expectRevert();
        token.mint(bob, 1000);
    }

    function test_RevertMintToZeroAddress() public {
        vm.expectRevert("Cannot mint to zero address");
        token.mint(address(0), 1000);
    }

    function test_RevertMintExceedsMaxSupply() public {
        // Mint up to near max supply
        uint256 remainingSpace = token.remainingMintableSupply();
        uint256 overMaxAmount = (remainingSpace / 10**18) + 1;

        vm.expectRevert("Minting would exceed max supply");
        token.mint(alice, overMaxAmount);
    }

    function test_RemainingMintableSupply() public view {
        uint256 expected = MAX_SUPPLY - (INITIAL_SUPPLY * 10**18);
        assertEq(token.remainingMintableSupply(), expected);
    }

    // =============================================================
    //                     PAUSE TESTS
    // =============================================================

    function test_Pause() public {
        vm.expectEmit(true, false, false, false);
        emit ContractPaused(owner);

        token.pause();

        assertTrue(token.paused());
        assertTrue(token.isPaused());
    }

    function test_Unpause() public {
        token.pause();

        vm.expectEmit(true, false, false, false);
        emit ContractUnpaused(owner);

        token.unpause();

        assertFalse(token.paused());
        assertFalse(token.isPaused());
    }

    function test_RevertPauseByNonOwner() public {
        vm.prank(alice);
        vm.expectRevert();
        token.pause();
    }

    function test_RevertUnpauseByNonOwner() public {
        token.pause();

        vm.prank(alice);
        vm.expectRevert();
        token.unpause();
    }

    function test_RevertTransferWhenPaused() public {
        token.pause();

        vm.expectRevert();
        token.transfer(alice, 1000 * 10**18);
    }

    function test_RevertMintWhenPaused() public {
        token.pause();

        vm.expectRevert();
        token.mint(alice, 1000);
    }

    function test_RevertBurnWhenPaused() public {
        token.pause();

        vm.expectRevert();
        token.burn(100 * 10**18);
    }

    // =============================================================
    //                   OWNERSHIP TESTS
    // =============================================================

    function test_TransferOwnership() public {
        token.transferOwnership(alice);

        assertEq(token.owner(), alice);
    }

    function test_RenounceOwnership() public {
        token.renounceOwnership();

        assertEq(token.owner(), address(0));
    }

    function test_RevertTransferOwnershipByNonOwner() public {
        vm.prank(alice);
        vm.expectRevert();
        token.transferOwnership(bob);
    }

    // =============================================================
    //                    PERMIT TESTS (EIP-2612)
    // =============================================================

    function test_Permit() public {
        uint256 privateKey = 0xA11CE;
        address aliceWithKey = vm.addr(privateKey);

        // Give Alice some tokens
        token.transfer(aliceWithKey, 1000 * 10**18);

        uint256 permitAmount = 500 * 10**18;
        uint256 deadline = block.timestamp + 1 hours;

        // Create permit signature
        bytes32 structHash = keccak256(
            abi.encode(
                keccak256("Permit(address owner,address spender,uint256 value,uint256 nonce,uint256 deadline)"),
                aliceWithKey,
                bob,
                permitAmount,
                token.nonces(aliceWithKey),
                deadline
            )
        );

        bytes32 digest = keccak256(
            abi.encodePacked("\x19\x01", token.DOMAIN_SEPARATOR(), structHash)
        );

        (uint8 v, bytes32 r, bytes32 s) = vm.sign(privateKey, digest);

        // Execute permit
        token.permit(aliceWithKey, bob, permitAmount, deadline, v, r, s);

        assertEq(token.allowance(aliceWithKey, bob), permitAmount);
    }

    // =============================================================
    //                     FUZZ TESTS
    // =============================================================

    /// @dev Fuzz test transfers with random amounts
    function testFuzz_Transfer(uint256 amount) public {
        // Bound amount to available balance
        amount = bound(amount, 0, token.balanceOf(owner));

        uint256 ownerBalanceBefore = token.balanceOf(owner);
        uint256 aliceBalanceBefore = token.balanceOf(alice);

        token.transfer(alice, amount);

        assertEq(token.balanceOf(owner), ownerBalanceBefore - amount);
        assertEq(token.balanceOf(alice), aliceBalanceBefore + amount);
    }

    /// @dev Fuzz test minting with random amounts (respecting max supply)
    function testFuzz_Mint(uint256 amount) public {
        uint256 maxMintable = token.remainingMintableSupply() / 10**18;
        amount = bound(amount, 0, maxMintable);

        uint256 supplyBefore = token.totalSupply();

        token.mint(alice, amount);

        assertEq(token.totalSupply(), supplyBefore + (amount * 10**18));
    }

    /// @dev Fuzz test burning with random amounts
    function testFuzz_Burn(uint256 amount) public {
        amount = bound(amount, 0, token.balanceOf(owner));

        uint256 supplyBefore = token.totalSupply();

        token.burn(amount);

        assertEq(token.totalSupply(), supplyBefore - amount);
    }
}

// Helper interface for events
interface IERC20 {
    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);
}
