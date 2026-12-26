# CLAUDE.md — aiforce

Research and hands-on workspace for tracking **what's new from Dreamforce and Salesforce Agentforce**,
so a Salesforce developer can learn each new feature and try it **before** it becomes mainstream.

Two parts:
1. **Research**: find, check and write down new announcements (Dreamforce keynotes, release notes, blogs).
2. **Hands-on**: try promising features in the connected Developer org (`aiforce`) and record what really works.

---

## 1. Environment

| Item | Value |
|---|---|
| Project type | Salesforce DX (`sfdx-project.json`, package dir `force-app`) |
| Source API version | **68.0** |
| Default org alias | `aiforce` (set in `.sf/config.json`) |
| Org edition | Developer Edition, Agentforce-enabled (`*.develop.my.salesforce.com`) |
| CLI | `sf` (Salesforce CLI v2). An update is available: `sf update` |
| Tooling | ESLint, Prettier (incl. Apex plugin), Jest (`sfdx-lwc-jest`), Husky pre-commit |

Do **not** write the org username, instance URL, access tokens or org ID into research notes or shared files.

### Org contents at setup (2026-12-19)
The local `force-app/` folder is **empty**: everything below lives only in the org. Retrieve it before editing.

| Type | Name(s) | Notes |
|---|---|---|
| Agent (`Bot` / `BotDefinition`) | `SalesRep` | Type `InternalCopilot` (employee-facing Agentforce agent) |
| Agent planner (`GenAiPlannerBundle`) | `SalesRep_v1` … `SalesRep_v5` | 5 versions of the agent's planner |
| Apex | `AccountHealthAction`, `AccountHealthActionTest`, `AccountFollowUpAction`, `AccountHealthController` | Probably invocable actions used by the agent, plus a controller for the LWC |
| LWC | `accountHealthBoard` | Account health UI |
| Flow | `sfdc_default_ReportExport_Protection_Flow` | Salesforce default, not custom |
| Prompt templates / custom GenAi plugins & functions | none | |

Retrieve the existing work:
```bash
sf project retrieve start -m "Bot:SalesRep" -m "GenAiPlannerBundle" -m "ApexClass:AccountHealth*" \
  -m "ApexClass:AccountFollowUpAction" -m "LightningComponentBundle:accountHealthBoard"
```

### Common commands
```bash
sf org display                                     # confirm connection (do not paste the output into notes)
sf org open                                        # open the org in a browser
sf project deploy start -d force-app               # deploy local source
sf project retrieve start -x manifest/package.xml  # retrieve by manifest
sf apex run test -l RunLocalTests -w 10            # run Apex tests
sf org list metadata -m <Type>                     # discover metadata, e.g. GenAiPlannerBundle, GenAiFunction
sf agent preview / sf agent test run               # Agentforce DX commands, for trying agents
npm run lint && npm run test:unit                  # LWC lint and Jest tests
```

---

## 2. Research workflow

### Current focus
- **Dreamforce 2026**: keynote and session announcements.
- **Spring '27 release**: what has actually shipped or is in preview (release notes, pre-release org).
- For each Dreamforce announcement, check whether it ships in Spring '27 or later.


### Goal
For every Dreamforce / Agentforce update, answer:
1. **What is it?** (feature name, product area)
2. **Status:** GA / Beta / Pilot / Roadmap ("forward-looking") / Announced only
3. **Release:** e.g. Spring '27, Summer '27, or a date
4. **Developer impact:** new metadata types, APIs, Apex, LWC, CLI commands, limits, licences
5. **Can I try it now?** In a Developer org, a scratch org feature flag, or not yet
6. **Priority for me:** High / Medium / Low, and why

