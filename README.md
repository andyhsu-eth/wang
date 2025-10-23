# Calculator (on-chain)

Simple on-chain calculator implemented in Solidity with Hardhat TypeScript tests.

Files included:
- contracts/Calculator.sol
- test/calculator.test.ts
- hardhat.config.ts
- package.json, tsconfig.json

Quickstart
1. Install:
   npm install
2. Compile:
   npm run compile
3. Run tests:
   npm test

The contract exposes both stateful operations (add, sub, mul, div) which update lastResult and emit an event, and pure variants (addPure, subPure, mulPure, divPure).