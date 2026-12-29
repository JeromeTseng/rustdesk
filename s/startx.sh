. files/lib.sh; host
pkgs xorg xinit openbox xterm; rustdesk
vmsh <<'X'
mkdir -p /etc/systemd/system/getty@tty1.service.d; printf '[Service]\nExecStart=\nExecStart=-/sbin/agetty --autologin alice --noclear %%I $TERM\n' > /etc/systemd/system/getty@tty1.service.d/a.conf
printf 'xterm &\nexec openbox\n' > /home/alice/.xinitrc; printf '[ "$(tty)" = /dev/tty1 ] && exec startx\n' > /home/alice/.bash_profile; chown alice: /home/alice/.xinitrc /home/alice/.bash_profile
X
reboot; state; shot desktop; ctl startx 20; logs
