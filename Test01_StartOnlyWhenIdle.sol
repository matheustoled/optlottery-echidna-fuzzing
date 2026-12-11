pragma solidity ^0.8.22;

import "./Base.sol";

contract TestStartOnlyWhenIdle is LotteryHarness {
    function echidna_start_only_when_idle() public view returns (bool) {
        return ok("PRE_start_only_when_idle");
    }
}
