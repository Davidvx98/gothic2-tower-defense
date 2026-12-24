# Cierra solo los Gothic2.exe de las copias de esta carpeta
cd "$(dirname "$0")"; D="$(cygpath -w "$PWD")"
powershell -NoProfile -Command "Get-CimInstance Win32_Process -Filter \"Name='Gothic2.exe'\" | Where-Object { \$_.ExecutablePath -and \$_.ExecutablePath.StartsWith('$D') } | ForEach-Object { Stop-Process -Id \$_.ProcessId -Force }"
rm -f turno.lock
