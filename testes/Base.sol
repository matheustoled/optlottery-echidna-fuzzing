pragma solidity ^0.8.22;

import "../OptLottery.sol";

contract ExposedLottery is OptLottery {
    constructor(uint p) OptLottery(p) {}

    function getCommit(address u) external view returns (bytes32) { return commits[u]; }
    function getReveal(address u) external view returns (uint) { return reveals[u]; }
    function getComplaint(address u) external view returns (bool) { return complaints[u]; }
    function getCompCount() external view returns (uint) { return compCount; }
    function getRevealedLength() external view returns (uint) { return revealed.length; }
    function getRevealed(uint i) external view returns (address) { return revealed[i]; }
    function getWinner() external view returns (address) { return winner; }
    function getTimes() external view returns (uint, uint, uint, uint, uint) {
        return (startTime, revealTime, complainTime, resolveTime, endTime);
    }
}

contract Player {
    ExposedLottery lot;

    constructor(ExposedLottery l) { lot = l; }

    function startLottery() external { lot.startLottery(); }
    function commit(bytes32 c) external { lot.commit(c); }
    function reveal(uint x) external { lot.reveal(x); }
    function complain(address u) external { lot.complain(u); }
    function resolve(uint x) external { lot.resolve(x); }
    function endLottery() external { lot.endLottery(); }
}

