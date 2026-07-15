//SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

interface IAddressProvider {
    function roles() external view returns (address);

    function addressMap(string calldata contractName) external view returns (address);

    function getAddress(string calldata contractName) external view returns (address);

    function setAddress(string calldata contractName, address _address) external;

    event ContractAddressUpdated(string indexed contractName, address indexed _address);

    error AddressNotFound(string contractName);
}
