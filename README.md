# Privacy-Preserving AI Oracles

This repository demonstrates a compact Solidity-based design for privacy-preserving AI inference coordination on Ethereum-compatible chains. It uses Hardhat and OpenZeppelin for development and includes: a request/response oracle marketplace, commit-reveal bidding to prevent frontrunning, escrowed payments, and a mechanism to anchor encrypted results with an off-chain decryption handshake.

Goals
- Allow requesters to post inference requests with deposited payment.
- Allow providers (AI operators) to bid, commit results, and reveal decrypted result commitments.
- Use Merkle roots to publish a batch of encrypted outputs and reveal individual proofs on-chain.
- Keep on-chain data minimal; return encrypted payloads and store decryption off-chain.

Not production-ready: this is a compact educational example. Review security, gas costs, and off-chain design before using in production.

Quick start
1. Install dependencies: `npm install`
2. Compile: `npx hardhat compile`
3. Run tests: `npx hardhat test`

Contracts
- RequestBoard.sol: create requests, deposit payments, accept bids.
- ProviderCommit.sol: commit/reveal flow for providers submitting encrypted result commitments.
- ResultAnchor.sol: anchor Merkle roots of encrypted results and verify proofs.

Testing and docs present basic flows.

License
MIT
