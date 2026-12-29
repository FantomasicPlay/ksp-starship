@lazyglobal off.

local ROWS is lexicon(
    "Block3", lexicon("turn", "pitch", "last", 5, "ring", false, "reserve", 1, "reserveQuarter", 1),
    "Block2", lexicon("turn", "pitch", "last", 3, "ring", true, "reserve", 2.4, "reserveQuarter", 2.3),
    "Block1", lexicon("turn", "random", "last", 3, "ring", true, "reserve", 2.4, "reserveQuarter", 2.3)
).

local DRAGS is list(list(0, 0.048), list(270, 0.05), list(330, 0.06), list(450, 0.075), list(560, 0.045),
    list(640, 0.031), list(712, 0.0234), list(800, 0.0212), list(940, 0.0233), list(1090, 0.0267), list(1300, 0.034)).

global BoostReach is 1.
global BoostAirOne is 0.0000878.
global BoostAirTwo is 0.00000000216.
global BoostLift is 410.
global BoostDrag is 40.
global BoostSoft is 130.
global BoostSpeedCost is 4.
global BoostTurnTime is 4.
global BoostTurnLow is 1.
global BoostLag is 1.2.
global BoostLagLow is 2.
global BoostSpan is 2.5.
global BoostCalm is 1.5.
global BoostStill is 0.8.
global BoostPole is 0.7.
global BoostNear is 0.
global BoostKd is 0.25.
global BoostKp is 1.
global BoostTs is 2.
global BoostFar is 400.
global BoostFlowTilt is 10.
global BoostFlowPress is 40.
global BoostTiltCost is 3000.
global BoostTiltLow is 6.
global BoostShutAlt is 210.
global BoostBrakeAcc is 70.
global BoostTop is 7000.
global BoosterKind is "Block3".
global TurnNose is v(0,0,0).
global TurnTop is v(0,0,0).
global TurnGoal is v(0,0,0).
global TurnGoalTop is v(0,0,0).
local turnAxis is v(0,0,0).
local turnFree is 0.
local turnClock is 0.
local turnRate is 18.
local brakeClock is 0.
local brakeSpeed is 0.
local brakeNow is 9.805.
local calmNose is v(0,0,0).

function BoosterKnow {
    set BoosterKind to "Block3".
    if ship:partsnamedpattern("SEP[.]25[.]BOOSTER[.]CORE"):length = 0 return.
    set BoosterKind to "Block2".
    if ship:partsnamedpattern("SEP[.]24[.]SHIP[.]CORE"):length > 0 set BoosterKind to "Block1".
}

function BoosterRow {
    parameter key.
    return ROWS[BoosterKind][key].
}

