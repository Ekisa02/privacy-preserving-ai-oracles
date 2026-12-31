Deployment hints
- Deploy RequestBoard, ProviderCommit, then ResultAnchor with addresses.
- Use off-chain services (IPFS, S3) to store encrypted payloads and proofs. Anchor only compact Merkle roots on-chain.
- Ensure operators and indexers watch events: RequestCreated, CommitSubmitted, Revealed, AnchorPublished, ResultAccepted.
