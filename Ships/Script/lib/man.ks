@lazyglobal off.

global ManKind is "ap".
global ManMate is 0.
global ManNames is lexicon("ap", "Circularize at Ap", "pe", "Circularize at Pe", "plane", "Match planes", "node", "Execute node", "dock", "Dock").

function ManGoal {
    if not hastarget { return 0. }
    if target:istype("Part") { return target:ship. }
    return target.
}

function ManNear {
    set ManMate to 0.
    local best is 10000.
    local all is list().
    list targets in all.
    for v0 in all {
        if v0:status = "ORBITING" and v0:body = body and not (v0:type = "Debris") and v0:distance < best {
            set best to v0:distance.
            set ManMate to v0.
        }
    }
}

function ManDock {
    local goal is ManGoal().
    if goal:istype("Vessel") { return goal. }
    return ManMate.
}

function ManSame {
    parameter goal.
    if goal:istype("Vessel") { return goal:body = body. }
    return goal:istype("Body") and goal:hasbody and goal:body = body.
}

function ManNormal {
    parameter goal.
    return vcrs(goal:velocity:orbit, goal:position - body:position):normalized.
}

function ManTilt {
    parameter goal.
    return vang(vcrs(velocity:orbit, -body:position), ManNormal(goal)).
}

function ManFloor {
    if body:atm:exists { return body:atm:height. }
    return 0.
}

function ManRound {
    parameter high.
    local far is body:radius + high.
    return sqrt(body:mu / far) - sqrt(max(0, body:mu * (2 / far - 1 / orbit:semimajoraxis))).
}

function ManSide {
    parameter when0, nt.
    return vdot(positionat(ship, when0) - body:position, nt).
}

function ManCross {
    parameter nt.
    local pace is orbit:period / 40.
    local t0 is time:seconds + 150.
    local s0 is ManSide(t0, nt).
    local t1 is t0 + pace.
    until ManSide(t1, nt) * s0 <= 0 or t1 > t0 + orbit:period {
        set t1 to t1 + pace.
    }
    local lo is t1 - pace.
    from { local i is 0. } until i = 16 step { set i to i + 1. } do {
        local mid is (lo + t1) / 2.
        if ManSide(mid, nt) * s0 > 0 { set lo to mid. }
        else { set t1 to mid. }
    }
    return t1.
}

function ManNote {
    parameter kind.
    if kind = "node" {
        if hasnode { return list(true, round(nextnode:deltav:mag, 1) + " m/s"). }
        return list(false, "None").
    }
    if kind = "dock" {
        local mate is ManDock().
        if not mate:istype("Vessel") { return list(false, "Nobody within 10 km"). }
        local far is mate:distance.
        local tx is mate:name + ", " + round(far / 1000, 1) + " km".
        if far > 2000 { set tx to tx + ", come within 2 km". }
        return list(far < 2000 and mate:body = body, tx).
    }
    if hasnode { return list(false, "Node is on the map"). }
    if kind = "ap" {
        if orbit:eccentricity >= 1 { return list(false, "Orbit is open"). }
        if apoapsis < ManFloor() { return list(false, "Too low"). }
        return list(true, round(apoapsis / 1000, 1) + " km, " + round(abs(ManRound(apoapsis)), 1) + " m/s").
    }
    if kind = "pe" {
        if periapsis < ManFloor() { return list(false, "Too low"). }
        if eta:periapsis < 0 { return list(false, "Passed"). }
        return list(true, round(periapsis / 1000, 1) + " km, " + round(abs(ManRound(periapsis)), 1) + " m/s").
    }
    local goal is ManGoal().
    if not ManSame(goal) { return list(false, "No target"). }
    local tilt is ManTilt(goal).
    return list(orbit:eccentricity < 1 and tilt > 0.01, goal:name + ", " + round(tilt, 2) + "°").
}

function ManNode {
    parameter kind.
    if kind = "plane" {
        local t1 is ManCross(ManNormal(ManGoal())).
        local out is (positionat(ship, t1) - body:position):normalized.
        local v1 is velocityat(ship, t1):orbit.
        local flat is vxcl(out, v1).
        local want is vcrs(out, ManNormal(ManGoal())):normalized * flat:mag - flat.
        local along is vdot(want, v1:normalized).
        local lift is vdot(want, vxcl(v1, out):normalized).
        local side is abs(vdot(want, vcrs(v1, out):normalized)).
        local nd is node(t1, lift, side, along).
        add nd.
        wait 0.
        if vdot(nd:deltav, want) < vdot(want, want) * 0.5 { set nd:normal to -side. }
        return.
    }
    local high is choose apoapsis if kind = "ap" else periapsis.
    local after is choose eta:apoapsis if kind = "ap" else eta:periapsis.
    if after < 120 and orbit:eccentricity < 1 and periapsis > ManFloor() { set after to after + orbit:period. }
    add node(time:seconds + after, 0, 0, ManRound(high)).
}
