# LearnHub - Decentralized Learning Community Platform

A blockchain-based platform built on Stacks that incentivizes collaborative learning through study groups, learning session tracking, and achievement rewards.

## Overview

LearnHub enables students and learners to create study groups, log their learning sessions, provide feedback on study groups, and earn Knowledge Tokens (LKT) for their educational activities. The platform gamifies the learning experience while building a transparent, community-driven educational ecosystem.

## Features

### 🎓 Student Profiles
- Customizable usernames
- Study focus areas (math, science, language, arts, mixed)
- Track sessions logged, groups created, and topics mastered
- Progressive student levels (1-5)
- Join date tracking

### 👥 Study Groups
- Create and organize study groups
- Support for various group types: online, library, campus, hybrid
- Configure difficulty levels: beginner, medium, advanced, expert
- Flexible scheduling options: daily, weekly, monthly, flexible
- Track session counts and average ratings
- Set maximum member limits

### 📚 Learning Sessions
- Log study sessions with detailed metadata
- Track duration, subject area, and learning method
- Record session notes and productivity status
- Earn rewards based on session productivity
- Link sessions to specific study groups

### ⭐ Group Feedback System
- Rate study groups on a 1-10 scale
- Provide detailed feedback with text reviews
- Assess group effectiveness (high, medium, low)
- Community-driven helpful votes on feedback
- Automatic average rating calculation

### 🏆 Achievement System
- Unlock achievements based on milestones
- Built-in achievements:
  - `scholar-50`: Complete 50 learning sessions
  - `mentor-9`: Create 9 study groups
- Earn bonus tokens for achievement completion
- Track achievement dates and progress

### 💰 Knowledge Token (LKT) Rewards
- **Session Rewards**: 1.9 LKT for productive sessions (0.633 LKT for non-productive)
- **Group Creation**: 2.4 LKT for creating a study group
- **Achievement Unlock**: 8.8 LKT for claiming achievements
- Maximum supply: 41,000 LKT
- 6 decimal places for micro-rewards

## Smart Contract Architecture

### Data Structures

#### Student Profiles
```clarity
{
  username: (string-ascii 24),
  study-focus: (string-ascii 12),
  sessions-logged: uint,
  groups-created: uint,
  topics-mastered: uint,
  student-level: uint,
  join-date: uint
}
```

#### Study Groups
```clarity
{
  group-name: (string-ascii 36),
  location: (string-ascii 26),
  group-type: (string-ascii 12),
  max-members: uint,
  difficulty: (string-ascii 10),
  schedule: (string-ascii 8),
  organizer: principal,
  session-count: uint,
  average-rating: uint
}
```

#### Learning Sessions
```clarity
{
  group-id: uint,
  student: principal,
  subject-area: (string-ascii 20),
  duration-minutes: uint,
  learning-method: (string-ascii 12),
  period: (string-ascii 8),
  session-notes: (string-ascii 110),
  session-date: uint,
  productive: bool
}
```

## Public Functions

### Study Group Management
- `create-study-group`: Create a new study group
- `submit-feedback`: Provide feedback on a study group
- `vote-helpful`: Vote on helpful feedback

### Learning Session Tracking
- `log-session`: Record a completed learning session

### Profile Management
- `update-username`: Change your display name
- `update-study-focus`: Update your area of study

### Achievement System
- `claim-achievement`: Claim unlocked achievements

## Read-Only Functions

- `get-student-profile`: Retrieve student profile data
- `get-study-group`: Get study group details
- `get-learning-session`: Fetch session information
- `get-group-feedback`: Read feedback for a group
- `get-achievement`: Check achievement status
- `get-name`: Get token name
- `get-symbol`: Get token symbol
- `get-decimals`: Get token decimals
- `get-balance`: Check token balance

## Error Codes

- `u100`: Owner-only operation
- `u101`: Resource not found
- `u102`: Resource already exists
- `u103`: Unauthorized action
- `u104`: Invalid input parameters

## Token Economics

### Supply & Distribution
- **Total Supply**: 41,000 LKT
- **Decimals**: 6 (allowing micro-rewards)
- **Distribution**: Earned through platform participation

### Reward Structure
- Productive sessions incentivized at full rate
- Non-productive sessions receive 1/3 rewards
- Group creation rewards community building
- Achievement bonuses encourage long-term engagement

### Level Progression
Student levels increase based on cumulative learning time:
- Duration-based progression (1000 minutes = 1 level increase)
- Visible status for community recognition

## Getting Started

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) for local development
- Stacks wallet for testnet/mainnet deployment

### Installation

1. Clone the repository
```bash
git clone https://github.com/yourusername/learnhub-contract
cd learnhub-contract
```

2. Install dependencies
```bash
clarinet install
```

3. Run tests
```bash
clarinet test
```

4. Check contract
```bash
clarinet check
```

### Deployment

1. Configure your deployment settings in `settings/Devnet.toml`

2. Deploy to devnet
```bash
clarinet integrate
```

3. For testnet/mainnet deployment, use:
```bash
clarinet deploy --testnet
```

## Usage Examples

### Creating a Study Group
```clarity
(contract-call? .learnhub create-study-group 
  "Advanced Calculus Study Circle"
  "University Library Room 302"
  "library"
  u15
  "advanced"
  "weekly")
```

### Logging a Learning Session
```clarity
(contract-call? .learnhub log-session
  u1
  "Calculus Integration"
  u120
  "practice"
  "evening"
  "Completed problem sets 1-25, focused on u-substitution techniques"
  true)
```

### Claiming an Achievement
```clarity
(contract-call? .learnhub claim-achievement "scholar-50")
```

## Development Roadmap

### Phase 1 (Current)
- ✅ Core contract functionality
- ✅ Token reward system
- ✅ Achievement framework

### Phase 2 (Planned)
- [ ] Advanced achievement types
- [ ] Group membership system
- [ ] Token transfer functionality
- [ ] Study streak tracking

### Phase 3 (Future)
- [ ] NFT certificates for achievements
- [ ] Governance features for community decisions
- [ ] Integration with educational content providers
- [ ] Mobile app interface

## Security Considerations

- All token minting respects maximum supply limits
- Profile creation is automatic and gas-efficient
- Feedback system prevents duplicate reviews
- Achievement claims validate requirements before reward distribution
- Helpful votes prevent self-voting

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

### Code Style
- Follow Clarity best practices
- Add comments for complex logic
- Include tests for new features
- Update documentation as needed

## Testing

Run the full test suite:
```bash
clarinet test
```

Run specific tests:
```bash
clarinet test tests/learnhub_test.ts
```

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Acknowledgments

- Built on [Stacks blockchain](https://www.stacks.co/)
- Inspired by community-driven learning platforms
- Special thanks to the Clarity language developers

## Contact & Support

- **Issues**: [GitHub Issues](https://github.com/yourusername/learnhub-contract/issues)
- **Discussions**: [GitHub Discussions](https://github.com/yourusername/learnhub-contract/discussions)
- **Twitter**: [@LearnHubDAO](https://twitter.com/LearnHubDAO)

## Resources

- [Clarity Documentation](https://docs.stacks.co/docs/clarity/)
- [Stacks Documentation](https://docs.stacks.co/)
- [Clarinet Documentation](https://github.com/hirosystems/clarinet)

---

**Note**: This smart contract is provided as-is. Please conduct thorough testing and auditing before mainnet deployment.
