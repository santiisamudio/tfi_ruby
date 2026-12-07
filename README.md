# Rubípticos

Sitio web para jugar a crípticos en castellano: acertijos en los que una frase esconde una palabra detrás de un juego de palabras. Trabajo Final Integrador de Taller de Tecnologías de Producción de Software, opción Ruby (Facultad de Informática, UNLP), cursada 2026.

La aplicación tiene tres partes dentro del mismo proyecto Rails:

- **Sitio público** (`/`): el juego, las rachas, la tabla de posiciones y un chatbot que explica las reglas. Los jugadores entran solo con un nombre.
- **Backend de administración** (`/admin`): login con email y contraseña para mantener el catálogo y la configuración del juego.
- **Sincronización**: el catálogo de crípticos se trae por HTTP desde la API JSON de la cátedra.

## Requisitos técnicos

- Linux o macOS. En Windows se usa WSL2 con Ubuntu (ver más abajo).
- Ruby 3.4.13 (está en `.ruby-version`). Rails 8.1.4 se instala con las gemas.
- SQLite 3, con sus librerías de desarrollo.
- Node.js 26.13.0 (está en `.node-version`) y Yarn 1.22, para compilar el CSS (Bootstrap con Sass). El JavaScript usa import maps y no se compila.
- Git.
- Conexión a internet al crear la base, porque los seeds sincronizan el catálogo desde la API.

## Instalación en Linux

En Ubuntu o Debian:

```bash
sudo apt-get update
sudo apt-get install -y git curl build-essential libssl-dev libyaml-dev libffi-dev \
  zlib1g-dev libreadline-dev libsqlite3-dev sqlite3

# Ruby con rbenv
git clone https://github.com/rbenv/rbenv.git ~/.rbenv
git clone https://github.com/rbenv/ruby-build.git ~/.rbenv/plugins/ruby-build
echo 'eval "$(~/.rbenv/bin/rbenv init - bash)"' >> ~/.bashrc
source ~/.bashrc
rbenv install 3.4.13

# Node.js con nvm, y Yarn
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.3/install.sh | bash
source ~/.bashrc
nvm install 26.13.0
npm install -g yarn
```

En macOS, con Homebrew: `brew install rbenv ruby-build libyaml sqlite`, después `rbenv install 3.4.13`, y Node.js y Yarn con nvm como arriba.

## Instalación en Windows (WSL2)

La cátedra da soporte en sistemas tipo *nix, así que en Windows el proyecto corre dentro de Ubuntu con WSL2:

