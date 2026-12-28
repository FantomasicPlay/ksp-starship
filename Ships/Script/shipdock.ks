@lazyglobal off.

global sdGo is false.
global sdStage is "".
global sdName is "".
global sdFar is 0.
global sdPace is 0.
global sdWant is ship:facing.
global sdOwn is 0.
global sdPeer is false.
local sdMate is 0.
local sdMateOwn is 0.
local sdMateCore is 0.
local sdFore is v(0, 0, 0).
local sdOut is v(0, 0, 0).
local sdSide is v(0, 0, 0).
local sdGap is v(0, 0, 0).
local sdVel is v(0, 0, 0).
local sdTurn is 0.
local sdC1 is 1.
local sdC2 is 0.
local sdIn is false.
local sdReady is false.
local sdMateAcc is 0.5.
local sdMateFree is 0.
local sdSent is 0.
local sdShift is 0.
local sdBack is false.
local sdNear is 0.

function sdLimit {
    parameter x, lo, hi.
    return min(hi, max(lo, x)).
}

function sdPort {
    parameter ves.
    local all is ves:partsnamedpattern("SEP.26.SHIP.DOCKING.HARDWARE").
    if all:length = 0 { return 0. }
    return all[0].
}

function sdActive {
    parameter port.
    return port:name:contains("HARDWARE.M").
}

function sdPower {
    local lim is 100.
    if core:part:hasmodule("ModuleRCSFX") {
        local md is core:part:getmodule("ModuleRCSFX").
        if md:hasfield("thrust limiter") { set lim to md:getfield("thrust limiter"). }
    }
    return max(0.05, lim / 100).
}

function sdArms {
    parameter port, way.
    if not port:hasmodule("ModuleAnimateGeneric") { return. }
    local md is port:getmodule("ModuleAnimateGeneric").
    local act is choose "extend docking arms" if way else "retract docking arms".
    if md:hasevent(act) { md:doevent(act). }
}

function sdUndock {
    local all is ship:partsnamedpattern("SEP.26.SHIP.DOCKING.HARDWARE").
    for pt in all {
        if pt:hasmodule("ModuleDockingNode") and pt:getmodule("ModuleDockingNode"):hasevent("undock") {
            pt:getmodule("ModuleDockingNode"):doevent("undock").
            return true.
        }
    }
    return false.
}

function sdJoined {
    for pt in ship:partsnamedpattern("SEP.26.SHIP.DOCKING.HARDWARE") {
        if pt:state:contains("Docked") { return true. }
    }
    return false.
}

function sdHold {
    SteeringManager:RESETTODEFAULT().
    set steeringmanager:maxstoppingtime to sdLimit(ship:mass / 250, 0.4, 6).
    set steeringmanager:rollcontrolanglerange to 180.
    if vang(ship:facing:forevector, core:part:facing:forevector) > 5 {
        core:part:controlfrom().
        wait 0.
    }
    sas off.
    rcs on.
}

function sdFree {
    set ship:control:translation to v(0, 0, 0).
    unlock steering.
    rcs off.
    sas on.
}

function sdPushTime {
    parameter dv, acc.
    local lev is sdLimit(dv / (acc * 0.8), 0.07, 1).
    return list(lev, dv / (acc * lev)).
}

function sdSense {
    set sdFore to sdMateCore:facing:forevector.
    set sdOut to vxcl(sdFore, sdMateOwn:portfacing:forevector):normalized.
    set sdSide to vcrs(sdFore, sdOut).
    local gapVec is sdOwn:nodeposition - sdMateOwn:nodeposition.
    local velVec is ship:velocity:orbit - sdMateOwn:ship:velocity:orbit.
    set sdGap to v(vdot(gapVec, sdFore), vdot(gapVec, sdOut), vdot(gapVec, sdSide)).
    local pure is v(vdot(velVec, sdFore), vdot(velVec, sdOut), vdot(velVec, sdSide)).
    set sdVel to choose pure if (pure - sdVel):mag > 0.1 else sdVel * 0.6 + pure * 0.4.
    set sdWant to lookdirup(sdFore, vcrs(sdFore, -sdOut) * sdC2 - sdOut * sdC1).
    set sdTurn to max(vang(ship:facing:forevector, sdFore), vang(ship:facing:topvector, sdWant:topvector)).
    set sdFar to gapVec:mag.
    set sdPace to velVec:mag.
}

function sdRate {
    parameter err, acc, top.
    local size is abs(err).
    local pace is min(top, min(size / 12, sqrt(0.5 * acc * size))).
    if err > 0 { return -pace. }
    return pace.
}

