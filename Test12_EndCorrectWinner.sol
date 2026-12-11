pragma solidity ^0.8.22;

import "./Base.sol";

contract TestEndCorrectWinner is LotteryHarness {
    function echidna_end_correct_winner() public view returns (bool) {
        return ok("POST_end_winner");
    }
}
