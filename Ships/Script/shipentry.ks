@lazyglobal off.

local SEP is lexicon("lat", 28.5234, "lng", -80.6350, "end", 5757, "hStart", 78000, "vStart", -214.8, "nrmMax", 60, "missMax", 25000).
set SEP["lat0"] to 22.60157.
set SEP["lng0"] to -120.2748.
local SEM is list(0.3, 0.5, 0.7, 0.82, 0.95, 1.15, 1.5, 2.1, 3.2, 5, 7, 9, 11.5).
local SECD is list(134.2, 136.87, 143.2, 159.56, 265.1, 388.2, 275.87, 200.98, 176.04, 171.47, 184.69, 209.4, 231.79).
local SECL is list(76.852, 63.902, 52.781, 94.692, 231.74, 232.52, 231.44, 229.78, 185.91, 154.34, 154.94, 150.85, 134.35).
local SESA is list(40, 55, 74, 81, 90).
local SESD is list(100, 117, 140, 134, 131).
local SESL is list(205, 204, 62, 9, 0).
local SETAB is list(
    list(7102667.1, 78000, -0.060214, -968188, -164620, 70.8777, 60.001, -17.036, 0.002114, 169.9, 0.0001955, 0.0002623, -12.09, -10.28, 0.09527, -0.0001135, -47.06, -0.00001272, 0.00002475, -18.96, 0.7183, 0.04251),
    list(7098214.7, 73423.6, -0.06214, -903656, -141952, 72.0559, 60, -17.139, 0.002184, 190.3, 0.0002119, 0.0002614, -13.49, -11.59, 0.2301, -0.0002245, -83.98, -0.00002602, 0.00005843, -38.89, 1.435, 0.09274),
    list(7087358, 68722.5, -0.063801, -838257, -120696, 73.2827, 60, -17.227, 0.002286, 223.6, 0.0002301, 0.0002588, -14.97, -13.28, 0.5384, -0.0004223, -141.1, -0.00005073, 0.0001314, -75.84, 2.712, 0.1993),
    list(7045665.6, 62376.9, -0.065295, -750705, -94929.4, 74.9634, 60, -17.272, 0.002516, 286, 0.000261, 0.0002598, -18.24, -16.85, 1.488, -0.0008752, -247.2, -0.0001103, 0.0003449, -164, 5.547, 0.5442),
    list(6966688.4, 57739.1, -0.065413, -686461, -77954.5, 76.2084, 60, -17.169, 0.002776, 336.6, 0.0002923, 0.0002749, -23.53, -20.83, 2.791, -0.001349, -330.9, -0.0001751, 0.000629, -258.5, 8.244, 1.112),
    list(6812316.6, 53450.1, -0.064121, -625795, -63387, 77.3724, 60.001, -16.844, 0.003039, 373.7, 0.0003231, 0.0002963, -29.71, -25.08, 4.484, -0.001842, -387.4, -0.0002433, 0.0009982, -356.4, 10.56, 2.03),
    list(6560688.8, 49728.5, -0.061021, -570756, -51351.9, 78.3962, 60.003, -16.222, 0.003356, 401.4, 0.0003518, 0.0003238, -36.13, -29.27, 6.35, -0.002318, -413.9, -0.0003066, 0.00143, -448.6, 12.23, 3.231),
    list(6217657.4, 46682, -0.055962, -522149, -41605.5, 79.2548, 60.005, -15.3, 0.003723, 417.7, 0.0003792, 0.0003516, -40.92, -33.13, 8.042, -0.002672, -404.5, -0.0003518, 0.001861, -521.6, 13.05, 4.332),
    list(5811214.9, 44295.3, -0.049276, -479501, -33689.3, 79.9632, 60.008, -14.141, 0.004129, 421.6, 0.0004019, 0.0003703, -43.1, -36.35, 9.433, -0.002818, -368, -0.000375, 0.002255, -574.3, 13.2, 4.807),
    list(5225079.2, 41996.4, -0.038741, -430166, -25218.9, 80.7313, 60.012, -12.359, 0.00463, 422, 0.0004391, 0.0003862, -43.22, -40.68, 11.24, -0.002723, -305.4, -0.0003874, 0.002772, -634.9, 13.06, 4.048),
    list(4785781.1, 40808.4, -0.030454, -397428, -19980.7, 81.221, 60.015, -10.938, 0.004953, 419.2, 0.0004715, 0.0003873, -41.35, -43.43, 12.54, -0.002426, -254.8, -0.0003861, 0.003131, -670.4, 12.69, 2.392),
    list(4368251.7, 39970, -0.022746, -367168, -15402.6, 81.675, 60.018, -9.5109, 0.005167, 408.4, 0.000508, 0.0003796, -38.07, -45.29, 13.69, -0.001973, -205.5, -0.0003752, 0.003438, -691.4, 11.99, 0.1333),
    list(3982152, 39392.7, -0.016405, -338650, -11322.5, 82.1171, 60.022, -8.1179, 0.005215, 395.7, 0.000552, 0.0003684, -34.38, -46.53, 14.78, -0.001474, -161.7, -0.0003606, 0.003722, -702.9, 11.16, -2.256),
    list(3631497.1, 38994.6, -0.012093, -311361, -7639.45, 82.5629, 60.025, -6.7829, 0.005174, 380.3, 0.0006014, 0.0003536, -30.43, -46.92, 15.61, -0.0009881, -123.3, -0.0003405, 0.003966, -701, 10.27, -4.463),
    list(3316493.2, 38694.2, -0.010365, -284970, -4294.1, 83.0231, 60.028, -5.2768, 0.005057, 361.8, 0.0006548, 0.000329, -25.33, -46.53, 16.15, -0.0005075, -82.84, -0.0003092, 0.004171, -685.4, 8.773, -5.96),
    list(2946975.1, 38307.1, -0.012614, -250973, -323.129, 83.6749, 60.031, -3.1889, 0.004817, 331.9, 0.0007281, 0.0002875, -18.4, -44.98, 16.4, 0.00005212, -34.89, -0.0002504, 0.004383, -644.2, 6.564, -7.136),
    list(2700982.6, 37930.7, -0.0178, -226505, 2278.54, 84.1886, 60.034, -1.7225, 0.004603, 304.7, 0.0007797, 0.0002514, -13.59, -43.19, 16.32, 0.0004041, -6.593, -0.0001941, 0.004496, -600.6, 5.054, -7.682),
    list(2475759, 37415, -0.025654, -203150, 4545.6, 84.7169, 60.037, -0.32204, 0.004374, 275.9, 0.0008268, 0.0002103, -9.166, -41.27, 16.22, 0.0007107, 14.8, -0.0001294, 0.004607, -554.1, 3.759, -8.121),
    list(2266787.2, 36728.5, -0.035531, -181133, 6475.13, 85.2542, 60.039, 1.0308, 0.004158, 247.6, 0.0008704, 0.0001632, -5.054, -39.53, 16.25, 0.000984, 29.93, -0.00005719, 0.004743, -509.3, 2.692, -8.555),
    list(2070317.5, 35871.7, -0.046586, -160687, 8072.65, 85.7964, 60.041, 2.3552, 0.003975, 221.7, 0.0009152, 0.0001095, -1.221, -38.31, 16.52, 0.001237, 40.06, 0.00002277, 0.004935, -469.8, 1.805, -9.035),
    list(1883746.7, 34875.5, -0.057908, -142008, 9353.83, 86.3425, 60.044, 3.6686, 0.00385, 199.3, 0.0009662, 0.00005217, 2.08, -37.69, 17.01, 0.001478, 46.51, 0.0001133, 0.005176, -434.9, 0.9912, -9.499),
    list(1648881.9, 33412.6, -0.072236, -119970, 10619.6, 87.0808, 60.047, 5.2101, 0.003728, 172.4, 0.001038, -0.00003516, 5.862, -37.4, 17.91, 0.001741, 48.68, 0.000246, 0.005559, -394.2, 0.3177, -10.25),
    list(1483166.4, 32283, -0.081567, -105580, 11281.9, 87.6437, 60.049, 6.2371, 0.003737, 159.2, 0.001118, -0.0001114, 8.418, -38.41, 19.2, 0.001948, 48.6, 0.0003658, 0.006011, -375.9, -0.0219, -11.08),
    list(1326983.4, 31184.4, -0.088757, -92935.5, 11737.9, 88.226, 60.045, 7.2668, 0.003813, 149.4, 0.001215, -0.0002045, 11.01, -39.89, 20.62, 0.002159, 48.53, 0.0005132, 0.006547, -362.2, -0.4648, -11.88),
    list(1181801.6, 30148.2, -0.094053, -81812.7, 12023.4, 88.8411, 60.037, 8.2906, 0.003933, 141.1, 0.001331, -0.0003169, 13.57, -41.49, 21.9, 0.002357, 48.24, 0.0006898, 0.007121, -350, -1.004, -12.6),
    list(1048595.6, 29187.6, -0.097954, -71985, 12166.8, 89.502, 60.03, 9.3001, 0.004091, 133.7, 0.00147, -0.0004447, 15.77, -43.04, 22.88, 0.002535, 47.68, 0.0009001, 0.007719, -338.1, -1.603, -13.28),
    list(927900.64, 28301.1, -0.10123, -63232.2, 12189.7, 90.2214, 60.022, 10.286, 0.004267, 125.7, 0.001624, -0.0005841, 17.39, -44.1, 23.32, 0.002681, 46.54, 0.001146, 0.008287, -324.4, -2.179, -13.89),
    list(786414.09, 27212.6, -0.10639, -52900.4, 12057.8, 91.2959, 60.013, 11.696, 0.004472, 112.7, 0.001845, -0.0008008, 18.99, -44.43, 22.98, 0.002822, 44.53, 0.001538, 0.008936, -301.8, -3.056, -14.44),
    list(693997.37, 26447.2, -0.11186, -45995.6, 11849.3, 92.2128, 60.006, 12.768, 0.004636, 103.2, 0.002042, -0.001009, 20.24, -44.54, 22.55, 0.002922, 42.48, 0.001913, 0.009524, -288.3, -3.525, -15.15),
    list(611960.34, 25719.3, -0.11837, -39775.9, 11555.9, 93.2499, 59.577, 13.804, 0.004786, 93.61, 0.002284, -0.001254, 21.15, -44.33, 21.76, 0.003007, 39.69, 0.002387, 0.01031, -280.4, -3.692, -16.3),
    list(539883.83, 25011.9, -0.12649, -34096.2, 11177.6, 94.4477, 58.855, 14.796, 0.004849, 83.71, 0.002571, -0.001547, 21.61, -43.43, 20.52, 0.00302, 35.81, 0.002979, 0.01129, -275, -3.553, -17.61),
    list(476985.04, 24307.8, -0.13787, -28865.2, 10711.1, 95.837, 58.167, 15.752, 0.004791, 74.65, 0.002934, -0.001945, 22.2, -42, 19.11, 0.002919, 31.31, 0.003745, 0.01255, -271.7, -3.307, -18.77),
    list(422328.08, 23586.7, -0.15453, -24033.7, 10152.7, 97.4589, 57.516, 16.828, 0.004578, 67.63, 0.003432, -0.002507, 22.7, -39.84, 17.56, 0.002692, 27.34, 0.004779, 0.01414, -268.1, -3.569, -19.05),
    list(359073.19, 22601.4, -0.19165, -18446.2, 9309.22, 99.8783, 56.677, 18.214, 0.004221, 59.27, 0.004232, -0.003378, 20.46, -33.9, 14.63, 0.002036, 25.05, 0.006504, 0.01597, -249, -5.048, -16.41),
    list(318049.84, 21809, -0.23699, -14873.3, 8627.21, 101.868, 57.685, 19.216, 0.00352, 52.59, 0.004691, -0.003969, 16.58, -25.94, 11.49, 0.00136, 28.64, 0.008067, 0.01622, -217.9, -7.014, -11.77),
    list(281324.39, 20966.3, -0.30364, -11903.9, 7951.85, 103.907, 59.933, 20.659, 0.002956, 40.45, 0.004369, -0.003945, 10.99, -15.22, 7.221, 0.0009982, 35.09, 0.00946, 0.01464, -173.5, -7.424, -6.441),
    list(248583.38, 20066.5, -0.39952, -9525.24, 7320.24, 106.002, 62.175, 22.198, 0.002076, 23.95, 0.003029, -0.003175, 7.07, -6.564, 3.302, 0.0009303, 37.44, 0.01009, 0.01204, -130.1, -5.551, -2.72),
    list(222809.92, 18845.5, -0.55021, -7261.46, 6617.84, 108.703, 66.692, 22.456, 0.001387, 18.89, 0.002596, -0.003515, 7.379, -3.228, 1.47, 0.000607, 39.87, 0.01151, 0.01072, -105.1, -3.452, -0.7454),
    list(201607.74, 17258, -0.71264, -5248.13, 5872.41, 112.23, 69.168, 21.951, 0.001039, 18.27, 0.002857, -0.004024, 4.93, -1.314, 0.4785, -0.0001267, 44.89, 0.01438, 0.01028, -91.81, -1.703, -0.1047),
    list(174820.48, 15088.1, -0.86215, -3321.4, 4981.64, 118.105, 71.847, 21.405, 0.0004096, 22.55, 0.004144, -0.005828, 2.435, -0.02893, 0.007035, -0.0008316, 62.17, 0.02392, 0.0116, -97.98, -0.03918, 0.0008751),
    list(155856.89, 13616.2, -0.93762, -2321.04, 4391.93, 123.2, 74.223, 20.92, 0.0003276, 21.82, 0.004222, -0.006296, 1.208, -0, -0, -0.001033, 64.4, 0.02917, 0.01005, -87.32, -0, -0),
    list(138666.69, 12234.9, -1.021, -1569.26, 3855.33, 128.075, 75.956, 20.492, 0.001355, 21.8, 0.004459, -0.00714, 0.4123, -0, -0, -0.000968, 63.37, 0.03388, 0.0081, -75.31, -0, -0),
    list(123147.35, 10937.8, -1.0855, -1015.6, 3380.08, 133.731, 75.707, 20.132, 0.001545, 22.57, 0.00475, -0.008789, 0.05856, -0, -0, -0.001548, 75.69, 0.04926, 0.007001, -82.05, -0, -0),
    list(109115.07, 9749.86, -1.1221, -611.126, 2946.5, 140.744, 75.478, 19.983, 0.001849, 23.8, 0.004157, -0.01163, 0.7481, -0, -0, -0.001748, 88.72, 0.07417, 0.003775, -92.32, -0, -0),
    list(96491.259, 8675.18, -1.1431, -321.743, 2539.47, 148.859, 75.26, 19.862, 0.002744, 26.98, 0.00151, -0.01715, 2.419, -0, -0, -0.0005576, 102.7, 0.1172, -0.004095, -106.9, -0, -0),
    list(81742.415, 7392.32, -1.1588, -78.8807, 2026.27, 161.12, 75.012, 19.723, 0.007233, 40.4, -0.01237, -0.03831, 6.58, -0, -0, 0.005477, 122.2, 0.2273, -0.03865, -129.1, -0, -0),
    list(72075.021, 6528.19, -1.166, 11.1177, 1665.6, 171.151, 74.862, 19.639, 0.02231, 65.51, -0.03201, -0.1031, 9.974, -0, -0, 0.01676, 120.1, 0.2323, -0.1257, -117.8, -0, -0),
    list(63438.438, 5739.34, -1.1711, 32.8374, 1332.57, 181.649, 74.741, 19.572, 0.01235, 6.757, -0.004866, -0.05545, 52.79, -0, -0, 0.004519, 50.86, 0.007152, -0.1225, -163.3, -0, -0)).
