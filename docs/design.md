---
name: Dinlipi
description: A desktop planner for one person, on their own Mac. Pan-India, with Bengal at its heart.
colors:
  page: "oklch(.955 .018 300)"
  card: "oklch(.99 .006 300)"
  well: "oklch(.958 .014 300)"
  line: "oklch(.89 .02 300)"
  line-strong: "oklch(.8 .03 300)"
  ink: "oklch(.27 .045 300)"
  ink-soft: "oklch(.45 .04 300)"
  ink-faint: "oklch(.5 .035 300)"
  accent: "oklch(.5 .15 340)"
  accent-ink: "oklch(.99 .01 340)"
  accent-soft: "oklch(.93 .045 340)"
  accent-text: "oklch(.44 .14 340)"
  good: "oklch(.46 .1 155)"
  bad: "oklch(.5 .17 25)"
typography:
  display:
    fontFamily: "Instrument Serif, Tiro Bangla, Georgia, serif"
    fontSize: "44px"
    fontWeight: 400
    lineHeight: 1.04
    letterSpacing: "-.012em"
  headline:
    fontFamily: "Instrument Serif, Tiro Bangla, Georgia, serif"
    fontSize: "25px"
    fontWeight: 400
    lineHeight: 1.12
    letterSpacing: "-.012em"
  title:
    fontFamily: "Instrument Serif, Tiro Bangla, Georgia, serif"
    fontSize: "20px"
    fontWeight: 400
    lineHeight: 1.2
    letterSpacing: "-.012em"
  body:
    fontFamily: "Inter Variable, Tiro Bangla, system-ui, sans-serif"
    fontSize: "14px"
    fontWeight: 450
    lineHeight: 1.5
  label:
    fontFamily: "Inter Variable, Tiro Bangla, system-ui, sans-serif"
    fontSize: "13.5px"
    fontWeight: 560
rounded:
  input: "13px"
  chip: "14px"
  button: "18px"
  tile: "20px"
  card: "24px"
  sheet: "26px"
  hero: "28px"
  sidebar: "30px"
spacing:
  tight: "8px"
  row: "12px"
  grid: "16px"
  card: "20px 22px"
components:
  button:
    backgroundColor: "{colors.well}"
    textColor: "{colors.ink}"
    rounded: "{rounded.button}"
    height: "36px"
    padding: "0 15px"
  button-primary:
    backgroundColor: "{colors.accent}"
    textColor: "{colors.accent-ink}"
    rounded: "{rounded.button}"
    height: "36px"
    padding: "0 15px"
  card:
    backgroundColor: "{colors.card}"
    textColor: "{colors.ink}"
    rounded: "{rounded.card}"
    padding: "20px 22px"
  input:
    backgroundColor: "{colors.card}"
    textColor: "{colors.ink}"
    rounded: "{rounded.input}"
    height: "40px"
    padding: "0 13px"
---

# Dinlipi: design

## Overview
A desktop planner for one person, on their own Mac. Pan-India, with Bengal at its heart.

**Who:** someone who is 23 and works at a fast tech startup, across several client projects. Work, a side project, friends, the gym, plants, a lot of books, money that has to last till payday. Indian, not devotional.

**Why:** they want a planner they *want* to open. The reference reels (Softhour) set the bar for layout, feel and motion;
all artwork here is drawn new.

### What makes it this and not another planner
- One living scene across the top of Today. It changes every day, with the time of day, and on festivals. Each habit ticked adds one thing to it; all done triggers a finale.
- Direct-manipulation cards: pour water, drag the moon, see today’s food on the thali, light a candle to focus, fill a gullak, pull a book off the shelf.
- Work is a full workspace: a board with notes, steps, links and a history on every task; meeting notes that file their own action items, decisions and questions; a log of what shipped; a stand-up that writes itself.
- Indian by structure, not by sticker: official 2027 holidays, lakh/crore, UPI, SIP/EMI, sabzi-mandi list, April–March year. Festivals are days out with friends and family, never duties.
- Stories: a row of small ones under the scene, new every day. Each is something to do, can go into the week with one tap, and can be kept with a line as a moment in the Journal.

- Recipes live inside Meals. Each has a wide cover and a taller card photo, found online, uploaded, pasted, dropped or taken from a link, and every time it's cooked goes in a kitchen journal. Photos are kept as files on this Mac and travel inside backups. A drawn dish stands in where there's no photo.

### Goals
Today, Calendar, Meals, Work, Study, Money, Library, Wellbeing, Goals, Journal, Notes, Settings. Works offline. Data only on this Mac, with backups. Book titles (for covers) and recipe photo searches are the only things sent out.
### Not doing
Bank connection, calendar sync, phone version, accounts, investment advice.

### Approaches considered
1. Electron + React + canvas/WebGL (chosen): same rendering engine everywhere, GPU scenes, real app window.
2. Tauri: smaller, but needs Rust and Safari's engine; harder to verify motion.
3. Web page: no Dock app, weaker storage.

## Colors
The day's scene colours the whole app. Two hues are set from it in `src/App.tsx`: `--h` for paper and ink, `--a` for the accent. The values above use the defaults, 300 and 340. The source of truth is `src/styles/app.css`.

