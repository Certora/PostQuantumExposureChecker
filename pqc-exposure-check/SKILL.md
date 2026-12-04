---
name: pqc-exposure-check
description: Assess a codebase, infrastructure or product for exposure to the December 2026 NSA post-quantum advisory (PP-26-4956) and write a prioritized migration report. Covers blockchain systems and conventional ones (TLS, PKI, SSH, VPN, code signing, identity, hardware-held keys). Use when asked for a post-quantum or PQC review, a quantum exposure check, a cryptographic inventory or CBOM, a PQC migration plan, or what the NSA advisory means for a system, and for questions such as "are we quantum safe", "which of our keys need replacing" or "is our bridge, verifier or multisig exposed".
license: MIT
metadata:
  version: "1.2.0"
  background-as-of: "2026-12-03"
---

# Post-quantum exposure assessment

Methodology for reviewing a system against NSA Cybersecurity Advisory PP-26-4956 (December 2026). The output is an inventory of public-key cryptography the system depends on, a ranking of what matters, and a migration plan the owning team can execute.

The method applies to any system. Blockchain systems get more detail because signatures there control assets directly and public keys are published by design. In conventional systems, long-term confidentiality and hard-to-replace roots of trust usually dominate instead.

The version of the method and the date of the background are recorded once, in the frontmatter above (`version` and `background-as-of`). Other files refer to them rather than repeating them.

This file is the core of the method: principles, threat model, scope, classification, rating, design review and report structure. Longer checklists sit next to it and are read when they apply. Section and item numbers are the same across all files.

| File | Contains | Read when |
|---|---|---|
| `scripts/sweep.sh` | Search patterns for 5.1 | Always |
| `references/coverage-checklist.md` | 5.2 | Always |
| `references/background.md` | 2.3 to 2.5 | Writing the report's Context section; chain roadmaps |
| `references/implementation-review.md` | 6.4, items 15 to 31 | The system implements or verifies post-quantum primitives itself |
| `references/hardware-keys.md` | 6.5, items 32 to 39 | Keys are held in hardware or a KMS |
| `references/advanced-protocols.md` | 3.7 and 6.6, items 40 to 47 | PSI, PIR, OPRF, MPC, FHE, anonymous credentials |
| `references/recommendations.md` | 7 | Writing the plan |
| `references/sizes-and-sources.md` | Appendices A and B | Sizes and citations |

Work in this order: refresh the background (2.1), run the inventory (5), settle scope with the team where the material leaves gaps (4), classify and rate (6.1, 6.2), run the reviews that apply (6.3 to 6.6), write the report (9).

## 1. Principles

1.1 Report exposure, not vulnerability. The findings behind the advisory have not been published. A component that uses a flagged algorithm is *exposed*. Whether it is *broken* cannot be established from public material, and the report must not say so in either direction. Every exposure finding is rated on the consequence if the underlying assumption fails. Defects are rated as in any audit (6.2).

1.2 Keep three categories apart throughout: what the published documents state, what researchers infer from them, and the assessor's own judgment. Label each where it could be confused.

1.3 Recommend staged migration. Emergency key rotation, fund movements or switching to PQ-only configurations without testing cause outages and introduce new defects. Containment measures belong in the report only if a break is confirmed (section 8).

1.4 Prioritize by consequence. For blockchain systems, signatures that authorize transfers or state changes come first. For conventional systems, data that must remain confidential for years and roots of trust that cannot be updated in the field come first.

1.5 The background in section 2 is dated as of `background-as-of` and will age quickly. Refresh it before every assessment.

## 2. Background

### 2.1 Refresh before use

Before scanning anything, search for developments since the date above:
- follow-up guidance from NSA, CISA or ONCD on PP-26-4956
- publication of the underlying results, or official identification of affected algorithms
- statements from the Cryptography Incident Review Group (CIRG), NIST and UK NCSC
- post-quantum plans of any chain the system runs on (pq.ethereum.org, Solana Foundation, Mysten Labs, Bitcoin development lists)
- any public attack on secp256k1, Ed25519, P-256, BN254, BLS12-381, or on ML-KEM, ML-DSA, FN-DSA or SLH-DSA

If something material has changed, state it at the top of the report. If an algorithm has been publicly broken, follow section 8 instead of the normal report structure.

