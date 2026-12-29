# How the day gets planned

Today opens with a timeline of the day, from getting up to going to bed. Habits are an optional widget.

**Claude decides, the app keeps it sound.** Claude picks the order, lengths, breaks and what waits for another day. `Sources/Core/DayPlan.swift` then lays that out: meetings stay put, nothing overlaps, food stays near its time, and what doesn't fit goes to the next day that isn't a day off. Moving something runs only this second part, so it's instant and works offline. Without Claude, `ownPlan` makes a simple day.

- **When:** the first time Dinlipi is open on a day after 4 am, unless it's a day off, sample data or past 9 pm. Settings can turn that off.
- **What it's asked with:** the Claude Code signed in on this Mac, once per question, with no tools, files or settings, and nothing kept of the conversation (`Sources/Links/ClaudeAsk.swift`).
- **What it's told:** tasks (titles, not notes), meetings, goals, study, the book being read, meals, sleep, and totals for mood and spending. Never journal writing, notes of any kind, or single payments. `Sources/Checks/PlanChecks.swift` fails if any of those slip in.
- **What it answers:** only a fixed shape. Ids it made up are dropped, and so are days in the past.

Claude also sorts late tasks onto days, fills the empty meals of a week, suggests steps for a goal, and writes the Sunday look back. The numbers in the look back are counted by the app.

A streak forgives one missed day, and another once six more have been kept. Days off are always free.

Tests use `tests/claude_pretend.py` instead of Claude.
