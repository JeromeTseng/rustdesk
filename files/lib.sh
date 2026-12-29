W=$PWD; O=$W/out; mkdir -p $O; RDPW=$(openssl rand -hex 8); OSPW=$(openssl rand -hex 4); export RD_PW=$RDPW
SSHO="-o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o LogLevel=ERROR -o ConnectTimeout=5 -i $W/vmkey"
vm() { ssh $SSHO -p 2222 root@127.0.0.1 "$@" < /dev/null; }
vmsh() { ssh $SSHO -p 2222 root@127.0.0.1 bash -s; }
vmcp() { scp -q $SSHO -P 2222 "$@"; }
mon() { echo "$*" | sudo socat - UNIX-CONNECT:$W/mon.sock >/dev/null; }
wait_ssh() { for i in $(seq 60); do vm true 2>/dev/null && return 0; sleep 3; done; echo "ssh timeout"; return 1; }
shot() { mon "screendump /tmp/q.ppm"; sleep 1; sudo chmod a+r /tmp/q.ppm; convert /tmp/q.ppm $O/screen-$1.png; echo "screen $1: $(identify -format '%wx%h %k colours' $O/screen-$1.png)"; }
ctl() { ( cd $W && PYTHONPATH=$W/py timeout 300 python3 py/ctl.py "$@" ); }
host() {
  sudo chmod 666 /dev/kvm; sudo apt-get update -q >/dev/null
  sudo DEBIAN_FRONTEND=noninteractive apt-get install -yq --no-install-recommends qemu-system-x86 qemu-utils cloud-image-utils socat imagemagick ffmpeg python3-protobuf protobuf-compiler >/dev/null 2>&1
  mkdir -p py; cp files/rd.py files/ctl.py files/message.proto py/; (cd py; protoc --python_out=. message.proto)
  curl -fsSLo rd.deb https://github.com/rustdesk/rustdesk/releases/download/nightly/rustdesk-1.5.5-x86_64.deb; sha256sum rd.deb
  curl -fsSLo base.img ${IMG:-https://cloud.debian.org/images/cloud/trixie/latest/debian-13-generic-amd64.qcow2}; ls -l base.img
  qemu-img create -q -f qcow2 -F qcow2 -b base.img vm.qcow2 30G; ssh-keygen -q -t ed25519 -N '' -f vmkey
  cat > user-data <<UD
#cloud-config
disable_root: false
ssh_pwauth: false
users:
  - name: alice
    plain_text_passwd: $OSPW
    lock_passwd: false
    shell: /bin/bash
runcmd:
  - mkdir -p /root/.ssh
  - echo "$(cat vmkey.pub)" > /root/.ssh/authorized_keys
UD
  cloud-localds seed.img user-data
  qemu-system-x86_64 -enable-kvm -cpu host -smp 4 -m 8192 -device virtio-vga,xres=${XRES:-1360},yres=${YRES:-768} -display none \
    -drive file=vm.qcow2,if=virtio -drive file=seed.img,if=virtio,format=raw \
    -netdev user,id=n0,hostfwd=tcp:127.0.0.1:2222-:22,hostfwd=tcp:127.0.0.1:21118-:21118 -device virtio-net-pci,netdev=n0 \
    -monitor unix:$W/mon.sock,server,nowait -serial file:$O/serial.log -daemonize
  wait_ssh; vm 'cloud-init status --wait; uname -r; . /etc/os-release; echo $PRETTY_NAME'
}
pkgs() { vm "export DEBIAN_FRONTEND=noninteractive; apt-get update -q >/dev/null; apt-get install -yq $* > /tmp/apt.log 2>&1; echo apt=\$?; tail -2 /tmp/apt.log"; }
rustdesk() { # the settings are there before the first start
  vmcp rd.deb root@127.0.0.1:/root/rd.deb
  vmsh <<X
for h in /root /home/alice; do mkdir -p \$h/.config/rustdesk
printf "password = '$RDPW'\n" > \$h/.config/rustdesk/RustDesk.toml
printf "[options]\ndirect-server = 'Y'\ncustom-rendezvous-server = '127.0.0.1'\nallow-auto-update = 'N'\nverification-method = 'use-permanent-password'\n" > \$h/.config/rustdesk/RustDesk2.toml; done
chown -R alice: /home/alice/.config; export DEBIAN_FRONTEND=noninteractive
apt-get install -yq /root/rd.deb > /tmp/rd.log 2>&1; echo rustdesk=\$?; systemctl is-active rustdesk
X
}
reboot() { vm 'systemctl reboot' || true; sleep 12; wait_ssh; sleep ${1:-25}; }
state() { vmsh <<'X'
loginctl list-sessions --no-legend; for s in $(loginctl list-sessions --no-legend | awk '{print $1}'); do echo "$s $(loginctl show-session $s -p Name -p Type -p Class -p State -p Display -p VTNr -p LockedHint -p Active | tr '\n' ' ')"; done
ps -eo pid,user,lstart,args | grep -E "[X]org|[r]ustdesk --" | cut -c1-210
for p in $(pgrep -f "rustdesk --server"); do echo "$p $(tr '\0' '\n' < /proc/$p/environ | grep -E '^(DISPLAY|XAUTHORITY|USER|XDG_SESSION_ID)=' | tr '\n' ' ')"; done
X
}
logs() { vm 'for f in $(find /root/.local/share/logs /home/*/.local/share/logs -name "*.log" 2>/dev/null); do echo "== $f"; grep -aE "ERROR|WARN|panic|display|DISPLAY|xauth|XAUTH|seat0|session" $f | tail -25 | cut -c1-240; done'; }
