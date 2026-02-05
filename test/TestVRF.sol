// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "./PetBattleVRF.sol";

/**
 * @title 单元测试桩 (Unit Test Mock)
 * @dev 专门用于在 Remix VM 本地环境中测试 fulfillRandomness 逻辑
 * 模拟 Chainlink 节点的回调行为
 */
contract PetBattleMock is PetBattleVRF {
    
    // 1. 先铸造两只宠物用于测试
    function setup() public {
        _createPet("MasterLu", 123456); // ID 0
        _createPet("EnemyBot", 654321); // ID 1
    }

    // 2. 模拟回调函数 (Mock Function)
    // 允许我们手动传入一个随机数，测试胜负逻辑是否正常
    function testFulfill(uint256 randomness) public {
        // 伪造一个 requestId
        bytes32 mockRequestId = keccak256(abi.encodePacked("mock"));
        
        // 建立上下文，假装 ID 0 正在攻击 ID 1
        battleRequests[mockRequestId] = BattleRequest(0, 1, msg.sender);
        
        // 手动触发父合约的回调逻辑
        fulfillRandomness(mockRequestId, randomness);
    }    
        // 专门用于测试溢出保护的函数
    function testOverflowProtection() public {
        // 1. 先制造一个极端场景：把 ID 0 的胜场数改到最大值 (65535)
        // 注意：正常逻辑很难达到，这里为了测试由上帝视角强改
        pets[0].winCount = 65535;
        
        // 2. 模拟它又赢了一场 (应当触发溢出检查)
        // 在 Solidity 0.8+，这行代码应该导致交易 Revert (失败)
        pets[0].winCount++; 
    }
    }
