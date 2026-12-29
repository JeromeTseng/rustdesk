. files/lib.sh; host
pkgs xorg sddm i3-wm xterm x11-xserver-utils; rustdesk; vm 'mkdir -p /home/alice/.config/i3; echo "exec xterm" > /home/alice/.config/i3/config; chown -R alice: /home/alice/.config'; reboot
echo "#### at the greeter"; state; shot greeter
echo "#### log in on the console"; for ((i=0;i<${#OSPW};i++)); do mon "sendkey ${OSPW:$i:1}"; sleep 0.2; done; mon "sendkey ret"; sleep 25
state; shot desktop; ctl after 30; ls /tmp >/dev/null; vm 'ls /tmp/xauth_* /home/alice/.Xauthority'; logs
