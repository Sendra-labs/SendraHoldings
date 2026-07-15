//SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

import { IUniswapLib } from "./IUniswapLib.sol";

interface ISwapRouter {
    function universalRouter() external view returns (address);

    function atomicSwap(IUniswapLib.SwapInput calldata input1, IUniswapLib.SwapInput calldata input2) external;

    function executeSwap(IUniswapLib.SwapInput calldata input) external;

    error InsufficientTokenInBalance(address tokenIn, uint256 balance, uint256 required);
}