function sdPlan {
    parameter accSide, accOut, accFore.
    local off is sqrt(sdGap:x ^ 2 + sdGap:z ^ 2).
    local slow is min(accFore, sdMateAcc).
    local toFore is 0.
    local toOut is 0.
    local toSide is 0.
    if sdTurn > 12 { return v(0, 0, 0). }
    if sdBack {
        if sdGap:y > 0 and sdGap:y < 25 { set toOut to 0.3. }
        return v(0, toOut, 0).
    }
    if sdIn {
        local tol is 0.12 + 0.03 * max(0, sdGap:y).
        set toFore to sdRate(sdGap:x, slow, 0.3).
        set toSide to sdRate(sdGap:z, accSide, 0.3).
        if sdGap:y > 60 or off > 8 { set sdIn to false. }
        else if off > 4 * tol and sdGap:y < 15 {
            set sdStage to "Backing off".
            set toOut to 0.2.
        }
        else {
            local free is sdLimit(2 - off / tol, 0, 1) * sdLimit(3 - sdTurn, 0, 1).
            set sdStage to choose "Aligning" if free < 0.3 else choose "Capture" if sdGap:y < 3 else "Closing".
            set toOut to -free * min(0.8 * sqrt(accOut * max(0, sdGap:y)), sdLimit(0.03 * sdGap:y, 0.07, 0.6)).
        }
        return v(toFore, toOut, toSide).
    }
    set sdStage to "Lining up".
    if sdGap:y < 20 and abs(sdGap:z) < 35 and not (sdGap:y > 1.5 and off < 6) {
        set sdStage to "Going around".
        if sdGap:z < 0 { set toSide to -2. }
        else { set toSide to 2. }
        set toSide to toSide * min(1, accSide / 0.4).
        return v(0, 0, toSide).
    }
    set toFore to sdRate(sdGap:x, slow, 2).
    set toOut to sdRate(sdGap:y - 45, min(accOut, 0.6), 2).
    if sdGap:y >= 20 or off < 6 { set toSide to sdRate(sdGap:z, accSide, 2). }
    else { set sdStage to "Going around". }
    if off < 0.6 and abs(sdGap:y - 45) < 4 and sdPace < 0.12 and sdTurn < 2 { set sdIn to true. }
    return v(toFore, toOut, toSide).
}

function sdDrive {
    local pw is 34 * sdPower() / ship:mass.
    local aSide is 7 * pw.
    local aUp is 1.76 * pw.
    local aDown is 6.7 * pw.
    local aFore is 1.35 * pw.
    local need is sdPlan(aSide, min(aUp, aDown), aFore) - sdVel.
    local dead is choose 0.012 if sdIn and sdGap:y < 12 else choose 0.02 if sdIn else 0.04.
    if abs(need:x) < dead { set need to v(0, need:y, need:z). }
    if abs(need:y) < dead { set need to v(need:x, 0, need:z). }
    if abs(need:z) < dead { set need to v(need:x, need:y, 0). }
    if need:x < 0 {
        if time:seconds > sdMateFree {
            local dv is min(-need:x, 2 * sdMateAcc).
            sendMessage(sdMateOwn:ship, "Dock,Push," + round(dv, 4)).
            set sdMateFree to time:seconds + sdPushTime(dv, sdMateAcc)[1] + 1.
            set sdShift to sdShift + 1.
        }
        set need to v(0, need:y, need:z).
    }
    else if time:seconds < sdMateFree { set need to v(0, need:y, need:z). }
    local all is sdFore * need:x + sdOut * need:y + sdSide * need:z.
    local cSide is vdot(all, ship:facing:starvector) / aSide.
    local cTop is vdot(all, ship:facing:topvector).
    set cTop to choose cTop / aUp if cTop > 0 else cTop / aDown.
    local cFore is vdot(all, ship:facing:forevector) / aFore.
    set ship:control:translation to v(sdLevel(cSide, need:z), sdLevel(cTop, need:y), max(0, sdLevel(cFore, need:x))).
}

function sdLevel {
    parameter push, asked.
    if asked = 0 { return 0. }
    if abs(push) < 0.002 { return 0. }
    if push > 0 { return sdLimit(push, 0.06, 1). }
    return sdLimit(push, -1, -0.06).
}

