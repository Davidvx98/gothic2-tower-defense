# Tower Defense para Gothic 2: La Noche del Cuervo

| Carpeta o archivo | Qué es |
|---|---|
| `TowerDefense/` | El mod: scripts, mapa, música, texturas, traducciones y el paquete para el Workshop (`Content/`) |
| `TowerDefense/GUIA.md` | Todo lo que hay en el juego, con precios y números. La genera `guia.py` |
| `TowerDefense_Graficos/cargador/` | El `ddraw.dll` del mod de gráficos: abre los modernos (GD3D11, que no va aquí) o los clásicos según la opción del menú. GPL-3.0 |
| `pruebas/` | Herramientas para compilar y probar en una copia del juego |

## Qué no está aquí

No va en el repositorio porque es del juego o de otros, o porque se vuelve a hacer con los programas de esta carpeta:

| Qué | De dónde sale |
|---|---|
| `scripts-es.zip`, en la carpeta principal | [Scripts del juego en español](https://github.com/VaanaCZ/gothic-2-addon-scripts/archive/49dd40cb0a8b07c6314cb0df9ede86a270afcb89.zip) |
| `TowerDefense/idiomas/letra_zh.otf` | Noto Sans SC Bold, de [noto-cjk](https://github.com/notofonts/noto-cjk) (OFL 1.1) |
| `TowerDefense/imagenes/referencias/estilo_gothic2.png` | La pantalla de inicio del juego; solo hace falta para pedir imágenes nuevas |
| `TowerDefense/_work/Data/Textures/` | `texturas.py`, `hierba.py`, `letra.py`, `pantallas.py` y `texturas_hd.py` |
| `TowerDefense/_work/Data/Sound/SFX/` | `musica/partitura.py` y `pantallas.py` |
| `TowerDefense/_work/Data/Scripts/_compiled/` y `TowerDefense/Content/` | El paso 4 |

Los programas buscan el juego en `D:/SteamLibrary/steamapps/common/Gothic II`; si está en otro sitio, ponlo en la variable `GOTHIC2` (y cámbialo en `publicar.bat`).

## Seguir trabajando

**Deja esta carpeta en una ruta corta** (el escritorio vale): Gothic no abre archivos con rutas de más de 260 letras, y al compilar diría que no los encuentra.

Hace falta Python con Pillow, y Git Bash. Todo se lanza desde `pruebas/`.

1. **Crear una copia del juego** (1,2 GB; no toca la de Steam): `python -I crear_copia.py g2`
2. **Llevar los cambios y compilar:** `python -I montar.py g2` y `bash comp.sh g2`
3. **Ver una partida que se juega sola:** `bash ronda_v.sh g2 partida Normal 1` (dificultad y facción, del 1 al 8)
   - **Muchas pruebas en una sola partida:** `python -I banco.py g2 1`, compilar, `bash abre.sh g2` en segundo plano, y mandarle órdenes con `bash orden.sh "banco 2" "banco 3" "cap uno.png" "fin"`. La lista de órdenes está en `banco.py` y `orden.sh`
   - **Varias copias a la vez:** con `SUELTO=1` delante y una copia distinta para cada una
4. **Hacer el paquete:** compilar limpio, copiar `GOTHIC.DAT`, `MENU.DAT`, `MUSIC.DAT` y `SFX.DAT` de `g2/_work/Data/Scripts/_compiled` a `TowerDefense/_work/Data/Scripts/_compiled`, y ejecutar `python empaquetar.py` en `TowerDefense/`

Otros pasos, solo si se toca lo suyo:

- **El mapa** (`mapa.py`): después hay que ejecutar `compilar_mapa.py` con una copia del juego. Sin eso, el juego se cierra con GD3D11.
- **Los textos:** están en español sin tildes en los scripts. Uno nuevo va también en `idiomas/claves.json` y en cada idioma; `python traducir.py` avisa de lo que falte. El chino solo admite 127 caracteres distintos y están todos usados.
- **Los números:** `python guia.py` rehace la guía.
- **Las texturas:** `texturas.py`, `hierba.py` y `texturas_hd.py` (este necesita Real-ESRGAN).
- **Las pantallas completas** (menú, carga, victoria, derrota y créditos): `imagenes/pedir.sh` pide a Codex (gpt-6-luna) las que falten de `lista.txt`, y `pantallas.py` las convierte y saca del vídeo de créditos del juego el barco y la música (necesita ffmpeg).
- **Probar otro idioma** con el banco: `python idioma.py g2 ru`, después de compilar.

## Lo que conviene saber

- Las pruebas ocultas (`oculto.py`, `ronda.sh`) dibujan sin tarjeta gráfica y a veces se cierran solas. En ventana (`ronda_v.sh`) no pasa.
- `Wld_RemoveNpc` quita al primero que encuentra de esa instancia, no al que se le señala: por eso cada orco corriente y cada tropa tienen la suya.
- `Hlp_GetInstanceID (TD_X)` da 0 si TD_X no está en el mapa; para su número vale `TD_X` a secas.
- El motor duerme a los personajes a más de 50 m del jugador, y desde la base los orcos quedan a 90. `TD_Leer` y `TD_Escribir` (`TD_Memoria.d`) tocan la memoria del juego para subirlo a 120 y para que llueva; las completa `parchear.py` en el `.DAT` ya compilado. Las direcciones son de Gothic2.exe 2.6, el de Steam.
- La hierba (`hierba.py`, `TD_MATA`) se deja de ver a una distancia que multiplica el ajuste «Hierba» del menú (`zVobFarClipZScale`), la lluvia obedece a «Lluvia» (`GAME.skyEffects`) y los FPS a «Mostrar FPS» (`GAME.tdFps`, una opción nueva que el script busca en la lista de opciones del motor).
- **Nunca `Wld_SetTime` con la partida en marcha:** reinicia la IA de todos los personajes, y al que habla con el jugador lo saca del diálogo a medias: la cámara se queda clavada y el motor no vuelve a abrir ninguno. Para cambiar la hora, `TD_PonerHora`. Pasa lo mismo si el que habla muere o cambia de estado: por eso mientras habla es inmortal (`TD_HablarTropa`) y no se le congela (`AIV_INVINCIBLE`).
- Mientras el jugador controla a un luchador, este espera en el limbo y es su bucle el que le quita la vida al jugador y atiende la M (`ZS_TD_Fuera`): si desaparece, el jugador se queda inmortal. Los hechizos de zona llegan hasta allí, así que también es inmortal.
- Una función del motor que devuelve algo que nadie recoge estropea la comparación siguiente (`si (F () == FALSE)`).
- **Rendimiento** (medido el 24 de diciembre en un Ryzen 7 7735HS con gráfica integrada, a 1024x768, con `hilos.py`): el motor hace todo en un solo hilo y eso no se puede cambiar desde un mod; el juego sí puede usar todos los núcleos, y GD3D11 solo reparte el trabajo del controlador (en batalla, 1,33 núcleos en total: 0,83 del motor). La versión de prueba con DirectX 12 lo confirma: el hilo del motor llega al 99 % de un núcleo y los otros quince casi no hacen nada. En la versión clásica manda el procesador: por cada luz que se mueve (cada hechizo) repasa los trozos de suelo cercanos, y cada gota de lluvia la calcula él. Por eso el suelo va en baldosas de 2 m (`LOSA`) y llueve al 35 %: de 55 a 74 fps en la oleada 7. Con GD3D11 (unos 110) manda la gráfica: ahí ayuda el FSR de su menú, F11.
- **El final** (`TD_Final.d`) es un «documento» del motor, como los libros, a toda pantalla. Solo puede haber uno: otro nuevo sale debajo. Los créditos suben cambiando en su memoria cuánto baja la página.
- Un `ConcatStrings` dentro de otro se machaca: siempre en pasos separados.
- Los orcos y el líder: `TD_Orcos.d` y `TD_Lider.d`. Las dificultades: `TD_ElegirDificultad` en `TowerDefense.d`.
