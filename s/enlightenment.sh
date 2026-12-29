. files/lib.sh; XRES=1280 YRES=800 host
pkgs xorg enlightenment lightdm x11-utils xdotool; rustdesk
vm 'ls /usr/share/xsessions; printf "[Seat:*]\nautologin-user=alice\nautologin-session=enlightenment\n" > /etc/lightdm/lightdm.conf; groupadd -rf autologin; usermod -aG autologin alice'; reboot 40; shot wizard
for i in 1 2 3 4 5 6 7 8 9 10 11 12; do mon "sendkey ret"; sleep 3; done; shot wizard-end; state
vm 'P=$(pgrep -u alice -x enlightenment | head -1); export $(tr "\0" "\n" < /proc/$P/environ | grep -E "^(DISPLAY|XAUTHORITY|DBUS_SESSION_BUS_ADDRESS|XDG_RUNTIME_DIR)="); (sudo -E -u alice setsid rustdesk > /tmp/ui.log 2>&1 &); sleep 20; sudo -E -u alice xwininfo -root -tree | grep -i rustdesk; for w in $(sudo -E -u alice xdotool search --class rustdesk); do sudo -E -u alice xwininfo -id $w | grep -E "xwininfo|Width|Height|Map State|Absolute"; done; tail -20 /tmp/ui.log | cut -c1-200'; shot rustdesk; ctl e17 15
