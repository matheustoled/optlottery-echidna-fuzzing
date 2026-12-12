pragma solidity ^0.8.22;

import "./Base.sol";

contract TestCommitStored is LotteryHarness {
    function echidna_commit_stored() public view returns (bool) {
        return ok("POST_commit_stored");
    }
}
