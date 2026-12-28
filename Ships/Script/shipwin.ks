global SwOn is false.
global SwAlive is 0.
global SwWin is 0.
global SwMini is 0.
when time:seconds > SwAlive then {
    set SwAlive to time:seconds + 1.
    for pt in ship:modulesnamed("kOSProcessor") {
        if pt:volume:name = "watchdog" { pt:connection:sendmessage("ping"). }
    }
    return true.
}

function SwRow {
    parameter box, ht.
    local rw is box:addhlayout().
    set rw:style:height to ht.
    set rw:style:width to 494.
    return rw.
}

function SwStep {
    parameter box, key, name, ht, w1, wf, act, top.
    local rw is SwRow(box, ht).
    set rw:style:width to 89 + w1 + wf.
    rw:addspacing(17).
    SwLabel(rw, name, w1, ht, 16, "label").
    SwButton(rw, key + "m", "-", 30, 27, 16, act:bind(-1), top).
    rw:addspacing(6).
    local f is SwLabel(rw, "", wf, 27, 16, "text", "center").
    set f:style:margin:top to top.
    set f:style:bg to "starship_win/field_normal".
    set f:style:border:h to 6.
    set f:style:border:v to 6.
    rw:addspacing(6).
    SwButton(rw, key + "p", "+", 30, 27, 16, act:bind(1), top).
    return f.
}

function SwPair {
    parameter box, name, ht, w1, w2, lead is 17.
    local rw is box:addhlayout().
    set rw:style:height to ht.
    if lead > 0 { rw:addspacing(lead). }
    SwLabel(rw, name, w1, ht, 16, "label").
    return SwLabel(rw, "", w2, ht, 18, "text", "right").
}

function SwSites {
    parameter box, top.
    local p is box:addpopupmenu().
    set p:style:width to 170.
    set p:style:height to 27.
    set p:style:fontsize to 16.
    set p:style:margin:top to top.
    set p:style:padding:left to 10.
    set p:style:border:h to 6.
    set p:style:border:v to 6.
    set p:style:align to "left".
    SwLook(p, "lz" + SW["img"]:length, "field_normal", "field_hover", "field_pressed", "text").
    set p:options to list("Custom", "Current impact", "Launch site", "Off-shore", "Boca Chica sea").
    set p:index to 0.
    set p:onchange to SwSite@:bind(p).
    return p.
}

function SwToggle {
    parameter box, key, act, top.
    local w is box:addbutton("").
    set w:style:width to 43.
    set w:style:height to 29.
    set w:style:margin:top to top.
    SwLook(w, key, "toggle_off", "toggle_off", "toggle_off", "text").
    set w:onclick to act.
    return w.
}

function SwFlip {
    parameter w, key, yes.
    if yes { SwLook(w, key, "toggle_on", "toggle_on", "toggle_on", "text"). }
    else { SwLook(w, key, "toggle_off", "toggle_off", "toggle_off", "text"). }
}

function SwNum {
    parameter n.
    local a is round(abs(n)).
    local s is "" + a.
    if a >= 1000 { set s to s:substring(0, s:length - 3) + " " + s:substring(s:length - 3, 3). }
    if n <= -0.5 { set s to "-" + s. }
    return s.
}

function SwBig {
    parameter n, u.
    return n + "<size=20><color=#9fb0e6>  " + u + "</color></size>".
}

function SwDist {
    parameter m.
    if abs(m) < 1000 { return SwBig(SwNum(m), "m"). }
    if abs(m) < 100000 { return SwBig("" + round(m / 1000, 1), "km"). }
    return SwBig(SwNum(m / 1000), "km").
}

function SwPad {
    parameter n.
    if n < 10 { return "0" + n. }
    return "" + n.
}

function SwClock {
    parameter s.
    local a is floor(abs(s)).
    local h is floor(a / 3600).
    local rw is SwPad(floor(mod(a, 3600) / 60)) + ":" + SwPad(mod(a, 60)).
    if h > 0 { set rw to SwPad(h) + ":" + rw. }
    return rw.
}

function SwBuild {
    parameter links, px, py.
    set SW["m"] to links.
    set SW["img"] to lexicon().
    set SW["next"] to 0.
    set SW["busy"] to 0.
    set SW["page"] to 0.
    set SW["sub2"] to 0.
    set SW["sub3"] to 0.
    set SW["hop"] to false.
    set SW["pick"] to false.
    set SW["said"] to false.
    set SW["plan"] to "".
    set SW["closed"] to false.
    set SW["ask"] to false.
    set SW["main"] to "".

    local w is gui(600, 340).
    set SwWin to w.
    set SW["gui"] to w.
    set w:x to px.
    set w:y to py.
    SwSkin(w).
    set w:skin:popupwindow:bg to "starship_win/field_normal".
    set w:skin:popupwindow:border:h to 6.
    set w:skin:popupwindow:border:v to 6.
    set w:skin:popupmenuitem:fontsize to 16.

    local root is w:addhlayout().
    local rail is root:addvlayout().
    set rail:style:width to 104.
    set rail:style:height to 340.
    set rail:style:bg to "starship_win/rail_bg".
    set rail:style:border:h to 10.
    set rail:style:border:v to 10.
    rail:addspacing(4).
    set SW["tabs"] to list().
    local i is 0.
    for t in list("Plan", "Flight", "Ship", "Settings") {
        local b is rail:addbutton(t).
        set b:style:width to 103.
        set b:style:height to 46.
        set b:style:fontsize to 17.
        set b:style:align to "left".
        set b:style:padding:left to 15.
        set b:style:border:h to 4.
        set b:style:border:v to 4.
        set b:onclick to SwPage@:bind(i).
        SW["tabs"]:add(b).
        set i to i + 1.
    }
    rail:addspacing(104).
    local ab is rail:addhlayout().
    ab:addspacing(10).
    set SW["abort"] to SwButton(ab, "abort", "Abort", 84, 38, 16, SwAbort@, 0, "button_abort").
    SwPic(root, "line", 1, 340).

    local col is root:addvlayout().
    set col:style:width to 495.
    set col:style:height to 340.
    local head is SwRow(col, 44).
    head:addspacing(17).
    set SW["title"] to SwLabel(head, "", 436, 44, 28, "text").
    local x is head:addbutton("").
    set x:style:width to 36.
    set x:style:height to 36.
    set x:style:margin:top to 6.
    SwLook(x, "x", "close_normal", "close_hover", "close_pressed", "text").
    set x:onclick to SwClose@.

    local mid is col:addvlayout().
    set mid:style:height to 244.
    set mid:style:width to 494.
    set SW["body"] to mid.
    set SW["pages"] to list().
    from { local k is 0. } until k = 4 step { set k to k + 1. } do {
        local p is mid:addvlayout().
        set p:style:height to 244.
        set p:style:width to 494.
        SW["pages"]:add(p).
    }
    SwPic(col, "line", 494, 1).

    local foot is SwRow(col, 51).
    foot:addspacing(17).
    set SW["ilink"] to SwPic(foot, "icon_link_ok", 19, 19, 15).
    foot:addspacing(4).
    set SW["link"] to SwLabel(foot, "", 58, 28, 15, "text").
    foot:addspacing(3).
    set SW["ibat"] to SwPic(foot, "icon_battery_ok", 16, 18, 16).
    foot:addspacing(7).
    set SW["bat"] to SwLabel(foot, "", 46, 28, 15, "text").
    foot:addspacing(6).
    set SW["ifuel"] to SwPic(foot, "icon_fuel_ok", 20, 20, 14).
    foot:addspacing(3).
    set SW["fuel"] to SwLabel(foot, "", 46, 28, 15, "text").
    for qq in list(SW["link"], SW["bat"], SW["fuel"]) { set qq:style:margin:top to 11. }
    set SW["gap"] to foot:addspacing(232).
    set SW["no"] to SwButton(foot, "no", "Cancel", 100, 34, 16, SwNo@, 9).
    set SW["gap2"] to foot:addspacing(8).
    set SW["go"] to SwButton(foot, "go", "", 134, 34, 16, SwGo@, 9, "button_main", "dark").

    SwBuildPlan(SW["pages"][0]).
    SwBuildFlight(SW["pages"][1]).
    SwBuildShip(SW["pages"][2]).
    SwBuildSettings(SW["pages"][3]).

    local s is gui(110, 34).
    set SwMini to s.
    set SW["pill"] to s.
    set s:x to px.
    set s:y to py.
    SwSkin(s).
    local sb is SwButton(s, "pill", "Starship", 110, 34, 16, SwOpen@).
    set sb:style:margin:h to 0.
    set sb:style:margin:v to 0.
    SwPage(choose 0 if SwReady() else 1).
    SwButtons("", "").
    set SwOn to true.
}

