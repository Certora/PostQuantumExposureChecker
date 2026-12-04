# Coverage checklist

Section 5.2 of the assessment.

### 5.2 Coverage checklist

Each area below must be covered, whether or not the sweep returned anything.

EVM contracts
- ecrecover (0x01), OpenZeppelin ECDSA, EIP-712, EIP-2612 and Permit2, ERC-1271, meta-transactions, signed orders, signed oracle reports, claim signatures
- BN254 precompiles 0x06 to 0x08: Groth16 and PLONK verifiers, BLS over BN254
- BLS12-381 precompiles (EIP-2537) and KZG point evaluation (0x0a)
- modexp precompile (0x05): on-chain RSA verification, for example DNSSEC oracles and RSA signature libraries
- P256VERIFY (0x100, RIP-7212 and EIP-7951): passkey and WebAuthn wallets
- smart accounts (ERC-4337, ERC-7579 validator modules, EIP-7702 delegation): which module verifies what, and whether it can be replaced
- upgradeability, timelocks, pause and guardian roles

Solana programs
- Ed25519, Secp256k1 and Secp256r1 program instructions; ed25519-dalek
- program upgrade authorities and multisig signer types
- alt_bn128 syscalls and Groth16 verification

Move (Sui, Aptos)
- ed25519, ecdsa_k1, ecdsa_r1, bls12381, groth16, ecvrf, zklogin, passkey authentication
- Sui validator keys are BLS12-381; zkLogin verifies Groth16 proofs over BN254

Bitcoin
- address types in use, address reuse, MuSig2 and FROST, script paths

Bridges, oracles and cross-chain messaging
- curves used by guardian, validator or DVN sets; thresholds; rotation procedure
- light clients verifying another chain's BLS or Ed25519 signatures

Zero-knowledge systems
- proof system and curve of each on-chain verifier
- trusted setup, KZG commitments, Pedersen commitments in circuits (Baby Jubjub, Jubjub, Pasta)
- signature verification inside circuits
- hash functions used inside circuits, as a watch item

Off-chain services and key management
- signing services, keepers, relayers and bots
- MPC and TSS custody (GG18, GG20, CGGMP, DKLs, FROST); all produce elliptic-curve signatures, and none can be migrated by swapping the curve (6.3, item 14)
- HSM and KMS key specifications (ECC_SECG_P256K1, ECC_NIST_P256, ED25519)
- TEE attestation: Intel SGX DCAP and TDX quotes are signed with ECDSA P-256, AMD SEV-SNP reports with P-384
- validator and node keys: Ethereum BLS signing keys and withdrawal credentials; Solana identity, vote and withdraw authority keys; Sui protocol, network and account keys; Cosmos consensus keys; storage and rotation procedure for each
- VRFs (ECVRF over Ed25519 or secp256k1); a break allows outputs to be predicted or biased
- key provenance: derived from a seed through BIP-32, BIP-39 or SLIP-10, generated directly, or produced by MPC or DKG. This determines which migration paths exist (6.3, item 4)

Conventional infrastructure
- Web PKI and internal CAs: key types, chain structure, root algorithms, certificate lifetimes; mTLS in service meshes; Kubernetes and etcd certificates
- TLS on every hop, including internal APIs, databases, message brokers and CDN-to-origin. CDNs commonly offer hybrid key exchange to clients while the origin connection remains classical
- VPNs: WireGuard is fixed to Curve25519 and its post-quantum option is a pre-shared key; IPsec and IKEv2 groups, with hybrid support through additional key exchanges (RFC 9370)
- SSH host keys, user keys and SSH certificate authorities. OpenSSH has defaulted to hybrid key exchange since 9.0 (sntrup761x25519) and to mlkem768x25519 since 10.0, so look for older versions and for KexAlgorithms overrides that disable it. OpenSSH does not yet support post-quantum signatures; host and user keys remain classical
- code, package and container signing: Sigstore and cosign (ECDSA P-256 by default), Authenticode, Apple and Android signing, package repository keys, update frameworks
- firmware and secure boot: boot ROM keys, TPM endorsement keys, device attestation. These are often impossible to update in the field and are the area NSA emphasizes most
- identity: SAML and OIDC token signing (ES256, EdDSA, RS256 with 2048-bit keys), JWKS endpoints, FIDO2 and passkeys (mostly P-256), smart cards and PIV
- DNSSEC (algorithm 13 is ECDSA P-256, algorithm 15 is Ed25519)
- messaging and email: end-to-end protocols (X3DH alone, as opposed to Signal's PQXDH), S/MIME, OpenPGP keys on Curve25519 or Ed25519
- encryption at rest using public-key wrapping (age with X25519 recipients, envelope encryption under EC keys), especially archives kept for years
- payment HSMs, cloud KMS asymmetric keys, EMV and card infrastructure
- third-party and SaaS dependencies; the advisory specifically mentions supply-chain cryptographic dependencies

Hardware-held keys
- HSMs and cloud KMS: model, firmware version, validated configuration, interface (PKCS #11, KMIP or vendor API) and its version, key types held, wrapping and backup method
- TPMs, secure enclaves and secure elements: endorsement and attestation key types, and what is sealed or bound to them
- hardware wallets and signing devices: model, boot chain, custodian, and the roles each one signs for
- security keys, passkeys and smart cards: credential algorithms, whether attestation is relied on, enrollment procedure

Advanced protocols
- PSI, PIR, OPRFs, PAKEs, anonymous credentials, blind signatures
- MPC frameworks, with their oblivious transfer and preprocessing components
- homomorphic encryption: scheme, library, parameter set, who decrypts, and which proofs accompany inputs and outputs
- any construction designed in-house

Already post-quantum or hybrid (record as a positive finding)
- ML-KEM, ML-DSA, FN-DSA, SLH-DSA, XMSS, LMS, hybrid TLS and SSH key exchange
