# Blockchain-Based Professional Certificate Verification System

Smart contract for issuing and verifying professional certificates as non-transferable NFTs on Ethereum.

## Contract Information

| Item | Value |
|------|-------|
| Network | Sepolia Testnet |
| Contract Address | `0x1147A66310c97F7EBc186fe1C209619413d97e54` |
| Etherscan | https://sepolia.etherscan.io/address/0x1147A66310c97F7EBc186fe1C209619413d97e54 |
| Solidity Version | 0.8.24 |
| Standard | ERC-721 (with URIStorage) |

## Features

- Owner can add / remove authorized issuers
- Authorized issuers can mint certificates with type, expiry date, and IPFS metadata URI
- Issuers can revoke certificates they issued
- Anyone can verify a single certificate or batch of certificates
- Verification returns validity, revocation status, and expiry status

## Installation

No local installation required. Contracts can be compiled and tested directly in Remix IDE.

## Compilation

1. Open [Remix IDE](https://remix.ethereum.org)
2. Create a new file `ProfessionalCertificate.sol`
3. Paste the contract source code
4. Select Solidity Compiler **0.8.24**
5. Click Compile

## Deployment

### Remix (for testing)
1. Go to Deploy & Run
2. Environment: Remix VM
3. Deploy the contract

### Sepolia
The contract has been deployed and verified at:
`0x1147A66310c97F7EBc186fe1C209619413d97e54`

## Testing

### Setup
- Account 1 = Contract Owner
- Account 2 = Issuer
- Account 3 = Certificate Holder

### Test Cases

1. **Add Issuer** (Account 1)
   - Call `addIssuer(Account2)`
   - Check `isIssuer(Account2)` returns `true`

2. **Mint Certificate** (Account 2)
   - Call `mintCertificate(Account3, "Professional", 0, "ipfs://test1")`
   - Token ID 1 is minted

3. **Verify Certificate**
   - Call `verifyCertificate(1)`
   - Returns valid = true, revoked = false, expired = false

4. **Revoke Certificate** (Account 2)
   - Call `revokeCertificate(1)`
   - Call `verifyCertificate(1)` again
   - Returns valid = false, revoked = true

5. **Batch Verification**
   - Call `verifyCertificates([1, 2])`
   - Returns correct status array for multiple certificates

6. **Access Control**
   - Non-owner cannot add issuer
   - Non-issuer cannot mint
   - Non-original issuer cannot revoke

## Functions

| Function | Description | Access |
|----------|-------------|--------|
| `addIssuer(address)` | Add authorized issuer | Owner |
| `removeIssuer(address)` | Remove issuer | Owner |
| `mintCertificate(address, string, uint256, string)` | Mint certificate | Issuer |
| `revokeCertificate(uint256)` | Revoke certificate | Original issuer |
| `verifyCertificate(uint256)` | Verify single certificate | Public |
| `verifyCertificates(uint256[])` | Verify multiple certificates | Public |
| `verifyCertificateReadable(uint256)` | Verify with readable info | Public |

## Events

- `IssuerAdded`
- `IssuerRemoved`
- `CertificateMinted`
- `CertificateRevoked`

## Author

Li Wing Sing  
Student ID: 21388429  
Course: CSIT5760 Blockchain and Smart Contracts

## Acknowledgement

This project was developed with AI assistance for code structure and documentation.  
All design decisions, technical choices, and final review were made by the author.  
The author is fully responsible for the correctness, security, and explainability of the submitted work.