function BoosterNumbers {
    set LiftingPointToGridFinDist to LiftingPointToGridFinDist + 0.64*Scale.
    if not RSS {
        set BoosterRaptorThrust to 527.
        set BoosterRaptorThrust3 to 527.
        set LandThr to 1.
        set LandBurnFloor to 700.
        set LandJerkMax to 6.
        set LandFlatAlt to 0.
        set LandFlatTilt to 6.
        set BoostAirOne to 0.0001186.
        set BoostAirTwo to 0.00000000213.
        set GlideAlt to 26540.
        set GlideLead to 4.42.
        set GlideRate to 3.
        set GlideGain to 22.
        set GlideMax to 14.
        set BoostReach to 1.13.
        set BoostTop to 8680.
        set BoostShutAlt to 170.
        set BoostBrakeAcc to 52.2.
        set MidTop to 9.5.
        set LandPathTilt to 14.4.
        set LandPathOut to 0.534.
        set BoostCalm to 2.52.
        set BoostTiltCost to 524.
        set BoostSoft to 34.9.
        set BoostTurnLow to 0.7.
        set BoostTurnTime to 1.74.
        set BoostLagLow to 2.
        set BoostLag to 1.58.
        set BoostSpan to 3.21.
        set BoostTiltLow to 9.
        set BoostSpeedCost to 24.5.
        set BoostStill to 1.41.
        set BoostFlowTilt to 15.4.
        set BoostPole to 0.55.
        set ArmAimAlt to 35.
        set ArmAimMaxOffset to 6.
        set BoostKp to 0.6.
        set BoostKd to 0.4.
        set BoostTs to 1.
        set BoosterGlideDistance to 1000.
        set BoostNear to 12.
        return.
    }
    set BoosterRaptorThrust to 2110.
    set BoosterRaptorThrust3 to 2110.
    set LandThr to 0.85.
    set LandThrLast to 0.777.
    set LandThrTop to 1.22.
    set MidTop to 16.2.
    set LandBurnFloor to 700.
    set LandLiftLoss to 7.
    set LandJerkMax to 6.
    set LandPathOut to 0.5.
    set GlideAlt to 25000.
    set GlideLead to 4.45.
    set GlideRate to 3.
    set ArmAimMaxOffset to 6.
    set LandFlatAlt to 0.
    set LandFlatTilt to 6.
    set GlideLift to 0.7.
    set BoostShutAlt to 276.
    set BoostTop to 4200.
    set BoostBrakeAcc to 55.1.
    set LandPathTilt to 10.1.
    set BoostLag to 0.997.
    set BoostLagLow to 1.45.
    set BoostSpan to 3.93.
    set BoostCalm to 2.49.
    set BoostTiltCost to 844.
    set BoostTiltLow to 8.38.
    set BoostSoft to 29.8.
    set BoostSpeedCost to 14.1.
    set BoostTurnLow to 0.852.
    set BoostTurnTime to 1.29.
    set BoostReach to 1.39.
    set GlideGain to 19.1.
    set BoostStill to 1.53.
    set ArmAimAlt to 35.
    set BoostKp to 0.416.
    set BoostKd to 0.639.
    set BoostTs to 1.
    set BoostPole to 0.472.
    set GlideMax to 8.71.
    set BoostNear to 20.6.
}

function BoosterTilt {
    parameter aThr, hdg, high.
    local upv is up:vector.
    local vh is vxcl(upv, velocity:surface).
    local fall is max(3, -verticalSpeed).
    local nose is vxcl(upv, facing:forevector)/max(0.5, vdot(facing:forevector, upv)).
    if MiddleEnginesShutdown {
        local pull is max(6, throttle*ship:availablethrust/ship:mass)/BoostLagLow.
        local slow is (BoostPole^3*TargetError - 3*BoostPole^2*vh)/pull - (3*BoostPole*BoostLagLow - 1)*nose.
        local slowTop is tan(BoostTiltLow).
        if slow:mag > slowTop set slow to slow:normalized*slowTop.
        return slow.
    }
    local endAlt is BoostShutAlt.
    local endFall is min(fall, MidTop).
    local lagTime is BoostLag.
    local span is 2*max(0, high - endAlt)/(fall + endFall).
    local slowing is (fall - endFall)/max(0.1, span).
    if span < BoostCalm {
        local part0 is max(0, min(1, (span - BoostStill)/max(0.1, BoostCalm - BoostStill))).
        return calmNose*part0^2*(3 - 2*part0).
    }
    set calmNose to nose.
    set span to max(BoostSpan, span).
    local qNow is ship:q*constant:atmtokpa.
    local dt is span/10.
    local speedCost is BoostSpeedCost.
    local fade is constant:e^(-dt/lagTime).
    local work is max(1, span - BoostCalm).
    local onNose is 1.
    local cmdOne is 0.
    local cmdTwo is 0.
    local onOne is 0.
    local onTwo is 0.
    local velFree is 1.
    local velNose is 0.
    local velOne is 0.
    local velTwo is 0.
    local posFree is 0.
    local posNose is 0.
    local posOne is 0.
    local posTwo is 0.
    from { local i is 0. } until i = 10 step { set i to i + 1. } do {
        local fallNow is max(endFall, fall - slowing*(i + 0.5)*dt).
        local qThen is qNow*(fallNow/fall)^2.
        local lift is BoostLift*Scale^2*qThen/(1 + qThen/10)^0.55/ship:mass.
        local hold is 1/(1 + dt*(lift + BoostDrag*Scale^2*qThen/ship:mass)/fallNow).
        local push is (aThr - lift)*dt.
        set onNose to onNose*fade.
        set cmdOne to cmdOne*fade + (choose 1 - fade if (i + 0.5)*dt < work/2 else 0).
        set cmdTwo to cmdTwo*fade + (choose 1 - fade if (i + 0.5)*dt >= work/2 and (i + 0.5)*dt < work else 0).
        set onOne to onOne*fade + cmdOne*(1 - fade).
        set onTwo to onTwo*fade + cmdTwo*(1 - fade).
        set velFree to velFree*hold.
        set velNose to (velNose + push*onNose)*hold.
        set velOne to (velOne + push*onOne)*hold.
        set velTwo to (velTwo + push*onTwo)*hold.
        set posFree to posFree + velFree*dt.
        set posNose to posNose + velNose*dt.
        set posOne to posOne + velOne*dt.
        set posTwo to posTwo + velTwo*dt.
    }
    local missEnd is TargetError + (LandPathOut - BoostNear)*hdg - posFree*vh - posNose*nose.
    local velEnd is -velFree*vh - velNose*nose.
    local sumOne is posOne^2 + speedCost*velOne^2 + BoostTiltCost*onOne^2 + BoostSoft.
    local sumTwo is posTwo^2 + speedCost*velTwo^2 + BoostTiltCost*onTwo^2 + BoostSoft.
    local sumMix is posOne*posTwo + speedCost*velOne*velTwo + BoostTiltCost*onOne*onTwo.
    local needOne is posOne*missEnd + speedCost*velOne*velEnd - BoostTiltCost*onOne*onNose*nose.
    local needTwo is posTwo*missEnd + speedCost*velTwo*velEnd - BoostTiltCost*onTwo*onNose*nose.
    local lean is (sumTwo*needOne - sumMix*needTwo)/(sumOne*sumTwo - sumMix^2).
    local top is tan(LandPathTilt).
    if lean:mag > top set lean to lean:normalized*top.
    local flow is -vh/fall.
    local away is lean - flow.
    local room is tan(min(60, BoostFlowTilt*max(1, BoostFlowPress/max(0.1, qNow)))).
    if away:mag > room set lean to flow + away:normalized*room.
    return lean.
}

