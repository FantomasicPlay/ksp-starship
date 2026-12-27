@lazyglobal off.

local SLP is lexicon(
    "hTurn", 5450, "hz2", 1500, "za", 1300, "tn", 12, "vf", 3, "zw", 300, "cap", 1.2, "sm", 1, "ye", 1, "ym", 1, "tm", 5, "yh", 2, "pr", 0.6, "he", 850, "hIgn", 710, "d0", 195, "calc", 0, "xs", -8, "kt", 0.96, "ku", 1.05, "la", 0.15, "gt", 72, "dt", 0.5, "px", 1, "tx", 6, "lx", 0.3, "ds", 0, "zc", 50, "zg", 90, "tg", 5, "lv", 0.06, "lp", 0.3, "th", 46, "tu", -10, "pv", 1, "ex", 9, "aw", 1.5, "am", 58, "vz", 12, "td", 12, "zh", 20, "dl", 10, "km", 4, "zs", 2800, "sg", 10, "cl", 0.1, "xc", -9, "zx", 2300, "zl", 1300, "hz", 250,
    "back", 9, "tfl", 5.8, "kf", 0.3, "mix", 0.75, "tf", 0.6, "ton", 5, "to2", 7.5, "hv", 0.8, "t0", 0.5, "pp", 2.4, "wc", 2.4, "tb", 3, "ta", 0.3, "k3", 0.276, "k2", 0.193, "lag", 3.05, "ii", 0.3, "kg", 0.6, "lg", 0.4, "ag", 2.2, "ts", 7, "yl", 25, "yh2", 25, "yw", 0.4, "vm", 8, "t1", 0.2, "t2", 0.4,
    "lim", 0.45, "ls", 0.3, "sk", 0.5, "c2", 1.7, "zb", 38, "b1", 1.6, "b2", 2.8, "b3", 11.7, "v2", 26, "vb", 14, "v3", 14.5, "sl", 0.4, "tfr", 7, "tc", 0.5,
    "zarm", 130, "va", 7, "co", 2.5, "z1", -1, "thrust", 613, "railAlong", 10.457, "railSide", 0.1, "railDown", 5.876, "railUp", 0.642, "sb", 0, "armRot", 8.2, "one", 0, "sw", 0.9, "vk", 1, "rcs", 0, "cu", 7.5, "xo", 0, "tr", 0, "te", 2, "tc2", 0, "ln", 0, "tn2", 6, "vn", 4).

local SLCD is list(5, 6.8, 12.3, 21.2, 33.3, 48.2, 65.5, 84.6, 100, 105.7, 111.3, 117, 123.1, 129.1, 135.2, 139.1, 134.9, 132.7, 131).
local SLCL is list(0, 40, 78.5, 113.9, 145, 170.5, 189.4, 201.1, 205, 204.7, 204.3, 204, 166.6, 129.3, 91.9, 54.4, 16.6, 5, 0).
local slK is 1.
if body:radius > 5000000 {
    set slK to 1.6.
    set SLCD to list(12.7, 17.3, 31.3, 53.9, 84.6, 122.1, 164.6, 207.9, 240.2, 251.2, 263.8, 276.7, 290.7, 304.4, 318.5, 327.3, 317.1, 311.6, 307.4).
    set SLCL to list(0, 102.4, 201, 291.6, 371.2, 436.5, 484.9, 514.8, 524.8, 524, 523, 522.2, 426.5, 331, 235.3, 139.3, 42.5, 12.8, 0).
    local rl is lexicon("thrust", 2451.66, "one", 1, "vk", 0.93, "k3", 0.322, "k2", 0.225, "tf", 0.4, "railAlong", 16.731, "railSide", 0.16, "railDown", 9.402, "railUp", 1.027,
        "zarm", 208, "zc", 80, "zh", 32, "zg", 120, "xc", -14.4, "d0", 210, "calc", 1, "back", 18, "to2", 9, "lx", 0.35, "ln", .15, "tn2", 6, "vn", 4, "cu", 2.5, "xo", 3, "tr", 1, "te", 7, "tc2", 0.4).
    for key in rl:keys { set SLP[key] to rl[key]. }
}
local SLTILT is list(0, -0.8, -1.8, -2.8, -4.6, -5.8, -6, -6, -5.2, -4.2, -3.2, -1.4, 1.4, 4.4, 7.4, 10.4, 12.6, 14.6, 15.8, 16.8, 17.8, 18).
local SLARC is list(list(), list(), list(), list(), list(), list()).
local SLPROF is list(list(), list(), list(), list()).
local slIdx is 87.
global slSteer is ship:facing.
global slThr is 0.
global slTower is 0.
global LandingBurnDirection is north:vector.

function slLimit {
    parameter x, lo, hi.
    return min(hi, max(lo, x)).
}

function slAt {
    parameter tab, stp, x.
    local u is slLimit(x / stp, 0, tab:length - 1.001).
    local i is floor(u).
    return tab[i] + (tab[i + 1] - tab[i]) * (u - i).
}

function slWrap {
    parameter a.
    until a <= 180 { set a to a - 360. }
    until a > -180 { set a to a + 360. }
    return a.
}

function slDecel {
    parameter z, sp.
    if z < SLP["zb"] { return min(SLP["b1"], 0.4 + 1.2 * z). }
    local k is slLimit((sp - SLP["v2"]) / SLP["vb"], 0, 1).
    return SLP["b2"] + (SLP["b3"] - SLP["b2"]) * k * k * (3 - 2 * k).
}

