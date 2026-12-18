@echo off
chcp 65001 >nul
title Snapmaker U1 (paxx12 <= 2.1.2) - Bouton RESULTAT_PHASE_STEPPING

echo ============================================================================
echo   SNAPMAKER U1 (paxx12 ^<= 2.1.2) - BOUTON "RESULTAT_PHASE_STEPPING"
echo ============================================================================
echo.
set /p PRINTER_IP="Entrez l'adresse IP de votre Snapmaker U1 (ex: 192.168.1.144) : "

if "%PRINTER_IP%"=="" (
    echo [ERREUR] Adresse IP vide. Annulation.
    pause
    exit /b 1
)

set "TMP_SH=%TEMP%\install_bouton_ps_212.sh"

(
echo #!/bin/sh
echo set -e
echo CFG="/home/lava/printer_data/config/printer.cfg"
echo MACROS="/home/lava/printer_data/config/macros_u1.cfg"
echo MOD_DIR="/oem/phase_stepping_mod"
echo mkdir -p "$MOD_DIR/extras_merged"
echo touch /oem/.debug
echo if [ -z "$(ls -A "$MOD_DIR/extras_merged" 2>/dev/null)" ]; then
echo     cp -a /home/lava/klipper/klippy/extras/* "$MOD_DIR/extras_merged/"
echo fi
echo cat ^<^< 'EOF' ^> "$MOD_DIR/gcode_shell_command.py"
echo import subprocess
echo class ShellCommand:
echo     def __init__(self, config^):
echo         self.name = config.get_name(^).split(^)[-1]
echo         self.printer = config.get_printer(^)
echo         self.gcode = self.printer.lookup_object('gcode'^)
echo         self.command = config.get('command'^).split(^)
echo         self.timeout = config.getfloat('timeout', 5., above=0.^)
echo         self.verbose = config.getboolean('verbose', True^)
echo         self.gcode.register_mux_command("RUN_SHELL_COMMAND", "CMD", self.name, self.cmd_RUN_SHELL_COMMAND^)
echo     def cmd_RUN_SHELL_COMMAND(self, gcmd^):
echo         out, _ = subprocess.Popen(self.command, stdout=subprocess.PIPE, stderr=subprocess.STDOUT^).communicate(timeout=self.timeout^)
echo         if self.verbose and out: gcmd.respond_info(out.decode('utf-8', errors='replace'^).strip(^)^)
echo def load_config_prefix(config^):
echo     return ShellCommand(config^)
echo EOF
echo cp -f "$MOD_DIR/gcode_shell_command.py" "$MOD_DIR/extras_merged/gcode_shell_command.py"
echo cat ^<^< 'EOF' ^> "$MOD_DIR/parse_ps_results.py"
echo #!/usr/bin/env python3
echo import re, glob, os
echo cfg = "/home/lava/printer_data/config/printer.cfg"
echo found = False
echo if os.path.exists(cfg^):
echo     txt = open(cfg, errors='ignore'^).read(^)
echo     for st, label in [("stepper_x", "Moteur X"), ("stepper_y", "Moteur Y")]:
echo         if f"[phase_stepping {st}]" in txt:
echo             found = True
echo             print(f"{label} : Calibre et actif dans printer.cfg (tables enregistrees)"^)
echo for lf in sorted(glob.glob('/userdata/logs/klippy.log*'^), key=os.path.getmtime, reverse=True^):
echo     lines = [l.strip(^) for l in open(lf, errors='ignore'^) if 'phase_stepping' in l.lower(^) and ('mag' in l.lower(^) or 'reduc' in l.lower(^) or 'error' in l.lower(^) or 'fitted' in l.lower(^)^)]
echo     if lines:
echo         for l in lines[-4:]:
echo             print(re.sub(r'^.*?:\d+:\d+:\d+\.\d+:', '', l^)^)
echo         break
echo if not found:
echo     print("Aucune calibration enregistree. Lancez CALIBRATE_PHASE_STEPPING_ALL dans Fluidd."^)
echo EOF
echo chmod +x "$MOD_DIR/parse_ps_results.py"
echo touch "$MACROS"
echo grep -q "\[include macros_u1.cfg\]" "$CFG" ^|^| sed -i '1i [include macros_u1.cfg]' "$CFG"
echo if ! grep -q "RESULTAT_PHASE_STEPPING" "$MACROS"; then
echo cat ^<^< 'EOF' ^>^> "$MACROS"
echo.
echo [gcode_shell_command parse_ps_results]
echo command: python3 /oem/phase_stepping_mod/parse_ps_results.py
echo timeout: 10.0
echo verbose: True
echo.
echo [gcode_macro RESULTAT_PHASE_STEPPING]
echo description: Affiche l'etat et les mesures Phase Stepping (2.1.2)
echo gcode:
echo     RUN_SHELL_COMMAND CMD=parse_ps_results
echo EOF
echo fi
echo sync
echo /etc/init.d/S60klipper restart
) > "%TMP_SH%"

ssh -o StrictHostKeyChecking=no root@%PRINTER_IP% "tr -d '\r' > /tmp/install_ps_212.sh && sh /tmp/install_ps_212.sh && rm -f /tmp/install_ps_212.sh" < "%TMP_SH%"
del "%TMP_SH%" 2>nul

echo.
echo Termine ! Actualisez Fluidd (F5) et cliquez sur RESULTAT_PHASE_STEPPING.
pause
