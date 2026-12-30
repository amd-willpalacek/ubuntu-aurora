# Aurora Ubuntu · one-boot wordmark test

[PR 236](https://github.com/aurora-silicon/ubuntu-aurora/pull/236) at `9457364312b80c2eec675a320d99a9aa2d93e740`. Intended for a 16-inch MacBook Pro M5 Pro (J716s) with Aurora Ubuntu 26.04, stock theme v2, a separate ext4 /boot and editable GRUB. Check the PR still has that head before reporting. A new head needs a new kit.

## Start in Ubuntu

1. Observe the current bottom Ubuntu wordmark on the way in. Keep the built-in panel active. Note the spinner, centre Aurora symbol and unlock prompt if present. Confirm you can reach macOS independently from Apple Startup Options and have a recovery path before testing. Finish pending updates and restarts first.
2. Extract this folder in your Ubuntu home directory and open Terminal there. Review `test.sh`. Run `sha256sum -c SHA256SUMS && bash test.sh` as your normal user. It checks the running image and boot menu locally, then asks before staging a single 18 KiB file. Type **stage** only if ready. Wait for **READY**. Stop on any mismatch. No automatic restart, firmware change, package install, initramfs rebuild or network request by the script.
3. Save work. Photograph these instructions before restarting. After the Apple logo, tap **Esc** as Aurora appears to catch GRUB. If you miss it, a normal boot is fine. Retry without staging again. If you reach a GRUB command line, Esc returns to the menu. If editing is restricted, stop and use the normal entry.
4. Highlight the normal Ubuntu entry and press **e**. Find the line starting with **initrd** for the exact kernel printed by the script. At its end add **one space** followed by **/pr236**. Leave the original filename and the linux line alone. For example, `initrd /initrd.img-YOUR-KERNEL /pr236`. Do not type the example kernel name. Press **Ctrl+X** to start once. Esc cancels edits. If the menu or paths differ, cancel.
5. Check the lower wordmark for crisp edges at the same size and position. Check centre logo continuity, spinner, any disk unlock and login. Record only the splash if you want evidence. Keep credentials, recovery keys and identifiers out of recordings.
6. Return to the same folder and run `bash test.sh after`. The summary is saved in `result.txt`. The retained script in /run can confirm the PR content if still present. It may be absent or regenerated after switching to the installed root. Record uncertainty and do not treat a normal boot as a successful test. Inspect `sudo journalctl -k -b -p err` and `systemctl --failed` locally. Counts alone cannot establish which errors are new.
7. Run `bash test.sh clean` to remove only the matching extra file. The next normal boot already uses the original image, even before cleanup. If the test boot fails, select the ordinary unedited Ubuntu entry on the next start. Do not interrupt disk activity or encryption. For macOS, shut down and hold power for Startup Options. Leave boot security and disk layout alone.

## Hardware row to review

Fill in only observations you made. Post on the PR only after reviewing. The tool never posts. This tests the changed early splash files only. It cannot validate package installation, initramfs generation or the installed-root stage.

> M5 Pro J716s at 9457364312b80c2eec675a320d99a9aa2d93e740, Ubuntu 26.04, kernel [version], [display and mode]. Default kernel arguments [or list deviations without IDs]. Stock v2 boot compared with one-time GRUB initrd overlay from v3. Retained PR script [match / other]. Ubuntu wordmark [result], Aurora position [result], spinner [result], unlock [result or N/A], login [result]. Failed units [before → after], new kernel errors [count after review], SELinux denials [count or N/A]. External display [result or untested].

## Provenance and limits

`pr236` is a Linux newc archive. Inspect it with `cpio -itv < pr236`. Its only entries are the two runtime files changed in the theme directory, extracted from the v3 package built with Ubuntu 26.04 arm64 from the PR commit. The loader uses the [GRUB initrd file list](https://www.gnu.org/software/grub/manual/grub/html_node/initrd.html) and the [Linux initramfs archive format](https://docs.kernel.org/driver-api/early-userspace/buffer-format.html). It depends on an existing Aurora v2 initramfs with the spinner watermark. A stock and combined ARM64 QEMU boot verified both hashes and the Aurora helper on a synthetic root. Physical GRUB, Mac display and unlock are unverified. A maintainer may still require a full package boot and another Mac generation.

- aurora.script, [source](https://github.com/aurora-silicon/ubuntu-aurora/blob/9457364312b80c2eec675a320d99a9aa2d93e740/packages/plymouth-theme-aurora/aurora.script), MIT, see LICENSE. SHA256 ce4affe1c6bdfc108f5b41a9f7d018a44ba9ed556b711e13d24398d4cdc924f4
- watermark-2x.png, 374 × 144 from Ubuntu base-files ubuntu-logo-text-dark.svg via rsvg-convert --zoom 2. Ubuntu is a trademark of Canonical Ltd. SHA256 f0dca12ce84f8e2d58a9f0862984649decafa8b869c74b3255e5bf78d4230233
