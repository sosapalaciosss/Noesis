# HOROS · Guía de envío a la App Store

Este documento reúne todo lo que hace falta para publicar HOROS: lo que ya
está hecho en el código, lo que solo tú puedes hacer (con cuentas y pagos a tu
nombre) y los textos listos para copiar y pegar en App Store Connect.

---

## 1. Lo que ya está hecho en el código

| Requisito de Apple | Dónde está |
|---|---|
| Identificadores únicos | `com.sosapalacios.horos` y sus extensiones `.monitor`, `.shieldconfiguration`, `.shieldaction`, `.report` (una sola línea en `Scripts/generate_xcodeproj.py`: `BUNDLE_PREFIX`) |
| App Group | `group.com.sosapalacios.horos` en los 5 archivos `.entitlements` y en `HorosConstants.appGroupID` |
| Manifiesto de privacidad | `SharedCore/Resources/PrivacyInfo.xcprivacy`, empaquetado dentro de la app **y** de cada una de las 4 extensiones. Declara: sin rastreo, sin datos recopilados, sin dominios, y el uso de `UserDefaults` (motivos `CA92.1` y `1C8F.1`) |
| Ícono | `Horos/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon.png`: 1024×1024, sin transparencia (Apple rechaza íconos con canal alfa) |
| Textos de permisos | Family Controls no usa una clave `NS…UsageDescription`; el diálogo lo muestra iOS. Antes de pedirlo, la pantalla de bienvenida explica para qué se usa, con el botón neutro **Continuar** (Apple rechaza botones tipo "Permitir" en pantallas previas a un permiso). Si se rechaza, la app explica cómo activarlo en Ajustes |
| Política de privacidad dentro de la app | Pantalla **Privacidad y acerca de**, accesible desde la bienvenida (antes de dar el permiso) y desde la pestaña Soberanía |
| Idiomas | Inglés (base) y español: `SharedCore/Resources/Localizable.xcstrings`, en las 5 partes de la app |
| Solo iPhone | `TARGETED_DEVICE_FAMILY = 1`: no hacen falta capturas de iPad ni revisión del diseño en iPad |
| Cifrado | `ITSAppUsesNonExemptEncryption = NO` en `Info.plist`: App Store Connect no pedirá documentos de exportación |
| Sin red ni cuentas | La app no se conecta a internet ni tiene inicio de sesión: no aplica la regla de "eliminar cuenta" ni la de "Iniciar sesión con Apple" |
| Salida de emergencia | Menú ⋯ de Soberanía → **Quitar todos los escudos ahora**: el usuario nunca queda bloqueado sin salida (a Apple le importa) |
| Modo vista previa | Solo en el simulador: apps de ejemplo, escudo simulado y estadísticas de muestra. **No existe en la versión del iPhone** |
| Compilación verificada | `.github/workflows/horos-ios.yml` compila en una Mac de GitHub con el Xcode más reciente, para simulador y para iPhone, y revisa que no falte ninguna traducción |

Antes de enviar, **llena dos constantes** en `SharedCore/Models/HorosConstants.swift`:

```swift
static let supportEmail = ""        // tu correo de soporte
static let privacyPolicyURL = ""    // la URL pública de la política (punto 2.6)
```

Si quedan vacías, la app simplemente oculta esas filas.

---

## 2. Lo que solo tú puedes hacer (en este orden)

### 2.1 Inscribirte en el Apple Developer Program
- https://developer.apple.com/programs/enroll/ con tu Apple ID. Cuesta **99 USD al año**.
- Como persona física, el vendedor que aparece en la tienda será tu nombre. Como empresa necesitas un número D-U-N-S.
- La aprobación suele tardar entre unas horas y 2 días.

### 2.2 Registrar los identificadores (Certificates, Identifiers & Profiles)
En https://developer.apple.com/account/resources/identifiers:
1. **App Group**: `group.com.sosapalacios.horos`.
2. **Cinco App IDs** (tipo *App*), cada uno con las capacidades **App Groups** (marcando el grupo de arriba) y **Family Controls**:
   - `com.sosapalacios.horos`
   - `com.sosapalacios.horos.monitor`
   - `com.sosapalacios.horos.shieldconfiguration`
   - `com.sosapalacios.horos.shieldaction`
   - `com.sosapalacios.horos.report`

> Si Apple dice que un identificador ya existe, cambia `BUNDLE_PREFIX` en `Scripts/generate_xcodeproj.py`, los textos `group.com.sosapalacios.horos` y `HorosConstants`, y ejecuta `python3 Scripts/generate_xcodeproj.py`.

