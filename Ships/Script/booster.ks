wait until ship:unpacked.

for libName in list("common", "tower", "win", "boosters") {
    if homeconnection:isconnected and exists("0:/lib/" + libName + ".ks") {
        if not exists("1:/lib") createdir("1:/lib").
        copypath("0:/lib/" + libName + ".ks", "1:/lib/" + libName + ".ks").
    }
    runoncepath("1:/lib/" + libName + ".ks").
}
set MessageHud to false.

set TFinstalled to false.
for engines in ship:engines {
    if engines:hasmodule("TestFlightCore") {set TFinstalled to true. break.}
}
print "TestFlight installed: "+TFinstalled.
wait 0.2.

set L to ReadSettings().
set highSplash to SettingOr(L, "highSplash", false).

if homeconnection:isconnected {
    if config:arch {
        shutdown.
    }
    switch to 0.
    if exists("1:booster.ksm") {
        if homeconnection:isconnected {
            if open("0:booster.ks"):readall:string = open("1:/boot/booster.ks"):readall:string {}
            else {
                COMPILE "0:/booster.ks" TO "0:/booster.ksm".
                if homeconnection:isconnected {
                    copypath("0:booster.ks", "1:/boot/").
                    copypath("booster.ksm", "1:").
                    set core:BOOTFILENAME to "booster.ksm".
                    reboot.
                }
            }
        }
    }
    else {
        print "booster.ksm doesn't yet exist in boot.. creating..".
        COMPILE "0:/booster.ks" TO "0:/booster.ksm".
        copypath("0:booster.ks", "1:/boot/").
        copypath("booster.ksm", "1:").
        set core:BOOTFILENAME to "booster.ksm".
        reboot.
    }
}

set config:ipu to 800.

set LogData to true.
set ShipType to "".
set BoosterType to "".
set HSRType to "".
set starship to "xxx".
set ShipFound to false.
set LandSomewhereElse to false.
set LatCtrl to 0.
set LngCtrl to 0.
set LngError to 0.
set LatError to 0.
set ErrorVector to vCrs(north:vector,up:vector)*24000.
set RandomFlip to false.
set NrCounterEngine to list().
set missingCount to 0.
set inactiveCount to 0.
set GridfinLength to 0.
set PadB to false.

set GFset to false.
set ECset to false.
set BTset to false.
BoosterKnow().
for part in ship:parts {

    if part:name:contains("BOOSTER.CORE") and not BTset {
        set BoosterType to BoosterKind.
        set BoosterCore to part.
        set bLOXTank to part.
        set bCH4Tank to part.
        set bCMNDome to part.
        set FWD to part.
        set HSR to part.
        if RingOn() set HSR to ship:partsnamedpattern("BOOSTER[.]HSR")[0].
        set HSRType to BoosterKind.
        set RandomFlip to false.
        set DumpVents to list().
        set ModulesFound to false.
        set x to 0.
        until x > part:modules:length-1 or ModulesFound {
            if part:getmodulebyindex(x):name = "ModuleEnginesFX" {
                DumpVents:add(part:getmodulebyindex(x)).
                set ModulesFound to true.
                break.
            }
            set x to x+1.
        }
        set BTset to true.
        set SinglePartBooster to true.
    }
    if part:name:contains("BOOSTER.CLUSTER") and not ECset {
        set BoosterEngines to ship:partsnamedpattern("BOOSTER[.]CLUSTER").
        set ECset to true.
    }
    if part:name:contains("BOOSTER.GRIDFIN") and not GFset {
        set GridfinLength to ship:partsnamedpattern("BOOSTER[.]GRIDFIN"):length.
        set GridfinsName to part:name.
        set GFset to true.
    }
}

if defined HSR set HSRpartname to HSR:name.
else set HSRpartname to "keinHSRmontiert".


print GridfinLength.

if GridfinLength = 4 {
    set Gridfins to list("","","","").
    for fin in ship:partsnamed(GridfinsName) {
        if vAng(vxcl(facing:forevector, fin:position - BoosterCore:position), facing:topvector) < 90 and vAng(vxcl(facing:forevector, fin:position - BoosterCore:position), facing:starvector) < 90 {
            set Gridfins[0] to fin.
        }
        else if vAng(vxcl(facing:forevector, fin:position - BoosterCore:position), facing:topvector) > 90 and vAng(vxcl(facing:forevector, fin:position - BoosterCore:position), facing:starvector) < 90 {
            set Gridfins[1] to fin.
        }
        else if vAng(vxcl(facing:forevector, fin:position - BoosterCore:position), facing:topvector) > 90 and vAng(vxcl(facing:forevector, fin:position - BoosterCore:position), facing:starvector) > 90 {
            set Gridfins[2] to fin.
        }
        else if vAng(vxcl(facing:forevector, fin:position - BoosterCore:position), facing:topvector) < 90 and vAng(vxcl(facing:forevector, fin:position - BoosterCore:position), facing:starvector) > 90 {
            set Gridfins[3] to fin.
        }
    }
}
else if GridfinLength = 3 {
    set Gridfins to list("","","").
    for fin in ship:partsnamed(GridfinsName) {
        if vAng(vxcl(facing:forevector, fin:position - BoosterCore:position), -facing:topvector) < 60 {
            set Gridfins[0] to fin.
        }
        else if vAng(vxcl(facing:forevector, fin:position - BoosterCore:position), facing:starvector) < 60 {
            set Gridfins[1] to fin.
        }
        else if vAng(vxcl(facing:forevector, fin:position - BoosterCore:position), -facing:starvector) < 60 {
            set Gridfins[2] to fin.
        }
    }
}
else set Gridfins to list("","").
set x to 0.
set missingFin to list().
set foundFin to list().
set FinIDs to list().
set AllFINIDs to list().
set foundFinPart to list().
set done to false.
for fins in ship:partsnamed(GridfinsName) {
    AllFINIDs:add(fins:uid).
}
for fin in Gridfins {
    if fin = "" {
        missingFin:add(x).
    } else {
        FinIDs:add(fin:uid).
    }
    set x to x+1.
}
when x = GridfinLength then set done to true.
wait until done.
if missingFin:length > 0 {
    for id in AllFINIDs {
        if FinIDs:contains(id) {}
        else {
            foundFin:add(id).
        }
    }
}
from {local m is 0.} until m=foundFin:length STEP {set m to m+1.} DO {
    for Finpart in ship:parts {
        if Finpart:uid = foundFin[m] foundFinPart:add(Finpart).
    }
}
from {local o is 0.} until o=foundFin:length STEP {set o to o+1.} DO {
    for n in missingFin {
        set Gridfins[n] to foundFinPart[o].
    }
}
print Gridfins.
wait 0.2.

set ShipTypeFound to false.
for part in ship:parts {
    if part:name:contains("SHIP.CORE") {
        set ShipTank to part.
        set ShipConnectedToBooster to true.
        set ShipTank:getmodule("kOSProcessor"):volume:name to "Starship".
    }
    if part:name:contains("OLM.B2") {
        set PadB to true.
    }
    if part:name:contains("SHIP.CORE") {
        set RandomFlip to false.
        set ShipType to BoosterKind.
        set ShipTypeFound to true.
    }
    else if not ShipTypeFound set ShipType to "None".
}

set EnginesFound to false.
FindEngines().

function FindEngines {
    if BoosterEngines[0]:children:length > 1 and (BoosterEngines[0]:children[0]:name:contains("SEP.26.R3.SL.C") or BoosterEngines[0]:children[0]:name:contains("Raptor.3RB") or BoosterEngines[0]:children[0]:name:contains("SEP.26.R3.SL.B") or BoosterEngines[0]:children[0]:name:contains("RAPTOR2.SL") or BoosterEngines[0]:children[1]:name:contains("RAPTOR2.SL") or BoosterEngines[0]:children[1]:name:contains("SEP.26.R3.SL.C") or BoosterEngines[0]:children[1]:name:contains("SEP.26.R3.SL.B") or BoosterEngines[0]:children[0]:title:contains("Nagata")) {
        set BoosterSingleEngines to true.
        set BoosterSingleEnginesRB to list().
        set BoosterSingleEnginesRC to list().
        set MissingList to list().
        set x to 1.
        until x > 33 {
            if ship:partstagged(x:tostring):length > 0 {
                if x < 14 BoosterSingleEnginesRC:insert(x-1,ship:partstagged(x:tostring)[0]).
                else BoosterSingleEnginesRB:insert(x-14,ship:partstagged(x:tostring)[0]).
            }
            else {
                if x < 14 BoosterSingleEnginesRC:insert(x-1, False).
                else BoosterSingleEnginesRB:insert(x-14, False).
                MissingList:add(x).
            }
            print x.
            set x to x + 1.
        }
        if MissingList:length > 0 {
            print("The Booster is missing " + MissingList:length + " Engines!").
            if MissingList:length > 0 print MissingList.
        }
    }
    else {
        print "No Single Engines Found".
        print BoosterEngines[0]:children:length.
        set BoosterSingleEngines to false.
    }
    set EnginesFound to true.
}

set ModulesFound to false.
when EnginesFound then {
    if not BoosterSingleEngines {
        set x to 0.
        until x > BoosterEngines[0]:modules:length - 1 {
            set GimbMod to BoosterEngines[0]:getmodulebyindex(x).
            if GimbMod:name = "ModuleGimbal" {
                if GimbMod:gethiddenfield("gimbaltransformname") = "GimbalCore" or GimbMod:gethiddenfield("gimbaltransformname") = "Core" or GimbMod:gethiddenfield("gimbaltransformname") = "Gimbal_Center_Three" or GimbMod:gethiddenfield("gimbaltransformname") = "GimbalCenter"
                    set CtrGimbMod to GimbMod.
                else if GimbMod:gethiddenfield("gimbaltransformname") = "Gimbal2Inner" or GimbMod:gethiddenfield("gimbaltransformname") = "2Inner" or GimbMod:gethiddenfield("gimbaltransformname") = "Gimbal2" or GimbMod:gethiddenfield("gimbaltransformname") = "Gimbal_Middle_Two"
                    set Mid2GimbMod to GimbMod.
                else if GimbMod:gethiddenfield("gimbaltransformname") = "GimbalInner" or GimbMod:gethiddenfield("gimbaltransformname") = "Inner" or GimbMod:gethiddenfield("gimbaltransformname") = "Gimbal" or GimbMod:gethiddenfield("gimbaltransformname") = "Gimbal_Middle_Eight"
                    set MidGimbMod to GimbMod.
            }
            set x to x + 1.
        }
    }
    if defined CtrGimbMod {} else set CtrGimbMod to false.
    if defined MidGimbMod {} else set MidGimbMod to false.
    if defined Mid2GimbMod {} else set Mid2GimbMod to MidGimbMod.
}

wait until EnginesFound.

set maxDecel to 0.00001.
set TotalstopTime to 0.
set TotalstopDist to 0.
set stopDist3 to 0.
set landingRatio to 0.
set BoostBackComplete to false.
set lastVesselChange to time:seconds.
set LandingBurnStarted to false.
set BoosterHeight to 0.
set TimeStabilized to 0.
set LFBooster to 0.
set LFBoosterCap to 0.
set LiftingPointToGridFinDist to 0.
set MiddleEnginesShutdown to false.
set TowerExists to false.
set TargetOLM to false.
set ShipNotFound to false.
set missionTimer to 0.
set BoosterRot to 0.
if BoosterCore:hasmodule("FARPartModule") {
    set FAR to true.
}
else {
    set FAR to false.
}

set RSS to false.
set KSRSS to false.
set STOCK to false.
set Rescale to false.
set Block1HSR to false.
set command to "".
set GF to false.
set GFnoGO to false.
set GE to false.
set GG to false.
set GT to false.
set GD to true.
set GfC to false.
set FC to false.
set EC to false.
set PollTimer to 999.
set HSRJet to false.
set flipStartTime to -2.
set PurePitchFlip to false.
set FlipRampActive to false.
set FlipCmdAngle to 0.
set FlipTotalAngle to 0.
set SteeringVector to ship:facing.
set VentAllowed to false.
set OverlayTimer to 0.
set ActiveRC to 0.
set ActiveRB to 0.
set MecoTime to 0.
set PeakEngines to 0.
set FullThrustAngle to 15.
set RaptorMeasured to 0.
set RaptorThrustLive to 0.
set TouchdownTime to 0.
set LiftoffMass to 0.
set LiftoffTWR to 0.
set EngMask to "".
set EngGeom to "".
set EngineModes to lexicon(
    "CenterThree", 3, "Center Three", 3, "Core", 3,
    "2Inner", 5, "MiddleTwo", 5, "Middle Two", 5,
    "Middle Inner", 13, "Inner", 13, "Middle Ten", 13, "MiddleEight", 13, "Middle Eight", 13,
    "All Engines", 33, "All", 33, "Outer Twenty", 33, "OuterTwenty", 33
    ).
set MaxRollFix to 20.
set RollFixReturn to 12.
set RollRangeNormal to 3.
set RollRangeSaved to 3.
set MidStageDone to false.
set RollFrozen to false.
set RollNote to "".
set oPhase to "idle".
set PrevLogTime to 0.
set OxBooster to 0.
set OxBoosterCap to 1.
set LFdensity to 0.
set LandingReserveUnits to 10500.
set cAbort to false.
set ArmsAsl to 0.
set ArmsGeo to 0.
set ArmsLost to false.
set ArmsNow to 0.
set ArmsTime to -1.
set ArmsSaved to -1.
list targets in shiplist.
set BoosterLanded to false.
set WobblyBooster to false.
set TowerRotationVector to -vCrs(north:vector,up:vector).
set RollVector to vCrs(north:vector,up:vector).
set PositionError to RollVector.
set LandingVector to up:vector.
set TheTowerHeadingVector to vCrs(up:vector, north:vector).
set FlipTime to 0.
set CounterEngine to false.
set LandingBurnEC to false.
set Idle to true.
set offshoreDivert to false.
set AllSet to false.
set AllOnce to false.
set fullAuto to false.
set LZchange to false.
set TMinusCountdown to 17.
set rebooted to false.
set downToThree to false.
set MidShutdownSpeed to 69.
set TargetMidShutdown to 300.

if TFinstalled {
    set BBIgn to 100.
    set LBIgnC to 100.
    set LBIgnM to 100.
    set ifIgn to 0.
}
else {
    set BBIgn to 98.
    set LBIgnC to 98.
    set LBIgnM to 98.
    set ifIgn to 0.1.
}

set ArmCloseMaxOffset to 4.
set ArmGripAngle to 5.
set ArmGripSpeed to 10.
set ArmsCloseSent to false.
set CatchPos to v(0,0,0).
set CatchOffsetAlong to 6.0.
set CatchRailMid to 9.5.
set CatchPinArm to 14.
set CatchBaseArm to 27.
set LandSlowAlt to 50.
set LandSlowSpeed to 20.
set LandSoftAlt to 2.5.
set LandSlideAcc to 1.5.
set LandFlareTime to 9.
set LandAimOut to 60.
set LandAimNear to 0.
set LandPathOut to 0.
set LandPathGo to 16.
set LandPathGoMin to 8.3.
set LandPathGoLead to 2.7.
set LandPathKp to 0.1435.
set LandPathKv to 0.8079.
set LandPathKa to 1.5932.
set LandPathTilt to 14.45.
set LandFlatAlt to 0.
set LandFlatArm to 10.
set LandFlatRate to 0.8.
set LandFlatDamp to 1.
set LandFlatLead to 0.45.
set LandFlatTilt to 6.
set LandFlatGoMin to 7.
set LandNoseLast to 0.
set LandNoseWas to v(0,0,0).
set LandNoseRate to v(0,0,0).
set GlideAlt to 0.
set GlideOn to false.
set GlideVec to v(0,0,0).
set GlideGain to 4.
set GlideLead to 4.
set GlideBurn to 2.4.
set GlideLift to 0.7.
set GlideMax to 10.
set GlideRate to 1.5.
set GlideTs to 2.
set GlideKd to 0.4.
set GlideRollTs to 8.
set GlideRollWas to 0.
set GlideLean to v(0,0,0).
set GlideLast to 0.
set LandFlareLead to 0.8.
set LandFlareGain to 1.
set LandFlareMax to 1.2.
set LandTiltEnd to 0.5.
set LandSlideTime to 25.
set LandMidAlt to 480.
set LandMidSpeed to 95.
set LandSideKi to 0.3.
set LandSideMax to 0.8.
set LandSideAlt to 150.
set LandSideZone to 1.5.
set LandSideInt to 0.
set LandSideLast to 0.
set LandPosTime to 2.4.
set LandVelTime to 1.0.
set LandLatDecel to 2.4.
set LandLead to 0.5.
set LandSteerKp to 1.
set LandSteerTs to 1.
set LandLiftCoeff to 0.7.
set LandTiltMax to 16.
set LandTiltMin to 11.
set LandTiltCatch to 2.5.
set LandTiltSlope to 0.06.
set LandThr to 1.
set LandThrLast to 1.
set LandThrTop to 1.
set MidTop to 150.
set LandThrMin to 0.33.
set LandBurnFloor to 750.
set LandTrackTime to 1.5.
set LandReach to 2.4.
set LandSmoothSpeed to 0.
set LandGoMin to 11.4.
set LandGainPos to 60.
set LandGainVel to 36.
set LandGainAcc to 9.
set LandDriftAhead to 0.
set LandDriftSide to 0.
set LandFinLimit to 0.
set LandRollRate to 0.
set LandRollDir to v(0,0,0).
set LandRollLast to 0.
set LandGoLead to 1.6.
set LandJerkLead to 0.7.
set LandJerkMax to 1.8.
set LandLiftLoss to 6.
set LandAccTau to 0.25.
set LandAcc to v(0,0,0).
set LandAccVel to v(0,0,0).
set LandAccLast to 0.
set ArmAimAlt to 140.
set ArmAimMaxOffset to 4.
set ArmNeutral to 8.4.
set ArmPreAlt to 34.
set ArmGripAlt to 14.
set ArmGripMaxOffset to 0.4.
set ArmForceAlt to 8.
set ArmOpenAngle to 75.
set ArmEntryAngle to 32.
set ArmPreAngle to 12.
set ArmPreMaxOffset to 0.6.
set ArmRotDeadband to 3.
set ArmAimGain to 0.3.
set ArmAimLimit to 15.
set CatchHoldTWR to 0.8.
set CatchHoldTime to 4.
set CatchHoldEnd to 0.
set CatchOffsetSide to 0.

function LandingNumbersReal {
    set BoosterGlideDistance to 1600.
    set LandThr to 0.3.
    set LandThrLast to 0.3.
    set LandThrMin to 0.267.
    set LandBurnFloor to 806.9.
    set LandReach to 3.2.
    set LandSlowAlt to 69.4.
    set LandSlowSpeed to 26.3.
    set LandMidAlt to 69.4.
    set LandMidSpeed to 26.3.
    set LandLead to 2.
    set LandTrackTime to 1.
    set LandSlideAcc to 0.9.
    set LandFlareTime to 11.7.
    set LandFlareMax to 2.7.
    set LandTiltMin to 23.09.
    set LandTiltMax to 23.09.
    set LandTiltCatch to 3.53.
    set LandLatDecel to 1.5.
    set LandPosTime to 2.8.
    set LandVelTime to 1.75.
    set LandSlideTime to 20.48.
    set LandSmoothSpeed to 95.29.
    set LandAimOut to -26.
    set LandAimNear to 47.
    set LandPathOut to 20.5.
    set LandFlatAlt to 110.
    set GlideAlt to 6000.
    set CatchRailMid to 10.4.
    set GlideGain to 8.
    set GlideLead to 9.
    set GlideBurn to 2.8.
    set GlideLift to 0.7.
    set GlideMax to 12.
    set GlideRate to 1.5.
    set GlideTs to 6.
    set GlideKd to 0.4.
    set GlideRollTs to 8.
    set LandGoMin to 8.29.
    set LandGoLead to 2.73.
    set LandGainPos to 56.67.
    set LandGainVel to 50.86.
    set LandGainAcc to 13.69.
    set LandJerkLead to 0.372.
    set LandJerkMax to 4.72.
    set LandLiftLoss to 5.28.
    set LandDriftAhead to 0.033.
    set LandDriftSide to 0.023.
    set LandRollRate to 8.
    set LandFinLimit to 18.
    set ArmPreAlt to 24.
    set LandSoftAlt to 0.4.
    set ArmOpenAngle to 95.
    set ArmForceAlt to 11.84.
    set ArmGripAlt to 8.84.
    set ArmGripSpeed to 16.
    set ArmEntryAngle to 50.
    set ArmAimMaxOffset to 6.
    set CatchHoldTime to 1.5.
}

set bGUI to gui(300).
set bGUI:x to 0.
set bGUI:y to -382.
SwSkin(bGUI).

