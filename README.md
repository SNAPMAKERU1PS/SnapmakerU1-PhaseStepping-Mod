# Snapmaker U1 — PHASE STEPPING & Optimized TMC2240 Add-on (for paxx12 Extended Firmware up to 2.1.2)


*[Lire en français ci-dessous / Read in French below](#version-française)*

---

## English Version
> **🆕 Running Firmware V2.2.0+ (Official Stock or `paxx12` V2.2.0+)?** Use the dedicated unlocked calibration mod instead: **[SnapmakerU1-Unlocked-PhaseStepping-Calibration](https://github.com/SNAPMAKERU1PS/SnapmakerU1-Unlocked-PhaseStepping-Calibration)**.
>
>
> **📢 Note regarding Snapmaker Official Firmware V2.2.0+:** Snapmaker has just released official firmware V2.2.0 which introduces native Phase Stepping and TMC2240 optimizations on stock firmware. **This add-on is specifically designed for users running `paxx12` Extended Firmware (`up to 2.1.2`)** who want to enjoy the exact same PHASE STEPPING and silent TMC2240 profile right now without losing `paxx12`'s extended features (WebRTC camera, custom hooks, extended Moonraker/Klipper tweaks)!
>
> 🧩 **3-Minute Live Audio & VFA Test Model (`OFF` → `ON`):** [Download on MakerWorld](https://makerworld.com/fr/models/3825135-snapmaker-u1-mod-phase-stepping-audio-test#profileId-4415257)
>
> **🆕 What's New in v1.1.0:**
> * **1-Password Windows Install & SSH Auto-Fix:** Streamed `tar | ssh` transfer (you only enter your `root` password **once**) with automatic `ssh-keygen -R` host-key cleanup to prevent SSH connection blocks.
> * **Unlocked Phase Stepping Laboratory Calibration:** Expands calibration range to `300 mm/s` / `750 Hz`, doubles travel distance (`200 mm`), unlocks 100% correction amplitude (`31.75`), and enables 4-harmonic / 4-pass (`PER_DIRECTION`) calibration automatically.
> * **Optional Fluidd Diagnostic Button (`Installer_Bouton_Resultat_PhaseStepping_2.1.2.bat`):** Standalone 1-click Windows add-on that adds the **`RESULTAT_PHASE_STEPPING`** button in Fluidd to verify active X/Y calibration tables and measurements *(requires the main mod above to be installed first)*.

### Overview
This add-on **dramatically reduces X/Y axis movement and stepper motor noise** on a **Snapmaker U1** running **paxx12 Extended Firmware (`up to 2.1.2`)**, by adding **PHASE STEPPING** resonance compensation along with **an optimized, silent dynamic TMC2240 driver profile (`SET_TMC_FIELDS`)** specifically calibrated for the U1 X and Y motors.

### Key Benefits
* **Dramatic Motor Noise Reduction (PHASE STEPPING):** Cancels H2/H4 stepper motor harmonic vibrations using the toolhead accelerometer (`STEPPER_RESONANCE_FACTORY_CALIBRATE`), eliminating the harsh motor whine and buzz during printing (with a slight improvement in Vertical Fine Artifacts / VFA as an added bonus).
* **Optimized Dynamic TMC2240 Profile:** Pairs **PHASE STEPPING** with a custom automatic TMC2240 register switch — keeping high-sensitivity settings during homing (`G28`) so sensorless endstop detection remains reliable (`TOFF=3 TBL=2 HSTRT=5 HEND=2 TPFD=4 SLOPE_CONTROL=0`), then automatically switching to a smooth, silent chopper profile for printing (`TOFF=5 TBL=1 HSTRT=7 HEND=8 TPFD=2`).
* **Driver Slope Control (`SLOPE_CONTROL=2`):** Moderates the switching slew rate of the TMC2240's internal MOSFETs during printing, reducing electromagnetic interference (EMI), smoothing micro-vibrations, and potentially lowering X and Y stepper driver operating temperatures.
* **1-Click Windows Installation:** Installs via SSH/SCP without reflashing a full `.bin` image or wiping your existing printer settings, Wi-Fi, camera, or toolhead offsets.
* **Cold-Boot Persistent & Idempotent:** Uses `paxx12`'s native `/etc/hooks/klipper.d/` hook system so **PHASE STEPPING** mounts automatically before Klipper starts on every power-on.

### Prerequisites
1. A **Snapmaker U1** running **paxx12 Extended Firmware** with SSH enabled.
2. Your printer's **IP address** and **root password** (default password is **`"snapmaker"`** if you haven't changed it).

### Quick Installation (5 Steps)

* **macOS / Linux Users:** Download **`SnapmakerU1-PhaseStepping-Mod-mac.zip`** from the **[Releases](../../releases)** page, extract it, and double-click **`Installer_PhaseStepping.command`** (or run `./Installer_PhaseStepping.command` in Terminal). You will only need to type your `root` password (`"snapmaker"`) **once**. *(See `README-mac.md` for details).*

**1.** Download the latest release ZIP archive from the **[Releases](../../releases)** page and extract the 3 files into a folder on your Windows PC:
* `Installer_PhaseStepping.bat`
* `install_ps.sh`
* `phase-stepping.zip`

&nbsp;

**2.** Double-click **`Installer_PhaseStepping.bat`** and enter your printer's IP address. It will then ask for your `root` password **once** (reminder: default is **`"snapmaker"`** if unchanged) — **it is completely normal that nothing appears on screen while you type your password**, just type it and press **Enter** each time, then wait for Klipper to restart.

&nbsp;

**3.** Open **Fluidd** (`http://<PRINTER_IP>`), make sure the build plate is clear, go to the **Console** tab, and enter the following command:

> **`STEPPER_RESONANCE_FACTORY_CALIBRATE`**

Press **Enter** to confirm and wait for the calibration to complete (~3 minutes).

&nbsp;

**4.** Once calibration is finished, verify that **PHASE STEPPING** is active by entering the following command:

> **`PHASE_STEPPING_STATUS`**

You should see **`enabled=1`**, **`table_loaded=1`**, **`table_verified=1`**, and **`state=active`** for both `stepper_x` and `stepper_y` *(note: after a cold boot before homing, it displays `state=pending_home` and automatically switches to `state=active` as soon as you home or start a print)*.

&nbsp;

**5.** Run Input Shaper calibration in the Console to update resonance filters with the new driver settings:

> **`SHAPER_CALIBRATE`**

*Note: Do not worry if Klipper reports lower suggested accelerations (e.g. around `3500–4500 mm/s²` with `MZV`) — this is normal with the silent TMC2240 settings and **you do not need to change anything in your slicer**.*

### Optional Bonus: Add the `RESULTAT_PHASE_STEPPING` Button in Fluidd (Windows & macOS)
> **⚠️ Prerequisite:** This button works **only** if you have already installed the main Phase Stepping mod above and completed a calibration (`paxx12 <= 2.1.2` does not include Phase Stepping natively).

1. Download the add-on for your system from the **[Releases](../../releases)** page:
   - **Windows:** **`Installer_Bouton_Resultat_PhaseStepping_2.1.2.bat`**
   - **macOS:** **`Installer_Bouton_Resultat_PhaseStepping_2.1.2_Mac.zip`** *(extract it and double-click **`Installer_Bouton_Resultat_PhaseStepping_2.1.2.command`**)*
2. Enter your printer's IP address and `root` password (`"snapmaker"`).
3. Refresh **Fluidd (`F5` / `Cmd+R`)** and click the **`RESULTAT_PHASE_STEPPING`** button to check your active X and Y calibration tables and measurements in 1 click.

### Credits & Disclaimer
* **Extended Firmware Base:** Huge thanks to **[paxx12](https://github.com)** for the Snapmaker U1 Extended Firmware.
* **macOS & Linux Port:** Huge thanks to **[iamutkarshtiwari](https://github.com)** for contributing the macOS/Linux installer (`Installer_PhaseStepping.command`).
* **PHASE STEPPING & MCU Modules:** Native Snapmaker U1 Klipper phase-stepping implementation adapted for the extended firmware environment.

* **Disclaimer:**
  * Use this add-on at your own risk.
  * This software is provided "as is", without warranty of any kind.
  * The author cannot be held responsible for any hardware, software, or warranty-related damage resulting from its installation or use.
  * Always supervise your printer during initial calibration moves.

---

## Version Française

> **🆕 Vous êtes déjà sur le firmware V2.2.0+ (Officiel ou `paxx12` V2.2.0+) ?** Utilisez plutôt le mod dédié au débridage de la calibration : **[SnapmakerU1-Unlocked-PhaseStepping-Calibration](https://github.com/SNAPMAKERU1PS/SnapmakerU1-Unlocked-PhaseStepping-Calibration)**.
>
>
> **📢 Note concernant le firmware officiel Snapmaker V2.2.0+ :** Snapmaker vient de publier le firmware officiel V2.2.0 qui intègre nativement le Phase Stepping et les optimisations TMC2240 sur le firmware d'origine. **Cet add-on est spécifiquement conçu pour les utilisateurs du firmware étendu `paxx12` (`jusqu'à la 2.1.2`)** qui souhaitent profiter dès maintenant du même PHASE STEPPING et du profil silencieux TMC2240 sans perdre les fonctions avancées de `paxx12` (caméra WebRTC, hooks personnalisés, réglages Moonraker/Klipper étendus) !
>
> 🧩 **Pièce de test Audio & VFA en direct de 3 minutes (`OFF` → `ON`) :** [Télécharger sur MakerWorld](https://makerworld.com/fr/models/3825135-snapmaker-u1-mod-phase-stepping-audio-test#profileId-4415257)
>
> **🆕 Nouveautés de la version v1.1.0 :**
> * **Installation Windows en 1 seul mot de passe & anti-blocage SSH :** Envoi direct en flux `tar | ssh` (vous ne tapez le mot de passe `root` qu'**une seule fois**) avec nettoyage automatique de la clé SSH (`ssh-keygen -R`) pour éviter tout blocage de connexion.
> * **Calibration Phase Stepping « Mode Laboratoire » débridée :** Étend la mesure jusqu'à `300 mm/s` et `750 Hz`, double la course (`200 mm`), libère 100 % de l'amplitude de correction (`31.75`) et active automatiquement la calibration sur 4 harmoniques / 4 passes (`PER_DIRECTION`).
> * **Bouton de diagnostic optionnel dans Fluidd (`Installer_Bouton_Resultat_PhaseStepping_2.1.2.bat`) :** Add-on Windows autonome en 1 clic qui ajoute le bouton **`RESULTAT_PHASE_STEPPING`** dans Fluidd pour vérifier l'activation et les mesures sur X et Y *(nécessite d'avoir installé le mod principal ci-dessus au préalable)*.

### Présentation
Cet add-on permet de **réduire fortement le bruit des moteurs et des déplacements des axes X et Y** sur une **Snapmaker U1** équipée du **firmware étendu paxx12 (`jusqu'à 2.1.2`)**, grâce à l'ajout de la compensation **PHASE STEPPING** accompagnée d'**un profil dynamique optimisé et silencieux des pilotes moteurs TMC2240 (`SET_TMC_FIELDS`)** spécifiquement calibré pour les moteurs X et Y de la U1.

### Avantages principaux
* **Réduction spectaculaire du bruit moteur (PHASE STEPPING) :** Neutralise les vibrations harmoniques H2/H4 des moteurs X et Y à l'aide de l'accéléromètre de la tête d'impression (`STEPPER_RESONANCE_FACTORY_CALIBRATE`), supprimant le bourdonnement et le sifflement des moteurs en déplacement (avec en prime une légère amélioration des micro-stries de surface / **VFA**).
* **Profil dynamique optimisé TMC2240 :** Complète le **PHASE STEPPING** par un réglage automatique personnalisé des pilotes moteurs — conserve un mode haute sensibilité pendant le homing (`G28`) pour garantir une détection fiable des butées sans capteur (`TOFF=3 TBL=2 HSTRT=5 HEND=2 TPFD=4 SLOPE_CONTROL=0`), puis bascule automatiquement vers un profil de courant adouci et silencieux pour toute la durée de l'impression (`TOFF=5 TBL=1 HSTRT=7 HEND=8 TPFD=2`).
* **Contrôle de pente des pilotes (`SLOPE_CONTROL=2`) :** Adoucit la vitesse de commutation des transistors MOSFET internes des puces TMC2240 pendant l'impression, ce qui limite les parasites électromagnétiques (EMI), réduit les micro-vibrations et permet potentiellement d'abaisser la température de fonctionnement des drivers X et Y.
* **Installation en 1 clic sous Windows :** Déploiement automatique par SSH/SCP sans reflasher de firmware `.bin` complet ni perdre vos réglages réseau, caméra ou décalages de buses.
* **100 % persistant au redémarrage à froid :** Utilise le système natif de hooks `paxx12` (`/etc/hooks/klipper.d/`) pour monter automatiquement les modules avant le démarrage de Klipper à chaque allumage.

### Prérequis
1. Une **Snapmaker U1** équipée du **firmware étendu paxx12** avec l'accès **SSH** activé.
2. L'**adresse IP** de l'imprimante et le **mot de passe `root`** (par défaut **`"snapmaker"`** si vous ne l'avez pas modifié).

### Installation rapide (en 5 étapes)

* **Utilisateurs macOS / Linux :** Téléchargez **`SnapmakerU1-PhaseStepping-Mod-mac.zip`** depuis la page **[Releases](../../releases)**, décompressez-le et double-cliquez sur **`Installer_PhaseStepping.command`** (ou lancez `./Installer_PhaseStepping.command` dans le Terminal). Vous n'aurez à taper votre mot de passe `root` (`"snapmaker"`) qu'**une seule fois**. *(Voir `README-mac.md` pour plus de détails).*

**1.** Téléchargez l'archive ZIP complète depuis la page **[Releases](../../releases)** et extrayez les 3 fichiers dans un dossier sur votre PC Windows :
* `Installer_PhaseStepping.bat`
* `install_ps.sh`
* `phase-stepping.zip`

&nbsp;

**2.** Double-cliquez sur **`Installer_PhaseStepping.bat`** et indiquez l'adresse IP de votre imprimante. Le script vous demandera ensuite votre mot de passe `root` **une seule fois** (pour rappel, **`"snapmaker"`** par défaut si vous ne l'avez pas modifié) — **il est tout à fait normal que rien ne s'affiche à l'écran lorsque vous tapez votre mot de passe**, tapez-le simplement et validez avec **Entrée** à chaque fois, puis attendez le redémarrage automatique de Klipper.

&nbsp;

**3.** Ouvrez **Fluidd** (`http://<IP_IMPRIMANTE>`), assurez-vous que le plateau est dégagé, allez dans l'onglet **Console** et entrez la commande suivante :

> **`STEPPER_RESONANCE_FACTORY_CALIBRATE`**

Appuyez sur **Entrée** pour valider et attendez que la calibration soit terminée (~3 minutes).

&nbsp;

**4.** Une fois la calibration terminée, vérifiez que le **PHASE STEPPING** est bien actif en entrant la commande suivante :

> **`PHASE_STEPPING_STATUS`**

Vous devez voir apparaître **`enabled=1`**, **`table_loaded=1`**, **`table_verified=1`** et **`state=active`** pour les deux axes `stepper_x` et `stepper_y` *(remarque : après un redémarrage à froid et avant le premier homing, il affiche `state=pending_home` et bascule automatiquement sur `state=active` dès le premier déplacement ou lancement d'impression)*.

&nbsp;

**5.** Lancez ensuite la calibration de l'Input Shaper dans la Console pour mettre à jour les filtres de résonance :

> **`SHAPER_CALIBRATE`**

*Remarque : ne vous inquiétez pas si Klipper affiche des accélérations recommandées moins élevées qu'avant (autour de `3500–4500 mm/s²` en `MZV`) — c'est tout à fait normal avec les réglages silencieux TMC2240 et **vous n'avez rien besoin de modifier dans votre trancheur (slicer)**.*

### Bonus (Optionnel) : Ajouter le bouton `RESULTAT_PHASE_STEPPING` dans Fluidd (Windows & macOS)
> **⚠️ Prérequis obligatoire :** Ce bouton fonctionne **uniquement** si vous avez déjà installé le mod principal Phase Stepping ci-dessus et effectué une première calibration (le firmware `paxx12 <= 2.1.2` n'intègre pas le Phase Stepping d'origine).

1. Téléchargez l'add-on correspondant à votre système depuis la page **[Releases](../../releases)** :
   - **Windows :** **`Installer_Bouton_Resultat_PhaseStepping_2.1.2.bat`**
   - **macOS :** **`Installer_Bouton_Resultat_PhaseStepping_2.1.2_Mac.zip`** *(décompressez-le puis double-cliquez sur **`Installer_Bouton_Resultat_PhaseStepping_2.1.2.command`**)*
2. Saisissez l'adresse IP de votre imprimante et votre mot de passe `root` (`"snapmaker"`).
3. Actualisez **Fluidd (`F5` / `Cmd+R`)** et cliquez sur le bouton **`RESULTAT_PHASE_STEPPING`** pour vérifier en 1 clic vos tables et mesures de calibration sur X et Y.

### Crédits & Avertissement
* **Firmware étendu :** Un grand merci à **[paxx12](https://github.com)** pour le firmware étendu Snapmaker U1.
* **Portage macOS & Linux :** Un grand merci à **[iamutkarshtiwari](https://github.com)** pour sa contribution de l'installateur macOS/Linux (`Installer_PhaseStepping.command`).
* **Modules PHASE STEPPING :** Implémentation native du Phase Stepping Klipper pour Snapmaker U1 adaptée à l'environnement du firmware étendu.

* **Avertissement :**
  * Utilisez cet add-on à vos propres risques.
  * Ce logiciel est fourni « en l'état », sans aucune garantie.
  * L'auteur ne pourra en aucun cas être tenu responsable des éventuels dommages matériels, logiciels ou liés à la garantie résultant de son installation ou de son utilisation.
  * Surveillez toujours votre imprimante lors des mouvements de calibration.
