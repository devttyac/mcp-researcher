<div align="center">

# mcp-researcher

[![Repo E2E Tests](https://img.shields.io/github/actions/workflow/status/devttyac/mcp-researcher/e2e.yml?branch=main&label=Repo%20E2E%20Tests&style=flat-square)](.github/workflows/e2e.yml)
[![Version](https://img.shields.io/badge/version-v0.1.2-0369A1?style=flat-square)](CHANGELOG.md)
[![Python](https://img.shields.io/badge/python-3.12%2B-047857?style=flat-square)](scripts/build_report.py)
[![License: MIT](https://img.shields.io/badge/license-MIT-0369A1?style=flat-square)](.codex-plugin/plugin.json)

[Why](#why-mcp-researcher) · [What You Get](#what-you-get) · [Quick Start](#quick-start) · [Architecture](#architecture) · [Security](SECURITY.md)

Stop auditing seven MCP directories by hand — `mcp-researcher` sweeps them for you, filters out forks and abandoned repos, and compiles a scored offline HTML report.

</div>

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/hero-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="assets/hero-light.svg">
    <img alt="MCP Researcher horizontal convergence diagram showing 7 curated MCP directories flowing into fork deduplication and 0-100 weighted scoring to generate self-contained offline HTML reports and MOC.md" src="assets/hero-light.svg" width="840">
  </picture>
</p>

> [!NOTE]
> **Package Scope:** `mcp-researcher` (`v0.1.2`) is an **AI agent skill and Codex plugin** ([SKILL.md](SKILL.md), [.codex-plugin/plugin.json](.codex-plugin/plugin.json)), not an MCP server itself. It consumes `WebFetch` and an optional Exa MCP connector (`web_search_exa`, `web_fetch_exa`) to evaluate third-party MCP servers.

## Why mcp-researcher?

Evaluating Model Context Protocol servers across fragmented registries forces repeated manual checks. `mcp-researcher` consolidates discovery, deduplication, and scoring into one repeatable workflow.

| Manual Sweep | mcp-researcher |
|---|---|
| Open seven directories separately and track updates by hand. | Queries seven curated sources in one pass and cross-references listings. |
| Compare duplicate entries, forks, and stale repositories manually. | Normalizes by canonical GitHub URL, strips forks, and flags inactive repos. |
| Rely on raw star counts without commit recency or install context. | Ranks every server on a 0–100 score across stars, recency, installs, and issues. |
| Paste links into static notes that go stale immediately. | Compiles a searchable, sortable offline HTML report and updates a local index. |

## What You Get

<table>
  <tr>
    <td width="50%"><strong>Digest &amp; Deep-Dive Reports</strong><br>Track recent ecosystem momentum or rotate through seven domain categories in ranked HTML.</td>
    <td width="50%"><strong>Composite 0–100 Quality Scores</strong><br>Compare servers by stars, commit recency, installs, and issue resolution with status flags.</td>
  </tr>
  <tr>
    <td width="50%"><strong>Zero-CDN Interactive Dashboards</strong><br>Filter live, sort columns, and inspect Canvas 2D charts offline with dark/light theme support.</td>
    <td width="50%"><strong>Explicit Rule Memory</strong><br>Save approved preferences and error guards as versioned rules without silent edits between runs.</td>
  </tr>
</table>

## Quick Start

Compile a verified sample report locally in three steps using Python 3 standard library only:

1. Clone the repository:

```bash
git clone https://github.com/devttyac/mcp-researcher.git && cd mcp-researcher
```

2. Confirm Python 3 is installed (CI validates on Python 3.12):

```bash
python3 --version
```

3. Build the sample Digest dashboard from the included fixture:

```bash
python3 scripts/build_report.py tests/fixtures/digest-sample.json ./outputs/sample-digest.html
```

Expected output: `Written: ./outputs/sample-digest.html` (for a Deep-Dive sample, run `python3 scripts/build_report.py tests/fixtures/deep-dive-sample.json ./outputs/sample-deep-dive.html`).

To run live directory research as an agent skill, invoke `/mcp-researcher` or prompt the Codex plugin ([.codex-plugin/plugin.json](.codex-plugin/plugin.json)) with a request such as `"Create a daily MCP digest for new database servers"` or `"Do a deep dive on infrastructure MCP servers"`.

<p align="center">
  <img src="assets/demo.gif" alt="Terminal demo running build_report.py against digest and deep-dive JSON fixtures to generate offline HTML reports" width="840">
</p>

## Architecture

```mermaid
flowchart LR
  accTitle: MCP Researcher Pipeline and Approval Gate
  accDescr: Data flows from 7 MCP directories via WebFetch and optional Exa into fork deduplication, 0-100 quality scoring, and stdlib build_report.py rendering to produce offline HTML and MOC.md, with an interactive-only conditional prompt and explicit approval gate before writing R-NNNN entries to learnings.md.

  S["7 Sources (WebFetch + opt. Exa)"] --> D["Normalize & Dedup Forks"]
  D --> Q["0-100 Score & Flags"]
  Q --> B["build_report.py (stdlib)"]
  B --> O["Offline HTML + MOC.md"]
  O -.->|"Interactive Only"| P["Prompt User (Interactive Only)"]
  P --> G{"Explicit Approval Gate"}
  G -->|"Approved"| L["learnings.md (R-NNNN)"]
```

`mcp-researcher` separates data collection from HTML generation to prevent large template strings from passing through model output streams:

1. **Two-Step Offline Compilation:** Following [SKILL.md](SKILL.md), the agent collects and scores directory entries into `/tmp/mcp-report-data.json`, then executes [scripts/build_report.py](scripts/build_report.py) (Python 3 stdlib only) to inject that payload into [references/digest-template.html](references/digest-template.html) or [references/deep-dive-template.html](references/deep-dive-template.html).
2. **Explicit Rule Gate (`learnings.md`):** At Step 0, the skill loads [learnings.md](learnings.md) (shipped at `rule_count: 0`). In interactive runs, Steps 8–9 prompt once after report delivery to append user-approved `R-NNNN` rules (`critical_error`, `quality_improvement`, `user_preference`). When rules exceed 100 entries or 2,000 lines, Step 10 prompts for manual pruning without auto-deleting. Setting `SCHEDULED_RUN=true` skips local `open` and Steps 8–10.

<details>
<summary>Sources &amp; 0–100 Scoring Model</summary>

`references/sources.md` ([references/sources.md](references/sources.md)) defines seven curated sources, normalized by canonical GitHub URL with forks removed:

| Source | Role |
|---|---|
| `modelcontextprotocol/servers` | Official reference implementations (`✓ Official`) |
| `punkpeye/awesome-mcp-servers` | Broad community directory and recent commit diffs |
| Smithery (`smithery.ai`) | Install counts, category tags, and exposed tool metadata |
| Glama (`glama.ai/mcp/servers`) | Secondary keyword sweep |
| PulseMCP (`pulsemcp.com`) | Weekly digest discovery for recent additions |
| Exa (`web_search_exa`, `web_fetch_exa`) | Optional MCP connector; leads verified against GitHub |
| `mcpservers.org` | Recent additions and category browsing |

**Composite 0–100 Quality Score:**
- **Stars (40 pts):** Log-normalized to 10,000 stars (`min(log10(stars + 1) / log10(10000) * 40, 40)`).
- **Freshness (30 pts):** 365-day linear decay (`max(30 - (days_since_commit / 365) * 30, 0)`).
- **Installs (20 pts):** Log-normalized to 50,000 installs (`min(log10(installs + 1) / log10(50000) * 20, 20)`).
- **Issue Health (10 pts):** Closed-to-total ratio (`closed_issues / total_issues * 10`, `0` if unavailable).

**Quality Flags:** `⚠ Abandoned` (>12 months since commit), `✓ Official` (`modelcontextprotocol/servers`), `★ Multi-source` (listed in 3+ directories), and `🔥 Trending` (added <7 days ago and >100 stars).

</details>

<details>
<summary>Modes, Unattended Runs &amp; CLI / Skill Surface</summary>

| Artifact / Setting | Behavior |
|---|---|
| Digest report | Writes `./outputs/YYYY-MM-DD Digest.html` tracking recent releases and momentum. |
| Deep-Dive report | Writes `./outputs/YYYY-MM-DD [Category] Deep-Dive.html`, rotating across 7 categories via `last_category` in `./outputs/MOC.md`. |
| Deep-Dive rotation | Databases & data stores -> Browser automation & web scraping -> File system & document processing -> Cloud & infrastructure -> Developer tools & IDE integration -> Communication & productivity -> AI & LLM tooling. |
| Failure & partial logs | Writes `./outputs/YYYY-MM-DD [Mode] FAILED.md` on zero-result runs (`Step ERR`); partial failures set `COMPLETED WITH ERRORS` and record `sourcing_errors`. |
| `build_report.py` CLI | `python3 scripts/build_report.py <data.json> <output.html>` (relative paths in [SKILL.md](SKILL.md) resolve from the skill root). |
| `SCHEDULED_RUN=true` | Skips local `open` and interactive Steps 8–10; no scheduler, cron job, or daemon ships in this package. |

</details>

<details>
<summary>Verification &amp; Tests</summary>

The repository includes fixture-driven end-to-end tests validated in GitHub Actions ([.github/workflows/e2e.yml](.github/workflows/e2e.yml), `Repo E2E Tests`, Python `3.12`):

```bash
pip install pytest && python -m pytest tests/e2e -v
```

</details>

## Security & Privacy

See [SECURITY.md](SECURITY.md) for supported versions and private vulnerability reporting guidelines (synthetic test vectors only via GitHub Private Vulnerability Reporting).

- **Offline Self-Contained Rendering:** Compiled reports use vanilla HTML5 Canvas 2D charts and `@media (prefers-color-scheme: dark)` styles with zero external CDN, script, or font requests.
- **No Silent Learning or Background Daemons:** [learnings.md](learnings.md) ships empty (`rule_count: 0`) and updates only after explicit user confirmation; the repository ships no scheduler, cron entry, or daemon.
- **In-Scope Security Boundaries ([SECURITY.md](SECURITY.md)):** Report HTML/script injection in compiled dashboards, unsafe file writes or path traversal via report paths, prompt-injection or rule-tampering vectors targeting [learnings.md](learnings.md), or unexpected external network requests introduced into generated reports.

## Contributing

Contributions are welcome for additional directory integrations, scoring improvements, and HTML report templates. Before opening a pull request, run the end-to-end test suite:

```bash
pip install pytest && python -m pytest tests/e2e -v
```

## License

Released under the **MIT License** as declared in [.codex-plugin/plugin.json](.codex-plugin/plugin.json). Review [SECURITY.md](SECURITY.md) for vulnerability disclosure and [CHANGELOG.md](CHANGELOG.md) for release history.

<!-- readme-craft:style=agent-workbench palette=cobalt-emerald layout=centered-workbench diagram=convergence-strip-mermaid -->
