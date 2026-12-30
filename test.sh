#!/bin/bash
# Run as your Ubuntu desktop user. Reads boot evidence locally and asks before staging.
set -euo pipefail
export LC_ALL=C
cd "$(dirname "$0")"
head=9457364312b80c2eec675a320d99a9aa2d93e740
original=f5a7f29f1c529e6cc6ca6b06996019abb4d7635875a67179dd278c66cf7696df
trial=ce4affe1c6bdfc108f5b41a9f7d018a44ba9ed556b711e13d24398d4cdc924f4
archive=5785ed1a6aceefb7fb0024b5e1fb8a9e67f3bf01a0105314141480ca64de5560
theme=usr/share/plymouth/themes/aurora
kernel=$(uname -r)
image=/boot/initrd.img-$kernel
fail() { echo "STOP: $*" >&2; exit 1; }
digest() { sha256sum | cut -d' ' -f1; }
[[ $EUID != 0 ]] || fail "Use bash test.sh as your desktop user."
[[ $(uname -m) == aarch64 && -f /usr/lib/aurora/image-format ]] || fail "Expected Aurora Linux arm64."
grep -qx 'ID=ubuntu' /etc/os-release || fail "Expected Ubuntu."
grep -zqx 'apple,j716s' /sys/firmware/devicetree/base/compatible || fail "Expected J716s."
[[ $(findmnt -n -o FSTYPE -M /boot) == ext4 ]] || fail "Expected a separate ext4 /boot."
[[ $(digest <pr236) == "$archive" ]] || fail "Test archive differs."
baseline() {
  echo "Kernel $kernel"
  local units errors
  units=$(systemctl list-units --state=failed --no-legend --plain --no-pager | wc -l) || units=unknown
  errors=$(sudo journalctl -k -b -p err --quiet -o json --no-pager | wc -l) || errors=unknown
  echo "Failed units: $units"
  echo "Kernel error entries: $errors"
  if [[ -e /sys/fs/selinux/enforce ]]; then
    echo "SELinux active. Review denials locally before reporting."
  else
    echo "SELinux enforcement interface absent."
  fi
}
case ${1:-prepare} in
  clean)
    [[ -f /boot/pr236 && ! -L /boot/pr236 && $(digest </boot/pr236) == "$archive" ]] || fail "No matching test file."
    sudo unlink /boot/pr236
    echo "Removed only /boot/pr236."
    exit ;;
  after)
    [[ -f before.txt && -f boot-id ]] || fail "Return to the directory used to stage the test."
    [[ $(cat boot-id) != "$(cat /proc/sys/kernel/random/boot_id)" ]] || fail "Still on the preparation boot."
    umask 077
    exec > >(tee result.txt)
    echo "PR 236 / $head / M5 Pro J716s"
    echo "BEFORE"; cat before.txt
    echo "NOW"; baseline | tee after.txt
    grep -Fxq "Kernel $kernel" before.txt || fail "Kernel changed. Repeat with a comparable baseline."
    result=unavailable
    if sudo test -f /run/plymouth/aurora.script; then
      result=$(sudo tail -n +5 /run/plymouth/aurora.script | digest)
    fi
    case "$result" in
      "$trial") echo "MATCH: retained Plymouth script matches the PR. Confirm the visual result." ;;
      "$original") echo "Stock script retained. The test may have been skipped or the script regenerated. Do not claim a verified match." ;;
      *) echo "No matching retained script. Runtime evidence inconclusive. Record exactly what you saw." ;;
    esac
    echo "Review errors locally with sudo journalctl -k -b -p err and systemctl --failed."
    echo "Report only reviewed results. See README.md. No data has been sent."
    exit ;;
  prepare) ;;
  *) fail "Use prepare, after or clean." ;;
esac
[[ ! -e /boot/pr236 && ! -L /boot/pr236 && ! -e boot-id ]] || fail "Already staged or occupied. Check README.md."
[[ ! -e /run/reboot-required ]] || fail "A restart is pending. Take a normal boot first."
[[ $(dpkg-query -W -f='${Status} ${Version}' plymouth-theme-aurora) == 'install ok installed 2' ]] || fail "Expected theme v2."
[[ $(digest <"/$theme/aurora.script") == "$original" ]] || fail "Installed theme differs."
grep -qw splash /proc/cmdline || fail "This session was booted without splash."
[[ -f "$image" ]] || fail "No matching initramfs."
command -v lsinitrd >/dev/null || fail "Need dracut's lsinitrd."
echo "Checking the current boot image and GRUB entry. sudo may ask for your Ubuntu password."
sudo -v
sudo awk -v target="/initrd.img-$kernel" '$1=="initrd" && $NF==target {ok=1} END {exit !ok}' /boot/grub/grub.cfg || fail "Expected initrd /initrd.img-$kernel in GRUB."
[[ $(sudo lsinitrd -f "$theme/aurora.script" "$image" | digest) == "$original" ]] || fail "Boot image lacks the stock v2 script."
sudo lsinitrd "$image" | grep -E 'usr/share/plymouth/themes/spinner/watermark.png( |$)' >/dev/null || fail "Spinner watermark missing."
echo "Check that macOS is accessible from Startup Options and you have a recovery path."
echo "This adds only /boot/pr236 (18 KiB). It leaves the installed theme, default initrd and GRUB configuration alone."
read -r -p 'Type stage to prepare the one-boot test: ' answer
[[ "$answer" == stage ]] || fail "Cancelled."
umask 077
baseline | tee before.txt
sudo install -o root -g root -m 0644 -T pr236 /boot/pr236
[[ $(digest </boot/pr236) == "$archive" ]] || fail "Copy verification failed."
cat /proc/sys/kernel/random/boot_id >boot-id
echo "READY. Save work and restart into this Ubuntu installation."
echo "Tap Esc as Aurora appears. In GRUB highlight Ubuntu and press e."
echo "Check the initrd line ends in /initrd.img-$kernel"
echo "Append one space and /pr236 to that line only. Ctrl-X boots once."
echo "After sign-in run: cd \"$PWD\" && bash test.sh after"
