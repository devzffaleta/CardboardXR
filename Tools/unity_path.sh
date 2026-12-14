#!/bin/zsh
# Finds the Unity Editor for this project and puts its binary in $U. Sourced by the build scripts:
#   source ${0:A:h}/unity_path.sh || exit 1
# Order, first match wins (nothing here is a fixed path to one machine):
#   1. $UNITY: the Unity binary itself (…/Unity.app/Contents/MacOS/Unity)
#   2. Tools/local.env (git-ignored), which may set UNITY or UNITY_EDITORS
#   3. $UNITY_EDITORS: a folder of Editors by version, as Unity Hub lays them out
#   4. Unity Hub's own "Installs" location (Preferences > Installs), read from its settings
#   5. Unity Hub's default, /Applications/Unity/Hub/Editor
# The version is the project's own, from ProjectSettings/ProjectVersion.txt.
_P=${0:A:h:h}
[ -f $_P/Tools/local.env ] && source $_P/Tools/local.env
_VERSION=$(sed -n 's/^m_EditorVersion: //p' $_P/ProjectSettings/ProjectVersion.txt)
_HUB_SETTINGS="$HOME/Library/Application Support/UnityHub"

_candidates=()
[ -n "${UNITY:-}" ] && _candidates+=("$UNITY")
[ -n "${UNITY_EDITORS:-}" ] && _candidates+=("$UNITY_EDITORS/$_VERSION/Unity.app/Contents/MacOS/Unity")
# The Hub keeps the Installs folder as a JSON string in secondaryInstallPath.json.
if [ -f "$_HUB_SETTINGS/secondaryInstallPath.json" ]; then
    _hub=$(sed -e 's/^"//' -e 's/"$//' "$_HUB_SETTINGS/secondaryInstallPath.json")
    [ -n "$_hub" ] && _candidates+=("$_hub/$_VERSION/Unity.app/Contents/MacOS/Unity")
fi
_candidates+=("/Applications/Unity/Hub/Editor/$_VERSION/Unity.app/Contents/MacOS/Unity")

U=""
for _c in "${_candidates[@]}"; do
    if [ -x "$_c" ]; then U=$_c; break; fi
done
if [ -z "$U" ]; then
    echo "Unity $_VERSION not found. Looked in:"
    printf '  %s\n' "${_candidates[@]}"
    echo "Set UNITY or UNITY_EDITORS, or put them in Tools/local.env (see Tools/local.env.example)."
    return 1
fi
unset _P _VERSION _HUB_SETTINGS _hub _candidates _c
