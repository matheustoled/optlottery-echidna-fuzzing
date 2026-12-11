pragma solidity ^0.8.22;

import "./Base.sol";

contract TestStartSchedule is LotteryHarness {
    function echidna_start_schedule() public view returns (bool) {
        return ok("POST_start_schedule");
    }
}
