global MessageHud is true.
global LastMessageSentTime is 0.

function ReadSettings {
    if homeconnection:isconnected and exists("0:/settings.json") { return readjson("0:/settings.json"). }
    return lexicon().
}

function SettingOr {
    parameter all, key, other.
    if all:haskey(key) { return all[key]. }
    return other.
}

function LogPlace {
    parameter fileName.
    if not exists("0:/logs") { createdir("0:/logs"). }
    return "0:/logs/" + fileName.
}

function MessageLamp {
    parameter lamp.
    if defined message32 { set icon32:style:bg to "starship_img/starship_signal_" + lamp. }
}

function sendMessage {
    parameter ves, msg.
    local link is ves:connection.
    if not link:isconnected {
        print "connection could not be established..".
        if MessageHud { HUDTEXT("Sending a Message failed due to Connection problems..", 10, 2, 20, red, false). }
        MessageLamp("red").
    }
    else if link:sendmessage(msg) {
        if msg = "ping" { return. }
        print "message sent: (" + msg + ")".
        MessageLamp("green").
    }
    else {
        print "message could not be sent!! (" + msg + ")".
        if MessageHud { HUDTEXT("Sending a Message failed!", 10, 2, 20, red, false). }
        MessageLamp("red").
    }
    set LastMessageSentTime to time:seconds.
}

function LoadRow {
    parameter group, unloadTo, loadTo, packTo, unpackTo.
    set group:unload to unloadTo.
    set group:load to loadTo.
    wait 0.001.
    set group:pack to packTo.
    set group:unpack to unpackTo.
    wait 0.001.
}

function LoadFar {
    parameter group, distance.
    LoadRow(group, distance, distance - 5000, distance - 2500, distance - 10000).
}

function IsOxidizer {
    parameter res.
    return res:name = "Oxidizer" or res:name = "LqdOxygen" or res:name = "CooledLqdOxygen".
}

function IsFuel {
    parameter res.
    return res:name = "LiquidFuel" or res:name = "LqdMethane" or res:name = "CooledLqdMethane".
}