### Sources (most reliable first)
1. Official **Release Notes** (help.salesforce.com) and **Developer docs** (developer.salesforce.com)
2. **Salesforce Developers Blog**, **Admin blog**, official **Salesforce Newsroom / press releases**
3. **Dreamforce keynote and session** recordings (Salesforce+)
4. Trailhead modules, Trailblazer Community, the **IdeaExchange**
5. Community blogs, YouTube, LinkedIn: use only for leads and check them against 1–3

### Rules for accuracy
- **Every finding needs a source URL and the date it was checked.** No source, no entry.
- Keep **announced** separate from **shipped**. Keynote "vision" features are often roadmap only. Mark them `Roadmap` until release notes confirm them.
- Product names change often (e.g. Einstein Copilot became Agentforce). Write down old and new names.
- If sources disagree, record both and mark the entry `Needs verification`.
- Do not guess release dates, prices or licence names.

### Folder layout
```
research/
  README.md            # index of all research notes and the status of each topic
  sources.md           # list of trusted sources and links
  dreamforce/          # one file per keynote / announcement theme
  features/            # one deep-dive per feature: <feature-name>.md
  hands-on/            # experiments in the org: what was built, results, issues
```

### Feature note template (`research/features/<feature-name>.md`)
```markdown
# <Feature name>  (formerly: <old name, if any>)
- Area: Agentforce / Data Cloud / Platform / Apex / LWC / DevOps / Slack / Other
- Status: GA | Beta | Pilot | Roadmap | Needs verification
- Release: <e.g. Spring '27>   - Announced: <event + date>
- Licence/edition: <if known>
- Available in Developer org? Yes / No / Unknown
## What it is
## Why it matters for a developer
## New metadata / APIs / CLI
## How to try it (steps)
## Sources
- <URL> (checked YYYY-MM-DD)
```

---

## 3. Google Sheet tracker

The main tracker is a **Google Sheet** owned by the user. Link: https://docs.google.com/spreadsheets/d/1_V9DR30zE538B31HvoeOlmn-ZaVdB_XaoNT7S9Z0FKY/edit?gid=963889625

File name: **"Salesforce AI force Research"**. Read it with the Google Drive connector (file ID `1_V9DR30zE538B31HvoeOlmn-ZaVdB_XaoNT7S9Z0FKY`).

**Structure (seen 2026-12-19):** one tab per topic. Every tab has the same 4 columns:

`Information | Key Notes | Limitations | Date`

| Tab | State on 2026-12-19 |
|---|---|
| Agentforce | Filled in: what Agentforce is, how an agent works, the SalesRep agent, account health check, follow-up task, Renewal Rescue app (`accountHealthBoard`), a table of SalesRep jobs and actions, "the main idea" |
| ChatgptForce | Headers only |
| Claudeforce | Headers only |
| Slackforce | Headers only |
| AgentForce Coworker | Headers only |
| Headless Toolkit | Headers only |
| Data 360 | Headers only |

**Writing style used in the sheet** (match it):
- Short, plain English. One idea per row. No marketing words.
- *Information* = the topic or question. *Key Notes* = what it is or does. *Limitations* = what it cannot do, risks, conditions.
- *Date* = when it is available or when we did it, e.g. "Available now", "GA October 2026", "17 Dec 2026".
- Keep status words (GA / Beta / Pilot / Roadmap) inside *Date* or *Key Notes*. The sheet has no status column.

**Rules**
- The markdown notes in `research/` hold the details and the source URLs. The sheet is the short summary.
- Draft new rows in `research/sheet-drafts/<tab>.md` first, using the same 4 columns.
- Claude must not create, change or delete anything in the Google Sheet without the user asking first.

---

## 4. Working agreements for Claude
- Check the web before stating anything about "new" features. Your training data may be out of date for the latest Dreamforce.
- Save findings in `research/` instead of only in chat. Update `research/README.md` when you add a note.
- Before deploying to the org, show the user what will change. Never delete metadata in the org without asking.
- Keep new Apex, LWC and agent work in `force-app/main/default/` and give each Apex class a test class.
- Run `npm run prettier` before finishing code changes.
