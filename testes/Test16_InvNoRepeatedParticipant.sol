pragma solidity ^0.8.22;

import "./Base.sol";

contract TestInvNoRepeatedParticipant is LotteryHarness {
    function echidna_no_repeated_participant() public view returns (bool) {
        uint len = lot.getRevealedLength();
        for (uint i = 0; i < len; i++)
            for (uint j = i + 1; j < len; j++)
                if (lot.getRevealed(i) == lot.getRevealed(j)) return false;
        return true;
    }
}
