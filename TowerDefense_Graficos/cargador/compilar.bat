@echo off
rem Compila cargador.c (32 bits) y lo deja en Content\System\ddraw.dll. Hace falta Visual Studio Build Tools 2022 con C++.
cd /d "%~dp0"
call "C:\Program Files (x86)\Microsoft Visual Studio\2022\BuildTools\VC\Auxiliary\Build\vcvars32.bat" >nul
cl /nologo /O1 /W3 /GS- /Zl /LD cargador.c /Fe:ddraw.dll /link /DEF:cargador.def /ENTRY:DllMain /NODEFAULTLIB kernel32.lib user32.lib || exit /b 1
del cargador.obj ddraw.lib ddraw.exp
move /y ddraw.dll ..\Content\System\ddraw.dll >nul
