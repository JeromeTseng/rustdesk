. files/lib.sh; host
pkgs xorg cinnamon lightdm slick-greeter gnome-terminal libayatana-appindicator3-1; rustdesk; reboot
echo "#### log in 40 s after boot"; shot greeter; ctl login 75 $OSPW; state; shot desktop
vm 'P=$(pgrep -u alice -x cinnamon | head -1); export $(tr "\0" "\n" < /proc/$P/environ | grep -E "^(DISPLAY|XAUTHORITY|DBUS_SESSION_BUS_ADDRESS|XDG_RUNTIME_DIR)="); for n in org.kde.StatusNotifierWatcher org.x.StatusNotifierWatcher; do sudo -E -u alice busctl --user get-property org.kde.StatusNotifierWatcher /StatusNotifierWatcher org.kde.StatusNotifierWatcher RegisteredStatusNotifierItems; done; sudo -E -u alice busctl --user list | grep -iE "status|xapp|appind"; ps -u alice -o pid,args | grep -E "[r]ustdesk|[x]app"; dpkg -l cinnamon xapps-common | tail -2'; logs
