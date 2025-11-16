// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

contract CampaignFactory {
    address[] public campaigns;

    function createCampaign(uint _goal, uint _duration) public {
        Campaign newCampaign = new Campaign(msg.sender, _goal, _duration);
        campaigns.push(address(newCampaign));
    }

    function getAllCampaigns() public view returns (address[] memory) {
        return campaigns;
    }
}

contract Campaign {
    address public owner;
    uint public goal;
    uint public deadline;
    mapping(address => uint) public donors;

    constructor(address _owner, uint _goal, uint _duration) {
        require(_goal > 0, "Goal must be positive");
        require(_duration > 0, "Duration must be positive");

        owner = _owner;
        goal = _goal;
        deadline = block.timestamp + _duration;
    }

    function donate() external payable {
        require(block.timestamp < deadline, "Campaign expired");
        donors[msg.sender] += msg.value;
    }

    function withdraw() external {
        require(msg.sender == owner, "Only owner can withdraw");
        require(address(this).balance >= goal, "Goal not met");
        payable(owner).transfer(address(this).balance);
    }

    function refund() external {
        require(block.timestamp > deadline && address(this).balance < goal, "Refund not allowed");
        uint amount = donors[msg.sender];
        require(amount > 0, "No donation to refund");
        donors[msg.sender] = 0;
        payable(msg.sender).transfer(amount);
    }
}
