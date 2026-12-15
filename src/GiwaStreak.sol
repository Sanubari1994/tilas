// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
/// @title GiwaStreak - daily check-in streak registry for GIWA Sepolia
/// @notice One check-in per UTC day per wallet. Streak grows on consecutive days, resets after a gap.
contract GiwaStreak {
    struct User { uint64 lastDay; uint32 streak; uint32 total; string lastMessage; }
    mapping(address => User) public users;
    uint256 public totalCheckIns;
    event CheckedIn(address indexed user, uint64 indexed day, uint32 streak, string message);
    error AlreadyCheckedInToday();
    error MessageTooLong();
    function today() public view returns (uint64) { return uint64(block.timestamp / 1 days); }
    function checkIn(string calldata message) external returns (uint32 streak) {
        if (bytes(message).length > 140) revert MessageTooLong();
        uint64 day = today();
        User storage u = users[msg.sender];
        if (u.lastDay == day && u.total > 0) revert AlreadyCheckedInToday();
        u.streak = (u.total > 0 && u.lastDay == day - 1) ? u.streak + 1 : 1;
        u.lastDay = day; u.total += 1; u.lastMessage = message;
        totalCheckIns += 1;
        emit CheckedIn(msg.sender, day, u.streak, message);
        return u.streak;
    }
    function getUser(address a) external view returns (uint64 lastDay, uint32 streak, uint32 total, string memory lastMessage) {
        User storage u = users[a]; return (u.lastDay, u.streak, u.total, u.lastMessage);
    }
}
