# Hilo: Asistente Personal Inteligente

**Equipo:** Syntax Error | **Institución:** UVM Campus Reforma | **Plataforma base:** Android (desde Android 7 / `minSdk 24`)

---

## 1. Resumen ejecutivo

**Hilo: Asistente Personal Inteligente** es una aplicación móvil desarrollada por el equipo **Syntax Error** en **UVM Campus Reforma** para ayudar a adultos mayores, personas en situación de vulnerabilidad o con poca familiaridad digital, y usuarios con teléfonos Android de gama de entrada o antiguos (desde Android 7) y conectividad limitada o intermitente. Traduce trámites, servicios y dudas cotidianas a pasos claros adaptados al perfil del usuario. Su innovación reside en combinar asistencia conversacional impulsada por Google Gemini en modo Online con un modo Offline autónomo sobre SQLite, acceso por token ligado al dispositivo sin contraseñas tradicionales y migración por código QR o Bluetooth.

---

## 2. Boceto y concepto

### El problema
Millones de personas en situación de vulnerabilidad, adultos mayores y habitantes de zonas con conectividad limitada o intermitente enfrentan barreras para realizar trámites, acceder a servicios y resolver dudas cotidianas. Estas dificultades provienen de interfaces complejas, lenguaje burocrático o técnico poco accesible y aplicaciones pesadas que no funcionan bien en teléfonos antiguos o de gama de entrada.

### La propuesta de solución
**Hilo** ofrece una experiencia conversacional minimalista que detecta automáticamente si hay conexión a internet o no. Cuando hay red, adapta sus respuestas al nivel de lectura, edad, forma de trato y ubicación geográfica aproximada del usuario, y ofrece guardar guías breves paso a paso para consultarlas después. Cuando no hay conexión, funciona de forma autónoma sobre almacenamiento local para mostrar los tutoriales guardados y datos personales básicos autorizados.

### Alineación con los ODS
* **ODS 10 (Reducción de las desigualdades):** Adapta el lenguaje y el nivel de detalle según la escolaridad, edad y contexto geográfico del usuario para reducir las barreras de comprensión y acceso a información útil.
* **ODS 11 (Ciudades y comunidades sostenibles):** Facilita el acceso más equitativo a trámites locales y promueve la autonomía ciudadana incluso en entornos con conexión intermitente o nula y en dispositivos de recursos limitados.

---

## 3. Documentación funcional

1. **Asistente conversacional minimalista (Pantalla Chat):** Interfaz limpia de consulta y respuesta con detección automática de conexión (**modo Online** y **modo Offline**).
2. **Acceso sin inicio de sesión tradicional por token de dispositivo:** Genera un token único en la primera apertura —ligado a la **Dirección MAC** del dispositivo, **Número de Serie** y **Fecha de registro**— que funciona como sesión y clave para abrir los archivos guardados.
3. **Configuración rápida guiada por IA:** Al abrir por primera vez, la app pregunta *"¿Es la primera vez que trabajamos juntos?"*:
   * **Si responde que sí:** Configura datos iniciales de perfil, incluyendo forma de trato, edad, grado máximo de estudios y ubicación geográfica aproximada (por ejemplo, CDMX frente a Oaxaca).
   * **Si responde que no y confirma uso previo en otro dispositivo:** Guía la transferencia mediante un **código QR único** (similar a WhatsApp Web) para migrar tutoriales, preferencias y el token desde el teléfono anterior mediante conexión segura a internet o, en su defecto, por **Bluetooth**.
4. **Guardado de tutoriales con consentimiento (Pantalla Tutoriales):** Permite guardar guías breves paso a paso generadas a partir de consultas previas, con consentimiento del usuario, para revisarlas sin conexión ni consumo de datos móviles.
5. **Modo Offline autónomo:** Opera sobre almacenamiento local para recuperar tutoriales guardados y datos personales básicos autorizados por el usuario (como código postal o fechas de citas) sin depender de la nube.
6. **Pantalla de Opciones y Opciones avanzadas:** Incluye ajustes de tamaño de fuente, perfil y ubicación, además de una pestaña oculta de **Opciones avanzadas** destinada a la IA local y a las reglas de guardado de tutoriales.

---

## 4. Documentación técnica

### Arquitectura general
Hilo separa la interacción y persistencia local de la asistencia en la nube para mantener fluidez en dispositivos desde Android 7 (`minSdk 24`) y tolerancia a cortes de red:

* **Capa cliente (Flutter / Dart):** Gestiona la interfaz minimalista, la detección automática de conectividad, la creación y validación del token local ligado al dispositivo, la lectura/escritura en base de datos local y el flujo de migración por código QR o Bluetooth.
* **Almacenamiento local:** Persiste tutoriales guardados, preferencias, datos básicos autorizados y el token necesario para abrir archivos guardados sin conexión.
* **Servicios de enlace y red:** Coordina las peticiones HTTP/REST cuando hay red y el traspaso de datos entre dispositivos mediante código QR único (vía conexión segura a internet) o Bluetooth como alternativa.
* **Capa backend y nube :** Un servicio backend REST implementado en **Node.js con Express** (o **FastAPI**) recibe consultas en modo Online, orquesta las llamadas a la **API oficial de Google Gemini** y se apoya en **PostgreSQL** para respaldo ligero en la nube.

