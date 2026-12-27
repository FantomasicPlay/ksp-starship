global SW is lexicon().
global SwOn is false.
global SwC is lexicon(
    "text", rgb(0.953, 0.961, 0.969), "label", rgb(0.624, 0.69, 0.902), "off", rgb(0.31, 0.365, 0.612), "ok", rgb(0.271, 0.831, 0.514),
    "warn", rgb(1, 0.71, 0.18), "bad", rgb(1, 0.38, 0.337), "dark", rgb(0.04, 0.05, 0.173)).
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

function SwPut {
    parameter w, t.
    if w:text <> t { set w:text to t. }
}

function SwBg {
    parameter w, key, img.
    if SW["img"]:haskey(key) and SW["img"][key] = img { return. }
    set SW["img"][key] to img.
    if img = "" { set w:style:bg to "". }
    else { set w:style:bg to "starship_win/" + img. }
}

function SwLabel {
    parameter box, t, wd, ht, fs, col, al is "left".
    local w is box:addlabel(t).
    set w:style:width to wd.
    set w:style:height to ht.
    set w:style:fontsize to fs.
    set w:style:textcolor to SwC[col].
    set w:style:align to al.
    return w.
}

function SwPic {
    parameter box, img, wd, ht, top is 0.
    local w is box:addlabel("").
    set w:style:width to wd.
    set w:style:height to ht.
    set w:style:margin:top to top.
    if img <> "" { set w:style:bg to "starship_win/" + img. }
    return w.
}

function SwLook {
    parameter w, key, a, b, c, col, colh is "".
    if SW["img"]:haskey(key) and SW["img"][key] = a + col { return. }
    set SW["img"][key] to a + col.
    if colh = "" { set colh to col. }
    local s is w:style.
    set s:bg to "starship_win/" + a.
    set s:focused:bg to "starship_win/" + a.
    set s:hover:bg to "starship_win/" + b.
    set s:active:bg to "starship_win/" + c.
    set s:on:bg to "starship_win/" + c.
    set s:hover_on:bg to "starship_win/" + c.
    set s:active_on:bg to "starship_win/" + c.
    set s:focused_on:bg to "starship_win/" + c.
    set s:textcolor to SwC[col].
    set s:focused:textcolor to SwC[col].
    set s:hover:textcolor to SwC[colh].
    set s:active:textcolor to SwC[colh].
    set s:on:textcolor to SwC[colh].
    set s:hover_on:textcolor to SwC[colh].
    set s:active_on:textcolor to SwC[colh].
    set s:focused_on:textcolor to SwC[colh].
}

