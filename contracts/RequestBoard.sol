// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "@openzeppelin/contracts/security/ReentrancyGuard.sol";
import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";

contract RequestBoard is ReentrancyGuard {
    using SafeERC20 for IERC20;

    uint256 public requestCount;

    struct Request {
        address requester;
        uint256 reward; // wei (or token amount if token != address(0))
        address token; // address(0) for native ETH
        uint256 deadline; // block.timestamp deadline for accepting bids
        bool fulfilled;
    }

    mapping(uint256 => Request) public requests;

    event RequestCreated(uint256 indexed id, address indexed requester, uint256 reward, address token, uint256 deadline);
    event RequestCancelled(uint256 indexed id);
    event RewardClaimed(uint256 indexed id, address indexed provider);

    function createRequest(address token, uint256 reward, uint256 durationSeconds) external payable returns (uint256) {
        require(durationSeconds > 0, "duration>0");
        if (token == address(0)) {
            require(msg.value == reward, "ETH mismatch");
        } else {
            require(msg.value == 0, "do not send ETH");
            IERC20(token).safeTransferFrom(msg.sender, address(this), reward);
        }

        requestCount++;
        requests[requestCount] = Request({
            requester: msg.sender,
            reward: reward,
            token: token,
            deadline: block.timestamp + durationSeconds,
            fulfilled: false
        });

        emit RequestCreated(requestCount, msg.sender, reward, token, requests[requestCount].deadline);
        return requestCount;
    }

    function cancelRequest(uint256 id) external nonReentrant {
        Request storage r = requests[id];
        require(r.requester == msg.sender, "not owner");
        require(!r.fulfilled, "already fulfilled");
        r.fulfilled = true; // prevent re-entrancy or reuse
        if (r.token == address(0)) {
            (bool sent,) = msg.sender.call{value: r.reward}('');
            require(sent, "ETH send failed");
        } else {
            IERC20(r.token).safeTransfer(r.requester, r.reward);
        }
        emit RequestCancelled(id);
    }

    // Called by ResultAnchor when provider result is verified and accepted
    function claimReward(uint256 id, address provider) external nonReentrant {
        Request storage r = requests[id];
        require(!r.fulfilled, "already fulfilled");
        r.fulfilled = true;
        if (r.token == address(0)) {
            (bool sent,) = payable(provider).call{value: r.reward}('');
            require(sent, "ETH send failed");
        } else {
            IERC20(r.token).safeTransfer(provider, r.reward);
        }
        emit RewardClaimed(id, provider);
    }
}
