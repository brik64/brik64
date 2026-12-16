# Repository settings

This page records the About values for the repository.

## About

| Field | Value |
| --- | --- |
| Description | BRIK64 is Software Logic Evidence Infrastructure. It turns requirements and code into structured logic blueprints so teams can inspect critical rules and missing evidence before release. The product flow is Import → Structure → Govern → Promote. Public docs: <https://docs.brik64.tech> |
| Homepage | [https://brik64.tech](https://brik64.tech) |
| Topics | `ai-agents` `brik64` `cli` `developer-tools` `formal-methods` `mcp` `sdk` `software-evidence` |

## Social image

GitHub asks for 1280 by 640 pixels in Settings, then General, in the social image control. The only image in this repository is [brand/github-readme-banner.png](../brand/github-readme-banner.png). It is 1500 by 500 pixels.

## Releases

The private build produces the five CLI archives. For v0.1.9 the [signing workflow](https://github.com/brik64/brik64/blob/911b6e810a25a3affa5287b2d08ed2b368bf5331/.github/workflows/sign-v019.yml) checked the pinned SHA-256 manifest and signed it and the archives with Sigstore. The [native checks](https://github.com/brik64/brik64/blob/f3c5c928c93a33db401b134c1737795c0fd4bc82/.github/workflows/native-v019.yml) exercised installation, rollback to v0.1.8 and upgrade. Both workflows used temporary draft links and were retired after the run. The signed workflow revision and the package source revision are distinct. Generated note categories use [.github/release.yml](../.github/release.yml). Labels are listed in [ISSUE_LABELS.md](../.github/ISSUE_LABELS.md).