Without web access, do not skip this step silently. State at the top of the report that the background could not be refreshed and that the assessment rests on the background dated `background-as-of`, giving the date.

### 2.2 What the documents say

On 2 December 2026 NSA advised owners, operators and vendors of National Security Systems to "immediately accelerate" the transition to post-quantum cryptography. The stated reason is undisclosed results that frontier AI companies reported to the US government, in addition to the existing quantum threat. A joint ONCD, NSA and CISA statement the same day says these advances "do not present an immediate and widespread threat". Neither document names a company, an algorithm or a result.

The advisory's inventory step asks operators to flag anything not approved under CNSA 1.0 or 2.0, giving as examples DSA, elliptic curves other than P-384 and P-521, EdDSA, deprecated Diffie-Hellman groups and pairing-based cryptography. Taken literally that covers P-256, secp256k1, X25519, Ed25519, BN254 and BLS12-381.

The six actions, in the advisory's order: inventory; TLS 1.3 with post-quantum key establishment where available; post-quantum roots of trust; reissue certificates and re-sign software and firmware; enable post-quantum support in products and remove classical-only defaults; isolate and monitor what cannot be upgraded.

CNSA 2.0 itself is unchanged: ML-KEM-1024, ML-DSA-87, AES-256, SHA-384 or SHA-512, and LMS or XMSS for software and firmware signing. The one substantive change is that hybrid TLS key exchange per RFC 10024 (for example X25519MLKEM768) is now explicitly acceptable, which NSA had previously declined to endorse.

The advisory does not move the CNSSP 15 dates (NSA, CNSA 2.0 FAQ): CNSA 2.0 is required in new NSS acquisitions from 1 January 2027, equipment that cannot support it is to be phased out by 31 December 2030, and CNSA 2.0 is mandated for use by 31 December 2031. For a vendor selling into NSS, the first date is the one that binds.

Amazon, Anthropic, Apple, Cloudflare, Google, Microsoft, OpenAI and Oracle issued a joint statement supporting migration to the NIST standards.

### 2.3 to 2.5 Related results, readings of the advisory, chain roadmaps

In `references/background.md`. Read it before writing the Context section of a report, and for chain roadmaps when the system is on Ethereum, Solana or Bitcoin.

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
| Ethereum EOA | At the first transaction, off-chain signature (permit, login message) or EIP-7702 authorization; recoverable from any signature |
| Bitcoin | P2PK and Taproot outputs at creation; P2PKH, P2WPKH, P2SH and P2WSH at first spend, when the script reveals every key in it; immediately for reused addresses |
| Solana | At creation; the address is the Ed25519 public key. Program-derived addresses are off-curve and have no key |
| Sui | At the first transaction; the address is a hash of the scheme flag and public key |
| Aptos | At the first transaction; the address derives from a hash of the initial key. Accounts can rotate their authentication key natively, which makes rotation a key registration in the sense of 6.3 item 4 |
| BIP-32 wallets | Every non-hardened child key, if the parent xpub has been shared with any third party |

A hashed address protects the key only until it is used. The key then appears in the mempool before confirmation, so a sufficiently fast attack could race the transaction. On Bitcoin that window is on the order of the block interval, about ten minutes.

Contract wallets hold no key themselves, but their owners do. A multisig does not remove the exposure. It multiplies the attacker's work by the threshold, which matters only as long as breaking a single key is expensive. EIP-7702 delegation does not retire a key either: the original ECDSA key keeps full authority over the account and can replace the delegation at any time.

### 3.3 Classical versus quantum

