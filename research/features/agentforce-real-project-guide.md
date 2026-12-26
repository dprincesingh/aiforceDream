# Agentforce in a real Salesforce project: process, limits and how far it can go

- Area: Agentforce
- Written: 2026-12-19
- Based on: our SalesRep demo (see the Agentforce tab of the Google Sheet), plus the sources at the end.
- Note: numbers marked **(unverified)** come from third-party blogs. Check them in Salesforce docs before using them in a client proposal.

---

## 1. The one idea to remember

> **Code decides, AI explains and talks.**

Our demo already follows this. The Apex rules calculate the account health score, which is fixed and testable. The agent only explains the score and starts actions.
Real projects that work follow the same pattern. Anything that must always be right (money, scores, approvals, record ownership) goes in **Apex, Flow or rules**. The AI does the language part: understanding the question, picking the action, summarising, drafting.

---

## 2. A real business process: "Renewal Rescue" for a B2B company

### The business problem
A software company loses customers at renewal because account managers notice the risk too late.
Today they check cases, usage and emails by hand for each account.

### Process before Agentforce
1. The account manager opens each account before renewal.
2. They read open cases, check product usage in another system, and ask support.
3. They decide whether the account is at risk.
4. They write a follow-up email and create tasks.
5. The manager asks for a weekly status in a meeting.

### Process with Agentforce
| Step | Who / what does it | Built with |
|---|---|---|
| 1. Every night, calculate a health score for **all** accounts | Scheduled **Batch Apex** (not the agent) | Apex, custom fields `Health_Score__c` and `Health_Status__c` |
| 2. Score inputs: open and escalated **Cases**, overdue invoices, product usage, days to renewal, last activity | Apex reads CRM data. Usage comes from an outside system. | Apex, **Data 360** or an integration (MuleSoft / Named Credential) |
| 3. When an account turns "At Risk", alert the owner | **Record-triggered Flow**, then a Slack message or notification | Flow, Slack (Slackforce) |
| 4. The owner asks "Why is Acme at risk and what should I do?" | **Employee agent** (SalesRep) | Subagent + Apex action `Get Account Health` + Prompt Template |
| 5. The agent drafts a rescue email and creates tasks | Agent actions, with **user confirmation** | Standard Draft Email action + our `Create Follow-Up` action |
| 6. Big discount or contract change needs approval | **Approval process / Flow**. The agent can only *submit* it, never approve it. | Approvals |
| 7. The manager asks "Show me the top 10 at-risk renewals this quarter" | Agent calls an action that runs a **report or SOQL** sorted by score | Apex action or a Report |
| 8. Measure: did renewals improve? | Dashboard + Agentforce Observability / Agent Health Monitoring | Reports, Observability |

### What changes from our demo to production
| Demo today (from the sheet) | Production version |
|---|---|
| Escalation found only if the account description mentions it | Read real **Case** records (priority, `IsEscalated`, age) |
| Checks one account by name; cannot rank all customers | Nightly Batch Apex stores the score on the record, so ranking is a simple query or report |
| Task always goes to the requester, always due in 2 days | Assign to the **Account Owner** or the right team; due date based on renewal date and risk level |
| Demo rules | Rules agreed with the business (Customer Success), stored in **Custom Metadata** so admins can change weights without code |
| Inside Salesforce only | Also in Slack (Slackforce) or Claude (Claudeforce) if licensed |
| Small set of test questions | 50–200 test questions in Testing Center / Agentforce DX tests, run on every change |
| Sample data | Partial or full-copy sandbox with realistic data |

---

## 3. How a real Agentforce project runs (phases)

1. **Pick one use case.** It should be narrow, frequent and measurable, e.g. "reduce time to prepare renewal calls". Don't start with "an agent that does everything".
2. **Check data readiness.** Is the data correct, filled in and accessible? Bad data gives bad answers.
3. **Design the agent.**
   - **Subagents** (formerly called *Topics*, renamed in April 2026) = job areas, e.g. "Renewal Risk", "Account Research".
   - **Instructions** = rules in plain language, e.g. "Never promise a discount".
   - **Actions** = tools: Apex `@InvocableMethod`, Flows, Prompt Templates, standard actions, external APIs, MCP.
   - **Guardrails**: confirmations before updates, what the agent must refuse.
