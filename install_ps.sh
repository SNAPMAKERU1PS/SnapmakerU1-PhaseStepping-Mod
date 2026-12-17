#!/bin/sh
mkdir -p /oem/phase_stepping_mod /etc/hooks/klipper.d

# 1. Demonter d'eventuels anciens montages
umount -l /home/lava/klipper/klippy/extras 2>/dev/null || true
umount -l /home/lava/klipper/klippy/chelper 2>/dev/null || true
umount -l /home/lava/firmware_MCU 2>/dev/null || true
for f in stepper.py toolhead.py mcu.py clocksync.py; do
  umount -l /home/lava/klipper/klippy/$f 2>/dev/null || true
done

# 2. Extraire et fusionner les modules Python
unzip -o /tmp/phase-stepping.zip -d /oem/phase_stepping_mod
rm -rf /oem/phase_stepping_mod/extras_merged
mkdir -p /oem/phase_stepping_mod/extras_merged
cp -rf /home/lava/klipper/klippy/extras/* /oem/phase_stepping_mod/extras_merged/
cp -rf /oem/phase_stepping_mod/phase-stepping/root/home/lava/klipper/klippy/extras/* /oem/phase_stepping_mod/extras_merged/
chmod -R u+rwX,go+rX /oem/phase_stepping_mod
chown -R 1000:1000 /oem/phase_stepping_mod

# 3. Script de montage persistant et hook paxx12
cat << 'EOF' > /oem/phase_stepping_mod/apply.sh
#!/bin/sh
SRC="/oem/phase_stepping_mod/phase-stepping/root/home/lava"
mount --bind "$SRC/klipper/klippy/stepper.py" /home/lava/klipper/klippy/stepper.py 2>/dev/null || true
mount --bind "$SRC/klipper/klippy/toolhead.py" /home/lava/klipper/klippy/toolhead.py 2>/dev/null || true
mount --bind "$SRC/klipper/klippy/mcu.py" /home/lava/klipper/klippy/mcu.py 2>/dev/null || true
mount --bind "$SRC/klipper/klippy/clocksync.py" /home/lava/klipper/klippy/clocksync.py 2>/dev/null || true
mount --bind /oem/phase_stepping_mod/extras_merged /home/lava/klipper/klippy/extras 2>/dev/null || true
mount --bind "$SRC/klipper/klippy/chelper" /home/lava/klipper/klippy/chelper 2>/dev/null || true
mount --bind "$SRC/firmware_MCU" /home/lava/firmware_MCU 2>/dev/null || true
EOF
chmod +x /oem/phase_stepping_mod/apply.sh

rm -f /etc/init.d/S59phase-stepping
cat << 'EOF' > /etc/hooks/klipper.d/05-phase-stepping.sh
#!/bin/sh
/oem/phase_stepping_mod/apply.sh
EOF
chmod +x /etc/hooks/klipper.d/05-phase-stepping.sh

if [ -d /oem/.debug ]; then rm -rf /oem/.debug; fi
touch /oem/.debug

# 4. Mise a jour de printer.cfg (1.2A + HSTRT=7/HEND=8 + Phase Stepping debride + Mode Laboratoire)
CFG="/oem/printer_data/config/printer.cfg"
if [ -f "$CFG" ]; then
  python3 - << 'PYEOF'
import re
p = "/oem/printer_data/config/printer.cfg"
txt = open(p, encoding="utf-8").read()

# Registres TMC2240 (1.2A d'origine avec HSTRT=7, HEND=8)
if "SET_TMC_FIELDS" not in txt:
    t1 = "    SET_TMC_CURRENT STEPPER=stepper_y CURRENT={Y_RUN_CUR}"
    p1 = """    SET_TMC_CURRENT STEPPER=stepper_y CURRENT={Y_RUN_CUR}
    M400
    {% for stepper in ['stepper_x', 'stepper_y'] %}
        # HSTRT/HEND are for 1.2A; recalculate if run_current changes.
        SET_TMC_FIELDS STEPPER={stepper} TOFF=5 TBL=1 HSTRT=7 HEND=8 TPFD=2 SLOPE_CONTROL=2
    {% endfor %}"""
    t2 = """    {% set force_calibration = params.FORCE_CALIBRATION|default(0)|int %}
    SENSORLESS_HOME_Y"""
    p2 = """    {% set force_calibration = params.FORCE_CALIBRATION|default(0)|int %}
    {% for stepper in ['stepper_x', 'stepper_y'] %}
        SET_TMC_FIELDS STEPPER={stepper} TOFF=3 TBL=2 HSTRT=5 HEND=2 TPFD=4 SLOPE_CONTROL=0
    {% endfor %}
    SENSORLESS_HOME_Y"""
    if t1 in txt: txt = txt.replace(t1, p1, 1)
    if t2 in txt: txt = txt.replace(t2, p2, 1)

# Phase Stepping debride + Mode Laboratoire 4 harmoniques / 4 passes
txt = re.sub(r'\[phase_stepping[^\]]*\][^\[]*', '', txt)
txt = re.sub(r'\[gcode_macro STEPPER_RESONANCE_FACTORY_CALIBRATE\][^\[]*', '', txt)

txt = txt.rstrip() + """

[phase_stepping stepper_x]
max_amplitude_16: 31.75
min_gap: 1.0
monitor_interval: 0

[phase_stepping stepper_y]
max_amplitude_16: 31.75
min_gap: 1.0
monitor_interval: 0

[phase_stepping_calibrate]
accel_chip: sensor_accelerometer_identify e0_accelerometer
probe_points: 135, 135, 20
x_range: 2, 268
y_range: 2, 268
scan_min_speed: 5.0
scan_max_speed: 300.0
scan_min_frequency: 5.0
scan_max_frequency: 750.0
move_distance: 200.0
move_accel: 8000.0

[gcode_macro STEPPER_RESONANCE_FACTORY_CALIBRATE]
rename_existing: _STEPPER_RESONANCE_FACTORY_CALIBRATE_BASE
gcode:
    {% set harmonics = params.HARMONICS|default("1,2,3,4") %}
    {% set repeats = params.REPEATS|default(4)|int %}
    {% set speed_scope = params.SPEED_SCOPE|default("PER_DIRECTION") %}
    _STEPPER_RESONANCE_FACTORY_CALIBRATE_BASE HARMONICS={harmonics} REPEATS={repeats} SPEED_SCOPE={speed_scope}
"""
open(p, "w", encoding="utf-8").write(txt)
PYEOF
fi

rm -f /tmp/phase-stepping.zip /tmp/install_ps.sh
sync
/etc/init.d/S60klipper restart
