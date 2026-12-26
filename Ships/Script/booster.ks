wait until ship:unpacked.
set Scriptversion to "V3.6.1_Dev".


set TScale to 1.


set MissionName to "".

set TFinstalled to false.
for engines in ship:engines {
    if engines:hasmodule("TestFlightCore") {set TFinstalled to true. break.}
}
print "TestFlight installed: "+TFinstalled.
wait 0.2.


if homeconnection:isconnected if exists("0:/settings.json") {
    set L to readjson("0:/settings.json").
    if L:haskey("MissionName") {
        set MissionName to L["MissionName"].
    }
}

if homeconnection:isconnected if exists("0:/settings.json") {
    set L to readjson("0:/settings.json").
    if L:haskey("highSplash") {
        set highSplash to L["highSplash"].
    }
    else set highSplash to false.
}
else set highSplash to false.

if homeconnection:isconnected if exists("0:/settings.json") {
    set L to readjson("0:/settings.json").
    if L:haskey("Bl3LndProf") {
        set Bl3LndProf to L["Bl3LndProf"].
    }
    else set Bl3LndProf to false.
}
else set Bl3LndProf to false.

if homeconnection:isconnected if exists("0:/settings.json") {
    set L to readjson("0:/settings.json").
    if L:haskey("TelemetryScale") {
        set TScale to L["TelemetryScale"].
    }
}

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

set devMode to true.
set LogData to true.
set ShipType to "".
set BoosterType to "".
set Block3Cluster to false.
set HSRType to "".
set Depot to false.
set starship to "xxx".
set ShipFound to false.
set LandSomewhereElse to false.
set idealVS to 0.
set LatCtrl to 0.
set LngCtrl to 0.
set LngError to 0.
set LatError to 0.
set ErrorVector to vCrs(north:vector,up:vector)*24000.
set BoosterFueled to false.
set RandomFlip to false.
set GoForCatch to false.
set NrCounterEngine to list().
set missingCount to 0.
set inactiveCount to 0.
set GridfinLength to 0.
set RadarRatio to 5.
set ApproachAngle to 0.
set DumpVentNotCore to false.
set ClusterSet to false.
set CH4set to false.
set ResetNeeded to false.
set FNBBooster to false.
set DecelFactor to 1.
set PadB to false.