function SwBuildPlan {
    parameter p.
    set SW["set"] to lexicon().
    p:addspacing(2).
    local a is SwOpt(p, "Mission", 130).
    set SW["set"]["name"] to SwField(a, 330).
    set a to SwOpt(p, "Orbit, km", 130).
    set SW["set"]["orbit"] to SwField(a, 80).
    a:addspacing(36).
    SwLabel(a, "Inclination, °", 134, 35, 16, "label").
    set SW["set"]["incl"] to SwField(a, 80).
    for k in SW["set"]:keys { set SW["set"][k]:onconfirm to SwSet@:bind(k). }
    set SW["fire"] to SwToggle(SwOpt(p, "Insertion burn", 417), "fire", SwFire@, 3).
    set SW["lz1"] to SwSites(SwOpt(p, "Landing site", 130), 4).
    p:addspacing(6).
    set a to SwRow(p, 1).
    a:addspacing(17).
    SwPic(a, "line", 460, 1).
    p:addspacing(4).
    set SW["load"] to SwPair(p, "Payload", 30, 130, 330).
    set a to SwRow(p, 6).
    a:addspacing(17).
    set SW["bar"] to list(SwPic(a, "bar_fill", 1, 6), SwPic(a, "bar_bg", 459, 6)).
    p:addspacing(4).
    set SW["stay"] to SwPair(p, "Propellant left in orbit", 28, 200, 260).
}

function SwBuildFlight {
    parameter p.
    local rw is SwRow(p, 24).
    rw:addspacing(17).
    set SW["nextl"] to SwLabel(rw, "", 310, 24, 16, "label").
    set SW["clock"] to SwLabel(rw, "", 150, 24, 18, "text", "right").
    p:addspacing(13).
    local vw is p:addvlayout().
    set SW["fbox"] to vw.

    local o is vw:addvlayout().
    o:addspacing(17).
    set rw to SwRow(o, 22).
    rw:addspacing(17).
    SwLabel(rw, "Apoapsis", 240, 22, 16, "label").
    SwLabel(rw, "Periapsis", 220, 22, 16, "label").
    set rw to SwRow(o, 44).
    rw:addspacing(17).
    set SW["ends"] to list(SwLabel(rw, "", 240, 44, 34, "text"), SwLabel(rw, "", 235, 44, 34, "text")).
    o:addspacing(26).
    set SW["lz2"] to SwSites(SwOpt(o, "Landing site", 290), 4).
    set SW["prop"] to SwPair(o, "Propellant", 35, 130, 330).

    local d is vw:addvlayout().
    d:addspacing(17).
    local vals is list().
    for qq in list(list("Altitude", "Speed"), list("Vertical speed", "")) {
        set rw to SwRow(d, 22).
        rw:addspacing(17).
        SwLabel(rw, qq[0], 240, 22, 16, "label").
        set SW["fourth"] to SwLabel(rw, qq[1], 220, 22, 16, "label").
        set rw to SwRow(d, 44).
        rw:addspacing(17).
        vals:add(SwLabel(rw, "", 240, 44, 34, "text")).
        vals:add(SwLabel(rw, "", 235, 44, 34, "text")).
        d:addspacing(26).
    }
    set SW["vals"] to vals.

    local m is vw:addvlayout().
    m:addspacing(14).
    set SW["msg"] to list().
    from { local k is 0. } until k = 3 step { set k to k + 1. } do {
        local h is SwRow(m, 58).
        h:addspacing(17).
        local l is SwLabel(h, "", 460, 58, 18, "text").
        set l:style:wordwrap to true.
        SW["msg"]:add(l).
    }
    local k0 is vw:addvlayout().
    k0:addspacing(4).
    set SW["jobs"] to lexicon().
    for k in ManNames:keys {
        local h is SwRow(k0, 38).
        h:addspacing(17).
        local b is SwButton(h, "job" + k, ManNames[k], 170, 31, 16, SwMan@:bind(k), 3).
        set SW["jobs"][k] to list(b, SwLabel(h, "", 290, 38, 16, "label", "right")).
    }

    local r0 is vw:addvlayout().
    r0:addspacing(10).
    set SW["rows"] to list().
    from { local k is 0. } until k = 5 step { set k to k + 1. } do {
        local h is SwRow(r0, 38).
        h:addspacing(17).
        SW["rows"]:add(list(SwLabel(h, "", 170, 38, 16, "label"), SwLabel(h, "", 290, 38, 18, "text", "right"))).
    }
    set SW["views"] to list(o, d, m, k0, r0).
    set SW["view"] to -1.
}

