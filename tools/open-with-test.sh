#!/bin/sh
# Root, on the phone: "Open with another app" from File Manager. Runs tools/open-with-test.qml under
# File Manager's AppArmor profile and app id, which asks Content Hub for LibreOffice as a Destination
# for Report.docx, then checks the document arrived and Writer opened it. Screen: /tmp/ow-open.raw.
# The phone should be unlocked. Usage: open-with-test.sh [path to a .docx]
H=/home/phablet; ID=libreoffice.juujbyg
DOC=${1:-"$H/Documents/LibreOffice test/Report.docx"}
FM=$(readlink /usr/share/click/preinstalled/filemanager.ubports/current); FM_ID=filemanager.ubports_filemanager_$FM
ENV="export XDG_RUNTIME_DIR=/run/user/32011 DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/32011/bus"
ours() { for e in /proc/[0-9]*/exe; do case "$(readlink $e 2>/dev/null)" in */$ID/*) p=${e#/proc/}; echo ${p%/exe};; esac; done; }
[ -f "$DOC" ] || { echo "no test document at $DOC"; exit 1; }
for p in $(ours); do kill -9 $p; done
c=$(dbus-send --system --print-reply --dest=com.canonical.Unity.Screen /com/canonical/Unity/Screen com.canonical.Unity.Screen.keepDisplayOn | awk '/int32/{print $2}')
DD=$H/.local/share/$ID/Documents
before=$(ls "$DD" 2>/dev/null | grep -c "^Report")
D=$H/.cache/filemanager.ubports; mkdir -p $D
cp /tmp/open-with-test.qml $D/ && cp "$DOC" $D/Report.docx && chown -R phablet: $D
su phablet -c "$ENV; cd $D; APP_ID=$FM_ID QT_QPA_PLATFORM=offscreen timeout 25 aa-exec -p $FM_ID -- qmlscene $D/open-with-test.qml" 2>&1 | grep -E "offered|requested|state|not offered" | head
sleep 30
timeout 20 mirscreencast -m /run/user/32011/mir_socket_trusted -n 1 -f /tmp/ow-open.raw >/dev/null 2>&1
echo "--- Report files in LibreOffice's documents: before $before, now $(ls "$DD" | grep -c '^Report')"
ls -la --time-style=+%T "$DD" | grep Report
echo "--- LibreOffice running:"; for p in $(ours); do echo "$p $(cat /proc/$p/attr/current) $(tr '\0' ' ' < /proc/$p/cmdline | cut -c1-200)"; done
echo "--- denials:"; dmesg | grep DENIED | grep -E "$ID|filemanager" | sed -E 's/.*apparmor="DENIED"//; s/ (pid|fsuid|ouid)=[0-9]+//g' | sort | uniq -c | tail -10 | cut -c1-220
rm -f $D/open-with-test.qml $D/Report.docx
dbus-send --system --dest=com.canonical.Unity.Screen /com/canonical/Unity/Screen com.canonical.Unity.Screen.removeDisplayOnRequest int32:$c
echo END
