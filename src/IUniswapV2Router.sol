// SPDX-License-Identifier: MIT
pragma solidity 0.8.20;

/**
 * @title IUniswapV2Router
 * @notice A minimal interface for interacting with the Uniswap V2 Router 02 contract.
 * @dev Only includes functions necessary for the WETH/DAI swap test.
 */
interface IUniswapV2Router {
    /**
     * @notice Given an input amount of an asset and a path of token addresses, 
     * returns the amounts of the output assets.
     * @dev Used by the aggregator to determine the expected swap outcome before execution.
     * @param amountIn The amount of the input token.
     * @param path The path of the swap (e.g., [WETH, DAI]).
     * @return amounts The amounts of tokens out (starting with amountIn and ending with the final output).
     */
    function getAmountsOut(uint256 amountIn, address[] calldata path)
        external
        view
        returns (uint256[] memory amounts);

    /**
     * @notice Swaps an exact amount of input tokens for as many output tokens as possible.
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
    ) external returns (uint256[] memory amounts);
}
