// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19; // 【改进点1】升级编译器版本，内置 SafeMath 溢出保护

// 引入 Chainlink VRF 核心库 (Remix 会自动从 GitHub 拉取)
import "@chainlink/contracts/src/v0.8/VRFConsumerBase.sol";

// 简单的 ERC721 接口模拟，用于演示资产所有权
contract PetFactory {
    event NewPet(uint256 id, string name, uint256 dna);
    struct Pet { string name; uint256 dna; uint32 level; uint32 readyTime; uint16 winCount; uint16 lossCount; }
    Pet[] public pets;
    mapping (uint256 => address) public petToOwner;
    
    function _createPet(string memory _name, uint256 _dna) internal {
        pets.push(Pet(_name, _dna, 1, uint32(block.timestamp), 0, 0));
        uint256 id = pets.length - 1;
        petToOwner[id] = msg.sender;
        emit NewPet(id, _name, _dna);
    }
}

// 【改进点2】继承 VRFConsumerBase 以获取真随机数能力
contract PetBattleVRF is PetFactory, VRFConsumerBase {
    
    // Chainlink 预言机配置参数 (Sepolia 测试网参数)
    bytes32 internal keyHash;
    uint256 internal fee;
    
    // 存储 requestId 到对战请求的映射
    // 【设计哲学】处理区块链的异步性：请求 ID -> 谁发起的？用哪只宠发起的？
    struct BattleRequest {
        uint256 attackerId;
        uint256 targetId;
        address initiator;
    }
    mapping(bytes32 => BattleRequest) public battleRequests;

    event BattleResult(uint256 indexed attacker, uint256 indexed target, string result);

    /**
     * 构造函数：初始化 Chainlink VRF 协调器地址
     * Network: Sepolia
     * VRF Coordinator: 0x8103B0A8A00be2DDC778e6e7eaa21791Cd364625
     * LINK Token: 0x779877A7B0D9E8603169DdbD7836e478b4624789
     * Key Hash: 0x474e34a077df58807dbe9c96d3cabb68bd679f8303fa98e9d80d22030237ef13
     */
    constructor() 
        VRFConsumerBase(
            0x8103B0A8A00be2DDC778e6e7eaa21791Cd364625, // VRF Coordinator
            0x779877A7B0D9E8603169DdbD7836e478b4624789  // LINK Token
        )
    {
        keyHash = 0x474e34a077df58807dbe9c96d3cabb68bd679f8303fa98e9d80d22030237ef13;
        fee = 0.1 * 10 ** 18; // 每次请求消耗 0.1 LINK
    }

    // 第一步：发起对战请求
    function requestBattle(uint256 _attackerId, uint256 _targetId) public returns (bytes32 requestId) {
        // 检查 LINK 代币余额
        require(LINK.balanceOf(address(this)) >= fee, "Not enough LINK");
        
        // 向 Chainlink 节点发送请求
        requestId = requestRandomness(keyHash, fee);
        
        // 记录请求上下文 (Context)
        battleRequests[requestId] = BattleRequest(_attackerId, _targetId, msg.sender);
    }

    // 第二步：Chainlink 节点回调此函数，填入真随机数
    function fulfillRandomness(bytes32 requestId, uint256 randomness) internal override {
        BattleRequest memory req = battleRequests[requestId];
        
        // 利用真随机数决定胜负 (70% 胜率)
        // 【安全性】这里的 randomness 是链下生成并带有加密证明的，矿工无法预测
        if ((randomness % 100) < 70) {
            pets[req.attackerId].winCount++; // 0.8.x 自动检查溢出，无需 SafeMath
            emit BattleResult(req.attackerId, req.targetId, "Victory! (True Randomness)");
        } else {
            pets[req.attackerId].lossCount++;
            emit BattleResult(req.attackerId, req.targetId, "Defeat! (True Randomness)");
        }
        
        // 清理请求缓存，优化 Gas
        delete battleRequests[requestId];
    }
}