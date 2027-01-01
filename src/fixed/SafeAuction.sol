// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

contract SafeAuction {
    address public highestBidder;
    uint256 public highestBid;
    mapping(address => uint256) public pendingReturns;

    function bid() external payable {
        require(msg.value > highestBid, "Bid too low");

        // Record the refund instead of sending it.
        if (highestBidder != address(0)) {
            pendingReturns[highestBidder] += highestBid;
        }

        highestBidder = msg.sender;
        highestBid = msg.value;
    }

    function withdraw() external {
        uint256 amount = pendingReturns[msg.sender];
        require(amount > 0, "Nothing to withdraw");

        // Effects before interaction.
        pendingReturns[msg.sender] = 0;

        (bool success,) = payable(msg.sender).call{ value: amount }("");
        require(success, "Transfer failed");
    }
}
