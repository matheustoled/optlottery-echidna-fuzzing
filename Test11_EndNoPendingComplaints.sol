pragma solidity ^0.8.22;

import "./Base.sol";

contract TestEndNoPendingComplaints is LotteryHarness {
    function echidna_end_after_deadline_no_pending() public view returns (bool) {
        return ok("PRE_end_after_deadline_no_pending");
    }
}
