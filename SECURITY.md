# Security Policy

## Supported Versions

Security updates apply to the latest state on the `main` branch (`v0.1.2`).

| Version / Branch | Supported |
|---|---|
| `main` (latest / `v0.1.2`) | Yes |
| Older commits | No |

---

## Reporting a Vulnerability

Report vulnerabilities privately using **GitHub Private Vulnerability Reporting** (`Security` -> `Advisories` -> `Report a vulnerability`). Do not disclose security issues in public issues or pull requests.

- **Synthetic test vectors only:** Reproduce reports using minimal, synthetic JSON fixtures or mock directory entries. Never include real API keys, private vault files, or personal browsing/session data.
- Provide the exact reproduction command (for example `python3 scripts/build_report.py <fixture.json> <output.html>`), expected safety boundary, and observed HTML/file output.

---

## In-Scope Security Issues

- HTML or script injection (XSS) in compiled dashboards produced by `scripts/build_report.py`, `references/digest-template.html`, or `references/deep-dive-template.html` when processing untrusted repository metadata.
- Path traversal or unsafe file writes via output, template, or index paths in `scripts/build_report.py` or `SKILL.md` workflows.
- Prompt-injection or rule-tampering vectors where scraped external directory text manipulates `./learnings.md` (`R-NNNN` rules) or `SKILL.md` execution flow.
- Unexpected external network requests or CDN dependencies introduced into generated offline HTML reports.

---

## Out of Scope

- Availability, rate limits, or upstream content moderation of external MCP directories, GitHub, Smithery, Glama, PulseMCP, or Exa.
- Vulnerabilities inside third-party MCP servers discovered or listed in generated reports.
- Local browser or host OS misconfigurations outside this repository's scripts and templates.
