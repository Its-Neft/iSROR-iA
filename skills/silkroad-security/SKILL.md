# Silkroad Online Security & Encryption

## Overview

Security architecture and encryption mechanisms used in Silkroad Online (vSRO 1.88).

## Encryption Methods

### Blowfish Cipher

- **Algorithm**: Blowfish (Schneier 1994)
- **Key Size**: Variable (typically 128-256 bits)
- **Block Size**: 64 bits
- **Mode**: Typically ECB or CBC
- **Purpose**: Packet encryption, file encryption (PK2)
- **Derivation**: Key derived from password/checksum

### Checksum Validation

- **Purpose**: Integrity checking and key verification
- **Size**: 16 bytes (128 bits)
- **Method**: Used in PK2 header to validate Blowfish key
- **Location**: PK2 header offset 35-51

## PK2 Encryption

### PK2 Header Security

```
Header Structure (256 bytes):
- Offset 0-29: Signature ("JoyMax File Manager!")
- Offset 30-33: Version (0x02000001)
- Offset 34: Encrypted flag (0=plain, 1=encrypted)
- Offset 35-50: Checksum (128-bit verification)
- Offset 51-255: Reserved
```

### Encrypted PK2 Process

1. **Key Generation**: Derive from password via hash
2. **Checksum Validation**: Verify Blowfish key integrity
3. **Block Decryption**: Decrypt entry blocks using Blowfish
4. **Entry Parsing**: Parse 128-byte entry structure
5. **File Data**: Extract file data (encrypted if flag set)

### PK2 Password (169841)

The numeric password is typically:

- Hash with SHA-1 or MD5
- Use first 16 bytes as Blowfish key
- Validate against checksum in header

## Packet Encryption

### In-Transit Encryption

- **Applied To**: Game packets, authentication packets
- **Algorithm**: Blowfish with session key
- **Session Key**: Derived from authentication handshake
- **Renewal**: Per-session basis

### Authentication Flow Security

```
1. Client → Server: Username/Password (TLS)
2. Server: Hash password with salt
3. Server → Client: Session token (encrypted)
4. Client ↔ Server: All packets encrypted with session key
5. Timeout: Session key rotation every N seconds
```

## Account Security

### Password Storage

- **Algorithm**: Bcrypt or similar strong hash
- **Iterations**: 10+ rounds minimum
- **Salt**: Per-account random salt
- **Length**: Minimum 65 characters for hash storage

### Session Management

- **Token Type**: JWT or secure session ID
- **Expiration**: Configurable (typically 24-48 hours)
- **Revocation**: Supported on logout
- **Rotation**: Recommended per major action

### Account Locking

- **Trigger**: N failed login attempts
- **Duration**: 15-30 minutes
- **Notification**: Email/SMS (optional)
- **Whitelist**: IP-based exceptions (optional)

## Network Security

### SSL/TLS

- **Gateway**: HTTPS for login gateway
- **Version**: TLS 1.2 or higher
- **Certificate**: Valid certificate from CA
- **Pinning**: Optional certificate pinning

### DDoS Protection

- **Rate Limiting**: Per IP address
- **Connection Limits**: Max connections per IP
- **Bandwidth Throttling**: Per-client limits
- **Geo-blocking**: Optional by region

## Exploit Prevention

### Common Attack Vectors

- **Packet Injection**: Checksums and nonces
- **Replay Attacks**: Session tokens with timestamps
- **Man-in-the-Middle**: TLS encryption
- **Brute Force**: Rate limiting and account lockout
- **SQL Injection**: Parameterized queries only
- **Buffer Overflow**: Input validation and bounds checking

### Validation Strategies

```cpp
// Packet validation
bool ValidatePacket(const Packet& pkt) {
    if (pkt.size < MIN_PACKET_SIZE) return false;
    if (pkt.size > MAX_PACKET_SIZE) return false;

    uint16_t opcode = pkt.opcode;
    if (!IsValidOpcode(opcode)) return false;

    uint16_t expected_size = GetExpectedSize(opcode);
    if (expected_size && pkt.size != expected_size) return false;

    uint32_t checksum = CalculateChecksum(pkt);
    if (checksum != pkt.checksum) return false;

    return true;
}
```

### Input Sanitization

- **Character Names**: Alphanumeric + spaces only
- **Chat Messages**: UTF-8, max length, filter profanity
- **File Paths**: Whitelist allowed paths, prevent directory traversal
- **Numbers**: Range validation, type checking
- **Timestamps**: Sanity check against server time

## Cryptographic Best Practices

### Random Number Generation

- **Generator**: Cryptographically secure (not `rand()`)
- **Purpose**: Session tokens, nonces, salts
- **Size**: At least 128 bits for security

### Key Management

- **Storage**: Never hardcode keys
- **Rotation**: Periodic key rotation (monthly+)
- **Derivation**: Use KDF for password-based keys
- **Distribution**: Secure channel only

### Hashing

- **Algorithm**: SHA-256 or stronger
- **Salting**: Always salt with random value
- **Iterations**: Minimum 100,000 for password hashing
- **Examples**: Bcrypt (recommended), Argon2, scrypt

## Security Audit Checklist

### Before Deployment

- [ ] All passwords hashed with salt
- [ ] Blowfish keys derived securely
- [ ] Session tokens validated on each request
- [ ] Input validation on all user data
- [ ] SQL injection prevention implemented
- [ ] Rate limiting enabled
- [ ] SSL/TLS certificates valid
- [ ] No hardcoded secrets in code
- [ ] Error messages don't leak information
- [ ] Logs don't contain sensitive data
- [ ] Firewall rules configured
- [ ] Database encrypted at rest

### Post-Deployment

- [ ] Monitor failed login attempts
- [ ] Track unusual packet patterns
- [ ] Log all privilege escalations
- [ ] Regular security audits (monthly)
- [ ] Penetration testing (quarterly)
- [ ] Keep dependencies updated
- [ ] Review access logs weekly

## Common Vulnerabilities

### CWE-327: Use of Broken/Risky Crypto

- Problem: Weak algorithms (DES, MD5)
- Solution: Use Blowfish, SHA-256, bcrypt

### CWE-276: Incorrect Default Permissions

- Problem: Files world-readable
- Solution: Restrictive umask (0077)

### CWE-434: Unrestricted Upload

- Problem: Accept any file type
- Solution: Whitelist extensions, validate content

### CWE-440: Expected Behavior Violation

- Problem: Error handling reveals information
- Solution: Generic error messages to users

## References

- Bruce Schneier: Blowfish Algorithm
- OWASP: Top 10 Web Application Security Risks
- CWE: Common Weakness Enumeration
- Source: Silkroad Developing Wiki vSRO 1.88