local box is bGUI:addhlayout().
box:addspacing(17).
set CatchState to SwLabel(box, "", 186, 44, 22, "text").
set CatchClock to SwLabel(box, "", 80, 44, 20, "text", "right").
SwPic(bGUI, "line", 300, 1).
bGUI:addspacing(8).
set CatchRows to list().
for names in list(list("Tower", "Engines"), list("Grid fins", "Fuel")) {
    set box to bGUI:addhlayout().
    box:addspacing(17).
    for name in names {
        if name <> names[0] { box:addspacing(18). }
        SwLabel(box, name, 68, 28, 16, "label").
        CatchRows:add(SwLabel(box, "", 56, 28, 16, "text", "right")).
    }
}
bGUI:addspacing(8).
SwPic(bGUI, "line", 300, 1).
set box to bGUI:addhlayout().
set box:style:height to 51.
box:addspacing(17).
set CatchGo to SwButton(box, "go", "Go", 129, 34, 16, { set GD to true. }, 9).
set CatchGap to box:addspacing(8).
set CatchNo to SwButton(box, "no", "No go", 129, 34, 16, { set GD to false. }, 9).
set CatchStop to SwButton(box, "stop", "Abort", 266, 34, 16, { set GD to false. }, 9, "button_abort").
CatchStop:hide().
set CatchAsk to true.

function CatchDecided {
    parameter live.
    if CatchAsk {
        set CatchAsk to false.
        CatchGo:hide().
        CatchNo:hide().
        set CatchGap:amount to 0.
        CatchStop:show().
    }
    if not live {
        set CatchStop:enabled to false.
        SwLook(CatchStop, "stop", "button_abort_disabled", "button_abort_disabled", "button_abort_disabled", "off").
    }
}

function CatchWindow {
    if not bGUI:visible { return. }
    if cAbort { SwPaint(CatchState, "state", "Abort", "bad"). }
    else if PollTimer > 0 {
        if GfC { SwPaint(CatchState, "state", "Go for catch", "ok"). }
        else { SwPaint(CatchState, "state", "No go", "bad"). }
    }
    else if GfC { SwPaint(CatchState, "state", "Catch", "ok"). }
    else { SwPaint(CatchState, "state", "Offshore", "warn"). }

    if PollTimer < 0 or PollTimer > 900 or not CatchAsk { SwPut(CatchClock, ""). }
    else if PollTimer < 10 { SwPaint(CatchClock, "clock", round(PollTimer) + " s", "bad"). }
    else if PollTimer < 20 { SwPaint(CatchClock, "clock", round(PollTimer) + " s", "warn"). }
    else { SwPaint(CatchClock, "clock", round(PollTimer) + " s", "text"). }

    local k is 0.
    for good in list(GT, GE, GG, GF) {
        if good { SwPaint(CatchRows[k], "row" + k, "GO", "ok"). }
        else { SwPaint(CatchRows[k], "row" + k, "NO GO", "bad"). }
        set k to k + 1.
    }
    if CatchAsk {
        if GD {
            SwLook(CatchGo, "go", "button_main_normal", "button_main_hover", "button_main_pressed", "dark").
            SwLook(CatchNo, "no", "button_normal", "button_hover", "button_pressed", "text").
        }
        else {
            SwLook(CatchGo, "go", "button_normal", "button_hover", "button_pressed", "text").
            SwLook(CatchNo, "no", "button_abort_normal", "button_abort_hover", "button_abort_pressed", "text").
        }
    }
}

if bodyexists("Earth") {
    if body("Earth"):radius > 1600000 {
        set RSS to true.
        set offshoreSite to latlng(28.549,-80.5).
        set BoosterHeight to 70.6.
        set LiftingPointToGridFinDist to 4.5.
        if FAR {
            set LngCtrlPID to PIDLOOP(0.35, 0.45, 0.27, -10, 10).
        }
        else {
            set LngCtrlPID to PIDLOOP(0.35, 0.3, 0.27, -10, 10).
        }
        set BoosterGlideDistance to 2800.
        if BoosterSingleEngines set BoosterGlideDistance to BoosterGlideDistance * 1.07.
        set BoosterGlideFactor to 1.05.
        set LngCtrlPID:setpoint to 20.
        set LatCtrlPID to PIDLOOP(0.25, 0.2, 0.15, -5, 5).
        set RollVector to heading(270,0):vector.
        set BoosterRaptorThrust to 2220.
        set BoosterRaptorThrust3 to 2230.
        set BoosterRaptorThrust to 2500.
        set BoosterRaptorThrust3 to 2510.
        set Scale to 1.6.
        set CorrFactor to 0.7.
        set PIDFactor to 24.
        set CatchVS to -0.5.
    }
    else {
        set KSRSS to true.
        set offshoreSite to latlng(28.50895,-80.4).
        set BoosterHeight to 42.2.
        set LiftingPointToGridFinDist to 0.3.
        set LngCtrlPID to PIDLOOP(0.35, 0.3, 0.25, -10, 10).
        set BoosterGlideDistance to 1450.
        if BoosterSingleEngines set BoosterGlideDistance to BoosterGlideDistance * 1.24.
        set BoosterGlideFactor to 1.25.
        set LngCtrlPID:setpoint to 32.
        set LatCtrlPID to PIDLOOP(0.25, 0.2, 0.1, -5, 5).
        set RollVector to heading(242,0):vector.
        set BoosterRaptorThrust to 555.
        set BoosterRaptorThrust3 to 555.
        set BoosterRaptorThrust to 655.
        set BoosterRaptorThrust3 to 660.
        set Scale to 1.
        set CorrFactor to 0.8.
        set PIDFactor to 8.
        set CatchVS to -0.25.
    }
}
else {
    if body("Kerbin"):radius > 1000000 {
        set KSRSS to true.
        set offshoreSite to latlng(28.50895,-80.4).
        if body("Kerbin"):radius < 1500001 {
            set RESCALE to true.
            set offshoreSite to latlng(-0.09,-74.3).
        }
        set BoosterHeight to 42.2.
        set LiftingPointToGridFinDist to 0.3.
        set LngCtrlPID to PIDLOOP(0.35, 0.3, 0.25, -10, 10).
        set BoosterGlideDistance to 1400.
        if BoosterSingleEngines set BoosterGlideDistance to BoosterGlideDistance * 1.24.
        set BoosterGlideFactor to 1.25.
        set LngCtrlPID:setpoint to 32.
        set LatCtrlPID to PIDLOOP(0.25, 0.2, 0.15, -5, 5).
        set RollVector to heading(242,0):vector.
        set BoosterRaptorThrust to 555.
        set BoosterRaptorThrust3 to 555.
        set BoosterRaptorThrust to 655.
        set BoosterRaptorThrust3 to 660.
        set Scale to 1.
        set CorrFactor to 0.8.
        set PIDFactor to 8.
        set CatchVS to -0.4.
    }
    else {
        set STOCK to true.
        set offshoreSite to latlng(-0.097,-73).
        set BoosterHeight to 42.2.
        set LiftingPointToGridFinDist to 0.3.
        set LngCtrlPID to PIDLOOP(0.35, 0.28, 0.36, -10, 10).
        set BoosterGlideDistance to 1040.
        if BoosterSingleEngines set BoosterGlideDistance to BoosterGlideDistance * 1.25.
        set BoosterGlideFactor to 1.15.
        set LngCtrlPID:setpoint to 50.
        set LatCtrlPID to PIDLOOP(0.25, 0.15, 0.15, -5, 5).
        set RollVector to heading(270,0):vector.
        set BoosterRaptorThrust to 555.
        set BoosterRaptorThrust3 to 555.
        set BoosterRaptorThrust to 655.
        set BoosterRaptorThrust3 to 660.
        set Scale to 1.
        set CorrFactor to 0.95.
        set PIDFactor to 8.
        set CatchVS to -0.5.
    }
}

set DragDecel to 0.

set BoosterHeight to 45.4*Scale.
set LngCtrlPID:setpoint to LngCtrlPID:setpoint*1.1*Scale.
set maxAoA to 17.
if RSS {
    LandingNumbersReal().
}
else set BoosterGlideDistance to BoosterGlideDistance * 1.8.
if BoosterKind <> "Block3" BoosterNumbers().
set Block3PollTime to 10.
set BoosterGlideFactor to BoosterGlideFactor * 0.85.

set LFBoosterFuelCutOff to LandingReserveUnits * BoosterRow(choose "reserve" if RSS else "reserveQuarter").
for res in bCH4Tank:resources {
    if res:name = "LqdMethane" or res:name = "CooledLqdMethane" or res:name = "LiquidFuel" {
        if res:density > 0 set LFdensity to res:density.
    }
}

set RadarAltOffset to BoosterHeight.
lock RadarAlt to alt:radar - RadarAltOffset.
lock GSVec to vxcl(up:vector,velocity:surface).
set LandingBurnAlt to 1800.
set TouchdownSpeed to 2.5.
set maxRoll to 5.
set maxAoA to 12.
set maxAoA to 17.

set MZHeight to 70*Scale.

if BoosterSingleEngines set IgnitionTime to 0.64.
else set IgnitionTime to 0.69.

if not ship:status = "FLYING" and not ship:status = "SUB_ORBITAL" or ship:status = "PRELAUNCH" set landingzone to ship:geoposition.
else if addons:tr:hasimpact set landingzone to PointAhead().
else set landingzone to ship:geoposition.

SetGridFinAuthority(36).
DeactivateGridFins().

if exists("0:/logs/BoosterFlightData.csv") {
    deletepath("0:/logs/BoosterFlightData.csv").
}

clearscreen.
print "Booster Nominal Operation, awaiting command..".

print ShipType + "-Ship + " + HSRType + "-HSR + " + BoosterType + "-Booster ".
print "--> RandomFlipDir:" + RandomFlip.

set OnceShipName to false.
set ShipConnectedToBooster to true.
set TelemetryTimer to time:seconds.
set dbactive to false.

on ag10 {
    set GD to true.
    return true.
}
on ag9 {
    set GD to false.
    return true.
}

wait 0.

if BoosterSingleEngines {
    for gimbalEng in BoosterSingleEnginesRC {
        if gimbalEng:hassuffix("activate") gimbalEng:getmodule("ModuleGimbal"):SetField("gimbal limit", 85/Scale).
    }
}
else {
    Mid2GimbMod:SetField("gimbal limit", 80/Scale).
    MidGimbMod:SetField("gimbal limit", 80/Scale).
    CtrGimbMod:SetField("gimbal limit", 85/Scale).
}
set MaxQ to false.
set SECO to false.
set qCheck to 1.

when time:seconds > TelemetryTimer + 0.03 then {
    GUIupdate().
    set TelemetryTimer to time:seconds.
    return true.
}

when time:seconds > OverlayTimer + 0.1 then {
    WriteTelemetry().
    set OverlayTimer to time:seconds.
    return true.
}

when missionTimer > 0 and time:seconds > missionTimer and verticalspeed > 0.1 then {
    set LiftoffMass to ship:mass.
    set LiftoffThrust to ship:availablethrust.
    set LiftoffTWR to LiftoffThrust / max(0.001, LiftoffMass * 9.80665).
}
when MaxQ then set MaxQTime to time:seconds.
when SECO then set SECOTime to time:seconds.

wait 0.1.

until False {
    set ShipConnectedToBooster to ship:partsnamedpattern("SHIP[.]CORE"):length > 0.
    if not OnceShipName {
        set starship to ship:name.
        set OnceShipName to true.
    }
    if ShipConnectedToBooster = "false" and not (ship:status = "LANDED") and altitude > 10000 {
        Boostback().
    }
    set command to "".
    UNTIL NOT CORE:MESSAGES:EMPTY {}
    SET RECEIVED TO CORE:MESSAGES:POP.
    if RECEIVED:CONTENT:CONTAINS(",") {
        set message to RECEIVED:CONTENT:SPLIT(",").
        set command to message[0].
        if message:length > 1 {
            if message:length = 2 set MesParameter to message[1].
        }
    }
    if RECEIVED:CONTENT = "Boostback" {
        print RandomFlip.
        Boostback().
    } else if RECEIVED:CONTENT = "HSRJet"{
        set HSRJet to true.
    }
    else if RECEIVED:CONTENT = "NoHSRJet" {
        set HSRJet to false.
    }
    else if command = "Arms" {
    }
    else if RECEIVED:CONTENT = "Depot" {
    }
    else if RECEIVED:CONTENT = "ShipDetected" {
    }
    else if RECEIVED:CONTENT = "Countdown" {
        set missionTimer to time:seconds.
        set missionTimer to missionTimer + TMinusCountdown.
    }
    else if command = "ScaleT" {
        reboot.
    }
    else if command = "IgnChance" {
        set BBIgn to message[1]:toscalar.
        set LBIgnC to message[2]:toscalar.
        set LBIgnM to message[3]:toscalar.
        set ifIgn to message[4]:toscalar.
    }
    else if command = "fullAuto" {
        if MesParameter = "true" set fullAuto to true.
        else set fullAuto to false.
    }
    else if command = "highSplash" {
        if MesParameter = "true" set highSplash to true.
        else set highSplash to false.
        print "HighSplashdown: " + highSplash.
    }
    else if RECEIVED:CONTENT = "Hotstaging" {
    }
    else if RECEIVED:CONTENT = "SECO" {
        set SECO to true.
    }
    else if command = "TMinusCountdown" {
        set TMinusCountdown to MesParameter:toscalar.
    }
    ELSE {
        PRINT "Unexpected message: " + RECEIVED:CONTENT.
    }
    wait 0.01.
}

function Boostback {
    BoostbackPrepare().
    if verticalspeed > 0 {
        FlipPrepare().
        FlipStart().
        FlipTurn().
        BoostbackBurn().
        CatchDecision().
        HotstageRingDrop().
        CoastTurn().
    }
    else {
        lock steering to facing:forevector.
        set rebooted to true.
    }
    ReturnPrepare().
    Coast().
    EntryPrepare().
    EntrySteering().
    GlidePrepare().
    Glide().
    LandingBurnStart().
    AbortTriggers().
    ArmsTriggers().
    EngineShutdownTrigger().
    LandingBurn().
    CatchHold().
    AfterCatch().
}

function BoostbackPrepare {
    set Idle to false.
    set RollVector to -vxcl(up:vector,facing:forevector).
    if BoosterSingleEngines for eng in BoosterSingleEnginesRB if eng:hassuffix("activate") eng:shutdown.
    wait 0.001.
    set SeparationTime to time:seconds.
    set ShipConnectedToBooster to false.
    if SinglePartBooster BoosterCore:shutdown.
    else SetVents("shutdown engine").
    set config:ipu to 1500.
    rcs off.
    set steeringmanager:maxstoppingtime to 2.
    set steeringManager:pitchpid:kd to 0.5.
    set steeringManager:yawpid:kd to 0.5.

    if RandomFlip set targetAp to ship:apoapsis - 200*Scale.
    else set targetAp to ship:apoapsis + 800*(Scale^1.5).


    setLandingZone().
    setTargetOLM().

    set ApproachUPVector to (landingzone:position - body:position):normalized.
    set ApproachVector to vxcl(up:vector, landingzone:position - ship:position):normalized.
    set ErrorVector to vxcl(up:vector, ship:position - landingzone:position).

    SteeringCorrections().

    if HSRJet set RadarAltOffset to BoosterHeight * 0.6.
    else set RadarAltOffset to BoosterHeight.
}

function FlipPrepare {
    set rebooted to false.
    lock FlipAngle to vang(vxcl(up:vector, facing:forevector), vxcl(up:vector, -ErrorVector)).

    set LaunchPitch to vAng(up:vector, facing:forevector).
    set PitchStrength to ((LaunchPitch)/45)^3.
    set PurePitchFlip to false.
    if RandomFlip {
        set rndPitch to round(random(),1).
        if rndPitch < 0.44 set PitchStrength to -PitchStrength.

        set rndYaw to round(random(),1).
        set YawStrength to max(round(random(),1),0.3).
        if rndYaw < 0.44 set YawStrength to -2.5*YawStrength.
        if 0.4 > YawStrength and YawStrength > -0.4 set PitchStrength to PitchStrength*1.5.
        if abs(YawStrength) + abs(PitchStrength) < 2.4 set PitchStrength to PitchStrength * (1 + 2.4-abs(YawStrength) + abs(PitchStrength)).

        set ship:control:pitch to -2 * PitchStrength.
        set ship:control:yaw to -2 * YawStrength.
        if not RSS set FlipTime to 4.4.
        else set FlipTime to 4.2.
    } else {
        set ship:control:neutralize to true.
        set PurePitchFlip to true.
        if not RSS set FlipTime to 4.5.
        else set FlipTime to 4.2.

    }
    if PurePitchFlip {
        set FlipAxis to vCrs(up:vector, vxcl(up:vector, velocity:surface)):normalized.
        if vdot((ANGLEAXIS(10, FlipAxis) * ship:facing):forevector, up:vector) < vdot(ship:facing:forevector, up:vector) {
            set FlipAxis to -FlipAxis.
        }
        set FlipStartFacing to lookdirup(ship:facing:forevector, -up:vector).
        set FlipTotalAngle to 90 + LaunchPitch.
        set FlipTargetDir to ANGLEAXIS(FlipTotalAngle, FlipAxis) * FlipStartFacing.

        set FlipSlewRate to 15.
        set FlipLead to 20.
        set FlipRampStart to time:seconds.
        lock FlipCmdAngle to min(FlipTotalAngle, min((time:seconds - FlipRampStart) * FlipSlewRate, vAng(ship:facing:forevector, FlipStartFacing:forevector) + FlipLead)).
        lock FlipPitchDir to ANGLEAXIS(FlipCmdAngle, FlipAxis) * FlipStartFacing.
        if BoosterRow("turn") = "random" {
            TurnBegin(FlipTargetDir).
            lock FlipPitchDir to TurnFacing().
            lock FlipCmdAngle to FlipTotalAngle - TurnLeft().
        }
        lock steering to FlipPitchDir.
        set FlipRampActive to true.
    }
    else unlock steering.
    set ship:name to "Booster".
    wait 0.
    rcs on.
    lock throttle to 0.66.
    when time:seconds > SeparationTime + 0.3 then {lock throttle to 0.92.}
    sas off.
    if PurePitchFlip set RollRangeNormal to 180.
    else set RollRangeNormal to 3.
    set SteeringManager:ROLLCONTROLANGLERANGE to RollRangeNormal.
    set RollFrozen to false.
    if PurePitchFlip set SteeringManager:rollts to 2.
    else set SteeringManager:rollts to 5.
    wait 0.1.
    HUDTEXT("Performing Boostback Burn..", 30, 2, 20, green, false).
    set ship:name to "Booster".
    clearscreen.
    print "Starting Boostback".
    set kuniverse:timewarp:warp to 0.
    SetRcsLimit(100).
    if not BoosterSingleEngines MidGimbMod:SetField("gimbal limit", 90).
    if not BoosterSingleEngines MidGimbMod:doaction("free gimbal", true).
    if not BoosterSingleEngines CtrGimbMod:SetField("gimbal limit", 100).
    if not BoosterSingleEngines Mid2GimbMod:SetField("gimbal limit", 90).
    if not BoosterSingleEngines Mid2GimbMod:doaction("free gimbal", true).
    if BoosterSingleEngines {
        set x to 1.
        until x > 3 {
            if BoosterSingleEnginesRC[x-1]:hassuffix("activate") BoosterSingleEnginesRC[x-1]:getmodule("ModuleGimbal"):SetField("gimbal limit", 75).
            set x to x + 1.
        }
        set x to 1.
        until x > 3 {
            if BoosterSingleEnginesRC[x-1]:hassuffix("activate") set BoosterSingleEnginesRC[x-1]:gimbal:lock to false.
            set x to x + 1.
        }
    }
    SteeringCorrections().

    if RSS {
        SetLoadDistances(1750000).
    }
    else if KSRSS {
        SetLoadDistances(1500000).
    }
    else {
        SetLoadDistances(355000).
    }
}

