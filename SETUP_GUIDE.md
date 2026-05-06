# Servidor de Medios — Guía de Configuración

## Stack
| Servicio | Puerto | Función |
|----------|--------|---------|
| Jellyfin | 8096 | Servidor de medios |
| Radarr | 7878 | Películas automáticas |
| Sonarr | 8989 | Series automáticas |
| Prowlarr | 9696 | Indexadores/trackers |
| qBittorrent | 8080 | Cliente torrent |
| Bazarr | 6767 | Subtítulos automáticos |
| Jellyseerr | 5055 | UI para pedir contenido |

---

## 1. Preparar Mac Mini

```bash
# Obtener PUID y PGID
id -u   # copia este número → PUID en .env
id -g   # copia este número → PGID en .env

# Editar .env con los valores correctos
nano .env

# Crear directorios y levantar
bash setup.sh
docker compose up -d
```

---

## 2. Configurar Prowlarr (indexadores)
> http://localhost:9696

1. Ve a **Indexers → Add Indexer**
2. Agrega trackers con contenido en español latino:
   - **MejorTorrent** — películas/series ES-LA
   - **DivxTotal** — películas ES
   - **EliteTorrent** — series/películas ES-LA
   - **Nyaa** (opcional, anime)
   - **1337x** — internacional
   - **RARGB mirror** — internacional
3. En **Settings → Apps**, conecta Radarr y Sonarr con sus API keys

---

## 3. Configurar qBittorrent
> http://localhost:8080  
> Usuario: `admin` / Contraseña: ver logs con `docker logs qbittorrent`

1. Ve a **Settings → Downloads**
2. **Default save path**: `/data/torrents/complete`
3. **Keep incomplete torrents**: `/data/torrents`
4. En **Settings → BitTorrent**:
   - Seed ratio limit: `0` (no seedear para ahorrar espacio)

---

## 4. Configurar Radarr (películas)
> http://localhost:7878

### Download Client
1. **Settings → Download Clients → Add**
2. Tipo: **qBittorrent**
3. Host: `qbittorrent`, Port: `8080`
4. Category: `movies`

### Calidad para 1 TB
1. **Settings → Quality → Quality Definitions**
2. Perfil recomendado para 1 TB:
   - Crear perfil **"1080p-720p Latino"**
   - Resoluciones: **1080p WEB-DL, 720p WEB-DL, 720p BluRay**
   - Max size: **8 GB** por película (suficiente para 1080p decente)

### Idioma preferido
1. **Settings → Profiles**
2. Language: **Spanish** (español latino primero, luego cualquier otro)

### Root Folder
- `/data/media/movies`

---

## 5. Configurar Sonarr (series)
> http://localhost:8989

### Download Client
- Igual que Radarr pero category: `shows`

### Calidad para series
1. **Settings → Quality**
2. Perfil **"720p Latino"**:
   - **720p WEB-DL** primero (menos espacio que 1080p en series largas)
   - Max size: **2 GB** por episodio

### Idioma preferido
- **Spanish** → fallback **English**

### Root Folder
- `/data/media/shows`

---

## 6. Configurar Bazarr (subtítulos)
> http://localhost:6767

1. **Settings → Languages**
2. Language profile: `Spanish (Latin America)`, `Spanish`, `English`
3. **Settings → Providers** — agrega:
   - **OpenSubtitles** (cuenta gratuita)
   - **Subdivx** — excelente para español latino
   - **Subscene**
4. Conecta Radarr y Sonarr en **Settings → Sonarr** y **Settings → Radarr**

---

## 7. Configurar Jellyfin
> http://localhost:8096

1. Setup inicial → agrega bibliotecas:
   - **Movies** → `/data/movies`
   - **TV Shows** → `/data/shows`
2. **Dashboard → Libraries → Edit → Metadata**:
   - Metadata language: **Spanish**
   - Providers: TMDB, TVDB (portadas + descripciones automáticas)

---

## 8. Configurar Jellyseerr (pedir contenido)
> http://localhost:5055

1. Conecta con Jellyfin
2. Conecta Radarr y Sonarr
3. Comparte URL con quien quiera pedir películas/series

---

## Estimación de espacio (1 TB)

| Tipo | Calidad | Tamaño aprox |
|------|---------|--------------|
| Película 1080p WEB-DL | alta | 4–8 GB |
| Película 720p WEB-DL | media | 1.5–3 GB |
| Serie 720p (temporada 20 ep) | media | 8–15 GB |

**Con 1 TB** puedes tener ~80 películas 1080p **o** ~150 películas 720p, o una mezcla.

**Recomendación**: usa 720p para series (son muchos episodios) y 1080p para películas.

---

## Comandos útiles

```bash
# Ver logs de todos
docker compose logs -f

# Reiniciar un servicio
docker compose restart radarr

# Ver estado
docker compose ps

# Parar todo
docker compose down

# Actualizar imágenes
docker compose pull && docker compose up -d
```

---

## Acceso desde la red local

Reemplaza `localhost` con la IP del Mac Mini:
```bash
# En Mac Mini, ver IP:
ipconfig getifaddr en0
```

Ejemplo: `http://192.168.1.X:8096`