function slTables {
    local s is 0.25.
    local sp is 0.8.
    local z is 0.
    local v1 is 0.
    local v2 is 0.
    local x1 is 0.
    local x2 is 0.
    from { local i is 0. } until i > 88 step { set i to i + 1. } do {
        local dec is slDecel(z, sp).
        local full is 9.75 + dec.
        SLPROF[0]:add(z).
        SLPROF[1]:add(sp).
        SLPROF[2]:add(dec).
        SLPROF[3]:add(full).
        local a is full * tan(slAt(SLTILT, 0.5, i * s)).
        local a1 is max(a, 0).
        local a2 is min(a, 0).
        if i > 0 {
            local w1 is v1 + (a1 + SLARC[0][i - 1]) / 2 * s.
            local w2 is v2 + (a2 + SLARC[1][i - 1]) / 2 * s.
            set x1 to x1 + (v1 + w1) / 2 * s.
            set x2 to x2 + (v2 + w2) / 2 * s.
            set v1 to w1.
            set v2 to w2.
        }
        SLARC[0]:add(a1).
        SLARC[1]:add(a2).
        SLARC[2]:add(v1).
        SLARC[3]:add(v2).
        SLARC[4]:add(x1).
        SLARC[5]:add(x2).
        local half is slDecel(z + sp * s / 2, sp + dec * s / 2).
        set z to z + sp * s + half * s * s / 2.
        set sp to sp + half * s.
    }
}

function slRef {
    parameter z.
    local i is slIdx.
    until i = 0 or SLPROF[0][i] <= z { set i to i - 1. }
    until i >= 87 or SLPROF[0][i + 1] > z { set i to i + 1. }
    set slIdx to i.
    local k is slLimit((z - SLPROF[0][i]) / (SLPROF[0][i + 1] - SLPROF[0][i]), 0, 1).
    return list(SLPROF[1][i] + (SLPROF[1][i + 1] - SLPROF[1][i]) * k, SLPROF[2][i] + (SLPROF[2][i + 1] - SLPROF[2][i]) * k, (i + k) * 0.25).
}

function slAero {
    parameter nx, ns, nh, ux, us, uh, qm.
    local c is slLimit(nx * ux + ns * us + nh * uh, -1, 1).
    local a is arccos(c).
    local b is min(a, 180 - a).
    local cdq is qm * slAt(SLCD, 5, b).
    local rr is qm * slAt(SLCL, 5, b) / max(0.001, sin(a)).
    if a > 90 { set rr to -rr. }
    return list((nx - c * ux) * rr - ux * cdq, (ns - c * us) * rr - us * cdq, (nh - c * uh) * rr - uh * cdq, b).
}

function slBest {
    parameter y, th0, ux, us, uh, qm, wx, ws.
    local hi is slLimit(arcsin(slLimit(sqrt(ux ^ 2 + us ^ 2), 0, 1)) + SLP["tu"], 34, SLP["th"]).
    local cy is cos(y).
    local sy is sin(y).
    local best is 1e9.
    local bt is 0.
    from { local k is -5. } until k > 5 step { set k to k + 1. } do {
        local th is slLimit(th0 + 1.5 * k, -SLP["td"], hi).
        local ct is cos(th).
        local a is slAero(cy * ct, sy * ct, sin(th), ux, us, uh, qm).
        local c is sqrt((a[0] - wx) ^ 2 + (a[1] - ws) ^ 2) + abs(th) * 0.01745 + SLP["aw"] * max(0, SLP["am"] - a[3]).
        if c < best {
            set best to c.
            set bt to th.
        }
    }
    return list(best, bt).
}

function slTime {
    parameter x, sp, t, am.
    until t > 24 {
        local p is 6 * x / t ^ 2.
        if max(abs(p + 4 * sp / t), abs(p + 2 * sp / t)) <= am { return t. }
        set t to t * 1.2.
    }
    return t.
}

function slWhere {
    parameter t, x, vx, vh, phi0, tfl, kThr, qk, share is 3 * SLP["tf"].
    local h is 0.25.
    local lean is arctan(SLP["lx"]).
    local m is ship:mass.
    local one is SLP["thrust"] * kThr / m.
    until t > 13 or (t > SLP["ton"] and vx < 0.5) {
        local te is t + h / 2.
        local s is slLimit((te + SLP["la"] - SLP["t0"]) / (tfl - SLP["t0"]), 0, 1).
        local ph is phi0 + (SLP["back"] - phi0) * s * s * (3 - 2 * s).
        local e is share * one * slLimit((te - 0.05) * 2, 0, 1).
        if te > SLP["ton"] {
            set e to one * slLimit(0.4 + 3 * (te - SLP["ton"] - 0.3), 0.4, 1).
            if te > tfl { set ph to min(lean, SLP["back"] + 3 * (te - tfl)). }
        }
        local nx is -sin(ph).
        local nh is cos(ph).
        local v2 is max(1, vx ^ 2 + vh ^ 2).
        local v1 is sqrt(v2).
        local a is slAero(nx, 0, nh, vx / v1, 0, vh / v1, qk * v2).
        local axx is nx * e + a[0] * SLP["ku"].
        local ahh is nh * e + a[2] - 9.8.
        set x to x + vx * h + axx * h * h / 2.
        set vx to vx + axx * h.
        set vh to vh + ahh * h.
        set t to t + h.
    }
    return x.
}

