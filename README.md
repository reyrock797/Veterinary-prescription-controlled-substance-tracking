# Veterinary Prescription Controlled Substance Tracking

A blockchain-based drug compliance platform for documenting narcotic prescriptions, maintaining DEA logs, tracking inventory, preventing veterinary diversion, and ensuring regulatory compliance in veterinary medicine.

## Overview

This smart contract system provides a comprehensive solution for veterinary practices to manage controlled substances in compliance with DEA regulations. The platform enables veterinarians to document every controlled prescription, maintain accurate logs, track inventory levels, and prevent drug diversion through immutable blockchain records.

## Features

### Core Functionality

- **Prescription Documentation**: Record detailed information about every controlled substance prescription
- **DEA Log Management**: Maintain compliant logs with all required regulatory information
- **Inventory Tracking**: Real-time monitoring of controlled substance inventory levels
- **Diversion Prevention**: Alert system for suspicious patterns and unauthorized access attempts
- **Regulatory Compliance**: Automated compliance checking against DEA requirements
- **Audit Trail**: Immutable record of all transactions and modifications

### Key Benefits

- **Transparency**: All records are permanently stored on the blockchain
- **Security**: Cryptographic protection prevents unauthorized modifications
- **Accountability**: Clear ownership and responsibility tracking
- **Compliance**: Automated verification against regulatory requirements
- **Efficiency**: Streamlined documentation process reduces administrative burden

## Technical Architecture

### Smart Contract: veterinary-controlled-rx-tracker

The core contract manages all aspects of controlled substance tracking including:

- Prescription issuance and documentation
- DEA log entry creation and maintenance
- Inventory level monitoring and alerts
- User access control and permissions
- Compliance validation and reporting
- Historical record queries and auditing

### Data Structures

- **Prescriptions**: Patient info, drug details, quantities, dates, prescriber info
- **DEA Logs**: Transaction type, drug name, quantity, balance, date/time stamps
- **Inventory Records**: Current stock levels, reorder points, expiration tracking
- **Access Logs**: User actions, timestamps, authorization levels
- **Compliance Records**: Audit results, violation flags, corrective actions

## Use Cases

### Veterinary Practices

- Document controlled prescriptions for patients
- Maintain accurate DEA-compliant logs
- Track inventory to prevent shortages or overstock
- Generate reports for DEA inspections
- Monitor staff access to controlled substances

### Regulatory Authorities

- Audit veterinary practice compliance
- Investigate potential diversion cases
- Verify prescription legitimacy
- Track controlled substance distribution patterns

### Practice Administrators

- Monitor usage patterns across multiple locations
- Ensure staff compliance with protocols
- Generate operational reports
- Manage access permissions and roles

## Getting Started

### Prerequisites

- Clarinet CLI installed
- Node.js and npm
- Git

### Installation

```bash
# Clone the repository
git clone https://github.com/reyrock797/Veterinary-prescription-controlled-substance-tracking.git

# Navigate to project directory
cd Veterinary-prescription-controlled-substance-tracking

# Install dependencies
npm install

# Run contract checks
clarinet check
```

### Development

```bash
# Create a new contract
clarinet contract new <contract-name>

# Run tests
npm test

# Check contract syntax
clarinet check
```

## Contract Functions

### Public Functions

- `record-prescription`: Document a new controlled substance prescription
- `add-dea-log-entry`: Create a new DEA log entry
- `update-inventory`: Modify inventory levels after transactions
- `authorize-user`: Grant access permissions to users
- `revoke-access`: Remove user access rights
- `flag-suspicious-activity`: Report potential diversion attempts
- `generate-compliance-report`: Create regulatory compliance reports

### Read-Only Functions

- `get-prescription-details`: Retrieve specific prescription information
- `get-dea-logs`: Query DEA log entries by date range
- `get-inventory-status`: Check current inventory levels
- `verify-compliance`: Validate regulatory compliance status
- `get-user-permissions`: Check user access levels
- `get-audit-trail`: Retrieve historical transaction records

## Security Considerations

- Only authorized veterinarians can create prescriptions
- Practice administrators control user permissions
- All modifications are logged with timestamps and user IDs
- Inventory discrepancies trigger automatic alerts
- Regular compliance checks prevent violations

## Compliance Standards

This system adheres to:

- DEA Controlled Substances Act requirements
- State veterinary board regulations
- Professional practice standards
- Data privacy and security regulations (HIPAA considerations)
- Pharmaceutical industry best practices

## Roadmap

- [ ] Multi-location support for veterinary chains
- [ ] Integration with e-prescribing systems
- [ ] Mobile app for on-site inventory management
- [ ] Advanced analytics for usage patterns
- [ ] Automated DEA reporting submissions
- [ ] Integration with pharmaceutical distributors

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Make your changes with clear commit messages
4. Add tests for new functionality
5. Ensure all tests pass with `clarinet check`
6. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For issues, questions, or contributions:

- Open an issue on GitHub
- Contact the development team
- Review documentation at [project wiki]

## Acknowledgments

- Built with Clarinet and Clarity smart contract language
- Inspired by the need for better controlled substance management in veterinary medicine
- Developed in compliance with DEA regulations and veterinary practice standards

---

**Disclaimer**: This system is designed to assist with regulatory compliance but does not replace professional legal advice. Veterinary practices should consult with legal counsel to ensure full compliance with all applicable regulations.
