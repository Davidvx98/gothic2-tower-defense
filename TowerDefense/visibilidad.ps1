# Cambia la visibilidad del mod en el Workshop (el programa de Steam no sabe hacerlo). Con Steam abierto:
#   C:\Windows\SysWOW64\WindowsPowerShell\v1.0\powershell.exe -ExecutionPolicy Bypass -File visibilidad.ps1 <numero> [0 publico | 1 amigos | 2 oculto]
# Sin el segundo solo ensena lo que hay publicado. Es la via oficial, la API de Steamworks, con la steam_api.dll de 32 bits que trae el juego.
param([uint64]$Numero, [int]$Ver = -1, [string]$Juego = 'D:\SteamLibrary\steamapps\common\Gothic II')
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
  [DllImport(D, CallingConvention=C)] static extern ulong SteamAPI_ISteamUGC_SubmitItemUpdate(IntPtr g, ulong h, byte[] nota);
  [DllImport(D, CallingConvention=C)] static extern ulong SteamAPI_ISteamUGC_CreateQueryUGCDetailsRequest(IntPtr g, ulong[] ids, uint n);
  [DllImport(D, CallingConvention=C)] [return: MarshalAs(UnmanagedType.I1)] static extern bool SteamAPI_ISteamUGC_SetReturnLongDescription(IntPtr g, ulong h, [MarshalAs(UnmanagedType.I1)] bool si);
  [DllImport(D, CallingConvention=C)] static extern ulong SteamAPI_ISteamUGC_SendQueryUGCRequest(IntPtr g, ulong h);
  [DllImport(D, CallingConvention=C)] [return: MarshalAs(UnmanagedType.I1)] static extern bool SteamAPI_ISteamUGC_GetQueryUGCResult(IntPtr g, ulong h, uint i, byte[] detalles);
  static string S(byte[] b, int i) { int n = 0; while (b[i + n] != 0) n++; return Encoding.UTF8.GetString(b, i, n); }
  static byte[] Espera(ulong h, int n, int tipo) {
    IntPtr u = SteamAPI_SteamUtils_v010(); bool f = false;
    for (int i = 0; i < 600; i++) { SteamAPI_RunCallbacks(); if (SteamAPI_ISteamUtils_IsAPICallCompleted(u, h, out f)) break; Thread.Sleep(100); }
    byte[] b = new byte[n]; if (!SteamAPI_ISteamUtils_GetAPICallResult(u, h, b, n, tipo, out f) || f) throw new Exception("Steam no contesta"); return b; }
  public static string Hacer(ulong id, int ver) {
    if (!SteamAPI_Init()) throw new Exception("Steam no esta abierto");
    try {
      IntPtr g = SteamAPI_SteamUGC_v016(); string r = "";
      if (ver >= 0 && ver <= 2) {
        ulong h = SteamAPI_ISteamUGC_StartItemUpdate(g, SteamAPI_ISteamUtils_GetAppID(SteamAPI_SteamUtils_v010()), id);
        if (!SteamAPI_ISteamUGC_SetItemVisibility(g, h, ver)) throw new Exception("visibilidad no valida");
        r = "escrito, resultado " + BitConverter.ToInt32(Espera(SteamAPI_ISteamUGC_SubmitItemUpdate(g, h, null), 16, 3404), 0) + " (1 es bien)\n";
      }
      ulong q = SteamAPI_ISteamUGC_CreateQueryUGCDetailsRequest(g, new ulong[] { id }, 1);
      SteamAPI_ISteamUGC_SetReturnLongDescription(g, q, true); Espera(SteamAPI_ISteamUGC_SendQueryUGCRequest(g, q), 280, 3401);
      byte[] d = new byte[16384]; SteamAPI_ISteamUGC_GetQueryUGCResult(g, q, 0, d);
      // SteamUGCDetails_t: id, resultado, tipo, dos aplicaciones, titulo[129], descripcion[8000], dueno, tres fechas, visibilidad
      return r + "id " + BitConverter.ToUInt64(d, 0) + " resultado " + BitConverter.ToInt32(d, 8) + "\nTITULO: " + S(d, 24) + "\nVISIBILIDAD: " + BitConverter.ToInt32(d, 8180) + " (0 publico, 1 amigos, 2 oculto)\n" + S(d, 153);
    } finally { SteamAPI_Shutdown(); } }
}
'@
[Console]::OutputEncoding = New-Object Text.UTF8Encoding $false
[Taller]::Hacer($Numero, $Ver)