function sdCheck {
    parameter mate.
    set sdOwn to sdPort(ship).
    if not sdOwn:hassuffix("nodeposition") { return "this ship has no docking hardware". }
    if sdOwn:state:contains("Docked") { return "already docked". }
    if mate:distance > 2000 { return "come within 2 km first". }
    local ld is mate:loaddistance:orbit.
    set ld:unload to 25000.
    set ld:load to 10050.
    wait 0.001.
    set ld:pack to 2250.
    set ld:unpack to 2100.
    local t0 is time:seconds.
    until mate:loaded and mate:unpacked or time:seconds > t0 + 10 {
        BackGroundUpdate().
        wait 0.1.
    }
    if not mate:loaded or not mate:unpacked { return "target is not loaded". }
    set sdMateOwn to sdPort(mate).
    if not sdMateOwn:hassuffix("nodeposition") { return "target has no docking hardware". }
    if sdMateOwn:state:contains("Docked") { return "target port is occupied". }
    if sdActive(sdOwn) = sdActive(sdMateOwn) { return "one ship needs Active and the other Passive hardware". }
    local cores is mate:partsnamedpattern("SEP.26.SHIP.CORE").
    if cores:length = 0 { return "target is not a Block 3 ship". }
    set sdMateCore to cores[0].
    return "".
}

function sdHear {
    until ship:messages:empty {
        local got is ship:messages:pop.
        local tx is got:content.
        if tx:istype("String") and tx:startswith("Dock,") {
            local word is tx:split(",").
            if word[1] = "Ready" {
                set sdReady to true.
                set sdMateAcc to max(0.002, word[2]:tonumber(0.5)).
            }
            else if word[1] = "Hold" and not AutodockingIsRunning { sdServe(got:sender). }
        }
    }
}

function sdServe {
    parameter guest.
    if InsBusy or LandButtonIsRunning or LaunchButtonIsRunning or PerformingManeuver or AttitudeIsRunning or ClosingIsRunning { return. }
    set sdOwn to sdPort(ship).
    if not sdOwn:hassuffix("nodeposition") { return. }
    set sdPeer to false.
    set sdStage to "Holding attitude".
    set AutodockingIsRunning to true.
    set cancelconfirmed to false.
    InhibitButtons(1, 1, 0).
    set sdName to guest:name.
    LogToFile("Docking: holding for " + sdName).
    sdHold().
    if sdActive(sdOwn) { sdArms(sdOwn, true). }
    set sdWant to lookdirup(ship:facing:forevector, ship:facing:topvector).
    lock steering to sdWant.
    local acc is 34 * 1.35 * sdPower() / ship:mass.
    sendMessage(guest, "Dock,Ready," + round(acc, 5)).
    local heard is time:seconds.
    local stopAt is 0.
    local tick is 0.
    local done is false.
    until done or cancelconfirmed {
        if sdOwn:state:contains("Docked") { set done to true. }
        until ship:messages:empty or done {
            local got is ship:messages:pop.
            local tx is got:content.
            if tx:istype("String") and tx:startswith("Dock,") {
                set heard to time:seconds.
                local word is tx:split(",").
                if word[1] = "Push" {
                    local how is sdPushTime(word[2]:tonumber(0), acc).
                    set stopAt to time:seconds + how[1].
                    set ship:control:translation to v(0, 0, how[0]).
                }
                else if word[1] = "Stop" { set done to true. }
                else if word[1] = "Hold" { sendMessage(guest, "Dock,Ready," + round(acc, 5)). }
            }
        }
        if stopAt > 0 and time:seconds >= stopAt {
            set ship:control:translation to v(0, 0, 0).
            set stopAt to 0.
        }
        if time:seconds > heard + 20 { set done to true. }
        set tick to tick + 1.
        if mod(tick, 8) = 0 and stopAt = 0 { BackGroundUpdate(). }
        wait 0.04.
    }
    sdFree().
    if sdOwn:state:contains("Docked") { set ShipIsDocked to true. }
    LogToFile("Docking: hold ended").
    ClearInterfaceAndSteering().
    set sdStage to "".
    set AutodockingIsRunning to false.
}

function sdEnd {
    parameter why, tint.
    sdFree().
    if why <> "" {
        hudtext("Docking: " + why, 12, 2, 22, tint, false).
        LogToFile("Docking: " + why).
    }
    ClearInterfaceAndSteering().
    set sdStage to "".
    set AutodockingIsRunning to false.
}