function SwSubs {
    parameter p, k, names.
    local rw is SwRow(p, 28).
    local u is SwRow(p, 3).
    rw:addspacing(17).
    u:addspacing(17).
    set SW["subs" + k] to list().
    set SW["under" + k] to list().
    local i is 0.
    for z in names {
        local b is rw:addbutton(z[0]).
        set b:style:width to z[1].
        set b:style:height to 28.
        set b:style:fontsize to 16.
        for c in list(b:style, b:style:hover, b:style:active, b:style:on, b:style:focused, b:style:hover_on, b:style:active_on, b:style:focused_on) { set c:bg to "". }
        set b:onclick to SwSub@:bind(k, i).
        SW["subs" + k]:add(b).
        SW["under" + k]:add(SwPic(u, "", z[1], 3)).
        rw:addspacing(12).
        u:addspacing(12).
        set i to i + 1.
    }
    SwPic(p, "line", 494, 1).
    set SW["sbox" + k] to p:addvlayout().
    return SW["sbox" + k].
}

function SwBuildShip {
    parameter p.
    local vw is SwSubs(p, 2, list(list("State", 46), list("Orbit", 46), list("Engines", 64), list("Payload", 60), list("Attitude", 66))).
    local a is SwRow(vw, 212).
    a:addspacing(23).
    local tl is a:addvlayout().
    local fl is a:addvlayout().
    set fl:style:width to 25.
    SwPic(a, "ship_body", 39, 188, 13).
    local fr is a:addvlayout().
    set fr:style:width to 26.
    local tr is a:addvlayout().
    set SW["fang"] to list().
    set SW["flap"] to list().
    set SW["fgap"] to list().
    for qq in list(list(tl, "right"), list(tr, "left")) {
        qq[0]:addspacing(34).
        SW["fang"]:add(SwLabel(qq[0], "", 40, 26, 17, "text", qq[1])).
        qq[0]:addspacing(104).
        SW["fang"]:add(SwLabel(qq[0], "", 40, 26, 17, "text", qq[1])).
    }
    for qq in list(list(fl, "left"), list(fr, "right")) {
        for z in list(list("forward", 24, 35), list("aft", 47, 94)) {
            qq[0]:addspacing(z[2]).
            local h is qq[0]:addhlayout().
            set h:style:height to z[1].
            if qq[1] = "left" { SW["fgap"]:add(h:addspacing(10)). }
            local pic is SwPic(h, "flap_" + z[0] + "_" + qq[1] + "_ok", 9, z[1]).
            local ov is 6.
            if z[0] = "aft" { set ov to 2. }
            if qq[1] = "left" { set pic:style:overflow:right to ov. }
            else { set pic:style:overflow:left to ov - 1. }
            SW["flap"]:add(pic).
        }
    }
    a:addspacing(32).
    local t is a:addvlayout().
    set t:style:margin:top to 8.
    set SW["stat"] to list().
    for qq in list("AoA", "Mach", "G", "Dyn. q", "V/S", "CH4", "LOX") { SW["stat"]:add(SwPair(t, qq, 28, 90, 162, 0)). }

    local o is vw:addvlayout().
    o:addspacing(10).
    set SW["orb"] to list().
    for qq in list("Apoapsis", "Periapsis", "Period", "Inclination", "Planned burn") { SW["orb"]:add(SwPair(o, qq, 37, 160, 300)). }

    local h is SwRow(vw, 212).
    h:addspacing(7).
    set SW["att"] to SwPic(h, "", 180, 180, 16).
    h:addspacing(1).
    local c is h:addvlayout().
    set c:style:margin:top to 16.
    local rw is SwRow(c, 42).
    set rw:style:width to 300.
    rw:addspacing(17).
    SwLabel(rw, "Manual re-entry", 229, 42, 16, "label").
    set SW["man"] to SwToggle(rw, "man", SwManual@, 7).
    set SW["aoa"] to SwStep(c, "aoa", "Angle of attack", 42, 142, 58, SwAoa@, 7).
    set SW["roll"] to SwStep(c, "roll", "Roll", 42, 142, 58, SwRoll@, 7).
    set SW["views2"] to list(a, o, SwBuildEngines(vw), SwBuildPayload(vw), h).
    vw:showonly(a).
}

function SwBuildEngines {
    parameter p.
    local h is SwRow(p, 212).
    h:addspacing(17).
    local bay is h:addvlayout().
    set bay:style:width to 200.
    set bay:style:height to 98.
    set bay:style:margin:top to 54.
    set bay:style:bg to "starship_win/engine_bay".
    bay:addspacing(20).
    local a is bay:addhlayout().
    set a:style:height to 26.
    a:addspacing(60).
    local v1 is SwPic(a, "engine_vac_off", 26, 26).
    a:addspacing(7).
    local s1 is SwPic(a, "engine_sea_off", 13, 14, 12).
    a:addspacing(8).
    local v2 is SwPic(a, "engine_vac_off", 26, 26).
    local b is bay:addhlayout().
    set b:style:height to 14.
    b:addspacing(87).
    local s2 is SwPic(b, "engine_sea_off", 13, 14).
    local s3 is SwPic(b, "engine_sea_off", 13, 14).
    bay:addspacing(7).
    local c is bay:addhlayout().
    set c:style:height to 26.
    c:addspacing(87).
    local v3 is SwPic(c, "engine_vac_off", 26, 26).
    set SW["sea"] to list(s1, s2, s3).
    set SW["vac"] to list(v1, v2, v3).
    h:addspacing(24).
    local rw is h:addvlayout().
    set rw:style:margin:top to 8.
    SwLabel(rw, "Sea level", 200, 20, 16, "label").
    set SW["tsea"] to SwLabel(rw, "", 236, 36, 28, "text").
    rw:addspacing(10).
    SwLabel(rw, "Vacuum", 200, 20, 16, "label").
    set SW["tvac"] to SwLabel(rw, "", 236, 36, 28, "text").
    rw:addspacing(28).
    local qq is rw:addhlayout().
    set SW["sw3"] to list().
    local i is 0.
    for z in list(list("Off", 52), list("Sea level", 96), list("Vacuum", 88)) {
        local w is qq:addbutton(z[0]).
        set w:style:width to z[1].
        set w:style:height to 27.
        set w:style:fontsize to 15.
        set w:style:align to "center".
        set w:style:border:h to 6.
        set w:style:border:v to 6.
        set w:onclick to SwEngine@:bind(i).
        SW["sw3"]:add(w).
        set i to i + 1.
    }
    return h.
}

