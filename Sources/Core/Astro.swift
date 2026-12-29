import Foundation
// Where the sun and moon are. The formulas follow the Astronomy Engine by Don Cross (MIT licence).
private let RAD = Double.pi / 180, ASEC = 4.848136811095359935899141e-6, CAU = 173.1446326846693, KMAU = 1.4959787069098932e8, TAU2 = 2 * Double.pi, ARCS = 3600 * (180 / Double.pi)
typealias V3 = (x: Double, y: Double, z: Double)
private func len(_ v: V3) -> Double { (v.x * v.x + v.y * v.y + v.z * v.z).squareRoot() }
/// Days since noon on 1 January 2000, by the clock and by the planets.
struct AT { let ut: Double, tt: Double
  init(_ u: Double) { ut = u; tt = u + AT.delta(u) / 86400 }
  init(_ d: Date) { self.init((Double(ms(d)) - 946728000000) / 864e5) }
  var date: Date { Date(timeIntervalSince1970: ((946728000000 + ut * 864e5) / 1).rounded(.down) / 1000) }
  func plus(_ d: Double) -> AT { AT(ut + d) }
  static func delta(_ ut: Double) -> Double { let y = 2000 + (ut - 14) / 365.24217
    if y < 1986 { let u = y - 1975; return 45.45 + 1.067 * u - u * u / 260 - u * u * u / 718 }
    if y < 2005 { let u = y - 2000, u2 = u * u; return 63.86 + 0.3345 * u - 0.060374 * u2 + 0.0017275 * u2 * u + 0.000651814 * u2 * u2 + 0.00002373599 * u2 * u2 * u }
    if y < 2050 { let u = y - 2000; return 62.92 + 0.32217 * u + 0.005589 * u * u }
    let u = (y - 1820) / 100; return y < 2150 ? -20 + 32 * u * u - 0.5628 * (2150 - y) : -20 + 32 * u * u }
}
private func earth(_ a: AT) -> V3 {
  let t = a.tt / 365250; func f(_ m: [[Double]], _ clamp: Bool) -> Double { var p = 1.0, c = 0.0; for s in m { var sum = 0.0, i = 0; while i < s.count { sum += s[i] * cos(s[i + 1] + t * s[i + 2]); i += 3 }; var inc = p * sum; if clamp { inc = inc.truncatingRemainder(dividingBy: TAU2) }; c += inc; p *= t }; return c }
  let lon = f(AstroTables.lon, true), lat = f(AstroTables.lat, false), r = f(AstroTables.rad, false), x = r * cos(lat) * cos(lon), y = r * cos(lat) * sin(lon), z = r * sin(lat)
  return (x + 0.000000440360 * y - 0.000000190919 * z, -0.000000479966 * x + 0.917482137087 * y - 0.397776982902 * z, 0.397776982902 * y + 0.917482137087 * z)
}
private struct Tilt { let dpsi: Double, ee: Double, mobl: Double, tobl: Double
  init(_ a: AT) { let t = a.tt / 36525; func m(_ x: Double) -> Double { x.truncatingRemainder(dividingBy: 1296000) * ASEC }
    let elp = m(1287104.79305 + t * 129596581.0481), f = m(335779.526232 + t * 1739527262.8478), d = m(1072260.70369 + t * 1602961601.2090), om = m(450160.398036 - t * 6962890.5431)
    var dp = (-172064161.0 - 174666.0 * t) * sin(om) + 33386.0 * cos(om), de = (92052331.0 + 9086.0 * t) * cos(om) + 15377.0 * sin(om)
    var g = 2 * (f - d + om); dp += (-13170906.0 - 1675.0 * t) * sin(g) - 13696.0 * cos(g); de += (5730336.0 - 3015.0 * t) * cos(g) - 4587.0 * sin(g)
    g = 2 * (f + om); dp += (-2276413.0 - 234.0 * t) * sin(g) + 2796.0 * cos(g); de += (978459.0 - 485.0 * t) * cos(g) + 1374.0 * sin(g)
    g = 2 * om; dp += (2074554.0 + 207.0 * t) * sin(g) - 698.0 * cos(g); de += (-897492.0 + 470.0 * t) * cos(g) - 291.0 * sin(g)
    dp += (1475877.0 - 3633.0 * t) * sin(elp) + 11817.0 * cos(elp); de += (73871.0 - 184.0 * t) * cos(elp) - 1924.0 * sin(elp)
    dpsi = -0.000135 + dp * 1e-7; let deps = 0.000388 + de * 1e-7
    let p1 = (-0.0000000434 * t - 0.000000576) * t + 0.00200340, p2 = (p1 * t - 0.0001831) * t - 46.836769
    mobl = (p2 * t + 84381.406) / 3600; tobl = mobl + deps / 3600; ee = dpsi * cos(mobl * RAD) / 15 }
}
/// From the year 2000's axes to the day's own.
private func precess(_ v: V3, _ a: AT) -> V3 {
  let t = a.tt / 36525, e0 = 84381.406
  let ps1 = (-0.0000000951 * t + 0.000132851) * t - 0.00114045, psia = ((ps1 * t - 1.0790069) * t + 5038.481507) * t * ASEC
  let om1 = (0.0000003337 * t - 0.000000467) * t - 0.00772503, omega = (((om1 * t + 0.0512623) * t - 0.025754) * t + e0) * ASEC
  let ch1 = (-0.0000000560 * t + 0.000170663) * t - 0.00121197, chi = ((ch1 * t - 2.3814292) * t + 10.556403) * t * ASEC
  let sa = sin(e0 * ASEC), ca = cos(e0 * ASEC), sb = sin(-psia), cb = cos(-psia), sc = sin(-omega), cc = cos(-omega), sd = sin(chi), cd = cos(chi)
  let xx = cd * cb - sb * sd * cc, yx = cd * sb * ca + sd * cc * cb * ca - sa * sd * sc, zx = cd * sb * sa + sd * cc * cb * sa + ca * sd * sc
  let xy = -sd * cb - sb * cd * cc, yy = -sd * sb * ca + cd * cc * cb * ca - sa * cd * sc, zy = -sd * sb * sa + cd * cc * cb * sa + ca * cd * sc
  let xz = sb * sc, yz = -sc * cb * ca - sa * cc, zz = -sc * cb * sa + cc * ca
  return (xx * v.x + yx * v.y + zx * v.z, xy * v.x + yy * v.y + zy * v.z, xz * v.x + yz * v.y + zz * v.z)
}
private func nutate(_ v: V3, _ k: Tilt) -> V3 {
  let m = k.mobl * RAD, t = k.tobl * RAD, p = k.dpsi * ASEC, cm = cos(m), sm = sin(m), ct = cos(t), st = sin(t), cp = cos(p), sp = sin(p)
  let xx = cp, yx = -sp * cm, zx = -sp * sm, xy = sp * ct, yy = cp * cm * ct + sm * st, zy = cp * sm * ct - cm * st, xz = sp * st, yz = cp * cm * st - sm * ct, zz = cp * sm * st + cm * ct
  return (xx * v.x + yx * v.y + zx * v.z, xy * v.x + yy * v.y + zy * v.z, xz * v.x + yz * v.y + zz * v.z)
}
private func eclipticLon(_ v: V3, _ k: Tilt) -> Double { let c = cos(k.tobl * RAD), s = sin(k.tobl * RAD), l = atan2(v.y * c + v.z * s, v.x) / RAD; return l < 0 ? l + 360 : l }
private func sunOfDate(_ a: AT) -> V3 { let e = earth(a); return nutate(precess((-e.x, -e.y, -e.z), a), Tilt(a)) }
func sunLon(_ d: Date) -> Double { let a = AT(d).plus(-1 / CAU); return eclipticLon(sunOfDate(a), Tilt(a)) }
private struct Moon { let lon: Double, lat: Double, dist: Double
  init(_ a: AT) {
    let T = a.tt / 36525, T2 = T * T; func S(_ p: Double) -> Double { sin(TAU2 * p) }; func frac(_ x: Double) -> Double { x - x.rounded(.down) }
    let s1 = S(0.19833 + 0.05611 * T), s2 = S(0.27869 + 0.04508 * T), s3 = S(0.16827 - 0.36903 * T), s4 = S(0.34734 - 5.37261 * T), s5 = S(0.10498 - 5.37899 * T), s6 = S(0.42681 - 0.41855 * T), s7 = S(0.14943 - 5.37511 * T)
    let dl0a = 0.84 * s1 + 0.31 * s2 + 14.27 * s3, dl0 = dl0a + 7.26 * s4 + 0.28 * s5 + 0.24 * s6
    let dla = 2.94 * s1 + 0.31 * s2 + 14.27 * s3, dl = dla + 9.34 * s4 + 1.12 * s5 + 0.83 * s6, dls = -6.40 * s1 - 1.89 * s6
    let dfa = 0.21 * s1 + 0.31 * s2 + 14.27 * s3, df = dfa - 88.70 * s4 - 15.30 * s5 + 0.24 * s6 - 1.86 * s7, dd = dl0 - dls
    let dgam = -3332e-9 * S(0.59734 - 5.37261 * T) - 539e-9 * S(0.35498 - 5.37899 * T) - 64e-9 * S(0.39943 - 5.37511 * T)
    let L0 = TAU2 * frac(0.60643382 + 1336.85522467 * T - 0.00000313 * T2) + dl0 / ARCS, L = TAU2 * frac(0.37489701 + 1325.55240982 * T + 0.00002565 * T2) + dl / ARCS
    let LS = TAU2 * frac(0.99312619 + 99.99735956 * T - 0.00000044 * T2) + dls / ARCS, F = TAU2 * frac(0.25909118 + 1342.22782980 * T - 0.00000892 * T2) + df / ARCS, D = TAU2 * frac(0.82736186 + 1236.85308708 * T - 0.00000397 * T2) + dd / ARCS
    let arg = [L, LS, F, D], top = [4, 3, 4, 6], fac = [1.000002208, 0.997504612 - 0.002495388 * T, 1.000002708 + 139.978 * dgam, 1.0]
    var co = [[Double]](repeating: [Double](repeating: 0, count: 13), count: 4), si = co
    for i in 0..<4 { co[i][6] = 1; co[i][7] = cos(arg[i]) * fac[i]; si[i][7] = sin(arg[i]) * fac[i]; for j in stride(from: 2, through: top[i], by: 1) { let c = co[i][5 + j], s = si[i][5 + j]; co[i][6 + j] = c * co[i][7] - s * si[i][7]; si[i][6 + j] = s * co[i][7] + c * si[i][7] }; for j in 1...top[i] { co[i][6 - j] = co[i][6 + j]; si[i][6 - j] = -si[i][6 + j] } }
    func term(_ q: ArraySlice<Double>) -> (Double, Double) { var x = 1.0, y = 0.0; for (k, v) in q.enumerated() where v != 0 { let c = co[k][6 + Int(v)], s = si[k][6 + Int(v)]; (x, y) = (x * c - y * s, y * c + x * s) }; return (x, y) }
    var dlam = 0.0, ds = 0.0, gam = 0.0, sinpi = 3422.7, i = 0; let q = AstroTables.sol
    while i < q.count { let (x, y) = term(q[(i + 4)..<(i + 8)]); dlam += q[i] * y; ds += q[i + 1] * y; gam += q[i + 2] * x; sinpi += q[i + 3] * x; i += 8 }
    var N = 0.0; i = 0; let nn = AstroTables.n; while i < nn.count { N += nn[i] * term(nn[(i + 1)..<(i + 5)]).1; i += 5 }
    dlam += 0.82 * S(0.7736 - 62.5512 * T) + 0.31 * S(0.0466 - 125.1025 * T) + 0.35 * S(0.5785 - 25.1042 * T) + 0.66 * S(0.4591 + 1335.8075 * T)
    dlam += 0.64 * S(0.3130 - 91.5680 * T) + 1.14 * S(0.1480 + 1331.2898 * T) + 0.21 * S(0.5918 + 1056.5859 * T) + 0.44 * S(0.5784 + 1322.8595 * T)
    dlam += 0.24 * S(0.2275 - 5.7374 * T) + 0.28 * S(0.2965 + 2.6929 * T) + 0.33 * S(0.3132 + 6.3368 * T)
    let s = F + ds / ARCS, sec = (1.000002708 + 139.978 * dgam) * (18518.511 + 1.189 + gam) * sin(s) - 6.24 * sin(3 * s) + N
    lon = TAU2 * frac((L0 + dlam / ARCS) / TAU2); lat = Double.pi / 648000 * sec; dist = ARCS * (6378.1366 / KMAU) / (0.999953253 * sinpi)
  }
  func ofDate(_ k: Tilt) -> V3 { let c = dist * cos(lat), v: V3 = (c * cos(lon), c * sin(lon), dist * sin(lat)), o = k.mobl * RAD; return nutate((v.x, v.y * cos(o) - v.z * sin(o), v.y * sin(o) + v.z * cos(o)), k) }
}
private func moonLon(_ a: AT) -> Double { let k = Tilt(a); return eclipticLon(Moon(a).ofDate(k), k) }
func moonLon(_ d: Date) -> Double { moonLon(AT(d)) }
/// How far the moon is ahead of the sun, 0 to 360.
private func moonPhase(_ a: AT) -> Double { mod(moonLon(a) - eclipticLon(sunOfDate(a), Tilt(a)), 360) }
func moonPhase(_ d: Date) -> Double { moonPhase(AT(d)) }
/// How much of the moon is lit, 0 to 1.
func moonLit(_ d: Date) -> Double { let a = AT(d), m = Moon(a).ofDate(Tilt(a)), s = sunOfDate(a), h: V3 = (m.x - s.x, m.y - s.y, m.z - s.z), c = (m.x * h.x + m.y * h.y + m.z * h.z) / (len(m) * len(h)); return (1 + max(-1, min(1, c))) / 2 }
func newMoon(after d: Date, within days: Double) -> Date? {
  func f(_ u: Double) -> Double { let p = moonPhase(AT(u)); return p > 180 ? p - 360 : p }
  let a = AT(d).ut; var ya = moonPhase(AT(a)); if ya > 0 { ya -= 360 }; let guess = -29.530588 * ya / 360; if guess - 1.5 > days { return nil }
  var lo = a + max(0, guess - 1.5), hi = a + min(days, guess + 1.5); guard f(lo) < 0, f(hi) >= 0 else { return nil }; for _ in 0..<40 { let m = (lo + hi) / 2; if f(m) < 0 { lo = m } else { hi = m } }; return AT(hi).date
}
/// Minutes from the start until the sun next crosses the horizon, going up or down.
func sunCrossing(_ start: Date, lat: Double, lon: Double, up: Bool, within days: Double) -> Double? {
  let phi = lat * RAD, fl = 0.996647180302104, c = 1 / hypot(cos(phi), fl * sin(phi)), ach = 6378.1366 * c + 0.01, ash = 6378.1366 * fl * fl * c + 0.01
  let T = 288.15 - 0.0065 * 10, density = pow(288.15 / T, -5.25577) / (T / 288.15), target = -(34.0 / 60) * density
  func f(_ u: Double) -> Double {
    let a = AT(u), k = Tilt(a), t = a.tt / 36525; var th = 360 * (0.7790572732640 + 0.00273781191135448 * u + u.truncatingRemainder(dividingBy: 1)).truncatingRemainder(dividingBy: 1); if th < 0 { th += 360 }
    let g1 = (-0.0000000368 * t - 0.000029956) * t - 0.00000044, st = 15 * k.ee + 0.014506 + ((g1 * t + 1.3915817) * t + 4612.156534) * t, gst = mod(st / 3600 + th, 360), l = (gst + lon) * RAD
    var lt = 0.0, e: V3 = (0, 0, 0); for _ in 0..<4 { e = earth(a.plus(-lt)); lt = len(e) / CAU }; let s = nutate(precess((-e.x, -e.y, -e.z), a), k)
    let v: V3 = (s.x - ach * cos(phi) * cos(l) / KMAU, s.y - ach * cos(phi) * sin(l) / KMAU, s.z - ash * sin(phi) / KMAU), d = len(v)
    let alt = asin((v.x * cos(phi) * cos(l) + v.y * cos(phi) * sin(l) + v.z * sin(phi)) / d) / RAD + asin(695700.0 / KMAU / d) / RAD - target; return up ? alt : -alt
  }
  let u0 = AT(start).ut; var a = u0, fa = f(a); while a < u0 + days { let b = a + 1.0 / 24, fb = f(b); if fa < 0 && fb >= 0 { var lo = a, hi = b; for _ in 0..<30 { let m = (lo + hi) / 2; if f(m) < 0 { lo = m } else { hi = m } }; return hi > u0 + days ? nil : (hi - u0) * 1440 }; a = b; fa = fb }; return nil
}
func mod(_ x: Double, _ m: Double) -> Double { let r = x.truncatingRemainder(dividingBy: m); return r < 0 ? r + m : r }
