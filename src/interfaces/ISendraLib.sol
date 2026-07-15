//SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

library ISendraLib {
    struct PositionParam {
        uint8 paramType;
        string paramName;
    }

    struct FunctionInputs {
        uint8 inputType;
        string inputName;
    }

    struct PositionType {
        string name;
        uint8 origin;
        PositionParam[] positionParams;
        FunctionInputs[] openPositionInputs;
        FunctionInputs[] closePositionInputs;
    }

    struct Position {
        uint128 positionType;
        uint256 id;
        int256 pnl;
        bool isActive;
        bytes[] positionData;
    }

    struct GlobalPosition {
        uint256 totalPositions;
        uint256 activePositions;
        mapping(uint256 => Position) positions;
    }

    struct UserDataField {
        string fieldName;
        uint8 fieldType;
    }

    struct User {
        uint256 id;
        int256 globalPnl;
        GlobalPosition globalPosition;
        uint256 transactionCount;
        bytes[] userData;
        SendraPulse pulse;
    }

    struct SendraPulse {
        GlobalAccumulators globalPulse;
        mapping(uint64 => SpecificAccumulators) specificPulse;
    }

    struct GlobalAccumulators {
        uint256 totalCapitalIn;
        uint256 totalCapitalOut;
        uint256 peakSimultaneousExposure;
        uint256 currentExposure;
        int256 cumulativeRealizedPnl;
        uint256 grossProfit;
        uint256 grossLoss;
        int256 highWaterMark;
        uint256 maxDrawdown;
        uint256 totalPositionsOpened;
        uint256 totalPositionsClosed;
        uint256 winCount;
        uint256 lossCount;
        uint256 totalDurationSeconds;
        uint256 firstActivityTimestamp;
        uint256 lastActivityTimestamp;
        uint256 totalLiquidationEvents;
        uint256 consecutiveLosses;
        uint256 maxConsecutiveLosses;
        uint256 totalLosingCapitalIn;
    }

    struct SpecificAccumulators {
        int256 realizedPnl;
        uint256 totalCapitalIn;
        uint256 totalCapitalOut;
        uint256 winCount;
        uint256 lossCount;
        uint256 totalPositions;
        bytes[] specificMetrics;
    }

    struct UserInfoRead {
        uint256 id;
        int256 globalPnl;
        uint256 totalPositions;
        uint256 activePositions;
        uint256 transactionCount;
        bytes[] userData;
    }

    struct ProtocolStats {
        uint256 totalUsers;
        uint256 totalVolume;
        int256 totalPnl;
        uint256 totalTransactions;
        uint256 totalPositions;
        uint256 totalActivePositions;
        uint256 totalValueLocked;
    }

    struct Partner {
        address member;
        uint256 equity;
        uint256 etherRevenue;
        uint256 usdRevenue;
        uint256 equitySold;
    }

    struct DeFiParam {
        uint8 _type;
        bytes v;
        address w;
        uint256 x;
        int256 y;
        bool z;
    }
}