function FlipStart {
    wait 0.001.
    if defined L and not starship:contains("Starship") {
        if L:haskey("Ship Name") {
            set starship to L["Ship Name"].
            until ShipFound or verticalspeed < 0 or ShipNotFound {
                list targets in tgtlist.
                for tgt in tgtlist {
                    if (tgt:name) = (starship) {
                        set ShipFound to true.
                        print tgt:name.
                        wait 0.001.
                    }
                }
                if not (ShipFound) {
                    set waittimer to time:seconds.
                    when waittimer + 3 > time:seconds then {
                        for tgt in tgtlist {
                            if tgt:name:contains("Starship") and (tgt:status = "SUB_ORBITAL" or tgt:status = "FLYING" or tgt:status = "ORBITAL")
                                if tgt:orbit:periapsis < ship:body:atm:height {
                                set ShipFound to true.
                                print tgt:name.
                                set starship to tgt:name.
                                wait 0.001.
                            }
                        }
                        if not ShipFound set ShipNotFound to true.
                    }
                }
                wait 0.
            }
        }
    } else if starship:contains("Starship") {
        set ShipFound to true.
    }

    if ship:partsnamed(HSRpartname):length = 0 {
        set ship:name to "Booster".
        set Block1HSR to true.
    }

    set flipStartTime to time:seconds.

    if PurePitchFlip {
        when (FlipCmdAngle > FlipTotalAngle - 1 and vAng(ship:facing:forevector, FlipTargetDir:forevector) < 12) or time:seconds > flipStartTime + 40 then {
            set FlipRampActive to false.
            unlock FlipPitchDir.
            lock SteeringVector to lookdirup(vxcl(up:vector, -ErrorVector), up:vector).
            lock steering to SteeringVector.
        }
    }
    else {
        when time:seconds > flipStartTime + FlipTime*0.6 then {
            lock SteeringVector to lookdirup(vxcl(up:vector, -ErrorVector), up:vector).
            lock steering to SteeringVector.
        }
    }

    set MidStageDone to false.
    when (FlipRampActive and FlipTotalAngle > 0 and FlipCmdAngle > FlipTotalAngle * 0.3)
        or time:seconds > flipStartTime + 9 then {
        if not MidStageDone and not BoosterSingleEngines {
            set MidStageDone to true.
            if BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):hasfield("Mode") {
                set Mode to EngineMode().
                if Mode = "2Inner" or Mode = "MiddleTwo" or Mode = "Middle Two" or Mode = "Raptor_3_2Inner" or BoosterKind <> "Block3" {
                    MidGimbMod:SetField("gimbal limit", 90).
                    MidGimbMod:doaction("free gimbal", true).
                    Mid2GimbMod:SetField("gimbal limit", 90).
                    Mid2GimbMod:doaction("free gimbal", true).
                    MoreEngines().
                }
            }
        }
    }

    when vAng(facing:forevector, vxcl(up:vector, -ErrorVector)) < FullThrustAngle or time:seconds > flipStartTime + 22 then {
        if BoosterSingleEngines {
            set tEngStart to time:seconds.
            for eng in BoosterSingleEnginesRC if eng:hassuffix("activate") eng:activate.
            when time:seconds - tEngStart > 0.8 then {
                StartEngines(BoosterSingleEnginesRB, list(0, 2, 4, 6, 8, 10, 12, 14, 16, 18), BBIgn).
                when time:seconds - tEngStart > 1.2 then {
                    StartEngines(BoosterSingleEnginesRB, list(1, 3, 5, 7, 9, 11, 13, 15, 17, 19), BBIgn).
                }
            }
        }
        else if BoosterKind = "Block3" {
            Mid2GimbMod:SetField("gimbal limit", 90).
            MidGimbMod:SetField("gimbal limit", 90).
            MidGimbMod:doaction("free gimbal", true).
            set tEngStart to time:seconds.
            MoreEngines().
            when time:seconds - tEngStart > 0.95 then {
                set Mode to "".
                set Mode to EngineMode().
                if Mode = "All Engines" or Mode = "All" or Mode = "Outer Twenty" or Mode = "OuterTwenty" {}
                else MoreEngines().
            }
        }
        when ship:groundspeed < 120 then {
            if BoosterSingleEngines {
                set tEngStop to time:seconds.
                StopEngines(BoosterSingleEnginesRB, list(0, 2, 4, 6, 8, 10, 12, 14, 16, 18), BBIgn).
                when time:seconds - tEngStop > 0.3 then {
                    StopEngines(BoosterSingleEnginesRB, list(1, 3, 5, 7, 9, 11, 13, 15, 17, 19), BBIgn).
                    for eng in BoosterSingleEnginesRB if eng:hassuffix("activate") eng:shutdown.
                }
            }
            else if BoosterKind = "Block3" {
                FewerEngines().
            }
        }
    }
    when time:seconds > flipStartTime + FlipTime*0.75 or vAng(facing:forevector, vxcl(up:vector, -ErrorVector)) < 90 then {
        set ship:control:neutralize to true.
        set steeringmanager:maxstoppingtime to 1 + FlipAngle/(300*Scale) * FlipTime.
    }

    when time:seconds > flipStartTime + FlipTime or vAng(facing:forevector, -vxcl(up:vector,velocity:surface)) < 60
        or vAng(vxcl(up:vector, -ErrorVector),facing:forevector) < 70 and vAng(up:vector,facing:forevector) > 90 then {
        set steeringmanager:yawtorquefactor to 0.9.
        set steeringmanager:maxstoppingtime to 1*Scale + FlipAngle/(260*Scale) * FlipTime.
        set steeringManager:rollcontrolanglerange to 70.
        set steeringManager:rolltorquefactor to 14.
        set SteeringManager:rollts to 2.
        lock throttle to 0.75.
        set FC to true.
        if not fullAuto bGUI:show().
        if fullAuto bGUI:hide().
    }
    when time:seconds > flipStartTime + FlipTime * 1.24 then {
        set steeringmanager:maxstoppingtime to 0.8 + FlipAngle/(220*Scale) * FlipTime.
        unlock FlipAngle.
    }

    when time:seconds > flipStartTime + 10 then {
        set steeringmanager:yawtorquefactor to 0.7.
        set steeringmanager:maxstoppingtime to 0.6.
        set config:ipu to 1500.
        rcs on.
    }
    when BoostBackComplete then
        set steeringmanager:yawtorquefactor to 0.1.

    when ((time:seconds > flipStartTime + 45 and RSS) or (time:seconds > flipStartTime + 55 and KSRSS)) or (time:seconds > flipStartTime + 50 and not (RSS or KSRSS)) then {
        CatchDecided(GfC).
    }
    when time:seconds > flipStartTime + 140 then {
        set steeringmanager:yawtorquefactor to 1.
    }

    set SteeringManager:pitchtorquefactor to 1.
    SteeringCorrections().
}

function FlipTurn {
    until vang(vxcl(up:vector, facing:forevector), vxcl(up:vector, -ErrorVector)) < 98 and AllSet or verticalspeed < -50 {
        SteeringCorrections().
        if ship:partsnamed(HSRpartname):length = 0 {
            set ship:name to "Booster".
            set Block1HSR to true.
        }
        if (RadarAlt < 95000 and RSS) or (RadarAlt < 69000 and not (RSS)) {
            if kuniverse:timewarp:warp > 0 {set kuniverse:timewarp:warp to 0.}
        }
        rcs on.
        if FC PollUpdate().
        wait 0.05.
    }

    if RSS {
        lock throttle to max(min(-(LngError + BoosterGlideDistance - 1000) / 5000 + 0.01, 10 * 9.81 / (max(ship:availablethrust, 0.000001) / ship:mass)), 0.33).
    }
    else {
        lock throttle to max(min(-(LngError + BoosterGlideDistance - 1000) / 2500 + 0.01, 10 * 9.81 / (max(ship:availablethrust, 0.000001) / ship:mass)), 0.33).
    }
    lock SteeringVector to lookdirup(vxcl(up:vector, -ErrorVector) + (targetAp-apoapsis)*up:vector*(ErrorVector:mag/32000*Scale), -up:vector).
    lock steering to SteeringVector.

    when time:seconds > flipStartTime + 30 then {
        set config:ipu to 1500.
        set steeringManager:showfacingvectors to false.
        set steeringManager:showangularvectors to false.
    }
    when ship:groundspeed < 50 then {
        if RSS {
            lock throttle to min(0.8,max(min((-(LngError + BoosterGlideDistance - 1000) / 5000 + 0.01), (10 * 9.81 / (max(ship:availablethrust, 0.000001) / ship:mass))), 0.33)).
        }
        else {
            lock throttle to min(0.8,max(min((-(LngError + BoosterGlideDistance - 1000) / 2500 + 0.01), (10 * 9.81 / (max(ship:availablethrust, 0.000001) / ship:mass))), 0.33)).
        }
    }
    set changed to false.
    set lastCheck to GfC.
    set FailTimer to time:seconds.
}

function BoostbackBurn {
    until (ErrorVector:mag < BoosterGlideDistance + 5400 * Scale) or verticalspeed < -60 or BoostBackComplete {
        if not GfC = lastCheck {
            set changed to true.
            set lastCheck to GfC.
        }
        if GfC and changed {
            setLandingZone().
            setTargetOLM().
            set changed to false.
        }
        else if not GfC and changed or cAbort {
            set landingzone to offshoreSite.
            set changed to false.
        }
        if random() < ifIgn/200 and BoosterSingleEngines and time:seconds - FailTimer > 3 {
            set FailTimer to time:seconds.
            set failedEngNr to 1+floor(random()*12).
            if BoosterSingleEnginesRC[failedEngNr-1]:hassuffix("activate") BoosterSingleEnginesRC[failedEngNr-1]:shutdown.
        } else set FailTimer to time:seconds.
        SteeringCorrections().
        if kuniverse:timewarp:warp > 1 and LngError < -14000*Scale {set kuniverse:timewarp:warp to 1.}
        else if kuniverse:timewarp:warp > 0 and LngError > -14000*Scale {set kuniverse:timewarp:warp to 0.}
        PollUpdate().
        SetBoosterActive().
        wait 0.05.
    }

    if BoosterSingleEngines {
        set x to 1.
        for eng in BoosterSingleEnginesRC {
            if x = 1 or x = 2 or x = 3 {} else {
                if eng:hassuffix("activate") {
                    eng:shutdown.
                    set eng:gimbal:lock to true.
                }
            }
            set x to x + 1.
        }
    }
    else {
        FewerEngines().
        MidGimbMod:doaction("lock gimbal", true).
        wait 0.
        Mid2GimbMod:doaction("lock gimbal", true).
        FewerEngines().
    }
    if SinglePartBooster BoosterCore:shutdown.
    else SetVents("shutdown engine").
    set steeringManager:rolltorquefactor to 2.
    set HSRJet to false.

    if HSRJet set BoosterGlideDistance to BoosterGlideDistance * 0.93.

    until (LngError + 50 > -BoosterGlideDistance and LFBooster < LFBoosterFuelCutOff * 2) or (LngError + 50 > -BoosterGlideDistance*1.04) or verticalspeed < -280 or BoostBackComplete {
        if not GfC = lastCheck {
            set changed to true.
            set lastCheck to GfC.
        }
        if GfC and changed {
            setLandingZone().
            setTargetOLM().
            set changed to false.
        }
        else if not GfC and changed or cAbort {
            set landingzone to offshoreSite.
            set changed to false.
        }
        SteeringCorrections().
        if kuniverse:timewarp:warp > 0 {set kuniverse:timewarp:warp to 0.}
        PollUpdate().
        SetBoosterActive().
        wait 0.03.
    }
    if BoosterSingleEngines {
        set x to 1.
        until x > 3 {
            if BoosterSingleEnginesRC[x-1]:hassuffix("activate") {
                BoosterSingleEnginesRC[x-1]:shutdown.
                set BoosterSingleEnginesRC[x-1]:gimbal:lock to true.
            }
            set x to x + 1.
        }
    }
    unlock throttle.
    lock throttle to 0.
    set BoostBackComplete to true.

    PollUpdate().
}

function CatchDecision {
    if GfC and HSRJet {
        HUDTEXT("Go for catch", 8, 2, 20, green, false).
        if not KSRSS and not RSS {
            set LngCtrlPID:setpoint to LngCtrlPID:setpoint + 15.
        } else {
            set LngCtrlPID:setpoint to LngCtrlPID:setpoint + 12.
        }
    } else if GfC and not HSRJet {
        HUDTEXT("Go for catch", 8, 2, 20, green, false).
        if not KSRSS and not RSS {
            set LngCtrlPID:setpoint to LngCtrlPID:setpoint + 10.
        } else {
            set LngCtrlPID:setpoint to LngCtrlPID:setpoint + 8.
        }
    } else if not GfC and HSRJet {
        if WobblyBooster {HUDTEXT("Wobbly Booster Detected", 8, 2, 20, red, false).}
        HUDTEXT("Booster offshore divert", 8, 2, 20, yellow, false).
        set offshoreDivert to true.
    } else if not GfC and not HSRJet {
        if WobblyBooster {HUDTEXT("Wobbly Booster Detected", 8, 2, 20, red, false).}
        HUDTEXT("Booster offshore divert", 8, 2, 20, yellow, false).
        set offshoreDivert to true.
    }

    if offshoreDivert and highSplash
        lock RadarAlt to alt:radar - RadarAltOffset - MZHeight.


    if GfC {
        when not GfC then {
            if RadarAlt < 6000 {}
            else {
                set cAbort to true.
                set landingzone to offshoreSite.
                addons:tr:settarget(landingzone).
                CatchDecided(false).
                if RadarAlt > 18000 {HUDTEXT("Booster offshore divert", 10, 2, 20, red, false).}
                set ApproachUPVector to (landingzone:position - body:position):normalized.
                set ApproachVector to vxcl(up:vector, landingzone:position - ship:position):normalized.
                if (ErrorVector:mag < BoosterGlideDistance or ErrorVector:mag > 1.8*BoosterGlideDistance) and not GfC {
                    set landingzone to PointAhead().
                    addons:tr:settarget(landingzone).
                }
            }
        }
    } else {
        set landingzone to offshoreSite.
        addons:tr:settarget(landingzone).
        CatchDecided(false).
        SteeringCorrections().
        if ErrorVector:mag < BoosterGlideDistance {
            set landingzone to PointAhead().
            addons:tr:settarget(landingzone).
        }
    }

    if (abs(LngError - LngCtrlPID:setpoint) > BoosterGlideDistance) and not GfC {
        set landingzone to addons:tr:IMPACTPOS.
        if ErrorVector:mag < 2*BoosterGlideDistance {
            set landingzone to PointAhead().
            addons:tr:settarget(landingzone).
        }
        addons:tr:settarget(landingzone).
        set LandSomewhereElse to true.
    }

    wait 0.01.

    set turnTime to time:seconds.
}

function HotstageRingDrop {
    if not BoosterSingleEngines CtrGimbMod:doaction("lock gimbal", true).

    set SteeringManager:pitchtorquefactor to 1.
    set SteeringManager:yawtorquefactor to 0.1.

    set HSRJet to false.

    if HSRJet set RadarAltOffset to BoosterHeight * 0.6.
    else set RadarAltOffset to BoosterHeight.

    SetRcsLimit(60).

    if RingOn() {
        local ringTime is time:seconds + 2.
        until time:seconds > ringTime {
            SteeringCorrections().
            PollUpdate().
            wait 0.05.
        }
        if RingDrop(BoosterCore, { SetLoadDistances(choose 1750000 if RSS else 1500000). }) {
            HUDTEXT("Hot-stage ring jettison", 5, 2, 20, green, false).
            lock throttle to 0.
            rcs on.
        }
        set turnTime to time:seconds.
    }

    if HSRJet and defined HSR and not BoosterType:contains("Block3") {
        when time:seconds - turnTime > 2 then {
            FWD:getmodule("ModuleDecouple"):DOACTION("Decouple", true).
            set RenameHSR to false.
            wait 0.1.
            if not Block1HSR {
                set RenameHSR to true.
                kuniverse:forceactive(vessel("Booster Ship")).
                HUDTEXT("Switching focus back to Booster - " + Block1HSR, 16, 2, 20, yellow, false).
            }
            HUDTEXT("Rotating Booster for re-entry and landing..", 20, 2, 20, green, false).
            if not Block1HSR and RenameHSR {
                if vessel("Booster"):partsnamed(HSRpartname):length > 0 set vessel("Booster"):name to "Booster HSR".
            }
            if kuniverse:activevessel:partsnamed(HSRpartname):length = 0 set kuniverse:activevessel:name to "Booster".
            set ShortBurst to time:seconds.
            rcs on.
            when ShortBurst + 1.4 < time:seconds then rcs off.
        }
    }
    else if defined HSR {
        set LFBoosterFuelCutOff to LFBoosterFuelCutOff*1.03.
    }

    if not HSRJet set turnTime to turnTime - 10.

    when time:seconds - turnTime > 1.8 then {
        if BoosterCore:thrust > 0 {
            BoosterCore:shutdown.
        }
        else if FWD:thrust > 0 {
            SetVents("shutdown engine").
        }
        wait 0.01.
    }

    when time:seconds - turnTime > 0.5 then {

        if HSRJet rcs off.

        set SteeringManager:maxstoppingtime to 4.
        lock SteeringVector to lookDirUp(BoosterCore:position - landingzone:position, ApproachVector).
        lock steering to SteeringVector.
        set steeringManager:rollcontrolanglerange to 180.
        set steeringManager:rolltorquefactor to 8.
        set SteeringManager:rollts to 2.
        set RollFrozen to false.
        set RollNote to "".
    }
    when vAng(vxcl(vCrs(up:vector, vxcl(up:vector, BoosterCore:position - landingzone:position)),facing:forevector), BoosterCore:position - landingzone:position) < 25 then {
        if RadarAlt > 32000 {
            lock SteeringVector to lookDirUp(BoosterCore:position - landingzone:position, ApproachVector).
        }
    }

    until vang(facing:forevector, up:vector) < 50 or not HSRJet {
        SteeringCorrections().
        PollUpdate().
        SetBoosterActive().
        if time:seconds - turnTime > 5 rcs on.
        if kuniverse:timewarp:warp > 0 {set kuniverse:timewarp:warp to 0.}
        if LFBooster < LFBoosterFuelCutOff {
            BoosterCore:shutdown.
        }
        wait 0.067.
    }
}

function CoastTurn {
    HUDTEXT("Booster Coast Phase - Timewarp available", 15, 2, 20, green, false).
    set config:ipu to 1600.
    FWD:getmodule("ModuleRCSFX"):SetField("thrust limiter", 100).
    bCMNDome:getmodule("ModuleRCSFX"):SetField("thrust limiter", 100).

    set SteeringManager:yawtorquefactor to 0.1.
    set steeringManager:rollcontrolanglerange to 180.
    set steeringManager:rolltorquefactor to 4.

    set SteeringManager:maxstoppingtime to 2.4.
    if RSS
        set SteeringManager:maxstoppingtime to 4.2.

    when steeringManager:angleerror < 90 then
        set SteeringManager:yawtorquefactor to 0.3.

    until (time:seconds - turnTime > 15 and steeringManager:angleerror < 45 and abs(steeringManager:rollerror) < 10 and verticalspeed < 0) or time:seconds - turnTime > 120 {
        SteeringCorrections().
        PollUpdate().
        SetBoosterActive().
        rcs on.
        if kuniverse:timewarp:warp > 1 {set kuniverse:timewarp:warp to 1.}
        CheckFuel().
        wait 0.067.
    }
    set VentAllowed to true.
    if LFBooster > LFBoosterFuelCutOff and vdot(ship:facing:forevector, up:vector) > 0 {
        if SinglePartBooster BoosterCore:activate.
        else SetVents("activate engine").
    }
    set SteeringManager:yawtorquefactor to 0.6.
    bCH4Tank:getmodule("ModuleRCSFX"):SetField("thrust limiter", 100).
    set SteeringManager:maxstoppingtime to 2.
    if RSS
        set SteeringManager:maxstoppingtime to 3.2.

    set switchTime to time:seconds.
    until time:seconds > switchTime + 0.5 {
        SteeringCorrections().
        rcs on.
        SetBoosterActive().
        PollUpdate().
        wait 0.067.
    }

    HUDTEXT("Starship will continue its orbit insertion..", 10, 2, 20, green, false).

    until time:seconds > switchTime + 2 {
        SteeringCorrections().
        rcs on.
        SetBoosterActive().
        PollUpdate().
        wait 0.067.
    }

    SetRcsLimit(15).
}

