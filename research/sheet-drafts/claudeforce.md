# Sheet draft: Claudeforce tab
Columns match the sheet: Information | Key Notes | Limitations | Date. Researched 2026-12-26. Sources are listed at the bottom.

| Information | Key Notes | Limitations | Date |
|---|---|---|---|
| What is Claudeforce? | The Salesforce + Anthropic partnership. It has 3 parts: Claude inside Salesforce, Salesforce inside Claude, and Claude in Slack. | Blogs use the name loosely. Here it means "use Salesforce from the Claude app". | Announced 26 Aug 2026. Beta at Dreamforce, Sep 2026 |
| What is Headless 360? | Salesforce opens the whole platform for use without the Salesforce screen: through APIs, the CLI and hosted MCP servers. Claude uses the MCP servers. | It is the plumbing behind the scenes, not an app you open. | Announced April 2026 (TDX) |
| What is a hosted MCP server? | A ready-made server that Salesforce runs for you. It gives Claude "tools" to work with your org. There is nothing to install. | Off by default. An admin turns it on in Setup → MCP Servers. Standard servers cannot be changed. | GA since April 2026 (Enterprise and above, plus Developer Edition). Some servers are still beta |
| Standard servers Salesforce gives | SObject All (view, search, SOQL, create, update). SObject Reads (view only). SObject Mutations (create and update). SObject Deletes. Data 360. Tableau Next. Headless 360 (finds and calls any Salesforce API). | Only SObject Deletes can delete. Keep it off. | Available now |
| What you can do from Claude | Ask in plain English: "Show open opportunities for ACNE Corp", "Create a lead for Priya at Acme", "Update the Globex rating to Warm". Claude picks the right tool. | Claude asks before each tool runs ("Needs approval"). Keep that on at the start. Once you approve a tool, Claude may not ask again in that chat. | Available now |
| How to connect (steps) | 1) Setup → MCP Servers → activate SObject All. 2) Create an External Client App: enable OAuth, scopes mcp_api + refresh_token, callback https://claude.ai/api/mcp/auth_callback, PKCE on. 3) In Claude: Customize → Connectors → Add custom connector. URL: https://api.salesforce.com/platform/mcp/v1/platform/sobject-all. Paste the Consumer Key. Connect and log in. | The new app can take up to 30 min to work. The old "Connected App" type does not work. Sandbox URLs need /sandbox/ in the path. | Available now |
| Newer, easier setup | Register Claude in the Headless Toolkit App. It creates the External Client App for you. | Manually made apps keep working until 8 Dec 2027. | Available now |
| Security | Every call runs as the logged-in Salesforce user. Profile, permission sets, sharing, field security and validation rules all apply. | Claude gets no "back door". But if a user can delete or edit a lot, Claude can too, so limit tools. | Available now |
| What happens when Claude saves data | Saving from Claude is a normal save: triggers, flows and validation rules run. | Large updates hit the same governor limits as Data Loader. | Available now |
| Our own Apex as a tool | To give Claude our Account Health check or follow-up task, build a custom MCP server (Setup → MCP Servers) that exposes our invocable Apex or Flows. | The standard servers do not include our custom actions. | Available now |
| Salesforce in Claude plugin | A ready-made Claude plugin with 37 sales skills, built on Headless 360. | It was pilot only in Aug 2026. Current status not confirmed. | Open beta expected Sep 2026 (check) |
| Headless 360 beta server ends | The old "Headless 360 MCP Server (Beta)" is replaced by the GA version. | Move to the new server before it ends. | Beta retires 8 Mar 2027 |
| Cost | The MCP servers had no separate price at launch. Later reports say usage-based pricing. You also need a paid Claude plan. | Prices may change. Confirm with Salesforce before a client project. | Check with Salesforce |

## Sources (checked 2026-12-26)
- Salesforce docs, Hosted MCP Servers: https://developer.salesforce.com/docs/platform/hosted-mcp-servers/guide
- Salesforce docs, About the Salesforce MCP Server: https://developer.salesforce.com/docs/platform/hosted-mcp-servers/guide/salesforce-mcp-server.html
- Salesforce workshop, connect Claude: https://developer.salesforce.com/workshops/try-headless-360/3-connect-claude
- Salesforce Developers Blog, connect Claude with hosted MCP servers (May 2026): https://developer.salesforce.com/blogs/2026/05/connect-claude-with-salesforce-hosted-mcp-servers
- Claude connector listing (Beta): https://claude.com/marketplace/connectors/salesforce-headless-360
- Apex Hours hands-on (updated 2026-10-19): https://www.apexhours.com/salesforce-headless-360-hands-on-run-your-org-from-claude-with-the-hosted-mcp-server/
- Apex Hours, Claudeforce explained (updated 2026-10-19): https://www.apexhours.com/claudeforce-explained-what-salesforce-anthropic-actually-ship/
- Blue Canvas setup guide (updated 2026-12-15): https://bluecanvas.io/blog/how-to-connect-claude-to-salesforce-with-claudeforce-a-step-by-step-setup-guide

## Where sources disagree
- Hosted MCP servers: GA April 2026 (Apex Hours hands-on, Blue Canvas) vs "Beta July 2026" (Apex Hours explainer, which probably means only the Headless 360 server).
- Consumer secret: one guide pastes key + secret; another pastes only the key (PKCE). Follow what the Claude connector screen asks for.
