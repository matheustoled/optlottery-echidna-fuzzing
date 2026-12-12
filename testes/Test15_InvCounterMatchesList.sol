pragma solidity ^0.8.22;

import "./Base.sol";

contract TestInvCounterMatchesList is LotteryHarness {
    function echidna_counter_matches_list() public view returns (bool) {
        uint cnt = 0;
        for (uint i = 0; i < N; i++) if (lot.getComplaint(address(players[i]))) cnt++;
        if (lot.getComplaint(OUTSIDER)) cnt++;
        return lot.getCompCount() == cnt;
    }
}