| Scene | Paper hue | Accent hue |
|---|---|---|
| pond | 350 | 355 |
| darjeeling | 160 | 158 |
| kerala | 185 | 188 |
| rajasthan | 40 | 32 |
| monsoon | 205 | 178 |
| shantiniketan | 60 | 30 |
| kites | 230 | 25 |
| durga | 210 | 15 |
| diwali | 45 | 38 |
| holi | 340 | 350 |
| eid | 175 | 170 |
| christmas | 300 | 340 |
| room | 285 | 15 |

- **Dark mode** has its own values under `:root[data-dark]`: page `oklch(.205 .035 var(--h))`, card `oklch(.258 .042 var(--h))`, ink `oklch(.955 .014 var(--h))`, accent `oklch(.82 .105 var(--a))`. It is not an inversion of the light set.
- **Item colours** (habits, projects, subjects, budgets) pass one hue in `--c`. Lightness and strength come from shared steps: tint `--tl/--tc`, fill `--fl/--fc`, dot `--dl/--dc`, text `--xl/--xc`.
- **Good and bad** keep fixed hues, 155 and 25, whatever the scene.

## Typography
Instrument Serif for headings and large figures, Inter for the interface, and Tiro Bangla only for Bengali that someone types, such as a book title. All three ship with the app.
- **Display** 44px, or 38px in windows up to 1240px wide. **Headline** 25px. **Title** 20px.
- **Body** 14px at weight 450. **Label** 13.5px at weight 560. Small text is 12.5px.
- Figures in tables and money use tabular numerals (`.num`).

## Layout
A sidebar (88px closed, 226px open) beside one scrolling page, at most 1560px wide. The page is a 12-column grid with 16px gaps. Smallest window: 1080 by 700. Desktop only.

## Elevation & Depth
Two shadows, both tinted by the paper hue: `--shade` for cards, sidebar and scene at rest, `--lift` for sheets, menus and toasts.

## Shapes
Soft and round. Corners grow with the object, from inputs (13px) to the sidebar (30px). Buttons, chips and switches are full pills. Ticks are circles.

## Components
- **Scene:** a canvas across the top of Today with the greeting over a veil. Each finished habit adds one object. All done plays the finale.
- **Stories:** round previews with an accent ring until seen. A story opens out of its preview into a tall card over a dark backdrop, three slides, moving on by itself and stopping while held. Words sit on a shade at the foot, at least 4.5:1 over every picture.
- **Moments:** kept stories, as small framed pictures with a handwritten-length line, in the Journal.
- **Work board:** five tinted columns (To do, Doing, In review, Stuck, Done). Done hides under 1240px. Cards show kind, project, date and marks for steps, notes and links; anything more is on the task's sheet. Cards that leave a column go at once, with no fade.
- **Meeting notes:** list beside editor. A line starting `[]`, `!` or `?` leaves the notes on Enter and lands in its section below.
- **Buttons:** quiet by default, one filled accent button per sheet, `ghost` for minor actions, `bad` text for deleting. They shrink slightly when pressed (.965) and drop to half opacity when disabled.
- **Cards:** a title and one action in the header, content below.
- **Inputs:** a 1.5px outline that turns accent with a soft 3px ring on focus.
- **Chips and segments:** 28px chips tinted by their hue. Segments slide a marker between choices.
- **Sheets:** 480px, or 760px when wide. They rise in over .28s and leave in .16s.
- **Toasts:** bottom centre, with Undo where something can be undone.
- **Keyboard focus:** a 2.5px accent outline, everywhere.

## Motion
Springs for things you touch (`--spring`), `--out` for interface changes at 160 to 350ms, slow drift for scenes.
- Full 60 frames a second in use, about 30 after 15 seconds idle, about 20 when another app is in front, stopped when hidden (`src/ui/pace.ts`).
- Reduced motion, from macOS or Settings, cuts transitions to an instant.

## Do's and Don'ts
### Do:
- **Do** take colours from the variables, so a new screen follows the day's scene.
- **Do** build Indian detail into structure: lakh and crore, UPI, April to March years.
- **Do** check light and dark, and text contrast, on every new screen.
### Don't:
- **Don't** use Bengali script or the Bengali calendar in the interface. The culture shows in places, food, books and festivals.
- **Don't** suggest puja, fasting or any religious habit. If someone wants one, they can type it.
- **Don't** fix a page or card to one hue.
- **Don't** reuse the good and bad colours for ordinary items.
- **Don't** copy artwork from the reference reels. Everything is drawn new.

## Meals are plates of single things
- A meal is a list of parts (`Meal.parts`): Bhat, Dal, Lau chingri. The name shown is written from the parts.
- `src/data/foods.ts` holds about 330 single foods with what to buy and other spellings. `dishes.ts` holds ready plates made of those.
- Typing a list with commas adds each thing. One wrong letter is forgiven. Anything unknown stays exactly as typed.
- "Your plates" and the suggestions learn only from plates made by hand or eaten, never from auto-filled ones.
- Meals saved before this open as separate things; nothing in the saved file is rewritten until that meal is saved again.
