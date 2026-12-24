#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
KSP="${KSP:?set KSP to your Kerbal Space Program folder}"
M="$KSP/KSP_x64_Data/Managed"
CSC=$(ls -d "/c/Program Files/dotnet/sdk/"*/Roslyn/bincore/csc.dll | tail -1)
w() { cygpath -w "$1"; }
refs=()
for r in mscorlib System System.Core UnityEngine UnityEngine.CoreModule UnityEngine.AnimationModule UnityEngine.TextRenderingModule Assembly-CSharp; do refs+=( "-r:$(w "$M/$r.dll")" ); done
mkdir -p GameData/OverlayLink/Plugins
dotnet "$(w "$CSC")" -nologo -nostdlib -target:library -optimize+ -langversion:7.3 "${refs[@]}" "-out:$(w GameData/OverlayLink/Plugins/OverlayLink.dll)" "$(w src/Capture.cs)" "$(w src/OverlayLink.cs)"
ls -la GameData/OverlayLink/Plugins
