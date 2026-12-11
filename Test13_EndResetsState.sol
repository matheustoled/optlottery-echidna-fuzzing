pragma solidity ^0.8.22;

import "./Base.sol";

contract TestEndResetsState is LotteryHarness {
    function echidna_end_resets_state() public view returns (bool) {
        return ok("POST_end_reset");
    }
}