abstract contract LotteryHarness {
    uint constant PERIOD = 1 days;
    uint constant N = 3;
    address constant OUTSIDER = address(0xdead);

    ExposedLottery lot;
    Player[N] players;

    mapping(address => uint) secret;
    mapping(address => bool) committed;
    mapping(address => bool) revealedG;
    mapping(address => bool) honestG;
    mapping(address => bool) complainedG;
    address[] revealOrder;

    mapping(bytes32 => bool) broken;

    event Violation(string property);

    constructor() {
        lot = new ExposedLottery(PERIOD);
        for (uint i = 0; i < N; i++) players[i] = new Player(lot);
    }

    function ok(string memory id) internal view returns (bool) {
        return !broken[keccak256(bytes(id))];
    }

    function check(bool cond, string memory id) internal {
        if (!cond) {
            broken[keccak256(bytes(id))] = true;
            emit Violation(id);
        }
    }

    function checkCall(bool success, bool expected, string memory pre, string memory live) internal {
        if (success && !expected) check(false, pre);
        if (!success && expected) check(false, live);
    }

    function phase() internal view returns (uint8) {
        (uint s, uint r, uint c, uint rs, uint e) = lot.getTimes();
        if (s == 0) return 0;
        if (block.timestamp < s) return 0;
        if (block.timestamp < r) return 1;
        if (block.timestamp < c) return 2;
        if (block.timestamp < rs) return 3;
        if (block.timestamp < e) return 4;
        return 5;
    }

    function target(uint8 t) internal view returns (address) {
        uint i = t % (N + 1);
        if (i == N) return OUTSIDER;
        return address(players[i]);
    }

    function anyPending() internal view returns (bool) {
        for (uint i = 0; i < N; i++) if (complainedG[address(players[i])]) return true;
        return complainedG[OUTSIDER];
    }

    function startLottery(uint8 who) public {
        bool expected = phase() == 0 && !anyPending();
        bool success;
        try players[who % N].startLottery() { success = true; } catch { success = false; }
        checkCall(success, expected, "PRE_start_only_when_idle", "LIVE_start");
        if (success) {
            (uint s, uint r, uint c, uint rs, uint e) = lot.getTimes();
            check(s == block.timestamp && r == s + PERIOD && c == r + PERIOD && rs == c + PERIOD && e == rs + PERIOD,
                "POST_start_schedule");
        }
    }

    function commitHonest(uint8 who, uint x) public {
        address p = address(players[who % N]);
        bytes32 c = keccak256(abi.encode(x));
        bool expected = phase() == 1 && !committed[p];
        bool success;
        try Player(p).commit(c) { success = true; } catch { success = false; }
        checkCall(success, expected, "PRE_commit_phase_and_once", "LIVE_commit");
        if (success) {
            committed[p] = true;
            secret[p] = x;
            check(lot.getCommit(p) == c, "POST_commit_stored");
        }
    }

    function doReveal(address p, uint x, bool honest) internal {
        bool expected = phase() == 2 && committed[p] && !revealedG[p];
        uint before = lot.getRevealedLength();
        bool success;
        try Player(p).reveal(x) { success = true; } catch { success = false; }
        checkCall(success, expected, "PRE_reveal_phase_committed_once", "LIVE_reveal");
        if (success) {
            revealedG[p] = true;
            honestG[p] = honest;
            revealOrder.push(p);
            check(lot.getReveal(p) == x && lot.getRevealedLength() == before + 1, "POST_reveal_stored");
        }
    }

    function revealHonest(uint8 who) public {
        address p = address(players[who % N]);
        doReveal(p, secret[p], true);
    }

    function revealWrong(uint8 who, uint delta) public {
        address p = address(players[who % N]);
        doReveal(p, secret[p] ^ (delta | 1), false);
    }

    function complain(uint8 who, uint8 t) public {
        address u = target(t);
        bool wrong = revealedG[u] && !honestG[u];
        bool expected = phase() == 3 && wrong && !complainedG[u];
        uint before = lot.getCompCount();
        bool success;
        try players[who % N].complain(u) { success = true; } catch { success = false; }
        checkCall(success, expected, "PRE_complain_only_valid", "LIVE_complain");
        if (success) {
            complainedG[u] = true;
            check(lot.getComplaint(u) && lot.getCompCount() == before + 1, "POST_complain_recorded");
        }
    }

    function resolve(uint8 who, bool honest, uint delta) public {
        address p = address(players[who % N]);
        uint x = honest ? secret[p] : secret[p] ^ (delta | 1);
        bool correct = honest && committed[p];
        bool expected = phase() == 4 && complainedG[p] && correct;
        uint before = lot.getCompCount();
        bool success;
        try Player(p).resolve(x) { success = true; } catch { success = false; }
        checkCall(success, expected, "PRE_resolve_only_listed_and_correct", "LIVE_resolve");
        if (success) {
            complainedG[p] = false;
            honestG[p] = true;
            check(!lot.getComplaint(p) && lot.getReveal(p) == secret[p] && lot.getCompCount() + 1 == before,
                "POST_resolve_cleared");
        }
    }

    function endLottery(uint8 who) public {
        bool expected = phase() == 5 && !anyPending();
        uint n = revealOrder.length;
        address expWinner = address(0);
        if (n > 0) {
            uint total = 0;
            for (uint i = 0; i < n; i++) total = addmod(total, lot.getReveal(revealOrder[i]), n);
            expWinner = revealOrder[total];
        }
        bool success;
        try players[who % N].endLottery() { success = true; } catch { success = false; }
        checkCall(success, expected, "PRE_end_after_deadline_no_pending", "LIVE_end");
        if (success) {
            check(lot.getWinner() == expWinner, "POST_end_winner");
            (uint s, uint r, uint c, uint rs, uint e) = lot.getTimes();
            check(s == 0 && r == 0 && c == 0 && rs == 0 && e == 0, "POST_end_reset");
            check(lot.getRevealedLength() == 0 && lot.getCompCount() == 0, "POST_end_reset");
            for (uint i = 0; i < N; i++) {
                address p = address(players[i]);
                check(lot.getCommit(p) == 0 && !lot.getComplaint(p), "POST_end_reset");
                committed[p] = false;
                revealedG[p] = false;
                honestG[p] = false;
                complainedG[p] = false;
                secret[p] = 0;
            }
            complainedG[OUTSIDER] = false;
            delete revealOrder;
        }
    }
}
