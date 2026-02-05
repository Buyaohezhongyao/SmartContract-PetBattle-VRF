# Decentralized Pet Battle System with Chainlink VRF

> **Course Project:** Smart Contract Platform Construction and Practice   
> **Status:** Completed & Audited ✅

## Abstract
This project is a comprehensive **engineering refactoring** of the classic Ethereum Pet Breeding System. Addressing the critical security vulnerabilities found in the legacy version—specifically **MEV (Miner Extractable Value) attacks** via timestamp manipulation and **Integer Overflows**—we have implemented the following core mechanisms:

1.  **Chainlink VRF (Verifiable Random Function):** Integrated an information-theoretically secure source of true randomness to eliminate predictability and prevent miner exploitation.
2.  **Solidity 0.8+ Architecture:** Leveraged the compiler's native arithmetic circuit breakers to replace the obsolete `SafeMath` library, ensuring gas-efficient numerical safety.
3.  **Unit Test Mocking:** Constructed a local testing harness (`PetBattleMock`) to enable full-link verification of asynchronous oracle callbacks and fault injection.

## Tech Stack
- **Language:** Solidity ^0.8.19
- **Oracle:** Chainlink VRF v2 (Sepolia Testnet)
- **Security:** Native Arithmetic Overflow/Underflow Checks
- **Tools:** Remix IDE, MetaMask

## Project Structure
- `/contracts`: Core Smart Contract Source Code
    - `PetBattleVRF.sol`: The final, upgraded business logic integrated with VRF.
    - `PetBattleLegacy.sol`: The legacy version containing vulnerabilities (for audit comparison).
- `/test`: Unit Testing Harness
    - `TestVRF.sol`: A mock contract used to simulate Chainlink callbacks and test overflow protections locally.

## How to Run

### 1. Prerequisites
- Open [Remix IDE](https://remix.ethereum.org/).
- Ensure MetaMask is connected to the **Sepolia Testnet** and holds sufficient test ETH and LINK tokens.

### 2. Deployment Steps
1. Import the contents of the `contracts` and `test` folders into Remix.
2. Compile `PetBattleVRF.sol` using **Compiler Version 0.8.19+**.
3. Deploy the contract by providing the Sepolia VRF Coordinator parameters in the constructor:
   - *Coordinator:* `0x8103B0A8A00be2DDC778e6e7eaa21791Cd364625`
   - *LINK Token:* `0x779877A7B0D9E8603169DdbD7836e478b4624789`
   - *KeyHash:* `0x474e34a077df58807dbe9c96d3cabb68bd679f8303fa98e9d80d22030237ef13`

### 3. Testing Guide
To verify the logic locally, deploy `test/TestVRF.sol`:
- **Verify True Randomness:** Call `testFulfill(randomness)` with a mock entropy value and check the `BattleResult` event in the logs.
- **Verify Overflow Protection:** Call `testOverflowProtection()` and observe the console for a `REVERT` exception (Panic Code 0x11).

## 📄 License
MIT License.
