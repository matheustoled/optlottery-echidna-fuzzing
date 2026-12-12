pragma solidity ^0.8.22;

import "./Base.sol";

contract TestInvComplaintOnlyWrongOpening is LotteryHarness {
    function echidna_complaint_only_wrong_opening() public view returns (bool) {
        if (lot.getComplaint(OUTSIDER)) return false;
        for (uint i = 0; i < N; i++) {
            address p = address(players[i]);
            if (lot.getComplaint(p) && !(revealedG[p] && !honestG[p])) return false;
        }
        return true;
    }
}
