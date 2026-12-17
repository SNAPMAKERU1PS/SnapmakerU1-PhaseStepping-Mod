@echo off
title Snapmaker U1 - Phase Stepping Mod v1.1.0
echo ====================================================================
echo   INSTALLATION PHASE STEPPING MOD v1.1.0 - SNAPMAKER U1 (PAXX12)
echo ====================================================================
echo.

if not exist "phase-stepping.zip" (
    echo [ERREUR] Le fichier phase-stepping.zip est introuvable dans ce dossier !
    pause
    exit /b
)
if not exist "install_ps.sh" (
    echo [ERREUR] Le fichier install_ps.sh est introuvable dans ce dossier !
    pause
    exit /b
)

set /p IP_U1="Entrez l'adresse IP de votre Snapmaker U1 (ex: 192.168.1.144) : "
if "%IP_U1%"=="" exit /b

echo.
echo [1/2] Nettoyage automatique de l'empreinte SSH (anti-blocage)...
ssh-keygen -R %IP_U1% >nul 2>&1

echo.
echo [2/2] Envoi et installation en une seule connexion SSH...
echo (Tapez le mot de passe root UNE SEULE FOIS : par defaut "snapmaker" - rien ne s'affiche, c'est normal)
tar -cf - phase-stepping.zip install_ps.sh | ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=NUL root@%IP_U1% "tar -xf - -C /tmp && sh /tmp/install_ps.sh"
if %errorlevel% neq 0 (
    echo.
    echo [ERREUR] Echec de l'installation. Verifiez l'adresse IP, le mot de passe et le firmware paxx12.
    pause
    exit /b
)

echo.
echo ====================================================================
echo   INSTALLATION v1.1.0 TERMINEE !
echo   Ouvrez Fluidd (http://%IP_U1%) et lancez dans la Console :
echo   STEPPER_RESONANCE_FACTORY_CALIBRATE
echo ====================================================================
pause
