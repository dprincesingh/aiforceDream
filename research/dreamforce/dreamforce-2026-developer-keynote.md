# Dreamforce 2026: developer keynote

- Main source: Salesforce Ben, "Developer Features and Announcements from Dreamforce '26" (Peter Chittum, published 2026-09-18, updated 2026-09-22)
  https://www.salesforceben.com/developer-features-and-announcements-from-dreamforce-26/ (checked 2026-12-19)
- This is a **third-party recap** (source tier 2–5), so every item is `Needs verification` until it appears in Salesforce developer docs or release notes.

## AI-assisted development
| ID | Feature | What it is | Status / timing as reported |
|---|---|---|---|
| DFDEV-01 | **Salesforce Plugin for Claude Code** | Claude Code plugin with pre-built Salesforce features; install once to get Salesforce project context | Not stated |
| DFDEV-02 | Salesforce **MCP Plugin for Claude Code** | MCP-based plugin for Claude Code | Roadmap: "Winter '27" |
| DFDEV-03 | OpenAI Codex plugin | Codex plugin | Roadmap: Salesforce "projecting Spring '27" |
| DFDEV-04 | **Agentforce Vibes free tier** (Developer Edition) | Free tier is back: 50 requests or 1M tokens per day, whichever comes first, resets daily | Live (restored just before Dreamforce) |
| DFDEV-05 | Agentforce Vibes: governance for tools and skills | Admin control over the tools and skills Vibes can use | Roadmap: Spring '27 |
| DFDEV-06 | Agentforce Vibes in Slack, more languages, third-party agents and local LLMs | Broader agent choice | Roadmap: no date |
| DFDEV-07 | Lifecycle Center | Coordinates many agents across the software delivery lifecycle (tickets, work items) | Not stated |

## UI and apps
| ID | Feature | What it is | Status / timing as reported |
|---|---|---|---|
| DFDEV-08 | **Headless Experience Layer (HXL)** | JSON description of a UI that the host surface (Slack, Claude, …) renders; uses the MCP Apps standard. Playground: headlessexperiencelayer.com | Beta (per the official post, DF26-12) |
| DFDEV-09 | Multi-framework apps | React apps on Salesforce; Angular "coming to your org in Winter '27". Sample repo: github.com/trailheadapps/multiframework-recipes | React: not stated; Angular: Winter '27 |
| DFDEV-10 | Micro-frontends | A single React/Angular component placed on a Salesforce page (not a whole separate app) | Not stated |
| DFDEV-11 | UI Data SDK | Framework-neutral SDK for Salesforce data that handles security such as CSRF | In progress |
| DFDEV-12 | Vue support | Vue for multi-framework apps | "On the horizon" |

## Apex
| ID | Feature | What it is | Status / timing as reported |
|---|---|---|---|
| DFDEV-13 | `runRelevantTests` | Run only the Apex tests that relate to your change | Beta |
| DFDEV-14 | Apex elastic limits | Elastic governor limits, now also in sandboxes | Beta |
| DFDEV-15 | Heap size increase | Larger Apex heap | Not stated |
| DFDEV-16 | `Cursor` + Data 360 | Apex Cursor can query Data 360 (warning: could be expensive) | Not stated |

### Other recaps (leads only, not confirmed)
Other blogs mention these items. Each needs an official source before it goes in the tracker:
- **Agent Script**: agents defined in a source file (instructions, variables, transitions, actions), edited in VS Code and kept in an SFDX project; Agentforce DX runs repeated test cases.
  Lead: https://mindblaze.ai/blog/dreamforce-2026-for-developers/
- Apex integration tests with real callouts (developer preview), Apex Symbol API (beta), SOQL `FORMULA()` function (beta).
  Lead: https://aquiva.com/blog/dreamforce-2026-developer-keynote

## Top picks to try in this org
1. **Agentforce Vibes free tier** (DFDEV-04): available now in a Developer Edition org.
2. **Agent Script + Agentforce DX**: retrieve `SalesRep` as source and see if it comes down as Agent Script.
3. **Custom Scorers API / conversation testing**: build a test loop for SalesRep.
4. **Salesforce Plugin for Claude Code** (DFDEV-01): fits this workspace directly.
5. **HXL playground**: render an Account Health widget outside Salesforce.