function SwBuildPayload {
    parameter p.
    local h is SwRow(p, 212).
    h:addspacing(27).
    set SW["door"] to SwPic(h, "payload_closed", 136, 170, 21).
    h:addspacing(32).
    local vw is h:addvlayout().
    set vw:style:margin:top to 30.
    local rw is vw:addhlayout().
    set rw:style:height to 46.
    SwLabel(rw, "Door", 90, 46, 16, "label").
    set SW["dstate"] to SwLabel(rw, "", 100, 46, 18, "text", "right").
    rw:addspacing(12).
    set SW["dbtn"] to SwButton(rw, "door", "Open", 80, 28, 15, SwDoor@, 9).
    set SW["mass2"] to SwPair(vw, "Mass", 46, 90, 192, 0).
    set rw to vw:addhlayout().
    set rw:style:height to 46.
    SwLabel(rw, "Solar panels", 239, 46, 16, "label").
    set SW["sun"] to SwToggle(rw, "sun", SwSun@, 8).
    return h.
}

function SwOpt {
    parameter box, name, wd.
    local rw is SwRow(box, 35).
    rw:addspacing(17).
    SwLabel(rw, name, wd, 35, 16, "label").
    return rw.
}

function SwOptFlip {
    parameter box, name, key, act.
    set SW["flips"][key] to SwToggle(SwOpt(box, name, 417), key, act, 3).
}

function SwField {
    parameter rw, wd.
    local f is rw:addtextfield("").
    set f:style:width to wd.
    set f:style:height to 27.
    set f:style:fontsize to 16.
    set f:style:align to "center".
    set f:style:margin:h to 0.
    set f:style:margin:v to 0.
    set f:style:margin:top to 4.
    set f:style:padding:h to 6.
    set f:style:padding:v to 0.
    set f:style:border:h to 6.
    set f:style:border:v to 6.
    SwLook(f, "f" + SW["img"]:length, "field_normal", "field_hover", "field_pressed", "text").
    return f.
}

function SwBuildSettings {
    parameter p.
    set SW["flips"] to lexicon().
    local vw is SwSubs(p, 3, list(list("General", 64), list("Engines", 64))).

    local a is vw:addvlayout().
    set SW["count"] to SwField(SwOpt(a, "Countdown, s", 380), 80).
    set SW["count"]:onconfirm to SwSet@:bind("count").
    SwOptFlip(a, "Automatic mode", "auto", SwTurn@:bind("auto")).
    SwOptFlip(a, "High booster splashdown", "splash", SwTurn@:bind("splash")).
    SwOptFlip(a, "Hide window during flight", "hide", SwTurn@:bind("hide")).
    SwOptFlip(a, "Hide window on F2", "f2", SwPress@:bind("f2")).
    SwOptFlip(a, "Flight log", "log", SwPress@:bind("log")).

    local d is vw:addvlayout().
    set SW["ign"] to list().
    for z in list(list("Ship ignition, %:  sea level / vacuum", 0, 1), list("Boostback ignition, %", 2), list("Landing ignition, %:  centre / middle", 3, 4), list("Failure in flight, %:  ascent / descent", 5, 6)) {
        local rw is SwOpt(d, z[0], choose 294 if z:length = 3 else 380).
        from { local k is 1. } until k = z:length step { set k to k + 1. } do {
            if k = 2 { rw:addspacing(6). }
            local f is SwField(rw, 80).
            set f:onconfirm to SwSetIgn@:bind(z[k]).
            SW["ign"]:add(f).
        }
    }
    set SW["views3"] to list(a, d).
}

function SwSet {
    parameter k, t.
    local n is t:toscalar(-999).
    if k = "name" {
        set MissionName to t:replace(char(34), "").
        SaveToSettings("MissionName", MissionName).
    }
    else if n = -999 { }
    else if k = "count" {
        set TMinusCountdown to max(17, min(600, round(n))).
        SaveToSettings("TMinusCountdown", TMinusCountdown).
        SendFlightSettings().
    }
    else if k = "orbit" {
        set TargetAp to OrbitLimit(n * 1000).
        set OriginalTargetAp to TargetAp.
        SaveToSettings("Target Orbit", TargetAp).
    }
    else { SwInclSet(n). }
    SwFill(0).
    SwFillPlan().
    set SW["next"] to 0.
}

function SwSetIgn {
    parameter k, t.
    set IgnCha[k] to max(0, min(100, t:toscalar(IgnCha[k]))).
    SaveToSettings("IgnChances" + (k + 2), IgnCha[k]).
    SendFlightSettings().
    SwFill(2).
}

function SwTurn {
    parameter k.
    if k = "auto" {
        set fullAuto to not fullAuto.
        SaveToSettings("fullAuto", fullAuto).
    }
    else if k = "hide" {
        set HideGUI to not HideGUI.
        SaveToSettings("HideGUI", HideGUI).
    }
    else {
        set bHighSplashBool to not bHighSplashBool.
        SaveToSettings("highSplash", bHighSplashBool).
    }
    SendFlightSettings().
    set SW["next"] to 0.
}

function SwFill {
    parameter n.
    if n = 0 { SwPut(SW["count"], "" + TMinusCountdown). }
    else {
        from { local k is 0. } until k = 7 step { set k to k + 1. } do { SwPut(SW["ign"][k], "" + IgnCha[k]). }
    }
}

function SwFire {
    set InsFire to not InsFire.
    SaveToSettings("Insertion Burn", InsFire).
    SwFlip(SW["fire"], "fire", InsFire).
}

function SwFillPlan {
    SwFlip(SW["fire"], "fire", InsFire).
    local f is SW["set"].
    SwPut(f["name"], MissionName).
    SwPut(f["orbit"], "" + round(TargetAp / 1000, 1)).
    SwPut(f["incl"], SW["m"]["incl"]:text:replace("°", "")).
}

function SwPress {
    parameter k.
    set SW["m"][k]:pressed to not SW["m"][k]:pressed.
    set SW["next"] to 0.
}

function SwLocked { return LaunchButtonIsRunning or LandButtonIsRunning or InsBusy. }

function SwReady { return Boosterconnected and (ship:status = "PRELAUNCH" or ship:status = "LANDED"). }

function SwShut {
    parameter n.
    return n = 0 and (SwLocked() or not SwReady()) or n = 3 and SwLocked().
}

function SwPage {
    parameter n.
    if SwShut(n) { return. }
    set SW["page"] to n.
    set SW["hop"] to false.
    SW["body"]:showonly(SW["pages"][n]).
    if n = 1 { set SW["title"]:style:fontsize to 28. }
    else {
        set SW["title"]:style:fontsize to 20.
        set SW["title"]:style:textcolor to SwC["text"].
        SwPut(SW["title"], SW["tabs"][n]:text).
    }
    SwTabs().
    if n = 0 { SwFillPlan(). }
    if n > 1 { SwSub(n, SW["sub" + n]). }
    set SW["next"] to 0.
}