function ReturnPrepare {
    PollUpdate().
    wait 0.05.

    if GfC and rebooted {
        setLandingZone().
        setTargetOLM().
        SteeringCorrections().
        if verticalSpeed < 0 set BoostBackComplete to true.
        if abs(LngError) > 3*BoosterGlideDistance set GfC to false.
        when not GfC then {
            if RadarAlt < 6000 {}
            else {
                set cAbort to true.
                set landingzone to offshoreSite.
                addons:tr:settarget(landingzone).
                CatchDecided(false).
                if RadarAlt > 5000 {HUDTEXT("Booster offshore divert", 10, 2, 20, red, false).}
                set ApproachUPVector to (landingzone:position - body:position):normalized.
                set ApproachVector to vxcl(up:vector, landingzone:position - ship:position):normalized.
            }
        }
    } else if not GfC and rebooted {
        setLandingZone().
        set landingzone to offshoreSite.
        addons:tr:settarget(landingzone).
        CatchDecided(false).
        if ErrorVector:mag < BoosterGlideDistance {
            set landingzone to PointAhead().
            addons:tr:settarget(landingzone).
        }
    }
    if rebooted {

        if defined HSR {
            set LFBoosterFuelCutOff to LFBoosterFuelCutOff*1.03.
        }
    }

    lock GSVec to vxcl(up:vector,velocity:surface).

    set OneTime to true.

    if not fullAuto bGUI:show().
    when ((time:seconds > flipStartTime + 45 and RSS) or (time:seconds > flipStartTime + 55 and KSRSS)) or (time:seconds > flipStartTime + 40 and not (RSS or KSRSS)) then {
        CatchDecided(GfC).
    }

    if not TargetOLM = "False" when alt:radar < 42000 * Scale then if not TargetOLM = "False" {
        set Vessel(TargetOLM):loaddistance:landed:load to 61000*Scale.
        set Vessel(TargetOLM):loaddistance:prelaunch:load to 61000*Scale.
        set Vessel(TargetOLM):loaddistance:landed:unpack to 60000*Scale.
        set Vessel(TargetOLM):loaddistance:prelaunch:unpack to 60000*Scale.
        when Vessel(TargetOLM):loaded then {
            if Vessel(TargetOLM):partsnamed("OLM.B2"):length > 0 set PadB to true.
            if PadB set TheTowerHeadingVector to TowerHeadingFrom(Vessel(TargetOLM)).
            else set TheTowerHeadingVector to vxcl(Vessel(TargetOLM):up:vector, TowerMZpart(Vessel(TargetOLM)):position - TowerBasePart(Vessel(TargetOLM)):position).
            if PadB set CatchHingeGeo to body:geopositionof(TowerMZpart(Vessel(TargetOLM)):position).
            if PadB print "Tower hdg fix: " + round(vAng(TheTowerHeadingVector, vxcl(Vessel(TargetOLM):up:vector, TowerMZpart(Vessel(TargetOLM)):position - TowerBasePart(Vessel(TargetOLM)):position)), 2) + " deg".
            if vAng(TheTowerHeadingVector, Vessel(TargetOLM):north:vector) < 52 set TowerHeading to "North".
            else if vAng(TheTowerHeadingVector, Vessel(TargetOLM):north:vector) > 128 set TowerHeading to "South".
            else if vAng(TheTowerHeadingVector, vCrs(Vessel(TargetOLM):up:vector, Vessel(TargetOLM):north:vector)) < 42 set TowerHeading to "East".
            else set TowerHeading to "West".
            set dbactive to true.
            set Vessel(TargetOLM):loaddistance:landed:unpack to 1200.
            wait 0.
            set Vessel(TargetOLM):loaddistance:landed:pack to 1250.
            wait 0.001.
            set Vessel(TargetOLM):loaddistance:prelaunch:unpack to 1200.
            wait 0.
            set Vessel(TargetOLM):loaddistance:prelaunch:pack to 1250.
            wait 0.001.
            set Vessel(TargetOLM):loaddistance:landed:load to 2200.
            wait 0.
            set Vessel(TargetOLM):loaddistance:landed:unload to 3250.
            wait 0.001.
            set Vessel(TargetOLM):loaddistance:prelaunch:load to 2200.
            wait 0.
            set Vessel(TargetOLM):loaddistance:prelaunch:unload to 3250.
            wait 0.001.
        }
    }

    when altitude < 42000 * Scale then ActivateGridFins().
}

function Coast {
    until altitude < 40000 and not (RSS or KSRSS) or altitude < 73000 and RSS or altitude < 56000 and KSRSS {
        SteeringCorrections().
        rcs on.
        PollUpdate().
        CheckFuel().

        if abs(steeringmanager:angleerror) > 10 {
            SetBoosterActive().
            SetRcsLimit(60).
        }
        else if abs(steeringmanager:angleerror) < 0.25 and KUniverse:activevessel = ship {
            if TimeStabilized = "0" {
                set TimeStabilized to time:seconds.
                SetBoosterActive().
            }
            if time:seconds - TimeStabilized > 5 and OneTime {
                SetRcsLimit(24).
                set TimeStabilized to 0.
                set OneTime to false.
            }
        }
        else {
            set TimeStabilized to 0.
        }
        if STOCK and altitude < 43000 {SetBoosterActive().}
        wait 0.05.
    }
    set steeringManager:rolltorquefactor to 1.
}

function EntryPrepare {
    set SteeringManager:yawtorquefactor to 1.
    when (RadarAlt < 69000 and RSS) or (RadarAlt < 35000 and not (RSS)) then {
        if kuniverse:timewarp:warp > 0 {set kuniverse:timewarp:warp to 1.}
    }
    if RSS
        set SteeringManager:maxstoppingtime to 2.2.

    set steeringManager:rollcontrolanglerange to 15.

    if (ErrorVector:mag < BoosterGlideDistance or ErrorVector:mag > 1.8*BoosterGlideDistance) and not GfC {
        set landingzone to PointAhead().
        addons:tr:settarget(landingzone).
    }

    SetBoosterActive().
    set SteeringManager:yawtorquefactor to 0.8.
    set steeringManager:rolltorquefactor to 0.8.

    SetRcsLimit(100).

    lock SteeringVector to lookdirup(-velocity:surface * AngleAxis(-BoosterGlideFactor*LngCtrl, lookdirup(-velocity:surface, up:vector):starvector) * AngleAxis(LatCtrl, up:vector), ApproachVector * AngleAxis(2 * LatCtrl, up:vector)).

    set steeringManager:pitchpid:kd to 0.4.
    set steeringManager:yawpid:kd to 0.4.
    lock steering to SteeringVector.

    set maxRoll to 12.
}

function EntrySteering {
    until alt:radar < 34000 and RSS or alt:radar < 26000 and KSRSS or alt:radar < 21000 {
        SteeringCorrections().
        if altitude > 33000 and RSS or altitude > 28000 and not (RSS) and abs(steeringManager:angleerror) > 1 {
            rcs on.
        }
        else {
            rcs off.
        }
        PollUpdate().
        SetBoosterActive().
        CheckFuel().
        wait 0.05.
    }
    set steeringManager:pitchpid:kd to 0.16*Scale.
    set steeringManager:yawpid:kd to 0.18*Scale.
    set maxRoll to 10.

    lock SteeringVector to lookdirup(-velocity:surface * AngleAxis(-BoosterGlideFactor*0.9*Scale*LngCtrl, lookdirup(-velocity:surface, up:vector):starvector) * AngleAxis(LatCtrl, up:vector), ApproachVector * AngleAxis(2 * LatCtrl, up:vector)).
    when alt:radar < 24000 and RSS or 18000 then lock SteeringVector to lookdirup(-velocity:surface * AngleAxis(-BoosterGlideFactor*LngCtrl, lookdirup(-velocity:surface, up:vector):starvector) * AngleAxis(LatCtrl, up:vector), ApproachVector * AngleAxis(2 * LatCtrl, up:vector)).
    when LngError > -BoosterGlideDistance*0.24 then {
        if not LandingBurnStarted lock SteeringVector to lookdirup(-velocity:surface * AngleAxis(-(0.6/(Scale^0.7))*BoosterGlideFactor*LngCtrl, lookdirup(-velocity:surface, up:vector):starvector) * AngleAxis(LatCtrl, up:vector), ApproachVector * AngleAxis(2 * LatCtrl, up:vector)).
        when LngError < -50*Scale then {
            if not LandingBurnStarted lock SteeringVector to lookdirup(-velocity:surface * AngleAxis(-(0.7/(Scale^0.5))*BoosterGlideFactor*LngCtrl, lookdirup(-velocity:surface, up:vector):starvector) * AngleAxis(LatCtrl, up:vector), ApproachVector * AngleAxis(2 * LatCtrl, up:vector)).
            when LngError > 12*Scale then {
                if not LandingBurnStarted lock SteeringVector to lookdirup(-velocity:surface * AngleAxis(-0.65*BoosterGlideFactor*LngCtrl, lookdirup(-velocity:surface, up:vector):starvector) * AngleAxis(LatCtrl, up:vector), ApproachVector * AngleAxis(2 * LatCtrl, up:vector)).
            }
        }
    }

    lock PositionError to vxcl(up:vector, BoosterCore:position - landingzone:position).

    lock steering to SteeringVector.
}

function GlidePrepare {
    when RadarAlt < 24000 then {
        set LngCtrlPID:setpoint to LngCtrlPID:setpoint - 24*Scale.
        set steeringManager:rolltorquefactor to 1.
        when RadarAlt < 8600*(Scale^0.75) then {
            set LngCtrlPID:setpoint to LngCtrlPID:setpoint + 8*Scale.
            set LngCtrlPID:setpoint to LngCtrlPID:setpoint + vAng(up:vector, ship:position-landingzone:position)*0.69.

            if not (TargetOLM = "false") {
                when Vessel(TargetOLM):distance < 2000 and Vessel(TargetOLM):loaded then {
                    local pad is Vessel(TargetOLM).
                    if not PadB or pad:partsnamed("OLM.B2"):length > 0 set TowerRotationVector to vxcl(up:vector, TowerMountPart(pad):position - TowerBasePart(pad):position).
                    if not PadB lock PositionError to vxcl(up:vector, BoosterCore:position - TowerMountPart(Vessel(TargetOLM)):position).
                    if not RSS sendMessage(pad, "MechazillaHeight," + 3*Scale + ",0.5").
                    ArmsHeight().
                }
                when Vessel(TargetOLM):distance < 1800 and Vessel(TargetOLM):loaded then {
                    set Vessel(TargetOLM):loaddistance:landed:unpack to 1500.
                    set Vessel(TargetOLM):loaddistance:prelaunch:unpack to 1500.
                    ArmsHeight().
                }
            }
        }
    }

    when RadarAlt < LandingBurnAlt * 1.25 then {
        set LngCtrlPID:setpoint to LngCtrlPID:setpoint+(LandingBurnAlt/(950*Scale))^2.
        set steeringManager:pitchpid:kd to 0.25.
        set steeringManager:yawpid:kd to 0.4.
    }

    when RadarAlt < LandingBurnAlt * 1.12 then {
        lock SteeringVector to lookdirup(-0.47 * velocity:surface * max(1,airspeed/300) + up:vector * max(1,airspeed/12), ApproachVector).
        lock steering to SteeringVector.
    }

    when RadarAlt < LandingBurnAlt * 1.8 then {
        set CorrFactor to vAng(up:vector, BoosterCore:position - landingzone:position)/30.
    }

    if GlideAlt > 0 when RadarAlt < GlideAlt and PadB and defined CatchHingeGeo and GfC and not cAbort and not LandSomewhereElse then {
        set GlideVec to GlideGuidance().
        set GlideOn to true.
        set GlideRollWas to steeringManager:rollts.
        set steeringManager:rollts to GlideRollTs.
        set steeringManager:pitchts to GlideTs.
        set steeringManager:yawts to GlideTs.
        set steeringManager:pitchpid:kd to GlideKd.
        set steeringManager:yawpid:kd to GlideKd.
        lock steering to GlideVec.
    }

    set once to false.
}

function Glide {
    until alt:radar < LandingBurnAlt {
        SteeringCorrections().
        if GlideOn set GlideVec to GlideGuidance().
        if kuniverse:timewarp:warp > 0 {
            set once to true.
        }
        if alt:radar < 6000 and once {
            set kuniverse:timewarp:warp to 0.
            set once to false.
        } else if kuniverse:timewarp:warp > 1
            set kuniverse:timewarp:warp to 1.
        if altitude > 26000 and RSS or altitude > 20000 and not (RSS) and abs(steeringManager:angleerror) > 1 {
            rcs on.
        }
        else {
            rcs off.
        }
        PollUpdate().
        SetBoosterActive().
        CheckFuel().
        if config:ipu < 1500 set config:ipu to 1500.
        wait 0.05.
    }
}

function GlideGuidance {
    local upv is up:vector.
    local hdg is vxcl(upv, TheTowerHeadingVector):normalized.
    local vel is velocity:surface.
    local vh is vxcl(upv, vel).
    local miss is vxcl(upv, CatchHingeGeo:position + (CatchRailMid*Scale + LandPathOut)*hdg - BoosterCore:position).
    local burnAlt is LandBurnFloor.
    local tGo is max(0, RadarAlt - burnAlt)/max(50, -verticalSpeed).
    local fade is 9.805/max(100, airspeed).
    local left is constant:e^(-fade*tGo).
    local zem is miss - vh*((1 - left)/fade + left*GlideBurn).
    if BoosterKind <> "Block3" {
        local ahead is BoosterZem(miss, vh, RadarAlt).
        set zem to ahead[0].
        set tGo to ahead[1].
    }
    local lean is GlideGain*zem/(tGo + GlideLead)^2/max(1, GlideLift*ship:q*constant:atmtokpa).
    if lean:mag > tan(GlideMax) set lean to lean:normalized*tan(GlideMax).
    local back is -vel:normalized.
    if GlideLast = 0 set GlideLean to vxcl(upv, back - facing:forevector).
    else {
        local stepMax is tan(GlideRate)*min(1, time:seconds - GlideLast).
        local change is lean - GlideLean.
        if change:mag > stepMax set change to change:normalized*stepMax.
        set GlideLean to vxcl(upv, GlideLean + change).
    }
    set GlideLast to time:seconds.
    return lookDirUp(back - vxcl(back, GlideLean), ApproachVector).
}

function ArmsHeight {
    if LZchange return.
    set MZHeight to vxcl(vCrs(north:vector, up:vector), vxcl(north:vector, landingzone:position - TowerMZpart(Vessel(TargetOLM)):position)):mag.
}

function LandingBurnStart {
    set config:ipu to 1500.
    if BoosterSingleEngines {
        for gimbalEng in BoosterSingleEnginesRC {
            if gimbalEng:hassuffix("activate") gimbalEng:getmodule("ModuleGimbal"):SetField("gimbal limit", 32).
        }
    }

    if not GfC {
        set LandSomewhereElse to true.
    }

    if not BoosterSingleEngines {
        until EngineMode() = "Center Three" or EngineMode() = "Raptor_3_Core" or EngineMode() = "Core" {
            FewerEngines().
            wait 0.01.
        }
    }

    set LandingBurnTime to time:seconds.
    set steeringManager:pitchpid:kp to LandSteerKp.
    set steeringManager:yawpid:kp to LandSteerKp.
    set steeringManager:pitchts to LandSteerTs.
    set steeringManager:yawts to LandSteerTs.
    if GlideOn set steeringManager:rollts to GlideRollWas.
    if not BoosterSingleEngines MidGimbMod:doaction("free gimbal", true).
    if not BoosterSingleEngines Mid2GimbMod:doaction("free gimbal", true).
    if not BoosterSingleEngines CtrGimbMod:doaction("free gimbal", true).
    if BoosterKind <> "Block3" {
        MidGimbMod:SetField("gimbal limit", 90).
        CtrGimbMod:SetField("gimbal limit", 100).
    }
    lock throttle to LandThr*max(LandThrMin,LandingThrottle()).
    if LandFinLimit > 0 SetGridFinAuthority(LandFinLimit).

    if BoosterSingleEngines {
        set x to 1.
        until x > 3 {
            if BoosterSingleEnginesRC[x-1]:hassuffix("activate") if random() < LBIgnC/100 {
                BoosterSingleEnginesRC[x-1]:activate.
                set BoosterSingleEnginesRC[x-1]:gimbal:lock to false.
                BoosterSingleEnginesRC[x-1]:getmodule("ModuleGimbal"):SetField("gimbal limit", 60).
            }
            set x to x + 1.
        }
        set startNumber to 3.
        when time:seconds - LandingBurnTime > 0.1 then {
            set x to 1.
            for eng in BoosterSingleEnginesRC {
                if (x = 4 or x = 6 or x = 8 or x = 10 or x = 12) and eng:hassuffix("activate") {
                    if random() < LBIgnM/100 eng:activate.
                    set eng:gimbal:lock to false.
                }
                if x = 12 set startNumber to 8.
                set x to x + 1.
            }
            wait 0.
            set LandingBurnStarted to true.
            when time:seconds - LandingBurnTime > 0.6 and startNumber = 8 then {
                set x to 1.
                for eng in BoosterSingleEnginesRC {
                    if (x = 5 or x = 7 or x = 9 or x = 11 or x = 13) and eng:hassuffix("activate") {
                        if random() < 0.98*LBIgnM/100 eng:activate.
                        set eng:gimbal:lock to false.
                    }
                    set x to x + 1.
                }
                when time:seconds - LandingBurnTime > 0.8 then
                    set LandingBurnEC to true.
            }
        }
    }
    else {
        when time:seconds - LandingBurnTime > 0.3 then {
            MoreEngines().
            wait 0.
            MoreEngines().
        }
        set LandingBurnStarted to true.
    }

    hudtext(throttle, 3, 2, 10, white, false).

    when velocity:surface:mag < 360 or BoosterKind <> "Block3" or ErrorVector:mag < 0.5 * BoosterHeight or LngError < 0 or RadarAlt < 1000 then {
        set LandingVector to LandingGuidance().
        lock steering to LandingVector.
        unlock SteeringVector.
        wait 0.
    }

    PollUpdate().
}

function AbortTriggers {
    HUDTEXT("Performing Landing Burn..", 3, 2, 20, green, false).

    if GfC when not Gfc then set cAbort to true.

    if not offshoreDivert when cAbort then {
        if not BoosterLanded and (RadarAlt > 5 or PositionError:mag > 10) {
            HUDTEXT("Abort! Landing somewhere else..", 10, 2, 20, red, false).
            set abortTime to time:seconds.
            set LandSomewhereElse to true.
            lock RadarAlt to alt:radar - RadarAltOffset.
            set LZchange to true.
            wait 0.
            when addons:tr:hasimpact then set landingzone to latlng(addons:tr:IMPACTPOS:lat-0.005/(Scale^5),addons:tr:impactpos:lng+0.002/(Scale^5)).
            set LZchange to false.
            wait 0.
            addons:tr:settarget(landingzone).
            lock SteeringVector to lookDirUp(2*up:vector - 0.007*ErrorVector - 0.03 * velocity:surface, facing:topvector).
            lock steering to SteeringVector.
            when time:seconds > abortTime + 4 then {
                if RSS {
                    lock SteeringVector to lookdirup(up:vector - 0.033 * velocity:surface - 0.002 * ErrorVector, facing:topvector).
                }
                else if KSRSS {
                    lock SteeringVector to lookdirup(up:vector - 0.03 * velocity:surface - 0.001 * ErrorVector, facing:topvector).
                }
                else {
                    lock SteeringVector to lookdirup(up:vector - 0.04 * velocity:surface - 0.0003 * ErrorVector, facing:topvector).
                }
                lock steering to SteeringVector.
            }
            if Vessel(TargetOLM):distance < 2000 sendMessage(Vessel(TargetOLM), "MechazillaArms,8.4,24,95,true").
        }
    }

    local outOfReach is (ErrorVector:mag > 4 * BoosterHeight and RadarAlt < 1000) or (ErrorVector:mag > 6 * BoosterHeight and RadarAlt > 1000) and not HSRJet and GfC and not cAbort.
    if BoosterKind <> "Block3" set outOfReach to GfC and not cAbort and BoosterFar(RadarAlt).
    if outOfReach {
        HUDTEXT("Mechazilla out of range..", 10, 2, 20, red, false).
        HUDTEXT("Abort! Landing somewhere else..", 10, 2, 20, red, false).
        set cAbort to true.
        lock steering to retrograde.
        when airspeed < 30 then lock steering to up.
    }

    if (abs(LngError - LngCtrlPID:setpoint) > 69 * Scale or abs(LatError) > 10) and not GfC and not cAbort {
        set LZchange to true.
        wait 0.
        set landingzone to latlng(addons:tr:IMPACTPOS:lat-0.005,addons:tr:impactpos:lng+0.002).
        set LZchange to false.
        wait 0.
        set LandSomewhereElse to true.
        if highSplash lock RadarAlt to alt:radar - RadarAltOffset - MZHeight.
        else lock RadarAlt to alt:radar - RadarAltOffset.
        addons:tr:settarget(landingzone).
    }

    if not GfC and abs(alt:radar - RadarAlt) > 5*Scale and not offshoreDivert when RadarAlt < 5*BoosterHeight then
        lock RadarAlt to alt:radar - RadarAltOffset.

    when RadarAlt < 1800 then set LngCtrlPID:setpoint to 10*Scale.
}

