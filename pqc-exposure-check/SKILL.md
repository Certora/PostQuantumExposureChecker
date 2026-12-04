---
name: pqc-exposure-check
description: Assess any codebase, infrastructure or product, Web3 or traditional (TLS, PKI, SSH, VPN, code signing, identity, messaging), for exposure to the Dec 2026 NSA post-quantum advisory (elliptic curves, EdDSA, pairings, small RSA, ZK provers) and produce a prioritized migration report.
---

# Post-quantum exposure assessment

Methodology for reviewing a system against NSA Cybersecurity Advisory PP-26-4956 (December 2026). The output is an inventory of public-key cryptography the system depends on, a ranking of what matters, and a migration plan the owning team can execute.

The method applies to any system. Blockchain systems get more detail because signatures there control assets directly and public keys are published by design. In conventional systems, long-term confidentiality and hard-to-replace roots of trust usually dominate instead.

## 1. Principles

1.1 Report exposure, not vulnerability. The findings behind the advisory have not been published. A component that uses a flagged algorithm is *exposed*. Whether it is *broken* cannot be established from public material, and the report must not say so in either direction. Every finding is rated on the consequence if the underlying assumption fails.

1.2 Keep three categories apart throughout: what the published documents state, what researchers infer from them, and the assessor's own judgment. Label each where it could be confused.

1.3 Recommend staged migration. Emergency key rotation, fund movements or switching to PQ-only configurations without testing cause outages and introduce new defects. Containment measures belong in the report only if a break is confirmed (section 8).

1.4 Prioritize by consequence. For blockchain systems, signatures that authorize transfers or state changes come first. For conventional systems, data that must remain confidential for years and roots of trust that cannot be updated in the field come first.

1.5 The background in section 2 is dated 3 December 2026 and will age quickly. Refresh it before every assessment.

## 2. Background

### 2.1 Refresh before use

Before scanning anything, search for developments since the date above:
- follow-up guidance from NSA, CISA or ONCD on PP-26-4956
- publication of the underlying results, or official identification of affected algorithms
- statements from the Cryptography Incident Review Group (CIRG), NIST and UK NCSC
- post-quantum plans of any chain the system runs on (pq.ethereum.org, Solana Foundation, Mysten Labs, Bitcoin development lists)
- any public attack on secp256k1, Ed25519, P-256, BN254, BLS12-381, or on ML-KEM, ML-DSA, FN-DSA or SLH-DSA

If something material has changed, state it at the top of the report. If an algorithm has been publicly broken, follow section 8 instead of the normal report structure.

### 2.2 What the documents say

On 2 December 2026 NSA advised owners, operators and vendors of National Security Systems to "immediately accelerate" the transition to post-quantum cryptography. The stated reason is undisclosed results that frontier AI companies reported to the US government, in addition to the existing quantum threat. A joint ONCD, NSA and CISA statement the same day says these advances "do not present an immediate and widespread threat". Neither document names a company, an algorithm or a result.

The advisory's inventory step asks operators to flag anything not approved under CNSA 1.0 or 2.0, giving as examples DSA, elliptic curves other than P-384 and P-521, EdDSA, deprecated Diffie-Hellman groups and pairing-based cryptography. Taken literally that covers P-256, secp256k1, X25519, Ed25519, BN254 and BLS12-381.

The six actions, in the advisory's order: inventory; TLS 1.3 with post-quantum key establishment where available; post-quantum roots of trust; reissue certificates and re-sign software and firmware; enable post-quantum support in products and remove classical-only defaults; isolate and monitor what cannot be upgraded.

CNSA 2.0 itself is unchanged: ML-KEM-1024, ML-DSA-87, AES-256, SHA-384 or SHA-512, and LMS or XMSS for software and firmware signing. The one substantive change is that hybrid TLS key exchange per RFC 10024 (for example X25519MLKEM768) is now explicitly acceptable, which NSA had previously declined to endorse.

Amazon, Anthropic, Apple, Cloudflare, Google, Microsoft, OpenAI and Oracle issued a joint statement supporting migration to the NIST standards.

### 2.3 Related results that are often conflated

On 30 November Anthropic published a quantum algorithm for certain module-lattice problems, the structure underlying ML-KEM and ML-DSA. CIRG assessed the practical impact on the standards as small, since the attack requires a large quantum computer and an impractical amount of computation. Cloudflare and NCSC reached the same conclusion. This result concerns the replacement algorithms, not elliptic curves, and does not change the recommendation to migrate.

Earlier AI-assisted results include an attack on HAWK, a candidate post-quantum signature that is not a NIST standard, and an improved attack on reduced-round AES. Full AES is unaffected.

Google Quantum AI estimated in March 2026 that a 256-bit elliptic-curve key could be broken with roughly 1,200 logical qubits, or under 500,000 physical qubits, well below earlier estimates.

### 2.4 How the advisory is being read