function SwTabs {
    from { local k is 0. } until k = 4 step { set k to k + 1. } do {
        local b is SW["tabs"][k].
        if k = SW["page"] { SwLook(b, "tab" + k, "tab_active", "tab_active", "tab_active", "text"). }
        else if SwShut(k) { SwLook(b, "tab" + k, "tab_disabled", "tab_disabled", "tab_disabled", "off"). }
        else { SwLook(b, "tab" + k, "tab_normal", "tab_hover", "tab_active", "label", "text"). }
    }
}

function SwSub {
    parameter g, n.
    set SW["sub" + g] to n.
    SW["sbox" + g]:showonly(SW["views" + g][n]).
    if g = 3 { SwFill(n). }
    local subs is SW["subs" + g].
    from { local k is 0. } until k = subs:length step { set k to k + 1. } do {
        local c is SwC["label"].
        local img is "".
        if k = n { set c to SwC["text"]. set img to "subtab_active". }
        for z in list(subs[k]:style, subs[k]:style:focused) { set z:textcolor to c. }
        for z in list(subs[k]:style:hover, subs[k]:style:active) { set z:textcolor to SwC["text"]. }
        SwBg(SW["under" + g][k], "under" + g + k, img).
    }
    set SW["next"] to 0.
}

function SwButtons {
    parameter no, go.
    if SW["main"] = no + "|" + go { return. }
    set SW["main"] to no + "|" + go.
    local free is 232.
    if no = "" { SW["no"]:hide(). }
    else {
        SwPut(SW["no"], no).
        SW["no"]:show().
        set free to free - 100.
    }
    if go = "" { SW["go"]:hide(). }
    else {
        local wd is 134.
        if go:length < 9 { set wd to 100. }
        set SW["go"]:style:width to wd.
        SwPut(SW["go"], go).
        SW["go"]:show().
        set free to free - wd.
    }
    local slit is choose 0 if go = "" else 8.
    set SW["gap2"]:amount to slit.
    set SW["gap"]:amount to max(0, free - slit).
}

function SwGo {
    local go is SW["go"]:text.
    local k is "".
    if go = "Stop" {
        set SW["m"]["cancel"]:pressed to true.
        return.
    }
    if go = "Start" { set SW["pick"] to false. }
    if go = "Launch" { set k to "launch". }
    if go = "Deorbit" { set k to "land". }
    set SW["next"] to 0.
    if k = "" or SwLocked() {
        set SW["m"]["execute"]:pressed to true.
        return.
    }
    droppriority().
    set SW["m"][k]:pressed to not SW["m"][k]:pressed.
}

function SwNo {
    if SW["no"]:text = "Refuel" { SwRefuel(). }
    else if SW["no"]:text = "Maneuver" {
        ManNear().
        set SW["pick"] to true.
    }
    else if SW["pick"] and not PerformingManeuver { set SW["pick"] to false. }
    else { set SW["m"]["cancel"]:pressed to true. }
    set SW["next"] to 0.
}

function SwAbort {
    if InhibitCancel = 0 and SwLocked() { set SW["m"]["cancel"]:pressed to true. }
}

function SwInclSet {
    parameter a.
    set a to round(max(-180, min(180, a)), 2).
    set SW["m"]["incl"]:text to a + "°".
    SaveToSettings("Launch Inclination", a).
    set SW["next"] to 0.
}

function SwSite {
    parameter p, vw.
    if p:index > 0 and SW["m"]["lz"]:index <> p:index { set SW["m"]["lz"]:index to p:index. }
    set SW["next"] to 0.
}

function SwRefuel {
    droppriority().
    set SW["m"]["refuel"]:pressed to true.
}

function SwManual {
    if AttitudeIsRunning { set SW["m"]["attoff"]:pressed to true. }
    else {
        droppriority().
        set SW["m"]["atton"]:pressed to true.
    }
    set SW["next"] to 0.
}

function SwAoa {
    parameter d.
    set attpitch to max(0, min(85, round(attpitch) + d * 5)).
    set prevattpitch to attpitch.
    set SW["m"]["attp"]:text to "" + attpitch.
    set SW["next"] to 0.
}

function SwRoll {
    parameter d.
    set attroll to max(-60, min(60, round(attroll) + d * 5)).
    set prevattroll to attroll.
    set SW["m"]["attr"]:text to "" + attroll.
    set SW["next"] to 0.
}

function SwEngine {
    parameter n.
    if SwLocked() or ship:status = "PRELAUNCH" { return. }
    local m is SW["m"].
    if n = 0 {
        set m["sl"]:pressed to false.
        set m["vac"]:pressed to false.
        set m["engoff"]:pressed to true.
    }
    else if n = 1 {
        set m["sl"]:pressed to true.
        set m["vac"]:pressed to false.
    }
    else {
        set m["vac"]:pressed to true.
        set m["sl"]:pressed to false.
    }
    set SW["next"] to 0.
}

function SwDoor {
    if SwLocked() { return. }
    droppriority().
    set SW["m"]["door"]:pressed to true.
    set SW["next"] to 0.
}

function SwSun { SwPress("sun"). }

function SwClose {
    set SW["closed"] to true.
    SW["gui"]:hide().
    SW["pill"]:show().
}

function SwOpen {
    set SW["closed"] to false.
    SW["pill"]:hide().
    SW["gui"]:show().
    set SW["next"] to 0.
}

function SwShow {
    if SW["closed"] { SW["pill"]:show(). }
    else { SW["gui"]:show(). }
}

function SwHide {
    SW["gui"]:hide().
    SW["pill"]:hide().
    SW["m"]["g"]:hide().
}

