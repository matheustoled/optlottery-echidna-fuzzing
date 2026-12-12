pragma solidity ^0.8.22;

import "./Base.sol";

contract TestRevealOnlyCommittedOnce is LotteryHarness {
    function echidna_reveal_only_committed_once_in_phase() public view returns (bool) {
        return ok("PRE_reveal_phase_committed_once");
    }
}
