pragma solidity ^0.8.22;

import "./Base.sol";

contract TestInvRevealedHasCommit is LotteryHarness {
    function echidna_revealed_has_commit() public view returns (bool) {
        uint len = lot.getRevealedLength();
        for (uint i = 0; i < len; i++)
            if (lot.getCommit(lot.getRevealed(i)) == 0) return false;
        return true;
    }
}