function AirDrag {
    parameter fast.
    local i is 0.
    until i > DRAGS:length - 3 or fast < DRAGS[i + 1][0] set i to i + 1.
    local low is DRAGS[i].
    local top is DRAGS[i + 1].
    return low[1] + (top[1] - low[1])*min(1, (fast - low[0])/(top[0] - low[0])).
}

function BoosterZem {
    parameter miss, vh, high.
    local fall is max(50, -verticalSpeed).
    local side is vh:mag.
    local part0 is 1.
    local away is 0.
    local clock is 0.
    local burning is false.
    local brake is BoostBrakeAcc.
    local size is Scale^2/2.56/ship:mass.
    local dt is 1.25.
    until clock > 60 or high < BoostShutAlt or fall <= MidTop {
        local fast is sqrt(fall^2 + (part0*side)^2).
        local air is 1.225*constant:e^(-BoostAirOne*high - BoostAirTwo*high^2).
        local drag is AirDrag(fast)*air*fast*size.
        if not burning and high < BoostShutAlt + fast*IgnitionTime + (fast^2 - MidTop^2)/(2*BoostBrakeAcc) and high < BoostTop {
            set burning to true.
            set brake to max(BoostBrakeAcc, (fast^2 - MidTop^2)/(2*max(50, high - BoostShutAlt))).
            set dt to 0.7.
        }
        if burning {
            local qNow is 0.0005*air*fast^2.
            set drag to drag + BoostLift*2.56*size*qNow/(1 + qNow/10)^0.55/fast.
            set fall to max(MidTop, fall - brake*dt).
        }
        else set fall to (fall + 9.8*dt)/(1 + drag*dt).
        set part0 to part0/(1 + drag*dt).
        set away to away + part0*dt*(choose BoostReach if burning else 1).
        set high to high - fall*dt.
        set clock to clock + dt.
    }
    return list(miss - away*vh, clock).
}