function slStop {
    parameter x, sp.
    if x * sp >= 0 or abs(sp) < 0.3 { return 0. }
    return min(SLP["km"] * abs(x / sp), 12).
}

function slGains {
    parameter kp, ts, stopT.
    for a in list(steeringmanager:pitchpid, steeringmanager:yawpid) {
        set a:kp to kp.
        set a:ki to 0.02.
        set a:kd to 0.
    }
    set steeringmanager:pitchts to ts.
    set steeringmanager:yawts to ts.
    set steeringmanager:maxstoppingtime to stopT.
}

function slJetsOn { return rcs. }

function slJets {
    parameter want.
    set rcs to want.
}

function slFlaps {
    parameter flapList, fwd, aft, auth.
    from { local i is 0. } until i > 3 step { set i to i + 1. } do {
        local m is flapList[i]:getmodule("ModuleSEPControlSurface").
        m:setfield("Deploy", true).
        if i < 2 { m:setfield("Deploy Angle", fwd). }
        else { m:setfield("Deploy Angle", aft). }
        m:setfield("Authority Limiter", auth).
    }
}

function shipLand {
    parameter tower, engList, flapList, logPath is "".
    local armMods is list().
    local jetFix is 0.
    local chop is 0.
    local olit is 0.
    local mount is 0.
    local live is false.
    local spot is tower:geoposition.
    local spotAlt is tower:altitude.
    local chopAt is v(0, 0, 0).
    local hull is core:part.
    set slTower to tower.
    local drop is SLP["railDown"].
    function tryTower {
        parameter tg.
        if not tg:loaded { return false. }
        local a is tg:partsnamedpattern("Chopstick|OLIT[ ._]MZ").
        local b is tg:partsnamedpattern("OLIT[ ._](2|Base)").
        local c is tg:partsnamedpattern("OLM[ ._]B2|SS[ ._]OLM").
        if a:length = 0 or b:length = 0 or c:length = 0 { return false. }
        set chop to a[0].
        set olit to b[0].
        set mount to c[0].
        set tower to tg.
        set slTower to tg.
        set live to true.
        return true.
    }
    function findTower {
        if tryTower(tower) { return. }
        if altitude > 4000 { return. }
        local tl is list().
        list targets in tl.
        for tg in tl {
            if not live and tg:name:contains("OrbitalLaunchMount") and (tg:position - spot:position):mag < 1000 { tryTower(tg). }
        }
    }
    function readArms {
        if not live { findTower(). }
        if not live {
            set drop to SLP["railDown"] - SLP["railUp"].
            return.
        }
        local ext is 0.
        local up1 is 0.
        if armMods:length = 0 {
            from { local i is 0. } until i >= chop:modules:length step { set i to i + 1. } do {
                local m is chop:getmodulebyindex(i).
                if m:hasaction("stop trolley") or m:hasfield("current landing rail extension") { armMods:add(m). }
            }
        }
        for m in armMods {
            if m:hasfield("current landing rail extension") { set up1 to m:getfield("current landing rail extension"):tostring:tonumber(0) / 100. }
            else if m:hasfield("current extension") { set ext to m:getfield("current extension"):tostring:tonumber(0). }
        }
        set drop to SLP["railDown"] + 0.9958 * slK * ext - SLP["railUp"] * up1.
    }
    readArms().
    slTables().
    local dIgn is SLP["d0"].
    local tCalc is 0.
    local kThr is SLP["kt"].
    local dead is 0.
    local tSwap is 0.
    local nw is 0.
    local away is 0.
    local floorZ is 0.
    local tGate is slRef(SLP["zg"])[2].
    set slIdx to 87.
    local hold is SLP["zc"].
    local free is false.
    local ipuWas is config:ipu.
    set config:ipu to 2000.

    local top is engList[0].
    for e in engList { if vdot(e:position, facing:topvector) > vdot(top:position, facing:topvector) { set top to e. } }
    local pair is list().
    for e in engList { if e <> top { pair:add(e). } }
    local left is pair[0].
    local right is pair[1].
    if vdot(left:position, facing:starvector) > vdot(right:position, facing:starvector) {
        set left to pair[1].
        set right to pair[0].
    }
    for e in engList { e:shutdown. }

    local upv is v(0, 0, 0).
    local ax is v(0, 0, 0).
    local sy is v(0, 0, 0).
    local px is 0.
    local ps is 0.
    local z is 0.
    local vx is 0.
    local vs is 0.
    local vh is 0.
    local nx is 0.
    local ns is 0.
    local nh is 0.

    function readState {
        if live {
            set chopAt to chop:position.
            set upv to (chopAt - body:position):normalized.
            set ax to vxcl(upv, mount:position - olit:position):normalized.
        }
        else {
            local root is spot:altitudeposition(spotAlt).
            set upv to (root - body:position):normalized.
            local nr is vxcl(upv, north:vector):normalized.
            local ea is vcrs(upv, nr).
            set chopAt to root + (ea * 0.861 + nr * 13.178 + upv * 76.955) * slK.
            set ax to -(ea * 0.503 + nr * 21.006):normalized.
        }
        set sy to vcrs(upv, ax).
        local p is hull:position - (chopAt + ax * SLP["railAlong"] + sy * SLP["railSide"] - upv * drop).
        set px to vdot(p, ax).
        set ps to vdot(p, sy).
        set z to vdot(p, upv).
        local vv is ship:velocity:surface.
        set vx to vdot(vv, ax).
        set vs to vdot(vv, sy).
        set vh to vdot(vv, upv).
        local f is facing:forevector.
        set nx to vdot(f, ax).
        set ns to vdot(f, sy).
        set nh to vdot(f, upv).
    }

    readState().
    local psiC is arctan2(vs, vx).
    local thC is 90 - vang(upv, facing:forevector).
    local psiG is psiC.
    local thG is thC.
    local psiR is 0.
    local thR is 0.
    local thS is thC.
    local yOff is slLimit(psiC, -40, 45).
    local turned is false.
    local bx is 0.
    local bs is 0.
    local airX is 0.
    local airS is 0.
    local tick is 0.
    local tPrev is time:seconds.
    local vxPrev is vx.
    local vsPrev is vs.
    local axF is 0.
    local asF is 0.
    local tLog is 0.
    local ign is -1.
    local n is 0.
    local phi0 is 0.
    local tfl is SLP["tfl"].
    local c1 is -1.
    local c2 is 1.
    local gx is 0.
    local gs is 0.
    local pushX is 0.
    local pushS is 0.
    local biasX is 0.
    local biasS is 0.
    local oneAt is -1.
    local calmX is false.
    local upT is -1.
    local trim is v(0, 0, 0).
    local phP is 0.
    local phR is 0.
    local sdP is 0.
    local sdR is 0.
    local acP is 0.
    local acS is 0.
    local ugP is 0.
    local ugS is 0.
    local igP is 0.
    local igS is 0.
    local aPrev is 0.
    local sPrev is 0.
    local omP is 0.
    local omS is 0.
    local rPrev is 0.
    local omR is 0.
    local rcP is 0.
    local rcS is 0.
    local raw is false.
    local armStep is 0.
    local flapStep is 0.
    local done is false.
    local phase is "GLIDE".
    local wantX is 0.
    local wantS is 0.
    local tOff is -1.
    local nPrev is facing:forevector.
    local nRate is v(0, 0, 0).

    slFlaps(flapList, 56, 60, 35).
    if SLP["rcs"] = 1 { slJets(true). }
    steeringmanager:resetpids().
    slGains(SLP["kg"], 1, 3).
    set slSteer to facing.
    set slThr to 0.
    lock steering to slSteer.
    lock throttle to slThr.
    if logPath <> "" { log "t,phase,x,s,z,vx,vs,vh,nx,ns,nh,cmdA,cmdB,n,thr,bx,bs,c1,c2,live,drop,dt,ref,refS,uP,uS,rcs,rcsFix,dIgn,tfl,kThr,dead" to logPath. }
    wait 0.

    until done {
        if mod(tick, 25) = 0 {
            readArms().
            set config:ipu to 2000.
        }
        readState().
        local now is time:seconds.
        local dt is slLimit(now - tPrev, 0.01, 1.5).
        set tPrev to now.
        local vm is max(1, sqrt(vx ^ 2 + vs ^ 2 + vh ^ 2)).
        local ux is vx / vm.
        local us is vs / vm.
        local uh is vh / vm.
        local qm is ship:q * 101325 / (ship:mass * 1000).
        local air is slAero(nx, ns, nh, ux, us, uh, qm).
        local cmdA is 0.
        local cmdB is 0.
        if ign < 0 {
            set axF to axF + ((vx - vxPrev) / dt - axF) * min(1, dt / 0.3).
            set asF to asF + ((vs - vsPrev) / dt - asF) * min(1, dt / 0.3).
            if tick > 10 {
                set airX to airX + (air[0] - airX) * min(1, dt / SLP["ta"]).
                set airS to airS + (air[1] - airS) * min(1, dt / SLP["ta"]).
                set bx to bx + (axF - airX - bx) * min(1, dt / SLP["tb"]).
                set bs to bs + (asF - airS - bs) * min(1, dt / SLP["tb"]).
            }
            if z > SLP["hIgn"] + 90 {
                local far is z > SLP["hz2"].
                local tt is max(6, (z - SLP["he"]) / (94 * SLP["vk"])).
                local dsNow is SLP["ds"].
                if not live { set dsNow to dsNow - SLP["dl"]. }
                if SLP["calc"] = 1 and z < 5000 and now > tCalc + 2 {
                    set tCalc to now.
                    local thin is constant:e ^ ((SLP["hIgn"] - z) / 8500).
                    set dIgn to slWhere(0, 0, 2, vh * sqrt(thin), -88, SLP["tfl"], kThr, qm / vm ^ 2 / thin) - SLP["xs"].
                }
                local dx is -dIgn - px - SLP["vf"] * (SLP["he"] - SLP["hIgn"]) / (92 * SLP["vk"]).
                if far {
                    set tt to max(SLP["tn"], (z - SLP["za"]) / (98 * SLP["vk"])).
                    set dx to dx - SLP["vf"] * max(0, min(z - 98 * SLP["vk"] * SLP["tn"], SLP["za"]) - SLP["he"]) / (94 * SLP["vk"]).
                }
                local ts is tt.
                if z > SLP["zs"] + 98 * SLP["vk"] * SLP["tn"] { set ts to (z - SLP["zs"]) / (98 * SLP["vk"]). }
                else if far { set ts to SLP["tn"]. }
                local pv is SLP["pv"].
                set wantX to 6 * (dx - vx * pv) / tt ^ 2 - (4 * (vx + axF * pv) + 2 * SLP["vf"]) / tt.
                set wantS to -6 * (ps + dsNow + vs * pv) / ts ^ 2 - 4 * (vs + asF * pv) / ts.
                local wm is sqrt(wantX ^ 2 + wantS ^ 2).
                local cap is SLP["cap"] + (SLP["cu"] - SLP["cap"]) * slLimit((z - SLP["za"]) / 1200, 0, 1).
                if wm > cap {
                    set wantX to wantX * cap / wm.
                    set wantS to wantS * cap / wm.
                }
                if not turned and z < SLP["hTurn"] {
                    set turned to true.
                    set phase to "ALIGN".
                }
                local qx is wantX - bx.
                local qs is wantS - bs.
                if turned {
                    local k is slLimit((z - SLP["zx"]) / SLP["zw"], 0, 1).
                    local lo is max(k * SLP["yl"], SLP["ye"]).
                    local hi is max(k * SLP["yh2"], SLP["ye"]).
                    local best is 1e9.
                    local yb is 0.
                    local yst is 9.
                    local calm is 1.
                    if z < 4300 { set calm to slLimit(1 - (abs(ps + dsNow + vs * vm / 9.8) - SLP["sm"]) / SLP["sg"], SLP["cl"], 1). }
                    if mod(tick, 2) = 0 { set yst to 3. }
                    for o in list(0, -yst, yst) {
                        local y is slLimit(yOff + o, -lo, hi).
                        local rr is slBest(y, thS, ux, us, uh, qm, qx, qs).
                        local c is rr[0] + calm * (SLP["yw"] * abs(y) + SLP["ym"] * abs(y - psiC)) * 0.01745.
                        if c < best - 1e-6 {
                            set best to c.
                            set yb to y.
                        }
                    }
                    if SLP["ex"] < 9 {
                        local y is slLimit(30 * (mod(tick, 5) - 2) * 0.7, -lo, hi).
                        local tt0 is thS.
                        if y * yOff < 0 or mod(floor(tick / 5), 2) = 0 { set tt0 to -thS. }
                        local rr is slBest(y, tt0, ux, us, uh, qm, qx, qs).
                        if rr[0] + calm * (SLP["yw"] * abs(y) + SLP["ym"] * abs(y - psiC)) * 0.01745 < best - SLP["ex"] { set yb to y. }
                    }
                    set yOff to yb.
                    set psiG to yb.
                }
                else {
                    set psiG to arctan2(vs, vx).
                }
                if z > SLP["zl"] or sqrt(vx ^ 2 + vs ^ 2) > SLP["vz"] {
                    set thS to slBest(psiC, thS, ux, us, uh, qm, qx, qs)[1].
                    set thG to thS.
                }
                else if z > SLP["hIgn"] + SLP["hz"] {
                    if phase = "ALIGN" { set phase to "STEADY". }
                    local cy is cos(psiC).
                    local ss is sin(psiC).
                    local ct is cos(3).
                    local a0 is slAero(cy * ct, ss * ct, -sin(3), ux, us, uh, qm).
                    local a1 is slAero(cy * ct, ss * ct, sin(3), ux, us, uh, qm).
                    local f0 is a0[0] * cy + a0[1] * ss.
                    local f1 is a1[0] * cy + a1[1] * ss.
                    if abs(f1 - f0) > 0.001 { set thG to slLimit((qx * cy + qs * ss - (f0 + f1) / 2) * 6 / (f1 - f0), -5, 5) * slLimit((z - SLP["he"] - 50) / 300, 0, 1). }
                }
            }
            local wr is 0.6.
            if z > SLP["zl"] { set wr to 1. }
            local parts is ceiling(dt / 0.25).
            local h is dt / parts.
            from { local i is 0. } until i = parts step { set i to i + 1. } do {
                set psiR to slLimit(psiR + slLimit(wr ^ 2 * slWrap(psiG - psiC) - 2 * wr * psiR, -SLP["ag"], SLP["ag"]) * h, -11, 11).
                set thR to thR + slLimit(wr ^ 2 * (thG - thC) - 2 * wr * thR, -SLP["ag"], SLP["ag"]) * h.
                set psiC to psiC + psiR * h.
                set thC to thC + thR * h.
            }
            local lg is 1 / SLP["kg"] + SLP["lg"].
            local ya is psiC + psiR * lg.
            local ta is thC + thR * lg.
            local hd is ax * cos(ya) + sy * sin(ya).
            set slSteer to lookdirup(hd * cos(ta) + upv * sin(ta), upv * cos(ta) - hd * sin(ta)).
            set cmdA to psiC.
            set cmdB to thC.
            if z < SLP["hIgn"] {
                set ign to now.
                set phase to "FLIP".
                set phi0 to arctan2(-nx, nh).
                set phP to phi0.
                set tfl to slLimit(SLP["tfl"] + SLP["kf"] * (0.024 * (-px - dIgn) - 0.12 * (vx - SLP["vf"])), SLP["tfl"] - 0.6, SLP["tfl"] + 0.8).
                if SLP["calc"] = 1 {
                    local miss is SLP["xs"] - slWhere(0, px, vx, vh, phi0, SLP["tfl"], kThr, qm / vm ^ 2).
                    set tfl to SLP["tfl"] + slLimit(miss / SLP["gt"], -SLP["dt"], 1).
                    set tCalc to now + 0.8.
                }
                set gx to nx.
                set gs to ns.
                set nPrev to facing:forevector.
            }
        }
        else {
            local te is now - ign.
            if away = 0 and dead > 0 and (n = 1 or dead = 2) and z < 125 * slK and px < -27 * slK and nh > 0.9 {
                local lift is SLP["thrust"] * kThr / ship:mass - 9.8.
                local stopZ is z - vh ^ 2 / (2 * max(1, lift)).
                if vh < 0 and (stopZ < 45 * slK or vh < -14 and stopZ < 60 * slK) {
                    set away to min(px - 8 * slK, -50 * slK).
                    set hold to 0.
                    hudtext("Can not clear the tower: landing behind it", 15, 2, 22, red, false).
                }
            }
            set floorZ to z.
            if away < 0 { set floorZ to alt:radar - vdot(upv, -top:position) - 1.5 * slK. }
            local z1 is max(0, floorZ).
            if not free and te > SLP["tfl"] and (te > 30 or max(abs(px), abs(ps)) < 5 and max(abs(vx), abs(vs)) < 2.5) { set free to true. }
            local keep is SLP["zc"].
            if free or away < 0 { set keep to 0. }
            else if px > SLP["xc"] { set keep to SLP["zh"]. }
            set hold to hold + slLimit(keep - hold, -12 * dt, 12 * dt).
            local ref is slRef(max(0, z1 - hold)).
            local tk is max(ref[2] - tGate, SLP["tg"]).
            local low is free and max(abs(px), abs(ps)) < 3.
            local down is -vh.
            local kv is 1.8.
            if z1 > 12 { set kv to 1.6. }
            local av is ref[1] * slLimit(down / ref[0], 0, 1) ^ 2 + kv * (down - ref[0]).
            local g is body:mu / (body:radius + altitude) ^ 2.
            local need is max(1, av + g - air[2]).
            local one is SLP["thrust"] / ship:mass.
            if n = 0 { left:activate. set n to 1. }
            else if n = 1 and te > SLP["t1"] and te < 2 { right:activate. set n to 2. }
            else if n = 2 and te > SLP["t2"] and te < 2 { top:activate. set n to 3. }
            else if SLP["one"] = 1 {
                if n = 3 and te > SLP["ton"] and nh > 0.9 and need / nh < SLP["sw"] * one {
                    left:shutdown.
                    right:shutdown.
                    set n to 1.
                }
            }
            else if n = 3 and dead = 0 and down < SLP["v3"] and need / nh < 1.8 * one {
                top:shutdown.
                set n to 2.
            }
            else if n = 2 and z1 < SLP["z1"] and te > 3 and need / nh < 0.97 * one {
                right:shutdown.
                set n to 1.
            }
            if te > 0.9 and now > tSwap + 0.9 and tOff < 0 and slThr > 0.3 {
                local floorT is 0.1 * slThr * SLP["thrust"].
                if n = 3 and dead < 2 {
                    if left:thrust < floorT and right:thrust >= floorT {
                        local e is left.
                        set left to right.
                        set right to e.
                    }
                    if top:thrust < floorT {
                        local e is top.
                        if left:thrust >= floorT {
                            set top to left.
                            set left to e.
                        }
                        else {
                            set top to right.
                            set right to e.
                        }
                    }
                    local bad is 0.
                    if left:thrust < floorT { set bad to bad + 1. }
                    if right:thrust < floorT { set bad to bad + 1. }
                    if bad > dead {
                        set dead to bad.
                        if left:thrust < floorT and right:thrust >= floorT {
                            local e is left.
                            set left to right.
                            set right to e.
                        }
                        set tSwap to now.
                        hudtext("Engine out: landing on " + (3 - dead), 15, 2, 22, red, false).
                    }
                }
                else if SLP["one"] = 1 and n = 1 and dead < 2 and top:thrust < floorT {
                    local e is top.
                    set top to left.
                    if dead = 1 { set left to right. }
                    else {
                        set left to right.
                        set right to e.
                    }
                    if dead = 1 { set right to e. }
                    set dead to dead + 1.
                    top:activate.
                    set tSwap to now.
                    hudtext("Engine out: relight", 15, 2, 22, red, false).
                }
            }
            set nw to n.
            if n = 3 { set nw to 3 - dead. }
            local tc is slLimit(need / max(0.35, nh) / (nw * one), 0.4, 1).
            if nh < 0.8 or te < SLP["t0"] + 0.5 { set tc to min(1, SLP["tf"] * n / nw). }
            if tOff > 0 { set tc to 0.4. }
            set slThr to slThr + slLimit(tc - slThr, -3 * dt, 3 * dt).

            set nRate to nRate + ((facing:forevector - nPrev) / dt - nRate) * min(1, dt / 0.1).
            set nPrev to facing:forevector.
            local cx is px - away + SLP["xo"] + 6 * slK * nx.
            local cs is ps + 6 * slK * ns.
            local cvx is vx + 6 * slK * vdot(nRate, ax).
            local cvs is vs + 6 * slK * vdot(nRate, sy).
            set pushX to pushX + (air[0] - pushX) * min(1, dt / 0.4).
            set pushS to pushS + (air[1] - pushS) * min(1, dt / 0.4).
            local along is -need * tan(SLP["back"]).
            local am is SLP["lp"] * max(need, nw * one * slThr * nh).
            local tq is max(slTime(cs, cvs, tk, am), slStop(cs, cvs)).
            if SLP["ln"] > 0 and te > SLP["ton"] and abs(cx) < 15 and abs(cvx) < SLP["vn"] { set calmX to true. }
            if abs(cx) > 25 or away < 0 { set calmX to false. }
            local tb is SLP["tx"].
            if away < 0 { set tb to 4. }
            if calmX { set tb to SLP["tn2"]. }
            local tx is max(slTime(cx, cvx, max(tb, SLP["tg"]), am), slStop(cx, cvx)).
            local pa is SLP["px"].
            local pr is SLP["pr"].
            local fx is vdot(facing:forevector + trim * SLP["tr"], ax) * nw * one * slThr.
            local fs is vdot(facing:forevector + trim * SLP["tr"], sy) * nw * one * slThr.
            if SLP["tc2"] > 0 and n = 1 and te > SLP["ton"] and nh > 0.9 {
                if oneAt < 0 { set oneAt to te. }
                if te > oneAt + 1.5 {
                    set biasX to slLimit(biasX + ((vx - vxPrev) / dt - fx - pushX - biasX) * min(1, dt / SLP["te"]), -SLP["tc2"], SLP["tc2"]).
                    set biasS to slLimit(biasS + ((vs - vsPrev) / dt - fs - pushS - biasS) * min(1, dt / SLP["te"]), -SLP["tc2"], SLP["tc2"]).
                }
            }
            if te > SLP["ton"] {
                set along to -6 * (cx + cvx * pa + fx * pa ^ 2 / 2) / tx ^ 2 - 4 * (cvx + fx * pa) / tx - pushX - biasX.
                if te < SLP["to2"] and cx < 0 and cvx > 0 {
                    set along to min(along, -need * tan(SLP["back"]) * slLimit(cvx ^ 2 / max(1, -2 * cx) - SLP["hv"], 0, 1)).
                }
            }
            local pull is max(need, nw * one * slThr * nh).
            local lm is SLP["lx"].
            if calmX { set lm to SLP["ln"]. }
            local lz is SLP["ls"].
            if low {
                set lm to SLP["lv"].
                set lz to SLP["lv"].
            }
            set along to slLimit(along, -lm * pull, lm * pull).
            local side is -6 * (cs + cvs * pr + fs * pr ^ 2 / 2) / tq ^ 2 - 4 * (cvs + fs * pr) / tq - pushS - biasS.
            if upT < 0 and nh > 0.9 { set upT to now. }
            local soft is 0.
            if upT > 0 { set soft to min(1, (now - upT) / 2). }
            set side to slLimit(side, -lz * pull * soft, lz * pull * soft).
            if SLP["calc"] = 1 and n = 3 and te < 4 and now > tCalc + 0.5 {
                set tCalc to now.
                local lit is 0.
                for e in engList { set lit to lit + e:thrust. }
                set kThr to slLimit(lit / (nw * SLP["thrust"] * slThr), 0.8, 1.15).
                local miss is SLP["xs"] - slWhere(te, px, vx, vh, phi0, tfl, kThr, qm / vm ^ 2, nw * min(1, SLP["tf"] * n / nw)).
                set tfl to slLimit(tfl + miss / SLP["gt"], SLP["tfl"] - SLP["dt"], SLP["tfl"] + 1).
            }
            if te < tfl {
                local s is slLimit((te - SLP["t0"]) / (tfl - SLP["t0"]), 0, 1).
                local ph is phi0 + (SLP["back"] - phi0) * s * s * (3 - 2 * s).
                set phP to ph.
                set phR to 0.
                set acP to 0.
                if s > 0 and s < 1 {
                    local tw is tfl - SLP["t0"].
                    set phR to (SLP["back"] - phi0) * 6 * s * (1 - s) / tw.
                    set acP to (SLP["back"] - phi0) * 6 * (1 - 2 * s) / tw ^ 2.
                }
                set gx to -tan(slLimit(ph, -88, 88)).
                set gs to 0.
            }
            else {
                set phase to "CATCH".
                set gx to gx + (along / pull - gx) * min(1, dt / 0.2).
                set gs to gs + (side / pull - gs) * min(1, dt / 0.2).
            }
            if tOff > 0 {
                set gx to 0.
                set gs to 0.
            }
            local amax is SLP["k3"] * nw * slThr.
            if nw < 3 { set amax to SLP["k2"] * nw * slThr. }
            set amax to max(amax, 0.06) * constant:radtodeg.
            if phase = "CATCH" {
                set acP to slLimit(SLP["wc"] ^ 2 * (-arctan(gx) - phP) - 2 * SLP["wc"] * phR, -0.6 * amax, 0.6 * amax).
                set phR to phR + acP * dt.
                set phP to phP + phR * dt.
                set acS to slLimit(SLP["wc"] ^ 2 * (arctan(gs) - sdP) - 2 * SLP["wc"] * sdR, -0.5 * amax, 0.5 * amax).
                set sdR to sdR + acS * dt.
                set sdP to sdP + sdR * dt.
            }
            local mid is left:position.
            if SLP["one"] = 1 and n = 1 { set mid to top:position. }
            if n > 1 and dead = 0 { set mid to mid + right:position * slLimit((z1 - SLP["z1"]) / 1.1, 0, 1). }
            if n > 2 {
                if dead = 2 { set mid to top:position. }
                else { set mid to mid + top:position. }
            }
            local off is vxcl(facing:forevector, -mid:normalized).
            set trim to trim + (off - trim) * min(1, dt / 0.6).
            local ang is arctan2(-nx, nh).
            local sid is arcsin(slLimit(ns, -1, 1)).
            local rol is arctan2(vdot(-ax, facing:starvector), vdot(-ax, facing:topvector)).
            if te > dt * 1.5 {
                local kw is min(1, dt / 0.05).
                set omP to omP + (slWrap(ang - aPrev) / dt - omP) * kw.
                set omS to omS + ((sid - sPrev) / dt - omS) * kw.
                set omR to omR + (slWrap(rol - rPrev) / dt - omR) * kw.
            }
            set aPrev to ang.
            set sPrev to sid.
            set rPrev to rol.
            local eP is ang - phP - arctan(vdot(trim, ax)).
            local eS is sid - sdP + arctan(vdot(trim, sy)).
            if nh < 0.5 { set eP to ang - phP. set eS to sid - sdP. }
            local pp is SLP["pp"].
            set igP to slLimit(igP + eP * dt * SLP["ii"], -4, 4).
            set igS to slLimit(igS + eS * dt * SLP["ii"], -4, 4).
            set ugP to ugP + (rcP - ugP) * (1 - constant:e ^ (-SLP["lag"] * dt)).
            set ugS to ugS + (rcS - ugS) * (1 - constant:e ^ (-SLP["lag"] * dt)).
            set rcP to slLimit(ugP + (-3 * pp * (ugP - acP) - 3 * pp ^ 2 * (omP - phR) - pp ^ 3 * (eP + igP)) / SLP["lag"], -amax, amax).
            set rcS to slLimit(ugS + (-3 * pp * (ugS - acS) - 3 * pp ^ 2 * (omS - sdR) - pp ^ 3 * (eS + igS)) / SLP["lag"], -amax, amax).
            local push is 0.
            for e in engList { set push to push + e:thrust. }
            if push > 100 and not raw {
                set raw to true.
                sas off.
                if SLP["rcs"] = 1 { slJets(false). }
                unlock steering.
            }
            if raw {
                if slJetsOn() { set jetFix to jetFix + 1. slJets(false). }
                local turn is (-upv * sin(ang) - ax * cos(ang)) * rcP + sy * rcS.
                set ship:control:pitch to slLimit(vdot(turn, facing:topvector) / amax, -1, 1).
                set ship:control:yaw to slLimit(vdot(turn, facing:starvector) / amax, -1, 1).
                set ship:control:roll to slLimit((2 * rol + 5 * omR) * constant:degtorad, -0.4, 0.4).
            }
            else { set slSteer to lookdirup(upv * cos(phP) - ax * sin(phP), -ax). }
            set cmdA to gx.
            set cmdB to gs.

            if flapStep = 0 and push > 300 {
                slFlaps(flapList, 0, 78, 0).
                set flapStep to 1.
            }
            else if flapStep = 1 and nh > 0.77 {
                slFlaps(flapList, 78, 78, 0).
                set flapStep to 2.
            }
            if armStep = 0 and away = 0 and z < SLP["zarm"] {
                tower:connection:sendmessage("MechazillaArms," + SLP["armRot"] + "," + SLP["va"] + ",14,true").
                set armStep to 1.
            }
            else if armStep = 1 and away = 0 and z < 2.4 {
                tower:connection:sendmessage("MechazillaArms," + SLP["armRot"] + ",10,66,false").
                set armStep to 2.
            }
            if tOff > 0 {
                set phase to "CAUGHT".
                if now > tOff + SLP["co"] or away < 0 {
                    set slThr to 0.
                    for e in engList { e:shutdown. }
                    set done to true.
                }
            }
            else if floorZ <= 0 or (floorZ < 0.6 and down < 0.1) {
                set tOff to now.
                right:shutdown.
                if SLP["one"] = 0 { top:shutdown. }
                set n to 1.
                set phase to "CAUGHT".
                print "SHIPLAND TOUCH v " + round(down, 2) + " along " + round(px, 2) + " side " + round(ps, 2) + " tilt " + round(vang(upv, facing:forevector), 1).
            }
        }
        set vxPrev to vx.
        set vsPrev to vs.
        set tick to tick + 1.
        if logPath <> "" and (now > tLog + 0.2 or done) {
            set tLog to now.
            log round(now, 2) + "," + phase + "," + round(px, 2) + "," + round(ps, 2) + "," + round(z, 2) + "," + round(vx, 2) + "," + round(vs, 2) + "," + round(vh, 2)
                + "," + round(nx, 3) + "," + round(ns, 3) + "," + round(nh, 3) + "," + round(cmdA, 3) + "," + round(cmdB, 3) + "," + n + "," + round(slThr, 3)
                + "," + round(bx, 2) + "," + round(bs, 2) + "," + round(c1, 2) + "," + round(c2, 2) + "," + live + "," + round(drop, 2) + "," + round(dt, 2)
                + "," + round(phP, 1) + "," + round(sdP, 1) + "," + round(rcP, 1) + "," + round(rcS, 1) + "," + slJetsOn() + "," + jetFix + "," + round(dIgn, 1) + "," + round(tfl, 2) + "," + round(kThr, 3) + "," + dead to logPath.
        }
        wait 0.
    }
    set ship:control:neutralize to true.
    set slSteer to lookdirup(upv, -ax).
    lock steering to slSteer.
    wait 3.
    unlock throttle.
    unlock steering.
    set config:ipu to ipuWas.
}
