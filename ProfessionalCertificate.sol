// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

/**
 * @title ProfessionalCertificate
 * @notice NFT-based professional / training certificate verification system.
 *         Authorized issuers can mint certificates with type, expiry, and IPFS metadata.
 *         Certificates can be revoked. Anyone can verify single or multiple certificates.
 */
contract ProfessionalCertificate is ERC721URIStorage, Ownable {
    // ==================== State Variables ====================

    uint256 private _nextTokenId;

    mapping(address => bool) public isIssuer;
    mapping(uint256 => bool) public isRevoked;
    mapping(uint256 => address) public certificateIssuer;
    mapping(uint256 => uint256) public expiryDate;       // unix timestamp
    mapping(uint256 => string) public certificateType;   // e.g. "Professional", "Training", "Advanced"

    // ==================== Events ====================

    event IssuerAdded(address indexed issuer);
    event IssuerRemoved(address indexed issuer);
    event CertificateMinted(
        uint256 indexed tokenId,
        address indexed recipient,
        address indexed issuer,
        string certificateType,
        uint256 expiryDate,
        string tokenURI
    );
    event CertificateRevoked(uint256 indexed tokenId, address indexed issuer);

    // ==================== Modifiers ====================

    modifier onlyIssuer() {
        require(isIssuer[msg.sender], "Not an authorized issuer");
        _;
    }

    // ==================== Constructor ====================

    constructor() ERC721("Professional Certificate", "PCERT") Ownable(msg.sender) {
        _nextTokenId = 1;
    }

    // ==================== Owner Functions ====================

    function addIssuer(address issuer) external onlyOwner {
        require(issuer != address(0), "Zero address");
        require(!isIssuer[issuer], "Already an issuer");
        isIssuer[issuer] = true;
        emit IssuerAdded(issuer);
    }

    function removeIssuer(address issuer) external onlyOwner {
        require(isIssuer[issuer], "Not an issuer");
        isIssuer[issuer] = false;
        emit IssuerRemoved(issuer);
    }

    // ==================== Issuer Functions ====================

    /**
     * @notice Mint a new certificate NFT to a recipient.
     * @param recipient Address that will own the certificate NFT.
     * @param certType  Type of certificate (e.g. "Professional", "Training").
     * @param expiry    Expiry timestamp (0 = no expiry).
     * @param tokenURI  IPFS URI of the metadata JSON.
     */
    function mintCertificate(
        address recipient,
        string calldata certType,
        uint256 expiry,
        string calldata tokenURI
    ) external onlyIssuer returns (uint256) {
        require(recipient != address(0), "Zero recipient");
        require(bytes(certType).length > 0, "Empty certificate type");
        require(bytes(tokenURI).length > 0, "Empty token URI");
        require(expiry == 0 || expiry > block.timestamp, "Expiry must be in the future or 0");

        uint256 tokenId = _nextTokenId++;

        _safeMint(recipient, tokenId);
        _setTokenURI(tokenId, tokenURI);

        certificateIssuer[tokenId] = msg.sender;
        certificateType[tokenId] = certType;
        expiryDate[tokenId] = expiry;
        // isRevoked defaults to false

        emit CertificateMinted(tokenId, recipient, msg.sender, certType, expiry, tokenURI);
        return tokenId;
    }

    /**
     * @notice Revoke a certificate that this issuer previously minted.
     */
    function revokeCertificate(uint256 tokenId) external onlyIssuer {
        require(_ownerOf(tokenId) != address(0), "Certificate does not exist");
        require(certificateIssuer[tokenId] == msg.sender, "Not the issuer of this certificate");
        require(!isRevoked[tokenId], "Already revoked");

        isRevoked[tokenId] = true;
        emit CertificateRevoked(tokenId, msg.sender);
    }

    // ==================== Verification Functions ====================

    /**
     * @notice Verify a single certificate.
     * @return valid     true if exists, not revoked, and not expired
     * @return issuer    address of the issuer
     * @return expiry    expiry timestamp
     * @return revoked   whether it has been revoked
     * @return expired   whether it has expired (false if expiry == 0)
     */
    function verifyCertificate(uint256 tokenId)
        external
        view
        returns (
            bool valid,
            address issuer,
            uint256 expiry,
            bool revoked,
            bool expired
        )
    {
        require(_ownerOf(tokenId) != address(0), "Certificate does not exist");

        issuer = certificateIssuer[tokenId];
        expiry = expiryDate[tokenId];
        revoked = isRevoked[tokenId];
        expired = (expiry != 0 && block.timestamp > expiry);

        valid = !revoked && !expired;
    }

    /**
     * @notice Batch verify multiple certificates.
     * @return valids    array of validity results
     * @return issuers   array of issuers
     * @return expiries  array of expiry timestamps
     * @return revokeds  array of revocation status
     * @return expireds  array of expiry status
     */
    function verifyCertificates(uint256[] calldata tokenIds)
        external
        view
        returns (
            bool[] memory valids,
            address[] memory issuers,
            uint256[] memory expiries,
            bool[] memory revokeds,
            bool[] memory expireds
        )
    {
        uint256 len = tokenIds.length;
        valids = new bool[](len);
        issuers = new address[](len);
        expiries = new uint256[](len);
        revokeds = new bool[](len);
        expireds = new bool[](len);

        for (uint256 i = 0; i < len; i++) {
            uint256 tokenId = tokenIds[i];
            if (_ownerOf(tokenId) == address(0)) {
                // Non-existent certificate → all false / zero
                continue;
            }

            address issuer = certificateIssuer[tokenId];
            uint256 expiry = expiryDate[tokenId];
            bool revoked = isRevoked[tokenId];
            bool expired = (expiry != 0 && block.timestamp > expiry);

            issuers[i] = issuer;
            expiries[i] = expiry;
            revokeds[i] = revoked;
            expireds[i] = expired;
            valids[i] = !revoked && !expired;
        }
    }

    // ==================== View Helpers ====================

    function nextTokenId() external view returns (uint256) {
        return _nextTokenId;
    }
}
