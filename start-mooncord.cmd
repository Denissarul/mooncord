@echo off
rem Launch the Vesktop/Vencord client as "mooncord.exe" so Task Manager shows Mooncord.
setlocal
set ROOT=C:\Users\denis\Desktop\wbst
set EXE=%ROOT%\Vesktop\node_modules\electron\dist\mooncord.exe
set APP=%ROOT%\Vesktop
if not exist "%EXE%" (
    echo mooncord.exe not found, falling back to electron
    set EXE=%ROOT%\Vesktop\node_modules\electron\dist\electron.exe
)
start "" "%EXE%" "%APP%"
endlocal
