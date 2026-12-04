# Recommendations

Section 7 of the assessment.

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
