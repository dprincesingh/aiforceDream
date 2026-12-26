# Dreamforce 2026: official announcements (21 items)

- Event: Dreamforce 2026, Sept 15–17, 2026, San Francisco
- Main source: Salesforce blog, "21 Things We Announced at Dreamforce 2026" (Dmitry Sheynin, Austin Javellana, published 2026-09-28)
  https://www.salesforce.com/blog/dreamforce-2026-announcements/ (checked 2026-12-19)
- How the status column works: it is copied **exactly** from the official post (Sept 2026).
  "GA October" / "GA November" mean 2026, but **none of these are checked against release notes yet**.
  Those dates have now passed, so the next step is to confirm each one in the Winter '27 / Spring '27 release notes.

## Big picture: AIforce
Salesforce now groups its AI surfaces under one name, **AIforce**:
- **Claudeforce**: Salesforce data, apps and workflows inside Claude (Beta)
- **Slackforce**: the same inside Slack (GA October)
- **Agentforce Coworker**: the same inside Salesforce (GA now)

## All 21 announcements
| ID | Announcement | What it is | Status as announced | Dev priority |
|---|---|---|---|---|
| DF26-01 | AIforce: Salesforce on any surface | Salesforce context in Claude, Slack and Salesforce | Claudeforce Beta; Slackforce GA October; Coworker GA | High |
| DF26-02 | Agentforce Coworker | Autonomous AI teammate inside Salesforce: answers across CRM + Slack, builds and runs plans | GA | Medium |
| DF26-03 | Job-ready agents (Piper, Fin, Hunter, …) | Pre-built role agents with skills and actions. Piper = sales development, Fin = customer service | "Most GA now; Hunter GA November" | Low |
| DF26-04 | Marshall + Systems Integration Agent | Back-office / supply-chain agent; runs fixed process paths in core systems without code, APIs or RPA | GA | Low |
| DF26-05 | Long-horizon agents | Agents that pursue a goal over days to months: multi-step plans, approval checkpoints, durable runtime with memory | Pilot now; GA November '26 | High |
| DF26-06 | Agent Optimizer | An agent that builds and refines other agents in Agentforce Builder; finds repeated failure patterns in Observability | GA October | High |
| DF26-07 | Koa reasoning model | Salesforce's first CRM reasoning model, built on NVIDIA Nemotron, runs inside Salesforce | Pilot now; GA expected "Winter 2026" | Medium |
| DF26-08 | AI Skills | Reusable, governed instructions any agent can run; built in Coworker or Skill Builder, managed in Agentforce Studio | Pilot now; GA October | High |
| DF26-09 | Multi-agent orchestration | "Superagent" front door that coordinates specialist agents; works with third-party agents through A2A | Not stated in the official post (recap blogs say GA, so `Needs verification`) | High |
| DF26-10 | Prompt Builder updates | Branching conditionals, visibility of dependent flows/actions, batch prompt testing | Reference visibility GA; Conditional Expressions Beta; Prompt Testing Beta | High |
| DF26-11 | Voice for Employee Agents | Talk to the employee agent in the Lightning desktop chat client, through **Agent Script for Voice** | Pilot now | Medium |
| DF26-12 | Headless Experience Layer (HXL) | Build an agent's UI widget once and render it anywhere: inside Agentforce or outside through a hosted MCP server | Beta | High |
| DF26-13 | Voice and Conversation Testing | Grades multi-turn text and voice conversations with a Task Resolution metric and customer personas | Beta | High |
| DF26-14 | Custom Scorers | Grade production agent sessions with your own logic (text, number, yes/no, category) | API GA; UI Beta | High |
| DF26-15 | Agentforce Voice: Field Voice | Hands-free voice agent in the Salesforce mobile app (summaries, dictated notes) | GA in mobile app; more apps early 2027 | Low |
| DF26-16 | A/B Experimentation | Split traffic between agent variants and compare them on a scorecard in Agentforce Builder | Beta October | High |
| DF26-17 | Voice Observability | Monitors voice session quality: low-confidence words, noise, latency | GA | Low |
| DF26-18 | Agent Health Monitoring | Always-on metrics and alerts for production agents: 16+ built-in metrics plus custom metrics | GA | Medium |
| DF26-19 | Agentforce Voice: 6 new languages | Spanish, Italian, German, Portuguese, Japanese, Canadian French | GA | Low |
| DF26-20 | Einstein Bot to Agentforce upgrade | "Upgrade Agent" tool on Agentforce Labs converts an Einstein Bot into an Agentforce Service Agent | Not stated | Medium |
| DF26-21 | Deterministic Rendering | Same structured response and layout on every client, using **Agent Connections** | Not stated | Medium |

## Why the "High" items matter for this project
This org has an employee agent, **SalesRep** (5 planner versions), plus Apex actions. These items act directly on that kind of agent:
- **Testing and quality**: Custom Scorers API (DF26-14), Voice and Conversation Testing (DF26-13), A/B Experimentation (DF26-16), Agent Optimizer (DF26-06). Together they are a full test, measure and improve loop for SalesRep.
- **Building**: AI Skills (DF26-08), Prompt Builder conditionals and testing (DF26-10), multi-agent orchestration (DF26-09), long-horizon agents (DF26-05).
- **UI and integration**: Headless Experience Layer (DF26-12) and Claudeforce (DF26-01).

## Name changes to remember
- Einstein Bots → Agentforce Service Agent (through the Upgrade Agent tool)
- "AIforce" is the new umbrella name over Agentforce, Slackforce and Claudeforce
- "Data 360" is the name used in developer coverage (the former Data Cloud), so verify it

## Next checks
- [ ] Confirm the October/November GA items in the Winter '27 / Spring '27 release notes
- [ ] Find the official status for DF26-09, DF26-20 and DF26-21
- [ ] Check which of these appear in this Developer Edition org's Setup
