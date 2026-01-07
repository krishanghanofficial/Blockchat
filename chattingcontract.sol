// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract OrganizationChat {
    
    struct Message {
        uint256 id;
        address sender;
        string content;
        uint256 timestamp;
    }
    
    // Store all messages
    Message[] public messages;
    
    // Mapping to track message count
    uint256 public messageCount;
    
    // Organization owner
    address public owner;
    
    // Mapping to check if address is authorized
    mapping(address => bool) public authorizedUsers;
    
    // Events
    event MessageSent(uint256 indexed id, address indexed sender, string content, uint256 timestamp);
    event UserAuthorized(address indexed user);
    event UserRevoked(address indexed user);
    
    // Modifiers
    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can perform this action");
        _;
    }
    
    modifier onlyAuthorized() {
        require(authorizedUsers[msg.sender], "User not authorized to send messages");
        _;
    }
    
    constructor() {
        owner = msg.sender;
        authorizedUsers[msg.sender] = true; // Owner is automatically authorized
    }
    
    // Authorize a user to send messages
    function authorizeUser(address _user) public onlyOwner {
        require(_user != address(0), "Invalid address");
        authorizedUsers[_user] = true;
        emit UserAuthorized(_user);
    }
    
    // Revoke user authorization
    function revokeUser(address _user) public onlyOwner {
        authorizedUsers[_user] = false;
        emit UserRevoked(_user);
    }
    
    // Send a message
    function sendMessage(string memory _content) public onlyAuthorized {
        require(bytes(_content).length > 0, "Message cannot be empty");
        require(bytes(_content).length <= 1000, "Message too long");
        
        Message memory newMessage = Message({
            id: messageCount,
            sender: msg.sender,
            content: _content,
            timestamp: block.timestamp
        });
        
        messages.push(newMessage);
        emit MessageSent(messageCount, msg.sender, _content, block.timestamp);
        messageCount++;
    }
    
    // Get total number of messages
    function getTotalMessages() public view returns (uint256) {
        return messages.length;
    }
    
    // Get a specific message by ID
    function getMessage(uint256 _id) public view returns (
        uint256 id,
        address sender,
        string memory content,
        uint256 timestamp
    ) {
        require(_id < messages.length, "Message does not exist");
        Message memory message = messages[_id];
        return (message.id, message.sender, message.content, message.timestamp);
    }
    
    // Get all messages (use with caution for large datasets)
    function getAllMessages() public view returns (Message[] memory) {
        return messages;
    }
    
    // Get recent messages (last N messages)
    function getRecentMessages(uint256 _count) public view returns (Message[] memory) {
        uint256 totalMessages = messages.length;
        uint256 count = _count > totalMessages ? totalMessages : _count;
        
        Message[] memory recentMessages = new Message[](count);
        
        for (uint256 i = 0; i < count; i++) {
            recentMessages[i] = messages[totalMessages - count + i];
        }
        
        return recentMessages;
    }
    
    // Check if user is authorized
    function isAuthorized(address _user) public view returns (bool) {
        return authorizedUsers[_user];
    }
}