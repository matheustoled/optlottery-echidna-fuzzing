pragma solidity ^0.8.22;

import "./Base.sol";

contract TestRevealStored is LotteryHarness {
    function echidna_reveal_stored() public view returns (bool) {
        return ok("POST_reveal_stored");
    }
}
