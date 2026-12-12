pragma solidity ^0.8.22;

import "./Base.sol";

contract TestComplainRecorded is LotteryHarness {
    function echidna_complain_recorded() public view returns (bool) {
        return ok("POST_complain_recorded");
    }
}