set GFset to false.
set ECset to false.
set BTset to false.
set HSset to false.
for part in ship:parts {
    if part:name:contains("SEP.25.BOOSTER.CORE") and not BTset {
        set BoosterType to "Block2".
        set BoosterCore to part.
        set bLOXTank to part.
        set bCH4Tank to part.
        set bCMNDome to part.
        set FWD to part.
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
    if part:name:contains("SEP.26.BOOSTER.CORE") and not BTset {
        set BoosterType to "Block3".
        set BoosterCore to part.
        set bLOXTank to part.
        set bCH4Tank to part.
        set bCMNDome to part.
        set FWD to part.
        set HSR to part.
        set HSRType to "Block3".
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
    if part:name:contains("FNB.BL3.BOOSTERLOX") and not BTset {
        set BoosterType to "Block3".
        set Bl3LndProf to true.
        set bLOXTank to part.
        if not ECset set BoosterEngines to ship:partsnamed("FNB.BL3.BOOSTERLOX").
        set BoosterCore to part.
        set DumpVents to list().
        set ModulesFound to false.
        set x to 0.
        when defined bCMNDome then {
            until x > bCMNDome:modules:length-1 or ModulesFound {
                if bCMNDome:getmodulebyindex(x):name = "ModuleEnginesFX" {
                    DumpVents:add(bCMNDome:getmodulebyindex(x)).
                    set ModulesFound to true.
                    break.
                }
                set x to x+1.
            }
        }
        set BTset to true.
        set SinglePartBooster to false.
    }
    if part:name:contains("FNB.BL3.BOOSTER") and not part:name:contains("HSR") and not part:name:contains("FIN") and not part:name:contains("CH4") and not part:name:contains("LOX") and not part:name:contains("CMN") {
        set BoosterType to "Block3".
        set bCH4Tank to part.
        set bCMNDome to part.
        set FWD to part.
        set bLOXTank to part.
        set BoosterCore to part.
        if not ECset set BoosterEngines to ship:partsnamed("FNB.BL3.BOOSTER").
        set BTset to true.
        set SinglePartBooster to true.
    }
    if part:name:contains("FNB.BL1.BOOSTERLOX") and not BTset {
        set BoosterType to "Block1".
        set Bl3LndProf to false.
        set bLOXTank to part.
        set BoosterCore to part.
        set DumpVentNotCore to true.
        when defined bCMNDome then {
            set DumpVents to list(False).
            set ModulesFound to false.
            set x to 0.
            until x > bCMNDome:modules:length-1 or ModulesFound {
                if bCMNDome:getmodulebyindex(x):name = "ModuleEnginesFX" {
                    DumpVents:add(bCMNDome:getmodulebyindex(x)).
                    set DumpVents[0] to bCMNDome:getmodulebyindex(x).
                    set ModulesFound to true.
                    break.
                }
                set x to x+1.
            }
        }
        set BTset to true.
        set SinglePartBooster to false.
    }
    if part:name:contains("FNB.BL3.BOOSTERCH4") {
        set bCH4Tank to part.
        set FWD to part.
    }
    if part:name:contains("FNB.BL3.BOOSTERCMN") {
        set bCMNDome to part.
    }
    if part:name:contains("FNB.BL1.BOOSTERCH4") {
        set bCH4Tank to part.
        set FWD to part.
        set CH4set to true.
    }
    if part:name:contains("FNB.BL1.BOOSTERCMN") {
        set bCMNDome to part.
    }
    if part:name:contains("SEP.23.BOOSTER.CLUSTER") and not ECset {
        set BoosterEngines to ship:partsnamed("SEP.23.BOOSTER.CLUSTER").
        set ECset to true.
    }
    if part:name:contains("SEP.25.BOOSTER.CLUSTER") and not ECset {
        set BoosterEngines to ship:partsnamed("SEP.25.BOOSTER.CLUSTER").
        set ECset to true.
    }
    if part:name:contains("SEP.26.BOOSTER.CLUSTER") and not ECset {
        set BoosterEngines to ship:partsnamed("SEP.26.BOOSTER.CLUSTER").
        set ECset to true.
        set Block3Cluster to true.
    }
    if part:name:contains("FNB.BL1.BOOSTERCLUSTER") and not ECset {
        set BoosterEngines to ship:partsnamed("FNB.BL1.BOOSTERCLUSTER").
        set ClusterSet to true.
        set ECset to true.
        set Block3Cluster to true.
    }
    if part:name:contains("FNB.R3.CLUSTER") and not ECset {
        set BoosterEngines to ship:partsnamed("FNB.R3.CLUSTER").
        set ECset to true.
        set Block3Cluster to true.
    }
    if part:name:contains("SEP.23.BOOSTER.GRIDFIN") and not GFset {
        set GridfinsType to "23".
        set GridfinLength to ship:partsnamed("SEP.23.BOOSTER.GRIDFIN"):length.
        set GridfinsName to "SEP.23.BOOSTER.GRIDFIN".
        set GFset to true.
    }
    if part:name:contains("SEP.25.BOOSTER.GRIDFIN") and not GFset {
        set GridfinsType to "25".
        set GridfinLength to ship:partsnamed("SEP.25.BOOSTER.GRIDFIN"):length.
        set GridfinsName to "SEP.25.BOOSTER.GRIDFIN".
        set GFset to true.
    }
    if part:name:contains("SEP.26.BOOSTER.GRIDFIN") and not GFset {
        set GridfinsType to "26".
        set GridfinLength to ship:partsnamed("SEP.26.BOOSTER.GRIDFIN"):length.
        set GridfinsName to "SEP.26.BOOSTER.GRIDFIN".
        set GFset to true.
    }
    if part:name:contains("FNB.BL3.BOOSTERFIN") and not GFset {
        set GridfinsType to "Block3".
        set GridfinLength to ship:partsnamed("FNB.BL3.BOOSTERFIN"):length.
        set GridfinsName to "FNB.BL3.BOOSTERFIN".
        set GFset to true.
    }
    if part:name:contains("FNB.BL3.GRIDFIN") and not GFset {
        set GridfinsType to "Block3".
        set GridfinLength to ship:partsnamed("FNB.BL3.GRIDFIN"):length.
        set GridfinsName to "FNB.BL3.GRIDFIN".
        set GFset to true.
    }
    if part:name:contains("FNB.BL1.BOOSTERGRIDFIN") and not GFset {
        set GridfinsType to "Block1".
        set GridfinLength to ship:partsnamed("FNB.BL1.BOOSTERGRIDFIN"):length.
        set GridfinsName to "FNB.BL1.BOOSTERGRIDFIN".
        set GFset to true.
    }
    if part:name:contains("SEP.23.BOOSTER.HSR") and not HSset {
        set HSRType to "Block0".
        set HSR to part.
        set HSset to true.
    }
    if part:name:contains("SEP.25.BOOSTER.HSR") and not HSset {
        set HSRType to "Block1/2".
        set HSR to part.
        set HSset to true.
    }
    if part:name:contains("VS.25.HSR.BL3") and not HSset {
        set HSRType to "Block3".
        set Bl3LndProf to true.
        set HSR to part.
        set HSset to true.
    }
    if (part:name:contains("FNB.BL3.BOOSTERIHSR") or part:name:contains("FNB.BL3.IHSR")) and not HSset {
        set HSRType to "Block3".
        set Bl3LndProf to true.
        set HSR to part.
        set HSset to true.
    }
    if part:name:contains("FNB.BL1.BOOSTERHSR") and not HSset {
        set HSRType to "Block1/2".
        set HSR to part.
        set HSset to true.
    }
    if part:name:contains("FNB") and part:name:contains("BOOSTER") {
        set FNBBooster to true.
    }
}

if defined HSR set HSRpartname to HSR:name.
else set HSRpartname to "keinHSRmontiert".

if BoosterType:contains("Block3") set Bl3LndProf to true.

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
    if part:name:contains("SEP.23.SHIP.BODY") or part:name:contains("SEP.23.SHIP.DEPOT") or part:name:contains("SEP.24.SHIP.CORE") or part:name:contains("SEP.25.SHIP.CORE") or part:name:contains("SEP.26.SHIP.CORE") or part:name:contains("FNB.BL2.LOX") or part:name:contains("FNB.BL3.LOX") {
        set ShipTank to part.
        set ShipConnectedToBooster to true.
        set ShipTank:getmodule("kOSProcessor"):volume:name to "Starship".
    }
    if part:name:contains("OLM.B2") {
        set PadB to true.
    }
    if part:name:contains("VS.25.BL2") {
        set RandomFlip to false.
        set ShipType to "Block2".
        set ShipTypeFound to true.
    }
    else if part:name:contains("SEP.24.SHIP.FWD.RIGHT.FLAP") {
        set ShipType to "Block1".
        set RandomFlip to true.
        set ShipTypeFound to true.
    }
    else if part:name:contains("SEP.23.SHIP.FWD.RIGHT") {
        set ShipType to "Block0".
        set RandomFlip to true.
        set ShipTypeFound to true.
    }
    else if part:name:contains("FNB.BL2.LOX") {
        set RandomFlip to false.
        set ShipType to "Block2".
        set ShipTypeFound to true.
    }
    else if part:name:contains("FNB.BL3.LOX") {
        set RandomFlip to false.
        set ShipType to "Block3".
        set ShipTypeFound to true.
    }
    else if part:name:contains("SEP.25.SHIP.CORE") {
        set RandomFlip to false.
        set ShipType to "Block2".
        set ShipTypeFound to true.
    }
    else if part:name:contains("SEP.26.SHIP.CORE") {
        set RandomFlip to false.
        set ShipType to "Block3".
        set ShipTypeFound to true.
    }
    else if not ShipTypeFound set ShipType to "None".
}

set EnginesFound to false.
FindEngines().


function FindEngines {
    set findingEngines to true.
    if BoosterEngines[0]:children:length > 1 and ( BoosterEngines[0]:children[0]:name:contains("SEP.24.R1C") 
            or BoosterEngines[0]:children[0]:name:contains("SEP.23.RAPTOR2.SL.RC") or BoosterEngines[0]:children[0]:name:contains("SEP.23.RAPTOR2.SL.RB") 
            or BoosterEngines[0]:children[0]:name:contains("SEP.26.R3.SL.C") or BoosterEngines[0]:children[0]:name:contains("Raptor.3RB") 
            or BoosterEngines[0]:children[0]:name:contains("FNB.R3.CENTER") or BoosterEngines[0]:children[0]:name:contains("SEP.26.R3.SL.B") 
            or BoosterEngines[0]:children[1]:name:contains("SEP.24.R1C") or BoosterEngines[0]:children[1]:name:contains("SEP.23.RAPTOR2.SL.RC") or BoosterEngines[0]:children[1]:name:contains("SEP.23.RAPTOR2.SL.RB")
            or BoosterEngines[0]:children[1]:name:contains("SEP.26.R3.SL.C") or BoosterEngines[0]:children[1]:name:contains("SEP.26.R3.SL.B")
            or BoosterEngines[0]:children[1]:name:contains("FNB.R3.CENTER") or BoosterEngines[0]:children[1]:name:contains("FNB.R3.BOOSTER") or BoosterEngines[0]:children[0]:title:contains("Nagata") ) {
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
        if BoosterEngines[0]:children:length > 1 print ( BoosterEngines[0]:children[0]:name:contains("SEP.24.R1C") 
            or BoosterEngines[0]:children[0]:name:contains("SEP.23.RAPTOR2.SL.RC") or BoosterEngines[0]:children[0]:name:contains("SEP.23.RAPTOR2.SL.RB") 
            or BoosterEngines[0]:children[0]:name:contains("SEP.26.R3.SL.C") or BoosterEngines[0]:children[0]:name:contains("SEP.26.R3.SL.B") 
            or BoosterEngines[0]:children[0]:name:contains("FNB.R3.CENTER") or BoosterEngines[0]:children[0]:name:contains("FNB.R3.BOOSTER") 
            or BoosterEngines[0]:children[1]:name:contains("SEP.24.R1C") or BoosterEngines[0]:children[1]:name:contains("SEP.23.RAPTOR2.SL.RC") or BoosterEngines[0]:children[1]:name:contains("SEP.23.RAPTOR2.SL.RB")
            or BoosterEngines[0]:children[1]:name:contains("SEP.26.R3.SL.C") or BoosterEngines[0]:children[1]:name:contains("SEP.26.R3.SL.B")
            or BoosterEngines[0]:children[1]:name:contains("FNB.R3.CENTER") or BoosterEngines[0]:children[1]:name:contains("FNB.R3.BOOSTER") ).
        set BoosterSingleEngines to false.
    }
    set findingEngines to false.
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
    if defined Mid2GimbMod {} else set Mid2GimbMod to false.
    if defined MidGimbMod {} else set MidGimbMod to false.
}

wait until EnginesFound.

set InitialError to -9999.
set maxDecel to 0.00001.
set TotalstopTime to 0.
set TotalstopDist to 0.
set stopDist3 to 0.
set landingRatio to 0.
set GS to 0.
set BoostBackComplete to false.
set lastVesselChange to time:seconds.
set LandingBurnStarted to false.
set BoosterHeight to 0.
set stopTime9 to 0.
set TimeStabilized to 0.
set LFBooster to 0.
set LFBoosterCap to 0.
set LiftingPointToGridFinDist to 0.
set MiddleEnginesShutdown to false.
set StarshipExists to false.
set TowerExists to false.
set TargetOLM to false.
set BoosterDocked to false.
set QuickSaveLoaded to false.
set ShipNotFound to false.
set RollAngle to 0.
set missionTimer to 0.
set BoosterRot to 0.
if BoosterCore:hasmodule("FARPartModule") {
    set FAR to true.
}
else {
    set FAR to false.
}
set FailureMessage to false.
set hover to false.

set RSS to false.
set KSRSS to false.
set STOCK to false.
set Rescale to false.
set Planet1G to CONSTANT():G * (ship:body:mass / (ship:body:radius * ship:body:radius)).
set Block1 to false.
set Block1HSR to false.
set VentCutOff to false.
set command to "".
set parameter1 to "".
set GF to false.
set GFnoGO to false.
set GE to false.
set GG to false.
set GT to false.
set GTn to false.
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
set UseOverlay to true.
set OverlayTimer to 0.
set ActiveRC to 0.
set ActiveRB to 0.
set MecoTime to 0.
set PeakEngines to 0.
set FullThrustAngle to 15.
set RotLatched to false.
set RotLatchValue to 0.
set RotPrevAngle to 0.
set RotPrevTime to 0.
set RotRate to 0.
set RaptorMeasured to 0.
set RaptorThrustLive to 0.
set TouchdownTime to 0.
set LiftoffMass to 0.
set LiftoffTWR to 0.
set EngMask to "".
set EngGeom to "".
set MaxRollFix to 20.
set RollFixReturn to 12.
set RollRangeNormal to 3.
set RollRangeSaved to 3.
set Mode to "".
set MidStageDone to false.
set RollFrozen to false.
set RollNote to "".
set oPhase to "idle".
set PrevLogTime to 0.
set OxBooster to 0.
set OxBoosterCap to 1.
set LFdensity to 0.
set LandingReserveUnits to 10500.
set RecoveryEnabled to false.
set cAbort to false.
set ArmsAsl to 0.
set ArmsGeo to 0.
set ArmsLost to false.
set ArmsNow to 0.
set ArmsTime to -1.
set ArmsSaved to -1.
set oldArms to false.
list targets in shiplist.
set BoosterLanded to false.
set Tminus to false.
set Rotating to false.
set WobblyBooster to false.
set TowerRotationVector to -vCrs(north:vector,up:vector).
set RollVector to vCrs(north:vector,up:vector).
set PositionError to RollVector.
set varR to 0.
set varPredct to 0.
set angle to 75.
set speed to 10.
set HighIncl to false.
set landDistance to 500.
set angleToTarget to 0.
set LandingVector to up:vector.
set TheTowerHeadingVector to vCrs(up:vector, north:vector).
set SteeringUpdateTime to 0.
set FlipTime to 0.
set CounterEngine to false.
set LandingBurnEC to false.
set Idle to true.
set offshoreDivert to false.
set AllSet to false.
set AllOnce to false.
set fullAuto to false.
set LZchange to false.
set BoosterStaticFireRunning to false.
set TMinusCountdown to 17.
set rebooted to false.
set HighLandingBurn to false.
set downToThree to false.
set HighAngleVec to facing:forevector.
set haVstrength to 0.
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

set ArmCloseRatio to 0.2.
set ArmCloseMaxOffset to 4.
set ArmGripAngle to 5.
set ArmGripSpeed to 10.
set ArmsCloseSent to false.
set CatchPos to v(0,0,0).
set CatchOffsetAlong to 6.0.
set CatchRailMid to 9.5.
set CatchPinArm to 14.
set CatchBaseArm to 27.
set CatchLagApproach to 9.0.
set CatchLagFadeAlt to 100.
set CatchLagVec to v(0,0,0).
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
set ArmRotAlt to 600.


function LandingNumbersReal {
    set BoosterGlideDistance to 1600.
    set LandThr to 0.3.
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

local bTelemetry is GUI(150).
    set bTelemetry:style:bg to "starship_img/telemetry_bg".
    set bTelemetry:skin:label:textcolor to white.
    set bTelemetry:skin:textfield:textcolor to white.
    set bTelemetry:skin:label:font to "Arial Bold".
    set bTelemetry:skin:textfield:font to "Arial Bold".
local bAttitudeTelemetry is bTelemetry:addhlayout().
local GDlamp is bAttitudeTelemetry:addlabel().
    set GDlamp:style:bg to "starship_img/telemetry_fuel".
local boosterCluster is bAttitudeTelemetry:addvlayout().
local boosterStatus is bAttitudeTelemetry:addvlayout().
local boosterAttitude is bAttitudeTelemetry:addvlayout().
local missionTimeDisplay is bAttitudeTelemetry:addvlayout().
local shipSpace is bAttitudeTelemetry:addvlayout().
local EngBG is boosterCluster:addlabel(). 
    set EngBG:style:bg to "starship_img/EngPicBooster/zero".
    if BoosterType:contains("Block3") set EngBG:style:bg to "starship_img/EngPicBooster3/zero".
local Eng1 is boosterCluster:addlabel().
local Eng2 is boosterCluster:addlabel().
local Eng3 is boosterCluster:addlabel().
local Eng4 is boosterCluster:addlabel().
local Eng5 is boosterCluster:addlabel().
local Eng6 is boosterCluster:addlabel().
local Eng7 is boosterCluster:addlabel().
local Eng8 is boosterCluster:addlabel().
local Eng9 is boosterCluster:addlabel().
local Eng10 is boosterCluster:addlabel().
local Eng11 is boosterCluster:addlabel().
local Eng12 is boosterCluster:addlabel().
local Eng13 is boosterCluster:addlabel().
local Eng14 is boosterCluster:addlabel().
local Eng15 is boosterCluster:addlabel().
local Eng16 is boosterCluster:addlabel().
local Eng17 is boosterCluster:addlabel().
local Eng18 is boosterCluster:addlabel().
local Eng19 is boosterCluster:addlabel().
local Eng20 is boosterCluster:addlabel().
local Eng21 is boosterCluster:addlabel().
local Eng22 is boosterCluster:addlabel().
local Eng23 is boosterCluster:addlabel().
local Eng24 is boosterCluster:addlabel().
local Eng25 is boosterCluster:addlabel().
local Eng26 is boosterCluster:addlabel().
local Eng27 is boosterCluster:addlabel().
local Eng28 is boosterCluster:addlabel().
local Eng29 is boosterCluster:addlabel().
local Eng30 is boosterCluster:addlabel().
local Eng31 is boosterCluster:addlabel().
local Eng32 is boosterCluster:addlabel().
local Eng33 is boosterCluster:addlabel().
set EngClusterDisplay to List(Eng1, Eng2, Eng3, Eng4, Eng5, Eng6, Eng7, Eng8, Eng9, Eng10, Eng11, Eng12, Eng13, 
            Eng14, Eng15, Eng16, Eng17, Eng18, Eng19, Eng20, Eng21, Eng22, Eng23, Eng24, Eng25, Eng26, Eng27, Eng28, Eng29, Eng30, Eng31, Eng32, Eng33).
for lbl in EngClusterDisplay {
    set lbl:style:bg to "starship_img/EngPicBooster/0".
}
local bSpeed is boosterStatus:addlabel("<b>SPEED  </b>").
    set bSpeed:style:wordwrap to false.
local bAltitude is boosterStatus:addlabel("<b>ALTITUDE  </b>").
    set bAltitude:style:wordwrap to false.

local bLOX is boosterStatus:addhlayout().
local bLOXLabel is bLOX:addlabel("<b>LOX  </b>").
    set bLOXLabel:style:wordwrap to false.
local bLOXBorder is bLOX:addlabel("").
    set bLOXBorder:style:align to "CENTER".
    set bLOXBorder:style:bg to "starship_img/telemetry_fuel_bg".
local bLOXSlider is bLOX:addlabel().
    set bLOXSlider:style:align to "CENTER".
    set bLOXSlider:style:bg to "starship_img/telemetry_fuel".
local bLOXNumber is bLOX:addlabel("100%").
    set bLOXNumber:style:wordwrap to false.
    set bLOXNumber:style:align to "LEFT".

local bCH4 is boosterStatus:addhlayout().
local bCH4Label is bCH4:addlabel("<b>CH4  </b>").
    set bCH4Label:style:wordwrap to false.
local bCH4Border is bCH4:addlabel("").
    set bCH4Border:style:align to "CENTER".
    set bCH4Border:style:bg to "starship_img/telemetry_fuel_bg".
local bCH4Slider is bCH4:addlabel().
    set bCH4Slider:style:align to "CENTER".
    set bCH4Slider:style:bg to "starship_img/telemetry_fuel".
local bCH4Number is bCH4:addlabel("100%").
    set bCH4Number:style:wordwrap to false.
    set bCH4Number:style:align to "LEFT".

local bThrust is boosterStatus:addlabel("<b>THRUST  </b>").
local bAttitude is boosterAttitude:addlabel().
    set bAttitude:style:bg to "starship_img/booster/0".
local missionTimeLabel is missionTimeDisplay:addlabel().
local ClockHeader is missionTimeDisplay:addlabel().
    set ClockHeader:style:align to "center".
    set ClockHeader:text to MissionName.

local VersionDisplay is GUI(100).
    local VersionDisplayLabel is VersionDisplay:addlabel().
        set VersionDisplayLabel:style:align to "center".
        set VersionDisplayLabel:text to Scriptversion.
if not UseOverlay VersionDisplay:show().
local shipBackground is shipSpace:addlabel().


set bTelemetry:draggable to false.


local bGUI is GUI(150).
    set bGUI:style:bg to "starship_img/telemetry_bg".
    set bGUI:style:padding:v to 0.
    set bGUI:style:padding:h to 0.
    set bGUI:x to 0.
    set bGUI:skin:button:bg to  "starship_img/telemetry_bg".
    set bGUI:skin:button:on:bg to  "starship_img/starship_background_light".
    set bGUI:skin:button:hover:bg to  "starship_img/starship_background_light".
    set bGUI:skin:button:hover_on:bg to  "starship_img/starship_background_light".
    set bGUI:skin:button:textcolor to white.
    set bGUI:skin:label:textcolor to white.
    set bGUI:skin:textfield:textcolor to white.

local bGUIBox is bGUI:addhlayout().

local PollGUI is bGUIBox:addvlayout().

local leftright is PollGUI:addhlayout().
local GoNoGoPoll is leftright:addvlayout().
    set GoNoGoPoll:style:bg to "starship_img/starship_background_dark".
local Space is leftright:addvlayout().
local FDDecision is leftright:addvlayout().
local Space2 is leftright:addvlayout().

local spaceLabel is Space:addlabel("").
local spaceLabel2 is Space2:addlabel("").

local data1 is GoNoGoPoll:addlabel("Tower: ").
    set data1:style:wordwrap to false.
local Vehicle1 is GoNoGoPoll:addhlayout().
local data2 is Vehicle1:addlabel("Engines: ").
    set data2:style:wordwrap to false.
local data25 is Vehicle1:addlabel("Fuel: ").
    set data25:style:wordwrap to false.
local Vehicle2 is GoNoGoPoll:addhlayout().
local data3 is Vehicle2:addlabel("Gridfins: ").
    set data3:style:wordwrap to false.
local data35 is Vehicle2:addlabel("Tanks: ").
    set data35:style:wordwrap to false.
local data4 is GoNoGoPoll:addlabel("Flight Director: ").
    set data4:style:wordwrap to false.
local message0 is FDDecision:addlabel("<b>Flight Director:</b>").
    set message0:style:wordwrap to false.
local message1 is FDDecision:addlabel("<color=yellow>Go for Catch?</color>").
    set message1:style:wordwrap to false.
local buttonbox is FDDecision:addhlayout().
local Go to buttonbox:addbutton("<b><color=green>Confirm</color></b>").
    set Go:style:bg to "starship_img/starship_background_dark".
local NoGo to buttonbox:addbutton("<b><color=red>Deny</color></b>").
    set NoGo:style:bg to "starship_img/starship_background_dark".
local message4 is GoNoGoPoll:addlabel("Current decision: ").
    set message4:style:wordwrap to false.
local message3 is FDDecision:addlabel("Poll ending in: ??s").
    set message3:style:wordwrap to false.


CreateTelemetry().


function CreateTelemetry {

    set bGUI:style:border:h to 10*TScale.
    set bGUI:style:border:v to 10*TScale.
    set bGUI:y to -382*TScale.
    set bGUI:skin:button:border:v to 10*TScale.
    set bGUI:skin:button:border:h to 10*TScale.

    set spaceLabel:style:width to 10*TScale.
    set spaceLabel2:style:width to 8*TScale.

    set data1:style:margin:left to 10*TScale.
    set data1:style:margin:top to 10*TScale.
    set data1:style:width to 230*TScale.
    set data1:style:fontsize to 16*TScale.

    set data2:style:margin:left to 10*TScale.
    set data2:style:width to 115*TScale.
    set data2:style:fontsize to 16*TScale.

    set data25:style:margin:left to 10*TScale.
    set data25:style:width to 115*TScale.
    set data25:style:fontsize to 16*TScale.

    set data3:style:margin:left to 10*TScale.
    set data3:style:width to 115*TScale.
    set data3:style:fontsize to 16*TScale.

    set data35:style:margin:left to 10*TScale.
    set data35:style:width to 115*TScale.
    set data35:style:fontsize to 16*TScale.

    set data4:style:margin:left to 10*TScale.
    set data4:style:width to 230*TScale.
    set data4:style:fontsize to 16*TScale.

    set message0:style:margin:left to 10*TScale.
    set message0:style:margin:top to 15*TScale.
    set message0:style:width to 200*TScale.
    set message0:style:fontsize to 21*TScale.

    set message1:style:margin:left to 10*TScale.
    set message1:style:margin:top to 25*TScale.
    set message1:style:width to 200*TScale.
    set message1:style:fontsize to 21*TScale.

    set Go:style:width to 100*TScale.
    set Go:style:border:h to 10*(TScale^0.6).
    set Go:style:border:v to 10*(TScale^0.6).
    set Go:style:fontsize to 18*TScale.

    set NoGo:style:width to 100*TScale.
    set NoGo:style:border:h to 10*(TScale^0.6).
    set NoGo:style:border:v to 10*(TScale^0.6).
    set NoGo:style:fontsize to 18*TScale.

    set message4:style:margin:left to 10*TScale.
    set message4:style:margin:top to 10*TScale.
    set message4:style:width to 230*TScale.
    set message4:style:fontsize to 16*TScale.

    set message3:style:margin:left to 10*TScale.
    set message3:style:margin:top to 10*TScale.
    set message3:style:width to 200*TScale.
    set message3:style:fontsize to 18*TScale.


    set bTelemetry:style:border:h to 10*TScale.
    set bTelemetry:style:border:v to 10*TScale.
    set bTelemetry:style:padding:v to 0.
    set bTelemetry:style:padding:h to 0.
    set bTelemetry:x to 0.
    set bTelemetry:y to -200*TScale.

    set GDlamp:style:margin:top to 170*TScale.
    set GDlamp:style:margin:left to 0.
    set GDlamp:style:width to 0.
    set GDlamp:style:height to 0.
    set GDlamp:style:overflow:left to -10*TScale.
    set GDlamp:style:overflow:right to 20*TScale.
    set GDlamp:style:overflow:top to 0*TScale.
    set GDlamp:style:overflow:bottom to -25*TScale.

    set overflow to 0.
    set EngBG:style:width to floor(180*TScale).
    set EngBG:style:height to floor(180*TScale).
    set EngBG:style:margin:top to ceiling(12*TScale).
    set EngBG:style:margin:left to 19*TScale.
    set EngBG:style:margin:right to ceiling(20*TScale).
    set EngBG:style:overflow:top to overflow.
    set EngBG:style:overflow:bottom to -overflow.
    set overflow to overflow + floor(192*TScale).
    for engLbl in EngClusterDisplay {
        set engLbl:style:width to floor(180*TScale).
        set engLbl:style:height to floor(180*TScale).
        set engLbl:style:margin:top to ceiling(12*TScale).
        set engLbl:style:margin:left to 19*TScale.
        set engLbl:style:margin:right to ceiling(20*TScale).
        set engLbl:style:overflow:top to overflow.
        set engLbl:style:overflow:bottom to -overflow.
        set overflow to overflow + floor(192*TScale).
    }

    set bSpeed:style:margin:left to 10*TScale.
    set bSpeed:style:margin:top to 14*TScale.
    set bSpeed:style:width to 296*TScale.
    set bSpeed:style:fontsize to 28*TScale.

    set bAltitude:style:margin:left to 10*TScale.
    set bAltitude:style:margin:top to 2*TScale.
    set bAltitude:style:width to 296*TScale.
    set bAltitude:style:fontsize to 28*TScale.

    set bLOXLabel:style:margin:left to 15*TScale.
    set bLOXLabel:style:margin:top to 10*TScale.
    set bLOXLabel:style:width to 60*TScale.
    set bLOXLabel:style:fontsize to 18*TScale.

    set bLOXBorder:style:margin:left to 0*TScale.
    set bLOXBorder:style:margin:top to 18*TScale.
    set bLOXBorder:style:width to 190*TScale.
    set bLOXBorder:style:height to 8*TScale.
    set bLOXBorder:style:border:h to 4*(TScale^0.6).
    set bLOXBorder:style:border:v to 0*TScale.
    set bLOXBorder:style:overflow:left to 0*TScale.
    set bLOXBorder:style:overflow:right to 8*TScale.
    set bLOXBorder:style:overflow:bottom to 1*TScale.

    set bLOXSlider:style:margin:left to 0*TScale.
    set bLOXSlider:style:margin:top to 18*TScale.
    set bLOXSlider:style:width to 0*TScale.
    set bLOXSlider:style:height to 8*TScale.
    set bLOXSlider:style:border:h to 4*(TScale^0.6).
    set bLOXSlider:style:border:v to 0*TScale.
    set bLOXSlider:style:overflow:left to 200*TScale.
    set bLOXSlider:style:overflow:right to 0*TScale.
    set bLOXSlider:style:overflow:bottom to 1*TScale.

    set bLOXNumber:style:padding:left to 0*TScale.
    set bLOXNumber:style:margin:left to 10*TScale.
    set bLOXNumber:style:margin:top to 12*TScale.
    set bLOXNumber:style:width to 20*TScale.
    set bLOXNumber:style:fontsize to 12*TScale.
    set bLOXNumber:style:overflow:left to 80*TScale.
    set bLOXNumber:style:overflow:right to 0*TScale.
    set bLOXNumber:style:overflow:bottom to 0*TScale.

    set bCH4Label:style:margin:left to 15*TScale.
    set bCH4Label:style:margin:top to 4*TScale.
    set bCH4Label:style:width to 60*TScale.
    set bCH4Label:style:fontsize to 18*TScale.

    set bCH4Border:style:margin:left to 0*TScale.
    set bCH4Border:style:margin:top to 13*TScale.
    set bCH4Border:style:width to 190*TScale.
    set bCH4Border:style:height to 8*TScale.
    set bCH4Border:style:border:h to 4*(TScale^0.6).
    set bCH4Border:style:border:v to 0*TScale.
    set bCH4Border:style:overflow:left to 0*TScale.
    set bCH4Border:style:overflow:right to 8*TScale.
    set bCH4Border:style:overflow:bottom to 1*TScale.

    set bCH4Slider:style:margin:left to 0*TScale.
    set bCH4Slider:style:margin:top to 13*TScale.
    set bCH4Slider:style:width to 0*TScale.
    set bCH4Slider:style:height to 8*TScale.
    set bCH4Slider:style:border:h to 4*(TScale^0.6).
    set bCH4Slider:style:border:v to 0*TScale.
    set bCH4Slider:style:overflow:left to 200*TScale.
    set bCH4Slider:style:overflow:right to 0*TScale.
    set bCH4Slider:style:overflow:bottom to 1*TScale.

    set bCH4Number:style:padding:left to 0*TScale.
    set bCH4Number:style:margin:left to 10*TScale.
    set bCH4Number:style:margin:top to 7*TScale.
    set bCH4Number:style:width to 20*TScale.
    set bCH4Number:style:fontsize to 12*TScale.
    set bCH4Number:style:overflow:left to 80*TScale.
    set bCH4Number:style:overflow:right to 0*TScale.
    set bCH4Number:style:overflow:bottom to 0*TScale.

     set bThrust:style:wordwrap to false.
     set bThrust:style:margin:left to 10*TScale.
     set bThrust:style:margin:top to 10*TScale.
     set bThrust:style:width to 150*TScale.
     set bThrust:style:fontsize to 14*TScale.

    set bAttitude:style:margin:left to 20*TScale.
    set bAttitude:style:margin:right to 20*TScale.
    set bAttitude:style:width to 170*TScale.
    set bAttitude:style:height to 170*TScale.
    set bAttitude:style:margin:top to 12*TScale.

    set missionTimeLabel:style:wordwrap to false.
    set missionTimeLabel:style:margin:left to 140*TScale.
    set missionTimeLabel:style:margin:right to 160*TScale.
    set missionTimeLabel:style:margin:top to 60*TScale.
    set missionTimeLabel:style:width to 160*TScale.
    set missionTimeLabel:style:fontsize to 42*TScale.
    set missionTimeLabel:style:align to "center".

    set ClockHeader:style:wordwrap to false.
    set ClockHeader:style:margin:left to 140*TScale.
    set ClockHeader:style:margin:right to 160*TScale.
    set ClockHeader:style:margin:top to 10*TScale.
    set ClockHeader:style:width to 160*TScale.
    set ClockHeader:style:fontsize to 24*TScale.

    set VersionDisplay:x to 0.
    set VersionDisplay:y to 25*TScale.
    set VersionDisplay:style:bg to "".
        set VersionDisplayLabel:style:wordwrap to false.
        set VersionDisplayLabel:style:width to 100*TScale.
        set VersionDisplayLabel:style:fontsize to 12*TScale.

    set shipBackground:style:width to 944*TScale.
}


set Go:onclick to {
    set GD to true.
}.
set NoGo:onclick to {
    set GD to false.
}.

if bodyexists("Earth") {
    if body("Earth"):radius > 1600000 {
        set RSS to true.
        set Planet to "Earth".
        set LaunchSites to lexicon("KSC", "28.549072,-80.655925").
        set offshoreSite to latlng(28.549,-80.5).
        set BoosterHeight to 70.6.
        set LiftingPointToGridFinDist to 4.5.
        set LFBoosterFuelCutOff to 12000.
        if not BoosterSingleEngines set LFBoosterFuelCutOff to 15000.
        if FAR {
            set LngCtrlPID to PIDLOOP(0.35, 0.45, 0.27, -10, 10).
        }
        else {
            set LngCtrlPID to PIDLOOP(0.35, 0.3, 0.27, -10, 10).
        }
        set BoosterGlideDistance to 2800.
        if BoosterSingleEngines set BoosterGlideDistance to BoosterGlideDistance * 1.07.
        set BoosterGlideFactor to 1.05.
        set VelCancelFactor to 1.
        set LngCtrlPID:setpoint to 20.
        set LatCtrlPID to PIDLOOP(0.25, 0.2, 0.15, -5, 5).
        set RollVector to heading(270,0):vector.
        set BoosterReturnMass to 200.
        set BoosterRaptorThrust to 2220.
        set BoosterRaptorThrust3 to 2230.
        if Block3Cluster or BoosterType:contains("Block3") {
            set BoosterRaptorThrust to 2500.
            set BoosterRaptorThrust3 to 2510.
        }
        set Scale to 1.6.
        set CorrFactor to 0.7.
        set PIDFactor to 24.
        set CatchVS to -0.5.
        set FinalDeceleration to 9.
    }
    else {
        set KSRSS to true.
        set Planet to "Earth".
        set LaunchSites to lexicon("KSC", "28.50895,-81.20396").
        set offshoreSite to latlng(28.50895,-80.4).
        set BoosterHeight to 42.2.
        set LiftingPointToGridFinDist to 0.3.
        set LFBoosterFuelCutOff to 900.
        if FAR {
            set LngCtrlPID to PIDLOOP(0.35, 0.3, 0.25, -10, 10).
        }
        else {
            set LngCtrlPID to PIDLOOP(0.35, 0.3, 0.25, -10, 10).
        }
        set BoosterGlideDistance to 1450.
        if BoosterSingleEngines set BoosterGlideDistance to BoosterGlideDistance * 1.24.
        set BoosterGlideFactor to 1.25.
        set VelCancelFactor to 0.4.
        set LngCtrlPID:setpoint to 32.
        set LatCtrlPID to PIDLOOP(0.25, 0.2, 0.1, -5, 5).
        set RollVector to heading(242,0):vector.
        set BoosterReturnMass to 125.
        set BoosterRaptorThrust to 555.
        set BoosterRaptorThrust3 to 555.
        if Block3Cluster or BoosterType:contains("Block3") {
            set BoosterRaptorThrust to 655.
            set BoosterRaptorThrust3 to 660.
        }
        set Scale to 1.
        set CorrFactor to 0.8.
        set PIDFactor to 8.
        set CatchVS to -0.25.
        set FinalDeceleration to 4.
    }
}
else {
    if body("Kerbin"):radius > 1000000 {
        set KSRSS to true.
        set Planet to "Kerbin".
        set LaunchSites to lexicon("KSC", "28.50895,-81.20396").
        set offshoreSite to latlng(28.50895,-80.4).
        if body("Kerbin"):radius < 1500001 {
            set RESCALE to true.
            set LaunchSites to lexicon("KSC", "-0.0970,-74.5833").
            set offshoreSite to latlng(-0.09,-74.3).
        }
        set BoosterHeight to 42.2.
        set LiftingPointToGridFinDist to 0.3.
        set LFBoosterFuelCutOff to 3000.
        if FAR {
            set LngCtrlPID to PIDLOOP(0.35, 0.3, 0.25, -10, 10).
        }
        else {
            set LngCtrlPID to PIDLOOP(0.35, 0.3, 0.25, -10, 10).
        }
        set BoosterGlideDistance to 1400.
        if BoosterSingleEngines set BoosterGlideDistance to BoosterGlideDistance * 1.24.
        set BoosterGlideFactor to 1.25.
        set VelCancelFactor to 0.4.
        set LngCtrlPID:setpoint to 32.
        set LatCtrlPID to PIDLOOP(0.25, 0.2, 0.15, -5, 5).
        set RollVector to heading(242,0):vector.
        set BoosterReturnMass to 125.
        set BoosterRaptorThrust to 555.
        set BoosterRaptorThrust3 to 555.
        if Block3Cluster or BoosterType:contains("Block3") {
            set BoosterRaptorThrust to 655.
            set BoosterRaptorThrust3 to 660.
        }
        set Scale to 1.
        set CorrFactor to 0.8.
        set PIDFactor to 8.
        set CatchVS to -0.4.
        set FinalDeceleration to 4.
    }
    else {
        set STOCK to true.
        set Planet to "Kerbin".
        set LaunchSites to lexicon("KSC", "-0.0972,-74.5577", "Dessert", "-6.5604,-143.95", "Woomerang", "45.2896,136.11", "Baikerbanur", "20.6635,-146.4210").
        set offshoreSite to latlng(-0.097,-73).
        set BoosterHeight to 42.2.
        set LiftingPointToGridFinDist to 0.3.
        set LFBoosterFuelCutOff to 2750.
        if FAR {
            set LngCtrlPID to PIDLOOP(0.35, 0.28, 0.36, -10, 10).
        }
        else {
            set LngCtrlPID to PIDLOOP(0.35, 0.28, 0.36, -10, 10).
        }
        set BoosterGlideDistance to 1040.
        if BoosterSingleEngines set BoosterGlideDistance to BoosterGlideDistance * 1.25.
        set BoosterGlideFactor to 1.15.
        set VelCancelFactor to 0.3.
        set LngCtrlPID:setpoint to 50.
        set LatCtrlPID to PIDLOOP(0.25, 0.15, 0.15, -5, 5).
        set RollVector to heading(270,0):vector.
        set BoosterReturnMass to 125.
        set BoosterRaptorThrust to 555.
        set BoosterRaptorThrust3 to 555.
        if Block3Cluster or BoosterType:contains("Block3") {
            set BoosterRaptorThrust to 655.
            set BoosterRaptorThrust3 to 660.
        }
        set Scale to 1.
        set CorrFactor to 0.95.
        set PIDFactor to 8.
        set CatchVS to -0.5.
        set FinalDeceleration to 6.5.
    }
}

for res in bCH4Tank:resources {
    if res:name = "LqdMethane" {
        set LFBoosterFuelCutOff to LFBoosterFuelCutOff * 5.310536.
    }
}

set v2 to up:vector.
set t2 to 0.
set DragDecel to 0.

if BoosterSingleEngines set LFBoosterFuelCutOff to LFBoosterFuelCutOff * 1.25.

if BoosterType:contains("Block3") {
    set LFBoosterFuelCutOff to LFBoosterFuelCutOff * 1.25.
    set BoosterHeight to 45.4*Scale.
    if FNBBooster set LngCtrlPID:setpoint to LngCtrlPID:setpoint*0.55.
    else set LngCtrlPID:setpoint to LngCtrlPID:setpoint*1.1*Scale.
    set maxAoA to 17.
    if RSS {
        LandingNumbersReal().
    }
    else set BoosterGlideDistance to BoosterGlideDistance * 1.8.
    set Block3PollTime to 10.
    set BoosterGlideFactor to BoosterGlideFactor * 0.85.
} else 
    set Block3PollTime to 0.
if FNBBooster {
    set BoosterGlideFactor to BoosterGlideFactor * 0.85.
} 
if FNBBooster and not BoosterType:contains("Block3") {
    set LFBoosterFuelCutOff to LFBoosterFuelCutOff * 0.9.
    set BoosterGlideDistance to BoosterGlideDistance * 1.25.
}

set LandingReserveUnits to 10500.
set LFBoosterFuelCutOff to LandingReserveUnits.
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
set Land5EnginesOnly to true.
set maxRoll to 5.
set maxAoA to 12.
if BoosterType:contains("Block3") set maxAoA to 17.

set BoosterDockingHeight to 29.8*Scale.
set maxstabengage to 80 * Scale.
set maxpusherengage to 0.33*Scale.

set MZHeight to 70*Scale.

set BoosterDockingHeight to 32.6*Scale.
if RSS set BoosterDockingHeight to BoosterDockingHeight + 0.65.
set maxstabengage to 100 * Scale.
set maxpusherengage to 0.3*Scale.

if BoosterSingleEngines set IgnitionTime to 0.64.
else set IgnitionTime to 0.69.

if not ship:status = "FLYING" and not ship:status = "SUB_ORBITAL" or ship:status = "PRELAUNCH" set landingzone to ship:geoposition.
else if vAng(GSVec,vCrs(north:vector,up:vector)) < 90 and vAng(GSVec,north:vector) < 90 and addons:tr:hasimpact set landingzone to 
    latlng(addons:tr:impactpos:lat + min(ship:altitude/(33000*Scale),1) * vxcl(vCrs(north:vector,up:vector),GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius),
            addons:tr:impactpos:lng - min(ship:altitude/(33000*Scale),1) * vxcl(north:vector,GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius)).
else if vAng(GSVec,vCrs(north:vector,up:vector)) < 90 and vAng(GSVec,north:vector) > 90 and addons:tr:hasimpact set landingzone to 
    latlng(addons:tr:impactpos:lat - min(ship:altitude/(33000*Scale),1) * vxcl(vCrs(north:vector,up:vector),GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius),
            addons:tr:impactpos:lng - min(ship:altitude/(33000*Scale),1) * vxcl(north:vector,GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius)).
else if vAng(GSVec,vCrs(north:vector,up:vector)) > 90 and vAng(GSVec,north:vector) < 90 and addons:tr:hasimpact set landingzone to 
    latlng(addons:tr:impactpos:lat - min(ship:altitude/(33000*Scale),1) * vxcl(vCrs(north:vector,up:vector),GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius),
            addons:tr:impactpos:lng + min(ship:altitude/(33000*Scale),1) * vxcl(north:vector,GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius)).
else if addons:tr:hasimpact set landingzone to 
    latlng(addons:tr:impactpos:lat + min(ship:altitude/(33000*Scale),1) * vxcl(vCrs(north:vector,up:vector),GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius),
            addons:tr:impactpos:lng + min(ship:altitude/(33000*Scale),1) * vxcl(north:vector,GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius)).
else set landingzone to ship:geoposition.

set TgtLandingzone to landingzone.


SetGridFinAuthority(36).
DeactivateGridFins().

if exists("0:/BoosterFlightData.csv") {
    deletepath("0:/BoosterFlightData.csv").
}

clearscreen.
print "Booster Nominal Operation, awaiting command..".

print ShipType + "-Ship + " + HSRType + "-HSR + " + BoosterType + "-Booster ".
print "--> RandomFlipDir:" + RandomFlip.

set OnceShipName to false.
set ShipConnectedToBooster to true.
set ConnectedMessage to false.
set PreDockPos to false.
set TelemetryTimer to time:seconds.
set dbactive to false.


on ag10 {
    set GD to true.
    set GDlamp:style:bg to "starship_img/telemetry_fuel".
    return true.
} 
on ag9 {
    set GD to false.
    set GDlamp:style:bg to "starship_img/telemetry_fuel_bg".
    return true.
} 

on ag8 {
    if not BoostBackComplete set HSRJet to false.
    set message0:text to message0:text + "  <size=10>NoHSRjet</size>".
    return true.
} 

on ag5 {
    if not BoosterStaticFireRunning and not ShipConnectedToBooster and ship:partstitled("Starship Orbital Launch Mount"):length > 0 {
        set ship:partstitled("Starship Orbital Launch Mount")[0]:getmodule("kOSProcessor"):volume:name to "OrbitalLaunchMount".
        BoosterStaticFire().
    }
    wait 0.
    return true.
}

wait 0.

if BoosterSingleEngines {
    for gimbalEng in BoosterSingleEnginesRC {
        if gimbalEng:hassuffix("activate") gimbalEng:getmodule("ModuleGimbal"):SetField("gimbal limit", 85/Scale).
    }
}
else if FNBBooster {
    if Block3Cluster Mid2GimbMod:SetField("gimbal limit", 65).
    MidGimbMod:SetField("gimbal limit", 65).
    CtrGimbMod:SetField("gimbal limit", 65).
}
else {
    if Block3Cluster Mid2GimbMod:SetField("gimbal limit", 80/Scale).
    MidGimbMod:SetField("gimbal limit", 80/Scale).
    CtrGimbMod:SetField("gimbal limit", 85/Scale).
}
set MaxQ to false.
set Hotstaging to false.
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
when MaxQ then {
    set ClockHeader:text to "Max Q".
    set MaxQTime to time:seconds.
    when MaxQTime + 4 < time:seconds then set ClockHeader:text to MissionName.
}
when Hotstaging then {
    set ClockHeader:text to "Hotstaging".
    set HotstagingTime to time:seconds.
    when HotstagingTime + 5 < time:seconds then set ClockHeader:text to MissionName.
} 
when SECO then {
    set ClockHeader:text to "SECO".
    set SECOTime to time:seconds.
    when SECOTime + 4 < time:seconds then set ClockHeader:text to MissionName.
} 

wait 0.1.

until False {
    if SHIP:PARTSNAMED("SEP.23.SHIP.BODY"):LENGTH = 0 and SHIP:PARTSNAMED("SEP.23.SHIP.BODY.EXP"):LENGTH = 0 and SHIP:PARTSNAMED("SEP.24.SHIP.CORE"):LENGTH = 0 and SHIP:PARTSNAMED("SEP.24.SHIP.CORE.EXP"):LENGTH = 0 and SHIP:PARTSNAMED("SEP.23.SHIP.DEPOT"):LENGTH = 0 and SHIP:PARTSNAMED("BLOCK-2.MAIN.TANK"):LENGTH = 0 and ship:partsnamed("FNB.BL2.LOX"):length = 0 and ship:partsnamed("FNB.BL3.LOX"):length = 0 and ship:partsnamed("SEP.25.SHIP.CORE"):length = 0 and not ConnectedMessage {
        set ShipConnectedToBooster to false.
    } 
    else {
        set ShipConnectedToBooster to true.
    }
    if not OnceShipName {
        set starship to ship:name.
        set OnceShipName to true.
    }
    if not UseOverlay bTelemetry:show().
    if ShipConnectedToBooster = "false" and not (ship:status = "LANDED") and altitude > 10000 {
        Boostback().
    }
    if RecoveryEnabled and alt:radar < 150 and alt:radar > 20 and ship:mass - ship:drymass < 60 and not TowerOnShip()  and not (LandSomewhereElse) {
        if homeconnection:isconnected {
            if exists("0:/settings.json") {
                set L to readjson("0:/settings.json").
                if L:haskey("Auto-Stack") {
                    if L["Auto-Stack"] = true {
                        setLandingZone().
                        setTargetOLM().
                        if not PreDockPos {
                            AfterLandingTowerOperations().
                        } else {
                            BoosterDocking().
                        }

                    }
                }
            }
        }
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
    IF RECEIVED:CONTENT = "Boostback" {
        print RandomFlip.
        Boostback().
    } else if RECEIVED:CONTENT = "HSRJet"{
        set HSRJet to true.
    } 
    else if RECEIVED:CONTENT = "NoHSRJet" {
        set HSRJet to false.
    }
    else if command = "Arms" {
        set oldArms to MesParameter.
        if oldArms print "Old Arms".
        else print "New Arms".
    }
    else if RECEIVED:CONTENT = "Depot" {
        set Depot to true.
    }
    else if RECEIVED:CONTENT = "ShipDetected" {
        set ConnectedMessage to true.
    }
    else if RECEIVED:CONTENT = "Countdown" {
        set missionTimer to time:seconds.
        set missionTimer to missionTimer + TMinusCountdown.
    }
    else if command = "ScaleT" {
        bTelemetry:hide().
        set TScale to MesParameter:toscalar.
        CreateTelemetry().
        wait 0.2.
        reboot.
        bTelemetry:show().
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
    else if command = "MissionName" {
        set MissionName to MesParameter.
        set ClockHeader:text to MissionName.
    }
    else if RECEIVED:CONTENT = "Hotstaging" {
        set Hotstaging to true.
    }
    else if RECEIVED:CONTENT = "SECO" {
        set SECO to true.
    }
    else if command = "TMinusCountdown" {
        set TMinusCountdown to MesParameter:toscalar.
    }
    else if command = "Bl3LndProf" {
        if BoosterType:contains("Block3") set Bl3LndProf to true.
        else if MesParameter = "true" set Bl3LndProf to true.
        else set Bl3LndProf to false.
    }
    else if RECEIVED:content = "StaticFire" {
        if not BoosterStaticFireRunning and ship:partstitled("Starship Orbital Launch Mount"):length > 0 {
            set ship:partstitled("Starship Orbital Launch Mount")[0]:getmodule("kOSProcessor"):volume:name to "OrbitalLaunchMount".
            BoosterStaticFire().
        }
        sendMessage(processor(volume("Starship")),"bStaticFireFinished").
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
    wait until SHIP:PARTSNAMED("SEP.23.SHIP.BODY"):LENGTH = 0 and SHIP:PARTSNAMED("SEP.23.SHIP.BODY.EXP"):LENGTH = 0 and SHIP:PARTSNAMED("SEP.24.SHIP.CORE"):LENGTH = 0 and SHIP:PARTSNAMED("SEP.24.SHIP.CORE.EXP"):LENGTH = 0 and SHIP:PARTSNAMED("SEP.23.SHIP.DEPOT"):LENGTH = 0 and ship:partsnamed("FNB.BL2.LOX"):length = 0 and ship:partsnamed("FNB.BL3.LOX"):length = 0 and ship:partsnamed("SEP.25.SHIP.CORE"):length = 0.
    wait 0.001.
    set SeparationTime to time:seconds.
    set ShipConnectedToBooster to false.
    set ConnectedMessage to false.
    if SinglePartBooster BoosterCore:shutdown.
    else for vent in DumpVents if not vent:istype("Boolean") vent:doaction("shutdown engine", true).
    set config:ipu to 1500.
    rcs off.
    set steeringmanager:maxstoppingtime to 2.
    set bAttitude:style:bg to "starship_img/booster".
    set steeringManager:pitchpid:kd to 0.5.
    set steeringManager:yawpid:kd to 0.5.

    set HighLandingBurn to false.

    if RandomFlip set targetAp to ship:apoapsis - 200*Scale.
    else set targetAp to ship:apoapsis + 800*(Scale^1.5).

    if STOCK and not Bl3LndProf set BoosterGlideDistance to BoosterGlideDistance * 0.94.


    setLandingZone().
    setTargetOLM().

    set ApproachUPVector to (landingzone:position - body:position):normalized.
    set ApproachVector to vxcl(up:vector, landingzone:position - ship:position):normalized.
    set ErrorVector to vxcl(up:vector, ship:position - landingzone:position).

    SteeringCorrections().

    if not BoosterType:contains("Block3") and SinglePartBooster BoosterCore:controlfrom().
    if BoosterType:contains("Block3")
        set Bl3LndProf to true.
    if HSRJet set RadarAltOffset to BoosterHeight * 0.6.
    else set RadarAltOffset to BoosterHeight.
}


function FlipPrepare {
    set rebooted to false.
    if ship:partsnamed(HSRpartname):length = 0 and not BoosterType:contains("Block3") {
        set Block1HSR to true.
        set HSRJet to true.
    }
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
        lock steering to FlipPitchDir.
        set FlipRampActive to true.
    }
    else unlock steering.
    set ship:name to "Booster".
    wait 0.
    rcs on.
    lock throttle to 0.66.
    if not BoosterType:contains("Block3") when time:seconds > SeparationTime + 0.5 then {lock throttle to 0.95.}
    if BoosterType:contains("Block3") when time:seconds > SeparationTime + 0.3 then {lock throttle to 0.92.}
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
    set CurrentTime to time:seconds.
    set kuniverse:timewarp:warp to 0.
    SetRcsLimit(100).
    if not BoosterSingleEngines MidGimbMod:SetField("gimbal limit", 90).
    if not BoosterSingleEngines MidGimbMod:doaction("free gimbal", true).
    if not BoosterSingleEngines CtrGimbMod:SetField("gimbal limit", 100).
    if not BoosterSingleEngines and Block3Cluster Mid2GimbMod:SetField("gimbal limit", 90).
    if not BoosterSingleEngines and Block3Cluster Mid2GimbMod:doaction("free gimbal", true).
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

    if not BoosterType:contains("Block3") { 
        when time:seconds > flipStartTime + FlipTime*0.8 and verticalspeed > 0 then {
            lock throttle to 0.6.
            wait 0.01.
            if BoosterSingleEngines {
                set x to 1.
                until x > 3 {
                    if BoosterSingleEnginesRC[x-1]:hassuffix("activate") set BoosterSingleEnginesRC[x-1]:gimbal:lock to false.
                    if BoosterSingleEnginesRC[x-1]:hassuffix("activate") BoosterSingleEnginesRC[x-1]:getmodule("ModuleGimbal"):SetField("gimbal limit", 50).
                    set x to x + 1.
                }
                set tEngStart to time:seconds.
                if random() < BBIgn/100 if BoosterSingleEnginesRC[3]:hassuffix("activate") BoosterSingleEnginesRC[3]:activate.
                if random() < BBIgn/100 if BoosterSingleEnginesRC[8]:hassuffix("activate") BoosterSingleEnginesRC[8]:activate.
                when time:seconds - tEngStart > 0.24 then {
                    if random() < BBIgn/100 if BoosterSingleEnginesRC[4]:hassuffix("activate") BoosterSingleEnginesRC[4]:activate.
                    if random() < 0.98*BBIgn/100 if BoosterSingleEnginesRC[9]:hassuffix("activate") BoosterSingleEnginesRC[9]:activate.
                    when time:seconds - tEngStart > 0.48 then {
                        if random() < 0.98*BBIgn/100 if BoosterSingleEnginesRC[6]:hassuffix("activate") BoosterSingleEnginesRC[6]:activate.
                        if random() < BBIgn/100 if BoosterSingleEnginesRC[11]:hassuffix("activate") BoosterSingleEnginesRC[11]:activate.
                        when time:seconds - tEngStart > 0.72 then {
                            if random() < 0.98*BBIgn/100 if BoosterSingleEnginesRC[7]:hassuffix("activate") BoosterSingleEnginesRC[7]:activate.
                            if random() < BBIgn/100 if BoosterSingleEnginesRC[12]:hassuffix("activate") BoosterSingleEnginesRC[12]:activate.
                            when time:seconds - tEngStart > 0.96 then {
                                if random() < BBIgn/100 if BoosterSingleEnginesRC[5]:hassuffix("activate") BoosterSingleEnginesRC[5]:activate.
                                if random() < 0.98*BBIgn/100 if BoosterSingleEnginesRC[10]:hassuffix("activate") BoosterSingleEnginesRC[10]:activate.
                                set EC to true.
                            }
                        }
                    }
                }
            }
            else {
                if Block3Cluster Mid2GimbMod:SetField("gimbal limit", 90).
                MidGimbMod:SetField("gimbal limit", 90).
                MidGimbMod:doaction("free gimbal", true).
                if Block3Cluster Mid2GimbMod:doaction("free gimbal", true).
                if BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):hasfield("Mode") {
                    set Mode to BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):getfield("Mode").
                }
                if Mode = "Middle Inner" or Mode = "Raptor_3_Inner" or Mode = "Inner" {} else {
                    BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):DOACTION("previous engine mode", true).
                    wait 0.
                    if BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):hasfield("Mode") {
                        set Mode to BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):getfield("Mode").
                    }
                    if Mode = "Raptor_3_2Inner" or Mode = "2Inner" BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):DOACTION("previous engine mode", true).
                }
            }
        }
    }
    else {
        set MidStageDone to false.
        when (FlipRampActive and FlipTotalAngle > 0 and FlipCmdAngle > FlipTotalAngle * 0.3)
             or time:seconds > flipStartTime + 9 then {
            if not MidStageDone and not BoosterSingleEngines {
                set MidStageDone to true.
                if BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):hasfield("Mode") {
                    set Mode to BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):getfield("Mode").
                    if Mode = "2Inner" or Mode = "MiddleTwo" or Mode = "Middle Two" or Mode = "Raptor_3_2Inner" {
                        MidGimbMod:SetField("gimbal limit", 90).
                        MidGimbMod:doaction("free gimbal", true).
                        if Block3Cluster Mid2GimbMod:SetField("gimbal limit", 90).
                        if Block3Cluster Mid2GimbMod:doaction("free gimbal", true).
                        BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):DOACTION("previous engine mode", true).
                    }
                }
            }
        }

        when vAng(facing:forevector, vxcl(up:vector, -ErrorVector)) < FullThrustAngle or time:seconds > flipStartTime + 22 then {
            if BoosterSingleEngines {
                set tEngStart to time:seconds.
                for eng in BoosterSingleEnginesRC if eng:hassuffix("activate") eng:activate.
                when time:seconds - tEngStart > 0.8 then {
                    if random() < BBIgn/100 if BoosterSingleEnginesRB[0]:hassuffix("activate") BoosterSingleEnginesRB[0]:activate.
                    if random() < BBIgn/100 if BoosterSingleEnginesRB[2]:hassuffix("activate") BoosterSingleEnginesRB[2]:activate.
                    if random() < BBIgn/100 if BoosterSingleEnginesRB[4]:hassuffix("activate") BoosterSingleEnginesRB[4]:activate.
                    if random() < BBIgn/100 if BoosterSingleEnginesRB[6]:hassuffix("activate") BoosterSingleEnginesRB[6]:activate.
                    if random() < BBIgn/100 if BoosterSingleEnginesRB[8]:hassuffix("activate") BoosterSingleEnginesRB[8]:activate.
                    if random() < BBIgn/100 if BoosterSingleEnginesRB[10]:hassuffix("activate") BoosterSingleEnginesRB[10]:activate.
                    if random() < BBIgn/100 if BoosterSingleEnginesRB[12]:hassuffix("activate") BoosterSingleEnginesRB[12]:activate.
                    if random() < BBIgn/100 if BoosterSingleEnginesRB[14]:hassuffix("activate") BoosterSingleEnginesRB[14]:activate.
                    if random() < BBIgn/100 if BoosterSingleEnginesRB[16]:hassuffix("activate") BoosterSingleEnginesRB[16]:activate.
                    if random() < BBIgn/100 if BoosterSingleEnginesRB[18]:hassuffix("activate") BoosterSingleEnginesRB[18]:activate.
                    when time:seconds - tEngStart > 1.2 then {
                        if random() < BBIgn/100 if BoosterSingleEnginesRB[1]:hassuffix("activate") BoosterSingleEnginesRB[1]:activate.
                        if random() < BBIgn/100 if BoosterSingleEnginesRB[3]:hassuffix("activate") BoosterSingleEnginesRB[3]:activate.
                        if random() < BBIgn/100 if BoosterSingleEnginesRB[5]:hassuffix("activate") BoosterSingleEnginesRB[5]:activate.
                        if random() < BBIgn/100 if BoosterSingleEnginesRB[7]:hassuffix("activate") BoosterSingleEnginesRB[7]:activate.
                        if random() < BBIgn/100 if BoosterSingleEnginesRB[9]:hassuffix("activate") BoosterSingleEnginesRB[9]:activate.
                        if random() < BBIgn/100 if BoosterSingleEnginesRB[11]:hassuffix("activate") BoosterSingleEnginesRB[11]:activate.
                        if random() < BBIgn/100 if BoosterSingleEnginesRB[13]:hassuffix("activate") BoosterSingleEnginesRB[13]:activate.
                        if random() < BBIgn/100 if BoosterSingleEnginesRB[15]:hassuffix("activate") BoosterSingleEnginesRB[15]:activate.
                        if random() < BBIgn/100 if BoosterSingleEnginesRB[17]:hassuffix("activate") BoosterSingleEnginesRB[17]:activate.
                        if random() < BBIgn/100 if BoosterSingleEnginesRB[19]:hassuffix("activate") BoosterSingleEnginesRB[19]:activate.
                    }
                }
            }
            else {
                if Block3Cluster Mid2GimbMod:SetField("gimbal limit", 90).
                MidGimbMod:SetField("gimbal limit", 90).
                MidGimbMod:doaction("free gimbal", true).
                set tEngStart to time:seconds.
                BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):DOACTION("previous engine mode", true).
                when time:seconds - tEngStart > 0.95 then {
                    set Mode to "".
                    if BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):hasfield("Mode") {
                        set Mode to BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):getfield("Mode").
                    }
                    if Mode = "All Engines" or Mode = "All" or Mode = "Outer Twenty" or Mode = "OuterTwenty" {}
                    else BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):DOACTION("previous engine mode", true).
                }
            }
            when ship:groundspeed < 120 then {
                if BoosterSingleEngines {
                    set tEngStop to time:seconds.
                    if random() < BBIgn/100 if BoosterSingleEnginesRB[0]:hassuffix("activate") BoosterSingleEnginesRB[0]:shutdown.
                    if random() < BBIgn/100 if BoosterSingleEnginesRB[2]:hassuffix("activate") BoosterSingleEnginesRB[2]:shutdown.
                    if random() < BBIgn/100 if BoosterSingleEnginesRB[4]:hassuffix("activate") BoosterSingleEnginesRB[4]:shutdown.
                    if random() < BBIgn/100 if BoosterSingleEnginesRB[6]:hassuffix("activate") BoosterSingleEnginesRB[6]:shutdown.
                    if random() < BBIgn/100 if BoosterSingleEnginesRB[8]:hassuffix("activate") BoosterSingleEnginesRB[8]:shutdown.
                    if random() < BBIgn/100 if BoosterSingleEnginesRB[10]:hassuffix("activate") BoosterSingleEnginesRB[10]:shutdown.
                    if random() < BBIgn/100 if BoosterSingleEnginesRB[12]:hassuffix("activate") BoosterSingleEnginesRB[12]:shutdown.
                    if random() < BBIgn/100 if BoosterSingleEnginesRB[14]:hassuffix("activate") BoosterSingleEnginesRB[14]:shutdown.
                    if random() < BBIgn/100 if BoosterSingleEnginesRB[16]:hassuffix("activate") BoosterSingleEnginesRB[16]:shutdown.
                    if random() < BBIgn/100 if BoosterSingleEnginesRB[18]:hassuffix("activate") BoosterSingleEnginesRB[18]:shutdown.
                    when time:seconds - tEngStop > 0.3 then {
                        if random() < BBIgn/100 if BoosterSingleEnginesRB[1]:hassuffix("activate") BoosterSingleEnginesRB[1]:shutdown.
                        if random() < BBIgn/100 if BoosterSingleEnginesRB[3]:hassuffix("activate") BoosterSingleEnginesRB[3]:shutdown.
                        if random() < BBIgn/100 if BoosterSingleEnginesRB[5]:hassuffix("activate") BoosterSingleEnginesRB[5]:shutdown.
                        if random() < BBIgn/100 if BoosterSingleEnginesRB[7]:hassuffix("activate") BoosterSingleEnginesRB[7]:shutdown.
                        if random() < BBIgn/100 if BoosterSingleEnginesRB[9]:hassuffix("activate") BoosterSingleEnginesRB[9]:shutdown.
                        if random() < BBIgn/100 if BoosterSingleEnginesRB[11]:hassuffix("activate") BoosterSingleEnginesRB[11]:shutdown.
                        if random() < BBIgn/100 if BoosterSingleEnginesRB[13]:hassuffix("activate") BoosterSingleEnginesRB[13]:shutdown.
                        if random() < BBIgn/100 if BoosterSingleEnginesRB[15]:hassuffix("activate") BoosterSingleEnginesRB[15]:shutdown.
                        if random() < BBIgn/100 if BoosterSingleEnginesRB[17]:hassuffix("activate") BoosterSingleEnginesRB[17]:shutdown.
                        if random() < BBIgn/100 if BoosterSingleEnginesRB[19]:hassuffix("activate") BoosterSingleEnginesRB[19]:shutdown.
                        for eng in BoosterSingleEnginesRB if eng:hassuffix("activate") eng:shutdown.
                    }
                }
                else {
                    BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):DOACTION("next engine mode", true).
                }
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
        if not fullAuto Go:hide().
        set NoGo:text to "<color=red>ABORT</color>".
        if not GfC and not fullAuto {
            NoGo:hide().
        }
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
        if ErrorVector = v(0,0,0) and not FailureMessage and time:seconds > flipStartTime + 1 {
            set FailureMessage to true.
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
        set SteeringVectorBoostback to lookdirup(vxcl(up:vector, -ErrorVector), -up:vector * angleAxis(0,facing:forevector)).
        if kuniverse:timewarp:warp > 1 and LngError < -14000*Scale {set kuniverse:timewarp:warp to 1.}
        else if kuniverse:timewarp:warp > 0 and LngError > -14000*Scale {set kuniverse:timewarp:warp to 0.}
        PollUpdate().
        SetBoosterActive().
        wait 0.05.
    }

    if BoosterSingleEngines
        if missingCount > 1 
            set HighLandingBurn to true.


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
        BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):DOACTION("next engine mode", true).
        MidGimbMod:doaction("lock gimbal", true).
        wait 0.
        if Block3Cluster {
            Mid2GimbMod:doaction("lock gimbal", true).
            BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):DOACTION("next engine mode", true).
        }
    }
    if SinglePartBooster BoosterCore:shutdown.
    else for vent in DumpVents if not vent:istype("Boolean") vent:doaction("shutdown engine", true).
    set steeringManager:rolltorquefactor to 2.
    if HSRType:contains("Block3") set HSRJet to false.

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
        set SteeringVectorBoostback to lookdirup(vxcl(up:vector, -ErrorVector), -up:vector * angleAxis(0,facing:forevector)).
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
        HUDTEXT("GO for Catch, HSR-Jettison", 8, 2, 20, green, false).
        if not KSRSS and not RSS {
            set LngCtrlPID:setpoint to LngCtrlPID:setpoint + 15.
        } else {
            set LngCtrlPID:setpoint to LngCtrlPID:setpoint + 12.
        }
    } else if GfC and not HSRJet {
        HUDTEXT("GO for Catch, NO HSR-Jettison", 8, 2, 20, green, false).
        if not KSRSS and not RSS {
            set LngCtrlPID:setpoint to LngCtrlPID:setpoint + 10.
        } else {
            set LngCtrlPID:setpoint to LngCtrlPID:setpoint + 8.
        }
    } else if not GfC and HSRJet {
        if WobblyBooster {HUDTEXT("Wobbly Booster Detected", 8, 2, 20, red, false).}
        HUDTEXT("Booster offshore divert, HSR-Jettison", 8, 2, 20, yellow, false).
        set offshoreDivert to true.
    } else if not GfC and not HSRJet {
        if WobblyBooster {HUDTEXT("Wobbly Booster Detected", 8, 2, 20, red, false).}
        HUDTEXT("Booster offshore divert, NO HSR-Jettison", 8, 2, 20, yellow, false).
        set offshoreDivert to true.
    }

    if offshoreDivert and highSplash
        lock RadarAlt to alt:radar - RadarAltOffset - MZHeight.


    if not BoosterSingleEngines and Bl3LndProf and not BoosterType:contains("Block3") set Bl3LndProf to false.


    if GfC {
        when not GfC then {
            if RadarAlt < 6000 {}
            else {
                set cAbort to true.
                set landingzone to offshoreSite.
                addons:tr:settarget(landingzone).
                NoGo:hide().
                if RadarAlt > 18000 {HUDTEXT("Booster offshore divert", 10, 2, 20, red, false).}
                set ApproachUPVector to (landingzone:position - body:position):normalized.
                set ApproachVector to vxcl(up:vector, landingzone:position - ship:position):normalized.
                if (ErrorVector:mag < BoosterGlideDistance or ErrorVector:mag > 1.8*BoosterGlideDistance) and not GfC {
                    if vAng(GSVec,vCrs(north:vector,up:vector)) < 90 and vAng(GSVec,north:vector) < 90 set landingzone to 
                        latlng(addons:tr:impactpos:lat + min(ship:altitude/(33000*Scale),1) * vxcl(vCrs(north:vector,up:vector),GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius),
                                addons:tr:impactpos:lng - min(ship:altitude/(33000*Scale),1) * vxcl(north:vector,GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius)).
                    else if vAng(GSVec,vCrs(north:vector,up:vector)) < 90 and vAng(GSVec,north:vector) > 90 set landingzone to 
                        latlng(addons:tr:impactpos:lat - min(ship:altitude/(33000*Scale),1) * vxcl(vCrs(north:vector,up:vector),GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius),
                                addons:tr:impactpos:lng - min(ship:altitude/(33000*Scale),1) * vxcl(north:vector,GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius)).
                    else if vAng(GSVec,vCrs(north:vector,up:vector)) > 90 and vAng(GSVec,north:vector) < 90 set landingzone to 
                        latlng(addons:tr:impactpos:lat - min(ship:altitude/(33000*Scale),1) * vxcl(vCrs(north:vector,up:vector),GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius),
                                addons:tr:impactpos:lng + min(ship:altitude/(33000*Scale),1) * vxcl(north:vector,GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius)).
                    else set landingzone to 
                        latlng(addons:tr:impactpos:lat + min(ship:altitude/(33000*Scale),1) * vxcl(vCrs(north:vector,up:vector),GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius),
                                addons:tr:impactpos:lng + min(ship:altitude/(33000*Scale),1) * vxcl(north:vector,GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius)).
                    addons:tr:settarget(landingzone).
                }
            }
        }
    } else {
        set landingzone to offshoreSite.
        addons:tr:settarget(landingzone).
        NoGo:hide().
        SteeringCorrections().
        if ErrorVector:mag < BoosterGlideDistance {
            if vAng(GSVec,vCrs(north:vector,up:vector)) < 90 and vAng(GSVec,north:vector) < 90 set landingzone to 
                latlng(addons:tr:impactpos:lat + min(ship:altitude/(33000*Scale),1) * vxcl(vCrs(north:vector,up:vector),GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius),
                        addons:tr:impactpos:lng - min(ship:altitude/(33000*Scale),1) * vxcl(north:vector,GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius)).
            else if vAng(GSVec,vCrs(north:vector,up:vector)) < 90 and vAng(GSVec,north:vector) > 90 set landingzone to 
                latlng(addons:tr:impactpos:lat - min(ship:altitude/(33000*Scale),1) * vxcl(vCrs(north:vector,up:vector),GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius),
                        addons:tr:impactpos:lng - min(ship:altitude/(33000*Scale),1) * vxcl(north:vector,GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius)).
            else if vAng(GSVec,vCrs(north:vector,up:vector)) > 90 and vAng(GSVec,north:vector) < 90 set landingzone to 
                latlng(addons:tr:impactpos:lat - min(ship:altitude/(33000*Scale),1) * vxcl(vCrs(north:vector,up:vector),GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius),
                        addons:tr:impactpos:lng + min(ship:altitude/(33000*Scale),1) * vxcl(north:vector,GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius)).
            else set landingzone to 
                latlng(addons:tr:impactpos:lat + min(ship:altitude/(33000*Scale),1) * vxcl(vCrs(north:vector,up:vector),GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius),
                        addons:tr:impactpos:lng + min(ship:altitude/(33000*Scale),1) * vxcl(north:vector,GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius)).
            addons:tr:settarget(landingzone).
        }
    }

    if (abs(LngError - LngCtrlPID:setpoint) > BoosterGlideDistance) and not GfC {
        set landingzone to addons:tr:IMPACTPOS.
        if ErrorVector:mag < 2*BoosterGlideDistance {
            if vAng(GSVec,vCrs(north:vector,up:vector)) < 90 and vAng(GSVec,north:vector) < 90 set landingzone to 
                latlng(addons:tr:impactpos:lat + min(ship:altitude/(33000*Scale),1) * vxcl(vCrs(north:vector,up:vector),GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius),
                        addons:tr:impactpos:lng - min(ship:altitude/(33000*Scale),1) * vxcl(north:vector,GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius)).
            else if vAng(GSVec,vCrs(north:vector,up:vector)) < 90 and vAng(GSVec,north:vector) > 90 set landingzone to 
                latlng(addons:tr:impactpos:lat - min(ship:altitude/(33000*Scale),1) * vxcl(vCrs(north:vector,up:vector),GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius),
                        addons:tr:impactpos:lng - min(ship:altitude/(33000*Scale),1) * vxcl(north:vector,GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius)).
            else if vAng(GSVec,vCrs(north:vector,up:vector)) > 90 and vAng(GSVec,north:vector) < 90 set landingzone to 
                latlng(addons:tr:impactpos:lat - min(ship:altitude/(33000*Scale),1) * vxcl(vCrs(north:vector,up:vector),GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius),
                        addons:tr:impactpos:lng + min(ship:altitude/(33000*Scale),1) * vxcl(north:vector,GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius)).
            else set landingzone to 
                latlng(addons:tr:impactpos:lat + min(ship:altitude/(33000*Scale),1) * vxcl(vCrs(north:vector,up:vector),GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius),
                        addons:tr:impactpos:lng + min(ship:altitude/(33000*Scale),1) * vxcl(north:vector,GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius)).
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

    set Planet1G to CONSTANT():G * (ship:body:mass / (ship:body:radius * ship:body:radius)).

    set SteeringManager:pitchtorquefactor to 1.
    set SteeringManager:yawtorquefactor to 0.1.


    if HSRType:contains("Block3") set HSRJet to false.

    if HSRJet set RadarAltOffset to BoosterHeight * 0.6.
    else set RadarAltOffset to BoosterHeight.

    SetRcsLimit(60).

    if not Bl3LndProf {
        set LFBoosterFuelCutOff to LFBoosterFuelCutOff*1.07.
    }

    set FuelDump to false.
    if HSRJet and defined HSR and not BoosterType:contains("Block3") {
        when time:seconds - turnTime > 2 then {
            FWD:getmodule("ModuleDecouple"):DOACTION("Decouple", true).
            set RenameHSR to false.
            wait 0.1.
            if not Block1HSR and kuniverse:activevessel:partsnamed("SEP.25.BOOSTER.CORE"):length = 0 and kuniverse:activevessel:partsnamed("SEP.23.BOOSTER.INTEGRATED"):length = 0 and kuniverse:activevessel:partsnamed("FNB.BL1.BOOSTERLOX"):length = 0 {
                set RenameHSR to true.
                kuniverse:forceactive(vessel("Booster Ship")).
                HUDTEXT("Switching focus back to Booster - " + Block1HSR, 16, 2, 20, yellow, false).
            } 
            HUDTEXT("HSR-Jettison confirmed.. Rotating Booster for re-entry and landing..", 20, 2, 20, green, false).
            set Rotating to true.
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
    set CurrentVec to ship:facing:forevector.
    set LeftVector to ship:facing:starvector.

    when time:seconds - turnTime > 1.8 then {
        if ship:partsnamed("FNB.BL1.BOOSTERLOX"):length = 0 and ship:partsnamed("FNB.BL3.BOOSTERLOX"):length = 0 if BoosterCore:thrust > 0 {
            BoosterCore:shutdown.
            set FuelDump to true.
        }
        else if FWD:thrust > 0 {
            for vent in DumpVents if not vent:istype("Boolean") vent:doaction("shutdown engine", true).
            set FuelDump to true.
        }
        wait 0.01.
    }

    when time:seconds - turnTime > 0.5 then {

        if HSRJet rcs off.

        set SteeringManager:maxstoppingtime to 4.
        lock SteeringVector to lookDirUp(BoosterCore:position - landingzone:position, ApproachVector).
        lock steering to SteeringVector.
        unlock SteeringVectorBoostback.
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
            if ship:partsnamed("FNB.BL1.BOOSTERLOX"):length = 0 and ship:partsnamed("FNB.BL3.BOOSTERLOX"):length = 0 BoosterCore:shutdown.
            else for vent in DumpVents if not vent:istype("Boolean") vent:doaction("shutdown engine", true).
        }
        wait 0.067.
    }
}


function CoastTurn {
    HUDTEXT("Booster Coast Phase - Timewarp available", 15, 2, 20, green, false).
    set config:ipu to 1600.
    FWD:getmodule("ModuleRCSFX"):SetField("thrust limiter", 100).
    if BoosterType:contains("Block3") or ship:partsnamed("FNB.BL1.BOOSTERLOX"):length > 0 bCMNDome:getmodule("ModuleRCSFX"):SetField("thrust limiter", 100).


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
        else for vent in DumpVents if not vent:istype("Boolean") vent:doaction("activate engine", true).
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
                NoGo:hide().
                if RadarAlt > 5000 {HUDTEXT("Booster offshore divert", 10, 2, 20, red, false).}
                set ApproachUPVector to (landingzone:position - body:position):normalized.
                set ApproachVector to vxcl(up:vector, landingzone:position - ship:position):normalized.
            }
        }
    } else if not GfC and rebooted {
        setLandingZone().
        set landingzone to offshoreSite.
        addons:tr:settarget(landingzone).
        NoGo:hide().
        if ErrorVector:mag < BoosterGlideDistance {
            if vAng(GSVec,vCrs(north:vector,up:vector)) < 90 and vAng(GSVec,north:vector) < 90 set landingzone to 
                latlng(addons:tr:impactpos:lat + min(ship:altitude/(33000*Scale),1) * vxcl(vCrs(north:vector,up:vector),GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius),
                        addons:tr:impactpos:lng - min(ship:altitude/(33000*Scale),1) * vxcl(north:vector,GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius)).
            else if vAng(GSVec,vCrs(north:vector,up:vector)) < 90 and vAng(GSVec,north:vector) > 90 set landingzone to 
                latlng(addons:tr:impactpos:lat - min(ship:altitude/(33000*Scale),1) * vxcl(vCrs(north:vector,up:vector),GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius),
                        addons:tr:impactpos:lng - min(ship:altitude/(33000*Scale),1) * vxcl(north:vector,GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius)).
            else if vAng(GSVec,vCrs(north:vector,up:vector)) > 90 and vAng(GSVec,north:vector) < 90 set landingzone to 
                latlng(addons:tr:impactpos:lat - min(ship:altitude/(33000*Scale),1) * vxcl(vCrs(north:vector,up:vector),GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius),
                        addons:tr:impactpos:lng + min(ship:altitude/(33000*Scale),1) * vxcl(north:vector,GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius)).
            else set landingzone to 
                latlng(addons:tr:impactpos:lat + min(ship:altitude/(33000*Scale),1) * vxcl(vCrs(north:vector,up:vector),GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius),
                        addons:tr:impactpos:lng + min(ship:altitude/(33000*Scale),1) * vxcl(north:vector,GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius)).
            addons:tr:settarget(landingzone).
        }
    }
    if rebooted {
        if not Bl3LndProf {
            set LFBoosterFuelCutOff to LFBoosterFuelCutOff*1.07.
        }
        if defined HSR {
            set BoosterReturnMass to BoosterReturnMass + HSR:mass.
            set LFBoosterFuelCutOff to LFBoosterFuelCutOff*1.03.
        }
    }

    if not (starship = "xxx") {
        list targets in tlist.
        for tgt in tlist {
            if tgt:name:contains(starship) {
                if not (devMode) {
                }
                set StarshipExists to true.
            }
        }
    }
    else {
        if homeconnection:isconnected {
            if exists("0:/settings.json") {
                set L to readjson("0:/settings.json").
                set starship to L["Ship Name"].
                if not (starship = "xxx") and not (devMode) {
                }
            }
        }
    }
    lock GSVec to vxcl(up:vector,velocity:surface).


    set OneTime to true.


    if not fullAuto bGUI:show().
    when ((time:seconds > flipStartTime + 45 and RSS) or (time:seconds > flipStartTime + 55 and KSRSS)) or (time:seconds > flipStartTime + 40 and not (RSS or KSRSS)) then {
        if not fullAuto Go:hide().
        set NoGo:text to "<color=red>ABORT</color>".
        if not GfC and not fullAuto {
            NoGo:hide().
        }
    }

    if not TargetOLM = "False" when alt:radar < 42000 * Scale then if not TargetOLM = "False" {
        set Vessel(TargetOLM):loaddistance:landed:load to 61000*Scale.
        set Vessel(TargetOLM):loaddistance:prelaunch:load to 61000*Scale.
        set Vessel(TargetOLM):loaddistance:landed:unpack to 60000*Scale.
        set Vessel(TargetOLM):loaddistance:prelaunch:unpack to 60000*Scale.
        when Vessel(TargetOLM):loaded then {
            set TgtLandingzone to landingzone.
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
    set BoosterReturnMass to ship:mass.

    if (ErrorVector:mag < BoosterGlideDistance or ErrorVector:mag > 1.8*BoosterGlideDistance) and not GfC {
        if vAng(GSVec,vCrs(north:vector,up:vector)) < 90 and vAng(GSVec,north:vector) < 90 set landingzone to 
            latlng(addons:tr:impactpos:lat + min(ship:altitude/(33000*Scale),1) * vxcl(vCrs(north:vector,up:vector),GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius),
                    addons:tr:impactpos:lng - min(ship:altitude/(33000*Scale),1) * vxcl(north:vector,GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius)).
        else if vAng(GSVec,vCrs(north:vector,up:vector)) < 90 and vAng(GSVec,north:vector) > 90 set landingzone to 
            latlng(addons:tr:impactpos:lat - min(ship:altitude/(33000*Scale),1) * vxcl(vCrs(north:vector,up:vector),GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius),
                    addons:tr:impactpos:lng - min(ship:altitude/(33000*Scale),1) * vxcl(north:vector,GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius)).
        else if vAng(GSVec,vCrs(north:vector,up:vector)) > 90 and vAng(GSVec,north:vector) < 90 set landingzone to 
            latlng(addons:tr:impactpos:lat - min(ship:altitude/(33000*Scale),1) * vxcl(vCrs(north:vector,up:vector),GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius),
                    addons:tr:impactpos:lng + min(ship:altitude/(33000*Scale),1) * vxcl(north:vector,GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius)).
        else set landingzone to 
            latlng(addons:tr:impactpos:lat + min(ship:altitude/(33000*Scale),1) * vxcl(vCrs(north:vector,up:vector),GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius),
                    addons:tr:impactpos:lng + min(ship:altitude/(33000*Scale),1) * vxcl(north:vector,GSVec):mag/GSVec:mag * BoosterGlideDistance * 360 / (2* constant:pi * ship:body:radius)).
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
    unlock SteerVec1.
    unlock SteerVec2.
}


function GlidePrepare {
    when RadarAlt < 24000 then {
        if Bl3LndProf set LngCtrlPID:setpoint to LngCtrlPID:setpoint - 24*Scale.
        else set LngCtrlPID:setpoint to LngCtrlPID:setpoint - 16*Scale.
        set steeringManager:rolltorquefactor to 1.
        when RadarAlt < 8600*(Scale^0.75) then {
            if Bl3LndProf {
                set LngCtrlPID:setpoint to LngCtrlPID:setpoint + 8*Scale.
                set LngCtrlPID:setpoint to LngCtrlPID:setpoint + vAng(up:vector, ship:position-landingzone:position)*0.69.
            }
            else {
                set LngCtrlPID:setpoint to LngCtrlPID:setpoint + 24/Scale.
                set LngCtrlPID:setpoint to LngCtrlPID:setpoint + vAng(up:vector, ship:position-landingzone:position) * (1.6/Scale)^0.4 * (airspeed/600).
            }

            if not (TargetOLM = "false") {
                if PadB {
                    when Vessel(TargetOLM):distance < 2000 and Vessel(TargetOLM):loaded then {
                        if Vessel(TargetOLM):partsnamed("OLM.B2"):length > 0 set TowerRotationVector to vxcl(up:vector, TowerMountPart(Vessel(TargetOLM)):position - TowerBasePart(Vessel(TargetOLM)):position).
                        if vAng(TowerRotationVector,PositionError) > 42 set HighIncl to true.
                        if not RSS {sendMessage(Vessel(TargetOLM), "MechazillaHeight,"+ 3*Scale + ",0.5").}
                        if not LZchange set MZHeight to vxcl(vCrs(north:vector, up:vector), vxcl(north:vector, landingzone:position - TowerMZpart(Vessel(TargetOLM)):position)):mag.
                    }
                    when Vessel(TargetOLM):distance < 1800 and Vessel(TargetOLM):loaded then {
                        set Vessel(TargetOLM):loaddistance:landed:unpack to 1500.
                        set Vessel(TargetOLM):loaddistance:prelaunch:unpack to 1500.
                        if not LZchange set MZHeight to vxcl(vCrs(north:vector, up:vector), vxcl(north:vector, landingzone:position - TowerMZpart(Vessel(TargetOLM)):position)):mag.
                    }
                }
                else {
                    when Vessel(TargetOLM):distance < 2000 and Vessel(TargetOLM):loaded then {
                        set TowerRotationVector to vxcl(up:vector, TowerMountPart(Vessel(TargetOLM)):position - TowerBasePart(Vessel(TargetOLM)):position).
                        lock PositionError to vxcl(up:vector, BoosterCore:position - TowerMountPart(Vessel(TargetOLM)):position).
                        if vAng(TowerRotationVector,PositionError) > 42 set HighIncl to true.
                        if not RSS {sendMessage(Vessel(TargetOLM), "MechazillaHeight,"+ 3*Scale + ",0.5").}
                        if not LZchange set MZHeight to vxcl(vCrs(north:vector, up:vector), vxcl(north:vector, landingzone:position - TowerMZpart(Vessel(TargetOLM)):position)):mag.
                    }
                    when Vessel(TargetOLM):distance < 1800 and Vessel(TargetOLM):loaded then {
                        set Vessel(TargetOLM):loaddistance:landed:unpack to 1500.
                        set Vessel(TargetOLM):loaddistance:prelaunch:unpack to 1500.
                        if not LZchange set MZHeight to vxcl(vCrs(north:vector, up:vector), vxcl(north:vector, landingzone:position - TowerMZpart(Vessel(TargetOLM)):position)):mag.
                    }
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
        if dbactive {
            set ApproachAngle to vAng(BoosterCore:position - landingzone:position, TheTowerHeadingVector).
            if vAng(lookDirUp(TheTowerHeadingVector,up:vector):starvector, BoosterCore:position - landingzone:position) > 90 set ApproachAngle to -ApproachAngle.
        }
        else set ApproachAngle to 0.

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
        if config:ipu < 1800   set config:ipu to 1800.
        wait 0.05.
    }
}


function GlideGuidance {
    local upv is up:vector.
    local hdg is vxcl(upv, TheTowerHeadingVector):normalized.
    local vel is velocity:surface.
    local vh is vxcl(upv, vel).
    local miss is vxcl(upv, CatchHingeGeo:position + (CatchRailMid*Scale + LandPathOut)*hdg - BoosterCore:position).
    local tGo is max(0, RadarAlt - LandBurnFloor)/max(50, -verticalSpeed).
    local fade is 9.805/max(100, airspeed).
    local left is constant:e^(-fade*tGo).
    local zem is miss - vh*((1 - left)/fade + left*GlideBurn).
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

function LandingBurnStart {
    set config:ipu to 2000.
    set fastSticks to false.
    if BoosterSingleEngines {
        for gimbalEng in BoosterSingleEnginesRC {
            if gimbalEng:hassuffix("activate") gimbalEng:getmodule("ModuleGimbal"):SetField("gimbal limit", 32).
        }
    }

    if not GfC {
        set LandSomewhereElse to true.
    } 

    set tgtErrorPID to pidLoop(0.042*(Scale^0.7), 0.0005*(Scale^0.5), 0.075/(Scale), -7, 7).

    if not BoosterSingleEngines {
        until BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):getfield("Mode") = "Center Three" or BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):getfield("Mode") = "Raptor_3_Core" or BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):getfield("Mode") = "Core" {
            BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):DOACTION("next engine mode", true).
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
    if not BoosterSingleEngines and Block3Cluster Mid2GimbMod:doaction("free gimbal", true).
    if not BoosterSingleEngines CtrGimbMod:doaction("free gimbal", true).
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
                set GoForCatch to true.
            }
        }
    }
    else {
        when time:seconds - LandingBurnTime > 0.3 then {
            BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):DOACTION("previous engine mode", true).
            wait 0.
            if Block3Cluster BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):DOACTION("previous engine mode", true).
            set GoForCatch to true.
        }
        set LandingBurnStarted to true.
    }


    hudtext(throttle, 3, 2, 10, white, false).

    when velocity:surface:mag < 360 or ErrorVector:mag < 0.5 * BoosterHeight or LngError < 0 or RadarAlt < 1000 then {
        set LandingVector to LandingGuidance().
        lock steering to LandingVector.
        unlock SteeringVector.
        wait 0.
        if vAng(-OffsetPosVec,TheTowerHeadingVector) > 24 set fastSticks to true.
    }

    PollUpdate().
}


