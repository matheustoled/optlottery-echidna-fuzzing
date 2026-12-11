pragma solidity ^0.8.22;

import "./Base.sol";

contract TestComplainOnlyValid is LotteryHarness {
    function echidna_complain_only_wrong_openings() public view returns (bool) {
        return ok("PRE_complain_only_valid");
    }
}
