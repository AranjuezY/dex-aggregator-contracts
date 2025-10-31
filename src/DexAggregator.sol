// SPDX-License-Identifier: MIT
pragma solidity 0.8.20;

import {IUniswapV2Router} from "./IUniswapV2Router.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";

/**
 * @title DexAggregator
 * @notice A minimal contract to aggregate a single DEX (Uniswap V2) for swapping.
 * @dev The contract must be approved by the user to spend the input token before calling swap.
 */
contract DexAggregator {
    // Enables access to safeTransferFrom, safeIncreaseAllowance, etc. on IERC20 instances
    using SafeERC20 for IERC20;

    address public owner;
    IUniswapV2Router public router;

    event RouterAdded(address indexed newRouter);
    event SwapExecuted(
        address indexed tokenIn,
        address indexed tokenOut,
        uint256 amountIn,
        uint256 amountOut
    );

    constructor() {
        owner = msg.sender;
    }

    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can call");
        _;
    }

    /**
     * @notice Allows the owner to set the DEX router address.
     * @param _routerAddress The address of the Uniswap V2 Router contract.
     */
    function addRouter(address _routerAddress) public onlyOwner {
        router = IUniswapV2Router(_routerAddress);
        emit RouterAdded(_routerAddress);
    }

    /**
     * @notice Swaps an exact amount of tokens through the configured Uniswap V2 Router.
     * @dev 1. Transfers input token from user to this contract.
     * 2. Safely approves the router to spend the token from this contract (mitigating ERC20 race condition).
     * 3. Calls the router's swap function.
     * @param amountIn The exact amount of input tokens to send.
     * @param amountOutMin The minimum acceptable amount of output tokens.
     * @param path The path of the swap (e.g., [WETH, DAI]).
     * @param to The address to receive the output tokens.
     * @param deadline Unix timestamp after which the transaction will revert.
     * @return amounts The amounts of tokens in and out.
     */
    function swapExactTokensForTokens(
        uint256 amountIn,
        uint256 amountOutMin,
        address[] calldata path,
        address to,
        uint256 deadline
    ) external returns (uint256[] memory amounts) {
        require(address(router) != address(0), "Router not set");

        address tokenInAddress = path[0];
        IERC20 tokenInContract = IERC20(tokenInAddress);

        // 1. Transfer input token from the user (msg.sender) to this contract
        tokenInContract.safeTransferFrom(msg.sender, address(this), amountIn);

        // 2. SAFELY APPROVE THE ROUTER (MITIGATING RACE CONDITION)
        // Get the current allowance for the router
        uint256 currentAllowance = tokenInContract.allowance(
            address(this),
            address(router)
        );

        // Only update allowance if it's not exactly the amount we need
        if (currentAllowance != amountIn) {
            // Step 2a: Decrease to zero first if the allowance is non-zero.
            // This is the critical security step to avoid the allowance race condition.
            if (currentAllowance > 0) {
                tokenInContract.safeDecreaseAllowance(
                    address(router),
                    currentAllowance
                );
            }
            // Step 2b: Set the required allowance using safeIncreaseAllowance (now starting from 0).
            tokenInContract.safeIncreaseAllowance(address(router), amountIn);
        }

        // 3. Call the router's swap function
        amounts = router.swapExactTokensForTokens(
            amountIn,
            amountOutMin,
            path,
            to,
            deadline
        );

        emit SwapExecuted(
            tokenInAddress,
            path[path.length - 1],
            amounts[0],
            amounts[path.length - 1]
        );
        return amounts;
    }

    /**
     * @notice Returns the expected amount of output tokens for a given input amount and path.
     * @dev Implements the 'quote' function required by the frontend ABI.
     * @param amountIn The amount of input tokens.
     * @param path The path of the swap (e.g., [WETH, DAI]).
     * @return amountOut The expected amount of output tokens.
     */
    function quote(
        uint256 amountIn,
        address[] calldata path
    ) public view returns (uint256 amountOut) {
        require(address(router) != address(0), "Router not set");

        uint256[] memory amounts = router.getAmountsOut(amountIn, path);

        return amounts[amounts.length - 1];
    }
}