function sdDock {
    parameter mate.
    set sdPeer to true.
    set sdFar to mate:distance.
    set sdPace to 0.
    set AutodockingIsRunning to true.
    set cancelconfirmed to false.
    InhibitButtons(1, 1, 0).
    set sdStage to "Checking".
    set sdName to mate:name.
    if kuniverse:timewarp:warp > 0 { set kuniverse:timewarp:warp to 0. }
    local bad is sdCheck(mate).
    if bad <> "" {
        sdEnd(bad, yellow).
        return.
    }
    set sdMate to mate.
    set sdReady to false.
    set sdIn to false.
    set sdBack to false.
    set sdMateFree to 0.
    set sdShift to 0.
    set sdNear to 0.
    set runningprogram to "Auto-Docking".
    LogToFile("Docking: " + sdName + ", " + round(mate:distance) + " m").
    until ship:messages:empty { ship:messages:pop. }
    local t0 is time:seconds.
    set sdSent to -10.
    until sdReady or time:seconds > t0 + 12 or cancelconfirmed {
        if time:seconds > sdSent + 3 {
            sendMessage(mate, "Dock,Hold").
            set sdSent to time:seconds.
        }
        sdHear().
        BackGroundUpdate().
        wait 0.1.
    }
    if not sdReady {
        sdEnd(choose "stopped" if cancelconfirmed else "target computer does not answer", yellow).
        return.
    }
    sdHold().
    if sdActive(sdOwn) { sdArms(sdOwn, true). }
    local port is vxcl(ship:facing:forevector, sdOwn:portfacing:forevector):normalized.
    set sdC1 to vdot(ship:facing:topvector, port).
    set sdC2 to vdot(ship:facing:topvector, vcrs(ship:facing:forevector, port)).
    wait 0.
    sdSense().
    lock steering to sdWant.
    if exists(LogPlace("shipdock.csv")) { deletepath(LogPlace("shipdock.csv")). }
    log "t,stage,fore,out,side,vFore,vOut,vSide,turn,cSide,cTop,cFore,pushes,mass" to LogPlace("shipdock.csv").
    local tick is 0.
    local logAt is 0.
    local result is "".
    local quitAt is 0.
    until result <> "" {
        wait 0.04.
        if sdOwn:state:contains("Docked") { set result to "docked". }
        else if sdMate:isdead or not sdMate:unpacked { set result to "target lost". }
        else {
            sdSense().
            if cancelconfirmed and not sdBack {
                set sdBack to true.
                set cancelconfirmed to false.
            }
            if sdBack and quitAt = 0 {
                set sdStage to "Stopping".
                set quitAt to time:seconds + 90.
            }
            local clear is sdGap:y > 20 or sdGap:y < 0 or abs(sdGap:x) > 40 or abs(sdGap:z) > 15.
            if sdBack and (clear and sdPace < 0.4 or cancelconfirmed or time:seconds > quitAt) { set result to "stopped". }
            else { sdDrive(). }
            if time:seconds > sdSent + 5 {
                sendMessage(sdMateOwn:ship, choose "Dock,Stop" if result <> "" else "Dock,Hold").
                set sdSent to time:seconds.
                sdAnswer().
            }
        }
        if result = "" {
            if time:seconds > logAt {
                set logAt to time:seconds + 0.5.
                local cm is ship:control:translation.
                log round(time:seconds, 2) + "," + sdStage + "," + round(sdGap:x, 3) + "," + round(sdGap:y, 3) + "," + round(sdGap:z, 3) + "," + round(sdVel:x, 3) + "," + round(sdVel:y, 3) + "," + round(sdVel:z, 3) + "," + round(sdTurn, 2) + "," + round(cm:x, 3) + "," + round(cm:y, 3) + "," + round(cm:z, 3) + "," + sdShift + "," + round(ship:mass, 2) to LogPlace("shipdock.csv").
            }
            set tick to tick + 1.
            if mod(tick, 5) = 0 { BackGroundUpdate(). }
        }
    }
    if result = "stopped" and not sdMate:isdead { sendMessage(sdMate, "Dock,Stop"). }
    if result = "docked" {
        set ShipIsDocked to true.
        wait 1.
    }
    sdEnd(result, choose green if result = "docked" else yellow).
}

function sdAnswer {
    if sdNear = 0 { set sdNear to time:seconds. }
    until ship:messages:empty {
        local tx is ship:messages:pop:content.
        if tx:istype("String") and tx:startswith("Dock,Ready") { set sdNear to time:seconds. }
    }
    if time:seconds > sdNear + 25 and not sdBack {
        set sdNear to time:seconds.
        set sdBack to true.
        hudtext("Docking: target does not answer, backing off", 12, 2, 22, red, false).
        LogToFile("Docking: target does not answer").
    }
}
