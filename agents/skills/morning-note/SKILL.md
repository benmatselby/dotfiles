---
name: bms:morning-note
description: Fill today's daily diary note (Meetings and Todo) using the /morning skill's calendar, email and chat triage
---

Fill in today's daily note using the `morning` skill's data gathering, without rendering its HTML page.

## Instructions

1. Derive today's note path:
   - Format: `~/git/github/benmatselby/life/diary/YYYY/MM/DD-MM-YYYY.md`
   - If the file does not exist, stop and say so. Never create it.

2. Read the note. It follows `~/git/github/benmatselby/life/notes/templates/eod-template.md`.

3. Follow only the `morning` skill's **Gather** and **Sort** steps:
   - Calendar, email, chat, tomorrow prep.
   - Skip everything under **Write** and **Build**: no HTML, no fonts, no screenshot, no connector cards, no buttons.
   - This may run unattended. Never ask questions.

4. Update only these sections:
   - `## Meetings`
     - One bullet per event today, chronological: `- Name @ HH:MM (duration)`
     - Duration like `15m` or `1h 10m`
     - Skip declined events and all-day markers
   - `## Todo`
     - One `- [ ] <item>` per "Needs attention" item
     - My own words, 10 words or fewer
     - Source in brackets at the end, e.g. `(Slack #channel)`
     - Include tomorrow-prep items

5. Rules:
   - Idempotent: add only bullets not already present
   - Never delete or rewrite existing bullets
   - Do not touch frontmatter, `## Completed` or `## Personal`
   - Drop a source that finds nothing; do not add placeholders

6. Finish with one line: how many meetings and todos were added.
