#!/usr/bin/env bash
# Initial sweep for the post-quantum exposure assessment (SKILL.md, section 5.1).
# Usage: sweep.sh [--exclude DIR]... [path]   search path (default: current directory), output grouped by family
#        sweep.sh --list                      print "family<TAB>pattern" for every family
# --exclude DIR skips directories with that name, for example lib or vendor. It is never applied by default:
# vendored dependencies are in scope, and excluded directories must be listed in the report's coverage section.
# Files listed in .gitignore are searched, so local key material is not missed.
# Exit status: 0 when the search completed, with or without hits; 2 on a usage error or a failed search.
# Hits are leads, not findings. Confirm each one by reading the code around it.
set -u

families() {
cat <<'PATTERNS'
secp256k1-ecdsa	ecrecover|ecdsa|SignatureChecker|EIP-?712|permit\(|isValidSignature|ERC-?1271|ES256K|FreshCryptoLib|sol_secp256k1_recover|secp256k1|\bk256\b|schnorr|bip-?340|musig|\bfrost\b
p256	P256VERIFY|secp256r1|\bp-?256\b|prime256v1|nistp256|ECC_NIST_P256|webauthn|passkey|\bES256\b
p384-p521-interim	secp384r1|secp521r1|\bp-?384\b|\bp-?521\b|nistp384|nistp521|\bES384\b|\bES512\b|ECC_NIST_P(384|521)
curve25519	ed25519|eddsa|curve25519|x25519|ristretto|sr25519|tweetnacl|\bnacl\b|sealed_?box|crypto_box
pairings-zk	bn254|bn256|alt_?bn128|bls12|\bblst\b|\bpairing\b|ecPairing|ecMul|ecAdd|\bkzg\b|\bbls\b|bls_?(verify|sign|sig|pub|key|agg)|point_evaluation|groth16|\bplonk|snarkjs|circom|gnark|arkworks|ark-bn254|ark-bls12|halo2|\bpasta_|pallas|\bvesta\b|jubjub|babyjub|bandersnatch|bulletproof|21888242871839275222246405745257275088|PRECOMPILE_(ADD|MUL|VERIFY)
evm-precompile-calls	staticcall\(([^,;()]|\([^;()]*(\([^;()]*\)[^;()]*)*\))*,[[:space:]]*(0x0*([15678a-f]|1[01]|100)|[15678]|1[0-7]|256)[[:space:]]*,|address\(0x0*([5678a-f]|1[01]|100)\)|address\((0x0*([15678a-f]|1[01]|100)|[15678]|1[0-7]|256)\)[[:space:]]*\.[[:space:]]*(static)?call
ecdh-encryption-vrf	\becdh|\becies|stealth.?address|erc-?5564|\becvrf\b|\bvrf\b
rsa-dsa-dh	rsa\.GenerateKey|modulusLength|getInstance\("RSA|RSA-?OAEP|RSASSA|ssh-rsa|ssh-dss|(^|[^-_[:alnum:]])dsa\b|\b[RP]S(256|384|512)\b|rsa[-_: ]?(1024|1536|2048|3072|4096)|key_?size.?(1024|2048)|(1024|2048)-bit|dhparam|\bmodp[0-9]*\b|ffdhe|diffie|KeyPairGenerator|ECGenParameterSpec|modexp|rsa_?verify|RSASHA(1|256|512)
pem-keys-certs	BEGIN (EC |RSA |DSA |OPENSSH |ENCRYPTED )?PRIVATE KEY|BEGIN PUBLIC KEY|BEGIN CERTIFICATE
stdlib-kms	crypto/(ecdsa|ed25519|rsa|elliptic|ecdh|dsa)|cryptography\.hazmat|subtle\.(sign|verify|deriveKey|deriveBits|generateKey)|ECC_SECG_P256K1|ECC_NIST_P(256|384|521)
custody-mpc	tss-lib|multi-party-ecdsa|\bgg18\b|\bgg20\b|cggmp|\bdkls|threshold.?sig|multi.?party.?comput|mpc[-_ ]?(ecdsa|eddsa|tss|sign|wallet|node|core|lib)|paillier
infrastructure	KexAlgorithms|HostKeyAlgorithms|ssl_ecdh_curve|ssl_protocols|tls\.Config|wireguard|\bwg0\b|ikev2|strongswan|\bdnssec\b|ECDSAP256SHA256|\bcosign\b|sigstore|fulcio|\bage1[a-z0-9]{20,}|openpgp|\bgpg\b|x3dh|pqxdh|cert-manager
post-quantum	ml-?kem|kyber|ml-?dsa|dilithium|\bfalcon\b|fn-dsa|slh-dsa|sphincs|\bxmss\b|\blms\b|X25519MLKEM768|mlkem768x25519|sntrup761|liboqs
advanced-protocols	oprf|opaque[-_]ke|libopaque|spake2|cpace|private.?set.?intersection|\bapsi\b|private.?information.?retrieval|simplepir|sealpir|frodopir|bbs\+|bbs.?sign|openfhe|tfhe|lattigo|\bbfv\b|\bbgv\b|\bckks\b|libote|garbled|oblivious.?transfer|ot.?extension
p2p-transport	libp2p|noise_?xx|Noise_[A-Z]{2}_|noiseprotocol|devp2p|\brlpx\b|discv5
hardware	pkcs.?11|cryptoki|\btpm2\b|tpm2_|yubikey|yubihsm|yubico|secure.?enclave|strongbox|\bdcap\b|attestation_?(doc|cert|key)|ledgerhq|trezor
PATTERNS
}

usage() { echo "usage: sweep.sh [--exclude DIR]... [path] | sweep.sh --list" >&2; exit 2; }

excludes=()
target=""
while [ $# -gt 0 ]; do
  case "$1" in
    --list) families; exit 0 ;;
    --exclude) [ $# -ge 2 ] || usage; excludes+=("$2"); shift 2 ;;
    --exclude=*) excludes+=("${1#--exclude=}"); shift ;;
    -h|--help) usage ;;
    -*) echo "sweep.sh: unknown option: $1" >&2; usage ;;
    *) [ -z "$target" ] || usage; target="$1"; shift ;;
  esac
