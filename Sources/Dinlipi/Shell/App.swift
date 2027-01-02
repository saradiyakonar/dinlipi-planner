import SwiftUI
import UniformTypeIdentifiers
@testable import Core
@testable import Links
/// Everything inside the window.
struct AppView: View { private struct Looks: Equatable { let scene: String, tod: String, look: String, motion: String, style: Style? }
  var body: some View { let s = S, on = s.profile.onboarded, p = s.settings
    ZStack { T.bg.ignoresSafeArea()
      if store.ready { if on { HStack(spacing: 0) { Sidebar(); Main() }; TimerPill(); LevelUp(); Opened() } else { Welcome() } }
      if store.saveError { Text("Changes aren’t being saved. Check that your disk has space.").t(14, 560).fg(T.card).padding(.vertical, 9).padding(.horizontal, 18).background(RoundedRectangle(cornerRadius: 18).fill(T.bad)).padding(.top, 10).frame(maxHeight: .infinity, alignment: .top) } }
      .floor().overlay { Toasts() }.fg(T.ink).tint(T.acc).t()
      .onChange(of: Looks(scene: sceneId, tod: tod, look: p.appearance, motion: p.motion, style: p.style)) { setLook() }
      .onChange(of: Fills(on: store.ready && on && p.bookCovers && !s.profile.sample, books: s.books.count), initial: true) { _, v in if v.on { fillCovers() } }
      .onChange(of: "\(store.ready && on)\(s.profile.sample)", initial: true) { if store.ready && on { startLinks() } }
      .onChange(of: "\(ui.day)\(ui.min)\(store.ready && on)", initial: true) { if store.ready && on { sendPings(); sendEvening(); planIfNew(); keepUp() } }
      .onChange(of: busyOn(s, ui.day)) { if store.ready && on { keepUp() } }.onChange(of: wantedOn(s, ui.day).map(\.id)) { if store.ready && on { keepUp() } }
      .onChange(of: "\(store.ready && on)\(p.stayHere == true)", initial: true) { Anywhere.shared.set(store.ready && on && p.stayHere != true) }.onChange(of: p.hidden) { Menus.set() }.onChange(of: p.order) { Menus.set() } }
  private struct Fills: Equatable { let on: Bool, books: Int } }
/// Books and recipes open over whatever page is showing.
private struct Opened: View { var body: some View { let b = ui.book, r = ui.recipe; Color.clear.allowsHitTesting(false)
  .sheet(ui.add, close: { ui.add = false }) { QuickAdd { ui.add = false } }
  .sheet(ui.tell, close: { ui.tell = false }) { TellSheet { ui.tell = false } }.sheet(ui.ahead, close: { ui.ahead = false }) { WeekAhead { ui.ahead = false } }.sheet(ui.cooking != nil, close: { ui.cooking = nil }) { if let c = ui.cooking { CookMode(id: c) { ui.cooking = nil } } }
  .sheet(b != nil, close: { ui.book = nil }, full: b != "new") { if b == "new" { BookSheet { if ui.book == "new" { ui.book = nil } } } else if let b { BookView(id: b) { if ui.book == b { ui.book = nil } } } }
  .sheet(r != nil, close: { ui.recipe = nil }) { if r == "new" { RecipeSheet { if ui.recipe == "new" { ui.recipe = nil } } } else if let r { RecipeView(id: r) { if ui.recipe == r { ui.recipe = nil } }.id(r) } }
  .sheet(ui.evening != nil, close: { ui.evening = nil }) { if let d = ui.evening { LookBack(day: d) { ui.evening = nil } } } } }