function ArmsTriggers {
    when RadarAlt < 2000 and not (LandSomewhereElse) then {
        set steeringManager:maxstoppingtime to choose 1.2 if BoosterKind = "Block3" else BoostTurnTime.
        if not (TargetOLM = "false") and TowerExists {
            PollUpdate().
            addons:tr:settarget(landingzone).
            if GfC when Vessel(TargetOLM):distance < 2200 and Vessel(TargetOLM):loaded then {
                PollUpdate().
                if Vessel(TargetOLM):partsnamed("OLM.B2"):length > 0 set PadB to true.
                set MZHeight to vxcl(vCrs(north:vector, up:vector), vxcl(north:vector, landingzone:position - ArmsPos())):mag.
                if PadB set TowerHeadingVector to TowerHeadingFrom(Vessel(TargetOLM)).
                else set TowerHeadingVector to vxcl(Vessel(TargetOLM):up:vector, ArmsPos() - TowerBasePart(Vessel(TargetOLM)):position).
                set PinDrop to 2.8.
                if RSS set PinDrop to 1.5.
                else if RSS set PinDrop to 2.1.
                lock RadarAlt to vdot(up:vector, GridFins[0]:position - ArmsPos()) - LiftingPointToGridFinDist - PinDrop.
                sendMessage(Vessel(TargetOLM), ("RetractSQD")).

                when Vessel(TargetOLM):distance < 1000 then {sendMessage(Vessel(TargetOLM), ("RetractSQD")).}

                when vxcl(up:vector, landingzone:position - BoosterCore:position):mag < BoosterHeight*5 and RadarAlt < 16 * BoosterHeight then {
                    if PadB set ArmNeutral to 0.
                    if RSS {
                        sendMessage(Vessel(TargetOLM), ("MechazillaArms," + ArmNeutral + ",16," + ArmOpenAngle + ",true")).
                    } else {
                        sendMessage(Vessel(TargetOLM), ("MechazillaArms," + ArmNeutral + ",12,75,true")).
                    }
                    sendMessage(Vessel(TargetOLM), "MechazillaStabilizers,0").
                    set ArmNeutralTime to time:seconds.
                    when time:seconds > ArmNeutralTime + 1.5 then sendMessage(Vessel(TargetOLM), ("MechazillaArms," + ArmNeutral + ",12," + ArmOpenAngle + ",true")).
                    sendMessage(Vessel(TargetOLM), ("RetractSQD")).
                    when RadarAlt < 3.4 * BoosterHeight then {
                        sendMessage(Vessel(TargetOLM), "LandingDeluge").
                        CatchDecided(false).
                        set steeringManager:rollcontrolanglerange to 32.
                        set steeringManager:rolltorquefactor to 1.6.
                        when RadarAlt < 1.2 * BoosterHeight then {
                            set steeringManager:rolltorquefactor to 2.2.
                            when RadarAlt < 0.5*BoosterHeight then {
                                for fin in Gridfins fin:getmodule("ModuleControlSurface"):SetField("authority limiter", 0).
                                if GridfinLength = 4 {
                                    for fin in Gridfins fin:getmodule("ModuleControlSurface"):SetField("deploy angle", 10).
                                    Gridfins[1]:getmodule("ModuleControlSurface"):SetField("deploy direction", false). Gridfins[3]:getmodule("ModuleControlSurface"):SetField("deploy direction", false).
                                    Gridfins[0]:getmodule("ModuleControlSurface"):SetField("deploy direction", true). Gridfins[2]:getmodule("ModuleControlSurface"):SetField("deploy direction", true).
                                    for fin in Gridfins fin:getmodule("ModuleControlSurface"):SetField("deploy", true).
                                }
                            }
                        }
                    }
                    when RadarAlt < ArmAimAlt*Scale and abs(CatchSideMiss()) < ArmAimMaxOffset*Scale then {
                        set BoosterRot to GetBoosterRotation(0).
                        set ArmAngle to ArmEntryAngle.
                        sendMessage(Vessel(TargetOLM), ("MechazillaArms," + round(BoosterRot, 1) + ",12," + ArmAngle + ",true")).
                        when RadarAlt < ArmPreAlt*Scale and (abs(CatchSideMiss()) < ArmPreMaxOffset*Scale or RadarAlt < ArmForceAlt*Scale) then {
                            local newRot is GetBoosterRotation(ArmAimGain).
                            if abs(newRot - BoosterRot) > ArmRotDeadband set BoosterRot to newRot.
                            set ArmAngle to ArmPreAngle.
                            sendMessage(Vessel(TargetOLM), ("MechazillaArms," + round(BoosterRot, 1) + ",12," + ArmAngle + ",true")).
                            when RadarAlt < ArmGripAlt*Scale and (abs(CatchSideMiss()) < ArmGripMaxOffset*Scale or RadarAlt < ArmForceAlt*Scale) and abs(CatchSideMiss()) < ArmCloseMaxOffset then {
                                set ArmsCloseSent to true.
                                set ArmAngle to ArmGripAngle.
                                sendMessage(Vessel(TargetOLM), ("MechazillaArms," + round(BoosterRot, 1) + "," + ArmGripSpeed + "," + ArmGripAngle + ",true")).
                                sendMessage(Vessel(TargetOLM), ("CloseArms")).
                            }
                        }
                    }
                }
            }
        }
    }
}

function EngineShutdownTrigger {
    when (airspeed < MidShutdownSpeed + 4*Scale or BoosterKind <> "Block3" and -verticalSpeed < MidShutdownSpeed + 4*Scale) and (not RSS or time:seconds > LandingBurnTime + 0.6) then {
        set MiddleEnginesShutdown to true.
        set MidShutSpeed to airspeed.
        set LandThr to LandThrLast.
        if BoosterKind <> "Block3" BoosterSteerLow().
        set ShutdownTime to time:seconds.

        if ErrorVector:mag > LandReach * BoosterHeight and GfC and not cAbort {
            HUDTEXT("Mechazilla out of range..", 10, 2, 20, red, false).
            HUDTEXT("Abort! Landing somewhere else..", 10, 2, 20, red, false).
            set cAbort to true.
            lock steering to retrograde.
            when airspeed < 30 then lock steering to lookDirUp(up:vector - GSVec*0.1,facing:topvector).
        }

        if BoosterSingleEngines {
            set NrMisEng to 0.
            if CounterEngine {
                if BoosterSingleEnginesRC[0]:hassuffix("activate") if BoosterSingleEnginesRC[0]:thrust < 60*Scale {
                    if BoosterSingleEnginesRC[3]:hassuffix("activate") {
                        if BoosterSingleEnginesRC[3]:thrust < 60*Scale NrCounterEngine:add(5).
                        else NrCounterEngine:add(4).
                    }
                    else NrCounterEngine:add(4).
                    set NrMisEng to NrMisEng+1.
                    BoosterSingleEnginesRC[NrCounterEngine[NrMisEng-1]-1]:getmodule("ModuleGimbal"):SetField("gimbal limit", 69).
                }
                if BoosterSingleEnginesRC[1]:hassuffix("activate") if BoosterSingleEnginesRC[1]:thrust < 60*Scale {
                    if BoosterSingleEnginesRC[6]:hassuffix("activate") {
                        if BoosterSingleEnginesRC[6]:thrust < 60*Scale NrCounterEngine:add(8).
                        else NrCounterEngine:add(7).
                    }
                    else NrCounterEngine:add(7).
                    set NrMisEng to NrMisEng+1.
                    BoosterSingleEnginesRC[NrCounterEngine[NrMisEng-1]-1]:getmodule("ModuleGimbal"):SetField("gimbal limit", 69).
                }
                if BoosterSingleEnginesRC[2]:hassuffix("activate") if BoosterSingleEnginesRC[2]:thrust < 60*Scale {
                    if BoosterSingleEnginesRC[10]:hassuffix("activate") {
                        if BoosterSingleEnginesRC[10]:thrust < 60*Scale NrCounterEngine:add(10).
                        else NrCounterEngine:add(11).
                    }
                    else NrCounterEngine:add(11).
                    set NrMisEng to NrMisEng+1.
                    BoosterSingleEnginesRC[NrCounterEngine[NrMisEng-1]-1]:getmodule("ModuleGimbal"):SetField("gimbal limit", 69).
                }
                when airspeed < 6 then {
                    BoosterSingleEnginesRC[NrCounterEngine[0]-1]:shutdown.
                    set BoosterSingleEnginesRC[NrCounterEngine[0]-1]:gimbal:lock to true.
                }
                set MidShutSpeed to MidShutSpeed - 8.
            }
            wait 0.
            when airspeed < MidShutSpeed then {
                if BoosterSingleEnginesRC[4]:hassuffix("activate") and not NrCounterEngine:contains(5) BoosterSingleEnginesRC[4]:shutdown. wait 0.
                if BoosterSingleEnginesRC[9]:hassuffix("activate") and not NrCounterEngine:contains(10) BoosterSingleEnginesRC[9]:shutdown. wait 0.
                if BoosterSingleEnginesRC[11]:hassuffix("activate") and not NrCounterEngine:contains(12) BoosterSingleEnginesRC[11]:shutdown. wait 0.
                if BoosterSingleEnginesRC[6]:hassuffix("activate") and not NrCounterEngine:contains(7) BoosterSingleEnginesRC[6]:shutdown.
                BoosterSingleEnginesRC[5]:getmodule("ModuleGimbal"):SetField("gimbal limit", 78).
                BoosterSingleEnginesRC[10]:getmodule("ModuleGimbal"):SetField("gimbal limit", 78).
                set x to 1.
                for eng in BoosterSingleEnginesRC {
                    if x = 1 or x = 2 or x = 3 or x = 4 or x = 6 or x = 8 or x = 10 or x = 11 or x = 12 or (NrCounterEngine:contains(x) and CounterEngine) {}
                    else if eng:hassuffix("activate") and not NrCounterEngine:contains(x) {
                        set eng:gimbal:lock to true.
                    }
                    set x to x + 1.
                }
                set x to 1.
                when time:seconds > ShutdownTime + 0.08 then {
                    if BoosterSingleEnginesRC[3]:hassuffix("activate") and not NrCounterEngine:contains(4) BoosterSingleEnginesRC[3]:shutdown. wait 0.
                    if BoosterSingleEnginesRC[8]:hassuffix("activate") and not NrCounterEngine:contains(9) BoosterSingleEnginesRC[8]:shutdown. wait 0.
                    if BoosterSingleEnginesRC[12]:hassuffix("activate") and not NrCounterEngine:contains(13) BoosterSingleEnginesRC[12]:shutdown. wait 0.
                    if BoosterSingleEnginesRC[7]:hassuffix("activate") and not NrCounterEngine:contains(8) BoosterSingleEnginesRC[7]:shutdown.
                    for eng in BoosterSingleEnginesRC {
                        if x = 1 or x = 2 or x = 3 or x = 5 or x = 6 or x = 7 or x = 9 or x = 11 or x = 13 or (NrCounterEngine:contains(x) and CounterEngine) {}
                        else if eng:hassuffix("activate") and not NrCounterEngine:contains(x) {
                            set eng:gimbal:lock to true.
                        }
                        set x to x + 1.
                    }
                }
            }
        }
        else {
            FewerEngines().
            MidGimbMod:doaction("lock gimbal", true).
        }
        when airspeed < 10 then set EC to false.
    }
}

function LandingBurn {
    if landingzone:hassuffix("distance") {}
    else {
        HUDTEXT("Landingzone Problem", 10, 2, 20, red, false).
        set landingzone to ship:geoposition.
    }

    until (verticalspeed > CatchVS - 0.5 and RadarAlt < 5) or (verticalspeed > -0.2 and RadarAlt < 100*Scale) {
        SteeringCorrections().
        if GfC and not offshoreDivert and not LZchange {if landingzone:distance < 1500 and Vessel(TargetOLM):loaded {
                set RollVector to vxcl(up:vector, ArmsPos() - BoosterCore:position).
            } else set RollVector to -TowerRotationVector. }
        set LandingVector to LandingGuidance().
        if kuniverse:timewarp:warp > 0 {set kuniverse:timewarp:warp to 0.}
        PollUpdate().
        SetBoosterActive().

        if random() < ifIgn/100 and BoosterSingleEngines and not TFinstalled {
            set failedEngNr to 1+floor(random()*12).
            if BoosterSingleEnginesRC[failedEngNr-1]:hassuffix("activate") BoosterSingleEnginesRC[failedEngNr-1]:shutdown.
            if MiddleEnginesShutdown and RadarAlt > 8*Scale and airspeed > 8
                if failedEngNr = 1 {
                if BoosterSingleEnginesRC[3]:hassuffix("activate") {
                    BoosterSingleEnginesRC[3]:activate.
                    set BoosterSingleEnginesRC[3]:gimbal:lock to false.
                }
            }
            else if failedEngNr = 2 {
                if BoosterSingleEnginesRC[6]:hassuffix("activate") {
                    BoosterSingleEnginesRC[6]:activate.
                    set BoosterSingleEnginesRC[6]:gimbal:lock to false.
                }
            }
            else if failedEngNr = 3 {
                if BoosterSingleEnginesRC[10]:hassuffix("activate") {
                    BoosterSingleEnginesRC[10]:activate.
                    set BoosterSingleEnginesRC[10]:gimbal:lock to false.
                }
            }
        }

        if config:ipu < 1500 set config:ipu to 1500.
        wait 0.05.
    }
    when PositionError:mag > 0.5*BoosterHeight or RadarAlt < -1.3*Scale then set cAbort to true.

    until ((ship:status = "LANDED" or ship:status = "SPLASHED") and verticalspeed > -0.1) or (RadarAlt < -1) or (verticalSpeed > -0.3 and RadarAlt < 1) or (ArmsCloseSent and verticalSpeed > -0.5 and RadarAlt < 3*Scale) {
        clearScreen.
        print "slowly lowering down booster..".
        if GfC and not offshoreDivert {
            set RollVector to vxcl(up:vector, ArmsPos() - BoosterCore:position).
        }
        set LandingVector to LandingGuidance().
        if kuniverse:timewarp:warp > 0 {set kuniverse:timewarp:warp to 0.}
        if not rcs rcs on.
        SteeringCorrections().
        SetBoosterActive().
        if config:ipu < 1500 set config:ipu to 1500.
        LogBoosterFlightData().
        wait 0.05.
    }
}

function CatchHold {
    if TouchdownTime = 0 set TouchdownTime to time:seconds.

    lock steering to lookDirUp(up:vector, RollVector).
    set throttleTime to time:seconds.
    set startThrottle to max(minThrottle,throttle).
    clearScreen.
    print ship:control:pilotmainthrottle.
    set CatchHoldEnd to 0.
    if ArmsCloseSent {
        if not BoosterSingleEngines {
            local cm is EngineMode().
            if not (cm = "Center Three" or cm = "Raptor_3_Core" or cm = "Core") {
                FewerEngines().
                Mid2GimbMod:doaction("lock gimbal", true).
            }
        }
        lock throttle to CatchHoldThrottle().
    }
    else if not RSS lock throttle to max(startThrottle - (time:seconds-throttleTime)/4,0.4).
    else {
        set startThrottle to throttle.
        lock throttle to max(startThrottle - (time:seconds-throttleTime)/20,0.2*LandThr).
    }
    wait 0.
    when not ArmsCloseSent and vAng(up:vector,facing:forevector) < 0.5 and angularVel:mag < 0.01 and (time:seconds-throttleTime) > 2 and verticalSpeed > -0.4 then  {
        if not RSS lock throttle to 0.4 - (time:seconds-throttleTime)/4.
        else lock throttle to max(0, 0.2*LandThr - (time:seconds-throttleTime)/20).
    }
    until (ArmsCloseSent and CatchHoldEnd > 0 and time:seconds > CatchHoldEnd + 1.2) or (not ArmsCloseSent and ship:control:pilotmainthrottle < 0.2 and vAng(up:vector,facing:forevector) < 0.6 and angularVel:mag < 0.01 and verticalSpeed > -0.5) or vAng(up:vector, facing:forevector) > 42 or (not ArmsCloseSent and angularVel:mag < 0.02 and ship:control:pilotmainthrottle < 0.04 and verticalSpeed > -0.5) or (time:seconds - throttleTime > 8 and verticalSpeed > -0.5) {
        clearScreen.
        print ship:control:pilotmainthrottle.
        print angularVel:mag.
        print "settle: " + round(time:seconds - throttleTime, 1) + " s / 8".
        LogBoosterFlightData().
        if (verticalspeed > 0.5 and not ArmsCloseSent) or verticalspeed > 2 {
            lock throttle to 0.
            set ship:control:pilotmainthrottle to 0.
            break.
        }
        wait 0.1.
    }
    wait 0.3.

    if GfC {
        set ship:control:translation to v(0, 0, 0).
        lock throttle to 0.
        set ship:control:pilotmainthrottle to 0.
        if RSS and ArmsCloseSent CatchRollHold(20).
        else {
            unlock steering.
            rcs off.
        }
        clearscreen.
        print "Booster Landed!".
        set BoosterLanded to true.
        wait 0.01.
        if BoosterEngines[0]:hasphysics and not BoosterSingleEngines {BoosterEngines[0]:shutdown.}
        else for eng in BoosterSingleEnginesRC if eng:hassuffix("activate") eng:shutdown.
        wait 0.5.
        sendMessage(Vessel(TargetOLM), "RetractMechazillaRails").
    } else if not GfC {
        lock throttle to 0.
        rcs on.
        set ship:control:pilotmainthrottle to 0.
        if not cAbort set ship:control:pitch to 1.
        wait 5.
        set ship:control:translation to v(0, 0, 0).
        unlock steering.
        rcs off.
        clearscreen.
        print "Booster Landed!".
        set BoosterLanded to true.
        wait 0.01.
        set ship:control:pitch to 0.
        if BoosterEngines[0]:hasphysics and not BoosterSingleEngines {BoosterEngines[0]:shutdown.}
        else for eng in BoosterSingleEnginesRC if eng:hassuffix("activate") eng:shutdown.
    }
    set config:ipu to 1000.
    bGUI:hide().

    set LandingTime to time:seconds.
}

function AfterCatch {
    SetLoadDistances("default").
    unlock PositionError.

    DeactivateGridFins().
    if not BoosterSingleEngines FewerEngines().
    if not BoosterSingleEngines CtrGimbMod:doaction("lock gimbal", true).
    CheckFuel().

    when time:seconds > LandingTime + 3 then {
        if SinglePartBooster BoosterCore:activate.
        else SetVents("activate engine").
    }

    if not (LandSomewhereElse) {
        if not (TargetOLM = "false") {
            if RSS {
                HUDTEXT("Booster Landing Confirmed!", 10, 2, 20, green, false).
            }
            else {
                HUDTEXT("Booster Landing Confirmed! Stand by for Mechazilla operation..", 30, 2, 20, green, false).
            }
            print "Tower Operation in Progress..".
            sendMessage(Vessel(TargetOLM), "RetractMechazillaRails").

            when time:seconds > LandingTime + 4 then {
                if BoosterSingleEngines {
                    for eng in BoosterSingleEnginesRC {
                        eng:shutdown.
                        set eng:gimbal:lock to true.
                        eng:getmodule("ModuleGimbal"):SetField("gimbal limit", 50).
                    }
                }

                lock RadarAlt to alt:radar - RadarAltOffset * 0.6.

                for fin in Gridfins fin:getmodule("ModuleControlSurface"):SetField("authority limiter", 15).
                for fin in Gridfins fin:getmodule("ModuleControlSurface"):SetField("deploy angle", 0).
                if GridfinLength = 4 {
                    Gridfins[1]:getmodule("ModuleControlSurface"):SetField("deploy direction", false). Gridfins[3]:getmodule("ModuleControlSurface"):SetField("deploy direction", false).
                    Gridfins[0]:getmodule("ModuleControlSurface"):SetField("deploy direction", true). Gridfins[2]:getmodule("ModuleControlSurface"):SetField("deploy direction", true).
                }
                for fin in Gridfins fin:getmodule("ModuleControlSurface"):SetField("deploy", false).
            }

        }
        else {
            print "Booster has been secured".
            HUDTEXT("Booster may now be recovered!", 10, 2, 20, green, false).
        }
    }
    else {
        print "Booster has touched down somewhere".
        HUDTEXT("Booster may now be recovered!", 10, 2, 20, green, false).
    }

    unlock throttle.
    until time:seconds - LandingTime > 6 and LFBooster < 5 {
        CheckFuel().
        clearScreen.
        print "LF onboard: " + round(LFBooster).
        wait 0.3.
    }

    BoosterCore:shutdown.
    if RSS and ArmsCloseSent {
        unlock steering.
        rcs off.
    }

    HUDTEXT("Booster may now be recovered!", 10, 2, 20, green, false).
    clearscreen.
    print "Booster may now be recovered!".
    set Idle to true.
}

