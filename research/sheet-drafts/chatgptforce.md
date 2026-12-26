# Sheet draft: ChatgptForce tab
Columns match the sheet: Information | Key Notes | Limitations | Date. Researched 2026-12-26. Sources are listed at the bottom.

| Information | Key Notes | Limitations | Date |
|---|---|---|---|
| What is ChatgptForce? | Salesforce inside ChatGPT. You see and work with Salesforce data in a ChatGPT chat. Earlier name: "Agentforce Sales app in ChatGPT". Salesforce docs call it "Salesforce in ChatGPT". | Names keep changing. | First open beta 17 Dec 2025. ChatGPTforce announced 2 Dec 2026 |
| What you can do | Ask "Show my new uncontacted leads" and get a live, clickable list. Review pipeline, make an account plan, update an opportunity (e.g. to Closed Won), work with quotes. | Create and update are OFF by default. The ChatGPT admin must turn them on. Delete is not possible. Quotes need Revenue Cloud Advanced. | Beta |
| How changes are saved | ChatGPT can ask the user to confirm each change before saving. | Required fields and approval processes still apply. | Beta |
| Requirements | ChatGPT Business or Enterprise. Salesforce Enterprise, Performance, Unlimited or Developer Edition. Permission set "Salesforce in ChatGPT User". | A personal ChatGPT plan is not enough. Sources disagree on which Salesforce editions qualify. | Beta |
| How to set it up | Salesforce admin: Setup → Salesforce Go → "Salesforce in ChatGPT (Beta)" → turn on → assign the permission set. ChatGPT admin: workspace settings → plugins → Salesforce → turn on → Publish. Users then log in with Salesforce. | Not available in sandboxes yet. Some Developer Edition orgs do not show the page. | Beta |
| What Salesforce Go does for you | It turns on the Salesforce MCP server and creates the connection app (External Client App) automatically. | Less control than the Claude route: you get the skills Salesforce packages. | Beta |
| Security | Same permissions as Salesforce: ChatGPT sees only what each user can see in Salesforce. | Once data leaves Salesforce, your company's contract with OpenAI decides how it is handled. | Beta |
| Status | Beta, per Salesforce docs and OpenAI. | Beta terms apply. Do not depend on it for critical work. | Beta (Dec 2026) |
| Cost | No separate price announced for the plugin. | Confirm with Salesforce in writing. | Not announced |
| ChatGPT vs Claude | ChatGPT: a packaged plugin that the admin turns on in Salesforce Go. Claude: you connect Salesforce's hosted MCP servers yourself (more setup, more control, can add your own Apex tools). | Pick based on which AI tool the company already pays for. | Dec 2026 |
| Can we try it in our org? | Check Setup → Salesforce Go in our Developer Edition org. | Needs a ChatGPT Business or Enterprise workspace. | To test |

## Sources (checked 2026-12-26)
- Salesforce Help, Set Up Salesforce in ChatGPT (Beta): https://help.salesforce.com/s/articleView?id=sales.test_sales_chatgpt_sandbox.htm&language=en_US&type=5
- Salesforce News, Agentforce Sales app in ChatGPT (17 Dec 2025): https://www.salesforce.com/news/stories/agentforce-sales-chatgpt-announcement/
- Salesforce AP press release (7 Jan 2026): https://www.salesforce.com/ap/news/press-releases/2026/01/07/the-1-ai-crm-meets-chatgpt/?bc=OTH
- Salesdorado, ChatGPTforce (updated 9 Dec 2026): https://salesdorado.com/en/news/chatgptforce-salesforce-in-chatgpt/

## Where sources disagree
- Eligibility: news says the Agentforce for Sales Add-on or Agentforce 1 Edition; the help article says Enterprise/Performance/Unlimited/Developer; the pricing article reportedly includes Starter and Pro.
- Status: Salesforce marketing says "available"; Salesforce docs and OpenAI say beta.
