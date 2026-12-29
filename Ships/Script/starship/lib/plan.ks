@lazyglobal off.

local planPage is 0.

function PlanKnown { return body:atm:exists and body:radius > 1400000. }

function PlanKey {
    local tail0 is choose "" if ShipKind() = "Block3" else ShipKind().
    if body:radius > 5000000 { return "PlanUseReal" + tail0. }
    return "PlanUseQuarter" + tail0.
}

function PlanBook {
    if not planPage:istype("Lexicon") {
        set planPage to ShipNumbers()["plan"].
        set planPage["use"] to SettingOr(ReadSettings(), PlanKey(), planPage["use"]).
    }
    return planPage.
}

function PlanSpend {
    parameter cargo, high, incl.
    local bk is PlanBook().
    local r0 is body:radius + bk["low"] * 1000.
    local r1 is body:radius + high * 1000.
    local mid is 2 / (r0 + r1).
    local climb is sqrt(body:mu * (2 / r0 - mid)) - sqrt(body:mu / r0) + sqrt(body:mu / r1) - sqrt(body:mu * (2 / r1 - mid)).
    local turn is 2 * constant:pi * body:radius / body:rotationperiod * (cos(28.52) - cos(incl)).
    return bk["use"] + bk["grow"] * cargo + climb + turn.
}

function PlanRatio {
    parameter cargo, high, incl.
    return constant:e ^ (PlanSpend(cargo, high, incl) / 3432.3).
}

function PlanLeft {
    parameter cargo, high, incl.
    local bk is PlanBook().
    local dry is bk["dry"] + cargo.
    return (dry + bk["prop"]) / PlanRatio(cargo, high, incl) - dry.
}

function PlanMax {
    parameter high, incl.
    local bk is PlanBook().
    local cargo is 0.
    from { local i is 0. } until i = 6 step { set i to i + 1. } do {
        local k is PlanRatio(cargo, high, incl).
        set cargo to max(0, (bk["prop"] - bk["keep"] * k) / (k - 1) - bk["dry"]).
    }
    return cargo.
}

function PlanLearn {
    parameter cargo, stay, high, incl.
    local bk is PlanBook().
    local dry is bk["dry"] + cargo.
    local off is 3432.3 * ln((dry + bk["prop"]) / (dry + stay)) - PlanSpend(cargo, high, incl).
    if abs(off) > 300 { return false. }
    set bk["use"] to round(bk["use"] + off / 2, 1).
    return true.
}
