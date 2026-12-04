# Background detail

Sections 2.3 to 2.5 of the assessment. Dated as of `background-as-of` in the SKILL.md frontmatter.

### 2.3 Related results that are often conflated

On 30 November Anthropic published a quantum algorithm for certain module-lattice problems, the structure underlying ML-KEM and ML-DSA. CIRG assessed the practical impact on the standards as small, since the attack requires a large quantum computer and an impractical amount of computation. Cloudflare and NCSC reached the same conclusion. This result concerns the replacement algorithms, not elliptic curves, and does not change the recommendation to migrate.

Earlier AI-assisted results include an attack on HAWK, a candidate post-quantum signature that is not a NIST standard, and an improved attack on reduced-round AES. Full AES is unaffected.

Google Quantum AI estimated in March 2026 that a 256-bit elliptic-curve key could be broken with roughly 1,200 logical qubits, or under 500,000 physical qubits, well below earlier estimates.

### 2.4 How the advisory is being read

Filippo Valsorda reads the explicit exclusion of P-256 and EdDSA, together with the absence of RSA from the list, as an indication that 256-bit curves are "likely broken or significantly weaker than we thought", probably classically. He notes that pairing-based schemes mostly operate over groups of about 256-bit order (BLS12-381's is 255 bits), which points the same way. He does not take a position on secp256k1.

Adam Back and others read the list as a restatement of long-standing NSS policy, which has excluded smaller curves since 2015-2016, and see nothing new in it.

Neither reading can be confirmed from public material. This assessment assumes that elliptic-curve and pairing-based schemes at roughly the 256-bit level may need replacing earlier than planned, and treats P-384, P-521 and RSA-3072 or larger as interim choices because NSA guidance does. That rests on the guidance alone. If the undisclosed result scales with group size, larger curves buy real margin. If it is structural, they buy less than their bit length suggests. Interim algorithms are a stopgap on the way to post-quantum or hybrid schemes, not an end state.

### 2.5 Chain roadmaps

| Chain | Status as of the background date |
|---|---|
| Ethereum | EF target: execution, consensus and data layers quantum resistant by December 2029. User migration through native account abstraction (EIP-8141). Validators moving from BLS to hash-based leanXMSS with SNARK aggregation; EIP-8450 proposes a registry for post-quantum validator keys. |
| Solana | Post-quantum asset protection on mainnet targeted for 31 March 2027, via pre-registered recovery keys (Falcon-512, ML-DSA-44, SLH-DSA-128s) and Ed25519-PoKoS, a zero-knowledge proof of knowledge of the Ed25519 seed. Post-quantum consensus targeted for end of 2027. |
| Sui | Post-quantum signatures on testnet. Post-quantum keys derivable from existing mnemonics. |
| Bitcoin | No agreed timeline. Proposals favor staged wallet migration. |
