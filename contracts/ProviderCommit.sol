// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

// Minimal commit-reveal for provider results
contract ProviderCommit {
    struct Commit {
        bytes32 commitHash; // hash of (requestId, provider, encryptedPayloadHash, nonce)
        uint256 commitTime;
        bool revealed;
    }

    mapping(address => mapping(uint256 => Commit)) public commits; // provider => requestId => Commit
    uint256 public revealWindow = 1 days;

    event CommitSubmitted(address indexed provider, uint256 indexed requestId, bytes32 commitHash);
    event Revealed(address indexed provider, uint256 indexed requestId, bytes32 payloadHash, string proofURI);

    function submitCommit(uint256 requestId, bytes32 commitHash) external {
        Commit storage c = commits[msg.sender][requestId];
        require(c.commitHash == bytes32(0), "already committed");
        c.commitHash = commitHash;
        c.commitTime = block.timestamp;
        c.revealed = false;
        emit CommitSubmitted(msg.sender, requestId, commitHash);
    }

    function reveal(uint256 requestId, bytes32 payloadHash, uint256 nonce, string calldata proofURI) external {
        Commit storage c = commits[msg.sender][requestId];
        require(c.commitHash != bytes32(0), "no commit");
        require(!c.revealed, "already revealed");
        require(block.timestamp <= c.commitTime + revealWindow, "reveal window passed");
        bytes32 check = keccak256(abi.encodePacked(requestId, msg.sender, payloadHash, nonce));
        require(check == c.commitHash, "commit mismatch");
        c.revealed = true;
        emit Revealed(msg.sender, requestId, payloadHash, proofURI);
    }

    // helper: compute commit hash off-chain
    function computeCommitHash(uint256 requestId, address provider, bytes32 payloadHash, uint256 nonce) external pure returns (bytes32) {
        return keccak256(abi.encodePacked(requestId, provider, payloadHash, nonce));
    }
}
