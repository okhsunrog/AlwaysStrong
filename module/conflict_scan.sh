#!/system/bin/sh
# Report known conflicts without modifying the user's modules. Called on every
# boot so a newly installed conflict is visible in the log, while ownership of
# enable/disable/removal decisions stays with the user.

CONFLICTS='
playintegrityfix
playintegrityfork
play_integrity_fix
playcurl
playcurlNEXT
tricky_store_v2
TrickyStore
tee_simulator
TEESimulator
TEESimulator-RS
safetynet-fix
Universal_SafetyNet_Fix
MagiskHidePropsConf
TA_utl
tricky_addon
TA_enhanced
tsupport-advance
Yurikey
pif_strong
pif_force
specter
'

MODPATH="${MODPATH:-/data/adb/modules/tricky_store}"
LOG=${1:-/dev/null}
MODULES_DIR="${ALWAYSSTRONG_MODULES_DIR:-/data/adb/modules}"
SELF_BASENAME=$(basename "$MODPATH")
found=0

for c in $CONFLICTS; do
    [ "$c" = "$SELF_BASENAME" ] && continue
    d="$MODULES_DIR/$c"
    [ -d "$d" ] || continue
    if [ -f "$d/disable" ] || [ -f "$d/remove" ]; then
        continue
    fi
    found=$((found + 1))
    echo "active conflicting module: $c" >> "$LOG" 2>/dev/null
done

# Tell the caller how many we found, so service.sh can decide whether to log.
exit $found