### 2.3 Pedir el permiso de **distribución** de Family Controls (el paso más lento)
Con una cuenta de pago, Family Controls funciona en tu propio iPhone (desarrollo), pero **para TestFlight y la App Store Apple tiene que aprobarlo aparte, para cada identificador**.
- Formulario: https://developer.apple.com/contact/request/family-controls-distribution
- Envía **una solicitud por cada uno de los 5 identificadores** (la app y las 4 extensiones). Si falta alguna extensión, la subida falla con un error de firma.
- Texto sugerido para el formulario (en inglés):

  > HOROS is a self-control app for adults. The user authorizes FamilyControls with `.individual` authorization on their own device, picks apps with FamilyActivityPicker, and HOROS shields them with ManagedSettings during focus sessions or recurring schedules (DeviceActivity). A custom shield (ShieldConfiguration) and ShieldAction extension count blocked attempts locally; a DeviceActivityReport extension shows the user's own Screen Time. No data leaves the device, there are no servers, accounts or analytics.

- Suele tardar de **1 a 4 semanas**. Mientras tanto puedes probar en tu iPhone con firma de desarrollo.

### 2.4 Compilar con un Xcode actual
- Apple solo acepta apps compiladas con el SDK más reciente. Hoy eso es **Xcode 26** (la compilación automática de GitHub usa Xcode 26.6).
- Xcode 26 necesita **macOS 15.6 Sequoia o más nuevo**. Tu Mac actual (macOS 13 con Xcode 15.2) **no puede generar una versión aceptable para la tienda**.
- Opciones:
  1. Una Mac más nueva (propia, prestada o alquilada en la nube).
  2. **Compilar y subir desde GitHub Actions**: puedo preparar un flujo que firme y suba la app a TestFlight desde una Mac de GitHub. Necesitas una clave de API de App Store Connect y tu certificado de distribución, guardados como *secrets* del repositorio.
- En Xcode: abre `Horos/Horos.xcodeproj`, en **Signing & Capabilities** elige tu *Team* en los 5 targets (o pon tu Team ID en `DEVELOPMENT_TEAM` dentro del generador y vuelve a ejecutarlo). Luego **Product › Archive** y **Distribute App › App Store Connect**.

### 2.5 Probar en un iPhone de verdad (TestFlight)
El bloqueo real **no funciona en el simulador**. Antes de enviar a revisión:
- Instala con TestFlight y prueba: dar permiso, elegir apps, sesión rápida, sesión estricta, un ritual, el margen de uso, que el escudo muestre al bufón y que los intentos aparezcan en Soberanía.

### 2.6 Publicar la política de privacidad
- La página está en `Horos/docs/privacy.html` (español e inglés), lista para subir a cualquier hosting gratuito: GitHub Pages, Netlify (que ya usas), etc.
- Esa URL va en App Store Connect (**Privacy Policy URL**) y en `HorosConstants.privacyPolicyURL`.
- Reemplaza `[CORREO DE SOPORTE]` en la página por tu correo.
- La misma página sirve como **Support URL** (tiene una sección de contacto).

### 2.7 Crear la app en App Store Connect
https://appstoreconnect.apple.com → **Apps › +**:
- Plataforma iOS · Nombre: **HOROS** (si está ocupado: "HOROS: bloqueo de apps") · Idioma principal: **Español (México)** o el que prefieras · Bundle ID: `com.sosapalacios.horos` · SKU: `horos-ios-1`.
- **Categoría**: Productividad (secundaria opcional: Salud y forma física).
- **Clasificación por edad**: responde "No" a todo el cuestionario → 4+.
- **Privacidad de la app** (etiqueta nutricional): **"No recopilamos datos de esta app"** (*Data Not Collected*).
- **Precio**: gratis, o el que decidas.
- **Capturas de pantalla**: obligatorias para iPhone de 6.9" (1320×2868 o 1290×2796). Puedes tomarlas del simulador en modo vista previa (⌘S en el simulador); el modo vista previa existe justo para eso.
- **App Review Information**: pega las notas de la sección 3. No hace falta cuenta de demostración.

---

## 3. Notas para el revisor de Apple (pegar en inglés)

```
HOROS is a self-control app that helps adults block distracting apps on their
own iPhone. It uses the Screen Time API (FamilyControls with .individual
authorization, ManagedSettings and DeviceActivity). There is no account,
no server and no network access; everything stays on the device.

HOW TO TEST (must be a physical iPhone: Screen Time does not run in the Simulator)
1. Launch HOROS and tap "Continue". iOS shows the Screen Time permission sheet;
   approve it with Face ID / passcode.
2. Threshold tab → "Choose apps" → pick any app (e.g. Calculator or Safari) → Done.
3. Choose "15m" and tap "Raise the shield".
4. Go to the Home Screen and open the chosen app: the HOROS block screen (a
   jester illustration and the attempt counter) appears instead of the app.
   Either button closes it; each tap is counted as an attempt.
5. Return to HOROS → Sovereignty tab: today's attempts, the 7-day chart and
   the user's own Screen Time report (rendered by Apple in the
   DeviceActivityReport extension) are shown.
6. Rituals tab → "+" creates a recurring schedule (e.g. every day 21:00–07:00)
   that iOS enforces even when HOROS is closed. An optional "usage allowance"
   lets the apps run for N minutes inside the window before the shield rises.

SAFETY
"Strict" sessions cannot be stopped from the session screen until the timer
ends, but the user can always lift every shield from Sovereignty → ⋯ menu →
"Lift every shield now", or revoke Screen Time access in Settings.

EXTENSIONS (all embedded in the app, all using the same App Group)
- DeviceActivityMonitor: raises/lowers shields at schedule boundaries.
- ShieldConfiguration: custom block screen.
- ShieldAction: counts blocked attempts locally.
- DeviceActivityReport: shows the user's own Screen Time inside the app.

PRIVACY
No data is collected, transmitted or shared. The app never learns which apps
the user selected (only opaque tokens). Privacy policy is also available in
the app before granting access ("Privacy & about").
```

