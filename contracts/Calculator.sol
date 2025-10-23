// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

/// @title Calculator - simple on-chain calculator with stored last result
/// @notice Provides basic arithmetic operations (stateful + pure variants)
contract Calculator {
    uint256 public lastResult;

    event Calculated(address indexed caller, string operation, uint256 a, uint256 b, uint256 result);

    /// @notice Adds two unsigned integers and stores the result
    function add(uint256 a, uint256 b) public returns (uint256) {
        uint256 res = a + b;
        lastResult = res;
        emit Calculated(msg.sender, "add", a, b, res);
        return res;
    }

    /// @notice Subtracts b from a and stores the result (will revert on underflow)
    function sub(uint256 a, uint256 b) public returns (uint256) {
        uint256 res = a - b;
        lastResult = res;
        emit Calculated(msg.sender, "sub", a, b, res);
        return res;
    }

    /// @notice Multiplies two unsigned integers and stores the result
    function mul(uint256 a, uint256 b) public returns (uint256) {
        uint256 res = a * b;
        lastResult = res;
        emit Calculated(msg.sender, "mul", a, b, res);
        return res;
    }

    /// @notice Divides a by b and stores the result. Reverts on division by zero.
    function div(uint256 a, uint256 b) public returns (uint256) {
        require(b != 0, "Division by zero");
        uint256 res = a / b;
        lastResult = res;
        emit Calculated(msg.sender, "div", a, b, res);
        return res;
    }

    /// Pure variants that do not modify contract state

    function addPure(uint256 a, uint256 b) public pure returns (uint256) {
        return a + b;
    }

    function subPure(uint256 a, uint256 b) public pure returns (uint256) {
        return a - b;
    }

    function mulPure(uint256 a, uint256 b) public pure returns (uint256) {
        return a * b;
    }

    function divPure(uint256 a, uint256 b) public pure returns (uint256) {
        require(b != 0, "Division by zero");
        return a / b;
    }
}