function SwButton {
    parameter box, key, t, wd, ht, fs, act, top is 0, img is "button", col is "text".
    local w is box:addbutton(t).
    set w:style:width to wd.
    set w:style:height to ht.
    set w:style:fontsize to fs.
    set w:style:align to "center".
    set w:style:margin:top to top.
    set w:style:border:h to 6.
    set w:style:border:v to 6.
    SwLook(w, key, img + "_normal", img + "_hover", img + "_pressed", col).
    set w:onclick to act.
    return w.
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
    SwLook(p, "lz" + top, "field_normal", "field_hover", "field_pressed", "text").
    set p:options to list("Custom", "Current impact", "Launch site", "Off-shore", "Boca Chica sea").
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
    set SW["sub1"] to 0.
    set SW["sub4"] to 0.
    set SW["closed"] to false.
    set SW["ask"] to false.
    set SW["main"] to "".
    set SW["full"] to false.

    local w is gui(600, 340).
    set SwWin to w.
    set SW["gui"] to w.
    set w:x to px.
    set w:y to py.
    set w:style:bg to "starship_win/window_bg".
    set w:style:border:h to 10.
    set w:style:border:v to 10.
    set w:style:padding:h to 0.
    set w:style:padding:v to 0.
    set w:style:margin:h to 0.
    set w:style:margin:v to 0.
    for s in list(w:skin:label, w:skin:button) {
        set s:margin:h to 0.
        set s:margin:v to 0.
        set s:padding:h to 0.
        set s:padding:v to 0.
        set s:border:h to 0.
        set s:border:v to 0.
        set s:wordwrap to false.
        set s:hstretch to false.
        set s:vstretch to false.
    }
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
    for t in list("Flight", "Ship", "Engines", "Payload", "Settings") {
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
    rail:addspacing(58).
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
    from { local k is 0. } until k = 5 step { set k to k + 1. } do {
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
    set SW["gap"] to foot:addspacing(242).
    set SW["no"] to SwButton(foot, "no", "Cancel", 100, 34, 16, SwNo@, 9).
    set SW["gap2"] to foot:addspacing(8).
    set SW["go"] to SwButton(foot, "go", "", 134, 34, 16, SwGo@, 9, "button_main", "dark").

    SwBuildFlight(SW["pages"][0]).
    SwBuildShip(SW["pages"][1]).
    SwBuildEngines(SW["pages"][2]).
    SwBuildPayload(SW["pages"][3]).
    SwBuildSettings(SW["pages"][4]).

    local s is gui(110, 34).
    set SwMini to s.
    set SW["pill"] to s.
    set s:x to px.
    set s:y to py.
    set s:style:bg to "starship_win/window_bg".
    set s:style:border:h to 10.
    set s:style:border:v to 10.
    set s:style:padding:h to 0.
    set s:style:padding:v to 0.
    local sb is SwButton(s, "pill", "Starship", 110, 34, 16, SwOpen@).
    set sb:style:margin:h to 0.
    set sb:style:margin:v to 0.
    SwPage(0).
    SwButtons("", "").
    set SwOn to true.
}

function SwBuildFlight {
    parameter p.
    local rw is SwRow(p, 24).
    rw:addspacing(17).
    set SW["nextl"] to SwLabel(rw, "", 310, 24, 16, "label").
    set SW["clock"] to SwLabel(rw, "", 150, 24, 18, "text", "right").
    p:addspacing(7).
    local ph is p:addvlayout().
    set ph:style:height to 6.
    set SW["phbox"] to ph.
    set SW["ph"] to list().
    for qq in list(list(5, 89), list(8, 54)) {
        local h is SwRow(ph, 6).
        h:addspacing(17).
        local segs is list().
        from { local k is 0. } until k = qq[0] step { set k to k + 1. } do {
            if k > 0 { h:addspacing(4). }
            local g1 is SwPic(h, "phase_next", qq[1], 6).
            set g1:style:border:h to 2.
            set g1:style:border:v to 2.
            segs:add(g1).
        }
        SW["ph"]:add(list(h, segs)).
    }
    local vw is p:addvlayout().
    set SW["fbox"] to vw.

    local f is vw:addvlayout().
    f:addspacing(11).
    set SW["orbit"] to SwStep(f, "orb", "Orbit altitude", 38, 304, 84, SwOrbitAlt@, 5).
    set SW["incl"] to SwStep(f, "inc", "Inclination", 38, 304, 84, SwIncl@, 5).
    set SW["mass1"] to SwPair(f, "Payload", 38, 200, 260).
    set rw to SwRow(f, 38).
    rw:addspacing(17).
    SwLabel(rw, "Landing site", 290, 38, 16, "label").
    set SW["lz1"] to SwSites(rw, 5).
    set rw to SwRow(f, 38).
    rw:addspacing(17).
    SwLabel(rw, "Propellant", 258, 38, 16, "label").
    set SW["prop"] to SwLabel(rw, "", 110, 38, 18, "text", "right").
    rw:addspacing(12).
    set SW["refuel"] to SwButton(rw, "refuel", "Refuel", 80, 27, 15, SwRefuel@, 5).

    local d is vw:addvlayout().
    d:addspacing(17).
    local vals is list().
    for qq in list(list("Altitude", "Speed"), list("Vertical speed", "To tower")) {
        set rw to SwRow(d, 22).
        rw:addspacing(17).
        SwLabel(rw, qq[0], 240, 22, 16, "label").
        SwLabel(rw, qq[1], 220, 22, 16, "label").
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
    set SW["views"] to list(f, d, m).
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
    local vw is SwSubs(p, 1, list(list("State", 46), list("Orbit", 46), list("Attitude", 66))).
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
    set SW["views1"] to list(a, o, h).
    vw:showonly(a).
}

function SwBuildEngines {
    parameter p.
    local h is SwRow(p, 244).
    h:addspacing(17).
    local bay is h:addvlayout().
    set bay:style:width to 200.
    set bay:style:height to 98.
    set bay:style:margin:top to 70.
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
    set rw:style:margin:top to 38.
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
}

function SwBuildPayload {
    parameter p.
    local h is SwRow(p, 244).
    h:addspacing(27).
    set SW["door"] to SwPic(h, "payload_closed", 136, 170, 42).
    h:addspacing(32).
    local vw is h:addvlayout().
    set vw:style:margin:top to 48.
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
    local vw is SwSubs(p, 4, list(list("General", 64), list("Flight", 48), list("Mission", 60), list("Engines", 64), list("Tests", 46))).

    local a is vw:addvlayout().
    set SW["lz2"] to SwSites(SwOpt(a, "Landing site", 290), 4).
    SwOptFlip(a, "Hints", "hints", SwPress@:bind("hints")).
    SwOptFlip(a, "Flight log", "log", SwPress@:bind("log")).
    SwOptFlip(a, "Hide window on F2", "f2", SwPress@:bind("f2")).
    set SW["fullb"] to SwButton(SwOpt(a, "Old menu (tower, docking, crew)", 380), "full", "Open", 80, 27, 15, SwFull@, 4).
    local vv is SwPair(a, "Version", 35, 200, 260).
    set vv:text to Scriptversion.

    local b is vw:addvlayout().
    SwOptFlip(b, "Automatic mode", "auto", SwPress@:bind("auto")).
    SwOptFlip(b, "Hide window during flight", "hide", SwPress@:bind("hide")).
    SwOptFlip(b, "Ask about HSR before launch", "hsr", SwPress@:bind("hsr")).
    SwOptFlip(b, "Dynamic banking on re-entry", "bank", SwPress@:bind("bank")).
    SwOptFlip(b, "Auto-stack ship and booster", "stack", SwPress@:bind("stack")).
    SwOptFlip(b, "Fast script (KX2000)", "cpu", SwPress@:bind("cpu")).

    local c is vw:addvlayout().
    local rw is SwOpt(c, "Mission name", 168).
    set SW["fname"] to SwField(rw, 200).
    rw:addspacing(12).
    SwButton(rw, "bname", "Save", 80, 27, 15, SwSaveName@, 4).
    set rw to SwOpt(c, "Countdown, s (min 17)", 288).
    set SW["fcount"] to SwField(rw, 80).
    rw:addspacing(12).
    SwButton(rw, "bcount", "Save", 80, 27, 15, SwSaveCount@, 4).
    SwOptFlip(c, "High booster splashdown", "splash", SwPress@:bind("splash")).
    SwOptFlip(c, "Booster landing burn 13-5-3", "bl3", SwPress@:bind("bl3")).

    local d is vw:addvlayout().
    set SW["ign"] to list().
    for z in list(list("Ignition, %:  lift-off / boostback", 0, 3), list("Ship:  sea level / vacuum", 1, 2), list("Booster landing:  centre / middle", 4, 5), list("Failure in flight:  ascent / descent", 6, 7)) {
        set rw to SwOpt(d, z[0], 300).
        local f1 is SwField(rw, 74).
        rw:addspacing(12).
        local f2 is SwField(rw, 74).
        SW["ign"]:add(list(z[1], f1)).
        SW["ign"]:add(list(z[2], f2)).
    }
    SwButton(SwOpt(d, "", 380), "bign", "Save", 80, 27, 15, SwSaveIgn@, 4).

    local t is vw:addvlayout().
    SwButton(SwOpt(t, "Ship static fire", 380), "tship", "Start", 80, 27, 15, SwTest@:bind("tship"), 4).
    SwButton(SwOpt(t, "Booster static fire", 380), "tboost", "Start", 80, 27, 15, SwTest@:bind("tboost"), 4).
    set rw to SwOpt(t, "High altitude test, apogee m", 288).
    set SW["fhaft"] to SwField(rw, 80).
    set SW["fhaft"]:text to "10000".
    rw:addspacing(12).
    SwButton(rw, "thaft", "Start", 80, 27, 15, SwTest@:bind("thaft"), 4).
    set SW["note"] to SwLabel(SwOpt(t, "", 1), "", 440, 35, 15, "warn").
    set SW["views4"] to list(a, b, c, d, t).
}

function SwSaveName {
    set SW["m"]["name"]:text to SW["fname"]:text.
    set SW["m"]["namesave"]:pressed to true.
}

function SwSaveCount {
    local n is max(17, round(SW["fcount"]:text:toscalar(17))).
    set SW["fcount"]:text to "" + n.
    set SW["m"]["count"]:text to "" + n.
    set SW["m"]["countsave"]:pressed to true.
}

function SwSaveIgn {
    for z in SW["ign"] {
        local n is SW["m"]["ign"][z[0]].
        local def is n:text:toscalar(100).
        local x is max(0, min(100, z[1]:text:toscalar(def))).
        set z[1]:text to "" + x.
        set n:text to "" + x.
    }
    set SW["m"]["ignsave"]:pressed to true.
}

function SwTest {
    parameter k.
    if SwLocked() or not SW["m"][k]:visible or ship:status <> "PRELAUNCH" and ship:status <> "LANDED" {
        SwPut(SW["note"], "Not available for this vehicle right now").
        return.
    }
    if k = "thaft" { set HAFTAp to max(1000, SW["fhaft"]:text:toscalar(10000)). }
    droppriority().
    set SW["m"][k]:pressed to true.
}

function SwFill {
    parameter n.
    if n = 2 {
        SwPut(SW["fname"], MissionName).
        SwPut(SW["fcount"], "" + TMinusCountdown).
    }
    else if n = 3 {
        local x is list(LOIgnCha, SLIgnCha, VCIgnCha, BBIgnCha, LB1IgnCha, LB2IgnCha, ifIgnCha, ifIgnCha2).
        for z in SW["ign"] {
            SwPut(z[1], "" + x[z[0]]).
            SwPut(SW["m"]["ign"][z[0]], "" + x[z[0]]).
        }
    }
    else if n = 4 { SwPut(SW["note"], ""). }
}

function SwPress {
    parameter k.
    set SW["m"][k]:pressed to not SW["m"][k]:pressed.
    set SW["next"] to 0.
}

function SwLocked { return LaunchButtonIsRunning or LandButtonIsRunning or InsBusy. }

function SwPage {
    parameter n.
    if n = 4 and SwLocked() { return. }
    set SW["page"] to n.
    SW["body"]:showonly(SW["pages"][n]).
    if n = 0 { set SW["title"]:style:fontsize to 28. }
    else {
        set SW["title"]:style:fontsize to 20.
        set SW["title"]:style:textcolor to SwC["text"].
        SwPut(SW["title"], SW["tabs"][n]:text).
    }
    SwTabs().
    if n = 1 or n = 4 { SwSub(n, SW["sub" + n]). }
    set SW["next"] to 0.
}

function SwTabs {
    local held is SwLocked().
    from { local k is 0. } until k = 5 step { set k to k + 1. } do {
        local b is SW["tabs"][k].
        if k = SW["page"] { SwLook(b, "tab" + k, "tab_active", "tab_active", "tab_active", "text"). }
        else if k = 4 and held { SwLook(b, "tab" + k, "tab_disabled", "tab_disabled", "tab_disabled", "off"). }
        else { SwLook(b, "tab" + k, "tab_normal", "tab_hover", "tab_active", "label", "text"). }
    }
}

function SwSub {
    parameter g, n.
    set SW["sub" + g] to n.
    SW["sbox" + g]:showonly(SW["views" + g][n]).
    if g = 4 { SwFill(n). }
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
    local free is 242.
    if no = "" { SW["no"]:hide(). }
    else {
        SwPut(SW["no"], no).
        SW["no"]:show().
        set free to free - 100.
    }
    if go = "" { SW["go"]:hide(). }
    else {
        local wd is 134.
        if go = "Launch" { set wd to 100. }
        if go = "Deorbit & Land" { set wd to 146. }
        set SW["go"]:style:width to wd.
        SwPut(SW["go"], go).
        SW["go"]:show().
        set free to free - wd.
    }
    set SW["gap2"]:amount to 8.
    set SW["gap"]:amount to max(0, free - 8).
}

function SwGo {
    local go is SW["go"]:text.
    local k is "".
    if go = "Launch" { set k to "launch". }
    if go = "Deorbit & Land" { set k to "land". }
    set SW["next"] to 0.
    if k = "" or SwLocked() {
        set SW["m"]["execute"]:pressed to true.
        return.
    }
    droppriority().
    set SW["m"][k]:pressed to not SW["m"][k]:pressed.
}

function SwNo {
    set SW["m"]["cancel"]:pressed to true.
    set SW["next"] to 0.
}

function SwAbort {
    if InhibitCancel = 0 and SwLocked() { set SW["m"]["cancel"]:pressed to true. }
}

function SwOrbitAlt {
    parameter d.
    set TargetAp to max(body:atm:height + 20000, min(400000, TargetAp + d * 5000)).
    set OriginalTargetAp to TargetAp.
    set SW["next"] to 0.
}

function SwIncl {
    parameter d.
    local w is SW["m"]["incl"].
    local a is w:text:split("°")[0]:toscalar(0).
    set a to round(max(-180, min(180, a + d * 0.5)), 2).
    set w:text to a + "°".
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

function SwFull {
    set SW["full"] to not SW["full"].
    if SW["full"] {
        set SW["m"]["g"]:y to SW["gui"]:y + 350.
        SW["m"]["g"]:show().
        SwPut(SW["fullb"], "Hide").
    }
    else {
        SW["m"]["g"]:hide().
        SwPut(SW["fullb"], "Open").
    }
}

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
    set SW["full"] to false.
    SwPut(SW["fullb"], "Open").
}

function SwPhases {
    parameter kind, now, bad.
    local h is SW["ph"][kind].
    if not SW["img"]:haskey("phk") or SW["img"]["phk"] <> "" + kind {
        set SW["img"]["phk"] to "" + kind.
        SW["phbox"]:showonly(h[0]).
    }
    from { local k is 0. } until k = h[1]:length step { set k to k + 1. } do {
        local s is "phase_next".
        if k + 1 < now { set s to "phase_done". }
        else if k + 1 = now {
            set s to "phase_now".
            if bad { set s to "phase_failed". }
        }
        SwBg(h[1][k], "ph" + kind + k, s).
    }
}

function SwPhase {
    local st is ship:status.
    if AbortLaunchInProgress { return list(0, 2, "Abort", "", "", true). }
    if InsBusy {
        if InsAt = 0 { return list(0, 5, "Orbit trim", "Orbit", "", false). }
        local left is "".
        if InsAt > time:seconds { set left to "T-" + SwClock(InsAt - time:seconds). }
        return list(0, 5, "Insertion burn", "Orbit", left, false).
    }
    if LaunchButtonIsRunning and (st = "PRELAUNCH" or st = "LANDED") { return list(0, 0, "Preparing launch", "Liftoff", "", false). }
    if LaunchButtonIsRunning {
        local met is "".
        if missionTimer > 0 and time:seconds - missionTimer < 86400 { set met to "T+" + SwClock(time:seconds - missionTimer). }
        if HotstageSwitch { return list(0, 3, "Hot-staging", "Ship burn", met, false). }
        if not Boosterconnected { return list(0, 4, "Ship burn", "SECO", met, false). }
        if airspeed < 120 { return list(0, 1, "Liftoff", "Ascent", met, false). }
        return list(0, 2, "Ascent", "Hot-staging", met, false).
    }
    local t is "".
    if defined evsleta and OwnFly > 0 and evsleta > sMet { set t to "T-" + SwClock(evsleta - sMet). }
    if OwnFly = 2 {
        if not LandingBurnStarted { return list(1, 5, "Approach", "Landing burn", t, false). }
        if altitude > 280 { return list(1, 6, "Landing burn", "Final approach", t, false). }
        return list(1, 7, "Final approach", "Catch", t, false).
    }
    if InsGoal > 0 and InsAt > time:seconds and not LandButtonIsRunning { return list(0, 5, "Coast", "Insertion burn", "T-" + SwClock(InsAt - time:seconds), false). }
    local down is st = "FLYING" and verticalspeed < 0 or st = "SUB_ORBITAL" or OwnFly = 1 or periapsis < 60000 and altitude > 1000.
    if down {
        if LandingBurnStarted and altitude < 3000 { return list(1, 6, "Landing burn", "Catch", "", false). }
        if altitude > 70000 { return list(1, 2, "Coast to entry", "Peak heating", t, false). }
        if altitude > 35000 { return list(1, 3, "Peak heating", "Glide", t, false). }
        return list(1, 4, "Glide", "Landing burn", t, false).
    }
    if LandButtonIsRunning and st <> "LANDED" { return list(1, 1, "Deorbit", "Coast to entry", "", false). }
    if st = "PRELAUNCH" or st = "LANDED" or st = "SPLASHED" {
        if Boosterconnected { return list(0, 0, "Ready to launch", "Liftoff", "", false). }
        return list(1, 9, "Landed", "", "", false).
    }
    return list(0, 5, "Orbit", "Deorbit", "", false).
}

function SwTick {
    if not SwOn or SW["closed"] or time:seconds < SW["next"] or time:seconds < SW["busy"] { return. }
    if not SW["gui"]:visible { return. }
    set SW["busy"] to time:seconds + 3.
    local m is SW["m"].
    local st is ship:status.
    local held is SwLocked().
    local ask is InhibitExecute = 0 and (held or PerformingManeuver or AutodockingIsRunning or ClosingIsRunning).
    if ask and not SW["ask"] and SW["page"] <> 0 { SwPage(0). }
    set SW["ask"] to ask.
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

    if SW["page"] = 0 { SwTickFlight(ask, st). }
    else if SW["page"] = 1 { SwTickShip(). }
    else if SW["page"] = 2 { SwTickEngines(). }
    else if SW["page"] = 3 { SwTickPayload(). }
    else { SwTickSettings(). }

    if ask {
        local yes is m["execute"]:text:replace("<b>", ""):replace("</b>", "").
        SwButtons("Cancel", yes:substring(0, 1):toupper + yes:substring(1, yes:length - 1):tolower).
    }
    else if held or SW["page"] <> 0 { SwButtons("", ""). }
    else if m["launch"]:visible and Boosterconnected and (st = "PRELAUNCH" or st = "LANDED") { SwButtons("", "Launch"). }
    else if m["land"]:visible and st <> "PRELAUNCH" and st <> "LANDED" { SwButtons("", "Deorbit & Land"). }
    else { SwButtons("", ""). }
    set SW["next"] to time:seconds + 0.5.
    set SW["busy"] to 0.
}

function SwLand {
    parameter k.
    if SW["closed"] or SW["page"] <> 0 or SW["view"] <> 1 { return. }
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

function SwTickFlight {
    parameter ask, st.
    local m is SW["m"].
    local p is SwPhase().
    SwPut(SW["title"], p[2]).
    local tc is "text".
    if p[5] { set tc to "bad". }
    if not SW["img"]:haskey("tc") or SW["img"]["tc"] <> tc {
        set SW["img"]["tc"] to tc.
        set SW["title"]:style:textcolor to SwC[tc].
    }
    if p[3] = "" { SwPut(SW["nextl"], ""). }
    else { SwPut(SW["nextl"], "Next: " + p[3]). }
    SwPut(SW["clock"], p[4]).
    SwPhases(p[0], p[1], p[5]).
    local ground is st = "PRELAUNCH" or st = "LANDED".
    local quiet is runningprogram = "None" or runningprogram = "Input" or runningprogram = "Venting Fuel.." or runningprogram = "Standby for Burn" or runningprogram = "Self-Test Failed".
    local view is 1.
    if ask or m["m1"]:text <> "" and (ground or quiet) { set view to 2. }
    else if ground and Boosterconnected { set view to 0. }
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
        SwPut(SW["vals"][3], SwDist(far)).
    }
    else {
        SwPut(SW["orbit"], round(TargetAp / 1000) + " km").
        SwPut(SW["incl"], m["incl"]:text).
        SwPut(SW["mass1"], round(CargoMass) + " kg").
        SwPut(SW["prop"], SW["fuel"]:text).
        SwSync(SW["lz1"]).
    }
}

function SwSync {
    parameter p.
    local i is max(0, SW["m"]["lz"]:index).
    if p:index <> i { set p:index to i. }
}

function SwTickShip {
    if SW["sub1"] = 0 {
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
    else if SW["sub1"] = 1 {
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
    SwPut(SW["mass2"], round(CargoMass) + " kg").
    SwFlip(SW["sun"], "sun", SW["m"]["sun"]:pressed).
}

function SwTickSettings {
    local n is SW["sub4"].
    local m is SW["m"].
    if n = 0 {
        SwSync(SW["lz2"]).
        for k in list("hints", "log", "f2") { SwFlip(SW["flips"][k], k, m[k]:pressed). }
    }
    else if n = 1 {
        local x is lexicon("auto", fullAuto, "hide", HideGUI, "hsr", HSRJetQuest, "bank", DynamicBanking, "stack", m["stack"]:pressed, "cpu", not m["cpu"]:pressed).
        for k in x:keys { SwFlip(SW["flips"][k], k, x[k]). }
    }
    else if n = 2 {
        SwFlip(SW["flips"]["splash"], "splash", bHighSplashBool).
        SwFlip(SW["flips"]["bl3"], "bl3", Bl3LndProf).
    }
}