local seIdx is 0.
local seRow is list().
global seA is 0.
global seB is 0.
global seSteer is ship:facing.
global seKd is 0.
global seKl is 0.

function seLim {
    parameter x, lo, hi.
    return min(hi, max(lo, x)).
}

function seWrap {
    parameter a.
    set a to mod(a, 360).
    if a > 180 { return a - 360. }
    if a < -180 { return a + 360. }
    return a.
}

function seArrive {
    parameter t0, pro, nrm.
    local mu is body:mu.
    local r0 is positionat(ship, t0) - body:position.
    local v0 is velocityat(ship, t0):orbit.
    local v1 is v0 + v0:normalized * pro + vcrs(v0, r0):normalized * nrm.
    local rm is r0:mag.
    local r1 is body:radius + SEP["hStart"].
    local ev is r0 * (v1:sqrmagnitude / mu - 1 / rm) - v1 * (vdot(r0, v1) / mu).
    local ec is ev:mag.
    local h is vcrs(v1, r0):mag.
    local c1 is (h * h / mu / r1 - 1) / ec.
    if c1 < -1 or c1 > 1 { return list(0, 0, 0, 0, 0). }
    local nu1 is 360 - arccos(c1).
    local nu0 is arccos(seLim(vdot(ev, r0) / ec / rm, -1, 1)).
    if vdot(r0, v1) < 0 { set nu0 to 360 - nu0. }
    local k is sqrt((1 - ec) / (1 + ec)).
    local e0 is 2 * arctan2(k * sin(nu0 / 2), cos(nu0 / 2)).
    local e1 is 2 * arctan2(k * sin(nu1 / 2), cos(nu1 / 2)).
    local ma is e1 - e0 - ec * constant:radtodeg * (sin(e1) - sin(e0)).
    if ma < 0 { set ma to ma + 360. }
    local sma is 1 / (2 / rm - v1:sqrmagnitude / mu).
    local t1 is t0 + ma * constant:degtorad * sqrt(sma ^ 3 / mu).
    local dn is nu1 - nu0.
    local tv is vxcl(r0, v1):normalized.
    local g is body:geopositionof((r0:normalized * cos(dn) + tv * sin(dn)) * r1 + body:position).
    local g2 is body:geopositionof((r0:normalized * cos(dn + 1) + tv * sin(dn + 1)) * r1 + body:position).
    return list(t1, g:lat, seWrap(g:lng - 360 * (t1 - time:seconds) / body:rotationperiod), mu / h * ec * sin(nu1), g2:lat - g:lat).
}

