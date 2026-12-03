# FAQ

## What is this repository?

The showcase for the BRIK64 command line tool. BRIK64 is Software Logic Evidence Infrastructure. The command source is not stored here.

## Does validate send my file to a host?

No. `validate` reads the file on this machine and does not send it anywhere.

## Does validate run the rules?

No. `Accepted.` means the description is well formed. The command does not run the rules, and it does not compare edge case expected values with a computed result.

## Does login contact a host?

No. `login` stores a credential on this machine. It does not print the token.

## Where is the credential stored?

In `credentials.json` under `~/.brik64`, or under the directory in `BRIK64_HOME`. The directory and the file are restricted to the current user. See [Configuration](configuration.md).

## How do I remove the credential?

Run `brik64 logout`. The command removes the credential file. If none was stored, it says so and exits 0.

## Where do I download a binary?

CLI binaries are published on [GitHub Releases](https://github.com/brik64/brik64/releases). `./install/install.sh` and `./install/install.ps1` download the archive for your platform and verify it against `SHA256SUMS.txt`. npm, Homebrew, and SDK URLs remain placeholders marked `TEMPORARY` in [LINKS.md](LINKS.md).

## Where are the SDK packages?

They are not in this repository. Install lines in [sdk/README.md](../sdk/README.md) are placeholders. <!-- TEMP -->

## What are the plans?

Free, Pro, and Enterprise. Paid plans add hash-signed evidence receipts, a verifiable hash for each compiled artifact. This repository does not list prices. Other differences between the plans are not stated here. <!-- TEMP --> See [Plans](plans.md).

## What license applies?

The BRIK64 Commercial License. BRIK64 Inc. (Delaware). All rights reserved. No use, copy, modify, or distribute without a written commercial agreement. Documentation is viewable only. The text is a draft pending Comandante legal review. See [LICENSE](../LICENSE).

## How do I report a security issue?

Email [contact@brik64.tech](mailto:contact@brik64.tech). Do not file a public issue for a vulnerability. See [SECURITY.md](../.github/SECURITY.md).

## Which language are the pages written in?

English.
