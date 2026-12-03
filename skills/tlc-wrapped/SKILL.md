---
name: tlc-wrapped
description: >
  Genera el Wrapped anual de The Learning Curve: entrevista al usuario para
  recopilar sus estadísticas del año (posts, notas, vistas, suscriptores, top
  posts, nota viral), produce un HTML de 10 slides con la paleta TLC y exporta
  un GIF animado listo para compartir. Usa cuando el usuario diga "genera el
  wrapped", "wrapped del año", "resumen anual" o similar en el contexto de TLC
  o cualquier newsletter de Substack.
---

# tlc-wrapped

Genera el **Wrapped anual** de The Learning Curve: 10 slides estilo Spotify Wrapped
con la paleta visual de TLC, exportadas a PDF y GIF animado (2 s/slide).

---

## Paso 1 — Entrevista al usuario

Antes de generar nada, recoge los datos en **una sola ronda de preguntas**.
Presenta todas juntas, no una a una:

```
Para generar tu Wrapped necesito estos datos. Los que no recuerdes déjalos en blanco y los estimo:

AÑO: (ej. 2026)

POSTS
- Total publicados:
- Newsletters:
- Podcasts:

NOTAS SUBSTACK
- Total notas publicadas:
- Likes totales:
- Restacks totales:
- Comentarios totales:
- Mes con más notas (y cuántas):

AUDIENCIA
- Suscriptores a principios del año:
- Suscriptores a final del año:

LECTURAS
- Views totales del año:
- Open rate medio (%):
- Emails enviados (si lo sabes):

TOP POSTS (título, fecha aproximada, views y open rate de los 3-5 mejores)

NOTA MÁS VIRAL (texto de la nota o descripción + likes/comentarios)

MEJOR HORA DE PUBLICACIÓN (si lo sabes):

OUTPUT
- Slug del archivo (ej. wrapped-2026):
- Carpeta de destino (ej. /home/developer/proyectos/tlc/content):
```

Si el usuario da acceso a Supabase con la anon key, consulta directamente
las tablas `posts`, `post_stats`, `notes` y `users` para sacar los datos reales
(ver referencia de queries al final de este SKILL).

---

## Paso 2 — Genera el HTML

### Referencia de estilo OBLIGATORIA

Antes de escribir una sola línea, lee el archivo de referencia:
`/home/developer/proyectos/tlc/content/proactive-agent-engineering.html`

Ese HTML es el patrón exacto a seguir. No improvises estructura ni componentes.

### Paleta (no cambiar)

| Token | Valor |
|---|---|
| Fondo slide | `rgb(246,244,240)` crema |
| Naranja | `rgb(255,106,0)` |
| Negro | `rgb(20,20,20)` |
| Gris muted | `rgb(107,101,92)` |
| Naranja pálido (card) | `rgb(255,219,204)` con borde `rgb(255,106,0)` |
| Texto en naranja pálido | `rgb(107,101,92)` |
| Fondo exterior body | `#c9c3b8` |

### CSS y JS (copiar tal cual del archivo de referencia)

```html
<style>
*, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }
body { background: #c9c3b8; -webkit-print-color-adjust: exact; print-color-adjust: exact; }
.hint { text-align: center; padding: 10px; font-family: 'Montserrat', sans-serif; font-size: 12px; color: #6b655c; }
.slide-page { display: flex; justify-content: center; align-items: flex-start; padding: 10px 0; overflow: hidden; }
.slide { width: 1920px; height: 1080px; position: relative; background: rgb(246,244,240); overflow: hidden; transform-origin: top center; flex-shrink: 0; }
@media print {
  html, body { margin: 0; padding: 0; background: rgb(246,244,240); }
  .hint { display: none; }
  .slide-page { display: contents; }
  .slide { display: block; transform: none !important; width: 1920px !important; height: 1080px !important; overflow: hidden; page-break-after: always; break-after: page; }
}
@page { size: 1920px 1080px; margin: 0; }
</style>
```

```html
<script>
(function () {
  function scale() {
    var s = (window.innerWidth - 24) / 1920;
    document.querySelectorAll('.slide').forEach(function (sl) { sl.style.transform = 'scale(' + s + ')'; });
    document.querySelectorAll('.slide-page').forEach(function (pg) { pg.style.height = Math.ceil(1080 * s + 20) + 'px'; });
  }
  window.addEventListener('resize', scale);
  scale();
})();
</script>
```

### Tipografía y padding (igual que referencia)

| Elemento | Familia | Tamaño | Peso |
|---|---|---|---|
| Eyebrow | `'Caveat', cursive` | 48–56px | 700 |
| H1 portada | `'Montserrat', sans-serif` | ≤160px | 900 |
| H2 interior | `'Montserrat', sans-serif` | 72–80px | 900 |
| Body | `'Montserrat', sans-serif` | 26–34px | 500–600 |
| Stat grande | `'Montserrat', sans-serif` | 96–200px | 900 |
| Footer | `'Montserrat', sans-serif` | 26px | 700 |

- Portada: `padding: 128px 160px`
- Interior: `padding: 96px 160px 120px`

### Reglas críticas para evitar texto cortado

- La portada usa **fondo negro** (`background:rgb(20,20,20)` en el div `.slide`).  
  El texto grande va dentro del padding — NUNCA `font-size` mayor a `160px` para titulares.