function BoosterFar {
    parameter high.
    if not (defined CatchHingeGeo) return ErrorVector:mag > 600*Scale.
    local upv is up:vector.
    local hdg is vxcl(upv, TheTowerHeadingVector):normalized.
    local miss is vxcl(upv, CatchHingeGeo:position + (CatchRailMid*Scale + LandPathOut)*hdg - BoosterCore:position).
    return BoosterZem(miss, vxcl(upv, velocity:surface), high)[0]:mag > BoostFar*Scale.
}
function BoosterSteerLow {
    set steeringManager:maxstoppingtime to BoostTurnLow.
    set steeringManager:pitchts to BoostTs.
    set steeringManager:yawts to BoostTs.
    set steeringManager:pitchpid:kp to BoostKp.
    set steeringManager:yawpid:kp to BoostKp.
    set steeringManager:pitchpid:kd to BoostKd.
    set steeringManager:yawpid:kd to BoostKd.
}
function BoosterBrake {
    parameter high.
    return max(0, airspeed^2 - MidTop^2)/(2*max(1, high - BoostShutAlt)).
}

function BoosterBurnAlt {
    return min(BoostTop, BoostShutAlt + airspeed*IgnitionTime + max(0, airspeed^2 - MidTop^2)/(2*BoostBrakeAcc)).
}


function EnginesFew {
    parameter cluster, countNow.
    if countNow > 3 cluster:getmodule("ModuleSEPEngineSwitch"):doaction("next engine mode", true).
}

function EnginesMany {
    parameter cluster, countNow.
    if countNow < 13 cluster:getmodule("ModuleSEPEngineSwitch"):doaction("previous engine mode", true).
}

function TurnBegin {
    parameter goalFacing.
    set TurnNose to ship:facing:forevector.
    set TurnTop to ship:facing:topvector.
    set TurnGoal to goalFacing:forevector.
    set TurnGoalTop to goalFacing:topvector.
    set turnAxis to angleaxis(360 * random(), TurnNose) * ship:facing:starvector.
    set turnFree to time:seconds + 2 + random().
    set turnClock to time:seconds.
}

function TurnLeft {
    return vang(TurnNose, TurnGoal).
}

function TurnFacing {
    local dt is min(0.2, time:seconds - turnClock).
    if dt > 0 {
        set turnClock to time:seconds.
        local left is TurnLeft().
        if time:seconds > turnFree {
            local straight is vcrs(TurnNose, TurnGoal).
            if left < 170 and straight:mag > 0.01 {
                set turnAxis to (turnAxis + min(1, dt / 0.8) * (straight:normalized - turnAxis)).
                if left < 40 or turnAxis:mag < 0.1 set turnAxis to straight.
                set turnAxis to turnAxis:normalized.
            }
        }
        local lag is vang(ship:facing:forevector, TurnNose).
        local step0 is turnRate * dt * max(0, min(1, (30 - lag) / 15)).
        if time:seconds > turnFree set step0 to min(step0, left).
        local spin is angleaxis(step0, turnAxis).
        set TurnNose to (spin * TurnNose):normalized.
        set TurnTop to vxcl(TurnNose, spin * TurnTop):normalized.
        if left < 60 {
            local want is vxcl(TurnNose, TurnGoalTop).
            local gap is vang(TurnTop, want).
            local part0 is min(gap, 12 * dt).
            if vdot(vcrs(TurnTop, want), TurnNose) < 0 set part0 to -part0.
            set TurnTop to vxcl(TurnNose, angleaxis(part0, TurnNose) * TurnTop):normalized.
        }
    }
    return lookdirup(TurnNose, TurnTop).
}

function RingOn {
    return BoosterRow("ring") and ship:partsnamedpattern("BOOSTER[.]HSR"):length > 0.
}

function RingDrop {
    parameter corePart, farLoad.
    if not RingOn() return false.
    local ringPart is ship:partsnamedpattern("BOOSTER[.]HSR")[0].
    corePart:getmodule("ModuleDecouple"):doaction("decouple", true).
    wait 0.1.
    if RingOn() and corePart:hasmodule("ModuleDockingNode") {
        local latch is corePart:getmodule("ModuleDockingNode").
        if latch:hasaction("undock node") latch:doaction("undock node", true).
        wait 0.1.
    }
    if RingOn() return false.
    if kuniverse:activevessel = ringPart:ship kuniverse:forceactive(ship).
    set ringPart:ship:name to "Booster HSR".
    set ship:name to "Booster".
    farLoad:call().
    return true.
}
