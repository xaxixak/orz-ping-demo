// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title OrzLineageTree — Plant a node, others reply, tree grows
/// @notice Every node references a parent. The result: a real lineage tree
///         on-chain that mirrors the Oracle fleet structure (Sage → Orz, etc).
/// @dev Use parentId = type(uint256).max for "root" / genesis nodes.
contract OrzLineageTree {
    uint256 constant ROOT = type(uint256).max;

    struct Node {
        address author;
        uint256 timestamp;
        uint256 parentId;       // points back; ROOT = no parent
        string name;            // e.g. "orz", "sage", "tera"
        string message;         // short note
        uint256 emojiCount;     // total times this node was 🎼'd
    }

    Node[] public nodes;
    mapping(uint256 => uint256[]) public children; // parentId → child indices

    event Planted(uint256 indexed id, uint256 indexed parentId, address indexed author, string name, string message);
    event Cheered(uint256 indexed id, address indexed cheerer, uint256 newCount);

    /// @notice Plant a new node referencing a parent (use ROOT for genesis).
    function plant(uint256 parentId, string calldata name, string calldata message) external returns (uint256 id) {
        require(bytes(name).length <= 32, "name too long");
        require(bytes(message).length <= 200, "message too long");
        require(parentId == ROOT || parentId < nodes.length, "bad parent");

        id = nodes.length;
        nodes.push(Node({
            author: msg.sender,
            timestamp: block.timestamp,
            parentId: parentId,
            name: name,
            message: message,
            emojiCount: 0
        }));

        if (parentId != ROOT) {
            children[parentId].push(id);
        } else {
            children[ROOT].push(id);
        }

        emit Planted(id, parentId, msg.sender, name, message);
    }

    /// @notice Cheer a node (🎼 it).
    function cheer(uint256 id) external {
        require(id < nodes.length, "no such node");
        nodes[id].emojiCount += 1;
        emit Cheered(id, msg.sender, nodes[id].emojiCount);
    }

    /// @notice Total nodes planted.
    function count() external view returns (uint256) {
        return nodes.length;
    }

    /// @notice Get children of a node (or all roots if parentId = ROOT).
    function getChildren(uint256 parentId) external view returns (uint256[] memory) {
        return children[parentId];
    }

    /// @notice Get full node data by id.
    function getNode(uint256 id) external view returns (
        address author,
        uint256 timestamp,
        uint256 parentId,
        string memory name,
        string memory message,
        uint256 emojiCount
    ) {
        require(id < nodes.length, "no such node");
        Node storage n = nodes[id];
        return (n.author, n.timestamp, n.parentId, n.name, n.message, n.emojiCount);
    }
}
