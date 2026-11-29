# Hilo – Guía rápida (VS Code)

Dos carpetas:
- `hilo_backend/` → servidor Node.js + Express (habla con Gemini y guarda códigos QR)
- `hilo_app/`     → app Flutter (copia `lib/`, `assets/` y las dependencias de `pubspec.yaml` a tu proyecto)

## 1. Backend (hazlo primero)
1. Instala Node.js 18 o más nuevo (https://nodejs.org).
2. Abre la carpeta `hilo_backend` en VS Code → Terminal → Nueva terminal.
3. `npm install`
4. Copia `.env.example` como `.env` y pon tu llave en `GEMINI_API_KEY`
   (gratis en https://aistudio.google.com/apikey). No subas `.env` a GitHub.
5. `npm start`  → debe decir: "Hilo backend escuchando en http://localhost:3000"
6. Prueba en el navegador: http://localhost:3000/api/health

PostgreSQL es opcional: si dejas `DATABASE_URL` vacío todo funciona (los códigos QR viven en memoria).

## 2. App Flutter
1. En tu proyecto `hilo_app`:
   - Reemplaza la carpeta `lib/` por la de este zip (respalda la tuya antes o haz commit).
   - Copia `assets/logo.png`.
   - En tu `pubspec.yaml` deja el mismo `name:` y copia solo las secciones `dependencies:` y `flutter: assets:`.
   - Borra `test/widget_test.dart` (usa el código de ejemplo viejo y marcaría error).
2. Terminal: `flutter pub get`
3. Android: `android/app/build.gradle(.kts)` → `minSdk = 24`
4. `android/app/src/main/AndroidManifest.xml`:
   - Antes de `<application`:
     `<uses-permission android:name="android.permission.INTERNET"/>`
     `<uses-permission android:name="android.permission.CAMERA"/>`
   - Dentro de `<application ...` agrega `android:usesCleartextTraffic="true"` (solo para pruebas con http).
5. Ejecutar:
   - Emulador Android: `flutter run`  (usa http://10.0.2.2:3000 que apunta a tu PC)
   - Celular real (mismo Wi-Fi que tu PC): `flutter run --dart-define=API_URL=http://TU_IP:3000`
     (en Windows: `ipconfig` → "Dirección IPv4"; permite Node en el firewall)

## Qué ya hace
Pantallas 1–8 del diseño (modo claro/oscuro, chat, menú lateral, tutoriales, opciones), llave de acceso
por dispositivo, onboarding "¿Es la primera vez…?", modo offline con SQLite, guardado de tutoriales con
consentimiento, migración por QR (o código escrito), tamaño de letra y opciones avanzadas ocultas
(mantén presionado el logo en Opciones).

## Pendiente / ideas
- Bluetooth para migrar (hoy solo QR/código por internet).
- Adjuntar archivos (el clip muestra un aviso).
- Citas médicas "reales": hoy la IA solo conoce lo que escribas en "Lo importante".
- Para producción: publicar el backend (Render) con https y quitar `usesCleartextTraffic`.
