// SPDX-License-Identifier: GPL-3.0
pragma solidity ^0.7.4;

// import "./user.sol";
// // 角色:地主,农民
enum Role { Landlord, Farmer }
// // 状态:准备,游戏中,已结束
enum Status { Ready, InGame, End }

contract UserBaseData {
    int public age;
    string public name;
    // 玩家地址
    address public playerAddress;
    // 玩家余额
    uint public balance;
}
// 对局数据

contract GamePlayer is UserBaseData {
    Role private role;
    Status private status;
    uint256 private Game_id;

    constructor() {
        role = Role.Farmer;
        status = Status.Ready;
        playerAddress = msg.sender;
        balance = 1000;
        Game_id = 0;
    }
    function setGame_id(uint256 _Game_id) public {
        Game_id = _Game_id;
    }
}
// // 对局合约
contract Game {
    Status public status;
    GamePlayer[3] private players;
    int8 private playerCount;
    function InGame() public view returns(bool) {
        if(status == Status.InGame) {
            return true;
        }else {
            return false;
        }
    }
    function StartGame() public {
        status = Status.InGame;
    }
    function EndGame() public {
        status = Status.End;
    }
}

// 游戏合约
contract FightLandlord {
    // 对局合约
    mapping(uint256 => Game) public games;
    // 玩家合约
    mapping(address => GamePlayer) private players;
    // 注册
    function register() public {
        players[msg.sender] = new GamePlayer();
    }

    // 判断是否登录
    modifier isLogin() {
        address User_Address = address(players[msg.sender]);
        require(User_Address != address(0x000000000000), "Please login first");
        _;
    }

    // 创建对局
    function createGame(uint256 gameId) public isLogin {
        // 判断对局
        address gameAddress = address(games[gameId]);
        if (gameAddress == address(0x000000000000)) {
            // 创建对局
            games[gameId] = new Game();
            // 设置玩家对局id
            players[msg.sender].setGame_id(gameId);
        }
    }
}