# Security

This project is a thin wrapper around third-party software. The only sensitive thing
it does is **download a prebuilt Tectonic binary** (via `setup.sh`) and run it. This
document explains exactly how that download is hardened — and how to skip the script
entirely if you'd rather not run it.

## Supply-chain hardening (what `setup.sh` does)

1. **Pinned version, not "latest."** `setup.sh` installs one specific, known-good
   Tectonic release (`VERSION` at the top of the script). The artifact is therefore
   deterministic and auditable, not a moving target.
2. **SHA-256 checksum verification.** The downloaded `.tar.gz` is hashed and compared
   against a per-platform SHA-256 pinned in the script (taken from the official GitHub
   release metadata). Verification happens **before** the archive is extracted or the
   binary is ever made executable. A mismatch aborts the install — nothing is written.
3. **Transport security.** The download is HTTPS-only (`--proto '=https'`),
   TLS 1.2+ (`--tlsv1.2`), and uses `--fail` (so an error page is never mistaken for a
   binary), plus retries and connect/transfer timeouts.
4. **Isolated extraction.** The archive is unpacked into a temporary directory — never
   straight into `.tools/`. Only the single expected `tectonic` file is then placed
   with `install -m 0755`, which avoids trusting arbitrary paths inside the archive.
5. **Dependency preflight.** Required commands (`curl`, `tar`, a SHA-256 tool, …) are
   checked up front, so a missing tool fails with a clear message instead of a
   confusing mid-run error.
6. **Strict shell, no dynamic code.** Both scripts run under `set -euo pipefail` with
   quoted expansions. There is no `eval`, no command substitution of untrusted input,
   and no use of network-derived data as shell code.
7. **Nothing bundled or committed.** The binary lives in the git-ignored `.tools/`
   directory; this repository redistributes no third-party binaries.

## Verify it yourself

Don't want to take the script's word for it? Either:

- **Check the hash by hand.** Download the asset from the
  [Tectonic releases page](https://github.com/tectonic-typesetting/tectonic/releases),
  run `shasum -a 256 <file>` (macOS) or `sha256sum <file>` (Linux), and compare it to
  the value pinned for your platform in `setup.sh`.
- **Skip `setup.sh` completely.** Follow **Manual setup** in `README.md` to install
  Tectonic via your own package manager or a hand-downloaded binary. You get the same
  result without running any script from this repo.

## Upgrading Tectonic safely

To move to a newer Tectonic release: bump `VERSION` in `setup.sh`, then refresh the
per-platform `sha` values from the new release's metadata. You can read the official
SHA-256 digests from the GitHub API, e.g.:

```sh
curl -fsSL "https://api.github.com/repos/tectonic-typesetting/tectonic/releases/tags/tectonic@<VERSION>" \
  | grep -E '"name"|"digest"'
```

Never bump the version without updating the checksums — the verification is only as
good as the pinned hashes.

## Third-party software

Tectonic and the TeX/LaTeX ecosystem are **not** maintained by this project; we only
orchestrate them. Their security is the responsibility of their respective upstreams.
This harness is provided "as is", without warranty of any kind (see `LICENSE`).

## Reporting an issue

Found a problem with the scripts or this guidance? Please open an issue on the
repository. For anything you'd prefer not to disclose publicly, note that in the issue
and we'll arrange a private channel.