function SwPhase {
    local st is ship:status.
    if AbortLaunchInProgress { return list(0, "Abort", "", "", true). }
    if InsBusy {
        if InsAt = 0 { return list(0, "Orbit trim", "Orbit", "", false). }
        local left is "".
        if InsAt > time:seconds { set left to "T-" + SwClock(InsAt - time:seconds). }
        return list(0, "Insertion burn", "Orbit", left, false).
    }
    if PerformingManeuver {
        if runningprogram = "Performing Burn" { return list(0, ManNames[ManKind], "Orbit", "", false). }
        return list(0, ManNames[ManKind], "Burn", "", false).
    }
    if AutodockingIsRunning { return list(0, choose "Docking" if sdPeer else "Holding", choose "Capture" if sdPeer else "", "", false). }
    if LaunchButtonIsRunning and (st = "PRELAUNCH" or st = "LANDED") { return list(0, "Preparing launch", "Liftoff", "", false). }
    if LaunchButtonIsRunning {
        local met is "".
        if missionTimer > 0 and time:seconds - missionTimer < 86400 { set met to "T+" + SwClock(time:seconds - missionTimer). }
        if not Boosterconnected { return list(0, "Ship burn", "SECO", met, false). }
        if airspeed < 120 { return list(0, "Liftoff", "Ascent", met, false). }
        return list(0, "Ascent", "Hot-staging", met, false).
    }
    local t is "".
    if defined evsleta and OwnFly > 0 and evsleta > sMet { set t to "T-" + SwClock(evsleta - sMet). }
    if OwnFly = 2 {
        if not LandingBurnStarted { return list(1, "Approach", "Landing burn", t, false). }
        if altitude > 280 { return list(1, "Landing burn", "Final approach", t, false). }
        return list(1, "Final approach", "Catch", t, false).
    }
    if InsGoal > 0 and InsAt > time:seconds and not LandButtonIsRunning { return list(0, "Coast", "Insertion burn", "T-" + SwClock(InsAt - time:seconds), false). }
    local down is st = "FLYING" and verticalspeed < 0 or st = "SUB_ORBITAL" or OwnFly = 1 or periapsis < 60000 and altitude > 1000.
    if down {
        if LandingBurnStarted and altitude < 3000 { return list(1, "Landing burn", "Catch", "", false). }
        if InsGoal < 0 and InsAt > time:seconds { return list(1, "Coast", "Entry", "T-" + SwClock(InsAt - time:seconds), false). }
        if altitude > 70000 { return list(1, "Coast to entry", "Peak heating", t, false). }
        if altitude > 35000 { return list(1, "Peak heating", "Glide", t, false). }
        return list(1, "Glide", "Landing burn", t, false).
    }
    if LandButtonIsRunning and st <> "LANDED" { return list(1, "Deorbit", "Coast to entry", "", false). }
    if st = "PRELAUNCH" or st = "LANDED" or st = "SPLASHED" {
        if Boosterconnected { return list(0, "Ready to launch", "Liftoff", "", false). }
        return list(1, "Landed", "", "", false).
    }
    if ShipIsDocked { return list(0, "Docked", "", "", false). }
    if SW["pick"] and SwFree() { return list(0, "Maneuver", "", "", false). }
    return list(0, "Orbit", "Deorbit", "", false).
}

function SwTick {
    if not SwOn or SW["closed"] or time:seconds < SW["next"] or time:seconds < SW["busy"] { return. }
    if not SW["gui"]:visible { return. }
    set SW["busy"] to time:seconds + 3.
    local m is SW["m"].
    local st is ship:status.
    local held is SwLocked().
    local ask is InhibitExecute = 0 and (held or PerformingManeuver or AutodockingIsRunning or ClosingIsRunning).
    local said is ask or m["m1"]:text <> "".
    local jump is SW["page"] = 0 and (held or not SwReady() or said and not SW["said"]).
    if jump or ask and not SW["ask"] and SW["page"] <> 1 {
        SwPage(1).
        set SW["hop"] to jump.
    }
    else if SW["hop"] and not said and not held { SwPage(0). }
    set SW["ask"] to ask.
    set SW["said"] to said.
    SwTabs().
    if held and InhibitCancel = 0 { SwLook(SW["abort"], "abort", "button_abort_normal", "button_abort_hover", "button_abort_pressed", "text"). }
    else { SwLook(SW["abort"], "abort", "button_abort_disabled", "button_abort_disabled", "button_abort_disabled", "off"). }

    local fuel is 0.
    if LFShipCap > 0 { set fuel to round(100 * LFShip / LFShipCap). }
    if homeconnection:isconnected {
        SwPut(SW["link"], "COM1").
        if m["log"]:pressed { SwBg(SW["ilink"], "ilink", "icon_link_record"). }
        else { SwBg(SW["ilink"], "ilink", "icon_link_ok"). }
    }
    else {
        SwPut(SW["link"], "NO COM").
        SwBg(SW["ilink"], "ilink", "icon_link_lost").
    }
    if defined ELECcap and ELECcap > 0 {
        local e is round(100 * ship:electriccharge / ELECcap).
        SwPut(SW["bat"], min(100, e) + "%").
        if e < 20 { SwBg(SW["ibat"], "ibat", "icon_battery_low"). }
        else { SwBg(SW["ibat"], "ibat", "icon_battery_ok"). }
    }
    SwPut(SW["fuel"], fuel + "%").
    local fc is "text".
    if fuel < 20 { set fc to "warn". }
    if not SW["img"]:haskey("fc") or SW["img"]["fc"] <> fc {
        set SW["img"]["fc"] to fc.
        set SW["fuel"]:style:textcolor to SwC[fc].
    }

    if SW["page"] = 0 { SwTickPlan(). }
    else if SW["page"] = 1 { SwTickFlight(ask, st). }
    else if SW["page"] = 2 { SwTickShip(). }
    else { SwTickSettings(). }

    if ask and PerformingManeuver { SwButtons("Back", "Start"). }
    else if ask {
        local yes is m["execute"]:text:replace("<b>", ""):replace("</b>", "").
        SwButtons("Cancel", yes:substring(0, 1):toupper + yes:substring(1, yes:length - 1):tolower).
    }
    else if PerformingManeuver or AutodockingIsRunning { SwButtons("", choose "Stop" if InhibitCancel = 0 else ""). }
    else if held { SwButtons("", ""). }
    else if SW["page"] = 0 and m["launch"]:visible { SwButtons("Refuel", "Launch"). }
    else if SW["page"] = 1 and SW["pick"] and SwFree() { SwButtons("Back", ""). }
    else if SW["page"] = 1 and st <> "PRELAUNCH" and st <> "LANDED" {
        SwButtons(choose "Maneuver" if SwFree() else "", choose "Deorbit" if m["land"]:visible and not ShipIsDocked else "").
    }
    else { SwButtons("", ""). }
    set SW["next"] to time:seconds + 0.5.
    set SW["busy"] to 0.
}

function SwLand {
    parameter k.
    if SW["closed"] or SW["page"] <> 1 or SW["view"] <> 1 { return. }
    if k = 0 {
        local name is "Approach".
        if LandingBurnStarted { set name to "Landing burn". }
        if altitude < 280 { set name to "Final approach". }
        if SW["title"]:text <> name {
            set SW["title"]:text to name.
            set SW["nextl"]:text to "Next: Catch".
            set SW["clock"]:text to "".
        }
    }
    else if k = 1 { set SW["vals"][0]:text to SwDist(altitude). }
    else if k = 2 { set SW["vals"][1]:text to SwBig(round(airspeed), "m/s"). }
    else { set SW["vals"][2]:text to SwBig(round(verticalspeed), "m/s"). }
}

function SwFree {
    if SwLocked() or PerformingManeuver or AutodockingIsRunning or OwnFly > 0 { return false. }
    local st is ship:status.
    return st = "ORBITING" or st = "ESCAPING" or st = "SUB_ORBITAL" and altitude > ManFloor() and verticalspeed > 0.
}

