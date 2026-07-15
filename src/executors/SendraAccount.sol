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
▒▒▒▒▒▒▒▒▒▒▒  ▒▒▒▒▒▒▒▒ ▒▒▒▒▒▒▒▒  ▒▒▒▒▒▒          Sendra Account                                                                                                                                     
________________________________________________________________
*/

//SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

import { IAddressProvider } from "../interfaces/IAddressProvider.sol";
import { AccountsManager } from "../storage/AccountsManager.sol";
import { ReentrancyGuard } from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import { ISwapRouter } from "../interfaces/uniswap/ISwapRouter.sol";

/**
 * @title SendraAccount
 * @notice Reusable account contract owned by a single user at a time
 * @dev Each account manages one asset identifier at a time via AccountsManager
 */
contract SendraAccount is ReentrancyGuard {
    IAddressProvider public immutable addressProvider;
    uint256 public immutable id;

    constructor(address _addressProvider, uint256 _id) {
        addressProvider = IAddressProvider(_addressProvider);
        id = _id;
    }

    modifier onlyOwner() {
        address owner = AccountsManager(addressProvider.getAddress("AccountsManager")).getOwner(id);
        if (msg.sender != owner) revert NotOwner();
        _;
    }

    function execute(IUniswapLib.SwapInput calldata input, bool isBuy) public onlyOwner {
        address swapRouter = addressProvider.getAddress("SwapRouter");
        if (isBuy) {
            IERC20(input.tokenIn).transferFrom(msg.sender, address(this), input.amountIn);
        }
        IERC20(input.tokenOut).transfer(swapRouter, input.amountOut);
        ISwapRouter(swapRouter).executeSwap(input);
    }

    function manageAsset(string calldata _assetId) external onlyOwner nonReentrant {
        AccountsManager(addressProvider.getAddress("AccountsManager")).manageAsset(_assetId);
    }

    function getId() external view returns (uint256) {
        return id;
    }

    error NotOwner();
}
