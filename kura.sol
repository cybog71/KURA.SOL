// SPDX-License-Identifier: MIT
pragma solidity ^0.8.5;

contract VotingSystem {
    // 1. Structs to define our complex data types
    struct Voter {
        bool isVerified;
        bool hasVoted;
        uint votedCandidateId;
    }

    struct Candidate {
        uint id;
        string name;
        uint voteCount;
    }

    // 2. State Variables
    address public electionCommissionAdmin;
    mapping(address => Voter) public voters;
    mapping(uint => Candidate) public candidates;
    uint public candidatesCount;

    // 3. Modifier to restrict access
    modifier onlyAdmin() {
        require(msg.sender == electionCommissionAdmin, "Access Denied: Only Admin can perform this action.");
        _;
    }

    // 4. Constructor runs once when the contract is deployed
    constructor() {
        electionCommissionAdmin = msg.sender; // The deployer becomes the Admin

        // Add the 4 contesting candidates
        addCandidate("Mark");
        addCandidate("Meshack");
        addCandidate("Jared");
        addCandidate("Lesley");
    }

    // 5. Private function to handle adding candidates safely
    function addCandidate(string memory _name) private {
        candidatesCount++;
        candidates[candidatesCount] = Candidate(candidatesCount, _name, 0);
    }

    // 6. Admin verifies a user's ID off-chain, then authorizes their address here
    function verifyVoter(address _voterAddress) public onlyAdmin {
        require(!voters[_voterAddress].isVerified, "Voter is already verified.");
        voters[_voterAddress].isVerified = true;
    }

    // 7. The core voting logic
    function castVote(uint _candidateId) public {
        // Requirement 1: Must be verified
        require(voters[msg.sender].isVerified, "Verification Failed: You are not authorized to vote.");

        // Requirement 2: One vote per person
        require(!voters[msg.sender].hasVoted, "Double Voting Prevented: You have already cast your vote.");

        // Requirement 3: Must vote for a valid candidate
        require(_candidateId > 0 && _candidateId <= candidatesCount, "Invalid Candidate ID.");

        // Record the vote
        voters[msg.sender].hasVoted = true;
        voters[msg.sender].votedCandidateId = _candidateId;

        // Update candidate tally
        candidates[_candidateId].voteCount++;
    }

    // 8. Helper function to check a candidate's current votes
    function getCandidateVotes(uint _candidateId) public view returns (uint) {
        require(_candidateId > 0 && _candidateId <= candidatesCount, "Invalid Candidate ID.");
        return candidates[_candidateId].voteCount;
    }
}