4. **Security.**
   - Employee agents act as the **logged-in user**, so their sharing and permissions apply.
   - Service (customer-facing) agents run as a dedicated **agent user**. Give it the minimum permissions only.
   - Apex actions should use `WITH USER_MODE` / `Security.stripInaccessible`.
5. **Build.** Apex actions + test classes, Flows, Prompt Templates, and the agent itself (Agent Script / Agentforce Builder). Keep everything in an SFDX project and Git, like this repo.
6. **Test.**
   - Unit tests for Apex.
   - **Batch conversation tests** (Testing Center, `sf agent test run`) with many phrasings of each question.
   - Test in a sandbox with realistic data, not in production. Preview in production can change real data.
7. **Deploy.** Move metadata through sandbox, then UAT, then production with the CLI / DevOps Center. Activate a **new agent version**; keep the old one to roll back.
8. **Monitor and improve.** Observability, Agent Health Monitoring, Custom Scorers, A/B Experimentation, Agent Optimizer (all from Dreamforce 2026; see `research/dreamforce/`). Review failed conversations every week and add test cases for them.
9. **Change management.** Train users, tell them what the agent can and cannot do, and collect feedback. Most failures are adoption failures, not technical ones.

---

## 4. How advanced it can go (levels)

| Level | What the agent does | Example | Status in late 2026 |
|---|---|---|---|
| 1. Answer | Answers from knowledge articles or records | "What is our return policy?" | Available now |
| 2. Act with confirmation | Creates or updates records after the user says yes | Our follow-up task | Available now (our demo) |
| 3. Multi-step workflow | Chains several actions in one request | Check health → draft email → create 3 tasks → log a call | Available now |
| 4. Proactive / background | Triggered by an event, not by a chat | Flow detects "At Risk" and the agent prepares a rescue plan | Available now (e.g. agent actions called from Flow / Apex) |
| 5. Multi-agent | A "superagent" passes work to specialist agents, including other vendors' agents via A2A | Sales agent asks a Billing agent about overdue invoices | Announced at Dreamforce 2026 (official status not stated; see DF26-09) |
| 6. Long-horizon | Works on a goal for days or weeks, with approval checkpoints | "Bring Acme to Healthy before renewal in 60 days" | Pilot; GA announced for Nov 2026 (DF26-05). Needs verification. |
| 7. Any surface | Same agent and data in Slack, Claude, mobile, voice | Ask SalesRep from Slack or Claude | Slackforce GA Oct 2026; Claudeforce Beta; Field Voice GA in the mobile app |

**Realistic advice:** most companies get real value at **levels 2–4**. Levels 5–7 are new and some parts are pilot or beta. Try them in a Developer org first.

---

## 5. Limitations (what to tell a client honestly)

### Technical
- **It can only do what its actions allow.** No action means no capability. Each new job needs a new action.
- **Non-deterministic.** The same question can get slightly different answers or a different action. That is why you need big test sets and monitoring.
- **Choosing the wrong subagent or action** happens when subagents overlap or there are too many actions. Keep descriptions clear and separate. Salesforce warns that too many actions per subagent hurts performance.
- **Limits per org and agent.** One blog reports 20 active agents per org, 15 subagents per agent and 15 actions per subagent **(unverified; check the developer docs)**.
- **Governor limits still apply** inside Apex actions (SOQL rows, CPU, callouts).
- **Not built for bulk.** An agent is a conversation tool. Do mass calculations (e.g. scoring 50,000 accounts) in Batch Apex and let the agent read the result.
- **Latency.** Answers take seconds, not milliseconds, so it is not suitable for real-time processes.
- **Output format.** Some answers show a data card instead of a sentence (we saw this with "How many leads?"). Deterministic Rendering (DF26-21) aims to control this.

