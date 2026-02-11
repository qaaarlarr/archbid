
ArchBid is a decentralized bidding platform designed specifically for architecture and construction projects. It enables transparent, fair contractor selection through blockchain technology, ensuring that all bids are immutable, verifiable, and tamper-proof.

## Core Features

### Project Management
- **Project Creation**: Property owners can create architecture projects with detailed specifications
- **Project Status Tracking**: Monitor projects through different lifecycle stages (open, evaluation, awarded, completed, cancelled)
- **Budget Definition**: Set clear budget expectations for potential contractors

### Bidding System
- **Transparent Bidding**: Contractors submit bids with detailed proposals and timelines
- **Bid Tracking**: All bids are permanently recorded on the blockchain
- **Competitive Selection**: Multiple contractors can bid on the same project

### Evaluation & Award
- **Bid Evaluation**: Project owners can review and evaluate submitted bids
- **Contractor Selection**: Fair awarding process based on proposal quality and pricing
- **Commitment Enforcement**: Once awarded, the contract is binding on the blockchain

### Security & Trust
- **Immutable Records**: All project and bid data is permanently stored
- **Owner Verification**: Only project owners can manage their projects
- **Status Controls**: Strict state management prevents invalid operations

## Smart Contract Functions

### Project Operations
- `create-project`: Initialize a new architecture project
- `get-project`: Retrieve project details by ID
- `update-project-status`: Modify project lifecycle status
- `cancel-project`: Withdraw a project from bidding

### Bidding Operations
- `submit-bid`: Contractors submit their proposals
- `get-bid`: Retrieve specific bid information
- `get-bids-for-project`: View all bids for a project
- `award-bid`: Select winning contractor

### Query Operations
- `get-project-count`: Total number of projects
- `get-bid-count`: Total number of bids submitted
- `get-owner-projects`: Projects created by specific owner

## Data Structures

### Project Schema
- Project ID (unique identifier)
- Project Owner (blockchain address)
- Title & Description
- Budget Allocation
- Timeline Estimates
- Current Status
- Award Information

### Bid Schema
- Bid ID (unique identifier)
- Associated Project
- Contractor Address
- Bid Amount
- Proposal Details
- Estimated Completion Time
- Submission Timestamp
- Bid Status

## Project Status Flow

1. **Open**: Accepting contractor bids
2. **Evaluation**: Owner reviewing submissions
3. **Awarded**: Contract assigned to winning bidder
4. **Completed**: Project successfully finished
5. **Cancelled**: Project withdrawn

## Technical Specifications

- **Language**: Clarity Smart Contract
- **Blockchain**: Stacks
- **Development Tool**: Clarinet CLI
- **Contract Size**: 200+ lines of production code

## Usage Example

### Creating a Project
```clarity
(contract-call? .archbid create-project 
    u"Modern Office Complex" 
    u"5-story commercial building with sustainable design" 
    u1000000 
    u365)
```

### Submitting a Bid
```clarity
(contract-call? .archbid submit-bid 
    u1 
    u850000 
    u"Experienced team with 15-year track record" 
    u300)
```

### Awarding a Contract
```clarity
(contract-call? .archbid award-bid u1 u1)
```

## Benefits

- **Transparency**: All bids visible and verifiable
- **Fairness**: No favoritism or hidden dealings
- **Security**: Blockchain-backed data integrity
- **Efficiency**: Streamlined contractor selection
- **Trust**: Immutable audit trail for all transactions

## Getting Started

1. Deploy the contract to Stacks blockchain
2. Create your architecture project with specifications
3. Wait for contractor bids
4. Review proposals and select the best fit
5. Award the contract and begin construction

## Development

### Prerequisites
- Clarinet CLI installed
- Basic understanding of Clarity language

### Commands
```bash
# Check contract syntax
clarinet check

# Run tests
clarinet test

# Deploy to devnet
clarinet integrate
```

## License

MIT License - Open source architecture bidding for everyone.
