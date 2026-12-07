# Rubípticos

Sitio web para jugar a crípticos en castellano: acertijos en los que una frase esconde una palabra detrás de un juego de palabras. Trabajo Final Integrador de Taller de Tecnologías de Producción de Software, opción Ruby (Facultad de Informática, UNLP), cursada 2026.

La aplicación tiene dos partes dentro del mismo proyecto Rails:

- **Sitio público** (`/`): el juego, las rachas, la tabla de posiciones y un chatbot que explica las reglas. Los jugadores entran solo con un nombre.
- **Backend de administración** (`/admin`): login con email y contraseña para mantener el catálogo y la configuración del juego.

El catálogo de crípticos se sincroniza desde una API JSON.

## Requisitos

- Ruby 3.4.13
- Node.js 26.13.0 y Yarn 1.22
- Git


## Clonar y levantar el proyecto

```bash
git clone https://github.com/santiisamudio/tfi_ruby.git
cd tfi_ruby
bin/setup
```

`bin/setup` instala las gemas (Rails incluido) y los paquetes de Yarn, prepara la base de datos y levanta la aplicación en http://localhost:3000. Se detiene con `Ctrl+C`.

## Usuarios de prueba

Los seeds crean estos usuarios para entrar a http://localhost:3000/admin. La contraseña de todos es `1234`.

| Email | Rol |
|---|---|
| `admin@rubipticos.test` | Administrador |
| `admin2@rubipticos.test` | Administrador |
| `editor@rubipticos.test` | Editor de puntajes |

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
| `bin/rails routes` | Lista las rutas de la aplicación |
| `bin/rails test` | Corre los tests |
| `bin/rubocop` | Revisa el estilo del código |

## Decisiones de diseño


### Partida

- La partida se guarda al asignar el críptico y el reloj arranca al tocar Jugar: si se recarga la página, el críptico es el mismo.
- Cada jugador tiene una sola partida abierta. Para cambiar de dificultad o jugar el críptico del día, primero tiene que terminarla.
- Un críptico cuenta como jugado cuando se toca Jugar.
- Al quinto intento fallido la partida se pierde: da 0 puntos y muestra la respuesta. Una respuesta sin letras no gasta intento.
- Si se desactiva un críptico, a mano o al sincronizar, sus partidas sin terminar se anulan. Las terminadas conservan sus puntos.

### Críptico del día

- Se elige con un hash SHA-256 de la fecha entre los crípticos activos que todavía no fueron del día, y queda guardado la primera vez que se pide. No se repite: cuando se usaron todos, se avisa que no quedan.
- Vale el doble del resultado final, así que da como mínimo 20 puntos.
- Solo se juega en su fecha: a medianoche, si quedó abierto, vence con 0 puntos.
- Si ya se jugó como partida normal, no se puede jugar como diario.

### Rachas y tabla de posiciones

- La racha cuenta los días con al menos un críptico ganado: rendirse o perder no suman. Se corta si el último fue antes de ayer.
- «Esta semana» va desde el lunes a las 00:00. Si hay empate de puntos y de tiempo promedio, se ordena por nombre.
- Reiniciar la tabla no borra partidas: guarda una fecha de corte. La racha de la tabla vuelve a 0, pero la de «Mi racha» no.

### Backend

- La «Configuración» del enunciado quedó en dos pantallas: Configuración (URL y texto de bienvenida) y Puntajes. 
- Un administrador no puede desactivarse ni cambiarse el rol a sí mismo, y siempre queda al menos uno activo.
- No hay recuperación de contraseña: si alguien la olvida, otro administrador se la cambia.
- En Crípticos, el filtro «origen» busca por autor.

### Sincronización

- «Sin cambios» compara la versión y también la URL, así que cambiar la URL vuelve a sincronizar.
- Una entrada sin id se saltea y se informa con su posición. Si un id aparece repetido, se rechazan todas sus entradas.
- Un críptico que viene con datos inválidos conserva su versión anterior. Si ninguna entrada es válida, no se desactiva nada.
- Un críptico desactivado a mano se vuelve a activar si viene en la fuente.

### Chatbot

- Los nodos están en `config/chatbot.yml`, versionados con el código, y no se editan desde el admin.


