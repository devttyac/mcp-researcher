<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/hero-dark.svg">
  <source media="(prefers-color-scheme: light)" srcset="assets/hero-light.svg">
  <img alt="MCP Researcher pipeline banner showing 7 curated sources, 0 to 100 quality scoring, offline HTML generation, and the learnings.md feedback loop" src="assets/hero-light.svg" width="840">
</picture>

# mcp-researcher

**`mcp-researcher` is a portable agent skill and Codex plugin for engineers and automated workflows. It discovers Model Context Protocol (MCP) servers across seven curated directories, computes a 0–100 Quality Score, and builds self-contained HTML reports with zero external CDN dependencies.**

[![License: MIT](https://img.shields.io/badge/license-MIT-0F766E.svg)](.codex-plugin/plugin.json)
[![Repo E2E Tests](https://github.com/devttyac/mcp-researcher/actions/workflows/e2e.yml/badge.svg?branch=main)](.github/workflows/e2e.yml)
[![Release](https://img.shields.io/github/v/release/devttyac/mcp-researcher)](https://github.com/devttyac/mcp-researcher/releases/tag/v0.1.2)
[![Python 3.12+](https://img.shields.io/badge/python-3.12+-4F46E5.svg)](#quick-start)

[Demo](#above-the-fold-demo) · [Why mcp-researcher?](#why-mcp-researcher) · [Quick Start](#quick-start) · [Architecture](#architecture) · [Contributing](#contributing)

</div>

---

## Above-the-Fold Demo

![Terminal demonstration compiling Digest and Deep-Dive sample fixtures into self-contained HTML reports using scripts/build_report.py](assets/demo.gif)

> Caption: Running `scripts/build_report.py` against the repository Digest and Deep-Dive JSON fixtures generates self-contained HTML reports offline via [`assets/demo.tape`](assets/demo.tape).

---

## Why mcp-researcher?

Evaluating Model Context Protocol servers across fragmented registries requires manual cross-checking of GitHub activity, install counts, and issue resolution. `mcp-researcher` standardizes discovery across seven sources, applies a deterministic 0–100 Quality Score, and flags abandoned repositories over twelve months old. Instead of streaming large HTML blocks through a language model, the skill writes compact JSON and delegates rendering to a Python standard-library builder that outputs offline HTML dashboards.

---

## Key Features

| Feature | What It Does | Why It Matters |
|---|---|---|
| **Two Research Modes** | Runs **Digest** sweeps for recent releases and **Deep-Dive** analyses across seven rotating categories | Separates daily ecosystem monitoring from comprehensive domain comparisons |
| **Seven-Source Discovery** | Cross-references `modelcontextprotocol/servers`, `awesome-mcp-servers`, Smithery, Glama, PulseMCP, Exa, and `mcpservers.org` | Reduces blind spots while deduplicating entries by canonical GitHub repository URL |
| **0–100 Quality Score** | Combines GitHub stars (40 pts), commit freshness (30 pts), Smithery installs (20 pts), and issue close ratio (10 pts) | Surfaces actively maintained servers and flags `⚠ Abandoned` repositories |
| **Offline HTML Reports** | Compiles self-contained HTML with native Canvas 2D charts, sortable tables, live search, and automatic dark/light CSS | Eliminates external CDN dependencies and renders cleanly inside any browser or local vault |
| **Explicit Rule Loop** | Reads [`learnings.md`](learnings.md) at startup and records user corrections as `R-NNNN` rules in interactive sessions | Improves future sweeps deterministically without hidden background state |
| **Portable Skill Layout** | Resolves all paths relative to [`SKILL.md`](SKILL.md) and exposes `.codex-plugin/plugin.json` at the package root | Runs identically from an installed skill directory, Codex plugin, or repository checkout |

---

## Quick Start

Generate a sample report locally using Python 3 and the included fixtures in three steps:

```bash
# 1. Clone the repository
git clone https://github.com/devttyac/mcp-researcher.git && cd mcp-researcher

# 2. Build an interactive Digest HTML report from the included fixture
python3 scripts/build_report.py tests/fixtures/digest-sample.json ./outputs/sample-digest.html

# 3. Run the repository end-to-end test suite (requires pytest)
python3 -m pytest tests/e2e -v
```

Expected output from step 2:

```text
Written: ./outputs/sample-digest.html
```

To invoke the skill inside a compatible agent runtime, place the package files in your skills or plugin directory and trigger `/mcp-researcher` or a natural-language prompt such as `"daily MCP digest"` or `"MCP deep dive on databases"`. Reproduce the terminal recording above with `vhs assets/demo.tape`.

---

## Architecture

```mermaid
graph LR
  accDescr: End-to-end MCP Researcher workflow from startup rules and directory sourcing through scoring, JSON serialization, HTML report compilation, and optional interactive feedback.
  Learn["Step 0: learnings.md"] --> Mode["Step 1: Mode Selection"]
  Mode --> Sources["Step 2: 7 Curated Sources"]
  Sources --> Score["Step 3–4: Stats & Quality Score"]
  Score --> JSON["Step 5a: Compact JSON"]
  JSON --> Builder["Step 5b: build_report.py"]
  Builder --> Output["Step 6: ./outputs/ HTML & MOC.md"]
  Output --> Feedback["Step 8–9: Feedback Rules"]
```

*Diagram caption: The workflow loads stored rules, gathers and scores server metadata from seven directories, writes compact JSON, compiles self-contained HTML via `scripts/build_report.py`, and records interactive feedback.*

1. **Rule loading and mode routing:** In Step 0, the agent detects interactive versus unattended execution (`SCHEDULED_RUN=true`) and loads active constraints from [`learnings.md`](learnings.md). Step 1 selects **Digest** or **Deep-Dive** mode based on the prompt or the category rotation in `./outputs/MOC.md`.
2. **Cross-directory sourcing and scoring:** Guided by [`references/sources.md`](references/sources.md), Step 2 queries up to seven MCP directories, deduplicates entries by GitHub URL, and logs source results. Steps 3–4 gather GitHub and Smithery metrics to compute the 0–100 Quality Score and assign status flags (`✓ Official`, `★ Multi-source`, `🔥 Trending`, `⚠ Abandoned`).
3. **Deterministic HTML compilation and indexing:** Instead of emitting raw markup from the model, Step 5 writes structured JSON to `/tmp/mcp-report-data.json` and executes [`scripts/build_report.py`](scripts/build_report.py) against [`references/digest-template.html`](references/digest-template.html) or [`references/deep-dive-template.html`](references/deep-dive-template.html). Step 6 writes the HTML file and appends an entry to `./outputs/MOC.md`. If zero servers return in Step 2, `Step ERR` writes a structured Markdown failure report instead of silently exiting.

<details>
<summary>Quality Score formula, source matrix, Deep-Dive categories, and package layout</summary>

### Quality Score Formula (0–100)

| Component | Max Weight | Formula | Primary Source |
|---|---|---|---|
| **Stars** | 40 pts | `min(log10(stars + 1) / log10(10000) * 40, 40)` | GitHub |
| **Freshness** | 30 pts | `max(30 - (days_since_commit / 365) * 30, 0)` | GitHub |
| **Installs** | 20 pts | `min(log10(installs + 1) / log10(50000) * 20, 20)` | Smithery |
| **Issue Health** | 10 pts | `(closed_issues / total_issues) * 10` (`0` if unavailable) | GitHub |

Score badge thresholds in [`scripts/build_report.py`](scripts/build_report.py): green (`80–100`), amber (`60–79`), orange (`40–59`), and red (`0–39`).

### Curated Source Matrix

| Source | Primary Strength | Access Mechanism |
|---|---|---|
| `modelcontextprotocol/servers` | Official reference implementations (`✓ Official`) | `WebFetch` |
| `punkpeye/awesome-mcp-servers` | Comprehensive categorized community list | `WebFetch` |
| `smithery.ai` | Real install counts and exposed tool definitions | `WebFetch` |
| `glama.ai/mcp/servers` | Secondary searchable directory sweep | `WebFetch` |
| `pulsemcp.com` | Weekly digests of newly added servers | `WebFetch` |
| `mcp.exa.ai` | Semantic sweep for unlisted servers | `web_search_exa` / `web_fetch_exa` |
| `mcpservers.org` | Recent additions and category browsing | `WebFetch` |

### Deep-Dive Category Rotation

Deep-Dive mode tracks `last_category` in `./outputs/MOC.md` YAML frontmatter across seven domains: `Databases & data stores`, `Browser automation & web scraping`, `File system & document processing`, `Cloud & infrastructure`, `Developer tools & IDE integration`, `Communication & productivity`, and `AI & LLM tooling`.

### Repository and Runtime Paths

| Path | Scope | Purpose |
|---|---|---|
| [`SKILL.md`](SKILL.md) | Runtime | Authoritative agent workflow, schemas, and mode rules |
| [`.codex-plugin/plugin.json`](.codex-plugin/plugin.json) | Runtime | Codex plugin manifest exposing `"skills": "./"` |
| [`implementation_guide.md`](implementation_guide.md) | Runtime | Setup checklist, troubleshooting, and automation guidance |
| [`learnings.md`](learnings.md) | Runtime | Zero-rule template for `R-NNNN` feedback constraints |
| [`references/`](references/sources.md) | Runtime | Directory sourcing rules plus Digest and Deep-Dive HTML templates |
| [`scripts/build_report.py`](scripts/build_report.py) | Runtime | Zero-dependency Python HTML report compiler |
| [`tests/e2e/`](tests/e2e/test_build_smoke.py) | Repo-only | Smoke, installed-copy portability, and dispatch contract tests |
| [`tests/fixtures/`](tests/fixtures/digest-sample.json) | Repo-only | Sample JSON payloads and dispatch prompts for offline testing |

</details>

---

## Validation & Package Contract

The GitHub Actions workflow at [`.github/workflows/e2e.yml`](.github/workflows/e2e.yml) runs `python -m pytest tests/e2e -v` on Python 3.12 for every push to `main`, pull request, and manual dispatch.

| Check | Test File | What It Verifies |
|---|---|---|
| **Report Build Smoke** | [`tests/e2e/test_build_smoke.py`](tests/e2e/test_build_smoke.py) | Compiles both `digest-sample.json` and `deep-dive-sample.json` into HTML and verifies expected fixture fields |
| **Installed-Copy Portability** | [`tests/e2e/test_installed_copy.py`](tests/e2e/test_installed_copy.py) | Copies runtime files to a temporary directory outside the repo and executes `build_report.py` cleanly |
| **Dispatch Contract** | [`tests/e2e/test_agent_dispatch_contract.py`](tests/e2e/test_agent_dispatch_contract.py) | Confirms `SKILL.md` path-resolution rules, prompt triggers, and `.codex-plugin/plugin.json` metadata |

---

## FAQ

<details>
<summary>Does mcp-researcher require external Python packages or network CDNs to build HTML reports?</summary>

No. [`scripts/build_report.py`](scripts/build_report.py) uses only the Python 3 standard library (`json`, `math`, `os`, `sys`, `pathlib`), and the templates in `references/` use inline CSS and native HTML5 Canvas 2D JavaScript without external CDN requests. `pytest` is required only to run the `tests/e2e/` validation suite.

</details>

<details>
<summary>How does the skill behave in unattended or scheduled runs?</summary>

When `SCHEDULED_RUN=true` is set or an external routine invokes `Digest` or `Deep-Dive` non-interactively, Step 0 skips Steps 8–10 so the run never stalls waiting for feedback. If all seven directories return zero servers, `Step ERR` writes a Markdown failure log under `./outputs/` and updates `./outputs/MOC.md`. The package ships no built-in scheduler; external automation wraps it as needed.

</details>

<details>
<summary>Are tests and fixtures included in the runtime release zip?</summary>

No. The release package bundles only the runtime skill files (`.codex-plugin/plugin.json`, [`SKILL.md`](SKILL.md), [`implementation_guide.md`](implementation_guide.md), [`learnings.md`](learnings.md), `references/`, and `scripts/`). Validation assets under `tests/e2e/` and `tests/fixtures/` remain repository-only and are verified before release. See [`CHANGELOG.md`](CHANGELOG.md) for release history.

</details>

---

## Contributing

1. Fork the repository and create a branch from `main` (`git checkout -b feat/your-change`).
2. Keep all runtime paths relative to [`SKILL.md`](SKILL.md) and verify changes with `python3 -m pytest tests/e2e -v`.
3. Open a pull request describing the change, updated templates or rules, and observed test results.

## License

Released under the MIT License as declared in [`.codex-plugin/plugin.json`](.codex-plugin/plugin.json).
