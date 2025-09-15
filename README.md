# decentralized-learning-hub

## Overview

An educational platform that issues verifiable digital credentials and micro-certifications for online learning achievements. Students earn blockchain-verified certificates that employers can instantly verify, while educators receive fair compensation through automated royalty distribution. The platform supports peer-to-peer learning marketplaces and skill verification systems.

This project is built on the Stacks blockchain using Clarity smart contracts, providing a decentralized solution for educational credentialing.

## Features

- **credential-issuer**: Issues tamper-proof digital certificates and micro-credentials, manages academic achievement records, and provides instant verification services for employers and institutions.
- **educator-rewards**: Automatically distributes compensation to content creators and educators based on engagement metrics, manages revenue sharing for collaborative courses, and handles reputation scoring.

## Architecture

The system consists of the following smart contracts:

### credential-issuer

Issues tamper-proof digital certificates and micro-credentials for educational achievements.

**Key Functions:**
- Institution registration and accreditation
- Digital credential issuance
- Instant verification services
- Academic record management

### educator-rewards

Manages educator compensation and revenue sharing for educational content.

**Key Functions:**
- Educator registration and profiling
- Course creation and management
- Automated revenue distribution
- Reputation scoring system

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Stacks smart contract development toolkit
- [Node.js](https://nodejs.org/) - JavaScript runtime
- [Git](https://git-scm.com/) - Version control system

### Installation

1. Clone the repository:
   ```bash
   git clone https://github.com/davyledro/decentralized-learning-hub.git
   cd decentralized-learning-hub
   ```

2. Install dependencies:
   ```bash
   clarinet install
   ```

### Development

1. Check contract syntax:
   ```bash
   clarinet check
   ```

2. Run tests:
   ```bash
   clarinet test
   ```

3. Start local development environment:
   ```bash
   clarinet integrate
   ```

### Deployment

1. Deploy to testnet:
   ```bash
   clarinet deployments apply -p testnet
   ```

2. Deploy to mainnet:
   ```bash
   clarinet deployments apply -p mainnet
   ```

## Contract API

### credential-issuer

**Public Functions:**
- `register-institution`: Register educational institution
- `issue-credential`: Issue digital certificate
- `verify-credential`: Verify credential authenticity

**Read-Only Functions:**
- `get-credential`: Retrieve credential details
- `get-institution`: Get institution information
- `get-contract-stats`: Get contract statistics

### educator-rewards

**Public Functions:**
- `register-educator`: Register educator profile
- `create-course`: Create new course
- `process-enrollment`: Handle course enrollment and payment
- `update-reputation`: Update educator reputation score

**Read-Only Functions:**
- `get-educator`: Get educator profile
- `get-course`: Get course information
- `get-contract-stats`: Get contract statistics

## Testing

The project includes comprehensive test suites for all smart contracts:

```bash
# Run all tests
clarinet test

# Run specific test file
clarinet test tests/decentralized-learning-hub_test.ts
```

## Contributing

We welcome contributions! Please see [CONTRIBUTING.md](CONTRIBUTING.md) for details.

## Security

This project implements several security measures:

- **Access Control**: Role-based permissions for institutions and educators
- **Input Validation**: Comprehensive parameter checking
- **Credential Integrity**: Tamper-proof digital certificates
- **Revenue Protection**: Secure automated payment distribution

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Acknowledgments

- Stacks Foundation for blockchain infrastructure
- Educational institutions for requirements gathering
- Community contributors

---

Built with ❤️ on Stacks blockchain
