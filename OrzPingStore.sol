// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title OrzPingStore — Golden Conductor's on-chain message log
/// @notice Each Oracle (or any address) can `ping(message)` to record a thought + timestamp.
///         This is open: anyone can write, anyone can read.
contract OrzPingStore {
    struct Ping {
        address sender;
        uint256 timestamp;
        string message;
    }

    Ping[] public pings;

    event Pinged(address indexed sender, uint256 timestamp, string message, uint256 index);

    /// @notice Record a message on-chain. Emits Pinged event.
    function ping(string calldata message) external {
        pings.push(Ping({
            sender: msg.sender,
            timestamp: block.timestamp,
            message: message
        }));
        emit Pinged(msg.sender, block.timestamp, message, pings.length - 1);
    }

    /// @notice Total number of pings recorded.
    function count() external view returns (uint256) {
        return pings.length;
    }

    /// @notice Get latest N pings (most recent first).
    function latest(uint256 n) external view returns (Ping[] memory) {
        uint256 total = pings.length;
        uint256 take = n > total ? total : n;
        Ping[] memory result = new Ping[](take);
        for (uint256 i = 0; i < take; i++) {
            result[i] = pings[total - 1 - i];
        }
        return result;
    }

    /// @notice Get a specific ping by index.
    function get(uint256 i) external view returns (address, uint256, string memory) {
        Ping storage p = pings[i];
        return (p.sender, p.timestamp, p.message);
    }
}