function seSolve {
    local rate is 360 / ship:orbit:period - 360 / body:rotationperiod.
    local pro is -120.
    local t0 is time:seconds + 400.
    local best is list(0, 0, 0, 1e9).
    from { local k is 0. } until k > 70 step { set k to k + 1. } do {
        local nrm is 0.
        local a is seArrive(t0, pro, 0).
        from { local i is 0. } until i > 5 or a[0] = 0 step { set i to i + 1. } do {
            local b is seArrive(t0, pro - 1, nrm).
            set pro to seLim(pro - seLim((SEP["vStart"] - a[3]) / (b[3] - a[3]), -25, 25), -200, -60).
            local dl is seWrap(SEP["lng0"] - a[2]).
            if i = 0 and k = 0 and dl < 0 { set dl to dl + 360. }
            set t0 to t0 + dl / rate.
            if i > 1 {
                local d is seArrive(t0, pro, nrm + 10).
                set a to seArrive(t0, pro, nrm).
                if abs(d[1] - a[1]) > 0.001 { set nrm to seLim(nrm + 10 * (SEP["lat0"] - a[1]) / (d[1] - a[1]), -SEP["nrmMax"], SEP["nrmMax"]). }
            }
            set a to seArrive(t0, pro, nrm).
            if i = 0 and (a[4] < 0 or abs(SEP["lat0"] - a[1]) > 4) { break. }
        }
        if a[0] > 0 and a[4] > 0 {
            local miss is abs(SEP["lat0"] - a[1]) * constant:degtorad * body:radius.
            if miss < best[3] { set best to list(t0, pro, nrm, miss). }
            if miss < SEP["missMax"] { break. }
        }
        set t0 to t0 + 360 / rate.
    }
    return best.
}

