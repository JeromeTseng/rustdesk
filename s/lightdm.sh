. files/lib.sh; host
pkgs xorg xfce4 lightdm light-locker xfce4-terminal x11-xserver-utils; rustdesk; reboot
echo "#### at the greeter"; state; shot greeter
echo "#### log in through the session"; ctl login 60 $OSPW; state; shot after-login
echo "#### lock, then unlock through a session"; vm 'cat /etc/lightdm/lightdm.conf | grep -v "^#" | head; pgrep -a light-locker'
vm 'P=$(pgrep -u alice xfce4-session); export $(tr "\0" "\n" < /proc/$P/environ | grep -E "^(DISPLAY|XAUTHORITY|DBUS_SESSION_BUS_ADDRESS|XDG_RUNTIME_DIR|XDG_SESSION_ID)="); sudo -E -u alice light-locker-command -l; sleep 5'; sleep 5
state; shot locked; ctl unlock 60 $OSPW; state; shot after-unlock
for i in 1 2 3; do echo "#### greeter after boot, round $i"; reboot 5; ctl boot$i 60 $OSPW; state; shot boot$i; done; logs
