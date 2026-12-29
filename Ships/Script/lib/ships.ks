@lazyglobal off.

global PartSea is "R3[.]SL[.]C|RAPTOR2[.]SL[.]RC".
global PartVac is "R3[.]VAC|RAPTOR[.]VAC".
global PartBoost is "R3[.]SL[.][BC]|RAPTOR2[.]SL[.]R[BC]".

local SHIPS is lexicon(
    "Block3", lexicon(
        "same", lexicon("side", -1, "pins", true, "out", 11, "ecd", 1, "ecl", 1, "hTurn", 5450, "hz2", 1500, "za", 1300, "tn", 12, "vf", 3, "zw", 300, "cap", 1.2, "sm", 1, "ye", 1, "ym", 1, "tm", 5, "yh", 2, "pr", 0.6, "he", 850, "hIgn", 710, "d0", 150, "calc", 0, "xs", -8, "kt", 0.96, "ku", 1.05, "la", 0.15, "gt", 72, "dt", 0.5, "px", 1, "tx", 6, "lx", 0.3, "ds", 0, "zc", 50, "zg", 90, "tg", 5, "lv", 0.06, "lp", 0.3, "th", 46, "tu", -10, "pv", 1, "ex", 9, "aw", 1.5, "am", 58, "vz", 12, "td", 12, "zh", 20, "dl", 10, "km", 4, "zs", 2800, "sg", 10, "cl", 0.1, "xc", -9, "zx", 2300, "zl", 1300, "hz", 250,
        "back", 9, "tfl", 5.8, "kf", 0.3, "mix", 0.75, "tf", 0.6, "ton", 5, "to2", 7.5, "hv", 0.8, "t0", 0.5, "pp", 2.4, "wc", 2.4, "tb", 3, "ta", 0.3, "k3", 0.276, "k2", 0.193, "lag", 3.05, "ii", 0.3, "kg", 0.6, "lg", 0.4, "ag", 2.2, "ts", 7, "yl", 25, "yh2", 25, "yw", 0.4, "vm", 8, "t1", 0.2, "t2", 0.4,
        "lim", 0.45, "ls", 0.3, "sk", 0.5, "c2", 1.7, "zb", 38, "b1", 1.6, "b2", 2.8, "b3", 11.7, "v2", 26, "vb", 14, "sl", 0.4, "tfr", 7, "tc", 0.5,
        "zarm", 130, "va", 7, "co", 2.5, "thrust", 613, "railAlong", 10.457, "railSide", 0.1, "railDown", 5.876, "railUp", 0.642, "sb", 0, "armRot", 8.2, "vk", 1, "rcs", 0, "cu", 7.5, "xo", 0, "tr", 0, "te", 2, "tc2", 0, "ln", 0, "tn2", 6, "vn", 4,
        "offTop", 5, "offRight", 0.9, "spare", 0.9, "least", 0.4),
        "Quarter", lexicon("size", 1, "seaTurn", -40,
        "plan", lexicon("prop", 329, "dry", 50.3, "low", 125, "use", 2795, "grow", 4, "keep", 14),
        "drag", list(5, 6.8, 12.3, 21.2, 33.3, 48.2, 65.5, 84.6, 100, 105.7, 111.3, 117, 123.1, 129.1, 135.2, 139.1, 134.9, 132.7, 131),
        "lift", list(0, 40, 78.5, 113.9, 145, 170.5, 189.4, 201.1, 205, 204.7, 204.3, 204, 166.6, 129.3, 91.9, 54.4, 16.6, 5, 0)),
        "Real", lexicon("size", 1.6, "seaTurn", 0,
        "plan", lexicon("prop", 1197, "dry", 108.3, "low", 225, "use", 6100, "grow", 0, "keep", 30),
        "drag", list(12.7, 17.3, 31.3, 53.9, 84.6, 122.1, 164.6, 207.9, 240.2, 251.2, 263.8, 276.7, 290.7, 304.4, 318.5, 327.3, 317.1, 311.6, 307.4),
        "lift", list(0, 102.4, 201, 291.6, 371.2, 436.5, 484.9, 514.8, 524.8, 524, 523, 522.2, 426.5, 331, 235.3, 139.3, 42.5, 12.8, 0),
        "thrust", 2451.66, "vk", 0.93, "k3", 0.322, "k2", 0.225, "tf", 0.4, "railAlong", 16.731, "railSide", 0.16, "railDown", 9.402, "railUp", 1.027,
        "zarm", 208, "zc", 80, "zh", 32, "zg", 120, "xc", -14.4, "d0", 210, "calc", 1, "back", 18, "to2", 9, "lx", 0.35, "ln", .15, "tn2", 6, "vn", 4, "cu", 2.5, "xo", 2, "tr", 1, "te", 7, "tc2", 0.4),
        "tilt", list(0, -0.8, -1.8, -2.8, -4.6, -5.8, -6, -6, -5.2, -4.2, -3.2, -1.4, 1.4, 4.4, 7.4, 10.4, 12.6, 14.6, 15.8, 16.8, 17.8, 18)),
    "Block2", lexicon(
        "same", lexicon("side", 1, "out", 4, "ecd", 0.965, "ecl", 1, "thrust", 564, "k3", 0.243, "k2", 0.17, "railDown", 7.55),
        "Quarter", lexicon("plan", lexicon("prop", 308, "dry", 48.2, "low", 125, "use", 2795, "grow", 4, "keep", 14)),
        "Real", lexicon("thrust", 2255.53, "k3", 0.283, "k2", 0.198, "railDown", 12.08,
        "plan", lexicon("prop", 1197, "dry", 109.3, "low", 225, "use", 6100, "grow", 0, "keep", 30))),
    "Block1", lexicon(
        "same", lexicon("side", 0, "pins", false, "out", 4, "ecd", 0.965, "ecl", 0.98, "thrust", 564, "k3", 0.182, "k2", 0.127),
        "Quarter", lexicon("plan", lexicon("prop", 247.5, "dry", 49, "low", 125, "use", 2795, "grow", 4, "keep", 14)),
        "Real", lexicon("thrust", 2255.53, "k3", 0.213, "k2", 0.149,
        "plan", lexicon("prop", 962, "dry", 115.6, "low", 225, "use", 6100, "grow", 0, "keep", 30)))
).

function ShipKind {
    if core:part:name:contains("SEP.24") { return "Block1". }
    if core:part:name:contains("SEP.25") { return "Block2". }
    return "Block3".
}

function ShipNumbers {
    parameter kind is ShipKind().
    local scaleName is "Quarter".
    if body:radius > 5000000 { set scaleName to "Real". }
    local out is lexicon().
    local base is SHIPS["Block3"].
    local rows is list(base["same"], base[scaleName]).
    if kind <> "Block3" {
        rows:add(SHIPS[kind]["same"]).
        rows:add(SHIPS[kind][scaleName]).
    }
    for part0 in rows { for key in part0:keys { set out[key] to part0[key]. } }
    set out["tilt"] to base["tilt"].
    return out.
}
