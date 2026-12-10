# Supuestos y recortes

Este archivo es parte de la entrega, no un anexo. Escríbelo mientras trabajas,
no al final: al final no te va a dar tiempo.

## Lo que asumí

Una línea por decisión que tuviste que tomar porque el requisito no la definía.
Formato libre; el contenido importa más que la forma.

- **R-02:** El armazón base ya traía gravedad, movimiento horizontal, salto desde suelo, dos plataformas a distinta altura y reinicio al caer por debajo de `alto + 200`, pero el suelo cubría todo el ancho (`m.ancho`) y los bordes bloqueaban la salida, haciendo imposible caerse jugando. Recorté el suelo en 200 px por la derecha (`m.ancho - 200`) para crear un foso jugable y agregué un test que verifica la caída real y el retorno al inicio.
- **R-13:** Usé un fichero de datos puro en Lua (`data/niveles.lua`) con 3 niveles distintos (sin parser externo ni dependencias para mantener `love . --test` rápido y headless). El nivel 1 conserva la geometría base; los niveles 2 y 3 mantienen saltos verticales ≤ 85 px (el salto alcanza ~107 px). Para probar/jugar los niveles en vivo sin chocar con las teclas del panel (`1-9`, `C`, `E`, `R`, `F5`, `TAB`), añadí la tecla `N` (cambio cíclico 1→2→3→1) e indicador arriba a la izquierda.
- **R-20:** El doble salto usa detección de flanco de subida (`saltoPrevio`) para que mantener pulsado espacio no dispare el segundo salto accidentalmente, y aplica el mismo impulso vertical (`IMPULSO = 620`). Si el jugador sale caminando de un borde sin saltar, igual dispone de 1 salto aéreo hasta tocar suelo de nuevo. Visualmente solo se oscurece sutilmente el tono del personaje cuando ya gastó el salto aéreo (sin partículas).

## Lo que dejé fuera, y por qué

Lo mismo, para lo que no hiciste. Dejar algo fuera con el motivo escrito puntúa
más que entregarlo a medias.

- **R-13 (recorte de alcance):** Sin menú selector de niveles ni editor de niveles; basta el cambio cíclico con `N` para mantener el foco en jugabilidad y estabilidad.

## Lo que me dio la IA y no verifiqué

Si algo salió del modelo y no lo comprobaste, dilo aquí. **No resta.** Lo que no
sobrevive es entregarlo como propio sin haberlo mirado.

- (nada pendiente por ahora)
