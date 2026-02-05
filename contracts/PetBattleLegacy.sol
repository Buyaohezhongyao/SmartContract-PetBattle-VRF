pragma solidity ^0.4.19;

// ==========================================
// 模拟依赖库 (原代码中 import 的 PetHelper)
// ==========================================

contract PetFactory {
    event NewPet(uint petId, string name, uint dna);

    uint dnaDigits = 16;
    uint dnaModulus = 10 ** dnaDigits;

    struct Pet {
        string name;
        uint dna;
        uint32 level;
        uint32 readyTime;
        uint16 winCount;
        uint16 lossCount;
    }

    Pet[] public pets;
    mapping (uint => address) public petToOwner;
    mapping (address => uint) ownerPetCount;

    function _createPet(string _name, uint _dna) internal {
        // 0.4.x 版本即使是 push 也会返回 id，但写法略有不同，这里简化逻辑
        uint id = pets.push(Pet(_name, _dna, 1, uint32(now), 0, 0)) - 1;
        petToOwner[id] = msg.sender;
        ownerPetCount[msg.sender]++;
        NewPet(id, _name, _dna);
    }

    function _generateRandomDna(string _str) private view returns (uint) {
        uint rand = uint(keccak256(_str));
        return rand % dnaModulus;
    }

    function createRandomPet(string _name) public {
        uint randDna = _generateRandomDna(_name);
        _createPet(_name, randDna);
    }
}

contract PetHelper is PetFactory {
    modifier onlyOwnerOf(uint _petId) {
        require(msg.sender == petToOwner[_petId]);
        _;
    }

    // 模拟繁衍与变异逻辑
    function feedAndMultiply(uint _petId, uint _targetDna, string _species) internal {
        require(msg.sender == petToOwner[_petId]);
        Pet storage myPet = pets[_petId];
        uint targetDna = _targetDna % dnaModulus;
        uint newDna = (myPet.dna + targetDna) / 2;
        
        // 基因突变：如你的报告所述，这里有特定的位运算逻辑
        if (keccak256(_species) == keccak256("pet")) {
            newDna = newDna - newDna % 100 + 99;
        }
        _createPet("NoobChild", newDna);
    }
    
    // 模拟触发冷却
    function _triggerCooldown(Pet storage _pet) internal {
        _pet.readyTime = uint32(now + 1 days);
    }
}

// ==========================================
// 你的核心实验代码 (Appendix B 复现)
// ==========================================

contract PetBattle is PetHelper {
    // [Source: 183] 原始代码中的伪随机数种子
    uint randNonce = 0;
    // [Source: 184] 攻击胜率设定
    uint attackVictoryProbability = 70;

    // 【漏洞演示重点 1】伪随机数生成
    // 报告中使用此函数来解释为什么 block.timestamp (now) 是不安全的
    function randMod(uint modulus) internal returns (uint) {
        randNonce++;
        // [Source: 191] 这里的 now (即 block.timestamp) 是矿工可控的
        return uint(keccak256(now, msg.sender, randNonce)) % modulus;
    }

    // 发起攻击逻辑
    function attack(uint _petId, uint _targetId) external onlyOwnerOf(_petId) {
        Pet storage myPet = pets[_petId];
        Pet storage enemyPet = pets[_targetId];
        
        // 生成随机数 (0-99)
        uint rand = randMod(100);

        if (rand <= attackVictoryProbability) {
            // 【漏洞演示重点 2】整数溢出
            // [Source: 215] 在 Solidity 0.4.x 中，如果 winCount 是 65535，+1 后会溢出变成 0
            myPet.winCount++; 
            myPet.level++;
            enemyPet.lossCount++;
            feedAndMultiply(_petId, enemyPet.dna, "pet");
        } else {
            myPet.lossCount++;
            enemyPet.winCount++;
        }
        
        // 触发冷却
        _triggerCooldown(myPet);
    }
}