function LandingGuidance {
    local upv is up:vector.
    local hdg is vxcl(upv, TheTowerHeadingVector):normalized.
    set CatchPos to landingzone:position + MZHeight*upv
        - CatchOffsetAlong*(Scale^0.6)*hdg
        + CatchOffsetSide*(Scale^0.6)*vCrs(upv, hdg):normalized.
    if PadB and defined CatchHingeGeo
        set CatchPos to CatchPos - vxcl(upv, CatchPos - CatchHingeGeo:position - CatchRailMid*Scale*hdg).

    set TargetError to vxcl(upv, CatchPos - BoosterCore:position).
    local vh is vxcl(upv, velocity:surface).
    local accDt is time:seconds - LandAccLast.
    if accDt > 0.04 {
        if accDt > 0.6 set LandAcc to v(0,0,0).
        else set LandAcc to LandAcc + min(1, accDt/LandAccTau)*((vh - LandAccVel)/accDt - LandAcc).
        set LandAccVel to vh.
        set LandAccLast to time:seconds.
    }

    local aThr is max(15, throttle * ship:availablethrust / ship:mass).
    local aAero is min(0.6*aThr, LandLiftCoeff * ship:q * constant:atmtokpa).
    local retroH is vxcl(upv, -velocity:surface:normalized).
    local noseH is vxcl(upv, facing:forevector).
    local accNow is throttle * ship:availablethrust / ship:mass * noseH - aAero*(noseH - retroH).
    local sideDir is vCrs(upv, hdg):normalized.
    local vDown is abs(verticalSpeed).
    local slideTime is min(LandSlideTime, 2*min(RadarAlt, LandSlowAlt*Scale)/(min(vDown, LandSlowSpeed) + TouchdownSpeed)
        + 2*max(0, min(RadarAlt, LandMidAlt*Scale) - LandSlowAlt*Scale)/(min(vDown, LandMidSpeed) + LandSlowSpeed)
        + 2*max(0, RadarAlt - LandMidAlt*Scale)/(vDown + LandMidSpeed)).
    local flareT is min(slideTime, LandFlareTime).
    local flareK is 4*LandSlideAcc/LandFlareTime^2.
    if slideTime > LandFlareTime + 1 {
        local flareRef is flareK*(LandFlareTime^4/12 + LandFlareTime^3/6*(slideTime - LandFlareTime)).
        set LandFlareGain to max(0.3, min(LandFlareMax, -vDot(TargetError, hdg)/flareRef)).
    }
    set flareK to flareK*LandFlareGain.
    local slideAcc is flareK*flareT*(LandFlareTime - flareT).
    local slideSpd is flareK*(LandFlareTime*flareT^2/2 - flareT^3/3).
    local slideVel is -slideSpd*hdg.
    local slideError is TargetError + (flareK*(LandFlareTime*flareT^3/6 - flareT^4/12) + slideSpd*(slideTime - flareT))*hdg.
    local errAhead is slideError - (vh - slideVel)*LandLead.
    local velAhead is vh - slideVel + (accNow - slideAcc*hdg)*LandLead.
    local vMag is min(errAhead:mag/LandPosTime, sqrt(2*LandLatDecel*errAhead:mag)).
    local aCmd is (errAhead:normalized*vMag - velAhead)/LandVelTime.
    local dtSide is min(0.2, max(0, time:seconds - LandSideLast)).
    set LandSideLast to time:seconds.
    if RadarAlt < LandSideAlt*Scale and abs(vDot(TargetError, sideDir)) < LandSideZone*Scale set LandSideInt to max(-LandSideMax, min(LandSideMax, LandSideInt + LandSideKi*vDot(TargetError, sideDir)*dtSide)).
    local flareF is max(0, min(slideTime - LandFlareLead, LandFlareTime)).
    set aCmd to aCmd + flareK*flareF*(LandFlareTime - flareF)*hdg + LandSideInt*sideDir.
    local tiltVec is (aCmd - aAero*retroH) / (aThr - aAero).
    if MiddleEnginesShutdown and airspeed < LandSmoothSpeed {
        local tGo is max(LandGoMin, slideTime - LandGoLead).
        local jerkVec is LandGainPos/tGo^3*TargetError - LandGainVel/tGo^2*vh - LandGainAcc/tGo*LandAcc.
        if LandDriftAhead > 0 {
            local upAcc is throttle * ship:availablethrust / ship:mass * vDot(facing:forevector, upv) - 9.805.
            set jerkVec to jerkVec + LandDriftAhead * max(0, min(8, upAcc)) * hdg + LandDriftSide * max(0, min(8, upAcc)) * sideDir.
        }
        if jerkVec:mag > LandJerkMax set jerkVec to jerkVec:normalized*LandJerkMax.
        local qKpa is ship:q * constant:atmtokpa.
        local tiltEff is max(0.4*aThr, aThr - LandLiftLoss*qKpa/(1 + qKpa/4)).
        set tiltVec to noseH/max(0.5, vDot(facing:forevector, upv)) + jerkVec*LandJerkLead/tiltEff.
    }
    local tiltMax is tan(min(LandTiltMax, LandTiltMin + LandTiltSlope*max(0, RadarAlt))).
    if LandPathOut > 0 {
        if BoosterKind = "Block3" set tiltVec to SideApproachTilt(slideTime, aThr, hdg).
        else set tiltVec to BoosterTilt(aThr, hdg, RadarAlt).
        set tiltMax to tan(LandPathTilt).
        local flatTilt is FinalTilt(slideTime, aThr, hdg).
        if RadarAlt < LandFlatAlt {
            set tiltVec to flatTilt.
            set tiltMax to tan(LandFlatTilt).
        }
    }
    else if LandingPhase() = 4 {
        local tiltSide is max(-tan(LandTiltCatch), min(tan(LandTiltCatch), vDot(tiltVec, sideDir))).
        local tiltAlong is tan(LandTiltCatch + LandTiltEnd*max(0, RadarAlt)/Scale).
        set tiltVec to max(-tiltAlong, min(tiltAlong, vDot(tiltVec, hdg)))*hdg + tiltSide*sideDir.
    }
    if tiltVec:mag > tiltMax set tiltVec to tiltVec:normalized * tiltMax.

    if PadB and defined CatchHingeGeo {
        local rollWant is vxcl(upv, CatchHingeGeo:position - BoosterCore:position) - 40*Scale*hdg.
        if LandRollRate > 0 {
            local rollDt is time:seconds - LandRollLast.
            set LandRollLast to time:seconds.
            if rollDt > 0.6 set LandRollDir to vxcl(upv, facing:topvector):normalized.
            else {
                local rollGap is vAng(LandRollDir, rollWant).
                local rollStep is min(rollGap, LandRollRate*rollDt).
                if vDot(vCrs(LandRollDir, rollWant), upv) < 0 set rollStep to -rollStep.
                set LandRollDir to vxcl(upv, angleAxis(rollStep, upv) * LandRollDir):normalized.
            }
            set rollWant to LandRollDir.
        }
        return lookDirUp(upv + tiltVec, rollWant).
    }
    return lookDirUp(upv + tiltVec, RollVector).
}

function SideApproachTilt {
    parameter tEnd, aThr, hdg.
    local upv is up:vector.
    local vh is vxcl(upv, velocity:surface).
    local upNose is vDot(facing:forevector, upv).
    local jerkCmd is vxcl(hdg, LandPathKp*TargetError - LandPathKv*vh - LandPathKa*LandAcc).
    local along is vDot(TargetError, hdg).
    local alongCmd is LandPathKp*(along + LandPathOut) - LandPathKv*vDot(vh, hdg) - LandPathKa*vDot(LandAcc, hdg).
    if tEnd < LandPathGo {
        local tGo is max(LandPathGoMin, tEnd - LandPathGoLead).
        local upAcc is throttle * ship:availablethrust / ship:mass * upNose - 9.805.
        set alongCmd to LandGainPos/tGo^3*along - LandGainVel/tGo^2*vDot(vh, hdg) - LandGainAcc/tGo*vDot(LandAcc, hdg)
            + LandDriftAhead*max(0, min(8, upAcc)).
    }
    set jerkCmd to jerkCmd + alongCmd*hdg.
    if jerkCmd:mag > LandJerkMax set jerkCmd to jerkCmd:normalized*LandJerkMax.
    local qKpa is ship:q * constant:atmtokpa.
    local tiltEff is max(0.4*aThr, aThr - LandLiftLoss*qKpa/(1 + qKpa/4)).
    return vxcl(upv, facing:forevector)/max(0.5, upNose) + jerkCmd*LandJerkLead/tiltEff.
}

function FinalTilt {
    parameter tEnd, aThr, hdg.
    local upv is up:vector.
    local upNose is max(0.5, vDot(facing:forevector, upv)).
    local nose is vxcl(upv, facing:forevector)/upNose.
    local dt is time:seconds - LandNoseLast.
    if dt > 0.04 {
        if dt > 0.6 set LandNoseRate to v(0,0,0).
        else set LandNoseRate to LandNoseRate + min(1, dt/0.15)*((nose - LandNoseWas)/dt - LandNoseRate).
        set LandNoseWas to nose.
        set LandNoseLast to time:seconds.
    }
    local arm is LandFlatArm*Scale.
    local coreArm is vDot(ship:position - BoosterCore:position, facing:forevector).
    local miss is TargetError - (arm + coreArm)*nose.
    local spd is vxcl(upv, velocity:surface) + arm*LandNoseRate.
    local acc is aThr*nose.
    local w is LandFlatRate.
    local jerkCmd is w^3*miss - 3*w^2*spd - 3*w*LandFlatDamp*acc.
    if LandFlatGoMin > 0 {
        local tGo is max(LandFlatGoMin, tEnd).
        local jerkAlong is 60/tGo^3*vDot(miss, hdg) - 36/tGo^2*vDot(spd, hdg) - 9/tGo*vDot(acc, hdg).
        set jerkCmd to vxcl(hdg, jerkCmd) + jerkAlong*hdg.
    }
    if jerkCmd:mag > LandJerkMax set jerkCmd to jerkCmd:normalized*LandJerkMax.
    return nose + jerkCmd*LandFlatLead/aThr.
}

function LandingThrottle {
    set minThrottle to LandThrMin.
    set thro to max(LandThrMin, landingRatio).
    if verticalSpeed > -5 and (RadarAlt < LandSoftAlt*Scale or downToThree) set thro to minThrottle * min(min(3,landingRatio/0.33),verticalSpeed/(CatchVS*1.5)).
    if RSS and verticalSpeed > -5 and RadarAlt < LandSoftAlt*Scale set thro to landingRatio * verticalSpeed/(CatchVS*1.5).
    if verticalSpeed > CatchVS*1.5 set thro to minThrottle.
    if thro < 0.24 set thro to 0.24.
    if thro > LandThrTop {
        return LandThrTop.
    } else {
        return thro.
    }
}

function LandingPhase {
    if not MiddleEnginesShutdown return 1.
    if RadarAlt > ArmPreAlt*Scale return 2.
    if RadarAlt > ArmGripAlt*Scale return 3.
    return 4.
}

function CatchSideMiss {
    local railPoint is BoosterCore:position + max(-CatchBaseArm, CatchPinArm - RadarAlt/Scale)*Scale*facing:forevector.
    if PadB return vdot(railPoint - ArmsPos(), vCrs(up:vector, TheTowerHeadingVector:normalized):normalized).
    return vdot(BoosterCore:position - CatchPos, vCrs(up:vector, TheTowerHeadingVector:normalized):normalized).
}

function GetBoosterRotation {
    parameter gain.
    if TargetOLM = "false" or not GfC or LandSomewhereElse or cAbort return 0.
    local pivot is ArmsPos().
    local tgtRel is vxcl(up:vector, CatchPos - pivot).
    if PadB set tgtRel to CatchRailMid*Scale*vxcl(up:vector, TowerHeadingVector):normalized.
    local boostRel is vxcl(up:vector, BoosterCore:position + 0.5*GSVec - pivot).
    local aim is tgtRel + gain*(boostRel - tgtRel).
    set varFinal to vang(aim, TowerHeadingVector).
    if vAng(vCrs(TowerHeadingVector,up:vector), aim) < 90 set varFinal to -varFinal.
    return min(max(varFinal, -ArmAimLimit), ArmAimLimit).
}

function CatchHoldThrottle {
    local t is time:seconds - throttleTime.
    if CatchHoldEnd = 0 and (t > CatchHoldTime or (t > 1.5 and angularVel:mag < 0.01)) set CatchHoldEnd to time:seconds.
    local thr is min(1, CatchHoldTWR * ship:mass * constant:g0 / max(ship:availablethrust, 1)).
    if CatchHoldEnd > 0 set thr to thr * max(0, 1 - (time:seconds - CatchHoldEnd)).
    return thr.
}

function CatchRollHold {
    parameter tMax.
    local tStart is time:seconds.
    local tCalm is tStart.
    set steeringManager:rollcontrolanglerange to 180.
    set steeringManager:rolltorquefactor to 1.
    lock steering to lookDirUp(facing:forevector, RollVector).
    rcs on.
    until time:seconds > tStart + tMax or time:seconds > tCalm + 2 {
        if abs(steeringManager:rollerror) > 2 or angularVel:mag > 0.02 { set tCalm to time:seconds. }
        LogBoosterFlightData().
        wait 0.1.
    }
}

FUNCTION SteeringCorrections {
    if BoostBackComplete { set MaxRollFix to 150. set RollFixReturn to 135. }
    else { set MaxRollFix to 20. set RollFixReturn to 12. }
    if abs(SteeringManager:rollerror) > MaxRollFix and not RollFrozen {
        set RollFrozen to true.
        set RollNote to "  [roll frozen]".
        set RollRangeSaved to SteeringManager:ROLLCONTROLANGLERANGE.
        set SteeringManager:ROLLCONTROLANGLERANGE to 0.
    }
    else if abs(SteeringManager:rollerror) < RollFixReturn and RollFrozen {
        set RollFrozen to false.
        set RollNote to "".
        set SteeringManager:ROLLCONTROLANGLERANGE to RollRangeSaved.
    }
    if KUniverse:activevessel = ship {
        set addons:tr:descentmodes to list(true, true, true, true).
        set addons:tr:descentgrades to list(true, true, true, true).
        set addons:tr:descentangles to list(180, 180, 180, 180).
        if not addons:tr:hastarget {
            ADDONS:TR:SETTARGET(landingzone).
        }
        if altitude > LandingBurnAlt * 2 and KUniverse:activevessel = vessel(ship:name) and not cAbort {
            set ApproachVector to vxcl(up:vector, landingzone:position - ship:position):normalized.
        }
        else if altitude > LandingBurnAlt * 2 and KUniverse:activevessel = vessel(ship:name) and cAbort {
            set ApproachVector to vxcl(up:vector, landingzone:position + ship:position):normalized.
        }
        if addons:tr:hasimpact {
            set ErrorVector to ADDONS:TR:IMPACTPOS:POSITION - landingzone:POSITION.
            if BoostBackComplete and PadB and defined CatchHingeGeo and not LandingBurnStarted {
                local aimOut is vxcl(up:vector, TheTowerHeadingVector):normalized.
                if RSS set aimOut to vxcl(ApproachVector, aimOut).
                set ErrorVector to ErrorVector - LandAimOut*Scale*aimOut - LandAimNear*Scale*ApproachVector.
            }
        }
        set LatError to vdot(AngleAxis(-90, ApproachUPVector) * ApproachVector, ErrorVector).
        set LngError to vdot(ApproachVector, ErrorVector).

        if altitude < 35000 * Scale and BoostBackComplete {

            set LngCtrlPID:maxoutput to max(min(abs(LngError - LngCtrlPID:setpoint) / (PIDFactor), maxAoA), 9) * max(0.8,min(1, abs(LngError - LngCtrlPID:setpoint)*20/max(1,RadarAlt))).
            set LngCtrlPID:minoutput to -LngCtrlPID:maxoutput.
            set LatCtrlPID:maxoutput to max(min(abs(LatError) / (10 * Scale), maxRoll), 2.5).
            set LatCtrlPID:minoutput to -LatCtrlPID:maxoutput.

            set LngCtrl to -LngCtrlPID:UPDATE(time:seconds, LngError).
            set LatCtrl to -LatCtrlPID:UPDATE(time:seconds, LatError).
            if LngCtrl > 0 {
                set LatCtrl to -LatCtrl.
            }

            set RTeff to BoosterRaptorThrust.
            set RT3eff to BoosterRaptorThrust3.
            if RaptorThrustLive > 0 {
                set RTeff to RaptorThrustLive.
                set RT3eff to RaptorThrustLive.
            }
            set RTeff to RTeff * LandThr.
            set RT3eff to RT3eff * LandThrLast.
            if LandingBurnStarted and BoosterSingleEngines {
                set maxDecel to max((ActiveRC * RTeff / ship:mass) - 9.805, 0.00001).
                set maxDecel5 to max((min(ActiveRC,5) * RT3eff / ship:mass) - 9.805, 0.00001).
                set maxDecel3 to max((min(ActiveRC,3) * RT3eff / ship:mass) - 9.805, 0.00001).
            }
            else if LandingBurnStarted and BoosterSingleEngines {
                set maxDecel to max((ActiveRC * RTeff / ship:mass) - 9.805, 0.00001).
                set maxDecel3 to max((min(ActiveRC,3) * RT3eff / ship:mass) - 9.805, 0.00001).
            }
            else if BoosterSingleEngines {
                set maxDecel to max(((13-missingCount) * RTeff / ship:mass) - 9.805, 0.00001).
                set maxDecel5 to (5 * RT3eff / ship:mass) - 9.805.
                set maxDecel3 to (3 * RT3eff / ship:mass) - 9.805.
            }
            else if BoosterSingleEngines {
                set maxDecel to max(((13-missingCount) * RTeff / ship:mass) - 9.805, 0.00001).
                set maxDecel3 to (3 * RT3eff / ship:mass) - 9.805.
            }
            else {
                set maxDecel to max((13 * RTeff / ship:mass) - 9.805, 0.00001).
                set maxDecel5 to (BoosterRow("last") * RT3eff / ship:mass) - 9.805.
                set maxDecel3 to (3 * RT3eff / ship:mass) - 9.805.
            }

            set DragDecel to ((airspeed^2)/9000) * min(1,305/airspeed).

            if defined maxDecel5 {
                if LandingBurnStarted {
                    set MidShutdownSpeed to min(max(50, sqrt(max(10, (2*RadarAlt - (airspeed^2)/maxDecel + (12^2)/(maxDecel5*0.75)  - (12^2)/(maxDecel3*0.7)) / (1/(maxDecel5*0.75) - 1/maxDecel) ))) , MidTop).
                    set stopTime3 to 12 / (maxDecel3*0.7).
                    set stopTime5 to (MidShutdownSpeed-12) / (maxDecel5*0.75).
                    set stopTime13 to (airspeed - MidShutdownSpeed) / maxDecel.

                    set TotalstopTime to stopTime3 + stopTime5 + stopTime13.

                    set stopDist3 to 6 * stopTime3.
                    set stopDist5 to ((MidShutdownSpeed - 12)/2) * stopTime5.
                    set stopDist13 to ((airspeed - MidShutdownSpeed)/2)*stopTime13.
                    set TargetMidShutdown to (airspeed^2 - 124^2)/(2*maxDecel) + (124^2 - 12^2)/(2*maxDecel5) + (12^2)/(2*maxDecel3).

                    set TotalstopDist to stopDist3 + stopDist5 + stopDist13.
                } else {
                    set MidShutdownSpeed to min(sqrt(max(10, (2*RadarAlt - (airspeed^2)/maxDecel + (12^2)/(maxDecel5*0.75)  - (12^2)/(maxDecel3*0.7)) / (1/(maxDecel5*0.75) - 1/maxDecel) )) , MidTop).
                    set stopTime3 to 12 / (maxDecel3*0.65).
                    set stopTime5 to 112 / (maxDecel5*0.7).
                    set stopTime13 to (airspeed - 124) / maxDecel.

                    set TotalstopTime to stopTime3 + stopTime5 + stopTime13.

                    set stopDist3 to 6 * stopTime3.
                    set stopDist5 to 56 * stopTime5.
                    set stopDist13 to ((airspeed - 124)/2)*stopTime13.
                    set TargetMidShutdown to (airspeed^2 - 124^2)/(2*maxDecel) + (124^2 - 12^2)/(2*maxDecel5) + (12^2)/(2*maxDecel3).

                    set TotalstopDist to stopDist3 + stopDist5 + stopDist13.
                }

                if not MiddleEnginesShutdown and not downToThree {
                    set ReqDecel to (max(MidShutdownSpeed,airspeed)^2 - MidShutdownSpeed^2)/(2*(max(0.1, RadarAlt - (TargetMidShutdown+stopDist3+stopDist5)/2))) - DragDecel.
                    if BoosterKind <> "Block3" set ReqDecel to BoosterBrake(RadarAlt) - DragDecel.
                    set landingRatio to max(0,  ReqDecel / (maxDecel  * cos(vang(-velocity:surface, up:vector)))) + 0.02.
                }
                else if not downToThree {
                    if RadarAlt > LandSlowAlt*Scale
                        set ReqDecel to (max(LandSlowSpeed,airspeed)^2 - LandSlowSpeed^2)/(2*max(1, RadarAlt - LandSlowAlt*Scale)).
                    else
                        set ReqDecel to (max(TouchdownSpeed,airspeed)^2 - TouchdownSpeed^2)/(2*max(0.1, RadarAlt - 2.0*Scale)).
                    if RSS and RadarAlt < LandSlowAlt*Scale {
                        local trackAcc is (LandSlowSpeed^2 - TouchdownSpeed^2)/(2*(LandSlowAlt - 2)*Scale).
                        local trackSpd is sqrt(TouchdownSpeed^2 + 2*trackAcc*max(0, RadarAlt - 2*Scale)).
                        if RadarAlt < 2*Scale set trackAcc to 0.
                        set ReqDecel to max(-3, trackAcc + (-verticalSpeed - trackSpd)/LandTrackTime).
                    }
                    set landingRatio to (ReqDecel + 9.805) / ((maxDecel5 + 9.805) * cos(vang(facing:forevector, up:vector))).
                }
                else {
                    set ReqDecel to (max(TouchdownSpeed,airspeed)^2 - TouchdownSpeed^2)/(2*(max(0.1, RadarAlt - 2.0*Scale))).
                    set landingRatio to max(0,  ReqDecel / (maxDecel3  * cos(vang(-velocity:surface, up:vector)))).
                }

            } else {
                if LandingBurnStarted {
                    set MidShutdownSpeed to min(max(12,sqrt(max(0, (2*RadarAlt - airspeed^2/maxDecel)/(1/(maxDecel3*0.85) - 1/maxDecel) ))) , 80).
                    set stopTime3 to MidShutdownSpeed / (maxDecel3*0.85).
                    set stopTime13 to (airspeed - MidShutdownSpeed) / maxDecel.

                    set TotalstopTime to stopTime3 + stopTime13.

                    set stopDist3 to MidShutdownSpeed/2 * (stopTime3).
                    set stopDist13 to ((airspeed - MidShutdownSpeed)/2)*stopTime13.
                    set TargetMidShutdown to (airspeed^2 - 69^2)/(2*maxDecel) + (69^2)/(2*maxDecel3).

                    set TotalstopDist to stopDist3 + stopDist13.
                }
                else {
                    set MidShutdownSpeed to min(sqrt(max(0, (2*RadarAlt - airspeed^2/maxDecel)/(1/(maxDecel3*0.85) - 1/maxDecel) )) , 80).
                    set stopTime3 to 69 / (maxDecel3*0.8).
                    set stopTime13 to (airspeed - 75) / maxDecel.

                    set TotalstopTime to stopTime3 + stopTime13.

                    set stopDist3 to 37.5 * (stopTime3).
                    set stopDist13 to ((airspeed - 75)/2)*stopTime13.
                    set TargetMidShutdown to (airspeed^2 - 69^2)/(2*maxDecel) + (69^2)/(2*maxDecel3).

                    set TotalstopDist to stopDist3 + stopDist13.
                }

                if not MiddleEnginesShutdown {
                    set ReqDecel to (max(MidShutdownSpeed,airspeed)^2 - MidShutdownSpeed^2)/(2*(max(stopDist3+0.1, RadarAlt)-stopDist3)) - DragDecel.
                    set landingRatio to max(0,  ReqDecel / (maxDecel * cos(vang(-velocity:surface, up:vector)))).
                }
                else {
                    set ReqDecel to (max(1,airspeed)^2 - 1^2)/(2*(max(0.5*Scale+0.1, RadarAlt) - 0.5*Scale)).
                    set landingRatio to max(0,  ReqDecel / (maxDecel3 * cos(vang(-velocity:surface, up:vector)))).
                }
            }

            if CorrFactor * groundspeed < LngCtrlPID:setpoint and alt:radar < 8000 and not downToThree {
                set LngCtrlPID:setpoint to CorrFactor * groundspeed.
            }
            else if LandingBurnStarted set LngCtrlPID:setpoint to 0.
            if dbactive and not LandingBurnStarted {
                set LatCtrlPID:setpoint to (vAng(TheTowerHeadingVector,vCrs(up:vector,ApproachVector)) - 90)/2.
            }
            else if LandingBurnStarted set LatCtrlPID:setpoint to 0.
        }

        clearscreen.
        print "Lng Error: " + round(LngError) + " / " + round(LngCtrlPID:setpoint).
        print "Lat Error: " + round(LatError) + " / " + round(LatCtrlPID:setpoint).
        print "Radar Alt: " + round(RadarAlt) + "m".
        if LandingBurnStarted print "Phase: " + list("", "1 braking", "2 centering", "3 entry", "4 catch")[LandingPhase()].

        if not LandingBurnStarted {
            set LandingBurnAlt to min(max(LandBurnFloor + airspeed*IgnitionTime, max(TotalstopDist, TargetMidShutdown)*cos(vang(-velocity:surface, up:vector)) + airspeed*IgnitionTime) , 7000).
            if BoosterKind <> "Block3" set LandingBurnAlt to BoosterBurnAlt().
        }

        if altitude < 30000 and not (RSS) or altitude < 50000 and RSS {
            print "LngCtrl: " + round(LngCtrl, 2) + " / " + round(LngCtrlPID:maxoutput, 1).
            print "LatCtrl: " + round(LatCtrl, 2) + " / " + round(LatCtrlPID:maxoutput, 1).
            if defined TowerHeading print "Tower Heading: " + TowerHeading.
            print " ".
            print "Landing Burn Alt: " + round(LandingBurnAlt, 1) + " m".
            print "MidShutdown: " + round(MidShutdownSpeed,1) + " m/s   | " + TargetMidShutdown.
            if EC and defined missingCount print "Eng: - missing: "+missingCount+" - inactive: "+inactiveCount.
            print " ".
            print "Drag Decel: " + round(DragDecel,1).
            print "Max Decel: " + round(maxDecel, 2).
            if defined ReqDecel print "ReqDecel: " + round(ReqDecel,2).
            print "Stop Time: " + round(TotalstopTime, 2).
            print "Stop Distance: " + round(TotalstopDist, 2).
            if defined stopDist5 print "Stop Distance 5: " + round(stopDist5, 2).
            print "Stop Distance 3: " + round(stopDist3, 2).
            print "Landing Ratio: " + round(landingRatio, 2).
            print " ".
            print "MZ Rotation: " + Round(BoosterRot,1).
            print "Booster Mass: " + round(ship:mass,3).
            print "Descent Angle: " + round(vang(-velocity:surface, up:vector), 1).
            print "AoA: " + round(vAng(-velocity:surface,facing:forevector),1).
            print "GS: " + round(groundspeed,2).
            print " ".
            print " ".
        }
    }
    else {
        clearscreen.
        print "Booster: Return in Progress..".
        print " ".
        print "Radar Altitude: " + round(RadarAlt).
    }
    if not (LFBooster = 0) {
        print "LF on Board: " + round(LFBooster, 1) + " / " + round(LFBoosterFuelCutOff).
        print "LF: " + round(LFBooster * LFdensity, 2) + " t / reserve " + round(LFBoosterFuelCutOff) + " ed = " + round(LFBoosterFuelCutOff * LFdensity, 2) + " t".
        print "Prop total: " + round(ship:mass - ship:drymass, 2) + " t".
    }
    print " ".
    if LandingBurnStarted {
        print "Eng: " + ActiveRC + " act | thr " + round(throttle, 2) + " | thrust " + round(ship:thrust) + " kN".
        print "mid: " + MiddleEnginesShutdown + " | d3: " + downToThree + " | VS: " + round(verticalSpeed, 1).
    }
    print "Steering Error: " + round(SteeringManager:angleerror, 2) + "  | Roll Error: " + round(SteeringManager:rollerror, 2) + RollNote.
    if not BoostBackComplete print " ".
    if not BoostBackComplete print "FlipTime: " + round(FlipTime, 2).
    if FlipRampActive {
        print "Flip cmd: " + round(FlipCmdAngle, 1) + " / act: " + round(vAng(ship:facing:forevector, FlipStartFacing:forevector), 1) + " / total: " + round(FlipTotalAngle, 1).
    }
    if not BoostBackComplete {
        print "top vs up: " + round(vAng(ship:facing:topvector, up:vector), 1) + " (180 = upside down)".
        if not FlipRampActive print "cmd top vs up: " + round(vAng(SteeringVector:topvector, up:vector), 1) + "  | fore vs up: " + round(vAng(SteeringVector:forevector, up:vector), 1).
    }
    if LandingBurnStarted print ship:control:pilotmainthrottle.

    LogBoosterFlightData().
}

