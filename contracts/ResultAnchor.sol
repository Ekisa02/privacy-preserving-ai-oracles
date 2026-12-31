// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "@openzeppelin/contracts/utils/cryptography/MerkleProof.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "./RequestBoard.sol";
import "./ProviderCommit.sol";

contract ResultAnchor is Ownable {
    struct Anchor {
        bytes32 merkleRoot; // root of encrypted results (leaves = keccak256(provider||requestId||encryptedPayloadHash))
        uint256 timestamp;
        address submitter; // operator publishing anchors
    }

    RequestBoard public requestBoard;
    ProviderCommit public providerCommit;

    mapping(uint256 => Anchor) public anchors; // anchorId => Anchor
    uint256 public anchorCount;

    event AnchorPublished(uint256 indexed anchorId, bytes32 merkleRoot, address indexed submitter);
    event ResultAccepted(uint256 indexed requestId, address indexed provider, uint256 anchorId);

    constructor(address _requestBoard, address _providerCommit) {
        requestBoard = RequestBoard(_requestBoard);
        providerCommit = ProviderCommit(_providerCommit);
    }

    // publish a Merkle root of encrypted results (off-chain payloads stored encrypted)
    function publishAnchor(bytes32 merkleRoot) external returns (uint256) {
        anchorCount++;
        anchors[anchorCount] = Anchor({merkleRoot: merkleRoot, timestamp: block.timestamp, submitter: msg.sender});
        emit AnchorPublished(anchorCount, merkleRoot, msg.sender);
        return anchorCount;
    }

    // Provider calls to accept reward once their revealed payload is included in anchor
    // leaf = keccak256(abi.encodePacked(provider, requestId, payloadHash))
    function acceptResult(uint256 requestId, address provider, bytes32 payloadHash, uint256 anchorId, bytes32[] calldata proof) external {
        Anchor storage a = anchors[anchorId];
        require(a.timestamp != 0, "anchor missing");
        bytes32 leaf = keccak256(abi.encodePacked(provider, requestId, payloadHash));
        require(MerkleProof.verify(proof, a.merkleRoot, leaf), "invalid proof");

        // Ensure provider revealed matching commit
        ProviderCommit.Commit memory c = providerCommit.commits(provider, requestId);
        require(c.revealed, "provider not revealed");

        // Optionally, verify payloadHash matches revealed payload (this design assumes providerCommit stored payloadHash on reveal event)
        // For simplicity, we rely on off-chain watchers to match reveal events and merkle inclusion.

        // Claim reward from RequestBoard
        requestBoard.claimReward(requestId, provider);
        emit ResultAccepted(requestId, provider, anchorId);
    }
}