---

## 4. Ficha de la App Store

### Español
- **Nombre** (30): `HOROS`
- **Subtítulo** (30): `El límite entre tú y el feed`
- **Texto promocional** (170): `El bufón siempre quiere un video más. HOROS alza un escudo sobre tus apps y cuenta cada intento de cruzarlo. Sin cuentas, sin anuncios, nada sale de tu iPhone.`
- **Palabras clave** (100): `bloquear apps,concentración,tiempo de uso,enfoque,adicción,redes sociales,productividad,detox,hábitos`
- **Descripción**:

```
El bufón siempre quiere un video más. HOROS es el límite que lo deja afuera.

HOROS usa la función Tiempo de Uso de Apple para bloquear de verdad las apps, categorías y sitios web que elijas, con una pantalla de bloqueo negra que cuenta cada intento de cruzar el umbral.

UMBRAL: SESIONES RÁPIDAS
• Bloquea al instante durante 15 min, 30 min, 1 h, el tiempo que quieras o hasta que lo detengas.
• Modo estricto: el botón para detener queda bloqueado hasta que termine el tiempo.

RITUALES: HORARIOS QUE SE REPITEN
• Noches, mañanas, horas de trabajo: el escudo se alza solo, incluso con la app cerrada.
• Margen de uso: deja usar las apps unos minutos dentro del horario y luego bloquea.

SOBERANÍA: TUS NÚMEROS
• Intentos bloqueados hoy, racha de días protegidos y gráfica de 7 días.
• Tu Tiempo de Uso real, dibujado por Apple dentro de la app.

PRIVACIDAD TOTAL
• Sin cuentas, sin servidores, sin anuncios, sin rastreo.
• HOROS nunca sabe qué apps elegiste: Apple solo le da identificadores anónimos.
• Todo se queda en tu iPhone.

Requiere iOS 17 o posterior y permiso de Tiempo de Uso.
```

### English
- **Name**: `HOROS`
- **Subtitle** (30): `Block apps. Hold the line.`
- **Promotional text**: `The jester always wants one more video. HOROS raises a shield over your apps and counts every attempt to cross it. No account, no ads, nothing leaves your iPhone.`
- **Keywords**: `app blocker,focus,screen time,limit,social media,productivity,detox,habits,self control`
- **Description**:

```
The jester always wants one more video. HOROS is the boundary that keeps him out.

HOROS uses Apple's Screen Time to truly block the apps, categories and websites you choose, behind a pitch-black block screen that counts every attempt to cross the threshold.

THRESHOLD: QUICK SESSIONS
• Block instantly for 15 min, 30 min, 1 h, any custom time, or until you stop it.
• Strict mode keeps the Stop button locked until the timer ends.

RITUALS: RECURRING SCHEDULES
• Evenings, mornings, work hours: the shield rises by itself, even with the app closed.
• Usage allowance: let the apps run a few minutes inside the window, then block.

SOVEREIGNTY: YOUR NUMBERS
• Blocked attempts today, streak of protected days and a 7-day chart.
• Your real Screen Time, drawn by Apple inside the app.

PRIVATE BY DESIGN
• No account, no servers, no ads, no tracking.
• HOROS never learns which apps you picked: Apple only gives it anonymous tokens.
• Everything stays on your iPhone.

Requires iOS 17 or later and Screen Time permission.
```

---

## 5. Motivos de rechazo frecuentes y cómo están cubiertos

| Riesgo | Situación en HOROS |
|---|---|
| 2.1 La app no funciona en la revisión | Las notas explican que se necesita un iPhone real y dan los pasos exactos |
| 2.5.1 Uso indebido de una API | Family Controls se usa solo para autocontrol personal (`.individual`), que es su propósito |
| 5.1.1 Política de privacidad | Dentro de la app y como URL pública |
| 5.1.1 Pantalla previa al permiso | Explica el permiso y usa el botón "Continuar" |
| 5.1.2 Datos | No se recopila nada; la etiqueta dice "No recopilamos datos" |
| Íconos / metadatos | Ícono opaco de 1024 px; capturas reales del simulador o de tu iPhone |
| Falta de manifiesto de privacidad | Incluido en las 5 partes |
| Firma de extensiones | Requiere el permiso de distribución de Family Controls para los 5 identificadores (punto 2.3) |
