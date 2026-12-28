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

function TowerBasePart {
    parameter TowerVsl.
    return TowerFind(TowerVsl, "OLIT.2", "Starship Orbital Launch Integration Tower Base", "OLIT[ ._](2|Base)").
}

function TowerMountPart {
    parameter TowerVsl.
    return TowerFind(TowerVsl, "OLM.B2", "Starship Orbital Launch Mount", "OLM[ ._]B2|SS[ ._]OLM").
}
