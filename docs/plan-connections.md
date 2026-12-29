# Plan: income, page switches, Today widgets, connections

## Decisions
- **Income**: Spent / Came in switch on every quick-money box, an "Add income" button with a proper form, and more income words. "+5000" counts as income.
- **Pages**: any page except Today can be turned off in Settings. Nothing is deleted. Its sidebar entry, menu item, shortcut and Today widgets go away until it's back on.
- **Today**: "Edit widgets" opens a list to reorder, remove and add. 15 existing widgets plus Stories, and 12 new ones. `settings.today` holds the order.
- **Sync** (Work): one button for Pulsar, GitHub and the calendar. Nothing from Pulsar joins the board until it's picked. Dinlipi only reads Pulsar and GitHub, never writes.
- **Pulsar**: called straight from the Mac over its own MCP address. Uses the key Claude Code already has on this Mac, only after she presses the button, or a pasted key. Brings open tasks assigned to her and meetings of the last 60 days. Tasks finished in Pulsar are offered to be ticked here.
- **GitHub**: two slots. Work uses the `gh` sign-in on this Mac (Dinlipi never sees the key). Personal is a username (public things) or a key (private too).
- **Repos to projects**: a project can have several repos and a repo several projects.
- **Filing PRs and commits**, strongest first: the task's code in a branch, title or commit (`HOSH-T26`, or `dl-…` for tasks made here), Pulsar's own PR number, a link already on the task, then the names agreeing clearly. Weak guesses are only suggested. An open PR moves its task to In review. A merged one offers Done, never does it alone. Unlinking is remembered. "Copy branch name" on a task makes the match certain.
- **Heatmaps**: work in Work, personal in the new Personal projects section, with her repos.
- **Google Calendar**: through the Mac's own calendar store, which already speaks to Google for any number of accounts, both ways. No Google developer project, no expiring sign-ins, and company accounts work if they work in the Calendar app. Invites are read-only so nobody gets an email by accident.

## Files
- `electron/github.cjs`, `electron/pulsar.cjs`, `electron/calendar.cjs`, `native/calendar.swift`; one `link` channel in `main.cjs`.
- `src/lib/code.ts` (matching), `src/lib/pulsar.ts` (Pulsar to Dinlipi), `src/lib/gcal.ts` (Mac events to Dinlipi): pure and unit tested.
- `src/ui/links.ts` (what was fetched, and sync), `src/widgets/Connect.tsx`, `src/widgets/Heat.tsx`, `src/widgets/work/Code.tsx`, `src/pages/Personal.tsx`, `src/widgets/registry.tsx`, `src/widgets/EditToday.tsx`, `src/widgets/More.tsx`.

## Most likely to bite
1. A saved task losing its PRs when edited in the sheet.
2. Being offline, signed out, or a repo she lost access to: say which, keep what was fetched last.
3. A task matched to the wrong PR by a vague title like "Blog".
4. A repeating or multi-day Google event, or one across midnight.
5. An older planner file without any of the new settings.
