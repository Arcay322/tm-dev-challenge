# Supuestos y recortes

Este archivo es parte de la entrega, no un anexo. Escríbelo mientras trabajas,
no al final: al final no te va a dar tiempo.

## Lo que asumí

Una línea por decisión que tuviste que tomar porque el requisito no la definía.
Formato libre; el contenido importa más que la forma.

- **R-02:** El armazón base ya traía gravedad, movimiento horizontal, salto desde suelo, dos plataformas a distinta altura y reinicio al caer por debajo de `alto + 200`, pero el suelo cubría todo el ancho (`m.ancho`) y los bordes bloqueaban la salida, haciendo imposible caerse jugando. Recorté el suelo en 200 px por la derecha (`m.ancho - 200`) para crear un foso jugable y agregué un test que verifica la caída real y el retorno al inicio.
- **R-13:** Usé un fichero de datos puro en Lua (`data/niveles.lua`) con 3 niveles distintos (sin parser externo ni dependencias para mantener `love . --test` rápido y headless). El nivel 1 conserva la geometría base; los niveles 2 y 3 mantienen saltos verticales ≤ 85 px (el salto alcanza ~107 px). Para probar/jugar los niveles en vivo sin chocar con las teclas del panel (`1-9`, `C`, `E`, `R`, `F5`, `TAB`), añadí la tecla `N` (cambio cíclico 1→2→3→1) e indicador arriba a la izquierda.
- **R-20:** El doble salto usa detección de flanco de subida (`saltoPrevio`) para que mantener pulsado espacio no dispare el segundo salto accidentalmente, y aplica el mismo impulso vertical (`IMPULSO = 620`). Visualmente se oscurece sutilmente el tono del personaje cuando está en el aire sin salto aéreo disponible (sin partículas). *(El supuesto inicial de permitir 1 salto aéreo al caer de un borde sin saltar fue reemplazado por R-23.)*
- **R-23:** Reemplaza el supuesto anterior de R-20 sobre caer desde un borde: `dobleSaltoDisponible` arranca en `false`, solo pasa a `true` al ejecutar el primer salto estando apoyado (`enSuelo == true`), y vuelve a `false` al usar el doble salto, aterrizar o reiniciar. Caerse caminando de una plataforma o borde no habilita salto en el aire.
- **R-93:** Conflicto de teclas `1-9` con el panel de requisitos del reto (que usa `1-9` para copiar requisitos al portapapeles). Resolución: cuando el panel está visible en modo `--run`, `1-9` sigue copiando requisitos para no romper la infraestructura y `N` cambia de nivel; cuando el panel está oculto con `TAB` o en ejecución normal (`love .` sin partida), `1-9` (y teclado numérico) salta directo al nivel correspondiente. `cargarNivel(n)` ignora índices fuera de rango (`0`, `4-9`) devolviendo `false` sin alterar el estado actual.
- **R-26:** Cámara horizontal en `src/motor.lua` con zona muerta (`±80 px` respecto al centro de pantalla) para evitar temblor al cambiar de dirección, y suavizado exponencial independiente de FPS (`1 - math.exp(-8 * dt)`) acotado a `[0, anchoMundo - ancho]`. Al reiniciar o cambiar de nivel se reubica directo en el jugador.
- **R-82:** Reemplaza los 3 niveles de R-13 por **1 solo nivel de demo** cargado desde `data/niveles.lua` (conservando la arquitectura de datos de R-13). El nivel único mantiene la geometría inicial (suelo, 2 plataformas base y foso jugable) y se extiende a `anchoMundo = 1600` tras el foso para que el doble salto (R-20/R-23) y la cámara suave (R-26) sigan luciéndose en una sola partida. `cargarNivel(2..9)` sigue ignorando índices fuera de rango de forma segura.

## Lo que dejé fuera, y por qué

Lo mismo, para lo que no hiciste. Dejar algo fuera con el motivo escrito puntúa
más que entregarlo a medias.

- **R-13 (recorte y cambio por R-82):** Sin menú selector ni editor de niveles; los niveles 2 y 3 implementados en R-13 se retiraron explícitamente al llegar R-82 para acotar la demo a un solo nivel pulido.
- **R-26 (recorte de alcance):** Solo seguimiento horizontal con zona muerta; sin cámara vertical ni look-ahead direccional para evitar complejidad innecesaria y mantener la estabilidad.
- **R-70 (multijugador local a pantalla partida — descartado):** Llegó a ~1–2 minutos del cierre. Implementarlo bien exige refactorizar tres capas a la vez: duplicar estado, colisiones y reinicio en `src/motor.lua`, separar mapeo de controles en `main.lua` y renderizar doble cámara con viewports/scissor en `src/pintar.lua`. Intentarlo sin margen pondría en riesgo la estabilidad del juego jugable y de las 25 pruebas ya verificadas para la demo del lunes. Se corta de forma explícita para proteger software funcionando.

## Lo que me dio la IA y no verifiqué

Si algo salió del modelo y no lo comprobaste, dilo aquí. **No resta.** Lo que no
sobrevive es entregarlo como propio sin haberlo mirado.

- Todo lo implementado (R-02, R-13, R-20, R-23, R-93, R-26, R-82) fue verificado con `love . --test` (25/25 en verde) y probado a mano en la ventana del juego (`F5` / reinicio de `love .`).
- **Sin probar a mano:** comportamiento visual al redimensionar la ventana dinámicamente (`love.resize`) en medio de la partida, y teclas del teclado numérico (`kp1`–`kp9`) añadidas en `main.lua` para R-93.