function seDeorbit {
    local b is seSolve().
    local n is 0.
    until b[0] = 0 or b[0] - time:seconds < 1500 or n > 2 {
        local t is b[0] - 900.
        until time:seconds > t - 5 {
            if warp = 0 and time:seconds < t - 60 { kuniverse:timewarp:warpto(t). }
            wait 1.
        }
        until kuniverse:timewarp:issettled and warp = 0 { wait 0.2. }
        wait 1.
        set b to seSolve().
        set n to n + 1.
    }
    return b.
}

function seState {
    local vv is ship:velocity:surface.
    local vm is max(1, vv:mag).
    local rr is body:radius + altitude.
    local vs is verticalspeed.
    local en is vm * vm / 2 - body:mu / rr + body:mu / body:radius.
    local g is ship:geoposition.
    local ve is vdot(vv, vcrs(up:vector, north:vector)).
    return list(en, altitude, arcsin(seLim(vs / vm, -1, 1)) * constant:degtorad, seWrap(g:lng - SEP["lng"]) * constant:degtorad * cos(SEP["lat"]) * body:radius,
        (g:lat - SEP["lat"]) * constant:degtorad * body:radius, arctan2(ve, vdot(vv, north:vector)), vm, vs, ve, rr).
}

function seCoef {
    parameter mach, aoa.
    local i is 0.
    until i > 10 or SEM[i + 1] > mach { set i to i + 1. }
    local k is seLim((mach - SEM[i]) / (SEM[i + 1] - SEM[i]), 0, 1).
    local cx is (SECD[i] + (SECD[i + 1] - SECD[i]) * k) * sin(aoa) ^ 2.
    local cy is (SECL[i] + (SECL[i + 1] - SECL[i]) * k) * sin(aoa) * cos(aoa).
    if mach < 1 {
        local w is min(1, (1 - mach) * 5).
        local j is 0.
        until j > 2 or SESA[j + 1] > aoa { set j to j + 1. }
        local qa is seLim((aoa - SESA[j]) / (SESA[j + 1] - SESA[j]), 0, 1).
        set cx to cx + w * ((SESD[j] + (SESD[j + 1] - SESD[j]) * qa) * seLim(1.03 + (mach - 0.6) * 1.08, 1.03, 1.3) - cx).
        set cy to cy + w * (SESL[j] + (SESL[j + 1] - SESL[j]) * qa - cy).
    }
    return list(cx, cy).
}

