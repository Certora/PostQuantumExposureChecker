# Parameter sizes and sources

## Appendix A. Post-quantum parameter sizes (bytes)

| Scheme | Type | Public key | Signature or ciphertext |
|---|---|---|---|
| ML-KEM-768 | KEM | 1,184 | 1,088 |
| ML-KEM-1024 | KEM | 1,568 | 1,568 |
| ML-DSA-44 | Signature | 1,312 | 2,420 |
| ML-DSA-65 | Signature | 1,952 | 3,309 |
| ML-DSA-87 | Signature | 2,592 | 4,627 |
| FN-DSA-512 (Falcon) | Signature | 897 | 666 in the padded format |
| SLH-DSA-128s | Signature | 32 | 7,856 |
| SLH-DSA-128f | Signature | 32 | 17,088 |
| Ed25519 / secp256k1, for reference | Signature | 32 / 33 compressed | 64 / 64 to 65 |

Figures follow the FIPS 203, 204 and 205 parameter sets and the Falcon round 3 specification. Falcon's compressed signatures are slightly shorter and vary in length.

## Appendix B. References

Links are given where the identifier fixes the address. The remaining items are cited by publisher, title and date.

- NSA, "NSA Advises Immediate Transition to Post-Quantum Cryptography to Protect National Security Systems", 2 December 2026
- NSA, Cybersecurity Advisory PP-26-4956, "Immediate Actions to Push Toward Post-Quantum", December 2026
- ONCD, NSA and CISA, joint statement on recent advances in cryptographic and cybersecurity capabilities, 2 December 2026
- NSA, CNSA 2.0 FAQ
- F. Valsorda, "What to make of the NSA advisory", words.filippo.io, December 2026
- Cloudflare, "Post-quantum cryptography is still safe", December 2026
- Cryptography Incident Review Group, initial assessment, cirg.org
- UK NCSC, statements of 1 and 2 December 2026
- Ethereum Foundation, https://pq.ethereum.org; Protocol cluster priorities, September 2026
- Solana Foundation, post-quantum roadmap, December 2026
- Coinbase, "AI and cryptography: what we know and how we protect client assets", November 2026
- T. Kim and R. Barbulescu, "Extended Tower Number Field Sieve: A New Complexity for the Medium Prime Case", CRYPTO 2016
- S. Schmieg, "Unbindable Kemmy Schmidt: ML-KEM is neither MAL-BIND-K-CT nor MAL-BIND-K-PK", [IACR ePrint 2024/523](https://eprint.iacr.org/2024/523)
- C. Cremers, A. Dax, N. Medinger, "Keeping up with the KEMs: Stronger Security Notions for KEMs and automated analysis of KEM-based protocols", ACM CCS 2024
- C. Cremers, S. Düzlü, R. Fiedler, M. Fischlin, C. Janson, "BUFFing signature schemes beyond unforgeability and the case of post-quantum signatures", IEEE S&P 2021
- S. Fluhrer et al., "ML-KEM Security Considerations", [draft-sfluhrer-cfrg-ml-kem-security-considerations](https://datatracker.ietf.org/doc/draft-sfluhrer-cfrg-ml-kem-security-considerations/)
- D. Connolly et al., "ML-DSA Security Considerations", [draft-connolly-cfrg-ml-dsa-security-considerations](https://datatracker.ietf.org/doc/draft-connolly-cfrg-ml-dsa-security-considerations/)
- F. Valsorda, "ML-KEM private keys should be seeds", words.filippo.io
- [draft-rosomakho-lamps-mldsa-mlkem-seed-only](https://datatracker.ietf.org/doc/draft-rosomakho-lamps-mldsa-mlkem-seed-only/), "Deprecating expanded ML-DSA and ML-KEM private keys", October 2026
- [RFC 9955](https://www.rfc-editor.org/rfc/rfc9955), "Hybrid Signature Spectrums", July 2026
- [draft-ietf-lamps-pq-composite-sigs](https://datatracker.ietf.org/doc/draft-ietf-lamps-pq-composite-sigs/), "Composite ML-DSA for use in X.509 PKI and CMS"
- D. J. Bernstein et al., "KyberSlash: Exploiting secret-dependent division timings in Kyber implementations", TCHES 2025(2)
- W. Shin et al., "Public Coefficient Matters: A Practical Differential Fault Attack on ML-DSA and HAETAE", [IACR ePrint 2026/1344 (preprint)](https://eprint.iacr.org/2026/1344)
- Y. Meng, "A Systematic Evaluation of Fault Attacks and Countermeasures on ML-DSA Rejection Sampling", [IACR ePrint 2026/2567 (preprint)](https://eprint.iacr.org/2026/2567)
- L. Castelnovi, A. Martinelli, T. Prest, "Grafting Trees: a Fault Attack against the SPHINCS framework", PQCrypto 2018
- A. Genêt, "On Protecting SPHINCS+ Against Fault Attacks", TCHES 2023(2)
- R. Perlner (NIST), "FIPS 206: FN-DSA (Falcon)", presentation, 2025
- A. Bienstock et al., "Quorus: Efficient, Scalable Threshold ML-DSA Signatures from MPC", USENIX Security 2026
- [draft-irtf-cfrg-pairing-friendly-curves](https://datatracker.ietf.org/doc/draft-irtf-cfrg-pairing-friendly-curves/), "Pairing-Friendly Curves"
- OpenSSH, "Post-Quantum Cryptography", https://www.openssh.com/pq.html
- [EIP-8051](https://eips.ethereum.org/EIPS/eip-8051) and [EIP-8355](https://eips.ethereum.org/EIPS/eip-8355) (ML-DSA precompiles) and [EIP-8052](https://eips.ethereum.org/EIPS/eip-8052) (Falcon precompile), drafts
- [EIP-7623](https://eips.ethereum.org/EIPS/eip-7623), "Increase calldata cost"
- Trusted Computing Group, TPM 2.0 Library Specification v1.85, March 2026
- OASIS, PKCS #11 Specification Version 3.2
- Trezor, "Going quantum: our choices for Trezor Safe 7's quantum readiness"
- Project Eleven, "Hardware wallets: the post-quantum upgrade problem"
- Blockstream Research, "Hardware wallets and post-quantum signatures"
- Yubico, "Future-proofing authentication: a look at the future of post-quantum cryptography"
- [RFC 9497](https://www.rfc-editor.org/rfc/rfc9497), "Oblivious Pseudorandom Functions (OPRFs) Using Prime-Order Groups"
- T. Chou and C. Orlandi, "The Simplest Protocol for Oblivious Transfer", Latincrypt 2015
- D. Masny and P. Rindal, "Endemic Oblivious Transfer", ACM CCS 2019
- H. Chen, Z. Huang, K. Laine, P. Rindal, "Labeled PSI from Fully Homomorphic Encryption with Malicious Security", ACM CCS 2018
- B. Li and D. Micciancio, "On the Security of Homomorphic Encryption on Approximate Numbers", Eurocrypt 2021
- J. H. Cheon, H. Choe, A. Passelègue, D. Stehlé, E. Suvanto, "Attacks Against the IND-CPA-D Security of Exact FHE Schemes", ACM CCS 2024
- O. Bernard et al., "Faster Short Pairing-Based NIZK Proofs for Ring LWE Ciphertexts", [IACR ePrint 2026/033](https://eprint.iacr.org/2026/033)
- E. Crites and A. Stewart, "On Reed-Solomon Proximity Gaps Conjectures", [IACR ePrint 2025/2046](https://eprint.iacr.org/2025/2046)
- E. Ben-Sasson, D. Carmon, U. Haböck, S. Kopparty, S. Saraf, "On Proximity Gaps for Reed-Solomon Codes", [IACR ePrint 2025/2055](https://eprint.iacr.org/2025/2055)
