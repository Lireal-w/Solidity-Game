// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/access/AccessControl.sol";
import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";

contract AToken is ERC20, AccessControl {
    using SafeERC20 for IERC20;
    
    bytes32 public constant MINTER_ROLE = keccak256("MINTER_ROLE");
    bytes32 public constant BURNER_ROLE = keccak256("BURNER_ROLE");
    
    address public underlyingAsset;
    address public lendingPool;
    uint8 private _decimals;
    
    event Mint(address indexed user, uint256 amount, uint256 index);
    event Burn(address indexed user, uint256 amount, uint256 index);
    
    modifier onlyLendingPool() {
        require(msg.sender == lendingPool, "Only LendingPool can call");
        _;
    }
    
    constructor(
        address _underlyingAsset,
        string memory _name,
        string memory _symbol,
        uint8 _underlyingDecimals
    ) ERC20(_name, _symbol) {
        underlyingAsset = _underlyingAsset;
        _decimals = _underlyingDecimals;
        _setupRole(DEFAULT_ADMIN_ROLE, msg.sender);
    }
    
    function setLendingPool(address _lendingPool) external onlyRole(DEFAULT_ADMIN_ROLE) {
        lendingPool = _lendingPool;
        _setupRole(MINTER_ROLE, _lendingPool);
        _setupRole(BURNER_ROLE, _lendingPool);
    }
    
    function decimals() public view virtual override returns (uint8) {
        return _decimals;
    }
    
    function mint(
        address _user,
        uint256 _amount,
        uint256 _index
    ) external onlyLendingPool returns (bool) {
        require(_user != address(0), "Invalid user address");
        
        uint256 previousBalance = super.balanceOf(_user);
        uint256 amountToMint = _amount;
        
        _mint(_user, amountToMint);
        
        emit Mint(_user, amountToMint, _index);
        return true;
    }
    
    function burn(
        address _user,
        uint256 _amount,
        uint256 _index
    ) external onlyLendingPool returns (bool) {
        require(_user != address(0), "Invalid user address");
        require(balanceOf(_user) >= _amount, "Insufficient balance");
        
        _burn(_user, _amount);
        
        emit Burn(_user, _amount, _index);
        return true;
    }
    
    function transferUnderlyingTo(address _to, uint256 _amount) external onlyLendingPool {
        IERC20(underlyingAsset).safeTransfer(_to, _amount);
    }
    
    function getScaledUserBalanceAndSupply(address _user) 
        external 
        view 
        returns (uint256, uint256) 
    {
        return (balanceOf(_user), totalSupply());
    }
    
    function underlyingBalance() external view returns (uint256) {
        return IERC20(underlyingAsset).balanceOf(address(this));
    }
}