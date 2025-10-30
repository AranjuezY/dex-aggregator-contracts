// SPDX-License-Identifier: MIT
pragma solidity 0.8.20;

import {Test, console} from "forge-std/Test.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {DexAggregator} from "../src/DexAggregator.sol";
import {IUniswapV2Router} from "../src/IUniswapV2Router.sol"; // Your interface

/**
 * @title IWETH
 * @notice Minimal interface for the WETH contract's deposit function.
 */
interface IWETH {
    function deposit() external payable;

    function withdraw(uint256 amount) external;
}

contract DexAggregatorTest is Test {
    using SafeERC20 for IERC20;

    // --- CONTRACT ADDRESSES (Ethereum Mainnet) ---
    address constant WETH_ADDRESS = 0xC02aaA39b223FE8D0A0e5C4F27eAD9083C756Cc2; // WETH
    address constant DAI_ADDRESS = 0x6B175474E89094C44Da98b954EedeAC495271d0F; // DAI
    address constant UNISWAP_V2_ROUTER =
        0x7a250d5630B4cF539739dF2C5dAcb4c659F2488D; // Real Router

    // A known Mainnet account with WETH (often called a 'whale')
    address constant WETH_WHALE = 0x40ec5B33f54e0E8A33A975908C5BA1c14e5BbbDf;
    uint256 constant WETH_AMOUNT_IN = 1 ether; // 1 WETH

    DexAggregator aggregator;
    IERC20 weth;
    IERC20 dai;

    function setUp() public {
        // 1. Initialize token interfaces
        weth = IERC20(WETH_ADDRESS);
        dai = IERC20(DAI_ADDRESS);

        // 2. Deploy your Aggregator
        aggregator = new DexAggregator();

        // 3. Register the router (assuming your DexAggregator has an owner-only function for this)
        // If your aggregator adds routers in the constructor, skip this
        vm.startPrank(aggregator.owner()); // Assuming the test contract is the owner
        aggregator.addRouter(UNISWAP_V2_ROUTER);
        vm.stopPrank();

        // 4. Fund the Whale with ETH to pay for WETH gas/deposit.
        // vm.deal is a Foundry cheatcode to give an account ETH instantly on the local fork
        vm.deal(WETH_WHALE, 10 ether);

        // 5. Impersonate the whale and acquire WETH (if not done in DexAggregator)
        // Since the whale might hold ETH but need WETH to swap, we'll deposit ETH into WETH contract
        // We use another cheatcode: vm.startPrank
        vm.startPrank(WETH_WHALE);
        // Deposit ETH to get WETH on the forked chain
        IWETH(WETH_ADDRESS).deposit{value: WETH_AMOUNT_IN}();

        // Approve the DexAggregator to spend the whale's WETH
        weth.approve(address(aggregator), WETH_AMOUNT_IN);
        vm.stopPrank();

        // Verify the whale has WETH
        console.log("Whale WETH Balance:", weth.balanceOf(WETH_WHALE));
    }

    function testSwapWethForDai() public {
        // --- 1. SET UP THE TRADE PATH AND MINIMUM EXPECTED OUTCOME ---
        address[] memory path = new address[](2);
        path[0] = WETH_ADDRESS;
        path[1] = DAI_ADDRESS;

        // Use the aggregator's view function (which internally calls the real router's getAmountsOut)
        // This is necessary to determine the minimum expected amount for security checks
        uint256[] memory amountsOut = aggregator.getAmountsOut(
            WETH_AMOUNT_IN,
            path
        );
        uint256 expectedDaiOut = amountsOut[path.length - 1]; // Last amount in path is the output token

        // Set a high slippage tolerance for the test (e.g., 90% of expected amount)
        uint256 amountOutMin = (expectedDaiOut * 90) / 100;

        console.log("Expected DAI out (pre-swap):", expectedDaiOut);
        console.log("AmountOutMin:", amountOutMin);

        // --- 2. EXECUTE THE SWAP ---
        vm.prank(WETH_WHALE);
        weth.approve(address(aggregator), WETH_AMOUNT_IN);

        uint256 initialWethBalance = weth.balanceOf(WETH_WHALE);
        uint256 initialDaiBalance = dai.balanceOf(WETH_WHALE);

        // Impersonate the whale to execute the swap on the aggregator
        vm.prank(WETH_WHALE);
        aggregator.swapExactTokensForTokens(
            WETH_AMOUNT_IN,
            amountOutMin,
            path,
            WETH_WHALE, // Recipient is the whale
            block.timestamp + 100 // Deadline
        );

        // --- 3. ASSERTIONS ---
        uint256 finalWethBalance = weth.balanceOf(WETH_WHALE);
        uint256 finalDaiBalance = dai.balanceOf(WETH_WHALE);

        // Calculate the amount of DAI received
        uint256 daiReceived = finalDaiBalance - initialDaiBalance;

        assertEq(
            finalWethBalance,
            initialWethBalance - WETH_AMOUNT_IN,
            "WETH balance did not decrease by the exact input amount."
        );
        assertGe(daiReceived, amountOutMin, "Received less than amountOutMin.");

        console.log("Final DAI Balance:", finalDaiBalance);
    }
}
