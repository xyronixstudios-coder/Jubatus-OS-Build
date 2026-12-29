#!/bin/sh
# Ctrl+Alt+F2 ile bir konsola geçin, giriş yapın ve çalıştırın: sudo jubatus-plymouth-test
plymouthd --debug --debug-file=/tmp/plymouth.log --mode=boot 2>/dev/null
plymouth show-splash; sleep 8; plymouth quit
echo "--- tema ---"; plymouth-set-default-theme; cat /etc/plymouth/plymouthd.conf
echo "--- günlüğün son 25 satırı ---"; tail -25 /tmp/plymouth.log
