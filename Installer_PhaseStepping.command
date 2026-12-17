#!/bin/bash
# macOS installer for the Snapmaker U1 Phase Stepping mod (paxx12 firmware).
# Port of Installer_PhaseStepping.bat. Double-click this file in Finder,
# or run it from Terminal: ./Installer_PhaseStepping.command

cd "$(dirname "$0")" || exit 1

pause() { echo; read -r -p "Press Enter to close..." _; }

echo "===================================================================="
echo "  PHASE STEPPING INSTALL ON SNAPMAKER U1 (PAXX12 BASE) - macOS"
echo "===================================================================="
echo

for f in phase-stepping.zip install_ps.sh; do
  if [ ! -f "$f" ]; then
    echo "[ERROR] $f is missing from this folder!"
    pause
    exit 1
  fi
done

read -r -p "Enter your Snapmaker U1 IP address (e.g. 192.168.1.144): " IP_U1
IP_U1="$(echo "$IP_U1" | tr -d '[:space:]')"
if [ -z "$IP_U1" ]; then
  exit 1
fi

# One shared SSH connection, so you type the password only once.
CTL_DIR="$(mktemp -d /tmp/psXXXXXX)"
SSH_OPTS=(
  -o StrictHostKeyChecking=no
  -o UserKnownHostsFile=/dev/null
  -o LogLevel=ERROR
  -o ControlMaster=auto
  -o ControlPath="$CTL_DIR/cm"
  -o ControlPersist=120
)
cleanup() {
  ssh "${SSH_OPTS[@]}" -O exit "root@$IP_U1" >/dev/null 2>&1
  rm -rf "$CTL_DIR"
}
trap cleanup EXIT

echo
echo "Connecting. Type the root password (default: snapmaker)."
echo "Nothing shows on screen while you type. This is normal."
if ! ssh "${SSH_OPTS[@]}" "root@$IP_U1" true; then
  echo "[ERROR] SSH connection failed. Check the IP, the password and the paxx12 firmware."
  pause
  exit 1
fi

echo
echo "[1/2] Sending files to the printer..."
# -O = classic SCP protocol. The printer may not have an SFTP server,
# and the macOS scp uses SFTP by default.
if ! scp -O "${SSH_OPTS[@]}" phase-stepping.zip install_ps.sh "root@$IP_U1:/tmp/"; then
  echo "[ERROR] File copy failed."
  pause
  exit 1
fi

echo
echo "[2/2] Running the install and restarting Klipper..."
ssh "${SSH_OPTS[@]}" "root@$IP_U1" "sh /tmp/install_ps.sh"

echo
echo "===================================================================="
echo "  INSTALL DONE!"
echo "  Open Fluidd (http://$IP_U1) and run this in the console:"
echo "  STEPPER_RESONANCE_FACTORY_CALIBRATE"
echo "===================================================================="
pause