### Stack tecnológico
* **Frontend / App móvil:** Flutter y Dart (compatibilidad multiplataforma con base en Android 7 / `minSdk 24`).
* **Base de datos local:** SQLite mediante `sqflite`.
* **Conectividad y peticiones de red:** `connectivity_plus` y `dio`/`http`.
* **Migración entre dispositivos:** Enlace por código QR único (mediante conexión segura a internet) y Bluetooth.
* **Backend:** Node.js con Express (o FastAPI) conectado a la API oficial de Google Gemini.
* **Base de datos en nube:** PostgreSQL para respaldo ligero en la nube.
* **Distribución:** Archivo APK en el repositorio de GitHub para *Early Adopters* y posterior publicación en Google Play Store.

### Integración de Google Gemini en el flujo de la app
1. **Onboarding conversacional (modo Online):** Asiste en la configuración inicial guiada cuando el usuario indica que es su primera vez usando la aplicación.
2. **Resolución de consultas y adaptación de lenguaje (modo Online):** Cuando hay conexión, la app envía el mensaje del usuario junto con su perfil (forma de trato, edad, escolaridad y ubicación aproximada) al backend conectado a la API oficial de Google Gemini. El modelo traduce tecnicismos a pasos claros adaptados al nivel de lectura y contexto local de la respuesta.
3. **Sugerencia de guardado:** Tras resolver una consulta en línea, el flujo sugiere guardar la respuesta como tutorial local para su consulta posterior sin conexión.
4. **Operación sin conexión (modo Offline):** Cuando no hay red, la app no depende de Gemini en la nube; consulta localmente en SQLite los tutoriales guardados y los datos básicos personales autorizados por el usuario.

---

## 5. Manual de usuario

Esta guía está pensada para quien usa **Hilo** por primera vez.

### 1. Instalar la aplicación
* **Si eres *Early Adopter*:** Descarga e instala el archivo **APK** desde este repositorio de GitHub y permite la instalación desde tu teléfono Android (compatible desde Android 7).
* **Cuando esté disponible en tienda:** Descarga **Hilo** desde Google Play Store.

### 2. Abrir la app y configurar tu cuenta
1. Abre **Hilo** en tu teléfono. La aplicación creará automáticamente una llave de acceso vinculada a tu equipo y a la fecha de registro (no necesitas crear una contraseña tradicional).
2. Hilo te preguntará: ***"¿Es la primera vez que trabajamos juntos?"***.
   * **Elige "Sí" (configuración nueva):** Responde cómo prefieres que te traten, tu edad, tu último grado de estudios y tu ubicación aproximada (por ejemplo, CDMX u Oaxaca). Con esto la app sabrá cómo explicarte las cosas.
   * **Elige "No" (ya la usabas en otro teléfono):** Confirma que ya la usaste en otro dispositivo y sigue las instrucciones en pantalla para escanear un **código QR único** (parecido a WhatsApp Web) y pasar tus tutoriales, preferencias y llave de acceso desde tu teléfono anterior por internet o por **Bluetooth**.

### 3. Hacer preguntas en el chat
1. Entra a la pantalla de **Chat**.
2. Escribe o plantea tu duda sobre un trámite, servicio o tema del día a día.
3. Si tienes conexión a internet, Hilo responderá con pasos claros adaptados a tu perfil y te preguntará si deseas guardar esa guía para tenerla a la mano.

### 4. Guardar y consultar tutoriales sin internet
* **Guardar:** Cuando Hilo te sugiera guardar una respuesta como tutorial y tú aceptes, la guía quedará guardada en tu teléfono.
* **Consultar sin conexión:** Entra a la pantalla de **Tutoriales** en cualquier momento, incluso sin datos ni Wi-Fi, para leer tus guías guardadas o revisar datos básicos que hayas autorizado (como tu código postal o fechas de citas).

### 5. Ajustar opciones de lectura y perfil
* Entra a **Opciones** para cambiar el **tamaño de la letra**, actualizar tu **perfil** o modificar tu **ubicación**.
* La sección de **Opciones avanzadas** permanece oculta y está pensada para ajustes de IA local y reglas sobre cómo se guardan los tutoriales.

---

## 6. Accesibilidad e impacto

### Qué hace inclusiva a la aplicación
* **Sin contraseñas complejas:** Evita formularios de registro tradicionales mediante un token generado en la primera apertura ligado al dispositivo y a la fecha de registro.
* **Lenguaje ajustado a la persona:** Adapta la redacción según edad, escolaridad, forma de trato y ubicación aproximada para reducir el lenguaje burocrático o difícil de entender.
* **Pensada para teléfonos sencillos y poca señal:** Funciona desde Android 7 (`minSdk 24`), mantiene un diseño minimalista, permite ajustar el tamaño de fuente en **Opciones** y conserva tutoriales y datos básicos autorizados sin internet ni gasto de datos.
* **Cambio de teléfono guiado:** Facilita mover preferencias, tutoriales y token a otro equipo mediante código QR o Bluetooth.

### Impacto que busca generar
Busca acercar información práctica, trámites locales y guías paso a paso a personas que suelen quedar fuera de servicios digitales pesados o pensados para conexiones rápidas y equipos recientes, fomentando mayor autonomía cotidiana y menor desigualdad en el acceso a información útil.
