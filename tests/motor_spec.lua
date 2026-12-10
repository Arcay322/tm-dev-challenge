--[[
  Los casos de demo. Son de verdad y pasan: sirven para ver cómo se prueba esto
  y para que tengas una red desde el minuto uno.

  Añade los tuyos aquí mismo. Se corren con `love . --test`, sin instalar nada.
]]
return function (t)
  local motor = require("src.motor")

  t("el jugador cae con la gravedad", function (esperar)
    local m = motor.nuevo()
    local y0 = m.jugador.y
    m:actualizar(0.1, {})
    esperar(m.jugador.y > y0, "debería haber bajado")
  end)

  t("el suelo lo para", function (esperar)
    local m = motor.nuevo()
    for _ = 1, 200 do m:actualizar(1 / 60, {}) end
    esperar(m.jugador.enSuelo, "tendría que estar en el suelo")
    esperar(m.jugador.y + m.jugador.h <= m.alto - 40 + 0.5, "no atraviesa el suelo")
  end)

  t("mantener saltar en el aire no dispara doble salto accidental", function (esperar)
    local m = motor.nuevo()
    for _ = 1, 200 do m:actualizar(1 / 60, {}) end
    m:actualizar(1 / 60, { saltar = true })
    esperar(m.jugador.vy < 0, "el salto le da impulso hacia arriba")
    local vy = m.jugador.vy
    m:actualizar(1 / 60, { saltar = true })
    esperar(m.jugador.vy > vy, "mantener pulsado no consume el doble salto")
    esperar(m.jugador.dobleSaltoDisponible, "el doble salto sigue disponible")
  end)

  t("doble salto funciona con nueva pulsación y no permite triple salto", function (esperar)
    local m = motor.nuevo()
    for _ = 1, 200 do m:actualizar(1 / 60, {}) end
    -- Primer salto desde el suelo
    m:actualizar(1 / 60, { saltar = true })
    -- Soltar espacio y dejar subir un poco
    for _ = 1, 10 do m:actualizar(1 / 60, { saltar = false }) end
    local vyAntes = m.jugador.vy
    -- Segunda pulsación en el aire: doble salto
    m:actualizar(1 / 60, { saltar = true })
    esperar(m.jugador.vy < vyAntes, "el doble salto aplica nuevo impulso hacia arriba")
    esperar(not m.jugador.dobleSaltoDisponible, "se consume el doble salto")
    -- Soltar y volver a pulsar: tercer salto no debe ocurrir
    m:actualizar(1 / 60, { saltar = false })
    local vyAntesTercero = m.jugador.vy
    m:actualizar(1 / 60, { saltar = true })
    esperar(m.jugador.vy > vyAntesTercero, "no permite un tercer salto en el aire")
  end)

  t("volver al suelo permite volver a hacer doble salto en el siguiente salto", function (esperar)
    local m = motor.nuevo()
    for _ = 1, 200 do m:actualizar(1 / 60, {}) end
    m:actualizar(1 / 60, { saltar = true })
    m:actualizar(1 / 60, { saltar = false })
    m:actualizar(1 / 60, { saltar = true })
    esperar(not m.jugador.dobleSaltoDisponible, "gastó el doble salto")
    for _ = 1, 200 do m:actualizar(1 / 60, { saltar = false }) end
    esperar(m.jugador.enSuelo, "aterrizó de nuevo")
    esperar(not m.jugador.dobleSaltoDisponible, "en suelo aún no está habilitado hasta saltar")
    m:actualizar(1 / 60, { saltar = true })
    esperar(m.jugador.dobleSaltoDisponible, "al volver a saltar desde suelo se habilita el doble salto")
  end)

  t("caerse de un borde sin saltar no habilita doble salto en el aire", function (esperar)
    local m = motor.nuevo()
    local p1 = m.plataformas[2]
    local j = m.jugador
    j.x, j.y, j.vy = p1.x + p1.w - j.w, p1.y - j.h, 0
    m:actualizar(1 / 60, {})
    esperar(j.enSuelo, "empieza apoyado en la plataforma")
    -- Camina hacia la derecha hasta salirse del borde sin saltar
    for _ = 1, 30 do
      m:actualizar(1 / 60, { derecha = true })
      if not j.enSuelo then break end
    end
    esperar(not j.enSuelo, "ya está cayendo fuera de la plataforma")
    esperar(not j.dobleSaltoDisponible, "caerse sin saltar no habilita doble salto")
    local vyAntes = j.vy
    m:actualizar(1 / 60, { saltar = true })
    esperar(j.vy > vyAntes, "pulsar saltar en caída libre no aplica impulso")
  end)

  t("no se sale por los lados", function (esperar)
    local m = motor.nuevo()
    for _ = 1, 600 do m:actualizar(1 / 60, { izquierda = true }) end
    esperar(m.jugador.x >= 0, "se quedó dentro por la izquierda")
  end)

  t("caerse del mundo devuelve al inicio", function (esperar)
    local m = motor.nuevo()
    m.jugador.y = m.alto + 400
    m:actualizar(1 / 60, {})
    esperar(m.jugador.y == m.inicio.y, "vuelve donde empezó")
  end)

  -- Apoyado encima de la plataforma `p`, no solo a su altura.
  local function sobre(m, p)
    local j = m.jugador
    return j.enSuelo and j.y + j.h == p.y and j.x + j.w > p.x and j.x < p.x + p.w
  end

  t("desde el suelo se sube a la primera plataforma", function (esperar)
    local m = motor.nuevo()
    local p1 = m.plataformas[2]
    for _ = 1, 200 do m:actualizar(1 / 60, {}) end
    local llego = false
    for _ = 1, 600 do
      m:actualizar(1 / 60, { derecha = true, saltar = true })
      if sobre(m, p1) then llego = true; break end
    end
    esperar(llego, "saltando hacia la derecha tendría que acabar encima")
  end)

  t("desde la primera plataforma se sube a la segunda", function (esperar)
    local m = motor.nuevo()
    local p1, p2 = m.plataformas[2], m.plataformas[3]
    local j = m.jugador
    -- Colocado en el borde derecho de la primera, ya apoyado.
    j.x, j.y, j.vy = p1.x + p1.w - j.w, p1.y - j.h, 0
    m:actualizar(1 / 60, {})
    esperar(sobre(m, p1), "empieza apoyado en la primera")
    local llego = false
    m:actualizar(1 / 60, { derecha = true, saltar = true })
    for _ = 1, 120 do
      m:actualizar(1 / 60, { derecha = true })
      if sobre(m, p2) then llego = true; break end
    end
    esperar(llego, "un salto hacia la derecha tendría que dejarlo encima")
  end)

  t("caminar hacia el foso hace caer al jugador y volver al inicio", function (esperar)
    local m = motor.nuevo()
    for _ = 1, 200 do m:actualizar(1 / 60, {}) end
    local cayo = false
    for _ = 1, 400 do
      m:actualizar(1 / 60, { derecha = true })
      if m.jugador.y > m.alto then cayo = true end
      if cayo and m.jugador.x == m.inicio.x and m.jugador.y == m.inicio.y then break end
    end
    esperar(cayo, "debería caer por el foso derecho")
    esperar(m.jugador.x == m.inicio.x and m.jugador.y == m.inicio.y, "al caer vuelve al punto de inicio")
    esperar(m.jugador.vy == 0, "reinicia velocidad vertical al reaparecer")
  end)

  t("carga al menos tres niveles distintos desde data/niveles.lua", function (esperar)
    local datos = require("data.niveles")
    esperar(#datos >= 3, "debe haber al menos 3 niveles en data/niveles.lua")

    local firmas = {}
    for i = 1, #datos do
      local m = motor.nuevo(960, 540, i)
      esperar(#m.plataformas >= 2, "nivel " .. i .. " debe tener plataformas")
      local partes = {}
      for _, p in ipairs(m.plataformas) do
        partes[#partes + 1] = ("%d:%d:%d:%d"):format(p.x, p.y, p.w, p.h)
      end
      local firma = table.concat(partes, "|")
      esperar(not firmas[firma], "nivel " .. i .. " repite geometría de otro nivel")
      firmas[firma] = true
    end
  end)

  t("cambiar de nivel actualiza plataformas, inicio y cicla al final", function (esperar)
    local m = motor.nuevo()
    esperar(m.nivelActual == 1, "empieza en el nivel 1")
    local p1x = m.plataformas[1].x
    local inicio1x = m.inicio.x

    m:siguienteNivel()
    esperar(m.nivelActual == 2, "avanza al nivel 2")
    esperar(m.plataformas[1].x ~= p1x or m.inicio.x ~= inicio1x, "nivel 2 cambia plataformas o inicio")
    esperar(m.jugador.x == m.inicio.x and m.jugador.y == m.inicio.y, "coloca al jugador en el inicio del nivel 2")

    m:siguienteNivel()
    esperar(m.nivelActual == 3, "avanza al nivel 3")

    m:siguienteNivel()
    esperar(m.nivelActual == 1, "después del último nivel vuelve al 1")
  end)

  t("cargarNivel salta directo a niveles válidos e ignora índices fuera de rango", function (esperar)
    local m = motor.nuevo()
    esperar(m:cargarNivel(3) == true, "salta directamente al nivel 3")
    esperar(m.nivelActual == 3, "nivelActual es 3")
    m.jugador.x = 123

    esperar(m:cargarNivel(0) == false, "ignora índice 0")
    esperar(m:cargarNivel(4) == false, "ignora índice 4 fuera de rango")
    esperar(m:cargarNivel(9) == false, "ignora índice 9 fuera de rango")
    esperar(m.nivelActual == 3, "mantiene el nivel actual tras intentos fuera de rango")
    esperar(m.jugador.x == 123, "no reinicia la posición del jugador al ignorar un índice inválido")

    esperar(m:cargarNivel(1) == true, "salta de vuelta al nivel 1")
    esperar(m.nivelActual == 1, "nivelActual vuelve a 1")
  end)

  t("la cámara no tiembla al cambiar de dirección dentro de la zona muerta", function (esperar)
    local m = motor.nuevo(960, 540, 2)
    m.camara.x = 300
    -- Colocar jugador centrado en la cámara, apoyado sobre la plataforma 4
    local p4 = m.plataformas[4]
    m.jugador.x = m.camara.x + m.ancho * 0.5 - m.jugador.w * 0.5
    m.jugador.y = p4.y - m.jugador.h
    m.jugador.vy = 0
    local camInicial = m.camara.x

    -- Cambios rápidos de dirección dentro de ±80 px
    for i = 1, 20 do
      local dir = (i % 2 == 0) and { derecha = true } or { izquierda = true }
      m:actualizar(1 / 60, dir)
      esperar(m.camara.x == camInicial, "la cámara no debe moverse dentro de la zona muerta")
    end
  end)

  t("en nivel ancho la cámara sigue suavemente sin pasarse de los límites", function (esperar)
    local m = motor.nuevo(960, 540, 2)
    esperar(m.anchoMundo > m.ancho, "el nivel 2 debe ser más ancho que la ventana")
    local maxCam = m.anchoMundo - m.ancho
    -- Mover jugador cerca del final del mundo (sobre la última isla)
    local ultima = m.plataformas[#m.plataformas]
    m.jugador.x = ultima.x + 120
    m.jugador.y = ultima.y - m.jugador.h
    m.jugador.vy = 0

    m:actualizar(1 / 60, {})
    esperar(m.camara.x > 0 and m.camara.x < maxCam, "en un frame avanza gradualmente sin teletransportarse")

    for _ = 1, 180 do m:actualizar(1 / 60, {}) end
    esperar(m.camara.x >= maxCam - 1 and m.camara.x <= maxCam, "converge hasta el límite derecho sin pasarse")
  end)

  t("al reiniciar o cambiar de nivel la cámara se reubica directo en el jugador", function (esperar)
    local m = motor.nuevo(960, 540, 2)
    m.camara.x = 400
    m:reiniciar()
    esperar(m.camara.x == 0, "al reiniciar vuelve directo al inicio sin barrido")

    m.camara.x = 400
    m:cargarNivel(1)
    esperar(m.camara.x == 0, "al cambiar de nivel se reubica directo en el nuevo inicio")
  end)
end
