# Dinlipi in Swift

The native Mac version. It needs only Apple's command line tools, not Xcode.

- `./pack.sh` builds `release/Dinlipi Swift.app`, signed for this Mac.
- `python3 tests/run.py` uses the app the way a person would, on made-up planners. Add names to run only some: `python3 tests/run.py recipes money`. Set `DINLIPI_SWIFT` to the program inside a packaged app to test that one.
- `swift run Checks golden/golden.json` checks the rules, database and connections. `golden.json` holds the answers the first Dinlipi gave, so change it when a rule changes on purpose.
- `swift run Checks koi 0` (or 1, 2) watches the pond for three minutes to be sure the fish wander and don’t circle, and 3 checks they come when fed.
- `python3 tests/twins.py` looks for a fault in Swift 6.4: two values that both hold a closure, declared on one line outside a function, end up sharing one. `pack.sh` runs it first.

| Folder | What's in it |
|---|---|
| `Sources/Core` | The planner's rules and its SQLite database |
| `Sources/Links` | GitHub, Pulsar, local commits, Google Calendar, Claude Code |
| `Sources/Pictures` | The scenes, food and icons |
| `Sources/Dinlipi` | The app: `Kit` for controls, `Widgets` for cards, `Pages`, and `Shell` for the window and menus |

Its data is in `~/Library/Application Support/Dinlipi Swift/planner.sqlite`, with a copy a day in `backups`. The first time it opened it copied the planner over from the first Dinlipi, whose data is still in `~/Library/Application Support/Dinlipi`. The version number is in `VERSION`.

[How the day gets planned](docs/day-plan.md) covers the timeline, what Claude is asked and what it’s never told. [The kitchen, the house, and telling Dinlipi things](docs/home-and-kitchen.md) covers the rest of what Claude helps with.
