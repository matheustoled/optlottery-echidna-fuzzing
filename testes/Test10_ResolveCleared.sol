pragma solidity ^0.8.22;

import "./Base.sol";

contract TestResolveCleared is LotteryHarness {
    function echidna_resolve_cleared() public view returns (bool) {
        return ok("POST_resolve_cleared");
    }
}
