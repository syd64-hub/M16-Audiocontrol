# Marani M16 Controller (Android & Windows)

Aplicación en **Flutter** para controlar la mixer digital **Marani M16** en **tablet Android (horizontal)** y **Windows desktop**, con estética gris pizarra metálico y acentos ámbar inspirada en la serie Peavey DR.

## Características actuales
- **Interfaz multiplataforma:** Android (horizontal para tablet) y Windows (`.exe`).
- **Barra superior con pestañas:** `MIXER`, `INPUT`, `FX`, `AUTOMIX`, `DUCKER`, `FBK ELIM`, `MAIN`, `AUX1–AUX4`, `LEVEL`, `DCA`, `SETUP`.
- **Botón de ojo (Ver / Visibilidad):** Permite mostrar/ocultar canales (`CH.1–16`), efectos (`FX1–FX4`), buses `AUX1–4`, `MAIN L/R` y pestañas superiores, con presets rápidos (*Todos*, *Mi Set 1–8, 15–16 + FX1–2*, *Solo 1–8 + FX1*).
- **Faders metálicos de precisión:**
  - Escala de **`MAIN`**: `-∞` a `+12 dB` (pasos de `0.2 dB`), marcas en `-30, -20, -10, -5, 0, 5, 10`.
  - Escala de **`AUX` y `FX`**: `-∞` a `0 dB` (pasos de `0.2 dB`), marcas en `-30, -20, -10, -5, 0`.
  - **Doble clic / doble toque** para regresar a `0 dB` (también en Pan y sliders).
- **Pestaña `INPUT` completa:**
  - Nombre personalizado del canal en color azul hielo (visible en vertical a la izquierda del fader).
  - `+48V`, `INV`, `LINK` (con diálogo de confirmación y auto-paneo L/R para pares `1–2`…`15–16`), `SOURCE` (`LINE`/`MIC`), `Gain [dB]` (`-12` a `+12`, paso `0.5`) y `Delay [ms]` (`0` a `15`, paso `0.05`).
  - `GATE` y `CMP` con los rangos y saltos exactos de la Marani M16.
  - **EQ paramétrico de 4 bandas** con **gráfica interactiva** (puntos arrastrables en tiempo real), `HPF` (`20–20000 Hz` con curva en vivo), `EQ Morph`, `FBK 1/2` y `PST MUTE`.
- **Pestaña `MAIN`:** EQ de 8 bandas, `GEQ`, `Ext IR`, `FIR`, `FBK ELIM`, `DYN FILTER`, `CMP` y crossovers `HPF`/`LPF`.
- **Pestaña `FX`:** `FX1` (`REVERB`), `FX2` (`DELAY`), `FX3` (`CHORUS`/Mod/Tremolo) y `FX4` (`ROOM`).
- **Capa de protocolo desacoplada:** `lib/services/mixer_protocol.dart` (`MockMixerProtocol` listo para conectar el protocolo TCP/UDP real de la M16).

## Cómo ejecutar

```bash
# Instalar dependencias
flutter pub get

# Ejecutar en Windows
flutter run -d windows

# Compilar ejecutable de Windows (Release)
flutter build windows --release

# Compilar APK de Android
flutter build apk --release
```

El ejecutable compilado de Windows se genera en:
`build/windows/x64/runner/Release/` *(conservar toda la carpeta completa con `flutter_windows.dll` y `data/`).*

## Estructura principal
- `lib/main.dart` — Punto de entrada y bloqueo en orientación horizontal.
- `lib/theme/mixer_theme.dart` — Paleta de colores Peavey DR-inspired.
- `lib/models/mixer_state.dart` — Estado de canales, buses, FX, grupos y visibilidad.
- `lib/services/mixer_protocol.dart` — Interfaz de comunicación y modo mock.
- `lib/widgets/fader_strip.dart` — Tira de canal con fader metálico, marcas dB, nombre vertical y VU.
- `lib/widgets/eq_graph.dart` — Gráfica de EQ interactiva con visualización de `HPF`/`LPF`.
- `lib/screens/mixer_home_screen.dart` — Pantalla principal y paneles de control.
- `assets/marani_logo.jpg` — Logo de Marani.
