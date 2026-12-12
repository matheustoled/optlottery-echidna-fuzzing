pragma solidity ^0.8.22;

import "./Base.sol";

contract TestNoUnexpectedRevert is LotteryHarness {
    function echidna_valid_calls_never_revert() public view returns (bool) {
        return ok("LIVE_start") && ok("LIVE_commit") && ok("LIVE_reveal") && ok("LIVE_complain") && ok("LIVE_resolve") && ok("LIVE_end");
    }
}
