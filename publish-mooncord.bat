@echo off
setlocal EnableDelayedExpansion
REM ============================================================================
REM  publish-mooncord.bat  -  HOST / MAINTAINER ONLY
REM  Default: ships a TINY plugin-only update (Mooncord-plugins.zip + version.json).
REM           Clients auto-update in place (copy plugins + reload). No app restart.
REM  Set FULL=1 to ALSO ship the whole app (rare: when you change Vencord/Vesktop core).
REM  Set NOBUILD=1 to skip rebuilding (when the app is already built on disk).
REM ============================================================================

set "ROOT=C:\Users\denis\Desktop\wbst"
set "VENCORD=%ROOT%\Vencord"
set "VESKTOP=%ROOT%\Vesktop"
set "CUSTOM=%APPDATA%\Vesktop\Vencord\customPlugins"
set "STAGE=%ROOT%\MooncordBuild"
set "PSTAGE=%ROOT%\MooncordPluginsBuild"

REM >>> EDIT THESE TWO LINES <<<
set "OWNER=Denissarul"
set "REPO=mooncord"
REM >>> ------------------- <<<

if "%OWNER%"=="YOUR_GITHUB_USER" (
    echo ERROR: set OWNER and REPO at the top of this file.
    exit /b 1
)

echo [1/4] Bumping version...
powershell -NoProfile -File "%ROOT%\bump.ps1"
for /f "delims=" %%v in ('powershell -NoProfile -Command "(Get-Content '%ROOT%\version.json'|ConvertFrom-Json).version"') do set "VER=%%v"
set "TAG=v%VER%"
echo     -^> version %VER%  (full=%FULL%)

if defined FULL (
    echo [2/4] Building + packaging full app...
    if not defined NOBUILD (
        cd /d "%VENCORD%" && call pnpm build || exit /b 1
        node "%ROOT%\sync-vencord.mjs" || exit /b 1
        cd /d "%VESKTOP%" && call pnpm build || exit /b 1
    )
    if exist "%STAGE%" rd /s /q "%STAGE%"
    mkdir "%STAGE%\Mooncord"
    robocopy "%VESKTOP%" "%STAGE%\Mooncord" /E /NFL /NDL /NJH /NJS /XD .git /XF *.bat *.cmd >nul
    if exist "%CUSTOM%" robocopy "%CUSTOM%" "%STAGE%\Mooncord\MooncordCustomPlugins" /E /NFL /NDL /NJH /NJS >nul
    (
    echo @echo off
    echo set "APP=%%~dp0"
    echo set "CUST=%%APPDATA%%\Vesktop\Vencord\customPlugins"
    echo if not exist "%%CUST%%" mkdir "%%CUST%%"
    echo xcopy /E /Y "%%APP%%MooncordCustomPlugins\*" "%%CUST%%" ^>nul
    echo start "" "%%APP%%node_modules\electron\dist\mooncord.exe" "%%APP%%"
    ) > "%STAGE%\Mooncord\install.cmd"
    powershell -NoProfile -Command "Compress-Archive -Path '%STAGE%\Mooncord' -DestinationPath '%ROOT%\Mooncord-latest.zip' -Force"
) else (
    echo [2/4] Skipping full-app build (plugin-only update^).
)

echo [3/4] Packing plugin-only update (tiny^)...
if exist "%PSTAGE%" rd /s /q "%PSTAGE%"
mkdir "%PSTAGE%"
xcopy /E /Y /I "%CUSTOM%" "%PSTAGE%" >nul
powershell -NoProfile -Command "Compress-Archive -Path '%PSTAGE%\*' -DestinationPath '%ROOT%\Mooncord-plugins.zip' -Force"

echo [4/4] Publishing to GitHub release %TAG%...
gh release delete %TAG% --repo %OWNER%/%REPO% -y >nul 2>&1
if defined FULL (
    gh release create %TAG% "%ROOT%\Mooncord-plugins.zip" "%ROOT%\version.json" "%ROOT%\Mooncord-latest.zip" --repo %OWNER%/%REPO% --title "Mooncord %VER%" --latest >nul 2>&1 || gh release upload %TAG% "%ROOT%\Mooncord-plugins.zip" "%ROOT%\version.json" "%ROOT%\Mooncord-latest.zip" --repo %OWNER%/%REPO% --clobber
) else (
    gh release create %TAG% "%ROOT%\Mooncord-plugins.zip" "%ROOT%\version.json" --repo %OWNER%/%REPO% --title "Mooncord %VER%" --latest >nul 2>&1 || gh release upload %TAG% "%ROOT%\Mooncord-plugins.zip" "%ROOT%\version.json" --repo %OWNER%/%REPO% --clobber
)

echo.
echo =================== PUBLISHED ===================
echo version  : https://github.com/%OWNER%/%REPO%/releases/latest/download/version.json
echo plugins  : https://github.com/%OWNER%/%REPO%/releases/latest/download/Mooncord-plugins.zip
if defined FULL echo full app : https://github.com/%OWNER%/%REPO%/releases/latest/download/Mooncord-latest.zip
echo =================================================
echo.
echo Clients poll version.json and auto-update (plugin-only, no restart).
echo Set each client's UpdateNotifier "Version JSON URL" to the version link above.
endlocal