- Verifica mentalmente: si el texto tiene N caracteres × tamaño × ~0.65 > 1600px (ancho útil), reduce el tamaño.
- Usa `line-height: 0.9–1.0` para titulares multi-línea grandes.

### Estructura de 10 slides

| # | Slide | Contenido clave |
|---|---|---|
| 1 | **Portada** | Fondo negro · Caveat eyebrow "the learning curve · AÑO" · H1 "Wrapped" (naranja en "ped") · barra naranja · subtítulo |
| 2 | **El año en números** | Grid 2×2: posts (card negra), notas (card naranja pálido), views (card blanca), emails (card blanca) |
| 3 | **Crecimiento** | Número "+X%" grande en naranja · flecha inicio→fin suscriptores · barras mensuales con degradado naranja |
| 4 | **Post estrella** | Título completo del #1 · barra naranja · stats en columnas separadas por divisores verticales |
| 5 | **Top 5** | Tabla con `grid-template-columns: 60px 1fr 140px 100px` · fade de naranja a gris por puesto |
| 6 | **Newsletter vs Podcast** | SVG con dos cards (negra / blanca+borde) · barras de porcentaje inline |
| 7 | **Las notas** | Número 2.296 grande · pills de engagement · heatmap de barras mensuales |
| 8 | **Nota viral** | Quote grande con comillas `rgb(255,182,130)` · stats en columnas · sin tarjeta extra |
| 9 | **Qué funciona** | Card negra con open rate + gauge · tabla de temas con barras |
| 10 | **Cierre** | 3 lecciones (estilo slide 10 de referencia) + CTA derecha con año siguiente |

Usa el archivo en `/home/developer/proyectos/tlc/content/tlc-wrapped-2026.html`
como ejemplo concreto de cada uno de estos slides ya implementados.

---

## Paso 3 — Exporta el GIF

Una vez generado el HTML, ejecuta el script de exportación:

```bash
bash /home/developer/proyectos/tlc/skills/tlc-wrapped/scripts/html-to-gif.sh \
  <ruta/al/wrapped.html> \
  <ruta/al/wrapped.gif> \
  0.5
```

El script hace automáticamente:
1. Chromium headless → PDF (1920×1080 por página)
2. pdftoppm 100 dpi → PNG por slide
3. ffmpeg palettegen → paleta óptima de 256 colores desde todos los frames
4. ffmpeg paletteuse → GIF 960×540 · 2 s/slide · loop infinito

Dependencias necesarias: `chromium` (snap), `pdftoppm` (poppler-utils), `ffmpeg`, `bc`.

---

## Referencia — Queries Supabase (si hay acceso)

Si el usuario proporciona `SUPABASE_URL` y `SUPABASE_ANON_KEY` (o hay acceso via MCP),
instala el MCP de Supabase con la URL del proyecto y ejecuta estas queries SQL:

```sql
-- ID del usuario
SELECT id, name, substack_url FROM users WHERE email = '<email>';

-- Stats de posts del año
SELECT
  COUNT(*) as total_posts,
  COUNT(CASE WHEN type='newsletter' THEN 1 END) as newsletters,
  COUNT(CASE WHEN type='podcast' THEN 1 END) as podcasts,
  SUM(ps.views) as total_views,
  SUM(ps.sent) as total_sent,
  AVG(ps.open_rate) as avg_open_rate
FROM posts p
JOIN post_stats ps ON ps.post_id = p.id
WHERE p.user_id = '<user_id>'
  AND EXTRACT(YEAR FROM p.post_date) = <año>;

-- Top posts por views
SELECT p.title, p.type, p.post_date,
  ps.views, ps.open_rate, ps.shares, ps.engagement_rate
FROM posts p JOIN post_stats ps ON ps.post_id = p.id
WHERE p.user_id = '<user_id>'
  AND EXTRACT(YEAR FROM p.post_date) = <año>
ORDER BY ps.views DESC LIMIT 5;

-- Stats de notas del año
SELECT
  COUNT(*) as total_notes,
  SUM(likes_count) as total_likes,
  SUM(restacks_count) as total_restacks,
  SUM(comments_count) as total_comments
FROM notes
WHERE user_id = '<user_id>'
  AND EXTRACT(YEAR FROM created_at) = <año>;

-- Notas por mes
SELECT EXTRACT(MONTH FROM created_at) as month, COUNT(*) as notes_count
FROM notes
WHERE user_id = '<user_id>'
  AND EXTRACT(YEAR FROM created_at) = <año>
GROUP BY month ORDER BY month;

-- Nota más viral
SELECT body, likes_count, comments_count, restacks_count,
  (likes_count + restacks_count*2 + comments_count*3) as score
FROM notes
WHERE user_id = '<user_id>'
  AND EXTRACT(YEAR FROM created_at) = <año>
ORDER BY score DESC LIMIT 1;

-- Crecimiento de suscriptores (aproximado por sent en posts)
SELECT EXTRACT(MONTH FROM p.post_date) as month, AVG(ps.sent) as avg_sent
FROM posts p JOIN post_stats ps ON ps.post_id = p.id
WHERE p.user_id = '<user_id>'
  AND EXTRACT(YEAR FROM p.post_date) = <año>
GROUP BY month ORDER BY month;
```

---

## Output esperado

```
content/
  <slug>.html   ← slides editables
  <slug>.pdf    ← PDF exportado por chromium (copia de seguridad)
  <slug>.gif    ← GIF animado listo para compartir
```

Informa al usuario de los tres archivos generados y su tamaño.
