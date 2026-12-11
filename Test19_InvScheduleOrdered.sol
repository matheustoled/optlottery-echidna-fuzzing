pragma solidity ^0.8.22;

import "./Base.sol";

contract TestInvScheduleOrdered is LotteryHarness {
    function echidna_schedule_ordered() public view returns (bool) {
        (uint s, uint r, uint c, uint rs, uint e) = lot.getTimes();
        return s == 0 || (s < r && r < c && c < rs && rs < e);
    }
}
