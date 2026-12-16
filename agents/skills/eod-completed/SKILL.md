---
name: bms:eod-completed
description: Log today's reviewed GitHub PRs, worked Linear tickets and pertinent uncovered Slack work to the diary's Completed section
---

Document today's reviews and tickets in today's diary note.

## Instructions

1. Note path: `~/git/github/benmatselby/life/diary/YYYY/MM/DD-MM-YYYY.md`. If missing, stop and say so. Never create it.

2. PRs: `gh search prs --reviewed-by=@me --updated=">=YYYY-MM-DD"`.
   - Drop PRs I authored.
   - Keep only PRs where my review (`gh api repos/<repo>/pulls/<n>/reviews`) was submitted today.

3. Tickets: Linear `list_issues` with `assignee: me`, `updatedAt` today.

4. Slack: search messages `from:me on:YYYY-MM-DD` (read-only).
   - Keep only pertinent work: decisions made, unblocks, help given, things agreed.
   - Drop anything covered by a ticket or PR above, plus chit-chat and logistics.
   - One short bullet each, linking the permalink.

5. Append under `## Completed`, at the bottom, skipping anything already listed:
   - `- Reviewed PRs`, then `  - [repo#n](url): title (approved|commented)`
   - `- Linear tickets`, then `  - [KEY-n](url): title (status)`
   - Slack items as plain `- <sentence> ([Slack](permalink))`

6. Touch nothing else. Never post anywhere.
