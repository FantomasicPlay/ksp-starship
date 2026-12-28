global SW is lexicon("img", lexicon()).
global SwC is lexicon(
    "text", rgb(0.953, 0.961, 0.969), "label", rgb(0.624, 0.69, 0.902), "off", rgb(0.31, 0.365, 0.612), "ok", rgb(0.271, 0.831, 0.514),
    "warn", rgb(1, 0.71, 0.18), "bad", rgb(1, 0.38, 0.337), "dark", rgb(0.04, 0.05, 0.173)).

function SwPut {
    parameter w, t.
    if w:text <> t { set w:text to t. }
}

function SwBg {
    parameter w, key, img.
    if SW["img"]:haskey(key) and SW["img"][key] = img { return. }
    set SW["img"][key] to img.
    if img = "" { set w:style:bg to "". }
    else { set w:style:bg to "starship_win/" + img. }
}

function SwLabel {
    parameter box, t, wd, ht, fs, col, al is "left".
    local w is box:addlabel(t).
    set w:style:width to wd.
    set w:style:height to ht.
    set w:style:fontsize to fs.
    set w:style:textcolor to SwC[col].
    set w:style:align to al.
    return w.
}

function SwPic {
    parameter box, img, wd, ht, top is 0.
    local w is box:addlabel("").
    set w:style:width to wd.
    set w:style:height to ht.
    set w:style:margin:top to top.
    if img <> "" { set w:style:bg to "starship_win/" + img. }
    return w.
}

function SwLook {
    parameter w, key, a, b, c, col, colh is "".
    if SW["img"]:haskey(key) and SW["img"][key] = a + col { return. }
    set SW["img"][key] to a + col.
    if colh = "" { set colh to col. }
    local s is w:style.
    set s:bg to "starship_win/" + a.
    set s:focused:bg to "starship_win/" + a.
    set s:hover:bg to "starship_win/" + b.
    set s:active:bg to "starship_win/" + c.
    set s:on:bg to "starship_win/" + c.
    set s:hover_on:bg to "starship_win/" + c.
    set s:active_on:bg to "starship_win/" + c.
    set s:focused_on:bg to "starship_win/" + c.
    set s:textcolor to SwC[col].
    set s:focused:textcolor to SwC[col].
    set s:hover:textcolor to SwC[colh].
    set s:active:textcolor to SwC[colh].
    set s:on:textcolor to SwC[colh].
    set s:hover_on:textcolor to SwC[colh].
    set s:active_on:textcolor to SwC[colh].
    set s:focused_on:textcolor to SwC[colh].
}

function SwButton {
    parameter box, key, t, wd, ht, fs, act, top is 0, img is "button", col is "text".
    local w is box:addbutton(t).
    set w:style:width to wd.
    set w:style:height to ht.
    set w:style:fontsize to fs.
    set w:style:align to "center".
    set w:style:margin:top to top.
    set w:style:border:h to 6.
    set w:style:border:v to 6.
    SwLook(w, key, img + "_normal", img + "_hover", img + "_pressed", col).
    set w:onclick to act.
    return w.
}

function SwSkin {
    parameter w.
    set w:style:bg to "starship_win/window_bg".
    set w:style:border:h to 10.
    set w:style:border:v to 10.
    set w:style:padding:h to 0.
    set w:style:padding:v to 0.
    set w:style:margin:h to 0.
    set w:style:margin:v to 0.
    for s in list(w:skin:label, w:skin:button) {
        set s:margin:h to 0.
        set s:margin:v to 0.
        set s:padding:h to 0.
        set s:padding:v to 0.
        set s:border:h to 0.
        set s:border:v to 0.
        set s:wordwrap to false.
        set s:hstretch to false.
        set s:vstretch to false.
    }
}

function SwPaint {
    parameter w, key, t, col.
    SwPut(w, t).
    if SW["img"]:haskey(key) and SW["img"][key] = col { return. }
    set SW["img"][key] to col.
    set w:style:textcolor to SwC[col].
}