A quantum attack requires hardware that does not yet exist. If the undisclosed result is classical, as Valsorda suspects, it is usable by whoever has it now. Migration planning normally weighs data lifetime plus migration time against the years remaining before a capable quantum computer (Mosca's inequality). A classical result removes the last term: the time remaining is unknown and may be zero. This is the main reason for urgency in the absence of any public break.

### 3.4 Pairings and zero-knowledge proofs

Pairing-based cryptography is on the advisory's list and is pervasive in blockchain systems: Groth16 and KZG-based PLONK verifiers over BN254 or BLS12-381, KZG commitments for EIP-4844 blobs, and BLS signatures in Ethereum consensus, Sui validators and many bridges and oracles.

What fails and what survives:
- Soundness. A structured reference string contains elements such as [τ]G. Computing discrete logarithms in those groups recovers the setup trapdoor, after which any statement can be proven. A single break affects every proof under that setup: rollup state transitions, ZK bridge messages, zkLogin, privacy pool withdrawals. For KZG commitments the same trapdoor lets a commitment be opened to different data, so EIP-4844 blob commitments would stop binding a rollup to the data it published. Transparent hash-based systems (FRI-based STARKs verified without a pairing wrapper) are unaffected by a discrete-logarithm break. Their soundness rests instead on the hash function and on the parameters chosen, and some parameter choices rely on conjectures that have since been disproved (item 46).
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

PSI, PIR, OPRFs, anonymous credentials, MPC and homomorphic encryption are not on any list of flagged algorithms and are assessed by decomposition. Where the system uses one, read `references/advanced-protocols.md`.

## 4. Scope

Read the material first. Run the inventory in section 5 on what is available, establish as much of the following as it allows, and only then ask the team about what remains open. Do not open with a questionnaire.
- components in scope: repositories, contracts, services, infrastructure configuration, key management documentation
- system type: blockchain protocol, conventional service or infrastructure, embedded or firmware, or a combination
- chains and virtual machines, if any
- custody and key management: EOAs, multisigs and their signer types, MPC/TSS, HSM or cloud KMS, smart accounts
- hardware holding keys: device models, firmware versions, who can update them
- any privacy-preserving or multi-party protocol in use, including ones designed in-house
- privileged roles (admin, upgrader, guardian, oracle signer, bridge signer) and the value or systems they control
- upgradeability of each contract and who controls it
- for conventional systems: which data must stay confidential and for how long, and which roots of trust everything else depends on
- whether physical attacks on signing hardware are in scope. Fault injection (items 26 and 27) needs physical access to the signer and is a separate threat from the advisory's. Ask before applying those items, and list them under coverage if they were left out

## 5. Inventory

### 5.1 Initial sweep

Run `scripts/sweep.sh <path>` from this skill's directory. It searches for each family of primitive (curves, pairings and proof systems, RSA and DH, key files, custody libraries, infrastructure configuration, peer-to-peer transport, hardware interfaces, advanced protocols, and post-quantum algorithms already in use) and groups the hits by family. It uses ripgrep where available and falls back to grep, and searches files listed in `.gitignore` with either tool, since local key material is often kept there. `scripts/sweep.sh --list` prints the patterns, for use with another search tool or by hand where the script cannot be run.

The output ends with a summary: the target, the search tool, any excluded directories and the number of families with hits. The script exits with status 2 if the path does not exist or a search fails, and the summary then reads `status: incomplete`. Do not treat an incomplete sweep as an empty one. Vendored dependencies (for example `lib/` in Foundry projects) are searched by default. Where they flood the results, rerun with `--exclude lib` and review the vendored code against its upstream release instead, and list every excluded directory in the coverage section of the report.

The sweep produces leads, not findings. Confirm each hit by reading the surrounding code. An empty family is not evidence of absence: much of the relevant cryptography arrives through dependencies (ethers, viem, @noble/curves, web3.py, go-ethereum, solana-sdk, anchor, OpenSSL, rustls), so review manifests and lockfiles as well. Deployed bytecode and precompile calls made through assembly are only partly covered.

### 5.2 Coverage checklist

Read `references/coverage-checklist.md`. Each area in it must be covered, whether or not the sweep returned anything.

### 5.3 Deployed systems

Where the scope includes systems that are running but not in the material provided, check what is deployed rather than what the documentation says. Probe only systems the team owns or names, and confirm the list first.
- TLS: `openssl s_client -connect host:443 -groups X25519MLKEM768 </dev/null` (OpenSSL 3.5 or later) succeeds only if the server accepts hybrid key exchange. Add `-showcerts` for the certificate chain and its signature algorithms.
- SSH: `nmap --script ssh2-enum-algos -p 22 host` lists the key exchange and host key algorithms offered; `ssh-keyscan host` returns the host key types.
- Contracts: read who holds control and what verifies what. `cast call <address> "owner()(address)"`, for a Safe `getOwners()(address[])` and `getThreshold()(uint256)`, and for an EIP-1967 proxy the admin slot `cast storage <proxy> 0xb53127684a568b3173ae13b9f8a6016e243e63b6e8ee1178d6a717850b5d6103`. Follow each owner to its signers until every key is an EOA, a hardware device or a contract with known logic. Compare deployed verifier bytecode with the source under review.

## 6. Analysis

### 6.1 Classification

| Attribute | Values |
|---|---|
| Advisory status | Flagged: any curve other than P-384 or P-521 (including secp256k1), EdDSA, pairing-based schemes, DSA, deprecated DH groups, RSA below 3072 bits. Interim: P-384, P-521, RSA-3072 and above. Post-quantum. |
| Signal | Named: the advisory names the scheme or family (EdDSA, including Ed25519; pairing-based cryptography, including BN254 and BLS12-381; DSA; deprecated DH groups). Curve clause: covered by "elliptic curves other than P-384 or P-521" (P-256, secp256k1, X25519, and curves such as Pasta, Jubjub, Baby Jubjub and Bandersnatch). Not listed: RSA below 3072 bits, which is outside CNSA but not among the advisory's examples. This records the textual basis of a finding. Readings of why particular curves are listed (2.4) are not a basis for it. |
| Origin | Inherited: the dependency comes from the platform or account model (an EOA's own key verified through ecrecover, the chain's consensus signatures), and breaking it gives an attacker nothing through this component that they would not already have. Added: the component brings its own dependency (its own signer set, verifier, trusted setup, key or encrypted data). A key that holds a privileged role in the component (owner, admin, upgrader, guardian, or a signer of the multisig that holds one of these) is always Added, even when it is an ordinary EOA verified by the chain. |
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
2. Added exposure of signatures, proofs and other integrity mechanisms is rated on what an attacker gains if the assumption fails and on who can fix it:

| Impact if the assumption fails | Fix within the team's control, days to weeks | Needs an upgrade, governance, a vendor or new hardware, or has no path |
|---|---|---|
| Privileged or system-wide: admin or upgrade key, bridge or oracle signer set, verifier securing a rollup or bridge, CA or firmware root | Medium | High |
| Bounded: individual users, a single market, a capped amount | Low | Medium |
| Minor or short-lived | Low | Low |

   The remediation path recorded in 6.1 still separates an upgrade from an immutable contract or a hardware replacement in the plan. It does not change the rating.
3. Added exposure of confidentiality is rated on how long the data must stay secret. Everything sent before the fix stays recorded, so a quick fix earns no discount: High for key material, credentials and data that must stay confidential for five years or more, Medium for one to five years, Low for less than a year. These thresholds are a working convention, not a standard.
4. Lower the result by one step, and never below Low, if any of the following holds: a working migration path is already in place (hybrid enabled, a replaceable validator, a committed post-quantum key); the public key has not been published and is revealed only on use; the algorithm is interim (P-384, P-521, RSA-3072 or larger); or the algorithm is RSA-2048, which the advisory does not list. Reductions do not stack. Informational is reserved for inherited exposure.
5. Signal does not change the rating or the order of findings. Within a rating, order by impact.
6. A key whose public half never leaves its holder (key exposure: private) is not an exposure finding. Record it as a note, with the condition under which the public key would be disclosed.

Positive is not a severity. It marks a control that already reduces exposure, such as hybrid key exchange, a replaceable verifier, or signature checks delegated to the account through ERC-1271. Record it so the report shows what already works.

Before finalizing a rating, test it:
- State in one sentence what an attacker gains through this component that they could not get otherwise. If there is no such sentence, the finding is Informational.
- Ask whose key or setup it is. A component that only verifies a key belonging to the user or the chain inherits that exposure. A component's own signer set, verifier or trusted setup is added exposure, even when every comparable system has one of the same kind.
- A High should change what the team does this quarter. If it would not, it is not a High.

### 6.3 Design review

Record the result for each item that applies.

1. Hybrid verification. A hybrid signature check must require both signatures. Accepting either reduces security to the weaker scheme. Look for logical OR, fallback branches and optional fields. For hybrid key establishment the corresponding requirement is a proper combiner: both shared secrets, bound to the transcript or ciphertexts, through a KDF (the RFC 10024 construction for TLS, or X-Wing). Concatenation without binding, XOR, or use of a single secret are defects.
2. Downgrade. Where several schemes or parameter sets are supported, the permitted one must be bound to the account, key identifier or certificate. There must be no path back to ECDSA or to a weaker parameter set that an attacker can select.
3. Domain separation. The signed payload must identify the scheme, so that a signature valid under one scheme cannot be presented under another.
4. Key registration and rotation. Applies wherever a post-quantum key is registered for an existing account or a privileged key is rotated.
   - Timing. A registration authenticated only by the elliptic-curve key is sound if it is made before that key can be forged. That moment cannot be observed, and the premise of the advisory is that relevant results may exist without being public. Register early, not when a break is announced.
   - Finality. Once registered, the post-quantum key must not be replaceable or removable by a transaction authenticated only by the elliptic-curve key, or whoever can later forge that key replaces it. Changes should require the post-quantum key, or pass through a timelock that the post-quantum key can cancel. Where the platform instead plans to stop accepting the elliptic-curve scheme once a break is known, as Solana does, the exposure is the window between the break and that cutover; record it as such.
   - Cutover. There must be a defined point, a date or an on-chain switch, after which an account with a registered post-quantum key no longer accepts the elliptic-curve key (item 2).
   - Late registration. An account that registers after the elliptic-curve key can be forged is racing the attacker. A design stays sound only if it can prove knowledge of the seed behind the key, the approach taken by Ed25519-PoKoS, or falls back on an authority other than the account's own key.
   - Seed proofs. A seed proof works because the private scalar is derived from the seed through a hash, which a discrete logarithm break does not invert. The proof system must itself be post-quantum; a pairing-based SNARK here defeats the purpose. Every standard Ed25519 key qualifies, since RFC 8032 derives the scalar from a 32-byte seed with SHA-512. Threshold keys (FROST, MPC) and raw-scalar schemes such as BIP32-Ed25519 do not. A secp256k1 key qualifies only if it was derived through BIP-32 or BIP-39; a raw key has nothing behind it. Custody built on MPC therefore needs a committed post-quantum key or an operational rotation plan now.
5. Stateful hash-based signatures. With XMSS, LMS or leanXMSS, signing twice with the same one-time index allows forgeries. Review state persistence, backups, HSM cloning, active-active failover and crash recovery. Two instances must never hold the same stateful key.
6. Outstanding authorizations at migration. When an account or signer moves to a new scheme, signatures already issued under the old key (permits, orders, allowlists, session grants) stay valid wherever the verifier still accepts that key. The migration must invalidate them, by nonce or domain change. Short expiries are not a defense against a broken scheme, since a forger signs fresh authorizations; they only limit what remains outstanding after the old key is retired.
7. ZK verifiers. Record the curve and setup of every verifier, whether it can be replaced through a registry or upgrade, and whether a hash-based verification path exists.
8. Source of post-quantum code. It should come from a reviewed library: BoringSSL, AWS-LC, OpenSSL 3.5 or later, Go's crypto/mlkem, or the chain's native implementation. liboqs is suitable for evaluation. In-house implementations are a finding and go through 6.4. Falcon deserves particular care: signing relies on floating-point Gaussian sampling and is hard to protect against side channels, and the FN-DSA draft requires signing to match known-answer tests exactly, forbids fused multiply-add and permits randomized signing only. Verification uses no floating point, which is why verifying Falcon on chain is reasonable while signing with a homemade implementation is not.
9. Size and cost. Post-quantum signatures and keys are large (appendix A). An ML-DSA-44 signature costs about 39,000 gas in calldata at the standard 16 gas per byte, and about 97,000 where the EIP-7623 floor of 40 gas per non-zero byte applies, which it does for transactions that are mostly calldata with little execution. That floor becomes the binding cost once a precompile makes verification itself cheap. The same signature is nearly twice the 1,232-byte transaction size Solana has historically allowed. Check calldata and gas, transaction size limits, and any reliance on precompiles the target chain does not yet provide.
10. Compatibility. Servers that accept only post-quantum key exchange reject older clients, OpenSSL 3.0 for example, and a ClientHello carrying an ML-KEM share no longer fits in a single 1,500-byte packet, which some middleboxes and load balancers mishandle. Deploy hybrid first, measure client support, then restrict.
11. Agility. Algorithms should be replaceable in one place rather than hard-coded across contracts and services. The replacement mechanism is itself a control point: whoever can change the verifier or signature scheme controls the system.
12. Scheme selection for high-value keys. Keys that sign rarely but control a great deal (treasury, admin, upgrade, guardian) are best served by hash-based signatures, which carry the fewest assumptions and are what Ethereum has chosen for validators. Lattice schemes are smaller and faster and suit frequent user signing. CIRG recommends hybrids built on different mathematical foundations, such as lattice with hash-based, or classical with post-quantum. Hash-based signers on exposed hardware have their own fault-injection problem (item 27).
13. Delegated and abstracted accounts. An EIP-7702 delegation leaves the original ECDSA key in full control. An ERC-4337 account with a post-quantum validator is only as strong as its other paths: recovery guardians, upgrade admins, session keys and fallback validators are usually still ECDSA. Trace every path that can move assets or replace the validator, not only the primary one.
14. Threshold custody. There is no standardized threshold scheme for ML-DSA or SLH-DSA. Published protocols are recent research; Quorus (USENIX Security 2026), for example, assumes an honest majority. A custody design built on t-of-n signing will need a different structure after migration, such as an on-chain multisig over independent post-quantum keys. Ask the custody provider which route they intend to take.

### 6.4 Implementation review (items 15 to 31)

Applies where the system implements, wraps, configures or verifies post-quantum primitives itself instead of consuming them through a mainstream TLS or SSH stack. Read `references/implementation-review.md`. Items 26 and 27 apply only where physical attacks are in scope (section 4).

### 6.5 Hardware-held keys (items 32 to 39)

Applies where keys live in an HSM, cloud KMS, TPM, secure element, hardware wallet, security key or smart card. Read `references/hardware-keys.md`.

### 6.6 Advanced and bespoke protocols (items 40 to 47)

Applies where 3.7 does. Read `references/advanced-protocols.md`.

## 7. Recommendations

Group recommendations by horizon: immediate, near term, and dependent on a chain, vendor or standard. Typical content for each is in `references/recommendations.md`. Include only what applies.

## 8. Confirmed break

If an algorithm in use has been publicly broken, the report leads with containment:
1. pause or rate-limit what can be paused, starting with bridges, privileged functions and verifiers that rely on the broken assumption. A pause held by a key on the broken scheme can be lifted by the attacker, so note which pauses are actually durable
2. freeze key changes authenticated only by the broken scheme, since they are now attacker-controlled
3. transfer privileged control to signers on an unaffected scheme. Where post-quantum keys were committed in advance, move control to them; P-384, P-521 or RSA-3072 are a stopgap only if the break is limited to smaller curves. Where nothing was committed, a transfer authorized by the broken scheme is exactly the change step 2 freezes, and the attacker can race or reverse it. Keep the system paused and recover through a path that does not depend on that scheme: governance holding its own unaffected keys, a chain-level intervention, or a redeployment with state migrated from before the break. If no such path exists, say so; it is the most important finding in the report
4. monitor for signatures from exposed keys that their owners did not produce, and for proofs that verify but should not
5. coordinate with the relevant chain foundation and SEAL 911 before any public statement that could start a race

## 9. Report structure

The audience is technically literate but not specialist. Keep it short and specific. Write the report to `pqc-exposure-report.md` in the working directory unless told otherwise, and give the summary in the reply.

1. Summary: whether the system is exposed, the most significant risk, and the first action. Three sentences at most.
2. Context: up to four points on the advisory, distinguishing stated fact from inference, with the date the background was checked.
3. Findings, defects and exposure in separate tables: # | location (file:line) | algorithm | origin | advisory status | signal | function | key exposure | remediation path | rating
4. Principal risks: for each defect and each High exposure finding, the one-sentence statement of what an attacker gains through this component, and what they could do with it.
5. Design and implementation review: outcome of each applicable item in 6.3 to 6.6.
6. Plan: immediate, near term and dependent items, each with an owner. Where the assessor cannot know the person, name the role (protocol team, wallet provider, chain).
7. External dependencies: chain upgrades, vendors and libraries, with links.
8. Coverage: what was reviewed and what was not, including directories excluded from the sweep and whether physical attacks were in scope.

Where nothing exposed is found, say so directly and list what was reviewed.

## Appendices

Post-quantum key and signature sizes (Appendix A) and sources (Appendix B) are in `references/sizes-and-sources.md`.
