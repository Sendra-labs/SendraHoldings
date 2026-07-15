//SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

interface IAssetManager {
    function getAsset(string calldata assetId) external view returns (address);

    function isAssetRegistered(string calldata assetId) external view returns (bool);
}
