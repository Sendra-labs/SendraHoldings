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
▒▒▒▒▒▒▒▒▒▒▒  ▒▒▒▒▒▒▒▒ ▒▒▒▒▒▒▒▒  ▒▒▒▒▒▒          Accounts Factory                                                                                                                                     
________________________________________________________________
*/

//SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

import { SendraAccount } from "./SendraAccount.sol";
import { IAddressProvider } from "../interfaces/IAddressProvider.sol";
import { IRoles } from "../interfaces/IRoles.sol";

/**
 * @title AccountsFactory
 * @notice Factory for deploying SendraAccount instances
 * @dev Only AccountsManager is authorized to deploy accounts through this factory
 */
contract AccountsFactory {
    IAddressProvider public immutable addressProvider;
    IRoles public immutable roles;

    constructor(address _addressProvider) {
        addressProvider = IAddressProvider(_addressProvider);
        roles = IRoles(addressProvider.getAddress("Roles"));
    }

    modifier onlyProtocol() {
        if (!roles.isProtocolContract(msg.sender)) revert SenderNotAllowed();
        _;
    }

    function deploy(uint256 _id) external onlyProtocol returns (address) {
        address manager = addressProvider.getAddress("AccountsManager");
        if (msg.sender != manager) revert SenderNotAllowed();
        SendraAccount account = new SendraAccount(address(addressProvider), _id);
        return address(account);
    }

    error SenderNotAllowed();
}
