/* ddraw.dll of "Tower Defense: Graphics": opens the game with GD3D11 or with the DirectDraw of Windows.

   Copyright (C) 2026 David Poza Salgado. License: GNU GPL v3 or later (see COPYING).
   GD3D11 is not modified: its own ddraw.dll is in System\\GD3D11, and it is the one that loads the renderer.

   Classic graphics, if the menu of the Tower Defense mod says so (Gothic.ini, [GAME] tdClasico=1; other games ignore it)
   or if SHIFT is held while the game starts. Everything else: GD3D11.
   Build: compilar.bat */
#define WIN32_LEAN_AND_MEAN
#include <windows.h>

#define TODAS \
    F(AcquireDDThreadLock) F(CheckFullscreen) F(CompleteCreateSysmemSurface) \
    F(D3DParseUnknownCommand) F(DDGetAttachedSurfaceLcl) F(DDInternalLock) \
    F(DDInternalUnlock) F(DSoundHelp) F(DirectDrawCreate) \
    F(DirectDrawCreateClipper) F(DirectDrawCreateEx) F(DirectDrawEnumerateA) \
    F(DirectDrawEnumerateExA) F(DirectDrawEnumerateExW) F(DirectDrawEnumerateW) \
    F(DllCanUnloadNow) F(DllGetClassObject) F(GDX_AddPointLocator) \
    F(GDX_Module) F(GDX_OpenMessageBox) F(GDX_SetFogColor) \
    F(GDX_SetFogDensity) F(GDX_SetFogHeight) F(GDX_SetFogHeightFalloff) \
    F(GDX_SetShadowAOStrength) F(GDX_SetShadowStrength) F(GDX_SetSunColor) \
    F(GDX_SetSunStrength) F(GDX_SetWorldAOStrength) F(GetDDSurfaceLocal) \
    F(GetOLEThunkData) F(GetSurfaceFromDC) F(IsUsingBGRATextures) \
    F(LoadCustomZENResources) F(LoadMenuSettings) F(RegisterSpecialCase) \
    F(ReleaseDDThreadLock) F(SetCustomSkyTexture) F(UpdateCustomFontMultiplier) \
    F(imgui_begin) F(imgui_begin_child) F(imgui_begin_main_menu_bar) \
    F(imgui_begin_menu) F(imgui_begin_overlay) F(imgui_begin_table) \
    F(imgui_button) F(imgui_checkbox) F(imgui_collapsing_header) \
    F(imgui_end) F(imgui_end_child) F(imgui_end_main_menu_bar) \
    F(imgui_end_menu) F(imgui_end_table) F(imgui_get_content_region_avail_x) \
    F(imgui_input_text) F(imgui_is_ready) F(imgui_menu_item) \
    F(imgui_new_line) F(imgui_pop_id) F(imgui_push_id) \
    F(imgui_same_line) F(imgui_separator) F(imgui_set_item_tooltip) \
    F(imgui_set_next_window_bg_alpha) F(imgui_set_next_window_collapsed) F(imgui_set_next_window_pos) \
    F(imgui_set_next_window_size) F(imgui_slider_float) F(imgui_table_next_column) \
    F(imgui_table_next_row) F(imgui_table_set_column_index) F(imgui_table_setup_column) \
    F(imgui_text) F(imgui_text_unformatted)

/* Each export jumps to the same one in the chosen DLL. The ones that only GD3D11 has do nothing in classic mode. */
#define F(n) static FARPROC p_##n; __declspec(naked) void x_##n(void) { __asm { jmp p_##n } }
TODAS
#undef F
static __declspec(naked) void nada(void) { __asm { xor eax, eax } __asm { ret } }

static int clasico(char *ini)
{
    char orden[1024];
    int i;
    if (GetAsyncKeyState(VK_SHIFT) & 0x8000) return 1;
    lstrcpynA(orden, GetCommandLineA(), sizeof orden);
    CharLowerA(orden);
    for (i = 0; orden[i]; i++)
        if (CompareStringA(LOCALE_INVARIANT, 0, orden + i, 12, "towerdefense", 12) == CSTR_EQUAL)
            return GetPrivateProfileIntA("GAME", "tdClasico", 0, ini) == 1;
    return 0;
}

BOOL WINAPI DllMain(HINSTANCE yo, DWORD motivo, void *r)
{
    char juego[MAX_PATH + 32], windows[MAX_PATH + 32];
    HMODULE otra = NULL;
    int n;
    if (motivo != DLL_PROCESS_ATTACH) return TRUE;
    n = GetModuleFileNameA(NULL, juego, MAX_PATH);
    while (n && juego[n - 1] != '\\') n--;
    lstrcpyA(juego + n, "Gothic.ini");
    if (!clasico(juego)) {
        lstrcpyA(juego + n, "GD3D11\\ddraw.dll");
        otra = LoadLibraryA(juego);
    }
    if (!otra) {
        GetSystemDirectoryA(windows, MAX_PATH);
        lstrcatA(windows, "\\ddraw.dll");
        otra = LoadLibraryA(windows);
    }
    if (!otra) return FALSE;
#define F(n) if (!(p_##n = GetProcAddress(otra, #n))) p_##n = (FARPROC)nada;
    TODAS
#undef F
    return TRUE;
}