private struct Main: View { @State private var at = ScrollPosition(edge: .top); @State private var y = Y(); @State private var back: Double?
  private final class Y { var now = 0.0, most = 0.0 }
  /// A page of notes takes the place of the page it was opened from, which comes back where it was.
  var body: some View { let n = ui.note; ZStack { if let n, S.pages.by(n) != nil { NoteView(id: n).id(n) } else { page } }.onChange(of: n) { was, v in if was == nil { back = y.now } else if v == nil, let b = back { back = nil; DispatchQueue.main.async { at.scrollTo(y: b) } } } }
  private var page: some View { let page = ui.page, sample = S.profile.sample
    return ScrollView { PageView(page: page).id(page).frame(maxWidth: 1560).padding(EdgeInsets(top: 16, leading: 18, bottom: sample ? 84 : 40, trailing: 22)).frame(maxWidth: .infinity) }.scrollPosition($at).onScrollGeometryChange(for: [Double].self) { [$0.contentOffset.y, $0.contentSize.height - $0.containerSize.height] } action: { _, v in y.now = v[0]; y.most = v[1] }.onChange(of: ui.nudge) { _, v in if v.by != 0 { at.scrollTo(y: min(max(0, y.most), max(0, y.now + v.by))) } }.onChange(of: page) { at.scrollTo(edge: .top) }.onChange(of: ui.top) { withAnimation(T.calm ? nil : .out(0.3)) { at.scrollTo(edge: .top) } }.frame(maxWidth: .infinity, maxHeight: .infinity)
      .overlay { Lift().id(page) }.task { try? await Task.sleep(for: .milliseconds(900)); Painted.ready() }
      .overlay(alignment: .bottom) { if sample { HStack(spacing: 14) { Text("You’re looking at sample data.").t(13.5, 520); Btn("Clear it and start mine", .main, small: true) { let was = S; var b = Planner(); b.profile.name = was.profile.name; b.profile.diet = was.profile.diet; b.profile.onboarded = true; b.settings = was.settings; replaceAll(b) } }.padding(EdgeInsets(top: 8, leading: 18, bottom: 8, trailing: 8)).plate(24, T.card, T.lift).padding(.bottom, 40) } } } }
/// A sheet of the page's own colour that clears as a page opens, so it fades in. Fading the page itself means drawing all of it again for every step.
private struct Lift: View { @State private var up = false; var body: some View { T.bg.opacity(up || T.calm ? 0 : 1).allowsHitTesting(false).accessibilityHidden(true).onAppear { withAnimation(.out(0.22)) { up = true } } } }
/// One page.
private struct PageView: View { let page: String
  var body: some View { Group { switch page { case "work": WorkPage(); case "calendar": CalendarPage(); case "money": MoneyPage(); case "meals": MealsPage(); case "study": StudyPage(); case "library": LibraryPage(); case "wellbeing": WellbeingPage(); case "goals": GoalsPage(); case "home": HomePage(); case "journal": JournalPage(); case "notes": NotesPage(); case "settings": SettingsPage(); default: TodayPage() } }.accessibilityElement(children: .contain) } }
// ── Backups ──
private let JSON_ = [UTType.json]
func exportNow() { Saver.now(); let data = Mac.shelf.pack(writePlanner(S)), name = "Dinlipi \(today()).json"; var to: URL?
  if TEST { Tests.asked += 1; to = ENV["DINLIPI_SAVE"].map { URL(fileURLWithPath: $0) } } else { let p = NSSavePanel(); p.nameFieldStringValue = name; p.allowedContentTypes = JSON_; p.directoryURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first; if p.runModal() == .OK { to = p.url } }
  guard let to else { return }; do { try data.write(to: to, options: .atomic); toast("Backup saved", sub: to.path, icon: "download") } catch { toast("The backup couldn’t be saved there. Try another folder.") } }
enum Restored { case none, bad(String), planner(Planner) }
func importNow() -> Restored { var u: URL?; if TEST { Tests.asked += 1; u = ENV["DINLIPI_OPEN"].map { URL(fileURLWithPath: $0) } } else { let p = NSOpenPanel(); p.allowedContentTypes = JSON_; if p.runModal() == .OK { u = p.url } }
  guard let u else { return .none }; guard let d = try? Data(contentsOf: u) else { return .bad("That file couldn’t be opened") }; guard let s = try? readPlanner(Mac.shelf.unpack(d)) else { return .bad("That isn’t a Dinlipi backup, so nothing was changed.") }; return .planner(s) }
