# Cambia la ficha del mod en el Workshop (el programa de Steam no sabe hacerlo). Con Steam abierto:
#   C:\Windows\SysWOW64\WindowsPowerShell\v1.0\powershell.exe -ExecutionPolicy Bypass -File ficha.ps1 <numero> [lo que se quiera cambiar]
#   -Ver 0            0 publico, 1 amigos, 2 oculto
#   -Textos workshop  las descripciones: workshop_en.txt y workshop_es.txt. Si hay un workshop_fin.txt van las dos juntas, primero en ingles,
#                     para todo el mundo; si no, la segunda solo la ve quien tenga Steam en espanol
#   -Galeria galeria  las imagenes de esa carpeta, en 16:9, en lugar de las que haya (la portada cuadrada la pone el uploader)
#   -Requisito 123    ese otro mod pasa a hacer falta para jugar a este
# Sin nada, solo ensena lo que hay. Es la via oficial, la API de Steamworks, con la steam_api.dll de 32 bits que trae el juego.
param([uint64]$Numero, [int]$Ver = -1, [string]$Textos, [string]$Galeria, [uint64]$Requisito, [string]$Juego = 'D:\SteamLibrary\steamapps\common\Gothic II')
$ErrorActionPreference = 'Stop'
Set-Location "$Juego\launcher"; [Environment]::CurrentDirectory = "$Juego\launcher"
Add-Type @'
using System; using System.Runtime.InteropServices; using System.Text; using System.Threading;
public static class Taller {
  const string D = "steam_api.dll"; const CallingConvention C = CallingConvention.Cdecl;
  [DllImport(D, CallingConvention=C)] [return: MarshalAs(UnmanagedType.I1)] static extern bool SteamAPI_Init();
  [DllImport(D, CallingConvention=C)] static extern void SteamAPI_Shutdown();
  [DllImport(D, CallingConvention=C)] static extern void SteamAPI_RunCallbacks();
  [DllImport(D, CallingConvention=C)] static extern IntPtr SteamAPI_SteamUGC_v016();
  [DllImport(D, CallingConvention=C)] static extern IntPtr SteamAPI_SteamUtils_v010();
  [DllImport(D, CallingConvention=C)] static extern uint SteamAPI_ISteamUtils_GetAppID(IntPtr u);
  [DllImport(D, CallingConvention=C)] [return: MarshalAs(UnmanagedType.I1)] static extern bool SteamAPI_ISteamUtils_IsAPICallCompleted(IntPtr u, ulong h, [MarshalAs(UnmanagedType.I1)] out bool fallo);
  [DllImport(D, CallingConvention=C)] [return: MarshalAs(UnmanagedType.I1)] static extern bool SteamAPI_ISteamUtils_GetAPICallResult(IntPtr u, ulong h, byte[] b, int n, int tipo, [MarshalAs(UnmanagedType.I1)] out bool fallo);
  [DllImport(D, CallingConvention=C)] static extern ulong SteamAPI_ISteamUGC_StartItemUpdate(IntPtr g, uint app, ulong id);
  [DllImport(D, CallingConvention=C)] [return: MarshalAs(UnmanagedType.I1)] static extern bool SteamAPI_ISteamUGC_SetItemVisibility(IntPtr g, ulong h, int ver);
  [DllImport(D, CallingConvention=C)] [return: MarshalAs(UnmanagedType.I1)] static extern bool SteamAPI_ISteamUGC_SetItemUpdateLanguage(IntPtr g, ulong h, byte[] idioma);
  [DllImport(D, CallingConvention=C)] [return: MarshalAs(UnmanagedType.I1)] static extern bool SteamAPI_ISteamUGC_SetItemTitle(IntPtr g, ulong h, byte[] t);
  [DllImport(D, CallingConvention=C)] [return: MarshalAs(UnmanagedType.I1)] static extern bool SteamAPI_ISteamUGC_SetItemDescription(IntPtr g, ulong h, byte[] t);
  [DllImport(D, CallingConvention=C)] [return: MarshalAs(UnmanagedType.I1)] static extern bool SteamAPI_ISteamUGC_SetLanguage(IntPtr g, ulong q, byte[] idioma);
  [DllImport(D, CallingConvention=C)] [return: MarshalAs(UnmanagedType.I1)] static extern bool SteamAPI_ISteamUGC_AddItemPreviewFile(IntPtr g, ulong h, byte[] archivo, int tipo);
  [DllImport(D, CallingConvention=C)] [return: MarshalAs(UnmanagedType.I1)] static extern bool SteamAPI_ISteamUGC_RemoveItemPreview(IntPtr g, ulong h, uint cual);
  [DllImport(D, CallingConvention=C)] [return: MarshalAs(UnmanagedType.I1)] static extern bool SteamAPI_ISteamUGC_SetReturnAdditionalPreviews(IntPtr g, ulong q, [MarshalAs(UnmanagedType.I1)] bool si);
  [DllImport(D, CallingConvention=C)] [return: MarshalAs(UnmanagedType.I1)] static extern bool SteamAPI_ISteamUGC_SetReturnChildren(IntPtr g, ulong q, [MarshalAs(UnmanagedType.I1)] bool si);
  [DllImport(D, CallingConvention=C)] static extern uint SteamAPI_ISteamUGC_GetQueryUGCNumAdditionalPreviews(IntPtr g, ulong q, uint i);
  [DllImport(D, CallingConvention=C)] [return: MarshalAs(UnmanagedType.I1)] static extern bool SteamAPI_ISteamUGC_GetQueryUGCChildren(IntPtr g, ulong q, uint i, ulong[] hijos, uint n);
  [DllImport(D, CallingConvention=C)] static extern ulong SteamAPI_ISteamUGC_AddDependency(IntPtr g, ulong padre, ulong hijo);
  [DllImport(D, CallingConvention=C)] static extern ulong SteamAPI_ISteamUGC_SubmitItemUpdate(IntPtr g, ulong h, byte[] nota);
  [DllImport(D, CallingConvention=C)] static extern ulong SteamAPI_ISteamUGC_CreateQueryUGCDetailsRequest(IntPtr g, ulong[] ids, uint n);
  [DllImport(D, CallingConvention=C)] [return: MarshalAs(UnmanagedType.I1)] static extern bool SteamAPI_ISteamUGC_SetReturnLongDescription(IntPtr g, ulong h, [MarshalAs(UnmanagedType.I1)] bool si);
  [DllImport(D, CallingConvention=C)] static extern ulong SteamAPI_ISteamUGC_SendQueryUGCRequest(IntPtr g, ulong h);
  [DllImport(D, CallingConvention=C)] [return: MarshalAs(UnmanagedType.I1)] static extern bool SteamAPI_ISteamUGC_GetQueryUGCResult(IntPtr g, ulong h, uint i, byte[] detalles);
  static byte[] U(string s) { return Encoding.UTF8.GetBytes(s + "\0"); }
  static string S(byte[] b, int i) { int n = 0; while (b[i + n] != 0) n++; return Encoding.UTF8.GetString(b, i, n); }
  static byte[] Espera(ulong h, int n, int tipo) {
    IntPtr u = SteamAPI_SteamUtils_v010(); bool f = false;
    for (int i = 0; i < 600; i++) { SteamAPI_RunCallbacks(); if (SteamAPI_ISteamUtils_IsAPICallCompleted(u, h, out f)) break; Thread.Sleep(100); }
    byte[] b = new byte[n]; if (!SteamAPI_ISteamUtils_GetAPICallResult(u, h, b, n, tipo, out f) || f) throw new Exception("Steam no contesta"); return b; }
  static ulong Pregunta(IntPtr g, ulong id, string idioma) {
    ulong q = SteamAPI_ISteamUGC_CreateQueryUGCDetailsRequest(g, new ulong[] { id }, 1);
    SteamAPI_ISteamUGC_SetReturnLongDescription(g, q, true); SteamAPI_ISteamUGC_SetReturnAdditionalPreviews(g, q, true); SteamAPI_ISteamUGC_SetReturnChildren(g, q, true);
    SteamAPI_ISteamUGC_SetLanguage(g, q, U(idioma)); Espera(SteamAPI_ISteamUGC_SendQueryUGCRequest(g, q), 280, 3401); return q; }
  static string Hijos(IntPtr g, ulong q) {
    ulong[] h = new ulong[8]; SteamAPI_ISteamUGC_GetQueryUGCChildren(g, q, 0, h, 8); string r = ""; foreach (ulong x in h) if (x != 0) r += x + " "; return r == "" ? "ninguno" : r; }
  // textos: idioma, texto, idioma, texto...
  public static string Hacer(ulong id, int ver, string titulo, string[] textos, string[] galeria, ulong requisito) {
    if (!SteamAPI_Init()) throw new Exception("Steam no esta abierto");
    try {
      IntPtr g = SteamAPI_SteamUGC_v016(); string r = ""; uint app = SteamAPI_ISteamUtils_GetAppID(SteamAPI_SteamUtils_v010());
      if (ver >= 0 && ver <= 2) {
        ulong h = SteamAPI_ISteamUGC_StartItemUpdate(g, app, id);
        if (!SteamAPI_ISteamUGC_SetItemVisibility(g, h, ver)) throw new Exception("visibilidad no valida");
        r += "visibilidad, resultado " + BitConverter.ToInt32(Espera(SteamAPI_ISteamUGC_SubmitItemUpdate(g, h, null), 16, 3404), 0) + " (1 es bien)\n";
      }
      for (int i = 0; i < textos.Length; i += 2) {
        byte[] t = U(textos[i + 1]); if (t.Length < 100 || t.Length > 8000) throw new Exception("descripcion vacia o de mas de 8000 bytes");
        ulong h = SteamAPI_ISteamUGC_StartItemUpdate(g, app, id);
        if (!SteamAPI_ISteamUGC_SetItemUpdateLanguage(g, h, U(textos[i])) || !SteamAPI_ISteamUGC_SetItemTitle(g, h, U(titulo)) || !SteamAPI_ISteamUGC_SetItemDescription(g, h, t)) throw new Exception("texto no valido");
        r += textos[i] + ", resultado " + BitConverter.ToInt32(Espera(SteamAPI_ISteamUGC_SubmitItemUpdate(g, h, null), 16, 3404), 0) + " (1 es bien)\n";
      }
      if (galeria.Length > 0) {
        ulong q = Pregunta(g, id, "english"); uint habia = SteamAPI_ISteamUGC_GetQueryUGCNumAdditionalPreviews(g, q, 0);
        ulong h = SteamAPI_ISteamUGC_StartItemUpdate(g, app, id);
        for (uint i = habia; i > 0; i--) if (!SteamAPI_ISteamUGC_RemoveItemPreview(g, h, i - 1)) throw new Exception("no quita la imagen " + i);
        foreach (string f in galeria) if (!SteamAPI_ISteamUGC_AddItemPreviewFile(g, h, U(f), 0)) throw new Exception("no vale " + f);
        r += "galeria (" + habia + " fuera, " + galeria.Length + " nuevas), resultado " + BitConverter.ToInt32(Espera(SteamAPI_ISteamUGC_SubmitItemUpdate(g, h, null), 16, 3404), 0) + " (1 es bien)\n";
      }
      if (requisito != 0) r += "requisito, resultado " + BitConverter.ToInt32(Espera(SteamAPI_ISteamUGC_AddDependency(g, id, requisito), 24, 3412), 0) + " (1 es bien)\n";
      foreach (string idioma in new string[] { "english", "spanish" }) {
        ulong q = Pregunta(g, id, idioma);
        byte[] d = new byte[16384]; SteamAPI_ISteamUGC_GetQueryUGCResult(g, q, 0, d);
        // SteamUGCDetails_t: id, resultado, tipo, dos aplicaciones, titulo[129], descripcion[8000], dueno, tres fechas, visibilidad
        r += "\n== " + idioma + ": id " + BitConverter.ToUInt64(d, 0) + " resultado " + BitConverter.ToInt32(d, 8) + "\nTITULO: " + S(d, 24) + "\nIMAGENES DE LA GALERIA: " + SteamAPI_ISteamUGC_GetQueryUGCNumAdditionalPreviews(g, q, 0) + "\nREQUISITOS: " + Hijos(g, q) + "\nVISIBILIDAD: " + BitConverter.ToInt32(d, 8176) + " (0 publico, 1 amigos, 2 oculto)\n" + S(d, 153) + "\n";
      }
      return r;
    } finally { SteamAPI_Shutdown(); } }
}
'@
[Console]::OutputEncoding = New-Object Text.UTF8Encoding $false
$titulos = @{ workshop = 'Tower Defense: Protect your Leader'; workshop_graficos = 'Tower Defense: Graphics (GD3D11 17.9.7 + FSR)' }
$t = @(); $f = @()
function Leer-Texto($x) { ([IO.File]::ReadAllText("$PSScriptRoot\${Textos}_$x.txt", [Text.Encoding]::UTF8) -replace "`r", '').Trim() }
if ($Textos) {
  $en = Leer-Texto en; $es = Leer-Texto es
  if (Test-Path "$PSScriptRoot\${Textos}_fin.txt") { $en = $es = "[h1]English[/h1]`n$en`n`n[h1]Espa$([char]0xF1)ol[/h1]`n$es`n`n$(Leer-Texto fin)" }
  $t = 'english', $en, 'spanish', $es, 'latam', $es
}
if ($Galeria) { $f = Get-ChildItem "$PSScriptRoot\$Galeria" -Filter *.jpg | Sort-Object Name | ForEach-Object FullName }
[Taller]::Hacer($Numero, $Ver, [string]$titulos[$Textos], [string[]]$t, [string[]]$f, $Requisito)
