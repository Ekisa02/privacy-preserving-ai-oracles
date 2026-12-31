Sequence (simplified)
1. Requester posts request to RequestBoard with ETH or ERC20 deposit.
2. Providers compute encrypted outputs and derive payloadHash for each request.
3. Provider submits commit via ProviderCommit for a specific request (hash includes nonce).
4. Provider reveals payloadHash and proofURI within reveal window.
5. Operator (or provider) publishes a Merkle root of encrypted payloads as an anchor in ResultAnchor.
6. Provider calls acceptResult with Merkle proof demonstrating inclusion; ResultAnchor verifies and calls RequestBoard.claimReward to transfer reward.
7. Off-chain, requester retrieves encrypted payload from operator/provider and performs decryption handshake.
