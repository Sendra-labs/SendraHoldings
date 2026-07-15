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
▒▒▒▒▒▒▒▒▒▒▒  ▒▒▒▒▒▒▒▒ ▒▒▒▒▒▒▒▒  ▒▒▒▒▒▒          Accounts Manager                                                                                                                                     
________________________________________________________________
*/

//SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

import { IRoles } from "../interfaces/IRoles.sol";
import { IAddressProvider } from "../interfaces/IAddressProvider.sol";
import { IAccountAccessControl } from "../interfaces/IAccountAccessControl.sol";
import { AccountsFactory } from "../executors/AccountsFactory.sol";
import { SendraAccount } from "../executors/SendraAccount.sol";
import { ReentrancyGuard } from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

/**
 * @title AccountsManager
 * @notice Manages the lifecycle of SendraAccount instances for efficient resource reuse
 * @dev Implements an account pool system. Accounts are pooled when they have no assigned asset
 *      and can be claimed by new users. Each account manages a single asset at a time.
 */
contract AccountsManager is ReentrancyGuard {
    IRoles public immutable roles;
    IAddressProvider public immutable addressProvider;

    constructor(address _addressProvider) {
        addressProvider = IAddressProvider(_addressProvider);
        roles = IRoles(addressProvider.getAddress("Roles"));
    }

    modifier onlyProtocol() {
        if (!roles.isProtocolContract(msg.sender)) revert SenderNotAllowed();
        _;
    }

    modifier onlyAccount(address _account) {
        if (!IAccountAccessControl(addressProvider.getAddress("AccountAccessControl")).isProtocolAccount(_account)) {
            revert SenderNotAllowed();
        }
        _;
    }

    struct Account {
        address owner;
        address account;
    }

    struct Batch {
        uint256 availableCount;
        uint256[] accountIds;
    }

    uint256 public accountCount;
    uint256 public batchId;
    uint256 public constant MAX_BATCH_SIZE = 100;

    mapping(uint256 => Account) public accounts;
    mapping(uint256 => Batch) public availableAccountsBatch;

    /// @notice Single asset identifier assigned to each account. Empty string means available.
    mapping(uint256 => string) public accountAsset;

    event AccountDeployed(address indexed owner, address indexed account, uint256 indexed accountId);
    event AccountClaimed(address indexed user, uint256 indexed accountId);
    event AssetAssigned(uint256 indexed accountId, string assetId);
    event AssetCleared(uint256 indexed accountId, string assetId);

    function initializeAccount(address _owner) public nonReentrant returns (address _accountAddress) {
        (uint256 _accountId, uint256 _batchId, address accountAddress, bool _isAvailable) = getAvailableAccount();
        if (!_isAvailable) {
            _accountAddress = deployAccount(_owner);
            return _accountAddress;
        }

        claimAvailableAccount(_accountId, _batchId, _owner);
        return accountAddress;
    }

    function deployAccount(address _owner) internal returns (address) {
        AccountsFactory factory = AccountsFactory(addressProvider.getAddress("AccountsFactory"));
        address account = factory.deploy(accountCount);
        addAccount(account, _owner);
        emit AccountDeployed(_owner, account, accountCount - 1);
        return account;
    }

    function addAccount(address _account, address _owner) internal {
        accounts[accountCount] = Account(_owner, _account);
        IAccountAccessControl(addressProvider.getAddress("AccountAccessControl")).setIsProtocolAccount(_account);
        accountCount++;
    }

    function claimAvailableAccount(uint256 _accountId, uint256 _batchId, address _owner) internal {
        if (accounts[_accountId].owner != address(0)) revert AccountNotAvailable();
        setOwner(_accountId, _owner);
        deleteAvailableAccount(_accountId, _batchId);
        emit AccountClaimed(_owner, _accountId);
    }

    function deleteAvailableAccount(uint256 _accountId, uint256 _batchId) internal {
        availableAccountsBatch[_batchId].availableCount--;
        uint256 len = availableAccountsBatch[_batchId].accountIds.length;
        if (availableAccountsBatch[_batchId].accountIds[len - 1] != _accountId) revert InvalidAccountId();
        availableAccountsBatch[_batchId].accountIds.pop();
    }

    function setOwner(uint256 _accountId, address _newOwner) internal {
        accounts[_accountId].owner = _newOwner;
    }

    function setAvailable(uint256 _accountId) public onlyProtocol {
        bool isAdded = false;
        bool _isAvailable = isAvailable(_accountId);
        if (getOwner(_accountId) != address(0)) {
            if (_isAvailable) {
                for (uint256 i = 0; i < batchId + 1; i++) {
                    if (!isBatchFilled(i)) {
                        availableAccountsBatch[i].availableCount++;
                        availableAccountsBatch[i].accountIds.push(_accountId);
                        isAdded = true;
                        break;
                    }
                }
                if (!isAdded) {
                    batchId++;
                    uint256[] memory accountIds = new uint256[](1);
                    accountIds[0] = _accountId;
                    availableAccountsBatch[batchId] = Batch(1, accountIds);
                }
                setOwner(_accountId, address(0));
            }
        }
    }

    /**
     * @notice Assigns a single asset identifier to an account
     * @dev Only callable by the account contract itself. One asset per account.
     */
    function manageAsset(string calldata _assetId) external onlyAccount(msg.sender) {
        uint256 _accountId = SendraAccount(msg.sender).getId();
        if (accounts[_accountId].account != msg.sender) revert SenderNotAllowed();
        if (bytes(accountAsset[_accountId]).length != 0) revert AssetAlreadyAssigned();
        accountAsset[_accountId] = _assetId;
        emit AssetAssigned(_accountId, _assetId);
    }

    /**
     * @notice Clears the asset assigned to an account when its position is closed
     */
    function clearAsset(uint256 _accountId) external onlyProtocol {
        string memory assetId = accountAsset[_accountId];
        if (bytes(assetId).length == 0) revert AssetNotFound();
        delete accountAsset[_accountId];
        emit AssetCleared(_accountId, assetId);
    }

    function isAvailable(uint256 _accountId) public view returns (bool) {
        return bytes(accountAsset[_accountId]).length == 0;
    }

    function isAssetAssigned(uint256 _accountId) public view returns (bool) {
        return bytes(accountAsset[_accountId]).length != 0;
    }

    function accountHasAsset(string calldata _assetId, uint256 _accountId) public view returns (bool) {
        return keccak256(bytes(accountAsset[_accountId])) == keccak256(bytes(_assetId));
    }

    function getOwner(uint256 _accountId) public view returns (address) {
        return accounts[_accountId].owner;
    }

    function getBatchAvailableCount(uint256 _batchId) public view returns (uint256) {
        return availableAccountsBatch[_batchId].availableCount;
    }

    function isBatchFilled(uint256 _batchId) public view returns (bool) {
        return availableAccountsBatch[_batchId].availableCount == MAX_BATCH_SIZE;
    }

    function getAvailableAccount() public view returns (uint256, uint256, address, bool) {
        for (uint256 i = 0; i < batchId + 1; i++) {
            uint256 availableCount = availableAccountsBatch[i].availableCount;
            if (availableCount > 0) {
                uint256 _id = availableAccountsBatch[i].accountIds[availableCount - 1];
                return (_id, i, accounts[_id].account, true);
            }
        }
        return (0, 0, address(0), false);
    }

    error SenderNotAllowed();
    error AccountNotAvailable();
    error InvalidAccountId();
    error AssetNotFound();
    error AssetAlreadyAssigned();
}