function AbortTriggers {
    HUDTEXT("Performing Landing Burn..", 3, 2, 20, green, false).

    if GfC when not Gfc then set cAbort to true.

    if not offshoreDivert when cAbort then {
        set GoForCatch to false.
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

    if (ErrorVector:mag > 4 * BoosterHeight and RadarAlt < 1000) or (ErrorVector:mag > 6 * BoosterHeight and RadarAlt > 1000) and not HSRJet and GfC and not cAbort {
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
        set steeringManager:maxstoppingtime to 1.2.
        if not (TargetOLM = "false") and TowerExists {
            PollUpdate().
            addons:tr:settarget(landingzone).
            if GfC when Vessel(TargetOLM):distance < 2200 and Vessel(TargetOLM):loaded then {
                PollUpdate().
                if Vessel(TargetOLM):partsnamed("OLM.B2"):length > 0 set PadB to true.
                if PadB {
                    set MZHeight to vxcl(vCrs(north:vector, up:vector), vxcl(north:vector, landingzone:position - ArmsPos())):mag.
                    set TowerHeadingVector to TowerHeadingFrom(Vessel(TargetOLM)).
                    if BoosterType:contains("Block3") {
                        if not RSS 
                            lock RadarAlt to vdot(up:vector, GridFins[0]:position - ArmsPos()) - LiftingPointToGridFinDist - 2.8.
                        else 
                            lock RadarAlt to vdot(up:vector, GridFins[0]:position - ArmsPos()) - LiftingPointToGridFinDist - 1.5.
                    }
                    else {
                        if not RSS 
                            lock RadarAlt to vdot(up:vector, GridFins[0]:position - ArmsPos()) - LiftingPointToGridFinDist - 3.8.
                        else 
                            lock RadarAlt to vdot(up:vector, GridFins[0]:position - ArmsPos()) - LiftingPointToGridFinDist - 2.1.
                    }
                }
                else {
                    set MZHeight to vxcl(vCrs(north:vector, up:vector), vxcl(north:vector, landingzone:position - ArmsPos())):mag.
                    set TowerHeadingVector to vxcl(Vessel(TargetOLM):up:vector, ArmsPos() - TowerBasePart(Vessel(TargetOLM)):position).
                    if BoosterType:contains("Block3") {
                        if not RSS 
                            lock RadarAlt to vdot(up:vector, GridFins[0]:position - ArmsPos()) - LiftingPointToGridFinDist - 2.8.
                        else 
                            lock RadarAlt to vdot(up:vector, GridFins[0]:position - ArmsPos()) - LiftingPointToGridFinDist - 1.5.
                    }
                    else {
                        if not RSS 
                            lock RadarAlt to vdot(up:vector, GridFins[0]:position - ArmsPos()) - LiftingPointToGridFinDist - 3.8.
                        else 
                            lock RadarAlt to vdot(up:vector, GridFins[0]:position - ArmsPos()) - LiftingPointToGridFinDist - 2.1.
                    }
                }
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
                        NoGo:hide().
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
                    set SentTime to time:seconds.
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
    when airspeed < MidShutdownSpeed + 4*Scale and (not RSS or time:seconds > LandingBurnTime + 0.6) then { 
        set MiddleEnginesShutdown to true.
        set MidShutSpeed to airspeed.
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
                    if not BoosterType:contains("Block3") BoosterSingleEnginesRC[NrCounterEngine[0]-1]:getmodule("ModuleSEPRaptor"):DoAction("toggle actuate out", true).
                } 
                set MidShutSpeed to MidShutSpeed - 8.
            }
            wait 0.
            when airspeed < MidShutSpeed then {
                if Bl3LndProf {
                    if BoosterType:contains("Block2") set Block2Offset to 1.
                    else set Block2Offset to 0.
                    if BoosterSingleEnginesRC[4]:hassuffix("activate") and not NrCounterEngine:contains(5) BoosterSingleEnginesRC[4]:shutdown. wait 0.
                    if BoosterSingleEnginesRC[9]:hassuffix("activate") and not NrCounterEngine:contains(10) BoosterSingleEnginesRC[9]:shutdown. wait 0.
                    if BoosterSingleEnginesRC[11]:hassuffix("activate") and not NrCounterEngine:contains(12) BoosterSingleEnginesRC[11]:shutdown. wait 0.
                    if BoosterSingleEnginesRC[6-Block2Offset]:hassuffix("activate") and not NrCounterEngine:contains(7-Block2Offset) BoosterSingleEnginesRC[6-Block2Offset]:shutdown.
                    BoosterSingleEnginesRC[5+Block2Offset]:getmodule("ModuleGimbal"):SetField("gimbal limit", 78).
                    BoosterSingleEnginesRC[10]:getmodule("ModuleGimbal"):SetField("gimbal limit", 78).
                    set x to 1.
                    for eng in BoosterSingleEnginesRC {
                        if x = 1 or x = 2 or x = 3 or x = 4 or x = 6+Block2Offset or x = 8 or x = 10 or x = 11 or x = 12 or (NrCounterEngine:contains(x) and CounterEngine) {} 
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
                    when not Land5EnginesOnly and (time:seconds > ShutdownTime + 3.08 and airspeed < 14*Scale or verticalSpeed > -12*Scale and stopDist3 < RadarAlt) then {
                        set downToThree to true.
                        if BoosterSingleEnginesRC[5+Block2Offset]:hassuffix("activate") and not NrCounterEngine:contains(6+Block2Offset) {
                            BoosterSingleEnginesRC[5+Block2Offset]:shutdown.
                            set BoosterSingleEnginesRC[5+Block2Offset]:gimbal:lock to true.
                        }
                        if BoosterSingleEnginesRC[10]:hassuffix("activate") and not NrCounterEngine:contains(11) {
                            BoosterSingleEnginesRC[10]:shutdown.
                            set BoosterSingleEnginesRC[10]:gimbal:lock to true.
                        }
                    }
                }
                else {
                    set downToThree to true.
                    set x to 1.
                    for eng in BoosterSingleEnginesRC {
                        if x = 1 or x = 2 or x = 3 or x = 4 or x = 6 or x = 8 or x = 10 or x = 12 or (NrCounterEngine:contains(x) and CounterEngine) {} 
                        else if eng:hassuffix("activate") and not NrCounterEngine:contains(x) {
                            eng:shutdown.
                            set eng:gimbal:lock to true.
                            eng:getmodule("ModuleSEPRaptor"):DoAction("toggle actuate out", true).
                        }
                        set x to x + 1.
                    }
                    set x to 1.
                    when time:seconds > ShutdownTime + 0.08 then 
                        for eng in BoosterSingleEnginesRC {
                            if x = 1 or x = 2 or x = 3 or x = 5 or x = 7 or x = 9 or x = 11 or x = 13 or (NrCounterEngine:contains(x) and CounterEngine) {}
                            else if eng:hassuffix("activate") and not NrCounterEngine:contains(x) {
                                eng:shutdown.
                                set eng:gimbal:lock to true.
                                eng:getmodule("ModuleSEPRaptor"):DoAction("toggle actuate out", true).
                            }
                            set x to x + 1.
                        }
                }
            }
        }
        else {
            BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):DOACTION("next engine mode", true).
            MidGimbMod:doaction("lock gimbal", true).
            if Block3Cluster { 
                when (time:seconds > ShutdownTime + 3 and airspeed < 14*Scale or verticalSpeed > -12*Scale and stopDist3 < RadarAlt) and not Land5EnginesOnly or not Bl3LndProf then {
                    set downToThree to true.
                    BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):DOACTION("next engine mode", true).
                    Mid2GimbMod:doaction("lock gimbal", true).
                }
            } else 
                set downToThree to true.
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


    until (verticalspeed > CatchVS - 0.5 and RadarAlt < 5) or (verticalspeed > -0.2 and RadarAlt < 100*Scale) or hover {
        SteeringCorrections().
        if GfC and not offshoreDivert and not LZchange {if landingzone:distance < 1500 and Vessel(TargetOLM):loaded {
            if PadB set RollVector to vxcl(up:vector, ArmsPos() - BoosterCore:position).
            else set RollVector to vxcl(up:vector, ArmsPos() - BoosterCore:position).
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
                            if not BoosterType:contains("Block3") BoosterSingleEnginesRC[3]:getmodule("ModuleSEPRaptor"):DoAction("toggle actuate out", true).
                        }
                    }
                else if failedEngNr = 2 {
                    if BoosterSingleEnginesRC[6]:hassuffix("activate") {
                            BoosterSingleEnginesRC[6]:activate.
                            set BoosterSingleEnginesRC[6]:gimbal:lock to false.
                            if not BoosterType:contains("Block3") BoosterSingleEnginesRC[6]:getmodule("ModuleSEPRaptor"):DoAction("toggle actuate out", true).
                        }
                    }
                else if failedEngNr = 3 {
                    if BoosterSingleEnginesRC[10]:hassuffix("activate") {
                            BoosterSingleEnginesRC[10]:activate.
                            set BoosterSingleEnginesRC[10]:gimbal:lock to false.
                            if not BoosterType:contains("Block3") BoosterSingleEnginesRC[10]:getmodule("ModuleSEPRaptor"):DoAction("toggle actuate out", true).
                        }
                    }
        } 


        if config:ipu < 2000   set config:ipu to 2000.
        wait 0.05.
    }
    when PositionError:mag > 0.5*BoosterHeight or RadarAlt < -1.3*Scale then set cAbort to true.


    until ((ship:status = "LANDED" or ship:status = "SPLASHED") and verticalspeed > -0.1) or (RadarAlt < -1) or (verticalSpeed > -0.3 and RadarAlt < 1) or (ArmsCloseSent and verticalSpeed > -0.5 and RadarAlt < 3*Scale) {
        clearScreen.
        print "slowly lowering down booster..".
        if GfC and not offshoreDivert {
            if PadB set RollVector to vxcl(up:vector, ArmsPos() - BoosterCore:position).
            else set RollVector to vxcl(up:vector, ArmsPos() - BoosterCore:position).
        }
        set LandingVector to LandingGuidance().
        if kuniverse:timewarp:warp > 0 {set kuniverse:timewarp:warp to 0.}
        if not rcs rcs on.
        SteeringCorrections().
        SetBoosterActive().
        if config:ipu < 2000   set config:ipu to 2000.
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
        if not BoosterSingleEngines and Block3Cluster {
            local cm is BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):getfield("Mode").
            if not (cm = "Center Three" or cm = "Raptor_3_Core" or cm = "Core") {
                BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):DOACTION("next engine mode", true).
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
    if not BoosterSingleEngines BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):DOACTION("next engine mode", true).
    if not BoosterSingleEngines CtrGimbMod:doaction("lock gimbal", true).
    CheckFuel().

    when time:seconds > LandingTime + 3 then {
        if SinglePartBooster BoosterCore:activate.
        else for vent in DumpVents if not vent:istype("Boolean") vent:doaction("activate engine", true).
    }

    if not (LandSomewhereElse) {
        if not (TargetOLM = "false") {
            if RSS {
                HUDTEXT("Booster Landing Confirmed!", 10, 2, 20, green, false).
            }
            else {
                HUDTEXT("Booster Landing Confirmed! Stand by for Mechazilla operation..", 30, 2, 20, green, false).
            }
            set TowerReset to false.
            set RollAngleExceeded to false.
            if not (RSS) {
            }
            print "Tower Operation in Progress..".
            sendMessage(Vessel(TargetOLM), "RetractMechazillaRails").

            when time:seconds > LandingTime + 4 then {
                if BoosterSingleEngines {
                    for eng in BoosterSingleEnginesRC {
                        eng:shutdown.
                        set eng:gimbal:lock to true.
                        eng:getmodule("ModuleGimbal"):SetField("gimbal limit", 50).
                        if not BoosterType:contains("Block3") if eng:getmodule("ModuleSEPRaptor"):GetField("actuate out") = true
                            eng:getmodule("ModuleSEPRaptor"):DoAction("toggle actuate out", false).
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

    if ship:partsnamed("FNB.BL1.BOOSTERLOX"):length = 0 and ship:partsnamed("FNB.BL3.BOOSTERLOX"):length = 0 BoosterCore:shutdown.
    else for vent in DumpVents if not vent:istype("Boolean") vent:doaction("shutdown engine", true).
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
    set OffsetPosVec to vxcl(upv, landingzone:position - BoosterCore:position).
    set RadarRatio to max(RadarAlt/BoosterHeight, 0.001).
    set landDistance to sqrt(RadarAlt^2 + PositionError:mag^2).
    set CatchPins to BoosterCore:position + BoosterHeight*0.4 * facing:forevector.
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
        set tiltVec to SideApproachTilt(slideTime, aThr, hdg).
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
    if thro > 1 {
        return 1.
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
            set GS to groundspeed.

            if InitialError = -9999 and addons:tr:hasimpact {
                set InitialError to LngError.
            }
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
            set RT3eff to RT3eff * LandThr.
            if LandingBurnStarted and BoosterSingleEngines and Bl3LndProf {
                set maxDecel to max((ActiveRC * RTeff / ship:mass) - 9.805, 0.00001).
                set maxDecel5 to max((min(ActiveRC,5) * RT3eff / ship:mass) - 9.805, 0.00001).
                set maxDecel3 to max((min(ActiveRC,3) * RT3eff / ship:mass) - 9.805, 0.00001).
            }
            else if LandingBurnStarted and BoosterSingleEngines {
                set maxDecel to max((ActiveRC * RTeff / ship:mass) - 9.805, 0.00001).
                set maxDecel3 to max((min(ActiveRC,3) * RT3eff / ship:mass) - 9.805, 0.00001).
            }
            else if BoosterSingleEngines and Bl3LndProf {
                set maxDecel to max(((13-missingCount) * RTeff / ship:mass) - 9.805, 0.00001).
                set maxDecel5 to (5 * RT3eff / ship:mass) - 9.805.
                set maxDecel3 to (3 * RT3eff / ship:mass) - 9.805.
            }
            else if BoosterSingleEngines {
                set maxDecel to max(((13-missingCount) * RTeff / ship:mass) - 9.805, 0.00001).
                set maxDecel3 to (3 * RT3eff / ship:mass) - 9.805.
            }
            else if Bl3LndProf {
                set maxDecel to max((13 * RTeff / ship:mass) - 9.805, 0.00001).
                set maxDecel5 to (5 * RT3eff / ship:mass) - 9.805.
                set maxDecel3 to (3 * RT3eff / ship:mass) - 9.805.
            }
            else {
                set maxDecel to max((13 * RTeff / ship:mass) - 9.805, 0.00001).
                set maxDecel3 to (3 * RT3eff / ship:mass) - 9.805.
            }


            set DragDecel to ((airspeed^2)/9000) * min(1,305/airspeed).

            if Bl3LndProf and defined maxDecel5 {
                if LandingBurnStarted {
                    set MidShutdownSpeed to min(max(50, sqrt(max(10, (2*RadarAlt - (airspeed^2)/maxDecel + (12^2)/(maxDecel5*0.75)  - (12^2)/(maxDecel3*0.7)) / (1/(maxDecel5*0.75) - 1/maxDecel) ))) , 150).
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
                    set MidShutdownSpeed to min(sqrt(max(10, (2*RadarAlt - (airspeed^2)/maxDecel + (12^2)/(maxDecel5*0.75)  - (12^2)/(maxDecel3*0.7)) / (1/(maxDecel5*0.75) - 1/maxDecel) )) , 150).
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
            if Bl3LndProf {
                set LandingBurnAlt to min(max(LandBurnFloor + airspeed*IgnitionTime, max(TotalstopDist, TargetMidShutdown)*cos(vang(-velocity:surface, up:vector)) + airspeed*IgnitionTime) , 7000).
            }
            else {
                set LandingBurnAlt to min(max(LandBurnFloor + airspeed*IgnitionTime, TotalstopDist*cos(vang(-velocity:surface, up:vector)) + airspeed*IgnitionTime) , 7000).
            }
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
            print "MZ Rotation: " + Round(BoosterRot,1) + "  | Arms: " + round(angle,1).
            print "Booster Mass: " + round(ship:mass,3).
            print "Descent Angle: " + round(vang(-velocity:surface, up:vector), 1).
            print "AoA: " + round(vAng(-velocity:surface,facing:forevector),1).
            print "GS: " + round(groundspeed,2).
            print " ".
            print "Dist.: " + round(landDistance,1) + " m     | " + RadarRatio.
            if defined tgtError print "TgtError: " + round(tgtError,1) + " m".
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
    if homeconnection:isconnected {
        if exists("0:/settings.json") {
            set L to readjson("0:/settings.json").
            if L:haskey("Log Data") {
                if L["Log Data"] = "true" {
                    set LogData to true.
                }
            }
            if L:haskey("Launch Coordinates") {
                if RSS {
                    set landingzone to latlng(L["Launch Coordinates"]:split(",")[0]:toscalar(28.6117), L["Launch Coordinates"]:split(",")[1]:toscalar(-80.5864)).
                    set offshoreSite to latlng(L["Launch Coordinates"]:split(",")[0]:toscalar(28.6117)+0.05, L["Launch Coordinates"]:split(",")[1]:toscalar(-80.5864)+0.3).
                }
                else if KSRSS {
                    set landingzone to latlng(L["Launch Coordinates"]:split(",")[0]:toscalar(28.6117), L["Launch Coordinates"]:split(",")[1]:toscalar(-80.5864)).
                    set offshoreSite to latlng(L["Launch Coordinates"]:split(",")[0]:toscalar(28.6117)+0.05, L["Launch Coordinates"]:split(",")[1]:toscalar(-80.5864)+0.5).
                }
                else {
                    set landingzone to latlng(L["Launch Coordinates"]:split(",")[0]:toscalar(-000.0972), L["Launch Coordinates"]:split(",")[1]:toscalar(-074.5577)).
                    set offshoreSite to latlng(L["Launch Coordinates"]:split(",")[0]:toscalar(-000.0972)+0.02, L["Launch Coordinates"]:split(",")[1]:toscalar(-074.5577)+0.9).
                }
            }
            else {
                if RSS {
                    set landingzone to latlng(28.549072,-80.655925).
                }
                else if KSRSS {
                    if Rescale {
                        set landingzone to latlng(-0.0970,-74.5833).
                    }
                    else {
                        set landingzone to latlng(28.5234018,-80.6350502).
                    }
                }
                else {
                    set landingzone to latlng(-0.0972,-74.5562).
                }
            }
        }
    }
    else {
        if RSS {
            set landingzone to latlng(28.549072,-80.655925).
        }
        else if KSRSS {
            if Rescale {
                set landingzone to latlng(-0.0970,-74.5833).
            }
            else {
                set landingzone to latlng(28.5234018,-80.6350502).
            }
        }
        else {
            set landingzone to latlng(-0.0972,-74.5562).
        }
        wait 1.
        setLandingZone().
    }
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


function setTowerHeadingVector {
    if not (LandSomewhereElse) {
        if not (TargetOLM = "false") and not LandSomewhereElse {
            if GfC {
                set ArmCenterVec to ArmsPos().
                lock RollVector to vxcl(up:vector, ArmCenterVec - BoosterCore:position).
                if Vessel(TargetOLM):distance < 2100 {
                    if PadB set TowerHeadingVector to TowerHeadingFrom(Vessel(TargetOLM)).
                    else set TowerHeadingVector to vxcl(Vessel(TargetOLM):up:vector, ArmsPos() - TowerBasePart(Vessel(TargetOLM)):position).
                } else set TowerHeadingVector to angleAxis(-6,up:vector) * vCrs(up:vector, north:vector).
            } else {
                lock RollVector to vxcl(up:vector, velocity:surface).
                set TowerHeadingVector to angleAxis(-6,up:vector) * vCrs(up:vector, north:vector).
            }
        }
    }
}


function TowerFind {
    parameter TowerVsl, exactName, exactTitle, namePat.
    if TowerVsl:PARTSNAMED(exactName):length > 0 { return TowerVsl:PARTSNAMED(exactName)[0]. }
    if TowerVsl:PARTSTITLED(exactTitle):length > 0 { return TowerVsl:PARTSTITLED(exactTitle)[0]. }
    if TowerVsl:PARTSNAMEDPATTERN(namePat):length > 0 { return TowerVsl:PARTSNAMEDPATTERN(namePat)[0]. }
    return TowerVsl:ROOTPART.
}


function TowerMZpart {
    parameter TowerVsl.
    return TowerFind(TowerVsl, "PadB.Chopsticks", "Pad B Chopsticks", "Chopstick|OLIT[ ._]MZ").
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


function TowerBasePart {
    parameter TowerVsl.
    return TowerFind(TowerVsl, "OLIT.2", "Starship Orbital Launch Integration Tower Base", "OLIT[ ._](2|Base)").
}


function TowerMountPart {
    parameter TowerVsl.
    return TowerFind(TowerVsl, "OLM.B2", "Starship Orbital Launch Mount", "OLM[ ._]B2|SS[ ._]OLM").
}


function TowerHeadingFrom {
    parameter TowerVsl.
    local mz is TowerMZpart(TowerVsl).
    return vxcl(TowerVsl:up:vector, 0.99028 * mz:facing:starvector - 0.13908 * mz:facing:forevector).
}


function TowerOnShip {
    return ship:PARTSTITLED("Starship Orbital Launch Integration Tower Base"):length > 0 or ship:PARTSNAMED("OLIT.2"):length > 0.
}


function AfterLandingTowerOperations {
    set Idle to false.

    bGUI:hide().
    set stable to false.
    set PreDockPos to false.
    set procceed to false.
    set BoosterDockingActive to false.
    set stableTime to time:seconds*10.
    set lastMessage to time:seconds-12.
    set ALTOTime to time:seconds.
    when time:seconds - ALTOTime > 20 and airspeed < 0.1 then {StabReset().}
    set PreDockPosTime to time:seconds+280.
    set CenterTime to time:seconds+120.
    set steeringManager:maxstoppingtime to 0.1.
    lock steering to lookDirUp(up:vector, RollVector).
    Stabalize().
    setTowerHeadingVector().
    setTargetOLM().
    wait until stable.
    print TowerExists.
    wait 0.2.

    sendMessage(Vessel(TargetOLM), "MechazillaPushers,0,0.2," + (2 * maxpusherengage) + ",false").
    when velocity:surface:mag > 0.24 then Stabalize().

    lock PosDiff to (vxcl(up:vector, BoosterEngines[0]:position - Vessel(TargetOLM):dockingports[0]:position)):mag.
    lock RollAngle to vang(vxcl(up:vector, facing:topvector), vxcl(up:vector, TowerBasePart(Vessel(TargetOLM)):position - TowerMountPart(Vessel(TargetOLM)):position)).

    when stableTime + 25 < time:seconds then sendMessage(Vessel(TargetOLM), "MechazillaArms,8.4,0.4," + ArmGripAngle + ",false").
    when PosDiff < 2.4 * Scale then {
        sendMessage(Vessel(TargetOLM), "MechazillaStabilizers," + 0.5*maxstabengage).
    }

    when PosDiff < 1.4 * Scale then {
        sendMessage(Vessel(TargetOLM), "MechazillaStabilizers," + maxstabengage).
        sendMessage(Vessel(TargetOLM), "MechazillaPushers,0,0.2," + maxpusherengage + ",false").
        set timer to time:seconds.
        when time:seconds - timer > 2 and PosDiff > 0.5 and time:seconds - stableTime > 20 then {
            if vAng(up:vector, facing:forevector) > 0.5 {
                sendMessage(Vessel(TargetOLM), "MechazillaStabilizers," + 0.3*maxstabengage).
                wait 3.
                sendMessage(Vessel(TargetOLM), "MechazillaStabilizers," + maxstabengage).
            }
        }
    }

    when PosDiff < 0.5 then {
        HUDTEXT("Lowering Booster..", 7, 2, 20, green, false).
        sendMessage(Vessel(TargetOLM), "MechazillaHeight,"+ round(BoosterDockingHeight/2,2) + ",0.4").
        set CenterTime to time:seconds.
    }

    if PosDiff < 0.4 * Scale and velocity:surface:mag < 0.15 and (RadarAlt > 30 and not RSS or RadarAlt > 45 and RSS) and time:seconds < stableTime + 24 {
        if RollAngle > 4 or PosDiff > 0.14 * Scale {
            StabReset().
            wait until not stabResetRunning.
        }
        set PreDockPos to true.
        HUDTEXT("Docking Operations starting..", 7, 2, 20, green, false).
        BoosterDocking().
        return.
    } else set procceed to true.

    wait 0.

    until PreDockPosTime + 10 < time:seconds and procceed {
        clearScreen.
        print PosDiff.
        if vAng(up:vector, facing:forevector) > 0.6 and airspeed < 0.1 StabReset().
        if RadarAlt < 30 and PosDiff < 0.14*Scale and RollAngle < 4 {HUDTEXT("Docking Operations starting..", 7, 2, 20, green, false). BoosterDocking(). return.}
        if CenterTime + 30 < time:seconds and PosDiff < 0.4 * Scale and velocity:surface:mag < 0.15 and (RadarAlt > 30 and not RSS or RadarAlt > 45 and RSS) {
            set PreDockPosTime to time:seconds.
            set PreDockPos to true.
            SetBoosterActive().
            wait until kuniverse:canquicksave.
            kuniverse:quicksaveto("BoosterDocking").
            HUDTEXT("loading Quicksave to avoid kraken during Docking..", 7, 2, 20, yellow, false).
            wait 2.
            kuniverse:quickloadfrom("BoosterDocking").
            wait 0.2.
        }
        wait 0.1.
    }

    if RollAngle > 4 or PosDiff > 0.14 * Scale {
        sendMessage(Vessel(TargetOLM), "MechazillaStabilizers," + 0.2*maxstabengage).
        sendMessage(Vessel(TargetOLM), "MechazillaPushers,0,0.2," + maxpusherengage + ",true").
        HUDTEXT("RollAngle exceeded! re-aligning..", 7, 2, 20, yellow, false).
        wait 5.
        sendMessage(Vessel(TargetOLM), "MechazillaPushers,0,0.2," + maxpusherengage + ",false").
        wait 3.
        sendMessage(Vessel(TargetOLM), "MechazillaStabilizers," + maxstabengage).
        wait 1.
    }

    HUDTEXT("Docking Operations starting..", 7, 2, 20, green, false).

    BoosterDocking().

    function StabReset {
        set stabResetRunning to true.
        sendMessage(Vessel(TargetOLM), "MechazillaStabilizers," + 0.2*maxstabengage).
        sendMessage(Vessel(TargetOLM), "MechazillaPushers,0,0.2," + maxpusherengage + ",true").
        if RadarAlt < 32 {
            if RadarAlt > 20 sendMessage(Vessel(TargetOLM), ("MechazillaHeight," + round(BoosterDockingHeight - 10*Scale, 2) + ",0.4")).
            else sendMessage(Vessel(TargetOLM), ("MechazillaHeight," + round(BoosterDockingHeight - 4*Scale, 2) + ",0.4")).
        }
        HUDTEXT("RollAngle exceeded! re-aligning..", 7, 2, 20, yellow, false).
        wait 5.
        sendMessage(Vessel(TargetOLM), "MechazillaPushers,0,0.2," + maxpusherengage + ",false").
        wait 3.
        sendMessage(Vessel(TargetOLM), "MechazillaStabilizers," + maxstabengage).
        wait 1.
        set stabResetRunning to false.
    }

    function Stabalize {
        set stable to false.
        until stable {
            if velocity:surface:mag > 0.2 {}
            else {
                wait 2.
                if velocity:surface:mag > 0.2 {}
                else {
                    set stableTime to time:seconds.
                    set stable to true.
                    HUDTEXT("Booster stable, continuing Tower Operations..", 7, 2, 20, green, false).
                }
            }
            if lastMessage + 10 < time:seconds {
                HUDTEXT("Waiting for Booster to stabalize...", 8, 2, 20, yellow, false).
                set lastMessage to time:seconds.
            }
            wait 0.5.
        }
    }
    return.
}


function BoosterDocking {
    set BoosterDockingActive to true.
    wait 1.
    set ship:control:pitch to 0.1.
    wait 0.3.
    set ship:control:pitch to 0.
    wait 0.7.
    sendMessage(Vessel(TargetOLM), "MechazillaPushers,0,0.2," + maxpusherengage + ",false").
    setTowerHeadingVector().
    setTargetOLM().
    set t to time:seconds.
    lock RollAngle to vang(vxcl(up:vector, facing:topvector), vxcl(up:vector, TowerBasePart(Vessel(TargetOLM)):position - TowerMountPart(Vessel(TargetOLM)):position)).
    lock PosDiff to vxcl(up:vector, BoosterEngines[0]:position - Vessel(TargetOLM):dockingports[0]:position):mag.
    when not TowerOnShip() then {
        clearscreen.
        print "Roll Angle: " + round(RollAngle,1) + "°".
        print "Position Error: " + round(PosDiff, 2) + "m".
        print "AngleUp: " + round(vAng(up:vector,facing:forevector))+"°".
        wait 0.001.
        if not TowerOnShip() {
            return true.
        } else {
            if not BoosterSingleEngines MidGimbMod:doaction("free gimbal", true).
            if not BoosterSingleEngines and Block3Cluster Mid2GimbMod:doaction("free gimbal", true).
            if not BoosterSingleEngines CtrGimbMod:doaction("free gimbal", true).
            sendMessage(Vessel(TargetOLM), ("ReDock")).
        }
    }
    if abs(RollAngle) < 5 and airspeed < 2 and PosDiff < 0.4 * Scale {
        clearscreen.
        print "Booster recovery in progress..".
        HUDTEXT("Wait for Booster docking to start..", 5, 2, 20, green, false).
        when abs(RollAngle) > 5 and not TowerOnShip() or PosDiff > 1.5 * Scale and not TowerOnShip() then {
            sendMessage(Vessel(TargetOLM), "EmergencyStop").
            print "Emergency Shutdown commanded! Roll Angle exceeded: " + round(RollAngle, 1).
            HUDTEXT("Emergency Reset commanded! Roll Angle exceeded: " + round(RollAngle, 1), 10, 2, 20, red, false).
            sendMessage(Vessel(TargetOLM), "MechazillaPushers,0,0.2," + maxpusherengage + ",true").
            wait 5.
            sendMessage(Vessel(TargetOLM), "MechazillaPushers,0,0.2," + maxpusherengage + ",false").
            wait 3.
            sendMessage(Vessel(TargetOLM), "MechazillaStabilizers," + maxstabengage).
            wait 1.
            reboot.
        }

        when PosDiff > 0.4 * Scale then {
            HUDTEXT("Wait for Booster to stabilize..", 5, 2, 20, yellow, false).
            set t to time:seconds.
            until time:seconds > t + 5 {wait 0.}
            set t to time:seconds.
            return true.
        }
        until time:seconds > t + 5 {wait 0.}

        sendMessage(Vessel(TargetOLM), ("MechazillaHeight," + round(BoosterDockingHeight, 2) + ",0.4")).
        DeactivateGridFins().
        set LandingTime to time:seconds.
        when LandingTime + 1 < time:seconds then {
            set ship:control:pitch to 0.1.
            wait 0.3.
            set ship:control:pitch to 0.
        }
        clearscreen.
        HUDTEXT("Booster docking in progress..", 50, 2, 20, green, false).

        when time:seconds > LandingTime + 50 * Scale and not (BoosterDocked) then {
            HUDTEXT("Docking Booster..", 10, 2, 20, green, false).
            sendMessage(Vessel(TargetOLM), ("MechazillaHeight," + round(BoosterDockingHeight - 0.3*Scale, 2) + ",0.05")).
            wait 6 * Scale.
            sendMessage(Vessel(TargetOLM), ("MechazillaHeight," + round(BoosterDockingHeight, 2) + ",0.05")).
            wait 6 * Scale.
            return false.
        }
        when TowerOnShip() then {
            set BoosterDocked to true.
        }

        when BoosterDocked then {
            HUDTEXT("Booster Docked! Resetting tower..", 20, 2, 20, green, false).
            sendMessage(Vessel(TargetOLM), ("MechazillaHeight," + round(BoosterDockingHeight + 3*Scale, 2) + ",0.5")).
            sendMessage(Vessel(TargetOLM), "MechazillaArms,8.4,2.5,35,true").
            set DockedTime to time:seconds.
            if ship:partstitled("Starship Orbital Launch Mount"):length > 0 {
                if ship:partstitled("Starship Orbital Launch Mount")[0]:getmodule("ModuleAnimateGeneric"):hasevent("open clamps + qd") {
                    ship:partstitled("Starship Orbital Launch Mount")[0]:getmodule("ModuleAnimateGeneric"):DoAction("toggle clamps + qd", true).
                }
            }
            when time:seconds > DockedTime + 7.5 then {
                sendMessage(Vessel(TargetOLM), "MechazillaHeight,0,0.6").
                sendMessage(Vessel(TargetOLM), "MechazillaArms,8.4,5,35,true").
                sendMessage(Vessel(TargetOLM), ("MechazillaPushers,0,1," + (12.5 * Scale) + ",true")).
                sendMessage(Vessel(TargetOLM), "MechazillaHeight,1,1.2").
                if not oldArms {sendMessage(Vessel(TargetOLM), "MechazillaStabilizers,0").}
                when time:seconds > DockedTime + 20 then {
                    sendMessage(Vessel(TargetOLM), "MechazillaArms,8.4,5,90,true").
                    when time:seconds > DockedTime + 30 then {
                        set TowerReset to true.
                        HUDTEXT("Booster recovery complete, tower has been reset!", 10, 2, 20, green, false).
                        reboot.
                    }
                }
            }
        }
    }
    else {
        clearscreen.
        sendMessage(Vessel(TargetOLM), "EmergencyStop").
        print "Emergency Shutdown commanded! Roll Angle exceeded: " + round(RollAngle, 1).
        HUDTEXT("Emergency Reset commanded! Roll Angle exceeded: " + round(RollAngle, 1), 10, 2, 20, red, false).
        sendMessage(Vessel(TargetOLM), "MechazillaPushers,0,0.2," + maxpusherengage + ",true").
        wait 5.
        sendMessage(Vessel(TargetOLM), "MechazillaPushers,0,0.2," + maxpusherengage + ",false").
        wait 3.
        sendMessage(Vessel(TargetOLM), "MechazillaStabilizers," + maxstabengage).
        wait 1.
        reboot.
    }
}

function ActivateGridFins {
    if GG {
    for fin in GridFins {
        if fin:hasmodule("ModuleControlSurface") {
            fin:getmodule("ModuleControlSurface"):DoAction("activate pitch controls", true).
            fin:getmodule("ModuleControlSurface"):DoAction("activate yaw control", true).
            fin:getmodule("ModuleControlSurface"):DoAction("activate roll control", true).
        }
        if fin:hasmodule("SyncModuleControlSurface") {
            fin:getmodule("SyncModuleControlSurface"):DoAction("activate pitch controls", true).
            fin:getmodule("SyncModuleControlSurface"):DoAction("activate yaw control", true).
            fin:getmodule("SyncModuleControlSurface"):DoAction("activate roll control", true).
        }
    }
    }
}


function DeactivateGridFins {
    if GG {
        for fin in GridFins {
            if fin:hasmodule("ModuleControlSurface") {
                fin:getmodule("ModuleControlSurface"):DoAction("deactivate pitch control", true).
                fin:getmodule("ModuleControlSurface"):DoAction("deactivate yaw control", true).
                fin:getmodule("ModuleControlSurface"):DoAction("deactivate roll control", true).
            }
            if fin:hasmodule("SyncModuleControlSurface") {
                fin:getmodule("SyncModuleControlSurface"):DoAction("deactivate pitch control", true).
                fin:getmodule("SyncModuleControlSurface"):DoAction("deactivate yaw control", true).
                fin:getmodule("SyncModuleControlSurface"):DoAction("deactivate roll control", true).
            }
        }
    }
}


function SetGridFinAuthority {
    parameter x.
    for fin in GridFins {
        if fin:hasmodule("ModuleControlSurface") {
            fin:getmodule("ModuleControlSurface"):SetField("authority limiter", x).
        }
        if fin:hasmodule("SyncModuleControlSurface") {
            fin:getmodule("SyncModuleControlSurface"):SetField("authority limiter", x).
        }
    }
}


function CheckFuel {
    set NoseUp to (vdot(ship:facing:forevector, up:vector) > 0).
    if not BoosterLanded and (not VentAllowed or not NoseUp) {
        if SinglePartBooster and BoosterCore:hassuffix("thrust") {
            if BoosterCore:thrust > 0 BoosterCore:shutdown.
        }
        else if not SinglePartBooster and FWD:hassuffix("thrust") {
            if FWD:thrust > 0 for vent in DumpVents if not vent:istype("Boolean") vent:doaction("shutdown engine", true).
        }
    }
    else if not BoosterLanded and VentAllowed and NoseUp and LFBooster > LFBoosterFuelCutOff {
        if SinglePartBooster and BoosterCore:hassuffix("thrust") {
            if BoosterCore:thrust = 0 BoosterCore:activate.
        }
        else if not SinglePartBooster and FWD:hassuffix("thrust") {
            if FWD:thrust = 0 for vent in DumpVents if not vent:istype("Boolean") vent:doaction("activate engine", true).
        }
    }
    for res in bCH4Tank:resources {
        if res:name = "LiquidFuel" {
            set LFBooster to res:amount.
            set LFBoosterCap to res:capacity.
            if LFBooster < LFBoosterFuelCutOff and not BoosterLanded and SinglePartBooster {
                BoosterCore:shutdown.
            } else if LFBooster < (LFBoosterFuelCutOff*1.1) and not BoosterLanded and (ship:partsnamed("FNB.BL1.BOOSTERLOX"):length > 0) DumpVents[1]:doaction("shutdown engine", true).
        }
        if res:name = "LqdMethane" or res:name = "CooledLqdMethane" {
            set LFBooster to res:amount.
            set LFBoosterCap to res:capacity.
            if LFBooster < LFBoosterFuelCutOff and not BoosterLanded and SinglePartBooster {
                BoosterCore:shutdown.
            } else if LFBooster < (LFBoosterFuelCutOff*1.1) and not BoosterLanded and (ship:partsnamed("FNB.BL1.BOOSTERLOX"):length > 0) DumpVents[1]:doaction("shutdown engine", true).
        }
        if res:name = "Oxidizer" or res:name = "LqdOxygen" or res:name = "CooledLqdOxygen" {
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
            if res:name = "Oxidizer" or res:name = "LqdOxygen" or res:name = "CooledLqdOxygen" {
                set OxBooster to res:amount.
                set OxBoosterCap to res:capacity.
                if ((LFBoosterFuelCutOff*1.1)/LFBoosterCap) > OxBooster/OxBoosterCap DumpVents[0]:doaction("shutdown engine", true).
            }
        }
        for res in BoosterCore:resources {
            if res:name = "Oxidizer" or res:name = "LqdOxygen" or res:name = "CooledLqdOxygen" {
                set OxBooster to res:amount.
                set OxBoosterCap to res:capacity.
                if ((LFBoosterFuelCutOff*1.1)/LFBoosterCap) > OxBooster/OxBoosterCap DumpVents[0]:doaction("shutdown engine", true).
            }
        }
        if ship:partsnamed("FNB.BL1.BOOSTERLOX"):length = 0 and ship:partsnamed("FNB.BL3.BOOSTERLOX"):length = 0 for res in FWD:resources {
            if res:name = "LqdMethane" or res:name = "CooledLqdMethane" {
                set boosterCH4 to boosterCH4 + res:amount.
                set boosterCH4Cap to boosterCH4Cap + res:capacity.
                set methane to true.
            }
            if res:name = "LiquidFuel" {
                set boosterCH4 to boosterCH4 + res:amount.
                set boosterCH4Cap to boosterCH4Cap + res:capacity.
                set methane to false.
            }
        }
    }
}


function RefuelBooster {
    sendMessage(Processor(volume("OrbitalLaunchMount")), "ToggleReFueling,true").
    until BoosterFueled {
        CheckFuel().
        if OxBooster/OxBoosterCap > 0.9 and LFBooster > LFBoosterFuelCutOff set BoosterFueled to true.
    }
    sendMessage(Processor(volume("OrbitalLaunchMount")), "ToggleReFueling,false").
}


function BoosterStaticFire {
    if (BoosterSingleEngines or defined BoosterEngines) and defined bLOXTank and defined bCH4Tank {
        set BoosterStaticFireRunning to true.
        set LaunchStand to ship:partstitled("Starship Orbital Launch Mount")[0].
        for x in range(0, LaunchStand:modules:length) {
            if LaunchStand:getmodulebyindex(x):hasaction("toggle fueling") or LaunchStand:getmodulebyindex(x):name:contains("ModuleGenerator") { 
                set FuelingModuleNr to x+1.
                break.
            }
        }
        if boosterCH4 < 8 or boosterLOX < 90 {
            hudtext("Fueling..",8,2,18,yellow,false).
            if LaunchStand:getmodulebyindex(FuelingModuleNr):HasEvent("Start Fueling") {
                LaunchStand:getmodulebyindex(FuelingModuleNr):DoEvent("Start Fueling").
            }
            until boosterCH4 > 16 and boosterLOX > 90 {
                for res in bCMNDome:resources {
                    if res:name:contains("Ox") {
                        if boosterLOX < 91 set res:enabled to true.
                        else set res:enabled to false.
                    }
                    if res:name:contains("Methane") {
                        if boosterCH4 < 17 set res:enabled to true.
                        else set res:enabled to false.
                    }
                }
                if BoosterType:contains("Block3") {
                    for res in bLOXTank:resources {
                        if res:name:contains("Ox") {
                            if boosterLOX < 91 set res:enabled to true.
                            else set res:enabled to false.
                        }
                        if res:name:contains("Methane") {
                            if boosterCH4 < 17 set res:enabled to true.
                            else set res:enabled to false.
                        }
                    }
                    for res in BoosterEngines[0]:resources {
                        if res:name:contains("Ox") {
                            if boosterLOX < 91 set res:enabled to true.
                            else set res:enabled to false.
                        }
                        if res:name:contains("Methane") {
                            if boosterCH4 < 17 set res:enabled to true.
                            else set res:enabled to false.
                        }
                    }
                    for res in bCH4Tank:resources {
                        if res:name:contains("Ox") {
                            if boosterLOX < 91 set res:enabled to true.
                            else set res:enabled to false.
                        }
                        if res:name:contains("Methane") {
                            if boosterCH4 < 17 set res:enabled to true.
                            else set res:enabled to false.
                        }
                    }
                    for res in FWD:resources {
                        if res:name:contains("Ox") {
                            if boosterLOX < 91 set res:enabled to true.
                            else set res:enabled to false.
                        }
                        if res:name:contains("Methane") {
                            if boosterCH4 < 17 set res:enabled to true.
                            else set res:enabled to false.
                        }
                    }
                }
                wait 0.2.
            }
            if LaunchStand:getmodulebyindex(FuelingModuleNr):HasEvent("Stop Fueling") {
                LaunchStand:getmodulebyindex(FuelingModuleNr):DoEvent("Stop Fueling").
            }
        }
        HUDTEXT("Initiating Static Fire..", 10, 2, 24, yellow, false).
        CheckFuel().
        if LFBooster > LFBoosterFuelCutOff {
            for res in bCH4Tank:resources {
                if res:name:contains("Methane") or res:name = "LiquidFuel" set res:enabled to false.
            }
        }
        if OxBooster/OxBoosterCap < 0.9 or LFBooster < LFBoosterFuelCutOff {
            RefuelBooster().
            until BoosterFueled {wait 0.03.}
        }
        for res in bCH4Tank:resources {
            if res:name:contains("Methane") or res:name = "LiquidFuel" set res:enabled to true.
        }
        set missionTimer to time:seconds + 15.
        until time:seconds - missionTimer > -10 {
            wait 0.03.
        }
        sendMessage(processor(volume("OrbitalLaunchMount")), "StaticFire,"+missionTimer).
        until time:seconds - missionTimer > -2 {
            wait 0.03.
        }
        lock throttle to 1.
        if not BoosterSingleEngines BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):DOACTION("next engine mode", true).
        wait 0.
        if not BoosterSingleEngines BoosterEngines[0]:getmodule("ModuleEnginesFX"):doaction("activate engine", true).
        else {
            for eng in BoosterSingleEnginesRC if eng:hassuffix("activate") if eng:activate.
        }
        until time:seconds - missionTimer > -1 {
            wait 0.03.
        }
        if not BoosterSingleEngines BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):DOACTION("previous engine mode", true). 
        else {
            set y to 0.
            for eng in BoosterSingleEnginesRB {
                if y = 3 or y = 7 or y = 11 or y = 15  or y = 19 {}
                else if eng:hassuffix("activate") if eng:activate.
                set y to y + 1.
            }
            set inactiveEng to List(3,7,11,15,19).
        }
        until time:seconds - missionTimer > -0.3 {
            wait 0.03.
        }
        if BoosterSingleEngines {
            set y to 0.
            for eng in BoosterSingleEnginesRB {
                if eng:hassuffix("activate") if inactiveEng:contains(y) if eng:activate.
                set y to y + 1.
            }
        }
        until time:seconds - missionTimer > 6 {
            wait 0.03.
        }
        if BoosterSingleEngines {
        set y to 0.
        until y > 3 {
            if BoosterSingleEnginesRB[y]:hassuffix("activate") BoosterSingleEnginesRB[y]:shutdown.
            if BoosterSingleEnginesRB[y+4]:hassuffix("activate") BoosterSingleEnginesRB[y+4]:shutdown.
            if BoosterSingleEnginesRB[y+8]:hassuffix("activate") BoosterSingleEnginesRB[y+8]:shutdown.
            if BoosterSingleEnginesRB[y+12]:hassuffix("activate") BoosterSingleEnginesRB[y+12]:shutdown.
            if BoosterSingleEnginesRB[y+16]:hassuffix("activate") BoosterSingleEnginesRB[y+16]:shutdown.
            set y to y + 1.
            wait 0.05.
        }
        set y to 0.
        until y > 1 {
            if BoosterSingleEnginesRC[y+3]:hassuffix("activate") BoosterSingleEnginesRC[y+3]:shutdown.
            if BoosterSingleEnginesRC[y+5]:hassuffix("activate") BoosterSingleEnginesRC[y+5]:shutdown.
            if BoosterSingleEnginesRC[y+7]:hassuffix("activate") BoosterSingleEnginesRC[y+7]:shutdown.
            if BoosterSingleEnginesRC[y+9]:hassuffix("activate") BoosterSingleEnginesRC[y+9]:shutdown.
            if BoosterSingleEnginesRC[y+11]:hassuffix("activate") BoosterSingleEnginesRC[y+11]:shutdown.
            set y to y + 1.
            wait 0.05.
        }
        if BoosterSingleEnginesRC[0]:hassuffix("activate") BoosterSingleEnginesRC[0]:shutdown.
        if BoosterSingleEnginesRC[1]:hassuffix("activate") BoosterSingleEnginesRC[1]:shutdown.
        if BoosterSingleEnginesRC[2]:hassuffix("activate") BoosterSingleEnginesRC[2]:shutdown.
        }
        else {
            BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):DOACTION("next engine mode", true).
            wait 0.2.
            BoosterEngines[0]:getmodule("ModuleEnginesFX"):doaction("shutdown engine", true).
        }
        lock throttle to 0.
        unlock throttle.
        until time:seconds - missionTimer > 10 {
            wait 0.03.
        }
        hudtext("Static Fire Complete",3,5,24,green,true).
        set BoosterStaticFireRunning to false.
    }
    set BoosterStaticFireRunning to false.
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

    if distance = "default" {
        set ship:loaddistance:flying:unload to 22500.
        set ship:loaddistance:flying:load to 2250.
        wait 0.001.
        set ship:loaddistance:flying:pack to 25000.
        set ship:loaddistance:flying:unpack to 2000.
        wait 0.001.
        set ship:loaddistance:suborbital:unload to 15000.
        set ship:loaddistance:suborbital:load to 2250.
        wait 0.001.
        set ship:loaddistance:suborbital:pack to 10000.
        set ship:loaddistance:suborbital:unpack to 200.
        wait 0.001.
        set ship:loaddistance:landed:unload to 2500.
        set ship:loaddistance:landed:load to 2250.
        wait 0.001.
        set ship:loaddistance:landed:pack to 350.
        set ship:loaddistance:landed:unpack to 200.
        wait 0.001.
    }
    else if distance = "low" {
        set ship:loaddistance:flying:unload to 22500.
        set ship:loaddistance:flying:load to 4250.
        wait 0.001.
        set ship:loaddistance:flying:pack to 25000.
        set ship:loaddistance:flying:unpack to 4000.
        wait 0.001.
        set ship:loaddistance:suborbital:unload to 15000.
        set ship:loaddistance:suborbital:load to 4250.
        wait 0.001.
        set ship:loaddistance:suborbital:pack to 10000.
        set ship:loaddistance:suborbital:unpack to 400.
        wait 0.001.
        set ship:loaddistance:landed:unload to 8500.
        set ship:loaddistance:landed:load to 4250.
        wait 0.001.
        set ship:loaddistance:landed:pack to 3500.
        set ship:loaddistance:landed:unpack to 2000.
        wait 0.001.
    }
    else {
        set ship:loaddistance:flying:unload to distance.
        set ship:loaddistance:flying:load to distance - 5000.
        wait 0.001.
        set ship:loaddistance:flying:pack to distance - 2500.
        set ship:loaddistance:flying:unpack to distance - 10000.
        wait 0.001.
        set ship:loaddistance:suborbital:unload to distance.
        set ship:loaddistance:suborbital:load to distance - 5000.
        wait 0.001.
        set ship:loaddistance:suborbital:pack to distance - 2500.
        set ship:loaddistance:suborbital:unpack to distance - 10000.
        wait 0.001.
        set ship:loaddistance:landed:unload to distance.
        set ship:loaddistance:landed:load to distance - 5000.
        wait 0.001.
        set ship:loaddistance:landed:pack to distance - 2500.
        set ship:loaddistance:landed:unpack to distance - 10000.
        wait 0.001.
    }
}


function sendMessage{
    parameter ves, msg.
    set cnx to ves:connection.
    if cnx:isconnected {
        if cnx:sendmessage(msg) {
            print "message sent..(" + msg + ")".
        }
        else {
            print "message could not be sent..".
        }.
    }
    else {
        print "connection could not be established..".
    }
}


function SetRcsLimit {
    parameter limit.
    bCH4Tank:getmodule("ModuleRCSFX"):SetField("thrust limiter", limit).
    FWD:getmodule("ModuleRCSFX"):SetField("thrust limiter", limit).
    if BoosterType:contains("Block3") or ship:partsnamed("FNB.BL1.BOOSTERLOX"):length > 0 bCMNDome:getmodule("ModuleRCSFX"):SetField("thrust limiter", limit).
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

    if GridfinsType = "Vista" {
        if ship:partsnamed("Sep.Gridfin"):length < GridfinLength set GG to false.
        else set GG to true.
        if ship:partsnamed("Sep.Gridfin"):length < Gridfins:length and ship:partsnamed("Sep.Gridfin"):length > 0 
            set Gridfins to ship:partsnamed("Sep.Gridfin").
    }
    else if GridfinsType = "Block1" {
        if ship:partsnamed("FNB.BL1.BOOSTERGRIDFIN"):length < GridfinLength set GG to false.
        else set GG to true.
        if ship:partsnamed("FNB.BL1.BOOSTERGRIDFIN"):length < Gridfins:length and ship:partsnamed("FNB.BL1.BOOSTERGRIDFIN"):length > 0 
            set Gridfins to ship:partsnamed("FNB.BL1.BOOSTERGRIDFIN").
    }
    else if GridfinsType = "Block3" {
        if ship:partsnamed("Block.3.Fin"):length < GridfinLength and ship:partsnamed("FNB.BL3.BOOSTERFIN"):length < GridfinLength and ship:partsnamed("FNB.BL3.GRIDFIN"):length < GridfinLength set GG to false.
        else set GG to true.
        if ship:partsnamed("Block.3.Fin"):length < Gridfins:length and ship:partsnamed("Block.3.Fin"):length > 0 
            set Gridfins to ship:partsnamed("Block.3.Fin").
        else if ship:partsnamed("FNB.BL3.BOOSTERFIN"):length < Gridfins:length and ship:partsnamed("FNB.BL3.BOOSTERFIN"):length > 0 
            set Gridfins to ship:partsnamed("FNB.BL3.BOOSTERFIN").
        else if ship:partsnamed("FNB.BL3.GRIDFIN"):length < Gridfins:length and ship:partsnamed("FNB.BL3.GRIDFIN"):length > 0 
            set Gridfins to ship:partsnamed("FNB.BL3.GRIDFIN").
    }
    else {
        if ship:partsnamed("SEP."+GridfinsType+".BOOSTER.GRIDFIN"):length < GridfinLength set GG to false.
        else set GG to true.
        if ship:partsnamed("SEP."+GridfinsType+".BOOSTER.GRIDFIN"):length < Gridfins:length and ship:partsnamed("SEP."+GridfinsType+".BOOSTER.GRIDFIN"):length > 0 
            set Gridfins to ship:partsnamed("SEP."+GridfinsType+".BOOSTER.GRIDFIN").
    }

    if not GTn set GTn to true.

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


    if GD and GE and GF and GT and GG and GTn and not cAbort and not offshoreDivert {
        set GfC to true.
    } else {
        set GfC to false.
    }
}


function GUIupdate {

    if vAng(facing:forevector, vxcl(up:vector, landingzone:position - BoosterCore:position)) < 90 set currentPitch to 360-vAng(facing:forevector,up:vector).
    else set currentPitch to vAng(facing:forevector,up:vector).
    if round(currentPitch) = 360 set currentPitch to 0.

    if ShipConnectedToBooster and (ShipType:contains("Block2") or ShipType:contains("Block3")) set bAttitude:style:bg to "starship_img/StackAttitude/Block2/"+round(currentPitch):tostring.
    else if ShipConnectedToBooster set bAttitude:style:bg to "starship_img/StackAttitude/"+round(currentPitch):tostring.
    else set bAttitude:style:bg to "starship_img/BoosterAttitude/"+round(currentPitch):tostring.

    if cAbort set GDlamp:style:bg to "starship_img/telemetry_red".

    if not MaxQ and airspeed > 2 {
        if qCheck = 1 {
            set LastQ to ship:q.
            set qCheck to qCheck + 1.
        } else if qCheck < 10 {
            set qCheck to qCheck + 1.
        }
        else if LastQ > ship:q set MaxQ to true.
        else set qCheck to 1.
    }

    set boosterAltitude to RadarAlt.
    set boosterSpeed to ship:airspeed.
    set boosterThrust to 0.
        set ActiveRB to 0.
        set ActiveRC to 0.

    if BoosterSingleEngines and not findingEngines {
        for eng in BoosterSingleEnginesRB {
            if eng:hassuffix("activate") {
                if eng:thrust > 60*Scale set ActiveRB to ActiveRB + 1.
                set boosterThrust to boosterThrust + eng:thrust.
            }
        }
        for eng in BoosterSingleEnginesRC {
            if eng:hassuffix("activate") {
                if eng:thrust > 60*Scale set ActiveRC to ActiveRC + 1.
                set boosterThrust to boosterThrust + eng:thrust.
            }
        }
        if EngGeom = "" BuildEngineGeometry().
        set EngMask to "".
        set engIdx to 0.
        until engIdx > 12 {
            set engPart to BoosterSingleEnginesRC[engIdx].
            if engPart:hassuffix("activate") and engPart:thrust > 60*Scale set EngMask to EngMask + "1".
            else set EngMask to EngMask + "0".
            set engIdx to engIdx + 1.
        }
        set engIdx to 0.
        until engIdx > 19 {
            set engPart to BoosterSingleEnginesRB[engIdx].
            if engPart:hassuffix("activate") and engPart:thrust > 60*Scale set EngMask to EngMask + "1".
            else set EngMask to EngMask + "0".
            set engIdx to engIdx + 1.
        }
    } 
    else set boosterThrust to BoosterEngines[0]:thrust.

    for res in bLOXTank:resources {
        if res:name = "Oxidizer" or res:name = "LqdOxygen" or res:name = "CooledLqdOxygen" {
            set boosterLOX to res:amount.
            set boosterLOXCap to res:capacity.
        }
    }
    for res in bCH4Tank:resources {
        if res:name = "LqdMethane" or res:name = "CooledLqdMethane" {
            set boosterCH4 to res:amount.
            set boosterCH4Cap to res:capacity.
            set methane to true.
        }
        if res:name = "LiquidFuel" {
            set boosterCH4 to res:amount.
            set boosterCH4Cap to res:capacity.
            set methane to false.
        }
    }
    if not SinglePartBooster {
        for res in BoosterCore:resources {
            if res:name = "Oxidizer" or res:name = "LqdOxygen" or res:name = "CooledLqdOxygen" {
                set boosterLOX to boosterLOX + res:amount.
                set boosterLOXCap to boosterLOXCap + res:capacity.
            }
        }
        for res in FWD:resources {
            if res:name = "LqdMethane" or res:name = "CooledLqdMethane" {
                set boosterCH4 to boosterCH4 + res:amount.
                set boosterCH4Cap to boosterCH4Cap + res:capacity.
                set methane to true.
            }
            if res:name = "LiquidFuel" {
                set boosterCH4 to boosterCH4 + res:amount.
                set boosterCH4Cap to boosterCH4Cap + res:capacity.
                set methane to false.
            }
        }
        for res in bCMNDome:resources {
            if res:name = "Oxidizer" or res:name = "LqdOxygen" or res:name = "CooledLqdOxygen" {
                set boosterLOX to boosterLOX + res:amount.
                set boosterLOXCap to boosterLOXCap + res:capacity.
            }
            if res:name = "LqdMethane" or res:name = "CooledLqdMethane" {
                set boosterCH4 to boosterCH4 + res:amount.
                set boosterCH4Cap to boosterCH4Cap + res:capacity.
                set methane to true.
            }
            if res:name = "LiquidFuel" {
                set boosterCH4 to boosterCH4 + res:amount.
                set boosterCH4Cap to boosterCH4Cap + res:capacity.
                set methane to false.
            }
        }
    }

    set Mode to "NaN".
    if throttle > 0 {
        if not BoosterSingleEngines and boosterThrust > 60*Scale {
            set lastMode to Mode.
            if BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):hasfield("Mode") {
                set Mode to BoosterEngines[0]:getmodule("ModuleSEPEngineSwitch"):getfield("Mode").
            }
            if Mode = lastMode set ModeChanged to false. else set ModeChanged to true.

            if not BoosterType:contains("Block3") {
                if (Mode = "CenterThree" or Mode = "Center Three" or Mode = "Core") and ModeChanged {
                    set ActiveRC to 3.
                    set x to 1.
                    until x > 3 {
                        set EngClusterDisplay[x-1]:style:bg to "starship_img/EngPicBooster/"+x.
                        set x to x+1.
                    }
                    until x > 33 {
                        set EngClusterDisplay[x-1]:style:bg to "starship_img/EngPicBooster/0".
                        set x to x+1.
                    }
                } else if (Mode = "2Inner" or Mode = "MiddleTwo") and ModeChanged {
                    set ActiveRC to 5.
                    set x to 1.
                    until x > 13 {
                        if x = 1 or x = 2 or x = 3 or x = 7 or x = 11 set EngClusterDisplay[x-1]:style:bg to "starship_img/EngPicBooster/"+x.
                        else set EngClusterDisplay[x-1]:style:bg to "starship_img/EngPicBooster/0".
                        set x to x+1.
                    }
                    until x > 33 {
                        set EngClusterDisplay[x-1]:style:bg to "starship_img/EngPicBooster/0".
                        set x to x+1.
                    }
                } else if (Mode = "Middle Inner" or Mode = "Inner" or Mode = "Middle Ten" or Mode = "MiddleEight") and ModeChanged {
                    set ActiveRC to 13.
                    set x to 1.
                    until x > 13 {
                        set EngClusterDisplay[x-1]:style:bg to "starship_img/EngPicBooster/"+x.
                        set x to x+1.
                    }
                    until x > 33 {
                        set EngClusterDisplay[x-1]:style:bg to "starship_img/EngPicBooster/0".
                        set x to x+1.
                    }
                } else if (Mode = "All Engines" or Mode = "All" or Mode = "Outer Twenty" or Mode = "OuterTwenty") and ModeChanged {
                    set ActiveRC to 33.
                    set x to 1.
                    until x > 33 {
                        set EngClusterDisplay[x-1]:style:bg to "starship_img/EngPicBooster/"+x.
                        set x to x+1.
                    }
                }
            } else {
                if (Mode = "CenterThree" or Mode = "Center Three" or Mode = "Core") and ModeChanged {
                    set ActiveRC to 3.
                    set x to 1.
                    until x > 3 {
                        set EngClusterDisplay[x-1]:style:bg to "starship_img/EngPicBooster3/"+x.
                        set x to x+1.
                    }
                    until x > 33 {
                        set EngClusterDisplay[x-1]:style:bg to "starship_img/EngPicBooster3/0".
                        set x to x+1.
                    }
                } else if (Mode = "2Inner" or Mode = "MiddleTwo" or Mode = "Middle Two") and ModeChanged {
                    set ActiveRC to 5.
                    set x to 1.
                    until x > 13 {
                        if x = 1 or x = 2 or x = 3 or x = 6 or x = 11 set EngClusterDisplay[x-1]:style:bg to "starship_img/EngPicBooster3/"+x.
                        else set EngClusterDisplay[x-1]:style:bg to "starship_img/EngPicBooster3/0".
                        set x to x+1.
                    }
                    until x > 33 {
                        set EngClusterDisplay[x-1]:style:bg to "starship_img/EngPicBooster3/0".
                        set x to x+1.
                    }
                } else if (Mode = "Middle Inner" or Mode = "Inner" or Mode = "Middle Ten" or Mode = "MiddleEight" or Mode = "Middle Eight") and ModeChanged {
                    set ActiveRC to 13.
                    set x to 1.
                    until x > 13 {
                        set EngClusterDisplay[x-1]:style:bg to "starship_img/EngPicBooster3/"+x.
                        set x to x+1.
                    }
                    until x > 33 {
                        set EngClusterDisplay[x-1]:style:bg to "starship_img/EngPicBooster3/0".
                        set x to x+1.
                    }
                } else if (Mode = "All Engines" or Mode = "All" or Mode = "Outer Twenty" or Mode = "OuterTwenty") and ModeChanged {
                    set ActiveRC to 33.
                    set x to 1.
                    until x > 33 {
                        set EngClusterDisplay[x-1]:style:bg to "starship_img/EngPicBooster3/"+x.
                        set x to x+1.
                    }
                } else if Mode = "NaN" {
                    print("Mode not found").
                }
            }
        } 
        else if boosterThrust > 60*Scale and not findingEngines {
            set z to 1.
            if ShipConnectedToBooster or BoosterType:contains("Block3") { 
                for uieng in BoosterSingleEnginesRB {
                    if uieng:hassuffix("activate") and not BoosterType:contains("Block3") {
                        if uieng:thrust > 60*Scale set EngClusterDisplay[z+12]:style:bg to "starship_img/EngPicBooster/" + (z+13).
                        else set EngClusterDisplay[z+12]:style:bg to "starship_img/EngPicBooster/0".
                    }
                    else if uieng:hassuffix("activate") {
                        if uieng:thrust > 60*Scale set EngClusterDisplay[z+12]:style:bg to "starship_img/EngPicBooster3/" + (z+13).
                        else set EngClusterDisplay[z+12]:style:bg to "starship_img/EngPicBooster3/0".
                    }
                    set z to z+1.
                }
                set z to 1.
            }
            for uieng in BoosterSingleEnginesRC {
                if uieng:hassuffix("activate") and not BoosterType:contains("Block3") {
                    if uieng:thrust > 60*Scale set EngClusterDisplay[z-1]:style:bg to "starship_img/EngPicBooster/" + (z).
                    else set EngClusterDisplay[z-1]:style:bg to "starship_img/EngPicBooster/0".
                }
                else if uieng:hassuffix("activate") {
                    if uieng:thrust > 60*Scale set EngClusterDisplay[z-1]:style:bg to "starship_img/EngPicBooster3/" + (z).
                    else set EngClusterDisplay[z-1]:style:bg to "starship_img/EngPicBooster3/0".
                }
                set z to z+1.
            }
        } 
        else 
            for EngLbl in EngClusterDisplay {
                set EngLbl:style:bg to "starship_img/EngPicBooster/0".
            }
    }
    else {
        for EngLbl in EngClusterDisplay {
            set EngLbl:style:bg to "starship_img/EngPicBooster/0".
        }
    }

    set bSpeed:text to "<b><size=24>SPEED</size>          </b> " + round(boosterSpeed*3.6) + " <size=24>KM/H</size>".
    if boosterAltitude > 99999 {
        set bAltitude:text to "<b><size=24>ALTITUDE</size>       </b> " + round(boosterAltitude/1000) + " <size=24>KM</size>".
    } else if boosterAltitude > 999 {
        set bAltitude:text to "<b><size=24>ALTITUDE</size>       </b> " + round(boosterAltitude/1000,1) + " <size=24>KM</size>".
    } else {
        set bAltitude:text to "<b><size=24>ALTITUDE</size>      </b> " + round(boosterAltitude) + " <size=24>M</size>".
    }
    set bThrust:text to "<b>Thrust: </b> " + round(boosterThrust) + " kN" + "          Throttle: " + max(0,min(round(throttle,2)*100,100)) + "%".

    set boosterLOX to boosterLOX*100/boosterLOXCap.
    set boosterCH4 to boosterCH4*100/boosterCH4Cap.

    set bLOXLabel:text to "<b>LOX</b>   ".
    set bLOXSlider:style:overflow:right to -196*TScale + 2*round(boosterLOX,1)*TScale.
    set bLOXNumber:text to round(boosterLOX,1) + "%".

    if methane {
        set bCH4Label:text to "<b>CH4</b>   ".
        set bCH4Slider:style:overflow:right to -196*TScale + 2*round(boosterCH4,1)*TScale.
        set bCH4Number:text to round(boosterCH4,1) + "%".
    } else {
        set bCH4Label:text to "<b>Fuel</b>   ".
        set bCH4Slider:style:overflow:right to -196*TScale + 2*round(boosterCH4,1)*TScale.
        set bCH4Number:text to round(boosterCH4,1) + "%".
    }

    if boosterLOX < 1 and boosterLOX > 0.5 set bLOXSlider:style:bg to "starship_img/telemetry_fuel_grey".
    else if boosterLOX < 0.5 set bLOXSlider:style:bg to "".
    else set bLOXSlider:style:bg to "starship_img/telemetry_fuel".
    if boosterCH4 < 1 and boosterCH4 > 0.5 set bCH4Slider:style:bg to "starship_img/telemetry_fuel_grey".
    else if boosterCH4 < 0.5 set bCH4Slider:style:bg to "".
    else set bCH4Slider:style:bg to "starship_img/telemetry_fuel".

    set missionTimerNow to time:seconds-missionTimer.
    if missionTimerNow < 0 {
        set missionTimerNow to -missionTimerNow.
        set TMinus to true.
    } 
    else set TMinus to false.

    set hoursV to missionTimerNow/60/60.
    set Thours to round(hoursV).
    if hoursV < Thours set Thours to Thours - 1.

    set minV to missionTimerNow/60 - Thours*60.
    set Tminutes to round(minV).
    if minV < Tminutes set Tminutes to Tminutes - 1.

    set Tseconds to missionTimerNow - Thours*60*60 - Tminutes*60.
    set Tseconds to floor(Tseconds).

    if Thours < 9.1 set Thours to "0"+Thours.
    if Tminutes < 9.1 set Tminutes to "0"+Tminutes.
    if Tseconds < 9.1 set Tseconds to "0"+Tseconds.

    if TMinus set missionTimeLabel:text to "T- "+Thours+":"+Tminutes+":"+Tseconds.
    else set missionTimeLabel:text to "T+ "+Thours+":"+Tminutes+":"+Tseconds.


    if flipStartTime > 0 {
        if RSS set PollTimer to flipStartTime+45-Block3PollTime-time:seconds.    
        else if KSRSS set PollTimer to flipStartTime+55-Block3PollTime-time:seconds.    
        else set PollTimer to flipStartTime+50-Block3PollTime-time:seconds.
    } 
    if GfC set message4:text to "Current decision: <b><color=green>GO</color></b>".
    else set message4:text to "Current decision: <b><color=red>NOGo</color></b>".

    if GT set data1:text to "Tower: <b><color=green>GO</color></b>".
    else set data1:text to "Tower: <b><color=red>NOGo</color></b>".

    if GE set data2:text to "Engines: <b><color=green>GO</color></b>".
    else set data2:text to "Engines: <b><color=red>NOGo</color></b>".

    if GF set data25:text to "Fuel: <b><color=green>GO</color></b>".
    else set data25:text to "Fuel: <b><color=red>NOGo</color></b>".

    if GG set data3:text to "Gridfins: <b><color=green>GO</color></b>".
    else set data3:text to "Gridfins: <b><color=red>NOGo</color></b>".

    if GTn set data35:text to "Tanks: <b><color=green>GO</color></b>".
    else set data35:text to "Tanks: <b><color=red>NOGo</color></b>".

    if GD set data4:text to "Flight Director: <b><color=green>GO</color></b>".
    else set data4:text to "Flight Director: <b><color=red>NOGo</color></b>".

    if PollTimer < 0 {
        if HSRJet {
            set message3:text to "<size=13>HSR Jettison</size>".
        } else {
            set message3:text to "<size=13><b>NO</b> HSR Jettison</size>".
        }
        if PollTimer < -1.5 {
            set message0:text to "<b>Status:</b>".
            if GfC {
                set message1:text to "<color=green>GO</color> for Catch".
            } else {
                set message1:text to "<color=yellow>Offshore divert</color>".
            }
        }
    } else if PollTimer < 10 {
        set message3:text to "Poll ending in: <color=red>" + round(PollTimer) + "</color>s".
    } else if PollTimer < 20 {
        set message3:text to "Poll ending in: <color=yellow>" + round(PollTimer) + "</color>s".
    } else {
        set message3:text to "Poll ending in: " + round(PollTimer) + "s".
    }

    if cAbort {
        set message1:text to "<b><color=red>ABORT</color></b>".
    }

    set RaptorMeasured to 0.
    if ActiveRC >= 3 and ship:availablethrust > 0 {
        set RaptorMeasured to ship:availablethrust / ActiveRC.
    }
    if RaptorMeasured > 300 and RaptorMeasured < 900 {
        set RaptorThrustLive to RaptorMeasured.
    }
}

function LogBoosterFlightData {
    if not LogData return.
    if not homeconnection:isconnected return.

    if PrevLogTime = 0 {
        set PrevLogTime to time:seconds.
        LOG "MET,Phase,RadarAlt,Alt,VSpd,Airspeed,DistToTgt_km,LngErr,LatErr,AoA,Throttle,Mass_t,SteerErr,RollErr,RollFrozen,TopVsUp,CmdTopVsUp,FlipCmd,EngAct,EngMask,LF,LFCutoff,EvMaxQ,EvSep,EvSeco,EvLand,LiftoffMass_t,LiftoffTWR,ArmAngle,ArmSpeed,BoosterRot,LandingBurnAlt,TotalstopDist,TargetMidShutdown,MidShutdownSpeed,ReqDecel,LandingRatio,RaptorkN,MaxDecel,MaxDecel5,GS,LngSet,LngCtrl,LatCtrl,LngMaxOut,TgtErr,NoseVsTgt,PredGS,TgtAlong,TgtSide,ArmsClosed,RotRate,Scale,GlideD,BoostH,Ox,OxPct,HdgFix,HdgAz,RotAct,EngAlong,EngSide,CoreAlong,CoreSide,HingeDist,HingeAng,VelAlong,VelSide,TiltAlong,TiltSide,LagAlong,LagSide,AngVel,Rcs,GimPitch,GimYaw" to "0:/BoosterFlightData.csv".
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
    if defined ArmSpeed set armS to ArmSpeed.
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
    if defined tgtError set terr to round(tgtError, 2).
    local fta is -1.
    if defined ErrorVector set fta to round(vAng(facing:forevector, vxcl(up:vector, -ErrorVector)), 1).
    local pgs is -1.
    if defined PredictGSVec set pgs to round(PredictGSVec:mag, 2).
    local armsCl is 0.
    if ArmsCloseSent set armsCl to 1.
    local rrate is 0.
    if defined RotRate set rrate to round(RotRate, 3).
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
        local ev is vxcl(up:vector, BoosterEngines[0]:position - CatchPos + CatchLagVec).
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
        set lgal to round(vdot(CatchLagVec, hx), 2).
        set lgsd to round(vdot(CatchLagVec, sx), 2).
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
        + "," + gimY) to "0:/BoosterFlightData.csv".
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
            if BoosterType:contains("Block3") set lit to (i = 1 or i = 2 or i = 3 or i = 6 or i = 11).
            else set lit to (i = 1 or i = 2 or i = 3 or i = 7 or i = 11).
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

function ClosingAngle {
    set EarlyAngle to (40/(1+constant:e^(-2.5*((RadarRatio) - 3)))) + 10.
    set LateAngle to (1.5/(1+constant:e^(-10*((RadarRatio) - 0.5)))).

    set angle to LateAngle*EarlyAngle.
    if RadarRatio > 0.1 set angle to max(angle, 14).
    if BoosterLanded set angle to 0.
    return round(angle,2).
}

function ClosingSpeed {
    if angle > 20 set speed to 8.
    else if angle > 10 set speed to 14.
    else set speed to 24.
    if HighIncl set speed to speed*2.4.
    else if BoosterRot > 15 or BoosterRot < 2 set speed to speed * 2.
    else if BoosterRot > 12 or BoosterRot < 5 set speed to speed * 1.5.
    if fastSticks set speed to speed * 2.4.

    return min(max(round(speed,1),8),12).
}


function TowerHasArms {
    parameter TowerVsl.
    return TowerVsl:PARTSNAMEDPATTERN("Chopstick|OLIT[ ._]MZ"):length > 0.
}


function SetStarshipActive {
    if KUniverse:activevessel = vessel(ship:name) and time:seconds > lastVesselChange + 2 and StarshipExists {
        if RSS {
            SetLoadDistances(1650000).
        }
        else if KSRSS {
            SetLoadDistances(1000000).
        }
        else {
            SetLoadDistances(350000).
        }
        HUDTEXT("Setting focus to Ship..", 3, 2, 20, yellow, false).
        KUniverse:forceactive(vessel(starship)).
        set lastVesselChange to time:seconds.
    }
    else {}
}
