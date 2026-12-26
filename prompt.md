# Prompt: fill the Claudeforce and ChatgptForce tabs in the Google Sheet

Use this prompt on a machine where Claude has a connector that can **edit** Google Sheets.
(The Google Drive connector alone can read the sheet but cannot write cells. You need the **Google Sheets** connector, or a Drive connector that can edit Sheets.)

Steps on the other laptop:
1. `git pull` this repo (or clone it) and open Claude Code in the repo folder.
2. Check `/mcp`: Google Sheets (or a Drive connector with Sheets edit access) must be connected.
3. Copy everything inside the box below and send it to Claude.

---

```text
I want you to fill two tabs of my Google Sheet with research that is already written in this repo.

THE SHEET
- Name: "Salesforce AI force Research"
- Link: https://docs.google.com/spreadsheets/d/1_V9DR30zE538B31HvoeOlmn-ZaVdB_XaoNT7S9Z0FKY/edit
- File ID: 1_V9DR30zE538B31HvoeOlmn-ZaVdB_XaoNT7S9Z0FKY
- Tabs to fill: "Claudeforce" and "ChatgptForce". Do NOT touch any other tab (especially "Agentforce", which I already finished).
- Every tab has the same 4 columns in row 1: Information | Key Notes | Limitations | Date

THE CONTENT
- Claudeforce rows: research/sheet-drafts/claudeforce.md (the markdown table, 13 rows)
- ChatgptForce rows: research/sheet-drafts/chatgptforce.md (the markdown table, 11 rows)
- Use the rows exactly as written, in the same order. Do not add the "Sources" or "Where sources disagree" sections to the sheet; those stay in the markdown files.
- Read CLAUDE.md first (section 3, "Google Sheet tracker") for the writing style and rules.

HOW TO DO IT
1. Read the sheet first. Confirm both tabs exist and that row 1 has the 4 headers. If a tab already has data below row 1, stop and tell me before writing anything.
2. Write the Claudeforce rows starting at cell A2 of the "Claudeforce" tab, and the ChatgptForce rows starting at A2 of the "ChatgptForce" tab. One markdown table row = one sheet row; each table column goes into its matching sheet column.
3. Write all values as plain text (RAW), so nothing turns into a date, number or formula. Keep the arrows (→) and URLs as they are.
4. Turn on text wrapping for columns A–D in both tabs so the long notes are readable. Do not change other formatting.
5. Read both tabs back and check: correct row count (13 and 11), no text cut off, nothing in the wrong column, the "Agentforce" tab unchanged.
6. Tell me what you wrote, with the sheet link. The link must stay the same; do NOT create a new file or a copy.

IF YOU CANNOT EDIT THE SHEET
- If only a read-only Google Drive connector is available, do not create a new spreadsheet as a workaround. Instead, tell me which connector is missing, and print the rows as tab-separated text (one block per tab, no header row) so I can click A2 and paste them myself.

AFTER THE SHEET IS DONE
- Update research/README.md: add a line saying the Claudeforce and ChatgptForce tabs were filled, with today's date.
- Commit that change with a short message and push it.
```

---

## Background (for me, not part of the prompt)
- Research done on 2026-12-26 from Salesforce docs, the Salesforce help site and community guides. Source links are at the bottom of each draft file.
- Main point for the Claudeforce tab: Salesforce runs ready-made **hosted MCP servers** (part of Headless 360). You add one to the Claude app as a custom connector, and then you can view, create and update records from Claude, with your own Salesforce permissions.
- Main point for the ChatgptForce tab: a packaged "Salesforce in ChatGPT" plugin (beta). An admin turns it on in Setup → Salesforce Go. It needs ChatGPT Business or Enterprise.
