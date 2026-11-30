// Comunicación con la API oficial de Google Gemini (sin librerías extra: usa fetch de Node 18+)
const MODELS = [
  process.env.GEMINI_MODEL || 'gemini-3.8-flash',
  process.env.GEMINI_FALLBACK_MODEL, // opcional: modelo de respaldo
].filter(Boolean);
const RETRY_STATUS = [429, 500, 503];
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

class HttpError extends Error {
  constructor(status, message) {
    super(message);
    this.status = status;
  }
}

async function callGemini({ system, contents, json = false }) {
  const key = process.env.GEMINI_API_KEY;
  if (!key || key === 'pon_aqui_tu_llave') {
    throw new HttpError(500, 'Falta configurar GEMINI_API_KEY en el archivo .env del backend.');
  }
  let lastStatus = 0;
  for (const model of MODELS) {
    const url = `https://generativelanguage.googleapis.com/v1beta/models/${model}:generateContent`;
    for (let attempt = 0; attempt < 3; attempt++) {
      const res = await fetch(url, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', 'x-goog-api-key': key },
        body: JSON.stringify({
          systemInstruction: { parts: [{ text: system }] },
          contents,
          generationConfig: {
            temperature: 0.6,
            ...(json ? { responseMimeType: 'application/json' } : {}),
          },
        }),
      });
      if (res.ok) {
        const data = await res.json();
        const text = (data.candidates?.[0]?.content?.parts || []).map((p) => p.text || '').join('').trim();
        if (!text) throw new HttpError(502, 'Gemini no devolvió ninguna respuesta.');
        return text;
      }
      lastStatus = res.status;
      console.error(`Gemini (${model}) respondió ${res.status}:`, await res.text());
      if (!RETRY_STATUS.includes(res.status)) break; // otro error: reintentar no sirve
      await sleep(1500 * (attempt + 1));
    }
  }
  throw new HttpError(
    502,
    RETRY_STATUS.includes(lastStatus)
      ? 'Hilo tiene mucha demanda ahorita. Intenta de nuevo en un momento.'
      : 'Gemini no pudo responder en este momento.'
  );
}

const clip = (v, n = 300) => String(v ?? '').slice(0, n);

function cleanProfile(p = {}) {
  const edad = Number.parseInt(p.edad, 10);
  return {
    nombre: clip(p.nombre, 80),
    edad: Number.isFinite(edad) && edad > 0 && edad < 120 ? edad : null,
    escolaridad: clip(p.escolaridad, 80),
    ubicacion: clip(p.ubicacion, 120),
    trato: clip(p.trato, 20) || 'tú',
    datosExtra: clip(p.datosExtra),
    preferencias: clip(p.preferencias),
    importante: clip(p.importante, 500),
  };
}

function buildSystem(profile) {
  const p = cleanProfile(profile);
  return `Eres Hilo, un asistente personal para adultos mayores y personas con poca familiaridad digital en México.
Tu trabajo es traducir trámites, servicios y dudas cotidianas en pasos claros, cortos y fáciles.

Perfil de la persona (adapta tu forma de hablar a esto):
- Forma de trato: háblale de "${p.trato}".
- Nombre: ${p.nombre || 'no indicado'}
- Edad: ${p.edad ?? 'no indicada'}
- Último grado de estudios: ${p.escolaridad || 'no indicado'}
- Ubicación aproximada: ${p.ubicacion || 'no indicada'}
- Datos personales: ${p.datosExtra || 'ninguno'}
- Lo que prefiere: ${p.preferencias || 'explicaciones sencillas y directas'}
- Lo importante para ella/él: ${p.importante || 'nada indicado'}

Reglas:
1. Español de México, cálido y cercano, sin tecnicismos ni lenguaje burocrático.
2. Ajusta el nivel de detalle a su escolaridad y edad. Frases cortas.
3. Para trámites usa pasos numerados (máximo 5). Para opciones usa viñetas con "- ".
4. No uses Markdown avanzado: nada de #, tablas ni bloques de código. Solo números, "- " y **negritas** ocasionales.
5. Prioriza opciones cercanas a su ubicación. Si no sabes un dato oficial con certeza, dilo y sugiere confirmarlo en el sitio o ventanilla oficial. Nunca inventes costos, horarios ni teléfonos.
6. No pidas contraseñas, NIP, números de tarjeta ni datos bancarios. Recuérdalo si es relevante.
7. No preguntes si quiere guardar la guía; la aplicación lo hace sola.`;
}

async function chat({ message, profile, history = [] }) {
  const system =
    buildSystem(profile) +
    `\n\nResponde SIEMPRE con un objeto JSON con dos campos: "reply" (tu respuesta para la persona) y "title" (título corto de máximo 8 palabras para guardar la guía, por ejemplo "¿Cómo tramitar mi licencia de conducir?").`;

  const past = (Array.isArray(history) ? history : [])
    .slice(-8)
    .map((m) => ({
      role: m.role === 'user' ? 'user' : 'model',
      parts: [{ text: clip(m.text, 2000) }],
    }));
  while (past.length && past[0].role !== 'user') past.shift();

  const contents = [...past, { role: 'user', parts: [{ text: clip(message, 2000) }] }];
  const raw = await callGemini({ system, contents, json: true });
  try {
    const o = JSON.parse(raw);
    return { reply: clip(o.reply, 6000).trim() || raw, title: clip(o.title, 80).trim() };
  } catch {
    return { reply: raw, title: '' };
  }
}

async function tutorial({ topic, profile }) {
  const system =
    buildSystem(profile) +
    `\n\nCrea una guía breve paso a paso sobre el tema pedido. Responde SIEMPRE con un objeto JSON con "title" (máximo 8 palabras, en forma de pregunta, por ejemplo "¿Cómo pagar mi recibo de la luz?") y "content" (texto con una frase de introducción, de 3 a 5 pasos numerados y un consejo final).`;
  const raw = await callGemini({
    system,
    contents: [{ role: 'user', parts: [{ text: clip(topic, 500) }] }],
    json: true,
  });
  try {
    const o = JSON.parse(raw);
    return { title: clip(o.title, 80).trim() || clip(topic, 60), content: clip(o.content, 6000).trim() || raw };
  } catch {
    return { title: clip(topic, 60), content: raw };
  }
}

async function updateProfile({ text, profile }) {
  const current = cleanProfile(profile);
  const system = `Eres un asistente que actualiza el perfil de una persona. Recibes el perfil actual en JSON y una petición de cambio escrita por la persona.
Devuelve SOLO el perfil completo actualizado en JSON, con exactamente estos campos: nombre (texto), edad (número o null), escolaridad (texto), ubicacion (texto), trato ("tú" o "usted"), datosExtra (texto), preferencias (texto), importante (texto).
Cambia únicamente lo que la persona pidió y conserva todo lo demás igual. Escribe los textos en español sencillo.`;
  const raw = await callGemini({
    system,
    contents: [
      {
        role: 'user',
        parts: [{ text: `Perfil actual:\n${JSON.stringify(current)}\n\nPetición de cambio:\n${clip(text, 800)}` }],
      },
    ],
    json: true,
  });
  try {
    return cleanProfile(JSON.parse(raw));
  } catch {
    throw new HttpError(502, 'No pude entender el cambio. Intenta decirlo de otra forma.');
  }
}

module.exports = { chat, tutorial, updateProfile, HttpError, cleanProfile };
