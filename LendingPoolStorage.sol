// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/access/Ownable.sol";

contract LendingPoolStorage is Ownable {
    // 储备资产数据结构
    struct ReserveData {
        // 基础参数
        address aTokenAddress;
        address interestRateStrategyAddress;
        uint8 decimals;
        
        // 储备配置
        uint256 reserveFactor;
        bool borrowingEnabled;
        bool isActive;
        
        // 当前状态
        uint256 totalLiquidity;
        uint256 availableLiquidity;
        uint256 totalBorrows;
        uint256 liquidityRate;
        uint256 variableBorrowRate;
        uint256 liquidityIndex;
        uint256 variableBorrowIndex;
        uint40 lastUpdateTimestamp;
    }

    // 用户借贷数据
    struct UserBorrowData {
        uint256 principalBorrowBalance;
        uint256 borrowIndex;
        uint256 interestAccumulated;
    }

    // 映射关系
    mapping(address => ReserveData) public reserves;
    mapping(address => mapping(address => UserBorrowData)) public userBorrows;
    mapping(address => mapping(address => uint256)) public userDeposits;
    
    // 储备资产列表
    address[] public reserveList;
    
    // 系统参数
    uint256 public constant MAX_RESERVE_FACTOR = 10000; // 100%
    address public lendingPool;
    
    // 事件
    event ReserveInitialized(address indexed reserve);
    event ReserveUpdated(address indexed reserve);
    
    modifier onlyLendingPool() {
        require(msg.sender == lendingPool, "Only LendingPool can call");
        _;
    }
    
    function setLendingPool(address _lendingPool) external onlyOwner {
        lendingPool = _lendingPool;
    }
    
    function initReserve(
        address _reserve,
        address _aTokenAddress,
        address _interestRateStrategy,
        uint8 _decimals
    ) external onlyLendingPool {
        require(!reserves[_reserve].isActive, "Reserve already active");
        
        reserves[_reserve] = ReserveData({
            aTokenAddress: _aTokenAddress,
            interestRateStrategyAddress: _interestRateStrategy,
            decimals: _decimals,
            reserveFactor: 1000, // 10%
            borrowingEnabled: true,
            isActive: true,
            totalLiquidity: 0,
            availableLiquidity: 0,
            totalBorrows: 0,
            liquidityRate: 0,
            variableBorrowRate: 0,
            liquidityIndex: 1e27,
            variableBorrowIndex: 1e27,
            lastUpdateTimestamp: uint40(block.timestamp)
        });
        
        reserveList.push(_reserve);
        emit ReserveInitialized(_reserve);
    }
    
    function updateReserveState(
        address _reserve,
        uint256 _liquidityRate,
        uint256 _variableBorrowRate,
        uint256 _liquidityIndex,
        uint256 _variableBorrowIndex
    ) external onlyLendingPool {
        ReserveData storage reserve = reserves[_reserve];
        reserve.liquidityRate = _liquidityRate;
        reserve.variableBorrowRate = _variableBorrowRate;
        reserve.liquidityIndex = _liquidityIndex;
        reserve.variableBorrowIndex = _variableBorrowIndex;
        reserve.lastUpdateTimestamp = uint40(block.timestamp);
        
        emit ReserveUpdated(_reserve);
    }
    
    function updateReserveTotalBorrows(
        address _reserve,
        uint256 _totalBorrows
    ) external onlyLendingPool {
        reserves[_reserve].totalBorrows = _totalBorrows;
    }
    
    function updateReserveLiquidity(
        address _reserve,
        uint256 _totalLiquidity,
        uint256 _availableLiquidity
    ) external onlyLendingPool {
        ReserveData storage reserve = reserves[_reserve];
        reserve.totalLiquidity = _totalLiquidity;
        reserve.availableLiquidity = _availableLiquidity;
    }
    
    function updateUserBorrow(
        address _reserve,
        address _user,
        uint256 _principalBorrowBalance,
        uint256 _borrowIndex
    ) external onlyLendingPool {
        userBorrows[_reserve][_user] = UserBorrowData({
            principalBorrowBalance: _principalBorrowBalance,
            borrowIndex: _borrowIndex,
            interestAccumulated: 0
        });
    }
    
    function updateUserDeposit(
        address _reserve,
        address _user,
        uint256 _amount
    ) external onlyLendingPool {
        userDeposits[_reserve][_user] = _amount;
    }
    
    // 视图函数
    function getReserveData(address _reserve) external view returns (ReserveData memory) {
        return reserves[_reserve];
    }
    
    function getReservesList() external view returns (address[] memory) {
        return reserveList;
    }
    
    function isReserveActive(address _reserve) external view returns (bool) {
        return reserves[_reserve].isActive;
    }
}