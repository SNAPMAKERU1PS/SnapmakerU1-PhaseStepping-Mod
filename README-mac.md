# Snapmaker U1 Phase Stepping Mod — macOS

Mac port of the v1.0.0 installer. `install_ps.sh` and `phase-stepping.zip`
are the original files, unchanged (they run on the printer).
`Installer_PhaseStepping.command` replaces `Installer_PhaseStepping.bat`.

## Install

1. Double-click `Installer_PhaseStepping.command`.
   - If macOS blocks it: right-click > Open > Open.
   - Or in Terminal: `cd` to this folder, then `./Installer_PhaseStepping.command`.
2. Type the printer IP.
3. Type the root password once (default `snapmaker`). Nothing shows while you type.
4. Wait for Klipper to restart.
5. Continue with steps 3–5 of the original README
   (`STEPPER_RESONANCE_FACTORY_CALIBRATE`, `PHASE_STEPPING_STATUS`, `SHAPER_CALIBRATE`).

## Changes from the Windows version

- `UserKnownHostsFile=NUL` → `/dev/null`.
- One shared SSH connection, so you type the password once, not twice.
- `scp -O` (classic SCP), because macOS scp uses SFTP by default and the printer may not have it.
- Messages in English.
