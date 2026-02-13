# Digital Minimalism Maximalist Paradox

A satirical yet functional blockchain-based system that documents and tracks your ever-growing collection of productivity apps designed to help you use fewer apps.

## Overview

This project implements a decentralized tracking system for the modern productivity paradox: the more tools we acquire to simplify our lives, the more complex our digital ecosystem becomes. Built on the Stacks blockchain using Clarity smart contracts, this system provides immutable proof of your journey through digital minimalism maximalism.

## Project Description

Documents your collection of 37 apps designed to help you use fewer apps. The system tracks two critical metrics of modern productivity theater:

1. **Focus App Context Switching Irony** - Measures time spent switching between Forest, Freedom, and Cold Turkey instead of actually working
2. **Notion Template Hoarding Intervention** - Alerts you when your 'productivity templates' folder exceeds your actual completed projects

## Smart Contracts

### 1. Focus App Context Switching Irony Contract (`focus-app-context-switching-irony.clar`)

This contract tracks the ironic behavior of switching between multiple focus/productivity apps while trying to focus. It maintains metrics on:
- Time spent in each focus app
- Number of context switches
- Total productive time vs. app-switching time
- User statistics and leaderboards

**Key Features:**
- Record app usage sessions with timestamps
- Track context switching patterns
- Calculate productivity waste metrics
- Generate irony scores based on switching frequency
- Store immutable records of your productivity theater

### 2. Notion Template Hoarding Intervention Contract (`notion-template-hoarding-intervention.clar`)

An intervention system that monitors your template-to-completion ratio and triggers alerts when your collection exceeds reasonable bounds.

**Key Features:**
- Track template acquisitions with categories
- Monitor actual project completions
- Calculate hoarding ratios
- Trigger intervention alerts at configurable thresholds
- Maintain historical hoarding patterns
- Community comparison metrics

## Technical Architecture

### Blockchain Layer
- **Platform**: Stacks Blockchain
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet

### Data Structures
Both contracts utilize:
- Maps for user data storage
- Tuples for complex data structures
- Variables for global state management
- Lists for historical tracking

### Security Features
- Principal-based authentication
- Read-only functions for data queries
- Protected state mutations
- Immutable historical records

## Installation

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js and npm (for testing)
- Git

### Setup

```bash
# Clone the repository
git clone https://github.com/hauwasuleiman9766-afk/Digital-Minimalism-Maximalist-Paradox.git

# Navigate to project directory
cd Digital-Minimalism-Maximalist-Paradox

# Install dependencies
npm install

# Check contract syntax
clarinet check

# Run tests
npm test
```

## Usage

### Deploying Contracts

```bash
# Check contracts are valid
clarinet check

# Run in console mode for testing
clarinet console

# Deploy to testnet
clarinet deploy --testnet
```

### Interacting with Contracts

#### Record App Switching
```clarity
(contract-call? .focus-app-context-switching-irony record-app-switch 
  "Forest" 
  u300 
  u5)
```

#### Add Template
```clarity
(contract-call? .notion-template-hoarding-intervention add-template 
  "Ultimate GTD System v47" 
  "productivity")
```

#### Check Your Stats
```clarity
(contract-call? .focus-app-context-switching-irony get-user-stats tx-sender)
(contract-call? .notion-template-hoarding-intervention get-hoarding-ratio tx-sender)
```

## Development

### Project Structure
```
Digital-Minimalism-Maximalist-Paradox/
├── contracts/
│   ├── focus-app-context-switching-irony.clar
│   └── notion-template-hoarding-intervention.clar
├── tests/
│   ├── focus-app-context-switching-irony.test.ts
│   └── notion-template-hoarding-intervention.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

### Running Tests

```bash
# Run all tests
npm test

# Run specific contract tests
clarinet test

# Check contract syntax
clarinet check
```

### Code Style
- Follow Clarity best practices
- Use descriptive variable names
- Comment complex logic
- Keep functions focused and single-purpose

## Contributing

This is a satirical project, but contributions are welcome! Whether you want to add more ironic metrics, improve the contracts, or enhance the documentation, feel free to submit a PR.

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Write/update tests
5. Submit a pull request

## Roadmap

- [ ] Add mobile app for real-time switching tracking
- [ ] Integrate with actual productivity apps APIs
- [ ] Create dashboard for visualization
- [ ] Implement NFT badges for achievement milestones
- [ ] Add social features for comparing hoarding habits
- [ ] Create browser extension for automatic tracking

## License

MIT License - Feel free to use this to document your own productivity paradoxes.

## Disclaimer

This project is a satirical commentary on modern productivity culture. While fully functional, it's meant to highlight the irony of our digital tool accumulation habits. Use it to gain self-awareness, have a laugh, or simply as a blockchain development reference.

## Contact

- GitHub: [@hauwasuleiman9766-afk](https://github.com/hauwasuleiman9766-afk)
- Issues: [Project Issues](https://github.com/hauwasuleiman9766-afk/Digital-Minimalism-Maximalist-Paradox/issues)

## Acknowledgments

Built with Clarity and Clarinet on the Stacks blockchain. Special thanks to the Stacks community for making decentralized app development accessible and enjoyable.

---

*"The best way to manage your 37 productivity apps is with a 38th app that tracks them all." - Ancient Productivity Proverb*
