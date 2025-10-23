// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

/// @title Blackjack - simplified one-shot on-chain blackjack game
/// @notice Single-transaction game: player sends a bet and a seed, contract deals cards pseudo-randomly and resolves the hand. This is for demo/testing only and NOT suitable for production randomness.
contract Blackjack {
    address public owner;
    uint256 public minBet = 1e15; // 0.001 ETH

    event GamePlayed(address indexed player, uint256 bet, uint8 playerScore, uint8 dealerScore, uint8 result);
    event MinBetUpdated(uint256 newMinBet);
    event Withdraw(address indexed to, uint256 amount);

    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner");
        _;
    }

    constructor() {
        owner = msg.sender;
    }

    function setMinBet(uint256 _minBet) external onlyOwner {
        minBet = _minBet;
        emit MinBetUpdated(_minBet);
    }

    // Play one round of simplified Blackjack. The game is resolved in one tx: dealer auto-plays until >=17.
    // seed: user-provided value to influence randomness (NOT secure). Bet is provided as msg.value.
    // returns (playerScore, dealerScore, result) where result: 0=push, 1=player wins, 2=dealer wins
    function play(uint256 seed) external payable returns (uint8, uint8, uint8) {
        require(msg.value >= minBet, "Bet below minimum");

        uint8 playerScore = 0;
        uint8 dealerScore = 0;
        uint256 nonce = 0;

        // deal two cards to player
        playerScore += _drawCard(seed, nonce++);
        playerScore += _drawCard(seed, nonce++);

        // deal two cards to dealer (one hidden, but we resolve immediately)
        dealerScore += _drawCard(seed, nonce++);
        dealerScore += _drawCard(seed, nonce++);

        // dealer hits until >=17
        while (dealerScore < 17) {
            dealerScore += _drawCard(seed, nonce++);
            // safety cap to avoid infinite loop in unlikely event
            if (nonce > 20) break;
        }

        uint8 result = _determineResult(playerScore, dealerScore);

        // payout: player wins -> 2x bet (simple), push -> refund, dealer wins -> contract keeps bet
        if (result == 1) {
            // player wins: pay 2x (original bet + winnings equal to bet)
            (bool sent, ) = msg.sender.call{value: msg.value * 2}('');
            if (!sent) {
                // If send fails, do not revert game; emit event and continue (funds remain in contract)
            }
        } else if (result == 0) {
            // push: refund original bet
            (bool sentPush, ) = msg.sender.call{value: msg.value}('');
            if (!sentPush) {
                // ignore failure
            }
        }

        emit GamePlayed(msg.sender, msg.value, playerScore, dealerScore, result);
        return (playerScore, dealerScore, result);
    }

    function _drawCard(uint256 seed, uint256 nonce) internal view returns (uint8) {
        // pseudo-random in range 1..11 (Ace treated as 11; face cards 10)
        bytes32 h = keccak256(abi.encodePacked(block.timestamp, block.prevrandao, seed, msg.sender, nonce));
        uint256 r = uint256(h);
        uint8 card = uint8((r % 13) + 1); // 1..13
        if (card >= 10) return 10; // 10, J, Q, K -> 10
        if (card == 1) return 11; // Ace -> 11 (no soft/hard handling for simplicity)
        return card; // 2..9
    }

    function _determineResult(uint8 playerScore, uint8 dealerScore) internal pure returns (uint8) {
        // busts: over 21 lose
        bool playerBust = playerScore > 21;
        bool dealerBust = dealerScore > 21;
        if (playerBust && dealerBust) return 0; // both bust -> push
        if (playerBust) return 2; // dealer wins
        if (dealerBust) return 1; // player wins

        if (playerScore > dealerScore) return 1;
        if (playerScore < dealerScore) return 2;
        return 0; // push
    }

    // owner withdrawal
    function withdraw(address payable to, uint256 amount) external onlyOwner {
        require(amount <= address(this).balance, "Insufficient balance");
        (bool ok, ) = to.call{value: amount}('');
        require(ok, "Withdraw failed");
        emit Withdraw(to, amount);
    }

    // accept ETH
    receive() external payable {}
