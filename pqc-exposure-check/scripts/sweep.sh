#!/usr/bin/env bash
# Initial sweep for the post-quantum exposure assessment (SKILL.md, section 5.1).
# Usage: sweep.sh [path]        search path (default: current directory), output grouped by family
#        sweep.sh --list        print "family<TAB>pattern" for every family
# Hits are leads, not findings. Confirm each one by reading the code around it.
set -u

families() {
cat <<'PATTERNS'
secp256k1-ecdsa	ecrecover|ecdsa|SignatureChecker|EIP-?712|permit\(|isValidSignature|ERC-?1271|ES256K|FreshCryptoLib|sol_secp256k1_recover|secp256k1|\bk256\b|schnorr|bip-?340|musig|\bfrost\b
p256	P256VERIFY|secp256r1|\bp-?256\b|prime256v1|nistp256|ECC_NIST_P256|webauthn|passkey|\bES256\b|\bES384\b
curve25519	ed25519|eddsa|curve25519|x25519|ristretto|sr25519|tweetnacl|\bnacl\b|sealed_?box|crypto_box
pairings-zk	bn254|bn256|alt_?bn128|bls12|\bblst\b|\bpairing\b|ecPairing|ecMul|ecAdd|\bkzg\b|point_evaluation|groth16|\bplonk|snarkjs|circom|gnark|arkworks|ark-bn254|ark-bls12|halo2|\bpasta_|pallas|\bvesta\b|jubjub|babyjub|bandersnatch|bulletproof|21888242871839275222246405745257275088|PRECOMPILE_(ADD|MUL|VERIFY)
evm-precompile-calls	staticcall\([^;]*,[[:space:]]*(0x0*)?(0?[1678]|0?[a-f]|1[01]|100)[[:space:]]*,|address\((0x0*)?(0?[1678]|0?[a-f]|1[01]|100)\)
ecdh-encryption-vrf	\becdh|\becies|stealth.?address|erc-?5564|\becvrf\b|\bvrf\b
rsa-dsa-dh	rsa\.GenerateKey|modulusLength|getInstance\("RSA|RSA-?OAEP|RSASSA|ssh-rsa|ssh-dss|\bdsa\b|\b[RP]S(256|384|512)\b|rsa:?(1024|2048)|RSA_(2048|3072|4096)|keysize.?2048|dhparam|\bmodp[0-9]*\b|ffdhe|diffie|KeyPairGenerator|ECGenParameterSpec
pem-keys-certs	BEGIN (EC |RSA |DSA |OPENSSH |ENCRYPTED )?PRIVATE KEY|BEGIN PUBLIC KEY|BEGIN CERTIFICATE
stdlib-kms	crypto/(ecdsa|ed25519|rsa|elliptic|ecdh|dsa)|cryptography\.hazmat|subtle\.(sign|verify|deriveKey|deriveBits|generateKey)|ECC_SECG_P256K1|ECC_NIST_P(256|384)
custody-mpc	tss-lib|multi-party-ecdsa|\bgg18\b|\bgg20\b|cggmp|\bdkls|threshold.?sig|multi.?party.?comput|mpc[-_ ]?(ecdsa|eddsa|tss|sign|wallet|node|core|lib)|paillier
infrastructure	KexAlgorithms|HostKeyAlgorithms|ssl_ecdh_curve|ssl_protocols|tls\.Config|wireguard|\bwg0\b|ikev2|strongswan|\bdnssec\b|ECDSAP256SHA256|\bcosign\b|sigstore|fulcio|\bage1[a-z0-9]{20,}|openpgp|\bgpg\b|x3dh|pqxdh|cert-manager
post-quantum	ml-?kem|kyber|ml-?dsa|dilithium|\bfalcon\b|fn-dsa|slh-dsa|sphincs|\bxmss\b|\blms\b|X25519MLKEM768|mlkem768x25519|sntrup761|liboqs
advanced-protocols	oprf|opaque[-_]ke|libopaque|spake2|cpace|private.?set.?intersection|\bapsi\b|private.?information.?retrieval|simplepir|sealpir|frodopir|bbs\+|bbs.?sign|openfhe|tfhe|lattigo|\bbfv\b|\bbgv\b|\bckks\b|libote|garbled|oblivious.?transfer|ot.?extension
hardware	pkcs.?11|cryptoki|\btpm2\b|tpm2_|yubikey|yubihsm|yubico|secure.?enclave|strongbox|\bdcap\b|attestation_?(doc|cert|key)|ledgerhq|trezor
PATTERNS
}

if [ "${1:-}" = "--list" ]; then families; exit 0; fi

target="${1:-.}"
if command -v rg >/dev/null 2>&1; then
  search() { rg -n -i --hidden --no-heading --max-columns 300 \
      -g '!node_modules' -g '!.yarn' -g '!target' -g '!.git' -g '!dist' -g '!build' -g '!out' \
      -g '!artifacts' -g '!cache' -g '!*.min.js' -g '!**/pqc-exposure-check/**' \
      -e "$1" "$target"; }
else
  search() { grep -rnIiE --exclude-dir=node_modules --exclude-dir=.yarn --exclude-dir=target --exclude-dir=.git \
      --exclude-dir=dist --exclude-dir=build --exclude-dir=out --exclude-dir=artifacts \
      --exclude-dir=cache --exclude-dir=pqc-exposure-check --exclude='*.min.js' \
      -e "$1" "$target"; }
fi

families | while IFS="$(printf '\t')" read -r family pattern; do
  hits="$(search "$pattern" || true)"
  if [ -n "$hits" ]; then
    printf '== %s ==\n%s\n\n' "$family" "$hits"
  fi
done