done
target="${target:-.}"

if [ ! -e "$target" ]; then
  echo "sweep.sh: no such file or directory: $target" >&2
  exit 2
fi

extra=()
if command -v rg >/dev/null 2>&1; then
  tool="ripgrep"
  for d in ${excludes[@]+"${excludes[@]}"}; do extra+=(-g "!$d/"); done
  search() { rg -n -i --hidden --no-ignore --no-heading --max-columns 300 \
      -g '!node_modules' -g '!.yarn' -g '!target' -g '!.git' -g '!dist' -g '!build' -g '!out' \
      -g '!artifacts' -g '!cache' -g '!*.min.js' -g '!**/pqc-exposure-check/**' \
      ${extra[@]+"${extra[@]}"} -e "$1" "$target"; }
else
  tool="grep"
  for d in ${excludes[@]+"${excludes[@]}"}; do extra+=(--exclude-dir="$d"); done
  search() { grep -rnIiE --exclude-dir=node_modules --exclude-dir=.yarn --exclude-dir=target --exclude-dir=.git \
      --exclude-dir=dist --exclude-dir=build --exclude-dir=out --exclude-dir=artifacts \
      --exclude-dir=cache --exclude-dir=pqc-exposure-check --exclude='*.min.js' \
      ${extra[@]+"${extra[@]}"} -e "$1" "$target"; }
fi

families_total=0
families_hit=0
failed=0
while IFS="$(printf '\t')" read -r family pattern; do
  families_total=$((families_total + 1))
  hits="$(search "$pattern")"
  status=$?
  # Both tools exit 1 for no match and 2 or more for an error.
  if [ "$status" -gt 1 ]; then
    echo "sweep.sh: search failed for family $family (exit $status)" >&2
    failed=1
  fi
  if [ -n "$hits" ]; then
    families_hit=$((families_hit + 1))
    printf '== %s ==\n%s\n\n' "$family" "$hits"
  fi
done < <(families)

excluded="none"
if [ ${#excludes[@]} -gt 0 ]; then excluded="${excludes[*]}"; fi
printf '== summary ==\ntarget: %s\ntool: %s\nexcluded by request: %s\nfamilies with hits: %d of %d\n' \
  "$target" "$tool" "$excluded" "$families_hit" "$families_total"
if [ "$failed" -ne 0 ]; then
  echo "status: incomplete, at least one search failed (see stderr)"
  exit 2
fi
echo "status: complete"