1. Abrir PowerShell como administrador y ejecutar `wsl --install -d Ubuntu-24.04`. Reiniciar si lo pide.
2. Abrir «Ubuntu» desde el menú Inicio y crear el usuario de Linux.
3. Dentro de Ubuntu, seguir los pasos de [Instalación en Linux](#instalación-en-linux).
4. Clonar el repositorio dentro de la carpeta de Linux (por ejemplo, `~/tfi_ruby`) y no en `/mnt/c/...`: desde las carpetas de Windows todo anda mucho más lento.
5. Levantar el proyecto como se explica abajo. La aplicación se abre desde el navegador de Windows en http://localhost:3000.

## Levantar el proyecto

```bash
git clone https://github.com/santiisamudio/tfi_ruby.git
cd tfi_ruby
bin/setup
```

`bin/setup`:

1. Instala las gemas (Rails incluido) y los paquetes de Yarn.
2. Prepara la base de datos. La primera vez la crea, carga el esquema y corre los seeds: usuarios de prueba, puntajes iniciales, catálogo sincronizado y jugadores de prueba.
3. Levanta la aplicación en http://localhost:3000. Se detiene con `Ctrl+C`.

También se puede preparar la base sola con `bin/rails db:setup`, que deja el sistema listo para jugar. Para borrarla y volver a crearla: `bin/rails db:reset`.

## Usuarios de prueba

Los seeds crean estos usuarios para entrar a http://localhost:3000/admin. La contraseña de todos es `1234`.

| Email | Rol |
|---|---|
| `admin@rubipticos.test` | Administrador |
| `admin2@rubipticos.test` | Administrador |
| `editor@rubipticos.test` | Editor de puntajes |

En desarrollo también crean 23 jugadores de prueba con partidas, puntos y rachas (uno de ellos bloqueado), para ver la tabla de posiciones y la gestión de jugadores.

Si la base ya existía, se agregan con `bin/rails db:seed`. Otro administrador se puede crear desde la terminal con `bin/rails admin:create`.

## Probar la sincronización

La URL del catálogo se cambia en **Admin → Configuración**. Por defecto es la de la cátedra: `https://ecorrons.github.io/cryptics-api/v1/cryptics.json`. Sirve cualquier copia de la API publicada por HTTP: la de la cátedra, un fork en GitHub Pages o un servidor local.

Para ver cómo se informan los errores, se puede poner `https://ecorrons.github.io/cryptics-api/v1/cryptics_with_errors.json` y tocar **Sincronizar ahora** en **Admin → Sincronización**. El informe muestra cada críptico rechazado con su id y el motivo.

## Uso diario

```bash
bin/dev
```

Levanta la aplicación y recompila el CSS cada vez que cambia un `.scss`.

Después de bajar cambios del repositorio:

```bash
git pull
bin/setup --skip-server
```

Instala las gemas y paquetes nuevos y aplica las migraciones pendientes.

## Comandos útiles

| Comando | Para qué |
|---|---|
| `bin/dev` | Levanta la aplicación en http://localhost:3000 |
| `bin/rails console` | Consola para probar modelos y consultas |
| `bin/rails db:migrate` | Aplica las migraciones pendientes |
| `bin/rails db:seed` | Carga los datos de `db/seeds.rb` |
| `bin/rails db:setup` | Crea la base, carga el esquema y los seeds |
| `bin/rails db:reset` | Borra la base y la vuelve a crear con los seeds |
| `bin/rails admin:create` | Crea un administrador desde la terminal |
| `bin/rails routes` | Lista las rutas de la aplicación |
| `bin/rails test` | Corre los tests |
| `bin/rubocop` | Revisa el estilo del código |

## Decisiones de diseño

### Estructura

- Un solo proyecto Rails: el sitio público en `/` y el backend en `/admin`, cada uno con su layout.
- La lógica de negocio está en objetos de servicio, en `app/services`, que se llaman con `Clase.call(...)`: `Catalog::Synchronize`, `Catalog::Download`, `Games::Assignment`, `Games::Start`, `Games::Attempt`, `Games::Hint`, `Games::Surrender`, `ScoreCalculator`, `StreakUpdater`, `PointsRanking` y `LeaderboardReset`. Los controladores solo reciben el pedido y responden.
- Interfaz con Bootstrap 5 e interactividad con Hotwire (Turbo y Stimulus), sin frameworks de frontend aparte. Los textos están en español (`config/locales/es.yml` y la gema `rails-i18n`) y la zona horaria es la de Buenos Aires.
- Los listados se paginan de a 20 con la gema `kaminari`.

### Jugadores

- No hay cuentas: al elegir un nombre se crea un jugador con un token (`has_secure_token`), que se guarda en una cookie firmada. Los nombres, puntos, partidas y rachas están en la base.
- El nombre tiene de 3 a 20 caracteres, sin espacios en las puntas (se sacan solos). Es único sin distinguir mayúsculas: se compara con `normalized_name`, que tiene índice único. Si está tomado, se sugiere una variante como `Pedrito_2`.
- «Empezar como otro jugador» borra la cookie, no el jugador: su historial sigue contando en la tabla.
- Un jugador bloqueado no puede jugar ni cambiar el nombre y no aparece en la tabla. Solo puede empezar como otro jugador.
- «Cómo se juega» es el botón flotante del chatbot, presente en todas las páginas.

### Partidas

- La partida se crea al asignar el críptico (`pending`) y el reloj arranca recién al tocar **Jugar** (`started_at`). Los estados son `pending`, `in_progress`, `won`, `lost`, `surrendered` y `expired`.
- El juego usa acciones JSON en `/games`, manejadas con Stimulus. La respuesta y la explicación solo se mandan al navegador cuando la partida terminó.
- La respuesta se compara normalizada (`AnswerNormalizer`): sin tildes, mayúsculas, espacios ni signos. La Ñ se distingue de la N.
- Si se agotan los 5 intentos, la partida queda perdida (`lost`), da 0 puntos y muestra la respuesta. El enunciado no dice qué pasa en ese caso.
- Las pistas se piden en orden, de la 1 a la 4. El tiempo se calcula en el servidor con `started_at` y `finished_at`.

### Puntaje

- `ScoreCalculator` aplica la fórmula del enunciado con `BigDecimal`, para no arrastrar errores de redondeo. El mínimo de un críptico resuelto es 10 puntos.
- Los puntos por tipo (`ScoreType`) y el multiplicador por dificultad (`DifficultySetting`) se editan en **Admin → Puntajes**. Los valores iniciales los cargan los seeds: 100 puntos para todos los tipos y multiplicadores 1, 2 y 3.
- Cada partida guarda sus puntos al terminar, así que un cambio de puntajes no recalcula las partidas ya resueltas.

### Rachas y tabla de posiciones

- La racha cuenta los días con al menos un críptico resuelto (rendirse no cuenta). Vale 0 si el último día con un resuelto es anterior a ayer.
- «Esta semana» cuenta las partidas terminadas desde el lunes a las 00:00. Los empates de puntos se ordenan por menor tiempo promedio y después por nombre. El «% sin pistas» se calcula sobre los crípticos resueltos.
- «Mejores rachas» muestra solo a los jugadores con una racha activa.
- Reiniciar la tabla no borra partidas: guarda una fecha de corte, y la tabla y el listado de jugadores del admin cuentan los puntos desde ahí. También reinicia las rachas de la tabla, pero no la racha personal de **Mi racha**.
- Si el jugador no está entre los primeros 20, su posición aparece al pie de la primera página.

### Críptico del día y compartir

- El críptico del día se elige con un hash SHA-256 de la fecha, entre los crípticos activos que todavía no fueron del día. Así es igual para todos y no cambia durante el día. Cada críptico sale una sola vez como críptico del día, y vale el doble.
- Solo se juega en su fecha: al día siguiente, la partida que quedó abierta vence (`expired`).
- Compartir arma un texto para WhatsApp con el resultado, los puntos, los intentos, las pistas y el tiempo, sin la respuesta.

### Backend y permisos

- El login usa el generador de autenticación de Rails 8. Hay dos roles: administrador y editor de puntajes.
- Los permisos se controlan en cada controlador con `before_action` (`require_admin` y `require_admin_or_editor`), así que escribir la URL a mano no saltea el control.
- El primer administrador se crea con los seeds o con `bin/rails admin:create`. No hay registro público.
- Un administrador no puede desactivarse ni cambiarse el rol a sí mismo, y el modelo exige que siempre quede al menos un administrador activo.
- La «Configuración» del enunciado quedó en dos pantallas: **Configuración** (URL del catálogo y texto de bienvenida, solo administradores) y **Puntajes** (puntos y multiplicadores, administradores y editores), porque el editor puede ver los puntajes pero no lo demás.
- El texto de bienvenida se muestra en la página de inicio.
- En **Crípticos**, el filtro «origen» busca por autor, y las estadísticas cuentan solo las partidas que arrancaron.

### Sincronización

- `Catalog::Download` hace el GET a la URL configurada, con timeout de 10 segundos, y valida que el JSON tenga el formato del catálogo. `Catalog::Synchronize` aplica las reglas del enunciado dentro de una transacción.
- Informa «Sin cambios» si la versión y la URL son las mismas que en la última sincronización exitosa. Cambiar la URL vuelve a sincronizar.
- Si un id aparece repetido, se rechazan todas sus entradas. Si todas las entradas son inválidas, no se desactiva ningún críptico.
- Un críptico que viene en la fuente queda activo, aunque se haya desactivado a mano.
- Cada sincronización queda registrada en `CatalogSync`, con la fecha, el administrador, la versión, los contadores y el detalle de los errores. Los seeds usan el mismo sincronizador.

### Validaciones

- Están en los modelos y también en la base, con `NOT NULL`, índices únicos y restricciones `CHECK`, para que los datos no queden inválidos aunque se saltee el modelo.
- Un críptico valida, además de los campos obligatorios: que la enumeración coincida con el largo de la respuesta, que cada definición, indicador y material aparezca en el enunciado, que la doble definición tenga 2 definiciones, y que el material forme la respuesta en los tipos oculta, anagrama, iniciales y finales.

### Chatbot

- Es un chatbot guiado, sin inteligencia artificial. Los nodos están en `config/chatbot.yml`, cada uno con su mensaje y sus botones.
- Se abre desde el botón flotante en cualquier página. Cada botón trae el siguiente nodo con Turbo Streams, y el estado vive en el navegador, no en la cookie del jugador.
- El ejemplo del chatbot no es un críptico del catálogo, para no regalar respuestas.

### Tests

- Tests de modelos, servicios (puntaje, sincronización, partidas) y controladores con Minitest. Se corren con `bin/rails test`.
