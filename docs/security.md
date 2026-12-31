Security considerations
- Commit-reveal windows must be tuned to expected provider latency.
- Consider requiring a provider bond to discourage spamming or invalid reveals.
- For ERC20 rewards, ensure tokens follow standard behavior or use wrappers.
- MerkleProof verification assumes leaves are constructed consistently. Off-chain/ on-chain encoding must match exactly.
- This example does minimal checks tying revealed payloadHash to anchor inclusion; a production system should verify revealed payloadHash equals one used in the merkle leaf.
