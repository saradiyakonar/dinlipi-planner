import SwiftUI
@testable import Core
@testable import Links
/// Your own repos, the ones you touched last first.
struct Repos: View { let onProject: (String) -> Void; @State private var all = false
  private func make(_ r: Repo) { let id = uid(); update { d in d.projects.append(Project(id: id, name: rx("[-_]+").sub(r.name, " ").cap.cut(50), hue: HUES[d.projects.count * 3 % HUES.count], about: r.about.orNil, personal: true, repos: [r.repo])) }; toast("\(r.name) is a project now", icon: "repo") { update { $0.projects.drop(id) } }; syncAgain(); onProject(id) }
  var body: some View { if let who = S.settings.links.mine { let own = desk.own, list = (own ?? []).filter { !$0.fork && !$0.old }, rest = (own ?? []).filter { $0.fork || $0.old }, show = all ? list + rest : Array((list.isEmpty ? rest : list).prefix(9)), more = (own?.count ?? 0) - show.count
      Card("Your repos", sub: own.map { "\($0.count)" }) { if own == nil { Text(desk.busy.contains(.github) ? "Fetching your repos…" : "Press Sync to fetch your repos.").t().fg(T.ink2) } else if own!.isEmpty { Empty("No repos yet", who.how == "name" ? "There’s nothing public on this account. Connect with a key to see private ones." : "What you create on GitHub shows up here.", icon: "repo") } else {
          Rows(min: 250, 12) { ForEach(show) { cell($0) } }
          if more > 0 || all { Btn(all ? "Show fewer" : "\(more) more", .ghost, small: true) { all.toggle() }.padding(.top, 12) } } } } }
  private func cell(_ r: Repo) -> some View { let p = S.projects.first { $0.repos?.contains { $0.low == r.repo.low } == true }
    return VStack(alignment: .leading, spacing: 6) { Press(1, { openLink(r.url) }) { o in HStack(spacing: 7) { Text(r.name).underline(o).t(14, 560).one(); if r.private { Icon("lock", 13) } } }.help("Open on GitHub")
      Text(r.about.isEmpty ? "No description" : r.about).sm().fg(T.ink2).lineLimit(2).fixedSize(horizontal: false, vertical: true); Spacer(minLength: 0)
      Wrap(10, 4, last: true) { if !r.lang.isEmpty { HStack(spacing: 5) { Circle().fill(r.color.isEmpty ? T.ink3 : hx(r.color)).frame(width: 9, height: 9); Text(r.lang) } }; Text([r.at.isEmpty ? nil : relDay(dayAt(r.at), ui.day), r.stars > 0 ? plural(r.stars, "star") : nil, r.fork ? "fork" : nil, r.old ? "archived" : nil].said); if let p { Chip(p.name, p.hue) { onProject(p.id) } } else { Btn("Make it a project", .ghost, small: true) { make(r) } } }.sm().fg(T.ink2).frame(minHeight: 28) }
      .padding(.vertical, 14).padding(.horizontal, 16).frame(maxWidth: .infinity, minHeight: 132, alignment: .topLeading).plate(18, T.well) } }