function setLandingZone {
    until homeconnection:isconnected {
        set landingzone to PadDefault().
        wait 1.
    }
    if not exists("0:/settings.json") return.
    set L to ReadSettings().
    if SettingOr(L, "Log Data", "true") = "true" set LogData to true.
    if not L:haskey("Launch Coordinates") {
        set landingzone to PadDefault().
        return.
    }
    local place is L["Launch Coordinates"]:split(",").
    local latIfBad is 28.6117.
    local lngIfBad is -80.5864.
    local seaLat is 0.05.
    local seaLng is 0.5.
    if RSS set seaLng to 0.3.
    else if not KSRSS {
        set latIfBad to -0.0972.
        set lngIfBad to -74.5577.
        set seaLat to 0.02.
        set seaLng to 0.9.
    }
    local padLat is place[0]:toscalar(latIfBad).
    local padLng is place[1]:toscalar(lngIfBad).
    set landingzone to latlng(padLat, padLng).
    set offshoreSite to latlng(padLat + seaLat, padLng + seaLng).
}

function PadDefault {
    if RSS return latlng(28.549072,-80.655925).
    if KSRSS and Rescale return latlng(-0.0970,-74.5833).
    if KSRSS return latlng(28.5234018,-80.6350502).
    return latlng(-0.0972,-74.5562).
}

function PointAhead {
    local west is vCrs(north:vector, up:vector).
    local toWest is vAng(GSVec, west) < 90.
    local toNorth is vAng(GSVec, north:vector) < 90.
    local degPerSpeed is min(ship:altitude/(33000*Scale), 1) / GSVec:mag * BoosterGlideDistance * 360 / (2*constant:pi*ship:body:radius).
    local latStep is vxcl(west, GSVec):mag * degPerSpeed.
    local lngStep is vxcl(north:vector, GSVec):mag * degPerSpeed.
    if toWest <> toNorth set latStep to -latStep.
    if toWest set lngStep to -lngStep.
    return latlng(addons:tr:impactpos:lat + latStep, addons:tr:impactpos:lng + lngStep).
}

function setTargetOLM {
    list targets in OLMTargets.
    if OLMTargets:length > 0 {
        for x in OLMTargets {
            if x:name:contains("OrbitalLaunchMount") {
                set TowerExists to true.
                if vxcl(up:vector, x:position - landingzone:position):mag < 200 or vxcl(up:vector, BoosterCore:position - x:position):mag < 70 {
                    set TargetOLM to x:name.
                }
            }
        }
    }
}

function ArmsPos {
    if time:seconds = ArmsTime return ArmsNow.
    set ArmsTime to time:seconds.
    local tv is Vessel(TargetOLM).
    local p is TowerMZpart(tv).
    set ArmsNow to p:position.
    if ArmsTime < ArmsSaved + 1 and not ArmsLost and p <> tv:rootpart return ArmsNow.
    if p <> tv:rootpart {
        set ArmsSaved to ArmsTime.
        set ArmsLost to false.
        set ArmsGeo to body:geopositionof(ArmsNow).
        set ArmsAsl to body:altitudeof(ArmsNow).
        return ArmsNow.
    }
    if ArmsAsl = 0 return ArmsNow.
    if not ArmsLost {
        set ArmsLost to true.
        hudtext("Tower arms part lost, using its last position", 10, 2, 20, red, false).
    }
    set ArmsNow to ArmsGeo:altitudeposition(ArmsAsl).
    return ArmsNow.
}

function TowerHeadingFrom {
    parameter TowerVsl.
    local mz is TowerMZpart(TowerVsl).
    return vxcl(TowerVsl:up:vector, 0.99028 * mz:facing:starvector - 0.13908 * mz:facing:forevector).
}

function ActivateGridFins {
    if GG FinActions(list("activate pitch controls", "activate yaw control", "activate roll control")).
}

function DeactivateGridFins {
    if GG FinActions(list("deactivate pitch control", "deactivate yaw control", "deactivate roll control")).
}

function FinActions {
    parameter actionNames.
    for fin in GridFins for md in FinModules(fin) for actionName in actionNames md:doaction(actionName, true).
}

function FinModules {
    parameter fin.
    local found is list().
    for moduleName in list("ModuleControlSurface", "SyncModuleControlSurface") {
        if fin:hasmodule(moduleName) found:add(fin:getmodule(moduleName)).
    }
    return found.
}

function SetGridFinAuthority {
    parameter x.
    for fin in GridFins for md in FinModules(fin) md:setfield("authority limiter", x).
}

function CheckFuel {
    set NoseUp to (vdot(ship:facing:forevector, up:vector) > 0).
    if not BoosterLanded and (not VentAllowed or not NoseUp) {
        if SinglePartBooster and BoosterCore:hassuffix("thrust") {
            if BoosterCore:thrust > 0 BoosterCore:shutdown.
        }
        else if not SinglePartBooster and FWD:hassuffix("thrust") {
            if FWD:thrust > 0 SetVents("shutdown engine").
        }
    }
    else if not BoosterLanded and VentAllowed and NoseUp and LFBooster > LFBoosterFuelCutOff {
        if SinglePartBooster and BoosterCore:hassuffix("thrust") {
            if BoosterCore:thrust = 0 BoosterCore:activate.
        }
        else if not SinglePartBooster and FWD:hassuffix("thrust") {
            if FWD:thrust = 0 SetVents("activate engine").
        }
    }
    for res in bCH4Tank:resources {
        if IsFuel(res) {
            set LFBooster to res:amount.
            set LFBoosterCap to res:capacity.
            if LFBooster < LFBoosterFuelCutOff and not BoosterLanded and SinglePartBooster {
                BoosterCore:shutdown.
            }
        }
        if IsOxidizer(res) {
            set OxBooster to res:amount.
            set OxBoosterCap to res:capacity.
        }
    }
    if not SinglePartBooster {
        for res in bCMNDome:resources {
            if res:name = "LiquidFuel" {
                set LFBooster to LFBooster + res:amount.
                set LFBoosterCap to LFBoosterCap + res:capacity.
            }
            if res:name = "LqdMethane" {
                set LFBooster to LFBooster+res:amount.
                set LFBoosterCap to LFBoosterCap+res:capacity.
            }
            if IsOxidizer(res) {
                set OxBooster to res:amount.
                set OxBoosterCap to res:capacity.
                if ((LFBoosterFuelCutOff*1.1)/LFBoosterCap) > OxBooster/OxBoosterCap DumpVents[0]:doaction("shutdown engine", true).
            }
        }
        for res in BoosterCore:resources {
            if IsOxidizer(res) {
                set OxBooster to res:amount.
                set OxBoosterCap to res:capacity.
                if ((LFBoosterFuelCutOff*1.1)/LFBoosterCap) > OxBooster/OxBoosterCap DumpVents[0]:doaction("shutdown engine", true).
            }
        }
    }
}

function SetBoosterActive {
    if KUniverse:activevessel = vessel("Booster") {}
    else if time:seconds > lastVesselChange + 2 {
        if not (vessel("Booster"):isdead) {
            if RSS {
                SetLoadDistances(1650000).
            }
            else if KSRSS {
                SetLoadDistances(1000000).
            }
            else {
                SetLoadDistances(350000).
            }
            HUDTEXT("Setting focus to Booster..", 3, 2, 20, yellow, false).
            KUniverse:forceactive(vessel("Booster")).
            set lastVesselChange to time:seconds.
        }
    }
}

function SetLoadDistances {
    parameter distance.
    local groups is ship:loaddistance.
    if distance = "default" {
        LoadRow(groups:flying, 22500, 2250, 25000, 2000).
        LoadRow(groups:suborbital, 15000, 2250, 10000, 200).
        LoadRow(groups:landed, 2500, 2250, 350, 200).
    }
    else for group in list(groups:flying, groups:suborbital, groups:landed) LoadFar(group, distance).
}

function SetRcsLimit {
    parameter limit.
    bCH4Tank:getmodule("ModuleRCSFX"):SetField("thrust limiter", limit).
    FWD:getmodule("ModuleRCSFX"):SetField("thrust limiter", limit).
    bCMNDome:getmodule("ModuleRCSFX"):SetField("thrust limiter", limit).
}

function EngineMode {
    local modeSwitch is BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch").
    if modeSwitch:hasfield("Mode") return modeSwitch:getfield("Mode").
    return "".
}

function MoreEngines {
    if BoosterKind <> "Block3" { EnginesMany(BoosterEngines[0], EngineModes[EngineMode()]). return. }
    BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):doaction("previous engine mode", true).
}

function FewerEngines {
    if BoosterKind <> "Block3" { EnginesFew(BoosterEngines[0], EngineModes[EngineMode()]). return. }
    BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):doaction("next engine mode", true).
}

function SetVents {
    parameter actionName.
    for vent in DumpVents if not vent:istype("Boolean") vent:doaction(actionName, true).
}

function StartEngines {
    parameter engs, numbers, chance.
    for number in numbers if random() < chance/100 if engs[number]:hassuffix("activate") engs[number]:activate.
}

function StopEngines {
    parameter engs, numbers, chance is 100.
    for number in numbers if chance = 100 or random() < chance/100 if engs[number]:hassuffix("activate") engs[number]:shutdown.
}

function PollUpdate {
    if not AllOnce {set AllSet to true. set AllOnce to true.}
    list targets in OLMTargets.
    if OLMTargets:length > 0 {
        for x in OLMTargets {
            if x:name:contains("OrbitalLaunchMount") {
                set TowerExists to true.
                set GT to true.
            }
        }
    }
    if not TowerExists {
        set GT to false.
    }

    if BoosterEngines[0]:hasphysics {
        if BoosterSingleEngines and EC {
            set missingCount to 0.
            set inactiveCount to 0.
            for eng in BoosterSingleEnginesRC {
                if not eng:hassuffix("activate") set missingCount to missingCount + 1.
                else if eng:getmodule("ModuleEnginesFX"):getfield("Status"):contains("Off") {}
                else if eng:getmodule("ModuleEnginesFX"):getfield("Status"):contains("Nominal") {}
                else if eng:getmodule("ModuleEnginesFX"):getfield("Status"):contains("Failed") set missingCount to missingCount + 1.
                else set inactiveCount to inactiveCount + 1.
                if MiddleEnginesShutdown set inactiveCount to max(0,inactiveCount-10).
            }
            if not BoostBackComplete and ErrorVector:mag > BoosterGlideDistance + 5450 * Scale {
                if (missingCount > 2 and not RSS) or missingCount > 3 set GE to false.
                else if inactiveCount > 3 set GE to false.
                else set GE to true.
            } else if LandingBurnEC and not MiddleEnginesShutdown {
                if (missingCount > 1 and inactiveCount > 1 and not RSS)
                    or (missingCount > 2 and not RSS) or (missingCount > 2 and inactiveCount < 1)
                    or (inactiveCount > 1 and missingCount > 2) or missingCount > 3 set GE to false.
                else if (inactiveCount > 2 and not RSS) or inactiveCount > 3 set GE to false.
                else set GE to true.
                if BoosterSingleEnginesRC[0]:hassuffix("activate") and BoosterSingleEnginesRC[1]:hassuffix("activate") and BoosterSingleEnginesRC[2]:hassuffix("activate") {
                    if BoosterSingleEnginesRC[0]:thrust < 60*Scale or BoosterSingleEnginesRC[1]:thrust < 60*Scale or BoosterSingleEnginesRC[2]:thrust < 60*Scale
                        set CounterEngine to true.
                }
                else set CounterEngine to true.
            } else if MiddleEnginesShutdown {
                if inactiveCount > 0 set GE to false.
                else set GE to true.
            }
        }
        else set GE to true.
    } else {set GE to false.}

    local finParts is ship:partsnamed(GridfinsName).
    set GG to finParts:length >= GridfinLength.
    if finParts:length > 0 and finParts:length < Gridfins:length set Gridfins to finParts.

    CheckFuel().

    if PollTimer < 0 and not GF and FC and not BoostBackComplete {
        set GFnoGO to true.
        set BoostBackComplete to true.
        unlock throttle.
        lock throttle to 0.
    }

    if (ErrorVector:mag < BoosterGlideDistance + 3600 * Scale) and not BoostBackComplete and not GFnoGO and FC {
        if LFBooster > LFBoosterFuelCutOff * 1.1 {
            if PollTimer > 30 and LFBooster > LFBoosterFuelCutOff * 3.05 set GF to true.
            else if PollTimer > 15 and LFBooster > LFBoosterFuelCutOff * 1.55 set GF to true.
            else if PollTimer > -5 and LFBooster > LFBoosterFuelCutOff * 1.15 set GF to true.
            else if LFBooster > LFBoosterFuelCutOff * 1.12 set GF to true.
        }
        else set GF to false.
    }
    else if (ErrorVector:mag > BoosterGlideDistance) and not BoostBackComplete and not GFnoGO and FC {
        if LFBooster > LFBoosterFuelCutOff * 0.95 {
            if PollTimer > -10 and LFBooster > LFBoosterFuelCutOff * 1.15 set GF to true.
            else if PollTimer > -15 and LFBooster > LFBoosterFuelCutOff * 1.05 set GF to true.
        }
        else if PollTimer > 0 set GF to true.
        else set GF to false.
    }
    else if BoostBackComplete and not GFnoGO and FC {
        if LFBooster > LFBoosterFuelCutOff * (0.9 / Scale^0.5) and not LandingBurnStarted set GF to true.
        else if LandingBurnStarted {
            if MiddleEnginesShutdown set GF to true. else set GF to true.
        }
        else set GF to false.
    }
    if rebooted set GF to true.

    if GD and GE and GF and GT and GG and not cAbort and not offshoreDivert {
        set GfC to true.
    } else {
        set GfC to false.
    }
}

