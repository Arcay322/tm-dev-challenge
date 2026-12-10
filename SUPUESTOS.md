# Supuestos y recortes

Este archivo es parte de la entrega, no un anexo. Escríbelo mientras trabajas,
no al final: al final no te va a dar tiempo.

## Lo que asumí

Una línea por decisión que tuviste que tomar porque el requisito no la definía.
Formato libre; el contenido importa más que la forma.

- **R-02:** El armazón base ya traía gravedad, movimiento horizontal, salto desde suelo, dos plataformas a distinta altura y reinicio al caer por debajo de `alto + 200`, pero el suelo cubría todo el ancho (`m.ancho`) y los bordes bloqueaban la salida, haciendo imposible caerse jugando. Recorté el suelo en 200 px por la derecha (`m.ancho - 200`) para crear un foso jugable y agregué un test que verifica la caída real y el retorno al inicio.

## Lo que dejé fuera, y por qué

Lo mismo, para lo que no hiciste. Dejar algo fuera con el motivo escrito puntúa
más que entregarlo a medias.

- (pendiente según lleguen los siguientes requisitos)

## Lo que me dio la IA y no verifiqué

Si algo salió del modelo y no lo comprobaste, dilo aquí. **No resta.** Lo que no
sobrevive es entregarlo como propio sin haberlo mirado.

- (nada pendiente por ahora)
