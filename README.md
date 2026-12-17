<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/hero-dark.svg">
  <source media="(prefers-color-scheme: light)" srcset="assets/hero-light.svg">
  <img alt="MCP Researcher overview showing 7 MCP directories scanned, 0 to 100 quality scoring, interactive offline HTML dashboard output, and persistent rule memory" src="assets/hero-light.svg" width="840">
</picture>

# MCP Researcher

**MCP Researcher turns a single prompt into a ranked, offline-ready Model Context Protocol report so AI engineers and solution architects stop manually auditing seven fragmented directories.**

[![License](https://img.shields.io/badge/license-MIT-blue.svg)](.codex-plugin/plugin.json)
[![CI](https://img.shields.io/github/actions/workflow/status/devttyac/mcp-researcher/e2e.yml?branch=main)](.github/workflows/e2e.yml)
[![Version](https://img.shields.io/badge/version-0.1.2-0F766E.svg)](.codex-plugin/plugin.json)
[![Quick Start](https://img.shields.io/badge/docs-quick%20start-brightgreen.svg)](#quick-start)

[Demo](#above-the-fold-demo) · [Quick Start](#quick-start) · [Architecture](#architecture) · [Security](SECURITY.md) · [Contributing](#contributing)

</div>

---

## Above-the-Fold Demo

![Terminal demo compiling sample research data into standalone HTML digest and deep-dive reports](assets/demo.gif)

*Caption: Compiling sample Digest and Deep-Dive payloads into self-contained, dark-and-light interactive HTML dashboards ready for offline inspection ([reproduce with `assets/demo.tape`](assets/demo.tape)).*

---

## Why MCP Researcher?

Evaluating the Model Context Protocol ecosystem manually requires checking seven separate directories and dozens of repository pages just to filter out forks, thin wrappers, and abandoned projects. MCP Researcher replaces that repetitive audit with a single Digest or Deep-Dive research prompt.

Instead of tracking scattered links and stale repositories across browser tabs, engineers and architects receive deduplicated servers scored from 0 to 100, flagged for abandonment, and compiled into a self-contained interactive dashboard and index. Every interactive run captures explicit user feedback as persistent rules so future reports improve without silent behavioral drift.

---

## Key Features

| Feature | What It Does | Why It Matters |
|---|---|---|
| **Seven-Directory Discovery** | Sweeps curated directories, semantic search leads, and official reference lists in one pass, deduplicating entries by canonical repository link. | Eliminates repetitive tab-switching across fragmented registries and removes duplicate forks before evaluation. |
| **Objective Quality Scoring** | Ranks each server from 0 to 100 using repository popularity, commit freshness, real install counts, and issue resolution health. | Surfaces actively maintained tools immediately instead of relying on directory placement or hype. |
| **Abandonment & Trust Flags** | Marks official reference servers, multi-source entries, trending releases, and repositories inactive for more than 12 months. | Prevents teams from building workflows on stale or unmaintained dependencies. |
| **Digest & Rotating Deep-Dive Modes** | Generates periodic ecosystem momentum digests or full category analyses across seven rotating technical domains. | Supports both continuous monitoring and targeted architecture selection for a specific stack. |
| **Self-Contained Interactive Dashboards** | Compiles sortable tables, category distributions, trend charts, and implementation pairings into standalone HTML files that work offline. | Delivers shareable, zero-dependency artifacts without hosting a web server or leaking external requests. |
| **Explicit Rule Feedback Loop** | Prompts for one feedback item after interactive runs and records concrete rules that apply automatically in future sessions. | Enforces team quality standards consistently across runs without hidden prompt drift. |

---

## Quick Start

Install the portable skill and compile a sample report in three verified steps (requires `git` and Python 3 standard library):

```bash
# 1. Clone the repository
git clone https://github.com/devttyac/mcp-researcher.git && cd mcp-researcher

# 2. Verify Python 3 is available (no third-party packages required for report builds)
python3 --version

# 3. Compile the bundled sample Digest payload into a standalone HTML dashboard
python3 scripts/build_report.py tests/fixtures/digest-sample.json ./outputs/sample-digest.html
```

Expected output:

```text
Written: ./outputs/sample-digest.html
```

Open `./outputs/sample-digest.html` in any browser to inspect the interactive table and charts offline.

To run the full research skill inside a compatible agent or Codex plugin workspace, point your skill configuration to the cloned directory containing `SKILL.md` and `.codex-plugin/plugin.json`, then trigger a Digest or Deep-Dive prompt:

- `"Create a daily MCP digest for new database servers"`
- `"Find MCP servers for browser testing and compare them"`
- `"Do a deep dive on infrastructure MCP servers"`

---

## Architecture

```mermaid
graph LR
  accDescr: End-to-end flow from research prompt and learnings.md rule memory across 7 MCP sources, deduplication and 0 to 100 scoring, build_report.py HTML compilation, offline HTML dashboard and vault MOC outputs, and the R-NNNN feedback loop.
  Prompt["Research Prompt"] --> Sources["7 MCP Sources"]
  Memory["Rule Memory learnings.md"] --> Sources
  Sources --> Score["Dedupe and 0-100 Score"]
  Score --> Builder["build_report.py + Templates"]
  Builder --> HTML["Offline HTML Dashboard"]
  Builder --> MOC["Vault MOC Note"]
  HTML --> Feedback["R-NNNN Feedback Loop"]
  Feedback --> Memory
```

*End-to-end flow from rule loading and seven-source discovery through 0–100 scoring, offline HTML compilation, index rotation, and interactive feedback capture.*

MCP Researcher separates discovery from HTML rendering so large dashboards never stream through the model:

1. **Rule Loading & Mode Detection (Step 0–1):** Reads `./learnings.md`, applies stored `R-NNNN` rules, detects interactive versus unattended execution (`SCHEDULED_RUN=true`), and selects **Digest** or **Deep-Dive** from prompt intent and `./outputs/MOC.md`.
2. **Seven-Source Sweep & Deduplication (Step 2):** Queries seven sources per `references/sources.md`, normalizes entries to canonical GitHub URLs, and deduplicates forks.
3. **Metrics, Flags & Scoring (Step 3–4):** Collects GitHub metrics and Smithery install counts, flags repositories inactive over 12 months as `⚠ Abandoned`, and computes a 0–100 Quality Score.
4. **Offline HTML Compilation & Indexing (Step 5–7):** Writes compact JSON to `/tmp/mcp-report-data.json` and runs `scripts/build_report.py` against `references/digest-template.html` or `references/deep-dive-template.html` into `./outputs/`, updating `./outputs/MOC.md`.
5. **Explicit Feedback Loop (Step 8–10):** Prompts once in interactive runs, records `R-NNNN` rules in `./learnings.md`, and checks pruning thresholds; unattended runs skip feedback steps.

<details>
<summary>Modes, Sources, Scoring, Scripts, Templates, and Rule-Feedback Reference</summary>

### Execution Modes & Category Rotation

- **Digest (`./outputs/YYYY-MM-DD Digest.html`):** Surfaces new and recently updated servers, aggregate stats, day-over-day additions, and implementation ideas.
- **Deep-Dive (`./outputs/YYYY-MM-DD [Category] Deep-Dive.html`):** Evaluates a full domain, rotating across seven categories tracked via `last_category` in `./outputs/MOC.md`:
  1. Databases & data stores
  2. Browser automation & web scraping
  3. File system & document processing
  4. Cloud & infrastructure
  5. Developer tools & IDE integration
  6. Communication & productivity
  7. AI & LLM tooling

### Seven Curated Sources (`references/sources.md`)

| Source | Role | Collection Method |
|---|---|---|
| `modelcontextprotocol/servers` | Official Anthropic reference implementations | `WebFetch` |
| `punkpeye/awesome-mcp-servers` | Comprehensive community-curated directory | `WebFetch` |
| Smithery (`smithery.ai`) | Install counts, tool definitions, category filters | `WebFetch` |
| Glama (`glama.ai/mcp/servers`) | Secondary searchable directory sweep | `WebFetch` |
| PulseMCP (`pulsemcp.com`) | Weekly new-server discovery digests | `WebFetch` |
| Exa (`mcp.exa.ai`) | Semantic sweep for unlisted servers | `web_search_exa` / `web_fetch_exa` |
| `mcpservers.org` | Recent additions and category browsing | `WebFetch` |

### Quality Score Formula & Flags (0–100)

| Component | Weight | Rule |
|---|---|---|
| Stars score | 40 pts | `min(log10(stars + 1) / log10(10000) * 40, 40)` |
| Freshness score | 30 pts | `max(30 - (days_since_commit / 365) * 30, 0)` |
| Install score | 20 pts | `min(log10(installs + 1) / log10(50000) * 20, 20)` |
| Issue health | 10 pts | `(closed_issues / total_issues) * 10` (`0` if unavailable) |

Quality badges applied in reports: `⚠ Abandoned` (last commit > 12 months ago), `✓ Official` (in `modelcontextprotocol/servers`), `★ Multi-source` (listed in 3+ directories), and `🔥 Trending` (added in past 7 days with > 100 stars).

### Repository Files & Rule Format

| Path | Purpose |
|---|---|
| `SKILL.md` | Authoritative 11-step skill workflow (Steps 0–10 and Step ERR) |
| `.codex-plugin/plugin.json` | Codex plugin manifest (`v0.1.2`, MIT license, default prompts) |
| `scripts/build_report.py` | CLI report compiler (`python3 scripts/build_report.py <data.json> <output.html>`) |
| `references/digest-template.html` | Standalone Digest HTML dashboard template |
| `references/deep-dive-template.html` | Standalone Deep-Dive HTML dashboard template |
| `references/sources.md` | Seven-source extraction, deduplication, and quality-flag rules |
| `learnings.md` | Public zero-rule template for `R-NNNN` rules (`critical_error`, `quality_improvement`, `user_preference`) |
| `./outputs/MOC.md` | Generated report index and `last_category` state |
| `tests/fixtures/digest-sample.json` | Sample Digest JSON fixture for offline build verification |
| `tests/fixtures/deep-dive-sample.json` | Sample Deep-Dive JSON fixture for offline build verification |

</details>

<details>
<summary>Engineering Safeguards</summary>

- **Zero-CDN Offline Rendering:** Both HTML templates inline styles, sorting/filtering logic, and vanilla HTML5 Canvas 2D charts with CSS `@media (prefers-color-scheme: dark)` theming, requiring zero external network calls.
- **Two-Step JSON-to-Script Build:** Writing compact JSON to `/tmp/mcp-report-data.json` and calling `scripts/build_report.py` prevents model stream idle timeouts during HTML generation.
- **Partial & Zero-Result Failure Reporting:** Partial failures proceed with `⚠️ COMPLETED WITH ERRORS` and logged `sourcing_errors`. Zero total results trigger Step ERR to write `./outputs/YYYY-MM-DD [Mode] FAILED.md` and update `./outputs/MOC.md`.
- **Rate-Limit & Lead Verification Guards:** Sweeps over 15 servers prioritize top star-count candidates for GitHub's ~60 unauthenticated requests/hour limit. Exa leads require confirmation against the repository (`mcp` in package name, README, or entrypoint).
- **Rule-Store Fail-Safes (`learnings.md`):** Malformed files warn once while preserving readable rules; conflicts prompt interactively or apply the newer rule when unattended; > 100 rules or > 2,000 lines prompts pruning without auto-deletion.

</details>

---

## FAQ

<details>
<summary>How does unattended scheduled execution differ from interactive runs?</summary>

When `SCHEDULED_RUN=true` or an automated routine invokes Digest or Deep-Dive mode with no human present, MCP Researcher skips opening the HTML file locally and skips Steps 8–10 (feedback prompts and rule creation). Outputs and any sourcing failures are still written to `./outputs/` and `./outputs/MOC.md`.

</details>

<details>
<summary>Does the skill modify learnings.md silently between runs?</summary>

No. The repository ships with a zero-rule public template (`learnings.md`). New `R-NNNN` rules are appended only after an interactive run when you provide concrete feedback, and pruning prompts at > 100 rules or > 2,000 lines never auto-delete existing rules.

</details>

<details>
<summary>Can I test HTML report generation without live network scraping?</summary>

Yes. Run `python3 scripts/build_report.py` against `tests/fixtures/digest-sample.json` or `tests/fixtures/deep-dive-sample.json` to verify Digest and Deep-Dive HTML compilation offline.

</details>

---

## Contributing

1. Fork the repository and create a feature branch (`git checkout -b feat/your-change`).
2. Run the repository end-to-end verification suite (`python3 -m pytest tests/e2e -v`).
3. Open a pull request against `main` describing your change and observed test results.

## License

MIT License (declared in [.codex-plugin/plugin.json](.codex-plugin/plugin.json)).

## Security

For vulnerability reporting and scope boundaries, read [SECURITY.md](SECURITY.md).