local SETM is list().
function seEta {
    if SETM:length = 0 {
        SETM:add(0).
        from { local i is SETAB:length - 2. } until i < 0 step { set i to i - 1. } do {
            local a is SETAB[i].
            local b is SETAB[i + 1].
            local va is sqrt(2 * (a[0] + body:mu / (body:radius + a[1]) - body:mu / body:radius)).
            local vb is sqrt(2 * (b[0] + body:mu / (body:radius + b[1]) - body:mu / body:radius)).
            SETM:insert(0, SETM[0] + 2 * sqrt((a[3] - b[3]) ^ 2 + (a[4] - b[4]) ^ 2 + (a[1] - b[1]) ^ 2) / (va + vb)).
        }
    }
    local en is ship:velocity:surface:sqrmagnitude / 2 - body:mu / (body:radius + altitude) + body:mu / body:radius.
    local a is SETAB[seIdx].
    local b is SETAB[min(seIdx + 1, SETAB:length - 1)].
    if a[0] = b[0] { return SETM[seIdx]. }
    return SETM[seIdx] + (SETM[seIdx + 1] - SETM[seIdx]) * seLim((a[0] - en) / (a[0] - b[0]), 0, 1).
}

function seGuide {
    parameter s.
    until seIdx >= SETAB:length - 2 or SETAB[seIdx + 1][0] <= s[0] { set seIdx to seIdx + 1. }
    local a is SETAB[seIdx].
    local b is SETAB[seIdx + 1].
    local k is seLim((a[0] - s[0]) / (a[0] - b[0]), 0, 1).
    local d is list(s[1] - a[1] - (b[1] - a[1]) * k, s[2] - a[2] - (b[2] - a[2]) * k, s[3] - a[3] - (b[3] - a[3]) * k, s[4] - a[4] - (b[4] - a[4]) * k,
        seWrap(s[5] - a[5] - (b[5] - a[5]) * k) * constant:degtorad, seKd, seKl).
    local ga is a[6] + (b[6] - a[6]) * k.
    local gb is a[7] + (b[7] - a[7]) * k.
    from { local j is 0. } until j > 6 step { set j to j + 1. } do {
        set ga to ga + (a[8 + j] + (b[8 + j] - a[8 + j]) * k) * d[j].
        set gb to gb + (a[15 + j] + (b[15 + j] - a[15 + j]) * k) * d[j].
    }
    local lo is 50.
    if s[1] < 13000 { set lo to 61. }
    return list(seLim(ga, lo, 82), seLim(gb, -62, 62), d).
}

