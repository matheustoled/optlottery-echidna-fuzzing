pragma solidity ^0.8.22;

import "./Base.sol";

contract TestResolveOnlyListedCorrect is LotteryHarness {
    function echidna_resolve_only_listed_and_correct() public view returns (bool) {
        return ok("PRE_resolve_only_listed_and_correct");
    }
}