function SwMan {
    parameter k.
    set ManKind to k.
    set SW["m"]["man"]:pressed to true.
    set SW["next"] to 0.
}

function SwTickMan {
    for k in ManNames:keys {
        local can is ManNote(k).
        if k = "dock" and ShipIsDocked { set can to list(true, "Docked"). }
        local w is SW["jobs"][k].
        if k = "dock" { SwPut(w[0], choose "Undock" if ShipIsDocked else "Dock"). }
        SwPaint(w[1], "note" + k, can[1], choose "label" if can[0] else "off").
        if can[0] { SwLook(w[0], "job" + k, "button_normal", "button_hover", "button_pressed", "text"). }
        else { SwLook(w[0], "job" + k, "button_disabled", "button_disabled", "button_disabled", "off"). }
    }
}

function SwTickRows {
    local now is 0.
    if PlanKnown() { set now to PlanBook()["prop"] * shipCH4 / 100. }
    local out is list().
    if PerformingManeuver {
        local nd is nextnode.
        local dv is nd:deltav:mag.
        out:add(list("Burn in", SwClock(max(0, nd:eta - BurnDuration / 2)))).
        out:add(list("Delta-v", round(dv, 1) + " m/s")).
        out:add(list("Engine", choose "RCS" if UseRCSforBurn else "Vacuum Raptors")).
        out:add(list("Duration", max(1, round(BurnDuration)) + " s")).
        out:add(list("Propellant after", "")).
        set now to now - ship:mass * (1 - constant:e ^ (-dv / 3432.3)).
    }
    else {
        out:add(list(choose "Target" if sdPeer else "Guest", sdName)).
        out:add(list("Port distance", choose round(sdFar, choose 2 if sdFar < 10 else 0) + " m" if sdPeer else "-")).
        out:add(list("Relative speed", choose round(sdPace, 2) + " m/s" if sdPeer else "-")).
        out:add(list("Step", sdStage)).
        out:add(list("Propellant", "")).
    }
    from { local k is 0. } until k = 5 step { set k to k + 1. } do {
        SwPut(SW["rows"][k][0], out[k][0]).
        if k < 4 { SwPut(SW["rows"][k][1], out[k][1]). }
    }
    if PlanKnown() { SwStay(SW["rows"][4][1], "rowfuel", now). }
    else { SwPut(SW["rows"][4][1], SW["fuel"]:text). }
}

function SwTickFlight {
    parameter ask, st.
    local m is SW["m"].
    local p is SwPhase().
    SwPut(SW["title"], p[1]).
    local tc is "text".
    if p[4] { set tc to "bad". }
    if not SW["img"]:haskey("tc") or SW["img"]["tc"] <> tc {
        set SW["img"]["tc"] to tc.
        set SW["title"]:style:textcolor to SwC[tc].
    }
    if p[2] = "" { SwPut(SW["nextl"], ""). }
    else { SwPut(SW["nextl"], "Next: " + p[2]). }
    SwPut(SW["clock"], p[3]).
    local ground is st = "PRELAUNCH" or st = "LANDED".
    local quiet is runningprogram = "None" or runningprogram = "Input" or runningprogram = "Venting Fuel.." or runningprogram = "Standby for Burn" or runningprogram = "Self-Test Failed".
    local view is 1.
    if PerformingManeuver and hasnode or AutodockingIsRunning { set view to 4. }
    else if ask or m["m1"]:text <> "" and (ground or quiet) { set view to 2. }
    else if SW["pick"] and SwFree() { set view to 3. }
    else if st = "ORBITING" and not LaunchButtonIsRunning and not LandButtonIsRunning { set view to 0. }
    if view <> SW["view"] {
        set SW["view"] to view.
        SW["fbox"]:showonly(SW["views"][view]).
    }
    if view = 2 {
        SwPut(SW["msg"][0], m["m1"]:text).
        SwPut(SW["msg"][1], m["m2"]:text).
        SwPut(SW["msg"][2], m["m3"]:text).
    }
    else if view = 1 {
        local far is TgtLandingzone:position:mag.
        if OwnFly > 0 and defined OwnTower and OwnTower:istype("Vessel") { set far to OwnTower:position:mag. }
        if far > 100000 { set far to vang(-body:position, TgtLandingzone:position - body:position) * constant:degtorad * body:radius. }
        SwPut(SW["vals"][0], SwDist(altitude)).
        SwPut(SW["vals"][1], SwBig(SwNum(airspeed), "m/s")).
        SwPut(SW["vals"][2], SwBig(SwNum(verticalspeed), "m/s")).
        if p[0] = 0 {
            SwPut(SW["fourth"], "Apoapsis").
            SwPut(SW["vals"][3], SwDist(apoapsis)).
        }
        else {
            SwPut(SW["fourth"], "To tower").
            SwPut(SW["vals"][3], SwDist(far)).
        }
    }
    else if view = 3 { SwTickMan(). }
    else if view = 4 { SwTickRows(). }
    else {
        SwPut(SW["ends"][0], SwBig("" + round(apoapsis / 1000, 1), "km")).
        SwPut(SW["ends"][1], SwBig("" + round(periapsis / 1000, 1), "km")).
        SwSync(SW["lz2"]).
        if PlanKnown() { SwStay(SW["prop"], "prop", PlanBook()["prop"] * shipCH4 / 100). }
        else { SwPut(SW["prop"], SW["fuel"]:text). }
    }
}

function SwStay {
    parameter w, key, t.
    local keep is PlanBook()["keep"].
    SwPaint(w, key, round(max(0, t)) + " t, return needs " + keep + " t", choose "ok" if t >= keep else "bad").
}

function SwTickPlan {
    SwSync(SW["lz1"]).
    local incl is SW["m"]["incl"]:text:split("°")[0]:toscalar(0).
    local seen is round(CargoMass) + "|" + round(TargetAp) + "|" + incl.
    if seen = SW["plan"] { return. }
    set SW["plan"] to seen.
    SwFillPlan().
    local cargo is CargoMass / 1000.
    if not PlanKnown() {
        SwPut(SW["load"], round(cargo, 1) + " t").
        SwPut(SW["stay"], "-").
        return.
    }
    local top is PlanMax(TargetAp / 1000, incl).
    SwPaint(SW["load"], "load", round(cargo, 1) + " t of " + round(top) + " t", choose "text" if cargo <= top else "bad").
    local wd is max(1, min(459, round(460 * cargo / max(0.1, top)))).
    set SW["bar"][0]:style:width to wd.
    SwBg(SW["bar"][0], "bar", choose "bar_fill" if cargo <= top else "button_abort_normal").
    set SW["bar"][1]:style:width to 460 - wd.
    SwStay(SW["stay"], "stay", PlanLeft(cargo, TargetAp / 1000, incl)).
}

