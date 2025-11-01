# Calendar Meeting Auto-Decliner

**Politely evaporates recurring meetings with data-backed ghosting**

## Overview

Calendar Meeting Auto-Decliner is a blockchain-based smart contract system built on Stacks that automates the process of declining recurring meetings with scientifically credible justifications. The system intelligently generates context-aware excuses aligned to organizational OKRs and leverages timezone complexity to create plausible deniability.

## Problem Statement

Modern work culture is plagued by unnecessary recurring meetings that drain productivity. Manually declining these meetings requires time, creativity, and emotional labor. Calendar Meeting Auto-Decliner solves this by automating the declination process with data-backed justifications that are both credible and professionally acceptable.

## Architecture

The system consists of two primary smart contracts working in tandem:

### 1. Justification Jukebox Contract
- **Purpose**: Selects credible reasons aligned to organizational OKRs
- **Features**:
  - Stores a catalog of pre-approved justification templates
  - Maps justifications to organizational objectives
  - Tracks justification usage to avoid repetition
  - Implements credibility scoring system
  - Provides randomized selection with weighted preferences

### 2. Timezone Tango Contract
- **Purpose**: Blames UTC offsets in a scientifically plausible way
- **Features**:
  - Manages timezone offset calculations
  - Generates timezone-based conflicts
  - Creates believable scheduling confusion scenarios
  - Tracks daylight saving time transitions
  - Provides location-based availability windows

## Key Features

- **Automated Declination**: Smart contract-based meeting rejection system
- **Credibility Engine**: Algorithmically generated excuses aligned with organizational priorities
- **Blockchain Transparency**: Immutable record of declination patterns
- **Privacy Preserving**: On-chain logic without exposing personal calendar data
- **Customizable Templates**: Flexible justification framework adaptable to different organizations
- **Usage Analytics**: Track declination patterns to maintain professional credibility

## Technical Stack

- **Blockchain**: Stacks (Bitcoin Layer 2)
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Testing**: Clarinet integrated testing suite

## Smart Contract Overview

### Justification Jukebox
The justification jukebox maintains a registry of excuse templates categorized by:
- Strategic alignment (OKR-based)
- Urgency level
- Credibility score
- Usage frequency
- Team/department context

### Timezone Tango
The timezone tango contract handles:
- Geographic location mapping
- UTC offset calculations
- DST transition tracking
- Scheduling conflict generation
- Availability window management

## Use Cases

1. **Individual Contributors**: Automatically decline low-priority recurring meetings while maintaining professional relationships
2. **Remote Teams**: Leverage timezone complexity to create scheduling buffer zones
3. **Executive Protection**: Shield leadership from meeting overload with data-backed justifications
4. **Organizational Analytics**: Track meeting declination patterns to identify systemic inefficiencies

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm
- Git

### Installation

```bash
# Clone the repository
git clone https://github.com/haronella9-dev/Calendar-Meeting-Auto-Decliner.git

# Navigate to project directory
cd Calendar-Meeting-Auto-Decliner

# Install dependencies
npm install

# Run contract checks
clarinet check

# Run tests
clarinet test
```

### Development

```bash
# Start Clarinet console
clarinet console

# Deploy contracts locally
clarinet integrate

# Run specific contract tests
clarinet test --filter justification-jukebox
clarinet test --filter timezone-tango
```

## Contract Interaction

### Registering a Justification
```clarity
(contract-call? .justification-jukebox register-justification
  "Critical sprint deadline requires focused execution"
  u95
  "engineering-okr-q4")
```

### Generating a Timezone Conflict
```clarity
(contract-call? .timezone-tango create-conflict
  "America/Los_Angeles"
  "Europe/London"
  u1698840000)
```

## Security Considerations

- All justifications are public on the blockchain
- Usage patterns are transparent and auditable
- No private calendar data is stored on-chain
- Smart contracts are immutable once deployed
- Admin functions are protected by principal checks

## Roadmap

- [ ] Integration with major calendar platforms (Google Calendar, Outlook)
- [ ] AI-powered justification generation
- [ ] Multi-language support
- [ ] Organizational dashboards and analytics
- [ ] Mobile application
- [ ] Slack/Teams bot integration

## Contributing

Contributions are welcome! Please follow these guidelines:
1. Fork the repository
2. Create a feature branch
3. Write comprehensive tests
4. Submit a pull request with detailed description

## License

MIT License - See LICENSE file for details

## Disclaimer

This project is intended for educational and entertainment purposes. Users should exercise professional judgment when declining meetings. The creators are not responsible for any workplace consequences resulting from automated meeting declinations.

## Support

For issues, questions, or feature requests, please open an issue on GitHub.

---

**Built with Clarity on Stacks** | **Powered by Clarinet**