function GUIupdate {
    if not MaxQ and airspeed > 2 {
        if qCheck = 1 {
            set LastQ to ship:q.
            set qCheck to qCheck + 1.
        }
        else if qCheck < 10 set qCheck to qCheck + 1.
        else if LastQ > ship:q set MaxQ to true.
        else set qCheck to 1.
    }

    CountEngines().
    CountTanks().

    if flipStartTime > 0 {
        if RSS set PollTimer to flipStartTime+45-Block3PollTime-time:seconds.
        else if KSRSS set PollTimer to flipStartTime+55-Block3PollTime-time:seconds.
        else set PollTimer to flipStartTime+50-Block3PollTime-time:seconds.
    }
    CatchWindow().

    set RaptorMeasured to 0.
    if ActiveRC >= 3 and ship:availablethrust > 0 {
        set RaptorMeasured to ship:availablethrust / ActiveRC.
    }
    if RaptorMeasured > 300 and RaptorMeasured < 900 {
        set RaptorThrustLive to RaptorMeasured.
    }
}

function CountEngines {
    set ActiveRB to 0.
    set ActiveRC to 0.
    if BoosterSingleEngines {
        if EngGeom = "" BuildEngineGeometry().
        local maskRC is EngineRow(BoosterSingleEnginesRC).
        local maskRB is EngineRow(BoosterSingleEnginesRB).
        set ActiveRC to maskRC:replace("0", ""):length.
        set ActiveRB to maskRB:replace("0", ""):length.
        set EngMask to maskRC + maskRB.
    }
    else if throttle > 0 and BoosterEngines[0]:thrust > 60*Scale {
        local modeNow is EngineMode().
        if EngineModes:haskey(modeNow) set ActiveRC to EngineModes[modeNow].
    }
}

function EngineRow {
    parameter engs.
    local mask is "".
    for eng in engs {
        if eng:hassuffix("activate") and eng:thrust > 60*Scale set mask to mask + "1".
        else set mask to mask + "0".
    }
    return mask.
}

function CountTanks {
    local sums is lexicon("ox", 0, "oxCap", 0, "fuel", 0, "fuelCap", 0).
    local oxParts is list(bLOXTank).
    local fuelParts is list(bCH4Tank).
    if not SinglePartBooster {
        oxParts:add(BoosterCore).
        oxParts:add(bCMNDome).
        fuelParts:add(FWD).
        fuelParts:add(bCMNDome).
    }
    for tank in oxParts for res in tank:resources if IsOxidizer(res) {
        set sums["ox"] to sums["ox"] + res:amount.
        set sums["oxCap"] to sums["oxCap"] + res:capacity.
    }
    for tank in fuelParts for res in tank:resources if IsFuel(res) {
        set sums["fuel"] to sums["fuel"] + res:amount.
        set sums["fuelCap"] to sums["fuelCap"] + res:capacity.
    }
    set boosterLOX to 100 * sums["ox"] / sums["oxCap"].
    set boosterCH4 to 100 * sums["fuel"] / sums["fuelCap"].
}

function LogBoosterFlightData {
    if not LogData return.
    if not homeconnection:isconnected return.

    if PrevLogTime = 0 {
        set PrevLogTime to time:seconds.
        LOG "MET,Phase,RadarAlt,Alt,VSpd,Airspeed,DistToTgt_km,LngErr,LatErr,AoA,Throttle,Mass_t,SteerErr,RollErr,RollFrozen,TopVsUp,CmdTopVsUp,FlipCmd,EngAct,EngMask,LF,LFCutoff,EvMaxQ,EvSep,EvSeco,EvLand,LiftoffMass_t,LiftoffTWR,ArmAngle,ArmSpeed,BoosterRot,LandingBurnAlt,TotalstopDist,TargetMidShutdown,MidShutdownSpeed,ReqDecel,LandingRatio,RaptorkN,MaxDecel,MaxDecel5,GS,LngSet,LngCtrl,LatCtrl,LngMaxOut,TgtErr,NoseVsTgt,PredGS,TgtAlong,TgtSide,ArmsClosed,RotRate,Scale,GlideD,BoostH,Ox,OxPct,HdgFix,HdgAz,RotAct,EngAlong,EngSide,CoreAlong,CoreSide,HingeDist,HingeAng,VelAlong,VelSide,TiltAlong,TiltSide,LagAlong,LagSide,AngVel,Rcs,GimPitch,GimYaw" to LogPlace("BoosterFlightData.csv").
        return.
    }
    local logStep is 0.5.
    if LandingBurnStarted and RadarAlt < 400 set logStep to 0.1.
    if time:seconds < PrevLogTime + logStep return.
    set PrevLogTime to time:seconds.

    local met is 0.
    if missionTimer > 0 set met to time:seconds - missionTimer.
    local dist is -1.
    if defined landingzone set dist to vxcl(up:vector, landingzone:position - ship:position):mag / 1000.
    local topUp is vAng(ship:facing:topvector, up:vector).
    local cmdUp is vAng(SteeringManager:target:topvector, up:vector).
    local frozen is 0.
    if RollFrozen set frozen to 1.

    local evq is -1.
    if defined MaxQTime set evq to round(MaxQTime - missionTimer, 1).
    local evs is -1.
    if defined SeparationTime set evs to round(SeparationTime - missionTimer, 1).
    local evc is -1.
    if defined SECOTime set evc to round(SECOTime - missionTimer, 1).
    local loMass is -1.
    if defined LiftoffMass set loMass to round(LiftoffMass, 2).
    local loTWR is -1.
    if defined LiftoffTWR set loTWR to round(LiftoffTWR, 3).
    local evl is -1.
    if TouchdownTime > 0 set evl to round(TouchdownTime - missionTimer, 1).
    else if BoosterLanded and defined LandingTime set evl to round(LandingTime - missionTimer, 1).

    local armA is -1.
    if defined ArmAngle set armA to ArmAngle.
    local armS is -1.
    local bRot is -1.
    if defined BoosterRot set bRot to round(BoosterRot, 1).

    local lba is -1.
    if defined LandingBurnAlt set lba to round(LandingBurnAlt, 1).
    local tsd is -1.
    if defined TotalstopDist set tsd to round(TotalstopDist, 1).
    local tms is -1.
    if defined TargetMidShutdown set tms to round(TargetMidShutdown, 1).
    local mss is -1.
    if defined MidShutdownSpeed set mss to round(MidShutdownSpeed, 1).
    local rqd is -1.
    if defined ReqDecel set rqd to round(ReqDecel, 2).
    local lnr is -1.
    if defined landingRatio set lnr to round(landingRatio, 2).
    local rkn is -1.
    if RaptorMeasured > 0 set rkn to round(RaptorMeasured, 1).
    local mdc is -1.
    if defined maxDecel set mdc to round(maxDecel, 2).
    local mdc5 is -1.
    if defined maxDecel5 set mdc5 to round(maxDecel5, 2).
    local gsp is round(groundspeed, 2).
    local lset is -1.
    if defined LngCtrlPID set lset to round(LngCtrlPID:setpoint, 2).
    local lctl is -1.
    if defined LngCtrl set lctl to round(LngCtrl, 2).
    local actl is -1.
    if defined LatCtrl set actl to round(LatCtrl, 2).
    local lmax is -1.
    if defined LngCtrlPID set lmax to round(LngCtrlPID:maxoutput, 2).
    local terr is -1.
    local fta is -1.
    if defined ErrorVector set fta to round(vAng(facing:forevector, vxcl(up:vector, -ErrorVector)), 1).
    local pgs is -1.
    local armsCl is 0.
    if ArmsCloseSent set armsCl to 1.
    local rrate is 0.
    local cfgScale is -1.
    local cfgGlide is -1.
    local cfgBH is -1.
    local cfgOxPct is -1.
    if defined Scale set cfgScale to round(Scale, 2).
    if defined BoosterGlideDistance set cfgGlide to round(BoosterGlideDistance).
    if defined BoosterHeight set cfgBH to round(BoosterHeight, 1).
    if OxBoosterCap > 0 set cfgOxPct to round(100 * OxBooster / OxBoosterCap, 1).
    local hfix is -1.
    local haz is -1.
    if defined TowerHeadingVector and not (TargetOLM = "false") and Vessel(TargetOLM):loaded {
        local hv is vxcl(up:vector, TowerHeadingVector).
        if hv:mag > 0.1 {
            set haz to round(mod(360 + arctan2(vdot(hv, vCrs(up:vector, north:vector)), vdot(hv, north:vector)), 360), 1).
            local pref is vxcl(up:vector, ArmsPos() - TowerBasePart(Vessel(TargetOLM)):position).
            if pref:mag > 0.5 set hfix to round(vAng(hv, pref), 2).
        }
    }
    local rotact is -1.
    if not (TargetOLM = "false") and Vessel(TargetOLM):loaded {
        local mzp is TowerMZpart(Vessel(TargetOLM)).
        local mi is 0.
        until mi >= mzp:modules:length {
            local mm is mzp:getmodulebyindex(mi).
            if mm:hasfield("current angle") {
                set rotact to round(mm:getfield("current angle"), 2).
                break.
            }
            set mi to mi + 1.
        }
    }
    local tgal is -1.
    local tgsd is -1.
    if defined TargetError and defined TheTowerHeadingVector {
        set tgal to round(vdot(TargetError, TheTowerHeadingVector:normalized), 2).
        set tgsd to round(vdot(TargetError, vCrs(up:vector, TheTowerHeadingVector:normalized):normalized), 2).
    }
    local engal is -1.
    local engsd is -1.
    if defined TheTowerHeadingVector and BoosterEngines:length > 0 and BoosterEngines[0]:hasphysics {
        local ev is vxcl(up:vector, BoosterEngines[0]:position - CatchPos).
        set engal to round(vdot(ev, TheTowerHeadingVector:normalized), 2).
        set engsd to round(vdot(ev, vCrs(up:vector, TheTowerHeadingVector:normalized):normalized), 2).
    }
    local coal is -1.
    local cosd is -1.
    local hdst is -1.
    local hang is -1.
    local vlal is -1.
    local vlsd is -1.
    local tlal is -1.
    local tlsd is -1.
    local lgal is -1.
    local lgsd is -1.
    if defined TheTowerHeadingVector {
        local hx is vxcl(up:vector, TheTowerHeadingVector):normalized.
        local sx is vCrs(up:vector, hx):normalized.
        local hv2 is vxcl(up:vector, velocity:surface).
        set vlal to round(vdot(hv2, hx), 2).
        set vlsd to round(vdot(hv2, sx), 2).
        local fv is vxcl(up:vector, facing:forevector).
        set tlal to round(vdot(fv, hx) * constant:radtodeg, 2).
        set tlsd to round(vdot(fv, sx) * constant:radtodeg, 2).
        if defined CatchHingeGeo and defined Scale {
            local hr is vxcl(up:vector, BoosterCore:position - CatchHingeGeo:position).
            local rr is hr - CatchRailMid * Scale * hx.
            set coal to round(vdot(rr, hx), 2).
            set cosd to round(vdot(rr, sx), 2).
            set hdst to round(hr:mag, 2).
            set hang to round(arctan2(vdot(hr, sx), vdot(hr, hx)), 2).
        }
    }

    local gimP is 0.
    local gimY is 0.
    if BoosterEngines:length > 0 and BoosterEngines[0]:hassuffix("hasgimbal") and BoosterEngines[0]:hasgimbal {
        set gimP to round(BoosterEngines[0]:gimbal:pitchangle, 3).
        set gimY to round(BoosterEngines[0]:gimbal:yawangle, 3).
    }

    LOG (round(met, 1)
        + "," + oPhase
        + "," + round(RadarAlt)
        + "," + round(altitude)
        + "," + round(verticalspeed, 1)
        + "," + round(airspeed, 1)
        + "," + round(dist, 2)
        + "," + round(LngError)
        + "," + round(LatError)
        + "," + round(vAng(ship:facing:forevector, -velocity:surface), 1)
        + "," + round(throttle * 100)
        + "," + round(ship:mass, 2)
        + "," + round(SteeringManager:angleerror, 2)
        + "," + round(SteeringManager:rollerror, 2)
        + "," + frozen
        + "," + round(topUp, 1)
        + "," + round(cmdUp, 1)
        + "," + round(FlipCmdAngle, 1)
        + "," + ActiveRC
        + "," + EngMask
        + "," + round(LFBooster)
        + "," + round(LFBoosterFuelCutOff)
        + "," + evq
        + "," + evs
        + "," + evc
        + "," + evl
        + "," + loMass
        + "," + loTWR
        + "," + armA
        + "," + armS
        + "," + bRot
        + "," + lba
        + "," + tsd
        + "," + tms
        + "," + mss
        + "," + rqd
        + "," + lnr
        + "," + rkn
        + "," + mdc
        + "," + mdc5
        + "," + gsp
        + "," + lset
        + "," + lctl
        + "," + actl
        + "," + lmax
        + "," + terr
        + "," + fta
        + "," + pgs
        + "," + tgal
        + "," + tgsd
        + "," + armsCl
        + "," + rrate
        + "," + cfgScale
        + "," + cfgGlide
        + "," + cfgBH
        + "," + round(OxBooster)
        + "," + cfgOxPct
        + "," + hfix
        + "," + haz
        + "," + rotact
        + "," + engal
        + "," + engsd
        + "," + coal
        + "," + cosd
        + "," + hdst
        + "," + hang
        + "," + vlal
        + "," + vlsd
        + "," + tlal
        + "," + tlsd
        + "," + lgal
        + "," + lgsd
        + "," + round(angularVel:mag, 3)
        + "," + (choose 1 if rcs else 0)
        + "," + gimP
        + "," + gimY) to LogPlace("BoosterFlightData.csv").
}

function oBool {
    parameter b.
    if b return "true".
    return "false".
}

function BuildEngineGeometry {
    local rl is list().
    local al is list().
    local maxr is 0.001.
    local i is 1.
    until i > 33 {
        local pl is ship:partstagged(i:tostring).
        if pl:length > 0 {
            local pv is pl[0]:position.
            local yy is vdot(pv, ship:facing:topvector).
            local xx is vdot(pv, ship:facing:starvector).
            local rr is sqrt(xx*xx + yy*yy).
            local aa is arctan2(xx, yy).
            if aa < 0 set aa to aa + 360.
            rl:add(rr).
            al:add(aa).
            if rr > maxr set maxr to rr.
        }
        else {
            rl:add(-1).
            al:add(0).
        }
        set i to i + 1.
    }
    set EngGeom to "".
    set i to 0.
    until i > 32 {
        if rl[i] < 0 set EngGeom to EngGeom + "-".
        else set EngGeom to EngGeom + round(rl[i] / maxr * 100) + ":" + round(al[i]).
        if i < 32 set EngGeom to EngGeom + ",".
        set i to i + 1.
    }
}

function BuildClusterMask {
    set EngMask to "".
    local i is 1.
    until i > 33 {
        local lit is false.
        if ActiveRC >= 33 set lit to true.
        else if ActiveRC >= 13 set lit to (i <= 13).
        else if ActiveRC >= 5 {
            set lit to (i = 1 or i = 2 or i = 3 or i = 6 or i = 11).
        }
        else if ActiveRC >= 3 set lit to (i <= 3).
        if lit set EngMask to EngMask + "1".
        else set EngMask to EngMask + "0".
        set i to i + 1.
    }
}

function WriteTelemetry {
    if not homeconnection:isconnected return.
    CheckFuel().

    set oPhase to "idle".
    if BoosterLanded set oPhase to "landed".
    else if LandingBurnStarted set oPhase to "landing".
    else if BoostBackComplete set oPhase to "descent".
    else if not Idle set oPhase to "boostback".

    if vAng(facing:forevector, vxcl(up:vector, landingzone:position - BoosterCore:position)) < 90
        set oPitch to 360 - vAng(facing:forevector, up:vector).
    else set oPitch to vAng(facing:forevector, up:vector).

    set oTxt to "{".
    set oTxt to oTxt + """t"":" + round(time:seconds, 2).
    set oMet to time:seconds - missionTimer.
    if abs(oMet) > 86400 set oMet to 0.
    set oTxt to oTxt + ",""met"":" + round(oMet, 1).
    set oTxt to oTxt + ",""phase"":""" + oPhase + """".
    set oTxt to oTxt + ",""alt"":" + round(altitude).
    set oTxt to oTxt + ",""radar"":" + round(RadarAlt, 1).
    set oTxt to oTxt + ",""spd"":" + round(airspeed, 1).
    set oTxt to oTxt + ",""vs"":" + round(verticalspeed, 1).
    set oTxt to oTxt + ",""gs"":" + round(groundspeed, 1).
    set oTxt to oTxt + ",""pitch"":" + round(oPitch, 1).
    set oTxt to oTxt + ",""roll"":" + round(SteeringManager:rollerror, 1).
    set oTxt to oTxt + ",""aoa"":" + round(vAng(-velocity:surface, facing:forevector), 1).
    set oTxt to oTxt + ",""thr"":" + round(throttle * 100).
    set oTxt to oTxt + ",""mass"":" + round(ship:mass, 2).
    set oTxt to oTxt + ",""lf"":" + round(LFBooster).
    set oTxt to oTxt + ",""lfres"":" + round(LFBoosterFuelCutOff).
    set oTxt to oTxt + ",""lfpct"":" + round(100 * LFBooster / max(1, LFBoosterCap), 1).
    set oTxt to oTxt + ",""oxpct"":" + round(100 * OxBooster / max(1, OxBoosterCap), 1).
    set oTxt to oTxt + ",""lngerr"":" + round(LngError).
    set oTxt to oTxt + ",""laterr"":" + round(LatError).
    set oTxt to oTxt + ",""lngset"":" + round(LngCtrlPID:setpoint).
    set oTxt to oTxt + ",""steerr"":" + round(SteeringManager:angleerror, 2).
    set oTxt to oTxt + ",""lba"":" + round(LandingBurnAlt).
    set oTxt to oTxt + ",""ratio"":" + round(landingRatio, 2).
    set oTxt to oTxt + ",""engact"":" + (ActiveRC + ActiveRB).
    if not BoosterSingleEngines BuildClusterMask().
    set oTxt to oTxt + ",""engmask"":""" + EngMask + """".
    set oTxt to oTxt + ",""b3"":" + oBool(BoosterType:contains("Block3")).
    set oTxt to oTxt + ",""enggeom"":""" + EngGeom + """".
    set oTxt to oTxt + ",""engmiss"":" + missingCount.
    set evq to -1.
    if defined MaxQTime set evq to round(MaxQTime - missionTimer, 1).
    if missionTimer > 0 and ShipConnectedToBooster {
        set eaNow to ActiveRC + ActiveRB.
        if eaNow > PeakEngines set PeakEngines to eaNow.
        if MecoTime = 0 and PeakEngines > 2 and eaNow < PeakEngines set MecoTime to time:seconds.
    }
    set evs to -1.
    if defined SeparationTime set evs to round(SeparationTime - missionTimer, 1).
    set evc to -1.
    if defined SECOTime set evc to round(SECOTime - missionTimer, 1).
    set evl to -1.
    if TouchdownTime > 0 set evl to round(TouchdownTime - missionTimer, 1).
    else if BoosterLanded and defined LandingTime set evl to round(LandingTime - missionTimer, 1).
    set oTxt to oTxt + ",""lomass"":" + round(LiftoffMass, 1).
    set oTxt to oTxt + ",""lotwr"":" + round(LiftoffTWR, 4).
    set oTxt to oTxt + ",""evmaxq"":" + evq.
    set oTxt to oTxt + ",""evsep"":" + evs.
    set oTxt to oTxt + ",""evseco"":" + evc.
    set evleta to -1.
    if BoostBackComplete and verticalspeed < 0 and addons:tr:hasimpact and missionTimer > 0 {
        set evleta to round(max(oMet, oMet + addons:tr:timetillimpact), 1).
    }
    set oTxt to oTxt + ",""evland"":" + evl.
    set oTxt to oTxt + ",""evlandeta"":" + evleta.
    set oArms to -1.
    if defined ArmAngle set oArms to ArmAngle.
    else if defined ArmNeutralTime set oArms to 75.
    set oTxt to oTxt + ",""arms"":" + round(oArms, 1).
    set oTxt to oTxt + ",""mzrot"":" + round(BoosterRot, 1).
    if FlipRampActive set oTxt to oTxt + ",""flipcmd"":" + round(FlipCmdAngle, 1).
    else set oTxt to oTxt + ",""flipcmd"":0".
    set oTxt to oTxt + ",""go"":{""d"":" + oBool(GD) + ",""e"":" + oBool(GE) + ",""f"":" + oBool(GF) + ",""t"":" + oBool(GT) + ",""g"":" + oBool(GG) + ",""catch"":" + oBool(GfC) + "}".
    set oTxt to oTxt + "}".

    set oFile to open("0:/telemetry.json").
    if oFile:istype("Boolean") set oFile to create("0:/telemetry.json").
    oFile:clear().
    oFile:write(oTxt).
}
