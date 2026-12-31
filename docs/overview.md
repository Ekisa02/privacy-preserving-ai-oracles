Overview

This compact design separates roles and responsibilities:
- RequestBoard: manages request lifecycle and escrowed rewards.
- ProviderCommit: simple commit-reveal for providers so results cannot be front-run by watchers.
- ResultAnchor: anchors Merkle roots of encrypted outputs so many results can be published in a single transaction and individual inclusion proven cheaply.

Off-chain
- Providers run AI models off-chain, encrypt outputs for requesters, compute payload hashes, and create Merkle trees of encrypted outputs to publish roots.
- Requesters and providers conduct decryption key exchange off-chain once the provider reveals proofuri and proves inclusion.

Security notes
- This example uses simple patterns for pedagogy. In production, add clear replay protections, stronger access controls, slashing, timeouts, on-chain disputes, bonding, and careful gas analysis.
