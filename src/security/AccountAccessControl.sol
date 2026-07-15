/*
________________________________________________________________

  █████████                          █████                    
 ███▒▒▒▒▒███                        ▒▒███                     
▒███    ▒▒▒   ██████  ████████    ███████  ████████   ██████  
▒▒█████████  ███▒▒███▒▒███▒▒███  ███▒▒███ ▒▒███▒▒███ ▒▒▒▒▒███ 
 ▒▒▒▒▒▒▒▒███▒███████  ▒███ ▒███ ▒███ ▒███  ▒███ ▒▒▒   ███████ 
 ███    ▒███▒███▒▒▒   ▒███ ▒███ ▒███ ▒███  ▒███      ███▒▒███ 
▒▒█████████ ▒▒██████  ████ █████▒▒████████ █████    ▒▒████████
 ▒▒▒▒▒▒▒▒▒   ▒▒▒▒▒▒  ▒▒▒▒ ▒▒▒▒▒  ▒▒▒▒▒▒▒▒ ▒▒▒▒▒      ▒▒▒▒▒▒▒▒                                        
                                                              
 █████                 █████                                  
▒▒███                 ▒▒███                                   
 ▒███         ██████   ▒███████   █████                       
 ▒███        ▒▒▒▒▒███  ▒███▒▒███ ███▒▒                        
 ▒███         ███████  ▒███ ▒███▒▒█████                       
 ▒███      █ ███▒▒███  ▒███ ▒███ ▒▒▒▒███                      
 ███████████▒▒████████ ████████  ██████                       
▒▒▒▒▒▒▒▒▒▒▒  ▒▒▒▒▒▒▒▒ ▒▒▒▒▒▒▒▒  ▒▒▒▒▒▒     Account Access Control                                                                                                                                     
________________________________________________________________
*/

//SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

import { IAddressProvider } from "../interfaces/IAddressProvider.sol";
import { IRoles } from "../interfaces/IRoles.sol";
import { IAccountAccessControl } from "../interfaces/IAccountAccessControl.sol";

/**
 * @title AccountAccessControl
 * @notice Registry of SendraAccount contracts authorized to interact with the protocol
 */
contract AccountAccessControl is IAccountAccessControl {
    IAddressProvider public immutable addressProvider;

    constructor(address _addressProvider) {
        addressProvider = IAddressProvider(_addressProvider);
    }

    modifier onlyProtocol() {
        if (!IRoles(addressProvider.getAddress("Roles")).isProtocolContract(msg.sender)) revert SenderNotAllowed();
        _;
    }

    mapping(address => bool) public isAccount;

    function setIsProtocolAccount(address _contract) public onlyProtocol {
        isAccount[_contract] = true;
    }

    function isProtocolAccount(address _contract) public view returns (bool) {
        return isAccount[_contract];
    }

    error SenderNotAllowed();
}
