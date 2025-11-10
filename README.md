# Prison Video Visitation Scheduling

## Overview

The Prison Video Visitation Scheduling platform is a blockchain-based correctional facility management system that revolutionizes remote family visits through secure video sessions. Built on the Stacks blockchain using Clarity smart contracts, this platform provides transparent, tamper-proof records for scheduling video visits, verifying visitor identities, monitoring communication security, and tracking visit history for inmates and their families.

## System Description

This platform addresses critical challenges in correctional facility visitation management by providing:

- **Video Visit Scheduling**: Digital booking system for remote family visits with inmates
- **Visitor Identity Verification**: Secure identity verification and authorization tracking
- **Session Monitoring**: Real-time session monitoring and security protocol enforcement
- **Security Protocol Enforcement**: Compliance with facility security requirements and regulations
- **Visit History Tracking**: Complete historical records of all visitation sessions

## Key Features

### Video Visit Scheduling
- Schedule video visits with available time slots
- Coordinate between visitors and inmates
- Automatic slot availability management
- Support for multiple visit durations
- Cancellation and rescheduling capabilities

### Visitor Identity Verification
- Verify visitor identities before approval
- Track visitor authorization status
- Maintain visitor relationship records
- Background check status tracking
- Visitor restriction management

### Session Monitoring
- Real-time session status tracking
- Session start and end timestamps
- Connection quality monitoring
- Security incident logging
- Automated session termination controls

### Security Protocol Enforcement
- Pre-visit security screening requirements
- Content filtering and monitoring flags
- Prohibited behavior detection
- Automatic compliance checking
- Security alert generation

### Visit History Tracking
- Complete visit history for each inmate
- Visitor frequency analysis
- Session duration tracking
- Incident reporting and review
- Statistical reporting for facility management

## Technical Architecture

### Smart Contract: video-visitation-scheduler

The core smart contract manages all platform operations including:
- Visit scheduling and slot management
- Visitor verification and authorization
- Session monitoring and control
- Security protocol enforcement
- Historical record maintenance

### Data Structures

**Visit Request**
- Request ID (unique identifier)
- Inmate identification
- Visitor identification
- Requested time slot
- Visit duration
- Approval status
- Security clearance level

**Visitor Profile**
- Visitor principal address
- Identity verification status
- Relationship to inmate
- Background check status
- Restriction flags
- Authorization level

**Visit Session**
- Session ID
- Inmate and visitor IDs
- Scheduled start/end times
- Actual start/end times
- Session status
- Security incidents
- Recording metadata

## Use Cases

### For Correctional Facilities
- Manage video visitation infrastructure efficiently
- Enforce security protocols automatically
- Monitor all communications for safety
- Generate compliance reports
- Reduce physical visitation overhead

### For Inmates
- Schedule visits with approved family members
- Maintain family connections remotely
- View visit history and upcoming appointments
- Request visit time changes
- Access visit records

### For Family Members and Visitors
- Request and schedule remote visits
- Complete identity verification process
- Access scheduled visit information
- Receive visit reminders and notifications
- Maintain connection with incarcerated relatives

### For Security Personnel
- Monitor active video sessions
- Review security incidents
- Verify visitor authorizations
- Enforce facility policies
- Generate security reports

## Benefits

### Accessibility
- Remote visits eliminate travel requirements
- Increased visitation frequency opportunities
- Broader access for distant family members
- Flexible scheduling options

### Security
- Blockchain-verified visitor identities
- Tamper-proof visit records
- Real-time security monitoring
- Automated compliance enforcement
- Complete audit trails

### Efficiency
- Reduced physical infrastructure needs
- Automated scheduling and verification
- Streamlined security processes
- Lower operational costs

### Family Connection
- More frequent family contact
- Reduced barriers to visitation
- Improved inmate mental health
- Better family relationship maintenance

## Getting Started

### Prerequisites
- Clarinet installed (Stacks smart contract development tool)
- Node.js and npm for testing
- Stacks wallet for mainnet deployment

### Installation

```bash
# Clone the repository
git clone https://github.com/maryamabdulmuminn/Prison-video-visitation-scheduling.git

# Navigate to project directory
cd Prison-video-visitation-scheduling

# Install dependencies
npm install

# Run contract checks
clarinet check

# Run tests
npm test
```

### Development Workflow

1. **Contract Development**: Write Clarity smart contracts in the `contracts/` directory
2. **Testing**: Create comprehensive test suites in the `tests/` directory
3. **Validation**: Run `clarinet check` to validate syntax and logic
4. **Deployment**: Deploy to testnet first, then mainnet after thorough testing

## Contract Functions

### Public Functions
- `register-visitor`: Register new visitor with identity verification
- `request-visit`: Request video visit with inmate
- `approve-visit`: Approve pending visit request (facility staff only)
- `deny-visit`: Deny visit request with reason
- `start-session`: Begin scheduled video visit session
- `end-session`: Terminate active video visit session
- `cancel-visit`: Cancel scheduled visit
- `report-incident`: Log security incident during session
- `update-visitor-status`: Modify visitor authorization status

### Read-Only Functions
- `get-visit-details`: Retrieve complete visit information
- `get-visitor-profile`: Query visitor information and status
- `get-inmate-visits`: List all visits for specific inmate
- `get-session-status`: Check current session state
- `get-visit-history`: Retrieve historical visit records
- `verify-visitor-authorization`: Confirm visitor is authorized
- `get-upcoming-visits`: List scheduled future visits
- `get-security-incidents`: Retrieve incident reports

## Security Considerations

- Only authorized facility staff can approve visits
- Visitor identity verification required before first visit
- Background check completion enforced
- Session monitoring enabled for all visits
- Security incident logging mandatory
- Visitor restrictions automatically enforced
- All actions logged immutably on blockchain

## Compliance and Regulations

This platform is designed to comply with:
- Federal and state correctional facility regulations
- Privacy requirements for inmate communications
- Security monitoring and recording laws
- Visitor screening requirements
- Data retention policies

## Future Enhancements

- Multi-language support for diverse visitor populations
- Mobile app integration for visitors
- AI-based content filtering for security
- Integration with inmate behavior tracking systems
- Video quality optimization features
- Automated translation services
- Family messaging between visits

## Support and Contact

For technical support, questions, or partnership opportunities, please contact the development team or open an issue in the GitHub repository.

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Acknowledgments

Built on Stacks blockchain and Clarity smart contract language, providing Bitcoin-level security for correctional facility video visitation management.
