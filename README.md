# Post-Quantum Exposure Checker

A post-quantum exposure assessment for codebases and infrastructure, built by [Certora](https://www.certora.com) after NSA Cybersecurity Advisory PP-26-4956 (December 2026).

It inventories the public-key cryptography a system depends on, rates what matters and writes a migration report. It covers blockchain systems (EVM, Solana, Move, Bitcoin, bridges, ZK verifiers, custody), conventional ones (TLS, PKI, SSH, VPN, code signing, identity, hardware-held keys), and protocols such as PSI, PIR, MPC and homomorphic encryption.

The methodology is plain Markdown in [`pqc-exposure-check/`](pqc-exposure-check/), in the Agent Skills layout: a core file, [`SKILL.md`](pqc-exposure-check/SKILL.md), longer checklists in `references/`, and a search script in `scripts/`. An AI coding agent can run it as a skill, and a person can follow it by hand.

## Run it

Paste one prompt into your agent, from the root of the code you want assessed:

```
Clone https://github.com/Certora/PostQuantumExposureChecker into a temporary directory, read pqc-exposure-check/SKILL.md there, and run the assessment on this codebase
```

It works the same for infrastructure. End the prompt with, for example, "on our TLS, SSH and code-signing setup, configs are in infra/".

To keep it installed, copy the `pqc-exposure-check` folder into your agent's skills directory and ask for a "PQC exposure check". Claude Code reads `~/.claude/skills`. Codex, Cursor, Gemini CLI and OpenCode read `~/.agents/skills`. Other agents: check their documentation.

To run only the search step yourself:

```
bash pqc-exposure-check/scripts/sweep.sh path/to/code
bash pqc-exposure-check/scripts/sweep.sh --exclude lib path/to/code   # skip vendored code, e.g. Foundry's lib/
```

The sweep searches files listed in `.gitignore` as well, ends with a summary, and exits with status 2 if the path does not exist or a search fails. Hits are leads, not findings.

## What a run does

1. Refreshes the background, since the facts around the advisory are still moving. Without web access it says so at the top of the report.
2. Builds an inventory: a search sweep followed by a coverage checklist.
3. Classifies each dependency and rates it.
4. Runs a design review and, where they apply, reviews of post-quantum implementations, hardware-held keys and advanced protocols.
5. Writes a report (`pqc-exposure-report.md`) with findings, a plan and a statement of what was and was not reviewed.

A sample report is in [`examples/permit2.md`](examples/permit2.md).

## How findings are rated

The results behind the advisory have not been published, so the assessment reports exposure, not vulnerability, and keeps two kinds of finding apart:

- Defects are wrong whether or not any algorithm is broken, for example a hybrid check that accepts either signature. They are rated as in any audit.
- Exposure is correct code that depends on a flagged algorithm, with no public attack against it. Its rating is a migration priority and is capped at High while no break is public.

Exposure inherited from the platform, such as an EOA's own key verified through `ecrecover`, is Informational and reported once. Only dependencies a component adds itself, such as its own signer set, verifier or trusted setup, are rated higher. Confidentiality is rated on how long the data must stay secret. See section 6.2.

## Limitations

- This is an exposure assessment. It does not replace a security audit and does not establish that any system is or is not exploitable.
- The background section is dated and ages quickly. It is refreshed on each run, but the files themselves should be updated as events develop.
- Some checks rest on recent preprints that have not been peer reviewed. They are marked as such in the text.
- The search sweep produces leads, not findings. Each hit has to be confirmed by reading the code, and an empty result does not show that nothing is there.
- Coverage depends on what the assessor is given. Deployed bytecode, vendor systems and hardware are assessed only as far as the available material allows.
- The one sample report covers a system with inherited exposure only.

## License

MIT. See [LICENSE](LICENSE).
