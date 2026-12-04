# Sample report: Uniswap Permit2

Target: https://github.com/Uniswap/permit2, commit cc56ad0. Assessed 3 December 2026, updated for version 1.1.0 of the method.

This sample shows a system with inherited exposure only. It does not show what a rated added-exposure finding looks like.

## 1. Summary

Permit2 has no post-quantum defects and adds no exposure of its own. Its one dependency on a flagged algorithm is inherited from Ethereum's account model, and the contract already supports accounts that verify signatures another way. No action is required from the Permit2 maintainers.

## 2. Context

Background checked on 3 December 2026. secp256k1 falls under the advisory's wording (curves other than P-384 and P-521) but is not singled out, and whether that implies anything new is disputed. No algorithm has been publicly broken.

## 3. Findings

Defects: none.

Exposure:

| # | Location | Algorithm | Origin | Advisory status | Signal | Function | Key exposure | Remediation path | Rating |
|---|---|---|---|---|---|---|---|---|---|
| 1 | `src/libraries/SignatureVerification.sol:39` | ECDSA over secp256k1 (`ecrecover`) | Inherited | Flagged | Curve clause | Asset authorization | Published for any EOA that has transacted | Requires a chain upgrade; owned by Ethereum and wallets | Informational |
| 2 | `src/libraries/SignatureVerification.sol:43` | ERC-1271, scheme chosen by the account | n/a | Not flagged | n/a | Asset authorization | n/a | Already replaceable | Positive |

## 4. Principal risks

There is no High finding. Finding 1 is Informational because no sentence can be written stating what an attacker gains through Permit2 that they could not obtain otherwise: anyone able to forge an EOA's signature can already transact from that account, and the tokens approved to Permit2 are a subset of what the account holds. The key being verified belongs to the user and its scheme is set by the chain, not by Permit2, which is what makes the exposure inherited.

## 5. Design and implementation review

- Delegated accounts (item 13). `SignatureVerification.sol:26` routes any address with code to ERC-1271. That includes EIP-7702 delegated EOAs, whose permits are then verified by the delegate. An EOA's earlier ECDSA permits stop verifying after delegation unless the delegate accepts them. The original key retains control of the account in either case.
- Outstanding authorizations (item 6). `invalidateNonces` and `lockdown` cover allowance permits. Signature-transfer permits use unordered nonces, which can be invalidated 256 at a time, so no single call cancels all of them. The global control is revoking the token approval to Permit2.
- Strong unforgeability (item 21). Signatures accepted here are malleable, but replay protection is by nonce, not by signature bytes. Pass.
- Size and cost (item 9). For contract accounts the `signature` argument is passed to `isValidSignature` whole, with no length limit, so a post-quantum signature of a few kilobytes fits without a contract change. The 64 and 65 byte lengths are enforced on the EOA path only. The cost is the caller's: about 39,000 gas of calldata for an ML-DSA-44 signature, more where the EIP-7623 floor applies. Pass.
- Agility (item 11). The scheme is replaceable per account through ERC-1271, in one place, and the account owner controls it. Permit2 itself is immutable and has no admin, so no party can change how signatures are verified for others. The EOA path cannot be switched off by Permit2, only left behind by the account. Pass.
- Domain separation (item 3). The EIP-712 domain binds chain and contract, and the scheme is fixed by account type. Pass.
- Not applicable: hybrid verification, key registration, ZK verifiers, threshold custody, hardware-held keys, advanced protocols, and the implementation review, since the repository contains no post-quantum code.

## 6. Plan

| Horizon | Action | Owner |
|---|---|---|
| Immediate | None | Permit2 maintainers |
| Near term | For accounts holding significant balances, move control to a smart account whose validator can be replaced | Account owners, with their wallet provider |
| Dependent | Native account abstraction, so that an EOA's own key can be replaced | Ethereum core developers |

## 7. External dependencies

- Ethereum: native account abstraction (EIP-8141) for the EOA key itself.
- Wallets: delegates and smart accounts with replaceable validators.

## 8. Coverage

Reviewed: `src/` and `script/`. Not reviewed: `lib/` dependencies, tests, and the deployed bytecode against this commit.
