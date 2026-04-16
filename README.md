# ⬡ BookDork — Buscador de Libros

> Motor de búsqueda de libros usando **Google Dorks + Meilisearch**.  
> Solo libros. Dark mode anti-fatiga. HTTP/3 listo.

---

## 📁 Estructura del Proyecto

```
bookdork/
├── frontend/                 ← Interfaz web (HTML/CSS/JS puro)
│   ├── index.html            ← Entrada principal
│   ├── css/
│   │   ├── variables.css     ← Design tokens (colores, tipografía, espaciado)
│   │   ├── reset.css         ← Reset moderno + estilos base
│   │   ├── layout.css        ← Header, hero, secciones, footer
│   │   ├── components.css    ← Formulario, tarjetas, chips, botones
│   │   ├── animations.css    ← Keyframes y animaciones
│   │   └── responsive.css    ← Media queries
│   └── js/
│       ├── utils.js          ← Sanitización, debounce, helpers (seguridad)
│       ├── dork.js           ← Constructor de Google Dorks (cliente)
│       ├── search.js         ← Lógica de búsqueda, API calls, paginación
│       ├── ui.js             ← Interacciones UI, teclado, accesibilidad
│       └── canvas-bg.js      ← Fondo animado con partículas
│
├── backend/                  ← Servidor Python (FastAPI + HTTP/3)
│   ├── main.py               ← Punto de entrada, Hypercorn HTTP/3
│   ├── requirements.txt      ← Dependencias Python
│   ├── config/
│   │   └── settings.py       ← Configuración via variables de entorno
│   ├── api/
│   │   └── search_router.py  ← Endpoints /search y /suggest (validación)
│   ├── search/
│   │   ├── meili_client.py   ← Cliente Meilisearch: fuzzy, filtros, suggest
│   │   └── dork_builder.py   ← Constructor de Google Dorks (servidor)
│   └── security/
│       └── middleware.py     ← Cabeceras HTTP, nonce CSP, HSTS
│
├── scripts/
│   ├── dev.sh                ← Inicio rápido en desarrollo
│   └── seed_index.py        ← Poblar Meilisearch con datos de ejemplo
│
├── .env.example              ← Variables de entorno (plantilla)
└── README.md
```

---

## 🚀 Inicio Rápido (Desarrollo)

### 1. Clonar y configurar

```bash
git clone https://github.com/tu-usuario/bookdork.git
cd bookdork
cp .env.example .env
# Edita .env con tus valores
```

### 2. Iniciar Meilisearch

```bash
# Con Docker (recomendado):
docker run -d \
  --name meilisearch \
  -p 7700:7700 \
  -e MEILI_MASTER_KEY="tu_clave_secreta" \
  getmeili/meilisearch:latest
```

### 3. Instalar dependencias Python

```bash
python3 -m venv .venv
source .venv/bin/activate   # Windows: .venv\Scripts\activate
pip install -r backend/requirements.txt
```

### 4. Poblar el índice con datos de ejemplo

```bash
python scripts/seed_index.py
```

### 5. Iniciar el servidor

```bash
# Desarrollo (HTTP/1.1, auto-reload):
bash scripts/dev.sh

# Producción (HTTP/3 + QUIC):
python backend/main.py
```

---

## 🔒 Seguridad

| Capa | Medida |
|------|--------|
| Frontend | CSP con nonce por petición, SRI |
| Transporte | HTTPS obligatorio, HSTS, HTTP/3 |
| Inputs | Sanitización en cliente Y servidor (Pydantic) |
| Rate limiting | slowapi: 30 búsquedas/min por IP |
| Headers | X-Frame-Options, X-Content-Type-Options, Referrer-Policy |
| Meilisearch | API key de solo lectura para consultas |
| Google Dorks | Whitelist de operadores; el usuario no inyecta operadores raw |

---

## ⚡ HTTP/3

El servidor usa **Hypercorn** con soporte nativo de QUIC/HTTP3.  
Requiere certificados TLS válidos (Let's Encrypt recomendado).

```bash
# Generar certificados con Certbot:
certbot certonly --standalone -d bookdork.com
```

La cabecera `Alt-Svc` anuncia soporte HTTP/3 a los navegadores compatibles.

---

## 🔍 Cómo funciona la búsqueda

1. **Usuario escribe** → Meilisearch sugiere títulos con corrección de typos
2. **Al buscar** → `dork_builder.py` construye la consulta Google Dork:
   ```
   filetype:pdf (site:archive.org OR site:gutenberg.org OR …)
   intitle:(book OR ebook OR libro) intitle:"el principito"
   after:2000-01-01 -inurl:(login OR cart OR signup) -site:youtube.com
   ```
3. **Meilisearch** devuelve resultados del índice local con fuzzy matching
4. **El Dork** se muestra al usuario para que pueda abrirlo en Google

---

## 📄 Licencia

MIT — Úsalo responsablemente. BookDork no aloja archivos protegidos por derechos de autor.
