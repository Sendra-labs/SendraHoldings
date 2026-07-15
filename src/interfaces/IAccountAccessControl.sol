//SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

interface IAccountAccessControl {
    function setIsProtocolAccount(address _contract) external;

    function isProtocolAccount(address _contract) external view returns (bool);
}
