pragma solidity ^0.8.22;

contract OptLottery {
mapping (address => bytes32) commits;
mapping (address => uint) reveals;
mapping (address => bool) complaints;
mapping (address => bool) hasRevealed;
uint256 compCount;
address[] revealed;
address[] players;

uint256 startTime;
uint256 revealTime;
uint256 complainTime;
uint256 resolveTime;
uint256 endTime;
uint256 period;
address winner;

 constructor(uint p) {
  require(p > 0);
  period = p;
  startTime = 0;
  endTime = 0;
  complainTime = 0;
  compCount = 0;
 }

function startLottery() public {
  require (startTime == 0);
  startTime = block.timestamp;
  revealTime = startTime+period;
  complainTime = revealTime+period;
  resolveTime = complainTime+period;
  endTime = resolveTime+period;
}

function commit(bytes32 y) public {
  require(startTime != 0 && block.timestamp >= startTime && block.timestamp < revealTime);
  require(commits[msg.sender] == 0);
  require(y != 0);
  commits[msg.sender] = y;
  players.push(msg.sender);
}

function reveal(uint256 rev) public {
  require(startTime != 0 && block.timestamp >= revealTime && block.timestamp < complainTime);
  require(commits[msg.sender] != 0);
  require(!hasRevealed[msg.sender]);
  hasRevealed[msg.sender] = true;
  revealed.push(msg.sender);
  reveals[msg.sender] = uint(rev);
}

function complain(address usr) public {
  require(startTime != 0 && block.timestamp >= complainTime && block.timestamp < resolveTime);
  require(hasRevealed[usr]);
  require(!complaints[usr]);
  uint rev = reveals[usr];
  require(keccak256(abi.encode(rev)) != commits[usr]);
  complaints[usr] = true;
  compCount++;
}

function resolve(uint rev) public {
  require(startTime != 0 && block.timestamp >= resolveTime && block.timestamp < endTime);
  require(complaints[msg.sender]);
  require(keccak256(abi.encode(rev)) == commits[msg.sender]);
  complaints[msg.sender] = false;
  reveals[msg.sender] = rev;
  compCount--;
}

function endLottery() public {
  require(startTime != 0 && block.timestamp >= endTime);
  require(compCount == 0);
  uint n = revealed.length;
  winner = address(0);
  if (n > 0) {
    uint total = 0;
    for (uint i = 0; i < n; i++)
      total = addmod(total, reveals[revealed[i]], n);
    winner = revealed[total];
  }
  for (uint i = 0; i < players.length; i++) {
    address u = players[i];
    commits[u] = 0;
    reveals[u] = 0;
    complaints[u] = false;
    hasRevealed[u] = false;
  }
  delete players;
  delete revealed;
  startTime = 0;
  revealTime = 0;
  complainTime = 0;
  resolveTime = 0;
  endTime = 0;
}

}
