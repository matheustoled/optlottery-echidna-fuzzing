pragma solidity ^0.8.22;

import "./Base.sol";

contract TestCommitOncePerPhase is LotteryHarness {
    function echidna_commit_only_in_phase_and_once() public view returns (bool) {
        return ok("PRE_commit_phase_and_once");
    }
}
