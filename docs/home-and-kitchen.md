# The kitchen, the house, and telling Dinlipi things

- **Kitchen** (`Core/Home.swift`, `Widgets/Pantry.swift`): what's at home, with a guess at how long fresh things last. Things ticked off the bazaar list move here, and things already here leave the list. "What can I cook?" ranks your own recipes by what's in, and Claude can suggest three more.
- **Cook it**: a recipe one step at a time, for any number of people, with timers read from the step. The Mac stays awake while it's open.
- **Home** (`Pages/HomePage.swift`): chores and plants. The next time is counted from when it was last done, so a late one never piles up. Chores wait on a day off, plants don't.
- **Dates to remember and lists** (`Core/Remember.swift`, `Widgets/Remember.swift`): birthdays, renewals, documents and warranties, each with its own notice. Lists can be started over.
- **Tell Dinlipi** (`Core/Tell.swift`, `Shell/Tell.swift`): ⌘J, or Control-Option-D from any app. One box for anything. It shows what it understood before anything is added. Without Claude it goes by the first word of each line.
- **Closing the day and the week ahead** (`Widgets/Evening.swift`): from 8 pm, and any time from Quick add.
- **Colours and shapes** (`Kit/Themes.swift`): twelve themes, title styles, corners, picture height, page order.

## What Claude is told

Only when you ask, and through the Claude Code on this Mac. It gets tasks, events, meals, recipes, what's in the kitchen, chores, dates and lists, goals, books, and totals for sleep and money. Payments typed in the box are read on the Mac and taken out first. Journal writing, notes (including notes on a date, chore or recipe) and single payments are never sent. `Checks/HomeChecks.swift` and `Checks/PlanChecks.swift` hold it to that.
