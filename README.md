# FrankenPHP 8.4 + Docker (Entorno de desarrollo)

Entorno **listo para PHP 8.4** con **FrankenPHP (Caddy)**, **HTTPS local** y un set de **extensiones comunes**. Ideal para empezar simple (public/index.php) y luego escalar a frameworks como Laravel o Symfony.

---

## 📦 Requisitos
- Docker Desktop (con backend WSL2 en Windows, contenedores Linux).
- Carpeta del proyecto con:
  ```text
  base/
  ├─ public/
  │  └─ index.php
  ├─ Dockerfile
  ├─ compose.yaml
  ├─ Caddyfile (opcional)
  └─ README.md  ← este archivo
  ```

---

## 🚀 Arranque rápido

1) **Levantar el entorno**
```bash
docker compose up --build -d
```

2) **Apagarlo**
```bash
docker compose down
```

3) **Ver logs**
```bash
docker compose logs -f
```

4) **Entrar al contenedor**
```bash
docker compose exec php sh
```

5) **Acceso web**
- HTTP → http://localhost:8080  
- HTTPS → https://localhost:8443  *(la primera vez verás aviso; puedes confiar el certificado para quitarlo)*

> **Importante:** No uses `docker compose down -v` a menos que quieras **regenerar** el certificado local. Ese flag borra volúmenes (incluye `caddy_data`).

---

## 🔐 Certificado HTTPS local (Caddy)

Caddy genera un **certificado local** y lo guarda en el volumen `caddy_data`. Solo necesitas **instalarlo una vez** en tu sistema para ver candado verde.

**Copiar el certificado (root CA) desde el contenedor al host:**
```bash
docker cp base-php-1:/data/caddy/pki/authorities/local/root.crt .
```

**Instalar en Windows (PowerShell como Administrador):**
```powershell
certutil -addstore -f "Root" .\root.crt
```

**Instalar en Linux/macOS:**
```bash
sudo cp root.crt /usr/local/share/ca-certificates/
sudo update-ca-certificates
```

**Persistencia del certificado**
- ✅ `docker compose down` / `up` → el certificado **se mantiene** (no hagas `-v`).  
- ❌ `docker compose down -v` → borra el CA local → tendrás que volver a copiar/instalar `root.crt`.

---

## 🧩 Extensiones PHP incluidas

Instaladas vía `install-php-extensions`:

```
bcmath, bz2, calendar, exif, gd, intl, mbstring, opcache,
pcntl, pdo_mysql, pdo_pgsql, redis, soap, sockets, zip
```

**Verificar:**
```bash
docker compose exec php php -m
```

---

## 🧪 Verificaciones rápidas

**¿Responde HTTPS?**
```bash
curl -kI https://localhost:8443
# Esperado: HTTP/1.1 200 OK
```Este sitio web no puede proporcionar una conexión segura
localhost ha enviado una respuesta no válida.
ERR_SSL_PROTOCOL_ERROR

**¿Hay redirección HTTP → HTTPS?**
```bash
curl -I http://localhost:8080
# Esperado: 301 (Location: https://localhost/...) – entra directo por 8443
```

**¿El docroot tiene el index?**
```bash
docker compose exec php sh -lc "ls -la /app/public && php -v"
```

---

## 🛠️ Aliases/Atajos útiles (cuando uses Laravel u otros)

> Son opcionales; facilitan comandos dentro del contenedor sin teclear `docker compose exec php` cada vez.

### PowerShell (agrega a tu $PROFILE)
```powershell
function dphp { docker compose exec php php $args }
function dcmp { docker compose exec php composer $args }
function art  { docker compose exec php php artisan $args }
```

Ejemplos:
```powershell
dcmp --version
dphp -v
art tinker
```

### Bash / Git Bash / WSL (agrega a ~/.bashrc o ~/.zshrc)
```bash
alias dphp='docker compose exec php php'
alias dcmp='docker compose exec php composer'
alias art='docker compose exec php php artisan'
```

Ejemplos:
```bash
dcmp --version
dphp -v
art migrate
```

---

## 🧹 Limpieza y “resets”

**Reset suave (conserva certificados):**
```bash
docker compose down
docker volume rm base_caddy_config   # solo si Caddy guardó una config "autosave" problemática
docker compose up --build -d
```

**Borrar TODO (incluye certificado):**
```bash
docker compose down -v
docker system prune -a
# Luego vuelve a copiar/instalar root.crt como se indica arriba
```

---

## 📄 Snippets clave

**compose.yaml (resumen)**
```yaml
services:
  php:
    build:
      context: .
      dockerfile: Dockerfile
    ports:
      - "8080:80"
      - "8443:443"
      - "8443:443/udp"
    environment:
      SERVER_NAME: "localhost"
      SERVER_ROOT: "/app/public"
    volumes:
      - ./public:/app/public
      - caddy_data:/data
      - caddy_config:/config
    tty: true

volumes:
  caddy_data:
  caddy_config:
```

**Dockerfile (resumen)**
```dockerfile
FROM dunglas/frankenphp:1-php8.4-bookworm

RUN install-php-extensions \
    bcmath bz2 calendar exif gd intl mbstring opcache \
    pcntl pdo_mysql pdo_pgsql redis soap sockets zip

# (opcional) Composer dentro del contenedor
# RUN apt-get update && apt-get install -y git unzip curl \
#  && curl -sS https://getcomposer.org/installer | php -- --install-dir=/usr/local/bin --filename=composer \
#  && apt-get clean && rm -rf /var/lib/apt/lists/*

WORKDIR /app/public
```

**Caddyfile opcional (si lo usas)**
```caddyfile
:80 {
	redir https://localhost:8443{uri}
}

:443 {
	tls internal
	root * /app/public
	php_server
	encode zstd gzip
	file_server
}
```

**public/index.php**
```php
<?php
phpinfo();
```

---

## 🧰 Consejos y problemas comunes

- **404 en /** → Asegúrate de que `SERVER_ROOT=/app/public` (o monta tu Caddyfile).
- **No veo mis archivos** → Comparte la unidad (Docker Desktop → Settings → Resources → File sharing).
- **Redirección rara a 443** → Entra directo por `https://localhost:8443` o monta el Caddyfile de ejemplo.
- **Cert “no seguro”** → Copia/instala `root.crt` y **no** borres `caddy_data`.
- **CRLF vs LF** → En archivos como `Caddyfile`, usa finales de línea **LF**.

---

¡Listo! Tu entorno de desarrollo está **documentado y reproducible**.  
Cuando quieras, añade una sección “Instalar Laravel en este stack” y seguimos paso a paso 😉
