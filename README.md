# Personal Project Scope Creep Visualizer

## Overview

The Personal Project Scope Creep Visualizer is a blockchain-based smart contract system designed to track and analyze the phenomenon of feature bloat in software development projects. This system humorously but accurately maps the journey from "simple todo app" to "distributed real-time collaborative platform with blockchain."

## Purpose

Every developer has experienced scope creep - that inexorable expansion of project requirements that turns a weekend project into a multi-year odyssey. This smart contract system provides a transparent, immutable record of how projects evolve (or devolve) over time, tracking both the MVP Feature List Inflation Rate and the Technology Stack Overengineering Index.

## Key Features

### MVP Feature List Inflation Rate Contract
- Tracks how "minimum" viable products grow by 300% before the first line of code is written
- Records initial feature counts vs. current feature counts
- Calculates inflation percentages in real-time
- Maintains historical snapshots of feature additions
- Provides transparency into project scope expansion

### Technology Stack Overengineering Index Contract
- Counts buzzwords and technologies added to the stack
- Monitors: GraphQL, Redis, Kafka, ML, edge computing, microservices, and more
- Calculates an overengineering score based on project complexity
- Tracks technology trends over project lifecycle
- Identifies potential "resume-driven development" patterns

## Architecture

The system consists of two independent smart contracts deployed on the Stacks blockchain:

1. **mvp-feature-list-inflation-rate.clar** - Manages feature tracking and inflation calculations
2. **technology-stack-overengineering-index.clar** - Manages technology stack monitoring and scoring

Both contracts operate independently without cross-contract calls, ensuring simplicity and reliability.

## Use Cases

- **Project Managers**: Monitor scope creep in real-time and make data-driven decisions
- **Developers**: Humorously document the evolution of their side projects
- **Teams**: Create accountability for feature additions and technology choices
- **Startups**: Track MVP discipline and maintain focus on core features
- **Educators**: Teach about project management and scope control using real blockchain data

## Smart Contract Features

### Data Structures
- Project registrations with owner tracking
- Feature lists with timestamps and descriptions
- Technology stack inventories
- Historical metrics and calculations
- User activity tracking

### Security
- Owner-only modifications
- Input validation on all public functions
- Safe arithmetic operations
- Access control mechanisms
- Error handling for edge cases

### Immutability
All project history is permanently recorded on the blockchain, providing:
- Transparent audit trails
- Tamper-proof records
- Historical analysis capabilities
- Verifiable metrics over time

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm
- Git
- Stacks wallet for deployment

### Installation

```bash
# Clone the repository
git clone https://github.com/fastjohn501-svg/Personal-Project-Scope-Creep-Visualizer.git

# Navigate to project directory
cd Personal-Project-Scope-Creep-Visualizer

# Install dependencies
npm install

# Check contracts
clarinet check
```

### Testing

```bash
# Run all tests
npm test

# Run specific contract tests
clarinet test tests/mvp-feature-list-inflation-rate_test.ts
clarinet test tests/technology-stack-overengineering-index_test.ts
```

### Deployment

```bash
# Deploy to testnet
clarinet deploy --testnet

# Deploy to mainnet
clarinet deploy --mainnet
```

## Contract Functions

### MVP Feature List Inflation Rate

- `register-project` - Initialize a new project
- `add-feature` - Add a feature to the list
- `remove-feature` - Remove a feature (if allowed)
- `calculate-inflation` - Get current inflation rate
- `get-project-stats` - Retrieve project metrics

### Technology Stack Overengineering Index

- `register-stack` - Initialize a project's tech stack
- `add-technology` - Add a new technology to the stack
- `remove-technology` - Remove a technology (if allowed)
- `calculate-overengineering-score` - Get current score
- `get-stack-stats` - Retrieve stack metrics
- `is-buzzword` - Check if a technology is a buzzword

## Metrics Explained

### Inflation Rate
```
Inflation Rate = ((Current Features - Initial Features) / Initial Features) × 100
```

### Overengineering Score
```
Score = (Buzzword Count × 2) + (Total Technologies × 1) - (Essential Technologies × 0.5)
```

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

MIT License - feel free to use this project for learning and humor purposes.

## Acknowledgments

This project is dedicated to all developers who have ever said "it's just a simple CRUD app" and ended up implementing OAuth2, WebSockets, Redis caching, Elasticsearch, and a microservices architecture.

## Disclaimer

This is a humorous take on a real problem in software development. While the metrics are calculated seriously, remember that sometimes complexity is justified. Use this tool to spark conversations about project scope and technology choices, not as a strict judgment system.

---

**Remember**: The best code is code that ships. Don't let perfect be the enemy of good, and don't let your tech stack be the enemy of done.
