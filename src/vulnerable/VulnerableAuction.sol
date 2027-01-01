// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

// Intentionally vulnerable: for local educational use only.
contract VulnerableAuction {
    address public highestBidder;
    uint256 public highestBid;

    function bid() external payable {
        require(msg.value > highestBid, "Bid too low");

        address previousBidder = highestBidder;
        uint256 previousBid = highestBid;

        highestBidder = msg.sender;
        highestBid = msg.value;

        // Vulnerability: a failing refund blocks every new bid.
        if (previousBidder != address(0)) {
            (bool success,) = payable(previousBidder).call{ value: previousBid }("");
            require(success, "Refund failed");
        }
    }
}