function SwSync {
    parameter p.
    local i is max(0, SW["m"]["lz"]:index).
    if p:index <> i { set p:index to i. }
}

function SwTickShip {
    if SW["sub2"] = 0 {
        local s is SW["stat"].
        SwPut(s[0], round(vang(facing:forevector, ship:velocity:surface)) + "°").
        local mach is "-".
        local dq is ship:q * constant:atmtokpa.
        if altitude < body:atm:height {
            local tk is body:atm:alttemp(altitude).
            if tk > 0 { set mach to "" + round(airspeed / sqrt(body:atm:adbidx * constant:idealgas / body:atm:molarmass * tk), 1). }
        }
        SwPut(s[1], mach).
        if defined sGsm { SwPut(s[2], "" + round(sGsm, 1)). }
        SwPut(s[3], round(dq, 1) + " kPa").
        SwPut(s[4], SwNum(verticalspeed) + " m/s").
        SwPut(s[5], SW["fuel"]:text).
        if defined OxShip and defined OxShipCap and OxShipCap > 0 { SwPut(s[6], round(100 * OxShip / OxShipCap) + "%"). }
        local fl is SW["m"]["flaps"].
        if fl:length = 4 {
            from { local k is 0. } until k = 4 step { set k to k + 1. } do {
                local a is fl[k]:getmodule("ModuleSEPControlSurface"):getfield("deploy angle").
                SwPut(SW["fang"][k], round(a) + "°").
                local full is 15.
                local ov is 6.
                if k = 1 or k = 3 { set full to 13. set ov to 2. }
                if k > 1 { set ov to ov - 1. }
                local wd is max(1, round(full * cos(min(85, abs(a)))) - ov).
                if SW["flap"][k]:style:width <> wd {
                    set SW["flap"][k]:style:width to wd.
                    if k < 2 { set SW["fgap"][k]:amount to 25 - wd. }
                }
            }
        }
    }
    else if SW["sub2"] = 1 {
        local s is SW["orb"].
        if ship:status = "PRELAUNCH" or ship:status = "LANDED" { for qq in s { SwPut(qq, "-"). } }
        else {
            local o is ship:orbit.
            if o:eccentricity < 1 {
                SwPut(s[0], round(o:apoapsis / 1000, 1) + " km in " + SwClock(eta:apoapsis)).
                SwPut(s[2], SwClock(o:period)).
            }
            else {
                SwPut(s[0], "-").
                SwPut(s[2], "-").
            }
            SwPut(s[1], round(o:periapsis / 1000, 1) + " km in " + SwClock(eta:periapsis)).
            SwPut(s[3], round(o:inclination, 1) + "°").
            if hasnode { SwPut(s[4], round(nextnode:deltav:mag, 1) + " m/s in " + SwClock(nextnode:eta)). }
            else { SwPut(s[4], "-"). }
        }
    }
    else if SW["sub2"] = 2 { SwTickEngines(). }
    else if SW["sub2"] = 3 { SwTickPayload(). }
    else {
        SwFlip(SW["man"], "man", AttitudeIsRunning).
        SwPut(SW["aoa"], round(attpitch) + "°").
        SwPut(SW["roll"], round(attroll) + "°").
        local n is "" + round(max(0, min(180, attpitch))).
        if not SW["img"]:haskey("att") or SW["img"]["att"] <> n {
            set SW["img"]["att"] to n.
            set SW["att"]:style:bg to "starship_img/ShipAttitude/" + n.
        }
    }
}

function SwThrust {
    parameter engs, pics, key, img.
    local sum is 0.
    local bad is false.
    local n is min(engs:length, pics:length).
    from { local k is 0. } until k = n step { set k to k + 1. } do {
        local e is engs[k].
        local s is "_off".
        if e:hassuffix("thrust") {
            set sum to sum + e:thrust.
            if e:thrust > 1 { set s to "_on". }
            else if e:ignition {
                set s to "_ready".
                if throttle > 0.1 { set s to "_failed". set bad to true. }
            }
        }
        SwBg(pics[k], key + k, img + s).
    }
    return list(sum, bad).
}

function SwTickEngines {
    local a is SwThrust(SLEngines, SW["sea"], "sea", "engine_sea").
    local b is SwThrust(VACEngines, SW["vac"], "vac", "engine_vac").
    for qq in list(list(SW["tsea"], a, "cs"), list(SW["tvac"], b, "cv")) {
        SwPut(qq[0], SwNum(qq[1][0]) + " kN").
        local c is "text".
        if qq[1][0] > 1 { set c to "ok". }
        if qq[1][1] { set c to "warn". }
        if not SW["img"]:haskey(qq[2]) or SW["img"][qq[2]] <> c {
            set SW["img"][qq[2]] to c.
            set qq[0]:style:textcolor to SwC[c].
        }
    }
    local cur is 0.
    if VACEngines:length > 0 and VACEngines[0]:hassuffix("ignition") and VACEngines[0]:ignition { set cur to 2. }
    else if SLEngines:length > 0 and SLEngines[0]:hassuffix("ignition") and SLEngines[0]:ignition { set cur to 1. }
    local nm is list("switch3_left", "switch3_mid", "switch3_right").
    from { local k is 0. } until k = 3 step { set k to k + 1. } do {
        if k = cur { SwLook(SW["sw3"][k], "sw" + k, nm[k] + "_on", nm[k] + "_on", nm[k] + "_on", "dark"). }
        else { SwLook(SW["sw3"][k], "sw" + k, nm[k] + "_off", nm[k] + "_hover", nm[k] + "_hover", "label", "text"). }
    }
}

function SwTickPayload {
    updateCargoPage().
    local s is SW["m"]["dstate"]:text.
    SwPut(SW["dstate"], s).
    if s:contains("Open") {
        SwBg(SW["door"], "door1", "payload_open").
        SwPut(SW["dbtn"], "Close").
    }
    else if s:contains("Closed") {
        SwBg(SW["door"], "door1", "payload_closed").
        SwPut(SW["dbtn"], "Open").
    }
    else { SwBg(SW["door"], "door1", "payload_moving"). }
    SwPut(SW["mass2"], round(CargoMass / 1000, 1) + " t").
    SwFlip(SW["sun"], "sun", SW["m"]["sun"]:pressed).
}

function SwTickSettings {
    if SW["sub3"] > 0 { return. }
    local m is SW["m"].
    local x is lexicon("auto", fullAuto, "splash", bHighSplashBool, "hide", HideGUI, "f2", m["f2"]:pressed, "log", m["log"]:pressed).
    for k in x:keys { SwFlip(SW["flips"][k], k, x[k]). }
}
