//SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

type Currency is address;

struct PoolKey {
    Currency currency0;
    Currency currency1;
    uint24 fee;
    int24 tickSpacing;
    address hooks;
}

library IUniswapLib {
    enum Protocol {
        UniswapV2,
        UniswapV3,
        UniswapV4
    }

    struct SwapInstruction {
        Protocol protocol;
        address tokenIn;
        address tokenOut;
        uint256 amountIn;
        uint256 amountOut;
        address poolOrPair;
        uint24 fee;
        PoolKey poolKey;
    }

    struct SwapInput {
        address tokenIn;
        address tokenOut;
        SwapInstruction[] swapInstructions;
        uint256 amountIn0;
        address to;
    }

    struct ProvideLiquidityInput {
        Protocol protocol;
        address token0;
        address token1;
        address recipient;
        address user;
        uint256 amount0;
        uint256 amount1;
        int24 tickLower;
        int24 tickUpper;
        uint24 fee;
    }

    struct ExecuteProvideLiquidityInput {
        SwapInput swapInput0;
        SwapInput swapInput1;
        ProvideLiquidityInput provideLiquidityInput;
        bool isSendraRecipient;
    }

    struct CollectParams {
        uint128 uniId;
        uint256 positionId;
        bool isWithdraw;
        address user;
    }

    struct WithdrawLiquidityInput {
        uint128 uniId;
        uint256 positionId;
        address user;
    }

    struct ExecuteWithdrawLiquidityAndCollectFees {
        WithdrawLiquidityInput withdrawLiquidityInput;
        SwapInput swapInput0;
        SwapInput swapInput1;
    }

    struct ExecuteCollectFeesOnly {
        CollectParams collectParams;
        SwapInput swapInput0;
        SwapInput swapInput1;
    }
}