Filippo Valsorda reads the explicit exclusion of P-256 and EdDSA, together with the absence of RSA from the list, as an indication that 256-bit curves are "likely broken or significantly weaker than we thought", probably classically. He notes that pairing-based schemes mostly operate over groups of about 256-bit order (BLS12-381's is 255 bits), which points the same way. He does not take a position on secp256k1.

Adam Back and others read the list as a restatement of long-standing NSS policy, which has excluded smaller curves since 2015-2016, and see nothing new in it.

Neither reading can be confirmed from public material. This assessment assumes that elliptic-curve and pairing-based schemes at roughly the 256-bit level may need replacing earlier than planned, and treats P-384, P-521 and RSA-3072 or larger as interim choices because NSA guidance does. That rests on the guidance alone. If the undisclosed result scales with group size, larger curves buy real margin. If it is structural, they buy less than their bit length suggests. Interim algorithms are a stopgap on the way to post-quantum or hybrid schemes, not an end state.

### 2.5 Chain roadmaps

| Chain | Status as of 3 Dec 2026 |
|---|---|
| Ethereum | EF target: execution, consensus and data layers quantum resistant by December 2029. User migration through native account abstraction (EIP-8141). Validators moving from BLS to hash-based leanXMSS with SNARK aggregation; EIP-8450 proposes a registry for post-quantum validator keys. |
| Solana | Post-quantum asset protection on mainnet targeted for 31 March 2027, via pre-registered recovery keys (Falcon-512, ML-DSA-44, SLH-DSA-128s) and Ed25519-PoKoS, a zero-knowledge proof of knowledge of the Ed25519 seed. Post-quantum consensus targeted for end of 2027. |
| Sui | Post-quantum signatures on testnet. Post-quantum keys derivable from existing mnemonics. |
| Bitcoin | No agreed timeline. Proposals favor staged wallet migration. |

## 3. Threat model

### 3.1 Key establishment and signatures fail differently

A break in key establishment or public-key encryption (ECDH, X25519, ECIES) exposes data retroactively. Anything recorded today can be decrypted once the attack exists. Exposure lasts as long as the data needs to stay secret.

A break in a signature scheme (ECDSA, Schnorr, EdDSA, BLS) allows forgery from the moment the attack exists. Past signatures and finalized blocks remain valid. The risk is to new authorizations: transfers, upgrades, governance actions, bridge messages, software updates.

Signatures kept as evidence are a separate case. Signed documents, audit logs, attestations and software provenance records lose their evidentiary value once the scheme can be forged, because a forgery can be backdated. Records that must stay verifiable for years should be re-timestamped under a post-quantum scheme, or have their hashes anchored, while the classical scheme is still trusted.

In TLS, breaking key exchange allows recorded sessions to be decrypted later. Breaking certificate signatures allows live impersonation only, and requires a forged signature under a CA or server key. This is why key exchange is migrated first. The advisory nonetheless treats authentication as current work rather than a later phase.

### 3.2 Public key exposure

An attacker who can compute discrete logarithms needs only the public key.

| System | When the public key becomes visible |
|---|---|
| Ethereum EOA | At the first transaction or off-chain signature (permit, login message); recoverable from any signature |
| Bitcoin | P2PK and Taproot outputs at creation; P2PKH and P2WPKH at first spend; immediately for reused addresses |
| Solana | At creation; the address is the Ed25519 public key. Program-derived addresses are off-curve and have no key |
| Sui | At the first transaction; the address is a hash of the scheme flag and public key |
| BIP-32 wallets | Every non-hardened child key, if the parent xpub has been shared with any third party |

A hashed address protects the key only until it is used. The key then appears in the mempool before confirmation, so a sufficiently fast attack could race the transaction.

Contract wallets hold no key themselves, but their owners do. A multisig does not remove the exposure. It multiplies the attacker's work by the threshold, which matters only as long as breaking a single key is expensive. EIP-7702 delegation does not retire a key either: the original ECDSA key keeps full authority over the account and can replace the delegation at any time.

### 3.3 Classical versus quantum

A quantum attack requires hardware that does not yet exist. If the undisclosed result is classical, as Valsorda suspects, it is usable by whoever has it now. Migration planning normally weighs data lifetime plus migration time against the years remaining before a capable quantum computer (Mosca's inequality). A classical result removes the last term: the time remaining is unknown and may be zero. This is the main reason for urgency in the absence of any public break.

### 3.4 Pairings and zero-knowledge proofs

Pairing-based cryptography is on the advisory's list and is pervasive in blockchain systems: Groth16 and KZG-based PLONK verifiers over BN254 or BLS12-381, KZG commitments for EIP-4844 blobs, and BLS signatures in Ethereum consensus, Sui validators and many bridges and oracles.

What fails and what survives:
- Soundness. A structured reference string contains elements such as [τ]G. Computing discrete logarithms in those groups recovers the setup trapdoor, after which any statement can be proven. A single break affects every proof under that setup: rollup state transitions, ZK bridge messages, zkLogin, privacy pool withdrawals. Transparent hash-based systems (FRI-based STARKs verified without a pairing wrapper) are unaffected.
- Zero knowledge. Groth16 is perfectly zero knowledge and PLONK statistically so, which means existing proofs do not reveal their witnesses. As far as the proofs are concerned, privacy systems face counterfeit withdrawals, not retroactive deanonymization. Note encryption and stealth addresses built on elliptic-curve Diffie-Hellman are a separate matter and are exposed retroactively (3.5).
- BN254 has been estimated at around 100 bits of security since the 2016 improvements to the number field sieve (Kim and Barbulescu). The CFRG pairing-friendly curves draft gives the same figure and puts BLS12-381 at about 126 bits. BN254 was due for replacement independently of this advisory.

Many systems marketed as STARK-based wrap the final proof in Groth16 over BN254 for cheap verification on Ethereum. Assess the verifier actually deployed on chain.

### 3.5 Commitments and ECDH-based privacy

Pedersen and similar commitments are perfectly hiding and computationally binding. A discrete logarithm break allows a commitment to be opened to a different value, for example to inflate amounts in confidential transactions. Values already committed stay hidden.

Stealth addresses (ERC-5564), ECIES-encrypted messages, encrypted order flow and EC-wrapped backups are retroactively exposed in the same way as recorded TLS sessions. So is anything encrypted under pairing-based timelock or threshold encryption (drand tlock, encrypted mempools): a break of the pairing group opens every ciphertext ever published, before its release time.

### 3.6 Not affected

Hash functions (SHA-2, SHA-3, Keccak, BLAKE), AES-256, ChaCha20-Poly1305 and information-theoretic constructions such as Shamir secret sharing are not affected by the advisory. Hash-based signatures (SLH-DSA, XMSS, LMS) depend only on hash function security and are the most conservative post-quantum option available.

Symmetric key sizes are not a finding in themselves. Grover's algorithm gives at most a quadratic speedup and parallelizes poorly, and NIST defines its lowest post-quantum security category by the cost of breaking AES-128. Note AES-128 or SHA-256 only where CNSA 2.0 alignment is a requirement. Urgent recommendations to double every symmetric key misread the threat.

Recently designed primitives are outside the advisory but belong on a watch list, since they have had the least cryptanalysis: non-NIST post-quantum signatures, arithmetization-oriented hashes such as Poseidon and Rescue, and custom curves. Protocols built from them are treated in 3.7 and 6.6.

### 3.7 Protocols beyond signatures and key exchange

Systems built on private set intersection, private information retrieval, oblivious PRFs, anonymous credentials, multi-party computation or homomorphic encryption do not appear on any list of flagged algorithms. Assess them by decomposition.

First, take each security property the protocol claims on its own (privacy of each party's input, correctness or soundness, unlinkability) and identify the assumption that property rests on. They often differ. Pedersen commitments hide unconditionally and bind under discrete log; Groth16 is zero knowledge unconditionally and sound under a pairing assumption.

Second, separate properties that protect information from properties that protect integrity. A privacy property is exposed retroactively, as encryption is: a recorded transcript can be attacked later. An integrity property matters only while the protocol is live. This distinction usually decides the rating.

Third, include setup and auxiliary components: base oblivious transfers, OPRF keys, reference strings, validity proofs, and the channel the protocol runs over. A protocol whose core is information-theoretic or symmetric is still exposed if its setup used an elliptic curve or its transcript travels over a classical-only channel.

| Family | Typical foundation | Position |
|---|---|---|
| DH-based PSI, OPRFs (RFC 9497), PAKEs (OPAQUE, SPAKE2, CPace) | Elliptic-curve discrete log | Flagged. Privacy is retroactive: from a recorded exchange, low-entropy inputs can be tested offline |
| OT-based MPC, garbled circuits, OT-based PSI, DKLs threshold ECDSA | Symmetric after setup; base OTs from elliptic-curve Diffie-Hellman | Core not flagged, base OTs flagged. Recorded transcripts expose inputs once the base OTs are broken |
| Additively homomorphic schemes (Paillier, exponential ElGamal) in older PSI, PIR and voting designs | Factoring or discrete log | Flagged, retroactive |
| Anonymous credentials and blind signatures (BBS over BLS12-381, blind RSA) | Pairings or RSA | Flagged for unforgeability. Blinding is usually unconditional, so unlinkability survives |
| Homomorphic encryption (BFV, BGV, CKKS, TFHE); lattice-based PIR and PSI | LWE and Ring-LWE | Not flagged. Open questions are in 6.6 |
| Multi-server PIR, DPF-based protocols, honest-majority secret sharing | Information-theoretic or symmetric, plus non-collusion | Core not flagged. The channels to each party carry the exposure |
| Bulletproofs and inner-product arguments | Discrete log, no trusted setup | Soundness flagged; transparent is not the same as post-quantum |

## 4. Scope

Establish the following, asking the team only for what cannot be determined from the material:
- components in scope: repositories, contracts, services, infrastructure configuration, key management documentation
- system type: blockchain protocol, conventional service or infrastructure, embedded or firmware, or a combination
- chains and virtual machines, if any
- custody and key management: EOAs, multisigs and their signer types, MPC/TSS, HSM or cloud KMS, smart accounts
- hardware holding keys: device models, firmware versions, who can update them
- any privacy-preserving or multi-party protocol in use, including ones designed in-house
- privileged roles (admin, upgrader, guardian, oracle signer, bridge signer) and the value or systems they control
- upgradeability of each contract and who controls it
- for conventional systems: which data must stay confidential and for how long, and which roots of trust everything else depends on

## 5. Inventory

### 5.1 Initial sweep

```
rg -n -i --hidden --max-columns 300 -g '!node_modules' -g '!target' -g '!.git' -g '!dist' -g '!build' \
  -e 'ecrecover|ECDSA\.|SignatureChecker|EIP712|permit\(|isValidSignature|ERC1271|ES256K' \
  -e 'P256VERIFY|secp256r1|\bp256\b|prime256v1|webauthn|passkey' \
  -e 'ed25519|curve25519|x25519|ristretto|sr25519|tweetnacl|\bnacl\b|sealed_?box|crypto_box' \
  -e 'secp256k1|\bk256\b|schnorr|bip340|musig|\bfrost\b' \
  -e 'bn254|bn256|alt_bn128|bls12|blst|\bpairing\b|ecPairing|ecMul|ecAdd|\bkzg\b|point_evaluation' \
  -e 'groth16|\bplonk|snarkjs|circom|gnark|arkworks|ark-bn254|ark-bls12|halo2|\bpasta_|pallas|\bvesta\b|jubjub|babyjub|bandersnatch' \
  -e '\becdh\b|\becies\b|\bES256\b|\bES384\b|\bEdDSA\b|ecdsa-sha2-nistp256|ssh-ed25519' \
  -e 'tss-lib|multi-party-ecdsa|\bgg18\b|\bgg20\b|cggmp|\bdkls|\bmpc\b|threshold.?sig' \
  -e '\becvrf\b|\bvrf\b|stealth.?address|erc-?5564' \
  -e 'ml-kem|mlkem|kyber|ml-dsa|mldsa|dilithium|\bfalcon\b|fn-dsa|slh-dsa|sphincs|\bxmss\b|\blms\b|X25519MLKEM768|liboqs' \
  -e 'wireguard|\bwg0\b|ikev2|strongswan|\bdnssec\b|ECDSAP256SHA256|cosign|sigstore|fulcio|\bage1|openpgp|\bgpg\b|x3dh|pqxdh' \
  -e 'BEGIN EC PRIVATE KEY|BEGIN OPENSSH PRIVATE KEY|BEGIN RSA PRIVATE KEY|ecdsa_p256|RS256|PS256|rsa:?2048|keysize.?2048' \
  -e 'oprf|\bpsi\b|\bpir\b|paillier|opaque|spake2|cpace|\bbbs\b|bulletproof|openfhe|tfhe|lattigo|\bbfv\b|\bbgv\b|\bckks\b|libote|garbl|oblivious' \
  -e 'pkcs11|cryptoki|\btpm2?\b|yubi|secure.?enclave|strongbox|\bdcap\b|attestation_?(doc|cert|key)'
```

The sweep produces leads, not findings. Confirm each hit by reading the surrounding code. Much of the relevant cryptography arrives through dependencies (ethers, viem, @noble/curves, web3.py, go-ethereum, solana-sdk, anchor, OpenSSL, rustls), so review manifests and lockfiles as well.

### 5.2 Coverage checklist

Each area below must be covered, whether or not the sweep returned anything.

EVM contracts
- ecrecover (0x01), OpenZeppelin ECDSA, EIP-712, EIP-2612 and Permit2, ERC-1271, meta-transactions, signed orders, signed oracle reports, claim signatures
- BN254 precompiles 0x06 to 0x08: Groth16 and PLONK verifiers, BLS over BN254
- BLS12-381 precompiles (EIP-2537) and KZG point evaluation (0x0a)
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

## 6. Analysis

### 6.1 Classification

| Attribute | Values |
|---|---|
| Advisory status | Flagged: any curve other than P-384 or P-521 (including secp256k1), EdDSA, pairing-based schemes, DSA, deprecated DH groups, RSA below 3072 bits. Interim: P-384, P-521, RSA-3072 and above. Post-quantum. |
| Signal | Strong: P-256, Ed25519, X25519, BN254, BLS12-381; named in the advisory or excluded in a way researchers read as deliberate. Literal: secp256k1 and other curves of similar size (Pasta, Jubjub, Baby Jubjub, Bandersnatch); covered by the wording but not discussed. Weak: RSA-2048; not approved for NSS but not singled out, and only marginal AI-assisted factoring improvements are public. |
| Origin | Inherited: the dependency comes from the platform or account model (an EOA's own key verified through ecrecover, the chain's consensus signatures), and breaking it gives an attacker nothing through this component that they would not already have. Added: the component brings its own dependency (its own signer set, verifier, trusted setup, key or encrypted data). |
| Function | Asset authorization; privileged action; proof verification; attestation; key establishment or encryption; randomness |
| Key exposure | Published; revealed on use; private |
| Lifetime | Single use; long-lived (permits, approvals, admin keys, certificates, firmware roots, archived ciphertexts) |
| Remediation path | Configuration; library upgrade; contract upgrade; immutable; requires a chain upgrade; requires hardware replacement |
| Impact | Estimated value or systems affected |

### 6.2 Rating

Two kinds of finding come out of this assessment and they are rated differently. Mixing them is the usual cause of inflated reports.

Defects are wrong whether or not any algorithm is ever broken: a hybrid check that accepts either signature, a stateful key that can be restored from backup, a decapsulation that skips re-encryption, a registration mechanism with the race in 6.3 item 4. Rate them on the firm's normal severity scale, by impact and likelihood, as in any audit.

Exposure is correct code that depends on a flagged algorithm. No public attack exists against it, which is not the same as saying it cannot be exploited today: if the undisclosed result is classical, whoever holds it could use it. Its rating expresses migration priority, and while no break is public it is capped at High. Critical is reserved for defects that are exploitable with public knowledge and for exposure after a confirmed break (section 8).

Rating exposure:

1. Inherited exposure is Informational, whatever the value at stake. Report it once for the system, not per call site, and name who owns the fix (the chain, the wallet, the platform).
2. Added exposure is rated on what an attacker gains if the assumption fails and on how long remediation would take:

| Impact if the assumption fails | Fix within the team's control, days to weeks | Needs an upgrade, governance or a vendor, months | Immutable, hardware, or no path |
|---|---|---|---|
| Privileged or system-wide: admin or upgrade key, bridge or oracle signer set, verifier securing a rollup or bridge, CA or firmware root | Medium | High | High |
| Bounded: individual users, a single market, a capped amount | Low | Medium | Medium |
| Minor or short-lived | Low | Low | Low |

3. Lower the result one step where a working migration path is already in place (hybrid enabled, a replaceable validator, a committed post-quantum key), or where the algorithm is interim or the signal is weak. Confidentiality findings use the same table; data that loses its value within about a year is Minor.
4. Signal strength (strong or literal) orders findings within a rating. It does not change the rating.

Before finalizing a rating, test it:
- State in one sentence what an attacker gains through this component that they could not get otherwise. If there is no such sentence, the finding is Informational.
- If every contract or service using the same primitive would receive the same rating, the exposure is inherited.
- A High should change what the team does this quarter. If it would not, it is not a High.

### 6.3 Design review

Record the result for each item that applies.

1. Hybrid verification. A hybrid signature check must require both signatures. Accepting either reduces security to the weaker scheme. Look for logical OR, fallback branches and optional fields. For hybrid key establishment the corresponding requirement is a proper combiner: both shared secrets, bound to the transcript or ciphertexts, through a KDF (the RFC 10024 construction for TLS, or X-Wing). Concatenation without binding, XOR, or use of a single secret are defects.
2. Downgrade. Where several schemes or parameter sets are supported, the permitted one must be bound to the account, key identifier or certificate. There must be no path back to ECDSA or to a weaker parameter set that an attacker can select.
3. Domain separation. The signed payload must identify the scheme, so that a signature valid under one scheme cannot be presented under another.
4. Key registration. A transaction that registers a post-quantum key and is authenticated only by the existing elliptic-curve key offers no protection once that key can be forged, because the attacker registers first. Rotation of a privileged key is the same problem. Acceptable designs commit to the post-quantum key, or its hash, while the classical key is still trustworthy; place key changes behind a timelock; or prove knowledge of the seed behind the key, the approach taken by Ed25519-PoKoS. A seed proof works because the private scalar is derived from the seed through a hash, which a discrete logarithm break does not invert. The proof system must itself be post-quantum; a pairing-based SNARK here defeats the purpose. Every standard Ed25519 key qualifies, since RFC 8032 derives the scalar from a 32-byte seed with SHA-512. Threshold keys (FROST, MPC) and raw-scalar schemes such as BIP32-Ed25519 do not. A secp256k1 key qualifies only if it was derived through BIP-32 or BIP-39; a raw key has nothing behind it. Custody built on MPC therefore needs a committed post-quantum key or an operational rotation plan now.
5. Stateful hash-based signatures. With XMSS, LMS or leanXMSS, signing twice with the same one-time index allows forgeries. Review state persistence, backups, HSM cloning, active-active failover and crash recovery. Two instances must never hold the same stateful key.
6. Outstanding authorizations at migration. When an account or signer moves to a new scheme, signatures already issued under the old key (permits, orders, allowlists, session grants) stay valid wherever the verifier still accepts that key. The migration must invalidate them, by nonce or domain change. Short expiries are not a defense against a broken scheme, since a forger signs fresh authorizations; they only limit what remains outstanding after the old key is retired.
7. ZK verifiers. Record the curve and setup of every verifier, whether it can be replaced through a registry or upgrade, and whether a hash-based verification path exists.
8. Source of post-quantum code. It should come from a reviewed library: BoringSSL, AWS-LC, OpenSSL 3.5 or later, Go's crypto/mlkem, or the chain's native implementation. liboqs is suitable for evaluation. In-house implementations are a finding and go through 6.4. Falcon deserves particular care: signing relies on floating-point Gaussian sampling and is hard to protect against side channels, and the FN-DSA draft requires signing to match known-answer tests exactly, forbids fused multiply-add and permits randomized signing only. Verification uses no floating point, which is why verifying Falcon on chain is reasonable while signing with a homemade implementation is not.
9. Size and cost. Post-quantum signatures and keys are large (appendix A). An ML-DSA-44 signature costs about 39,000 gas in calldata at 16 gas per byte before any verification, and is nearly twice the 1,232-byte transaction size Solana has historically allowed. Check calldata and gas, transaction size limits, and any reliance on precompiles the target chain does not yet provide.
10. Compatibility. Servers that accept only post-quantum key exchange reject older clients, OpenSSL 3.0 for example, and a ClientHello carrying an ML-KEM share no longer fits in a single 1,500-byte packet, which some middleboxes and load balancers mishandle. Deploy hybrid first, measure client support, then restrict.
11. Agility. Algorithms should be replaceable in one place rather than hard-coded across contracts and services. The replacement mechanism is itself a control point: whoever can change the verifier or signature scheme controls the system.
12. Scheme selection for high-value keys. Keys that sign rarely but control a great deal (treasury, admin, upgrade, guardian) are best served by hash-based signatures, which carry the fewest assumptions and are what Ethereum has chosen for validators. Lattice schemes are smaller and faster and suit frequent user signing. CIRG recommends hybrids built on different mathematical foundations, such as lattice with hash-based, or classical with post-quantum. Hash-based signers on exposed hardware have their own fault-injection problem (item 27).
13. Delegated and abstracted accounts. An EIP-7702 delegation leaves the original ECDSA key in full control. An ERC-4337 account with a post-quantum validator is only as strong as its other paths: recovery guardians, upgrade admins, session keys and fallback validators are usually still ECDSA. Trace every path that can move assets or replace the validator, not only the primary one.
14. Threshold custody. There is no standardized threshold scheme for ML-DSA or SLH-DSA. Published protocols are recent research; Quorus (USENIX Security 2026), for example, assumes an honest majority. A custody design built on t-of-n signing will need a different structure after migration, such as an on-chain multisig over independent post-quantum keys. Ask the custody provider which route they intend to take.

### 6.4 Implementation review

This section applies where the system implements, wraps or configures post-quantum primitives itself instead of consuming them through a mainstream TLS or SSH stack. Known-answer tests do not catch any of the following.

Key material and formats

15. Seed-only private keys. Store and exchange ML-KEM private keys as the 64-byte seed (d, z) and ML-DSA private keys as the 32-byte seed. The expanded forms are caches, to be regenerated from the seed and erased with the same care. FIPS 203 does not define what happens when out-of-range coefficients appear in the secret parts of an expanded ML-KEM key, and an inconsistent expanded ML-DSA key can leak key information through its signatures. Reject expanded keys imported from outside the trust boundary. IETF work is moving toward seed-only formats (draft-rosomakho-lamps-mldsa-mlkem-seed-only). FN-DSA is the exception: the draft standard does not use seeds as private keys and forbids exporting the key generation seed.
16. ML-KEM input checks. The encapsulator must run the FIPS 203 encapsulation key check (section 7.2) on any key it did not generate. The decapsulator must run the ciphertext type check on every ciphertext, and the decapsulation key type and hash checks on its own key. FIPS 203 allows these checks to be assured elsewhere, so libraries differ on which they perform. Establish who does each one.
17. Re-encryption in decapsulation. ML-KEM decapsulation re-encrypts and compares before returning, and returns a pseudorandom value on mismatch (implicit rejection). An optimization that skips or short-circuits the re-encryption, or that returns a distinguishable error, turns decapsulation into a key-recovery oracle.

Binding and protocol composition

18. KEM binding. ML-KEM is not MAL-BIND-K-CT or MAL-BIND-K-PK: a party who controls the private key can construct keys for which the shared secret is not bound to the ciphertext or the public key (Schmieg, ePrint 2024/523). Ordinary key exchange is unaffected. The known attacks need a malformed expanded private key, and NIST has stated that a seed-only decapsulation key restores both properties, a second reason for item 15. Where expanded keys are in use and the shared secret serves for authentication or key confirmation against a possibly malicious peer (group messaging, escrow), bind the ciphertext and the encapsulation key into the KDF or transcript. TLS does this through the handshake transcript. X-Wing binds the X25519 share and public key and relies on ML-KEM for its own ciphertext, which is sound for honestly generated keys. Bespoke combiners often bind nothing.
19. KEM in place of Diffie-Hellman. ML-KEM has no static-static mode and provides no authentication. Designs that port a DH protocol mechanically (implicit authentication, ratchets, non-interactive key agreement) need redesign, not substitution. For public-key encryption use HPKE, not an ad hoc KEM-DEM.
20. Hybrid signature separability. Prefer strongly non-separable constructions, where removing one component makes the remaining signature fail verification, over weakly non-separable ones that depend on a policy artifact the verifier may ignore (RFC 9955). The signed representative should bind a fixed prefix and an algorithm label, as in the LAMPS composite design, so that component signatures cannot be lifted out and verified alone. Component keys must be freshly generated and never used standalone or in another combination.
21. Strong unforgeability. ML-DSA on its own is strongly unforgeable. Composites with a classical component are not: ECDSA is malleable outright, and the LAMPS draft notes that none of its combinations is SUF-CMA against a quantum adversary. Logic keyed on signature bytes (replay protection, deduplication, nullifiers, transaction or order identifiers) must key on the message or a message-derived identifier instead.
22. Key binding and exclusive ownership. ML-DSA binds the public key into the signed representative through tr = H(pk). Falcon as submitted to NIST does not, and Cremers et al. (IEEE S&P 2021) showed it falls short of the beyond-unforgeability properties (exclusive ownership, message-bound signatures, non-resignability) for that reason. The FN-DSA draft adds the BUFF transform, but pre-standard Falcon code, including the variants proposed for on-chain use, may predate it. Establish which version is deployed. Where a protocol identifies a signer from a signature, put the public key or address in the signed payload regardless.
23. Proof of possession. A registry of post-quantum signature keys must require a signature under the key being registered, so that nobody can register another party's public key as their own. A KEM key cannot sign; possession is shown by decapsulating a challenge.
24. Pre-hash and context. Pure ML-DSA and HashML-DSA produce different signatures over the same message, so the verifier must know which was used, and a hash identifier carried through an untrusted channel invites algorithm confusion. Fix the variant per protocol. Use a fixed, protocol-specific context string (up to 255 bytes) on both sides. Where signing happens in an HSM or remote signer, prefer the external-mu interface: the caller computes mu with a validated SHAKE256 implementation, and the signer always generates its own randomness.

Side channels and fault injection

25. Signing mode. Hedged signing is the FIPS 204 default. Deterministic ML-DSA is exposed to differential fault attacks, including a single-fault key recovery through challenge sampling (Shin et al., ePrint 2026/1344, preprint). Check that the randomness input cannot silently be all zeros, since hedged signing with a zero rnd is deterministic signing.
26. Fault countermeasures for ML-DSA. For signers in physically accessible environments (hardware wallets, HSMs at colocation sites, embedded firmware signers), sign-then-verify alone does not stop skipped rejection checks, and checks on rejection sampling alone do not stop every skip either. Meng (ePrint 2026/2567, preprint) recovers the full s1 against an implementation protected only by the latter. Both are needed. If a rejection loop has an iteration cap, it must be at least 814, and reaching it must return an error and destroy the candidate.
27. Faults in hash-based signatures. A single fault during SLH-DSA signing can make a one-time key inside the hypertree sign two different values, which leads to forgery (Castelnovi, Martinelli and Prest, PQCrypto 2018). Genêt (TCHES 2023) showed that the faulty signature cannot be detected by running verification, and that caching intermediate one-time signatures does little against an active attacker. Verify-before-release is therefore not a countermeasure. Signers on exposed hardware need redundant computation, for example signing twice with the same randomizer and comparing.
28. Secret-dependent division. KyberSlash showed that division by the public modulus on secret data leaks through timing, and whether the compiler removes the division depends on target, compiler and flags (gcc -O3 does on x86-64, -Os does not; on RISC-V neither does). Inspect generated machine code for every shipped target, check soft-division library calls on targets without hardware division, and do not assume multiplication is constant time on every CPU.
29. Randomness under cloning. Key generation, encapsulation and hedged signing all need fresh randomness; recovered encapsulation randomness exposes the shared secret and recovered key generation randomness exposes the key. Review VM snapshot restore, container image cloning and validator failover, each of which can duplicate RNG state across instances.

On-chain verification

30. Draft precompiles. EIP-8051 (ML-DSA) and EIP-8052 (Falcon) are drafts. EIP-8052 defines a Keccak-based hash-to-point mode alongside the NIST SHAKE256 mode. The Keccak mode is explicitly non-standard, so signatures from standard Falcon libraries will not verify under it and the off-chain signer must use the same variant. At the time of writing the draft lacks test vectors and its encoding is internally inconsistent. Contracts built against it should pin the exact specification revision and carry their own test vectors.
31. Verification cost. Malformed inputs to the proposed precompiles consume all gas supplied, and post-quantum verification in Solidity is expensive in any case. Where verification runs in ERC-4337 validation or another metered pre-execution step, check that a bundler or relayer cannot be made to pay for failed verifications, and that gas limits on validation cannot be used to censor post-quantum accounts.

### 6.5 Hardware-held keys

32. Capability at three levels. For each device class holding keys (HSM, cloud KMS, TPM, secure element, hardware wallet, security key, smart card), record separately the algorithms the hardware and firmware can execute, the algorithms the interface exposes, and the algorithms the certification covers. They diverge. PKCS #11 gained ML-KEM, ML-DSA and SLH-DSA mechanisms in v3.2 and the TPM 2.0 library specification in v1.85 (March 2026), so middleware or a module built to an earlier version cannot address a post-quantum key even when the silicon could compute one. A FIPS 140-3 certificate covers a specific firmware version and algorithm list; a firmware update that adds an algorithm can take the module outside its validated configuration until it is revalidated.
33. Update root. Establish what verifies the device's own firmware and whether that verifier can be changed. Where an immutable boot stage checks updates with ECDSA or EdDSA alone, a forged signature under the vendor key is a forged firmware image, and no later firmware can repair that. The device has an end of life set by the curve. Trezor Safe 7 requires both an Ed25519 and an SLH-DSA-128 signature on firmware; earlier Trezor models and current Ledger devices verify with classical signatures only. A classical-only boot chain is the remediation path "hardware replacement" in 6.1.
34. Non-exportable keys. A key generated inside an HSM, enclave or secure element cannot be migrated, only replaced, and every identity bound to it has to be re-established: certificates reissued, signer sets and multisig owners rotated, device credentials re-enrolled, validator keys re-registered. Each of these is a key registration in the sense of 6.3 item 4. Hardware wallets are a partial exception, since a new key can be derived from the existing seed once the firmware has the algorithm. BIP-32 public derivation depends on elliptic-curve structure and has no accepted post-quantum equivalent, so derivation becomes hardened-only and watch-only workflows built on an xpub need redesign.
35. Wrapped keys and backups. Key blobs exported under an RSA or elliptic-curve wrapping key (HSM backups, cloud KMS import tokens, ceremony transport, escrowed shares) are harvestable ciphertexts whose plaintext is the key hierarchy. Find where wrapped blobs have been stored or sent, prefer symmetric wrapping under AES-256, and treat any long-lived key that has left its boundary under an asymmetric wrap as having the confidentiality of that wrap.
36. Attestation. The claim that a key lives in hardware is itself a signature. TPM endorsement and attestation keys, FIDO attestation certificates, mobile key attestation and TEE quotes are RSA or elliptic-curve today and chain to classical vendor roots. If that chain can be forged, software can pass as hardware, and every decision that admits a key because it is hardware-bound is bypassed without touching a device: custody policy, enterprise passkey attestation, admission of validator or MPC nodes, release of secrets to a confidential-computing workload. Record each attestation root and the decisions that depend on it. TPM 2.0 v1.85 defines ML-DSA attestation keys and ML-KEM endorsement keys; most deployed TPMs predate it.
37. Constrained signing. Post-quantum signing has to fit the device. Reference ML-DSA implementations need roughly 50 to 100 KiB of RAM on a Cortex-M4, against 50 to 64 KB of user RAM on the secure elements in current hardware wallets; memory-optimized variants exist and are slower. SLH-DSA-128s signing has been measured at about 53 seconds on a Blockstream Jade Plus. Implementations squeezed to fit are the least likely to carry the countermeasures in items 25 to 27. Secure elements have glitch and tamper protection that general-purpose microcontrollers lack, so moving signing from the element to the MCU to gain memory changes the physical threat model. Establish where the secret resides during signing.
38. State and display. A stateful hash-based scheme on a hardware signer needs a counter that survives power loss and cannot be rolled back by reflashing or by restoring a backup. Restoring one seed onto two devices duplicates the state by construction and has to be excluded by design (item 5). Separately, check that the device can still parse and display what it signs: larger keys and signatures press against transport limits (APDU chunking, CTAP HID message size), and a device that falls back to blind signing has lost its purpose.
39. Passkeys and security keys. WebAuthn credentials are per-site key pairs, almost all ES256, held in authenticators whose firmware often cannot be updated in the field. Migration is re-registration at every relying party and depends on components the system owner does not control: algorithm negotiation, the PIN/UV protocol (ECDH today), attestation chains and the metadata service. Yubico has said that post-quantum signing does not fit on its current keys and needs new hardware. Where passkeys authorize value directly, as smart-account signers through P256VERIFY, the on-chain verifier is a second fixed dependency on P-256.

### 6.6 Advanced and bespoke protocols

40. Decomposition. Apply 3.7 to each protocol and record, per security property, the assumption, whether exposure is retroactive, and the setup it depends on. A finding reads "input privacy of party B rests on ECDH over P-256 and is retroactive", not "uses PSI".
41. Base oblivious transfers. OT extension makes the bulk of MPC, garbled circuits and OT-based PSI symmetric, but the hundred or so base OTs it starts from are almost always elliptic-curve Diffie-Hellman (Naor-Pinkas, Chou-Orlandi). Breaking them from a recorded transcript unravels the extension and with it the parties' inputs. DKLs-style threshold ECDSA has the same dependency. Check which base OT the library uses and whether it offers one built on a post-quantum KEM (Masny and Rindal, CCS 2019). The change is usually local to the setup phase.
42. OPRFs, DH-PSI and PAKEs. Every RFC 9497 ciphersuite is an elliptic curve. A recorded exchange plus a discrete-log break yields the blinding or server key, after which low-entropy inputs (phone numbers, email addresses, passwords) are tested offline. FHE-based PSI inherits this where it uses an OPRF as preprocessing, as the labeled PSI of Chen et al. (CCS 2018) and Microsoft's APSI do. No post-quantum OPRF is standardized; the lattice and isogeny candidates are research.
43. Homomorphic encryption. "Lattice-based" settles less than it appears to.
    - Parameters. FHE uses far larger modulus-to-noise ratios than ML-KEM, often with sparse or ternary secrets, so its security estimate belongs to a specific parameter set and a specific version of the lattice estimator. Record the claimed level, the estimator version and date, and re-run it. New results on structured lattices (2.3) have to be read against FHE parameters separately from ML-KEM's.
    - Decryption oracle. No FHE scheme is CCA secure. Security against an adversary who sees decryptions of honestly derived ciphertexts (IND-CPA-D; Li and Micciancio, Eurocrypt 2021) fails for CKKS without added noise and, where the decryption failure probability is not negligible, for exact schemes as well: Cheon et al. (CCS 2024) recover keys from BFV in OpenFHE and, in simulation, from default TFHE-rs parameters, and extend the attack to threshold variants. Any design that returns or publishes decrypted results, which includes every threshold-decryption deployment, needs failure probabilities chosen for that model.
    - Circular security. Bootstrapping keys encrypt the secret key under itself, an assumption beyond LWE. It is standard and unbroken, and belongs in the report's list of assumptions.
    - Integrity perimeter. Ciphertexts are malleable by design, so well-formed inputs and correct evaluation depend on separate proofs, and those are frequently classical. The validity proofs for TFHE ciphertexts published by Zama are pairing-based (Bernard et al., ePrint 2026/033), and threshold-decryption committees authenticate with ordinary signatures and may run in enclaves with classical attestation. A system can therefore have a post-quantum confidentiality core inside a classical integrity perimeter. Under 3.7 the core governs recorded ciphertexts; the perimeter governs forged inputs and forged decryption results while the system is live.
44. Private information retrieval. Identify the type. Single-server schemes from LWE (SimplePIR, Spiral, FrodoPIR, YPIR) fall under item 43. Older single-server schemes on Paillier or ElGamal are flagged and retroactive. Multi-server and DPF-based schemes are information-theoretic or symmetric and assume the servers do not collude; an observer who records the client's channels to all servers reconstructs the query once those channels' key exchange is broken, so the non-collusion assumption quietly extends to the network. Those channels need hybrid key exchange first.
45. Paillier in threshold ECDSA. GG18, GG20 and CGGMP carry a factoring assumption alongside the curve, commonly with 2048-bit Paillier moduli, which sit below the advisory's RSA threshold. This does not change the rating of a protocol that already outputs ECDSA signatures. It matters when the proposal is to keep the protocol and move to a larger curve.
46. Proof systems proposed as the replacement. Transparent does not mean post-quantum: Bulletproofs and inner-product arguments (Halo2 with IPA) have no trusted setup and are sound only under discrete log. For FRI-based systems, check which soundness analysis the parameters rely on. In November 2025 the up-to-capacity proximity-gap conjectures behind the more aggressive parameter choices were disproved (Crites and Stewart, ePrint 2025/2046), while results up to the Johnson radius are proven (Ben-Sasson et al., ePrint 2025/2055). A hash-based verifier recommended as a migration target should state its security level under proven bounds, with its rate, query count and field size.
47. In-house constructions. For a design with no published analysis the assessment cannot certify security, and the report should say so. It can list the assumptions as in 3.7, confirm that each one is a named and studied problem, and flag whatever is new: a new group, a new hash, a new hardness assumption, or standard parts composed without a proof. The novelty is the finding. Recently designed primitives have had the least cryptanalysis, and the first AI-assisted break of a post-quantum candidate was of one (HAWK, 2.3).

## 7. Recommendations

Group recommendations by horizon. Typical content follows; include only what applies.

Immediate (days)
- fix defects on the normal audit timeline; assign an owner to each High exposure item
- enable hybrid key exchange on every TLS endpoint under the team's control. X25519MLKEM768 is the widely deployed option and preserves confidentiality as long as ML-KEM holds; SecP384r1MLKEM1024 where CNSA 2.0 alignment is required. Do not move to post-quantum only configurations yet
- enable hybrid key exchange for SSH; add pre-shared keys to WireGuard tunnels carrying sensitive traffic
- put upgrades and key changes behind a timelock, with monitoring and a veto or pause path that does not depend on the same curve. A higher multisig threshold multiplies the attacker's cost per key and is worth having while a break is expensive; it stops helping once keys on that curve become cheap to break, since every signer falls to the same attack
- reduce avoidable key exposure: no address reuse on UTXO chains, no sharing of xpubs. On account-based chains an active EOA cannot hide its key, so the remedy is moving control behind a replaceable validator
- request written post-quantum plans from custody, MPC, HSM, oracle, bridge, RPC, CDN, CA and wallet SDK vendors. For hardware, ask three things: which algorithms the firmware can run, what verifies firmware updates, and what the validated configuration covers
- put the channels of any PSI, PIR or MPC protocol on hybrid key exchange

Near term (weeks to a quarter)
- move privileged control to smart accounts or modules whose signature validator can be replaced
- add hybrid signature verification (both signatures required) on the highest-value paths where cost allows
- commit post-quantum keys, or their hashes, for privileged roles
- design account and signer migration so that authorizations signed under the old key are invalidated
- make ZK verifiers replaceable and evaluate hash-based verification
- establish a post-quantum capable internal CA and plan certificate reissuance
- move software and firmware signing to LMS, XMSS or ML-DSA where the release pipeline is under the team's control
- re-encrypt or re-wrap long-lived archives and exported key blobs under a hybrid, post-quantum or symmetric scheme
- plan re-enrollment for non-exportable keys and budget replacement of devices with a classical-only boot chain
- replace elliptic-curve base OTs in MPC and PSI libraries with a post-quantum construction; re-run FHE parameter estimates and review decryption failure probabilities
- as an interim step where post-quantum options are not yet available, replace RSA below 3072 bits and P-256 roots with RSA-3072 or P-384
- choose the highest post-quantum security level the application can afford for long-lived secrets (ML-KEM-1024, ML-DSA-87), as CIRG and NSA recommend

Dependent on others
- Ethereum: native account abstraction (EIP-8141) for user accounts; validator migration to leanXMSS (EIP-8450)
- Solana: register recovery keys once the native program is live (target 31 March 2027)
- Sui: adopt post-quantum signatures when they reach mainnet
- Bitcoin: follow the wallet migration proposals
- hardware: replace devices whose roots of trust cannot be updated
- Web PKI: adopt post-quantum certificates as browsers and CAs support them

End the plan with algorithm agility: whatever is deployed now should be replaceable again without a redesign. Further AI-assisted results should be expected.

## 8. Confirmed break

If an algorithm in use has been publicly broken, the report leads with containment:
1. pause or rate-limit what can be paused, starting with bridges, privileged functions and verifiers that rely on the broken assumption
2. freeze key changes authenticated only by the broken scheme, since they are now attacker-controlled
3. transfer privileged control to signers on an unaffected scheme: committed post-quantum keys where they exist, or P-384, P-521 or RSA-3072 as a stopgap if the break is limited to smaller curves
4. monitor for signatures from exposed keys that their owners did not produce, and for proofs that verify but should not
5. coordinate with the relevant chain foundation and SEAL 911 before any public statement that could start a race

## 9. Report structure

The audience is technically literate but not specialist. Keep it short and specific.

1. Summary: whether the system is exposed, the most significant risk, and the first action. Three sentences at most.
2. Context: up to four points on the advisory, distinguishing stated fact from inference, with the date the background was checked.
3. Findings, defects and exposure in separate tables: # | location (file:line) | algorithm | origin | advisory status | signal | function | key exposure | remediation path | rating
4. Principal risks: for each defect and each High exposure finding, the one-sentence statement of what an attacker gains through this component, and what they could do with it.
5. Design and implementation review: outcome of each applicable item in 6.3 to 6.6.
6. Plan: immediate, near term and dependent items, each with an owner.
7. External dependencies: chain upgrades, vendors and libraries, with links.
8. Coverage: what was reviewed and what was not.

Where nothing exposed is found, say so directly and list what was reviewed.

## Appendix A. Post-quantum parameter sizes (bytes)

| Scheme | Type | Public key | Signature or ciphertext |
|---|---|---|---|
| ML-KEM-768 | KEM | 1,184 | 1,088 |
| ML-KEM-1024 | KEM | 1,568 | 1,568 |
| ML-DSA-44 | Signature | 1,312 | 2,420 |
| ML-DSA-65 | Signature | 1,952 | 3,309 |
| ML-DSA-87 | Signature | 2,592 | 4,627 |
| FN-DSA-512 (Falcon) | Signature | 897 | about 666, variable |
| SLH-DSA-128s | Signature | 32 | 7,856 |
| SLH-DSA-128f | Signature | 32 | 17,088 |
| Ed25519 / secp256k1, for reference | Signature | 32 / 33 compressed | 64 / 64 to 65 |

Figures follow the FIPS 203, 204 and 205 parameter sets and the Falcon round 3 specification.

## Appendix B. References

- NSA, "NSA Advises Immediate Transition to Post-Quantum Cryptography to Protect National Security Systems", 2 December 2026
- NSA, Cybersecurity Advisory PP-26-4956, "Immediate Actions to Push Toward Post-Quantum", December 2026
- ONCD, NSA and CISA, joint statement on recent advances in cryptographic and cybersecurity capabilities, 2 December 2026
- NSA, CNSA 2.0 FAQ
- F. Valsorda, "What to make of the NSA advisory", words.filippo.io, December 2026
- Cloudflare, "Post-quantum cryptography is still safe", December 2026
- Cryptography Incident Review Group, initial assessment, cirg.org
- UK NCSC, statements of 1 and 2 December 2026
- Ethereum Foundation, pq.ethereum.org; Protocol cluster priorities, September 2026
- Solana Foundation, post-quantum roadmap, December 2026
- Coinbase, "AI and cryptography: what we know and how we protect client assets", November 2026
- T. Kim and R. Barbulescu, "Extended Tower Number Field Sieve: A New Complexity for the Medium Prime Case", CRYPTO 2016
- S. Schmieg, "Unbindable Kemmy Schmidt: ML-KEM is neither MAL-BIND-K-CT nor MAL-BIND-K-PK", IACR ePrint 2024/523
- C. Cremers, A. Dax, N. Medinger, "Keeping up with the KEMs: Stronger Security Notions for KEMs and automated analysis of KEM-based protocols", ACM CCS 2024
- C. Cremers, S. Düzlü, R. Fiedler, M. Fischlin, C. Janson, "BUFFing signature schemes beyond unforgeability and the case of post-quantum signatures", IEEE S&P 2021
- S. Fluhrer et al., "ML-KEM Security Considerations", draft-sfluhrer-cfrg-ml-kem-security-considerations
- D. Connolly et al., "ML-DSA Security Considerations", draft-connolly-cfrg-ml-dsa-security-considerations
- F. Valsorda, "ML-KEM private keys should be seeds", words.filippo.io
- draft-rosomakho-lamps-mldsa-mlkem-seed-only, "Deprecating expanded ML-DSA and ML-KEM private keys", October 2026
- RFC 9955, "Hybrid Signature Spectrums", July 2026
- draft-ietf-lamps-pq-composite-sigs, "Composite ML-DSA for use in X.509 PKI and CMS"
- D. J. Bernstein et al., "KyberSlash: Exploiting secret-dependent division timings in Kyber implementations", TCHES 2025(2)
- W. Shin et al., "Public Coefficient Matters: A Practical Differential Fault Attack on ML-DSA and HAETAE", IACR ePrint 2026/1344 (preprint)
- Y. Meng, "A Systematic Evaluation of Fault Attacks and Countermeasures on ML-DSA Rejection Sampling", IACR ePrint 2026/2567 (preprint)
- L. Castelnovi, A. Martinelli, T. Prest, "Grafting Trees: a Fault Attack against the SPHINCS framework", PQCrypto 2018
- A. Genêt, "On Protecting SPHINCS+ Against Fault Attacks", TCHES 2023(2)
- R. Perlner (NIST), "FIPS 206: FN-DSA (Falcon)", presentation, 2025
- A. Bienstock et al., "Quorus: Efficient, Scalable Threshold ML-DSA Signatures from MPC", USENIX Security 2026
- draft-irtf-cfrg-pairing-friendly-curves, "Pairing-Friendly Curves"
- OpenSSH, "Post-Quantum Cryptography", openssh.org/pq.html
- EIP-8051 (ML-DSA precompile) and EIP-8052 (Falcon precompile), drafts
- Trusted Computing Group, TPM 2.0 Library Specification v1.85, March 2026
- OASIS, PKCS #11 Specification Version 3.2
- Trezor, "Going quantum: our choices for Trezor Safe 7's quantum readiness"
- Project Eleven, "Hardware wallets: the post-quantum upgrade problem"
- Blockstream Research, "Hardware wallets and post-quantum signatures"
- Yubico, "Future-proofing authentication: a look at the future of post-quantum cryptography"
- RFC 9497, "Oblivious Pseudorandom Functions (OPRFs) Using Prime-Order Groups"
- T. Chou and C. Orlandi, "The Simplest Protocol for Oblivious Transfer", Latincrypt 2015
- D. Masny and P. Rindal, "Endemic Oblivious Transfer", ACM CCS 2019
- H. Chen, Z. Huang, K. Laine, P. Rindal, "Labeled PSI from Fully Homomorphic Encryption with Malicious Security", ACM CCS 2018
- B. Li and D. Micciancio, "On the Security of Homomorphic Encryption on Approximate Numbers", Eurocrypt 2021
- J. H. Cheon, H. Choe, A. Passelègue, D. Stehlé, E. Suvanto, "Attacks Against the IND-CPA-D Security of Exact FHE Schemes", ACM CCS 2024
- O. Bernard et al., "Faster Short Pairing-Based NIZK Proofs for Ring LWE Ciphertexts", IACR ePrint 2026/033
- E. Crites and A. Stewart, "On Reed-Solomon Proximity Gaps Conjectures", IACR ePrint 2025/2046
- E. Ben-Sasson, D. Carmon, U. Haböck, S. Kopparty, S. Saraf, "On Proximity Gaps for Reed-Solomon Codes", IACR ePrint 2025/2055
