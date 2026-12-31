const { expect } = require('chai');
const { ethers } = require('hardhat');

describe('Privacy-Preserving AI Oracles - flow', function () {
  let RequestBoard, ProviderCommit, ResultAnchor;
  let board, commit, anchor;
  let owner, requester, provider, operator;

  beforeEach(async function () {
    [owner, requester, provider, operator] = await ethers.getSigners();
    RequestBoard = await ethers.getContractFactory('RequestBoard');
    ProviderCommit = await ethers.getContractFactory('ProviderCommit');
    ResultAnchor = await ethers.getContractFactory('ResultAnchor');

    board = await RequestBoard.deploy();
    await board.deployed();
    commit = await ProviderCommit.deploy();
    await commit.deployed();
    anchor = await ResultAnchor.deploy(board.address, commit.address);
    await anchor.deployed();
  });

  it('creates request, provider commit/reveal, publish anchor, accept result and claim reward', async function () {
    const reward = ethers.utils.parseEther('1');
    // create request with ETH reward
    await board.connect(requester).createRequest(ethers.constants.AddressZero, reward, 1000, { value: reward });
    const id = 1;

    // provider prepares payloadHash and commit
    const payloadHash = ethers.utils.keccak256(ethers.utils.toUtf8Bytes('encrypted_payload_1'));
    const nonce = 42;
    const commitHash = await commit.computeCommitHash(id, provider.address, payloadHash, nonce);

    // submit commit
    await commit.connect(provider).submitCommit(id, commitHash);

    // reveal
    await commit.connect(provider).reveal(id, payloadHash, nonce, 'ipfs://proof');

    // operator publishes anchor containing the leaf
    const leaf = ethers.utils.keccak256(ethers.utils.solidityPack(['address','uint256','bytes32'], [provider.address, id, payloadHash]));
    // For single-leaf tree, merkle root = leaf
    const tx = await anchor.connect(operator).publishAnchor(leaf);
    const receipt = await tx.wait();

    // anchorId = 1
    // accept result: provider claims reward
    await anchor.connect(provider).acceptResult(id, provider.address, payloadHash, 1, []);

    // check request fulfilled
    const r = await board.requests(id);
    expect(r.fulfilled).to.equal(true);
  });
});