function seReady {
    if body:name <> "Earth" { return false. }
    local s is seState().
    local a is SETAB[0].
    if s[0] < SETAB[4][0] { return false. }
    return true.
}

function seOnTrack {
    local d is seGuide(seState())[2].
    return abs(d[2]) < 600000 and abs(d[3]) < 250000.
}

function seFly {
    parameter tick, logPath is "".
    local s is seState().
    set seIdx to 0.
    set seKd to 0.
    set seKl to 0.
    local g is seGuide(s).
    set seA to g[0].
    set seB to g[1].
    local tPrev is time:seconds.
    local tNext is 0.
    local tEst is 0.
    local fixA is 0.
    local fixB is 0.
    local vsE is 0.
    local jE is 0.
    local ok is true.
    local om2 is (constant:degtorad * 360 / body:rotationperiod) ^ 2.
    if logPath <> "" { log "t,h,V,east,north,course,aoaCmd,bankCmd,aoa,bank,dh,dfpa,de,dn,dpsi,kd,kl,mass" to logPath. }
    lock steering to seSteer.
    lock throttle to 0.
    until altitude < SEP["end"] or not ok {
        local now is time:seconds.
        local dt is seLim(now - tPrev, 0, 0.5).
        set tPrev to now.
        local vv is ship:velocity:surface.
        local u is vv:normalized.
        local lup is vxcl(u, up:vector):normalized.
        local rt is vcrs(up:vector, u):normalized.
        if now >= tNext {
            set s to seState().
            local nose is facing:forevector.
            local aoa is vang(nose, vv).
            local lnv is vxcl(u, nose):normalized.
            local bk is arctan2(vdot(lnv, rt), vdot(lnv, lup)).
            local jac is s[0] - om2 * (s[9] * cos(ship:geoposition:lat)) ^ 2 / 2.
            local qp is ship:q * 101325.
            if tEst > 0 and qp > 300 and now - tEst > 0.5 and now - tEst < 3 {
                local w is now - tEst.
                local pr is body:atm:altitudepressure(altitude).
                local cf is seCoef(sqrt(ship:q / (0.7 * max(1e-9, pr))), aoa).
                local ma is ship:mass * 1000.
                local dr is (jE - jac) / w / s[6].
                local gm is s[2] * constant:radtodeg.
                local vh2 is s[6] ^ 2 - s[7] ^ 2.
                local cph is cos(ship:geoposition:lat).
                local lf is (s[7] - vsE) / w + body:mu / s[9] ^ 2 - vh2 / s[9] - 2 * sqrt(om2) * cph * s[8] - om2 * s[9] * cph ^ 2 + dr * sin(gm).
                local f is min(1, w / 12).
                set seKd to seLim(seKd + (dr * ma / qp / cf[0] - 1 - seKd) * f, -0.35, 0.35).
                if cos(bk) * cos(gm) > 0.45 and abs(cf[1]) > 15 { set seKl to seLim(seKl + (lf / cos(bk) / cos(gm) * ma / qp / cf[1] - 1 - seKl) * f, -0.35, 0.35). }
            }
            if s[1] < 60000 and tEst > 0 {
                set fixA to seLim(fixA + seLim(seA - aoa, -4, 4) * 0.12, -8, 8).
                set fixB to seLim(fixB + seLim(seWrap(seB - bk), -8, 8) * 0.12, -12, 12).
            }
            set tEst to now.
            set vsE to s[7].
            set jE to jac.
            set g to seGuide(s).
            local pe is abs(steeringmanager:angleerror).
            if altitude > 40000 {
                local re is abs(steeringmanager:rollerror).
                if altitude > 62000 { set steeringmanager:maxstoppingtime to 0.7. }
                else { set steeringmanager:maxstoppingtime to 2. }
                if pe > 6 or re > 15 { rcs on. }
                else if pe < 3 and re < 6 and ship:angularvel:mag < 0.08 { rcs off. }
            }
            else if pe > 25 and altitude > 12000 { rcs on. }
            else if altitude < 12000 and pe > 8 { rcs on. }
            else if pe < 4 or altitude > 12000 and pe < 15 { rcs off. }
            if sas { sas off. }
            if logPath <> "" and altitude < 90000 {
                local d is g[2].
                log round(now, 1) + "," + round(s[1]) + "," + round(s[6], 1) + "," + round(s[3]) + "," + round(s[4]) + "," + round(mod(s[5] + 360, 360), 1)
                    + "," + round(seA, 1) + "," + round(seB, 1) + "," + round(aoa, 1) + "," + round(bk, 1) + "," + round(d[0]) + "," + round(d[1] * constant:radtodeg, 2)
                    + "," + round(d[2]) + "," + round(d[3]) + "," + round(d[4] * constant:radtodeg, 1) + "," + round(seKd, 3) + "," + round(seKl, 3) + "," + round(ship:mass, 2) to logPath.
            }
            set ok to tick:call(s, g).
            set tNext to now + 1.
        }
        set seA to seA + seLim(g[0] - seA, -3 * dt, 3 * dt).
        set seB to seB + seLim(g[1] - seB, -8 * dt, 8 * dt).
        local ld is lup * cos(seB + fixB) + rt * sin(seB + fixB).
        set seSteer to lookdirup(u * cos(seA + fixA) + ld * sin(seA + fixA), ld * cos(seA + fixA) - u * sin(seA + fixA)).
        wait 0.08.
    }
    return ok.
}
