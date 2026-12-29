@lazyglobal off.

local SEP is lexicon("lat", 28.5234, "lng", -80.6350, "end", 5757, "hStart", 78000, "vStart", -214.8, "nrmMax", 60, "lat1", 0, "lng1", 0, "rot", 0, "rotEnd", 0, "rotLow", 15000, "rotTop", 40000, "dLat", 0, "dLng", 0, "vHor", 7401, "missMax", 25000, "missK", 1,
    "hRcs", 40000, "hFine", 62000, "hFix", 60000, "hLog", 90000).
local SEM is list().
local SECD is list().
local SECL is list().
local SESA is list().
local SESD is list().
local SESL is list().
local SETAB is list().
if body:radius > 5000000 {
    set SEP["hStart"] to 100000.
    set SEP["vStart"] to -202.04.
    set SEP["nrmMax"] to 40.
    set SEP["missMax"] to 160000.
    set SEP["missK"] to 2.8.
    set SEP["lat0"] to 25.1899.
    set SEP["lng0"] to -113.7672.
    set SEP["hRcs"] to 49000.
    set SEP["hFine"] to 74000.
    set SEP["hFix"] to 72000.
    set SEP["hLog"] to 110000.
    set SEM to list(0.3, 0.5, 0.7, 0.82, 0.95, 1.15, 1.5, 2.1, 3.2, 5, 7, 9, 11.5, 15, 20, 27).
    set SECD to list(316.13, 319.42, 327.25, 358.03, 589.32, 833.88, 619.34, 444.68, 393.53, 383.8, 417.26, 478.92, 531.39, 534.42, 562.37, 575.42).
    set SECL to list(196.74, 163.59, 135.12, 242.41, 593.26, 595.25, 592.49, 588.24, 475.94, 395.1, 396.64, 386.17, 343.94, 345.9, 319.48, 307.47).
    set SESA to list(40, 55, 74, 81, 90).
    set SESD to list(238.34, 274.21, 326.43, 311.91, 304.53).
    set SESL to list(524.8, 522.24, 158.72, 23.04, 0).
    set SETAB to list(
        list(28376071, 99926, -0.027291, -3236970, -370669, 75.1895, 60, -13.405, 0.002846, 553.1, 0.0001244, 0.0001265, -15.23, -16.38, 0.08146, -0.00022, -212.1, -0.000008903, 0.00002076, -42.48, 1.487, 0.06716),
        list(28348971, 93203.4, -0.027474, -3009040, -311184, 76.3145, 60, -13.453, 0.003037, 653.5, 0.000133, 0.0001224, -16.29, -18.37, 0.251, -0.0004733, -400.7, -0.00002011, 0.0000586, -103.6, 3.264, 0.197),
        list(28303360, 88733.8, -0.027453, -2856650, -274283, 77.0757, 60, -13.449, 0.003191, 748.3, 0.00014, 0.0001201, -17.15, -20.28, 0.4961, -0.0007419, -573.9, -0.00003258, 0.0001116, -179.3, 5.144, 0.4189),
        list(28128687, 82189.9, -0.026934, -2629970, -223614, 78.215, 60, -13.304, 0.003557, 919.9, 0.0001529, 0.0001202, -21.69, -24.73, 1.168, -0.001295, -869.2, -0.00005902, 0.0002652, -371, 8.728, 1.314),
        list(27105692, 72776.8, -0.022868, -2276140, -154393, 79.9723, 60, -12.084, 0.004433, 1141, 0.0001731, 0.0001336, -42.72, -35.07, 2.431, -0.002147, -1113, -0.00009408, 0.0007414, -855.8, 11, 5.601),
        list(26305153, 69987.9, -0.019557, -2150140, -132544, 80.5785, 60, -11.056, 0.004839, 1173, 0.0001771, 0.0001376, -49.83, -38.85, 2.594, -0.002205, -1046, -0.00009323, 0.0009573, -1046, 9.2, 7.429),
        list(24753322, 67064.7, -0.013165, -1979040, -105123, 81.3868, 60, -8.9852, 0.005399, 1170, 0.0001802, 0.0001342, -50.6, -43.67, 3.058, -0.001858, -837.7, -0.00008152, 0.001255, -1288, 4.962, 8.511),
        list(23591947, 65893.5, -0.0085481, -1874480, -89618.5, 81.8817, 60, -7.3782, 0.005642, 1150, 0.000183, 0.0001254, -44.25, -46.39, 4.002, -0.001454, -678.5, -0.00007348, 0.001429, -1416, 1.705, 8.613),
        list(21837282, 65085, -0.0022782, -1726630, -69332.6, 82.601, 60, -4.8582, 0.005752, 1114, 0.0001925, 0.0001046, -26.93, -49.46, 6.24, -0.0009271, -444.3, -0.00006671, 0.001632, -1533, -3.616, 10.24),
        list(20731794, 65022.8, 0.00082782, -1631410, -57308, 83.084, 60, -3.2104, 0.005701, 1092, 0.0002035, 0.00008733, -12.3, -50.6, 7.625, -0.0007496, -300.8, -0.00006462, 0.001709, -1540, -7.198, 12.74),
        list(18344112, 65629.6, 0.0027507, -1397130, -31304.7, 84.2928, 60, -5.101, 0.005286, 992.8, 0.0002391, 0.00008823, -14.88, -49.69, 9.17, -0.0009768, -480.5, -0.00006158, 0.001666, -1306, -3.276, 11.26),
        list(17152024, 65838.3, -0.00028552, -1257970, -18238.8, 85.0003, 60, -6.4323, 0.004863, 887.9, 0.0002585, 0.0000833, -12.49, -46.71, 8.927, -0.001206, -524.8, -0.0000683, 0.001558, -1099, -0.4605, 10.72),
        list(16420307, 65661.4, -0.0036964, -1166760, -10617.8, 85.4589, 60, -7.27, 0.004521, 805.1, 0.0002679, 0.00007899, -10.81, -44.25, 8.682, -0.001369, -525.2, -0.00007559, 0.001502, -979.5, 0.9568, 10.9),
        list(15358498, 64756.6, -0.01003, -1034610, -876.515, 86.1097, 60, -8.5134, 0.004015, 685.7, 0.000278, 0.00007497, -9.991, -40.9, 8.572, -0.001631, -507.1, -0.00009067, 0.001486, -852, 2.387, 11.99),
        list(14643050, 63723.8, -0.014461, -951205, 4503.4, 86.5053, 60, -9.3714, 0.003732, 619.2, 0.0002838, 0.00007623, -11.1, -39.32, 8.757, -0.001837, -493.7, -0.0001042, 0.001527, -800, 3.047, 13.27),
        list(13521263, 61679.4, -0.020403, -835561, 11034.1, 87.0167, 60, -10.756, 0.003444, 545.3, 0.0002947, 0.00008757, -15.55, -38.15, 9.384, -0.002221, -480, -0.0001314, 0.001662, -757.9, 3.89, 15.9),
        list(11509551, 57773.2, -0.026237, -672195, 18662.2, 87.5896, 60, -13.091, 0.003324, 473.1, 0.0003239, 0.0001311, -26.98, -38.33, 10.62, -0.002973, -456.9, -0.0001944, 0.001999, -726.2, 5.096, 20.99),
        list(10269567, 55585, -0.027354, -591498, 21924.6, 87.7543, 60, -14.586, 0.00336, 439.5, 0.0003479, 0.0001686, -34.51, -38.74, 11.08, -0.003359, -440.2, -0.0002403, 0.002193, -699, 6.462, 22.44),
        list(9458957.2, 54270.2, -0.027507, -543974, 23765.2, 87.7926, 60, -15.617, 0.003408, 418.1, 0.0003664, 0.0001963, -39.26, -39, 11.32, -0.003546, -427.9, -0.0002725, 0.002303, -674.6, 8.007, 21.95),
        list(8298780.5, 52515.9, -0.027455, -480601, 26214.7, 87.7508, 60, -17.177, 0.003462, 381.5, 0.0003941, 0.0002403, -45.9, -39.05, 11.67, -0.00364, -405.3, -0.0003168, 0.002418, -626.2, 11.62, 18.08),
        list(7574488.1, 51471.4, -0.027558, -442862, 27719.9, 87.6613, 60, -18.211, 0.003461, 356.3, 0.0004104, 0.0002739, -50.79, -38.99, 12.14, -0.003578, -391.4, -0.0003412, 0.002482, -593.5, 15.15, 13.22),
        list(6579372.4, 50041.6, -0.02764, -391477, 29906.2, 87.4362, 59.996, -17.791, 0.00354, 335.6, 0.0004411, 0.0003038, -52.73, -39.95, 13.43, -0.003113, -323.2, -0.0003526, 0.002703, -574.5, 18.3, 5.322),
        list(5979561.8, 49172.8, -0.027307, -360086, 31351.9, 87.2757, 59.989, -15.699, 0.003609, 325, 0.000467, 0.0003009, -49.75, -40.78, 14.3, -0.00253, -252.9, -0.0003418, 0.002897, -571.5, 18.57, 0.1222),
        list(4691999.2, 47288.9, -0.025983, -289814, 34898.8, 86.9405, 59.973, -10.788, 0.003744, 300.5, 0.0005476, 0.0002841, -43.36, -42.18, 15.79, -0.0006758, -117.7, -0.0002794, 0.003443, -571.2, 20.06, -16.06),
        list(4054908.2, 46301.2, -0.026335, -252073, 36954.6, 86.8143, 59.965, -8.0863, 0.003797, 282, 0.0006073, 0.0002719, -40.08, -41.61, 15.19, 0.0006092, -68.96, -0.0001971, 0.003807, -570.2, 22.09, -27.9),
        list(3680397.5, 45661.3, -0.027606, -228411, 38277.5, 86.7698, 59.959, -6.3897, 0.003845, 269.1, 0.0006548, 0.0002699, -38.91, -40.71, 14.07, 0.001473, -48.55, -0.0001088, 0.004116, -573.9, 24.61, -37),
        list(3184298, 44681.1, -0.031208, -195043, 40138.4, 86.9087, 59.952, 4.4105, 0.003778, 246.3, 0.0007339, 0.00002834, -7.918, -39.73, 13.74, 0.003938, 115.8, 0.0002965, 0.004637, -584.4, 13.57, -43.17),
        list(2891783.7, 43989.3, -0.035179, -174207, 41195.4, 87.3094, 59.947, 12.691, 0.003647, 225.1, 0.0007762, -0.0001672, 12.01, -38.41, 13.49, 0.005503, 207, 0.0006584, 0.004876, -571.2, 6.686, -47.08),
        list(2499994.4, 42841.1, -0.044996, -145320, 42304.9, 88.3902, 59.94, 24.507, 0.003332, 187.8, 0.0008074, -0.0004934, 37.33, -35.8, 13.46, 0.007446, 299.9, 0.001308, 0.004987, -519.5, -1.735, -51.99),
        list(1948528.3, 40450.6, -0.074089, -104004, 42488.3, 91.4825, 59.929, 42.873, 0.002518, 122.7, 0.0007152, -0.001143, 68.48, -31.63, 15.78, 0.009113, 355.6, 0.002443, 0.004122, -358.1, -16.37, -48.3),
        list(1756921.8, 39301, -0.090307, -90047.5, 41931.4, 93.1714, 59.925, 47.026, 0.002381, 107.1, 0.0006821, -0.001322, 68.49, -30.8, 16.31, 0.009102, 328.7, 0.002761, 0.003771, -305.8, -18.76, -45.54),
        list(1495863.2, 37438.4, -0.1138, -71950.9, 40513.8, 95.9516, 59.919, 47.021, 0.002426, 95.57, 0.0006685, -0.0016, 65.58, -31.53, 17.45, 0.00907, 279.5, 0.003307, 0.00367, -266.5, -18.54, -46),
        list(1338026.3, 36191.9, -0.12695, -61748.9, 39277.4, 97.9882, 59.849, 47.017, 0.002542, 90.38, 0.0006669, -0.00181, 63.66, -32.67, 18.41, 0.009231, 255.2, 0.003759, 0.003633, -248.5, -19.38, -46.47),
        list(1125737.1, 34406.9, -0.14294, -48824.1, 37101.2, 101.364, 59.743, 47.012, 0.002766, 83.4, 0.0006445, -0.002186, 61.79, -34.65, 20.02, 0.009504, 224, 0.004542, 0.003537, -226.9, -21.44, -46.33),
        list(1000497.8, 33293.1, -0.15181, -41517.2, 35478.2, 103.845, 59.674, 47.009, 0.002944, 78.82, 0.0006252, -0.002451, 59.91, -35.79, 20.87, 0.009647, 204, 0.005115, 0.003426, -214.3, -22.96, -45.48),
        list(836123.08, 31736.3, -0.16396, -32123.8, 32827.3, 107.953, 59.575, 47.006, 0.003215, 71.39, 0.0005944, -0.002849, 55.58, -36.77, 21.47, 0.009602, 172.8, 0.006019, 0.003151, -195.8, -24.57, -42.74),
        list(617936.88, 29408.1, -0.18486, -19839.9, 27954.6, 116.094, 59.418, 47.002, 0.003693, 62.19, 0.0004222, -0.003853, 52.74, -38.33, 23.02, 0.009059, 128.9, 0.008037, 0.002491, -174.4, -25.05, -36.45),
        list(515795.39, 28126.2, -0.20201, -14102.7, 24791.9, 122.027, 59.328, 46.991, 0.003947, 58.75, 0.0002299, -0.004813, 52.06, -38.14, 23.06, 0.007939, 105.6, 0.009324, 0.001699, -157.8, -23.24, -29.56),
        list(458168.03, 27278.7, -0.21929, -10823.3, 22566.6, 126.536, 59.271, 46.869, 0.004088, 57.92, 0.0001311, -0.0057, 49.85, -36.57, 21.87, 0.006788, 93.01, 0.01001, 0.0007178, -140.8, -21.51, -22.85),
        list(383722.86, 26035.7, -0.26352, -6910.41, 19298.2, 133.572, 59.187, 46.69, 0.004381, 53.58, 0.0001054, -0.006956, 39.88, -29.26, 17.11, 0.004891, 80.09, 0.01003, -0.001726, -104.8, -17.21, -11.1),
        list(341537.92, 25173.4, -0.31377, -4879.99, 17202.9, 138.456, 59.469, 46.594, 0.004142, 46.66, 0.00008285, -0.007311, 30.04, -20.96, 12.51, 0.003854, 77.12, 0.009594, -0.003982, -81.82, -12.92, -4.574),
        list(287885.78, 23766.9, -0.43753, -2643.96, 14335.5, 146.133, 59.942, 46.584, 0.003082, 23.04, -0.0004189, -0.005168, 16.05, -7.391, 4.764, 0.003374, 68.03, 0.008514, -0.006263, -60.15, -3.77, -0.2739),
        list(227208.49, 20006.4, -0.77349, -327.464, 9539.61, 163.881, 67.904, 28.228, 0.001705, 16.12, -0.001276, -0.005386, 9.91, -0.6778, 0.2443, 0.003884, 45.56, 0.01167, -0.005631, -69.57, 0.5827, -0.06629),
        list(206514.33, 18385.9, -0.83901, 6.60112, 8039, 171.231, 70.209, 20.715, 0.00076, 17.24, -0.001647, -0.006464, 9.002, -0, -0, 0.005072, 36.71, 0.01555, -0.005641, -79.88, -0, -0),
        list(178273.94, 16178.4, -0.92108, 159.084, 6210.4, 178.571, 73.692, 9.1901, 0.0007839, 17.04, -0.001356, -0.00708, 4.715, -0, -0, 0.004605, 13.95, 0.02, -0.003065, -76.75, -0, -0),
        list(161627.18, 14785.9, -0.9865, 163.63, 5225.27, 180.659, 74.634, 3.3017, 0.0006175, 15.66, -0.0005248, -0.007305, 1.001, -0, -0, 0.002303, 5.513, 0.02553, -0.001981, -78.33, -0, -0),
        list(139264.24, 12824.7, -1.0674, 138.601, 4044.24, 181.713, 75.72, 1.5364, -0.00007736, 13.6, -0.0006635, -0.007602, 0.767, -0, -0, 0.0008748, 3.434, 0.0396, -0.00247, -84.17, -0, -0),
        list(125791.89, 11632.1, -1.1151, 117.539, 3425.22, 182.168, 76.393, 1.0756, -0.000343, 12.96, -0.0009206, -0.008038, 0.8648, -0, -0, 0.001131, 2.225, 0.05462, -0.002972, -88.93, -0, -0),
        list(96866.12, 8997.26, -1.2226, 70.1147, 2307.91, 182.553, 77.697, 0.18198, -0.001058, 15.61, -0.00198, -0.01196, 0.9614, -0, -0, 0.001864, -1.131, 0.139, -0.005228, -106.3, -0, -0),
        list(82333.455, 7636.31, -1.2729, 50.5093, 1853.95, 182.331, 78.26, -0.20351, -0.0006493, 25.02, -0.001765, -0.0237, 0.5157, -0, -0, 0.002151, -2.991, 0.2183, -0.00626, -107.3, -0, -0),
        list(73663.412, 6815.53, -1.3002, 41.3542, 1614.76, 182.023, 78.572, -0.41728, 0.003452, 41.49, -0.0009343, -0.05411, 0.2594, -0, -0, 0.00246, -4.367, 0.1753, -0.002468, -99.88, -0, -0),
        list(62042.494, 5707.09, -1.3337, 32.708, 1327.92, 181.364, 78.967, -0.68855, 0.0127, 37, -0.002745, -0.1178, -3.258, -0, -0, 0.002173, -8.366, 0.011, 0.01616, -206.5, -0, -0)).
}
else {
    set SEP["lat0"] to 22.60157.
    set SEP["lng0"] to -120.2748.
    set SEM to list(0.3, 0.5, 0.7, 0.82, 0.95, 1.15, 1.5, 2.1, 3.2, 5, 7, 9, 11.5).
    set SECD to list(134.2, 136.87, 143.2, 159.56, 265.1, 388.2, 275.87, 200.98, 176.04, 171.47, 184.69, 209.4, 231.79).
    set SECL to list(76.852, 63.902, 52.781, 94.692, 231.74, 232.52, 231.44, 229.78, 185.91, 154.34, 154.94, 150.85, 134.35).
    set SESA to list(40, 55, 74, 81, 90).
    set SESD to list(100, 117, 140, 134, 131).
    set SESL to list(205, 204, 62, 9, 0).
    set SETAB to list(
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
}
local SEROW is ShipNumbers().
if SEROW["ecd"] <> 1 {
    from { local i is 0. } until i >= SECD:length step { set i to i + 1. } do {
        set SECD[i] to SECD[i] * SEROW["ecd"].
        set SECL[i] to SECL[i] * SEROW["ecl"].
    }
    from { local i is 0. } until i >= SESD:length step { set i to i + 1. } do { set SESL[i] to SESL[i] * SEROW["ecl"]. }
}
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

function seAim {
    parameter g.
    set SEP["lat0"] to SEP["lat0"] + g:lat - SEP["lat"].
    set SEP["lng0"] to SEP["lng0"] + g:lng - SEP["lng"].
    if SEP["lat1"] <> 0 {
        set SEP["lat1"] to SEP["lat1"] + g:lat - SEP["lat"].
        set SEP["lng1"] to SEP["lng1"] + g:lng - SEP["lng"].
    }
    set SEP["lat"] to g:lat.
    set SEP["lng"] to g:lng.
}

function seArmsAz {
    parameter tg.
    if body:radius < 5000000 or not tg:loaded { return -1. }
    local b is tg:partsnamedpattern("OLIT[ ._](2|Base)").
    local c is tg:partsnamedpattern("OLM[ ._]B2|SS[ ._]OLM").
    if b:length = 0 or c:length = 0 or tg:partsnamedpattern("Chopstick|OLIT[ ._]MZ"):length = 0 { return -1. }
    local u is (tg:position - body:position):normalized.
    local n is vxcl(u, north:vector):normalized.
    local a is vxcl(u, c[0]:position - b[0]:position).
    return mod(arctan2(vdot(a, vcrs(u, n)), vdot(a, n)) + 360, 360).
}

function seArms {
    parameter az.
    set SEP["rotEnd"] to seLim(seWrap(181.4 - az), -80, 80).
}

function seSpin {
    parameter vq, k, d.
    return vq * cos(d) + vcrs(k, vq) * sin(d) + k * (vdot(k, vq) * (1 - cos(d))).
}

function seFrame {
    local g is ship:geoposition.
    local u is up:vector.
    local n is north:vector.
    return list(u * cos(g:lat) - n * sin(g:lat), vcrs(u, n), n * cos(g:lat) + u * sin(g:lat), g:lng).
}

function sePoint {
    parameter f, la, lo.
    return (f[0] * cos(lo - f[3]) + f[1] * sin(lo - f[3])) * cos(la) + f[2] * sin(la).
}

function seLean {
    parameter side.
    if body:radius < 5000000 { return. }
    if SEP["lat1"] = 0 {
        set SEP["lat1"] to SEP["lat0"].
        set SEP["lng1"] to SEP["lng0"].
    }
    local f is seFrame().
    local k is sePoint(f, SEP["lat"], SEP["lng"]).
    local p is sePoint(f, SEP["lat1"], SEP["lng1"]).
    local n is vxcl(p, f[2]):normalized.
    local dir is n * cos(SETAB[0][5]) + vcrs(p, n) * sin(SETAB[0][5]).
    local want is ship:orbit:inclination.
    local best is 1e9.
    local rot is 0.
    from { local w is 0. } until w > 30 step { set w to w + 0.25. } do {
        local d is side * w.
        local a is seSpin(p, k, -d).
        local vi is seSpin(dir, k, -d) * SEP["vHor"] + vcrs(a, f[2]) * constant:degtorad * 360 / body:rotationperiod * (body:radius + SEP["hStart"]).
        local up1 is vdot(vi, f[2]).
        local inc is arccos(seLim(abs(vdot(vcrs(a, vi):normalized, f[2])), -1, 1)).
        local e is abs(inc - want) + 0.02 * abs(d).
        if side > 0 and up1 < 0 { set e to e + 100. }
        if e < best {
            set best to e.
            set rot to d.
        }
    }
    local a is seSpin(p, k, -rot).
    local vi is seSpin(dir, k, -rot) * SEP["vHor"] + vcrs(a, f[2]) * constant:degtorad * 360 / body:rotationperiod * (body:radius + SEP["hStart"]).
    set SEP["sl"] to vdot(vi:normalized, (f[2] - a * vdot(a, f[2])):normalized).
    set SEP["rot"] to rot.
    set SEP["lat0"] to arcsin(vdot(a, f[2])).
    set SEP["lng0"] to seWrap(f[3] + arctan2(vdot(a, f[1]), vdot(a, f[0]))).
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

function seOff {
    parameter a.
    if body:radius < 5000000 { return SEP["lat0"] + SEP["dLat"] - a[1]. }
    local d is arccos(seLim(sin(SEP["lat0"]) * sin(SEP["lat"]) + cos(SEP["lat0"]) * cos(SEP["lat"]) * cos(SEP["lng0"] - SEP["lng"]), -1, 1)).
    return cos(d) * (SEP["lat0"] - a[1]) + sin(d) * constant:radtodeg * (SEP["sl"] - a[4]).
}

function seWay {
    parameter a.
    if body:radius < 5000000 { return a[4] > 0. }
    return abs(a[4] - SEP["sl"]) < 0.15.
}

function seSolve {
    if body:radius < 5000000 { return seLook(1). }
    local z is sePass(0).
    if z[3] < SEP["missMax"] and z[0] < time:seconds + 90000 { return z. }
    local a is sePass(40).
    if a[3] < SEP["missMax"] and a[0] < time:seconds + 90000 { return a. }
    local b is sePass(100).
    if b[3] < SEP["missMax"] and (a[3] > SEP["missMax"] or b[0] < a[0] - 20000) { return b. }
    return sePass(40).
}

function sePass {
    parameter side.
    set SEP["nrmMax"] to side.
    local a is seLook(-1).
    local keep is list(SEP["lat0"], SEP["lng0"], SEP["rot"], SEP["sl"]).
    local b is seLook(1).
    local ga is a[3] < SEP["missMax"].
    local gb is b[3] < SEP["missMax"].
    if gb and (not ga or b[0] < a[0]) or not ga and not gb and b[3] < a[3] { return b. }
    set SEP["lat0"] to keep[0].
    set SEP["lng0"] to keep[1].
    set SEP["rot"] to keep[2].
    set SEP["sl"] to keep[3].
    return a.
}

function seLook {
    parameter side.
    seLean(side).
    local rate is 360 / ship:orbit:period - 360 / body:rotationperiod.
    local pro is -120.
    local deep is -200.
    if body:radius < 5000000 {
        set pro to pro - max(0, ship:orbit:periapsis - 200000) / 2500.
        set deep to -260.
        local back is seLim((ship:orbit:periapsis - 130000) * 1.17, 0, 260000) / body:radius * constant:radtodeg.
        set SEP["dLat"] to -back * cos(SETAB[0][5]).
        set SEP["dLng"] to -back * sin(SETAB[0][5]) / cos(SEP["lat0"]).
    }
    local t0 is time:seconds + 400.
    local best is list(0, 0, 0, 1e9).
    local last is 70.
    if body:radius > 5000000 { set last to 160. }
    from { local k is 0. } until k > last step { set k to k + 1. } do {
        local nrm is 0.
        local a is seArrive(t0, pro, 0).
        from { local i is 0. } until i > 5 or a[0] = 0 step { set i to i + 1. } do {
            local b is seArrive(t0, pro - 1, nrm).
            set pro to seLim(pro - seLim((SEP["vStart"] - a[3]) / (b[3] - a[3]), -25, 25), deep, -60).
            local dl is seWrap(SEP["lng0"] + SEP["dLng"] - a[2]).
            if i = 0 and k = 0 and dl < 0 { set dl to dl + 360. }
            set t0 to t0 + dl / rate.
            if i > 1 {
                local d is seArrive(t0, pro, nrm + 10).
                set a to seArrive(t0, pro, nrm).
                if abs(seOff(a) - seOff(d)) > 0.001 { set nrm to seLim(nrm + 10 * seOff(a) / (seOff(a) - seOff(d)), -SEP["nrmMax"], SEP["nrmMax"]). }
            }
            set a to seArrive(t0, pro, nrm).
            if i = 0 and (not seWay(a) or abs(seOff(a)) > 4) { break. }
        }
        if a[0] > 0 and seWay(a) {
            local off is seOff(a) * constant:degtorad * body:radius.
            local miss is max(off, -off * SEP["missK"]).
            if miss < best[3] { set best to list(t0, pro, nrm, miss). }
            if miss < SEP["missMax"] { break. }
        }
        set t0 to t0 + 360 / rate.
    }
    return best.
}

function seDeorbit {
    parameter tick is { parameter t. wait 0.2. return true. }.
    local b is seSolve().
    local n is 0.
    until b[0] = 0 or b[0] - time:seconds < 1500 or n > 2 {
        local t is b[0] - 900.
        until time:seconds > t - 5 {
            if not tick(t) { return list(0, 0, 0, 1e9). }
            wait 0.1.
        }
        rcs off.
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
    local la is g:lat.
    local lo is g:lng.
    local cr is arctan2(ve, vdot(vv, north:vector)).
    local turn is SEP["rotEnd"] + (SEP["rot"] - SEP["rotEnd"]) * seLim((altitude - SEP["rotLow"]) / (SEP["rotTop"] - SEP["rotLow"]), 0, 1).
    if turn <> 0 {
        local f is seFrame().
        local k is sePoint(f, SEP["lat"], SEP["lng"]).
        local p is seSpin(up:vector, k, turn).
        local w is seSpin(vv, k, turn).
        local n is vxcl(p, f[2]):normalized.
        set la to arcsin(vdot(p, f[2])).
        set lo to f[3] + arctan2(vdot(p, f[1]), vdot(p, f[0])).
        set cr to arctan2(vdot(w, vcrs(p, n)), vdot(w, n)).
    }
    return list(en, altitude, arcsin(seLim(vs / vm, -1, 1)) * constant:degtorad, seWrap(lo - SEP["lng"]) * constant:degtorad * cos(SEP["lat"]) * body:radius,
        (la - SEP["lat"]) * constant:degtorad * body:radius, cr, vm, vs, ve, rr).
}

function seCoef {
    parameter mach, aoa.
    local i is 0.
    until i > SEM:length - 3 or SEM[i + 1] > mach { set i to i + 1. }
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
    local far is 600000.
    if body:radius > 5000000 { set far to 900000. }
    return abs(d[2]) < far and abs(d[3]) < 250000.
}

local SEGAS is list().
function seAir {
    if SEGAS:length > 0 { return. }
    local at is body:atm.
    from { local h is 0. } until h > at:height + 1000 step { set h to h + 1000. } do {
        local k is constant:idealgas * max(100, at:alttemp(min(h, at:height - 100))) / at:molarmass.
        SEGAS:add(list(at:altitudepressure(h) * 101325 / k, sqrt(at:adbidx * k))).
    }
}

function sePull {
    parameter rv, vo, ax, bank, kg.
    local rm is rv:mag.
    local u is rv / rm.
    local h is rm - body:radius.
    local g is u * (-body:mu / rm ^ 2).
    if h >= body:atm:height { return g. }
    local va is vo - vcrs(rv, ax).
    local vm is va:mag.
    local w is va / vm.
    local i is floor(max(0, h) / 1000).
    local k is max(0, h) / 1000 - i.
    local a is SEGAS[i].
    local b is SEGAS[i + 1].
    local cf is seCoef(vm / (a[1] + (b[1] - a[1]) * k), 70).
    local press is (a[0] + (b[0] - a[0]) * k) * vm * vm / 2 / kg.
    return g - w * (press * cf[0]) + (vxcl(w, u):normalized * cos(bank) + vcrs(u, w):normalized * sin(bank)) * (press * cf[1]).
}

function seDrop {
    parameter bank, tick.
    seAir().
    wait 0.
    local f is seFrame().
    local rv is -body:position.
    local vo is ship:velocity:orbit.
    local kg is ship:mass * 1000.
    local ax is f[2] * (constant:degtorad * 360 / body:rotationperiod).
    local t is 0.
    local h is altitude.
    local n is 0.
    until h < 8000 or t > 6000 {
        local dt is choose 3 if h < body:atm:height else 8.
        local am is sePull(rv + vo * (dt / 2), vo + sePull(rv, vo, ax, bank, kg) * (dt / 2), ax, bank, kg).
        set rv to rv + (vo + am * (dt / 2)) * dt.
        set vo to vo + am * dt.
        set h to rv:mag - body:radius.
        set t to t + dt.
        set n to n + 1.
        if mod(n, 8) = 0 { tick:call(). }
    }
    local u is rv:normalized.
    return list(arcsin(vdot(u, f[2])), seWrap(f[3] + arctan2(vdot(u, f[1]), vdot(u, f[0])) - 360 * t / body:rotationperiod)).
}

function seFly {
    parameter tick, logPath is "".
    if SEP["lat1"] = 0 { seLean(1). }
    local s is seState().
    set seIdx to 0.
    set seKd to 0.
    set seKl to 0.
    if SEP["rot"] <> 0 {
        local mid is SEP["rot"].
        local best is 1e9.
        local rot is mid.
        from { local k is mid - 5. } until k > mid + 5 step { set k to k + 0.5. } do {
            set SEP["rot"] to k.
            set seIdx to 0.
            local gd is seGuide(seState())[2].
            local e is abs(gd[3]) / 1000 + 20 * abs(gd[4]) * constant:radtodeg.
            if e < best {
                set best to e.
                set rot to k.
            }
        }
        set SEP["rot"] to rot.
        set s to seState().
        set seIdx to 0.
    }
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
            if s[1] < SEP["hFix"] and tEst > 0 {
                set fixA to seLim(fixA + seLim(seA - aoa, -4, 4) * 0.12, -8, 8).
                set fixB to seLim(fixB + seLim(seWrap(seB - bk), -8, 8) * 0.12, -12, 12).
            }
            set tEst to now.
            set vsE to s[7].
            set jE to jac.
            set g to seGuide(s).
            local pe is abs(steeringmanager:angleerror).
            if altitude > SEP["hRcs"] {
                local re is abs(steeringmanager:rollerror).
                if altitude > SEP["hFine"] { set steeringmanager:maxstoppingtime to 0.7. }
                else { set steeringmanager:maxstoppingtime to 2. }
                if pe > 6 or re > 15 { rcs on. }
                else if pe < 3 and re < 6 and ship:angularvel:mag < 0.08 { rcs off. }
            }
            else if pe > 25 and altitude > 12000 { rcs on. }
            else if altitude < 12000 and pe > 8 { rcs on. }
            else if pe < 4 or altitude > 12000 and pe < 15 { rcs off. }
            if sas { sas off. }
            if logPath <> "" and altitude < SEP["hLog"] {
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