### Data and security
- **Garbage in, garbage out.** Missing or old data gives wrong answers in a very confident voice.
- **Hidden data access problems.** The agent may pass tests and then fail in production because the real user cannot see some records or fields.
- **Over-permission risk.** Do not give the agent user more access than it needs.
- The **Einstein Trust Layer** masks data and has zero-retention agreements with LLM providers, but you still need a review for regulated data (health, finance, PII).

### Cost and licences
- Paid by usage with **Flex Credits**. Salesforce's pricing page gives the US example $500 per 100,000 credits, with one action = 20 credits = **$0.10**. Other options are $2 per conversation and the Agentforce User Licence at $5/user/month (requires Flex Credits). Prices differ by country, so check the rate card.
- **Testing also uses credits.**
- Data 360, Slack and Claude features can need extra licences.
- Developer Edition orgs have limited free usage. They are fine for learning, but not for load testing.

### People and process
- Users need training and trust. If the first answers are wrong, they stop using it.
- The business must own the rules (what "At Risk" means). This is not only a developer decision.
- Somebody must review conversations and improve the agent after go-live.

---

## 6. What a Salesforce developer builds in a real project

| Piece | Our org today | Production |
|---|---|---|
| Invocable Apex actions | `AccountHealthAction`, `AccountFollowUpAction` | Bulk-safe, user-mode security, clear input/output descriptions (the AI reads them) |
| Test classes | `AccountHealthActionTest` | Plus tests for permissions and edge cases |
| Batch / scheduled Apex | none | Nightly score calculation |
| Custom Metadata | none | Score weights and thresholds |
| Flows | none | Alerts, approvals, agent calls from Flow |
| Prompt Templates | none | Rescue-email template grounded in account data |
| Agent definition | `SalesRep` v1–v5 (only in the org) | In Git as Agent Script / metadata, deployed by pipeline |
| LWC | `accountHealthBoard` | Real data, pagination, link to the agent |
| Agent tests | manual | Automated conversation tests in CI |

---

## 7. Next steps for this project
- [ ] Retrieve SalesRep and its Apex into `force-app/` (command in `CLAUDE.md`).
- [ ] Upgrade the health check to read real Case data (removes a demo limitation).
- [ ] Add 20+ test utterances and run `sf agent test run`.
- [ ] Verify the agent/subagent/action limits in the official developer docs.

## Sources
- Salesforce Agentforce pricing: https://www.salesforce.com/in/agentforce/pricing/?bc=DB and https://www.salesforce.com/dk/agentforce/pricing/ (checked 2026-12-19)
- Topics renamed to Subagents / Agent Router, and the new guide: https://www.salesforce.com/ap/agentforce/legacy-guide/ (checked 2026-12-19)
- Levels of determinism (Salesforce): https://www.salesforce.com/ap/agentforce/levels-of-determinism/ (checked 2026-12-19)
- Limits (unverified, third-party): https://atrium.ai/resources/agentforce-limitations-developer-workarounds/ (checked 2026-12-19)
- Admin lessons: too many actions hurt performance; preview in production is risky: https://admin.salesforce.com/blog/2025/important-lessons-for-admins-building-in-agentforce (checked 2026-12-19)
- Production pitfalls (hidden data dependencies, over-permissioned agents, batch testing): https://www.salesforce.com/blog/ai-agent-pitfalls and https://www.salesforce.com/blog/ai-implementation-pitfalls/ (checked 2026-12-19)
- Testing: https://www.salesforceben.com/agentforce-testing-best-practices-how-to-ensure-reliable-deployments-in-salesforce/ and https://salesforce.com/blog/agentforce-testing (checked 2026-12-19)
- Agentforce Coworker limits and guidelines: https://developer.salesforce.com/docs/data/agentforce-coworker/guide/agentforce-coworker-limits-and-guidelines.html (found, not read yet)
- Dreamforce 2026 items (DF26-xx): `research/dreamforce/dreamforce-2026-main-announcements.md`
