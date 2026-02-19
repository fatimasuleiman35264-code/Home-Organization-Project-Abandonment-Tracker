# Home Organization Project Abandonment Tracker

A blockchain-based reality check system that measures Marie Kondo enthusiasm versus junk drawer reality. This smart contract platform quantifies the gap between organizational intentions and actual outcomes.

## Overview

The Home Organization Project Abandonment Tracker is a decentralized application built on the Stacks blockchain using Clarity smart contracts. It provides an immutable, transparent way to track home organization attempts, measure their success rates, and calculate the financial and practical costs of abandoned organizing projects.

## Purpose

This system addresses a universal human experience: the enthusiasm of starting a home organization project versus the reality of its completion. By tracking organizational purchases, project milestones, and actual usage patterns, users gain insight into their organizational habits and financial patterns.

## Smart Contracts

### 1. Container Store Regret Coefficient

Calculates money spent on organizers never used. This contract tracks:

- **Purchase Tracking**: Records organizational product purchases with timestamps, costs, and intended purposes
- **Usage Monitoring**: Allows users to log actual usage of purchased items
- **Regret Calculation**: Computes the "regret coefficient" based on unused items and their costs
- **Financial Analysis**: Provides insights into spending patterns on organizational tools
- **Item Categories**: Tracks different types of organizers (bins, labels, shelving, dividers, etc.)

**Key Features:**
- Register organizational product purchases
- Track intended use versus actual use
- Calculate total money spent on unused organizers
- Generate regret scores based on item usage patterns
- Query purchase history and usage statistics

### 2. Pile Relocation vs. Actual Organizing

Distinguishes moving mess from eliminating mess. This contract tracks:

- **Project Registration**: Creates records of organization projects with goals and timelines
- **Action Logging**: Tracks whether actions are actual organizing or just moving piles
- **Progress Measurement**: Calculates the ratio of real organization to pile shuffling
- **Space Analysis**: Monitors which areas are being addressed
- **Completion Tracking**: Determines if projects are actually finished or just relocated

**Key Features:**
- Define organization projects with clear goals
- Log organizing actions (categorize, discard, relocate, or shuffle)
- Calculate effectiveness score (organizing vs. relocating ratio)
- Track completion status and actual outcomes
- Generate reports on organization patterns

## Technical Architecture

### Built With
- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Testing**: Clarinet test suite

### Contract Design Principles
- **Immutability**: All records are permanent and tamper-proof
- **Transparency**: All data is publicly verifiable
- **Simplicity**: Clean, straightforward implementations without cross-contract dependencies
- **Gas Efficiency**: Optimized for minimal transaction costs
- **User-Centric**: Designed around real-world organizational behavior patterns

## Data Structures

### Container Store Regret Coefficient
- Purchase records with item details, costs, and purchase dates
- Usage logs with timestamps and frequency
- Category classifications for different organizer types
- User spending totals and regret calculations

### Pile Relocation vs. Actual Organizing
- Project definitions with goals, timelines, and target areas
- Action logs categorizing each organizing activity
- Effectiveness metrics and completion status
- Space-based tracking for different rooms/areas

## Use Cases

1. **Personal Accountability**: Track your own organization patterns and spending
2. **Financial Awareness**: Understand how much money goes to unused organizing products
3. **Behavioral Insights**: Identify patterns of pile shuffling versus actual organizing
4. **Goal Setting**: Set realistic organization goals based on historical data
5. **Shopping Decisions**: Make informed purchases based on past usage patterns

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Stacks wallet for blockchain interaction
- Basic understanding of Clarity smart contracts

### Installation

```bash
# Clone the repository
git clone https://github.com/fatimasuleiman35264-code/Home-Organization-Project-Abandonment-Tracker.git

# Navigate to project directory
cd Home-Organization-Project-Abandonment-Tracker

# Check contract syntax
clarinet check

# Run tests
clarinet test
```

### Contract Deployment

```bash
# Deploy to Devnet
clarinet deploy --devnet

# Deploy to Testnet
clarinet deploy --testnet
```

## Usage Examples

### Recording a Purchase
```clarity
(contract-call? .container-store-regret-coefficient register-purchase 
  "Clear Storage Bins - Set of 12" 
  u4999 
  "Kitchen pantry organization")
```

### Logging an Organization Action
```clarity
(contract-call? .pile-relocation-vs-actual-organizing log-action
  u1
  "organize"
  "Sorted kitchen drawer by category")
```

### Checking Regret Coefficient
```clarity
(contract-call? .container-store-regret-coefficient calculate-regret-score tx-sender)
```

## Project Philosophy

This project embraces the humorous reality of home organization attempts. Rather than promising perfect organization, it provides honest tracking of our organizational tendencies. The blockchain provides an immutable record that can't be rationalized away, creating accountability through transparency.

## Future Enhancements

- Social features to compare organizational patterns
- Recommendations based on historical success rates
- Integration with shopping platforms to prevent impulse purchases
- Gamification elements to encourage follow-through
- Analytics dashboard for visualization

## Contributing

Contributions are welcome! Please feel free to submit issues, feature requests, or pull requests.

## License

This project is open source and available under the MIT License.

## Contact

For questions or suggestions, please open an issue on GitHub.

---

*Remember: The first step to better organization is acknowledging your organizational abandonment patterns. This system helps you do exactly that.*
