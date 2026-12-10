--[[
  El motor del juego: física, colisiones y estado. **Lua puro**.

  Aquí no se llama a `love.*` a propósito. Todo lo que decide qué pasa vive en
  este fichero, y por eso se puede probar sin abrir una ventana: `love . --test`
  corre los tests contra este módulo en medio segundo.

  Lo que pinta está en `pintar.lua`. Si te ves llamando a love.graphics desde
  aquí, casi seguro que la lógica se está mezclando con el dibujo.
]]

local nivelesDatos = require("data.niveles")

local motor = {}
motor.__index = motor
motor.niveles = nivelesDatos

local GRAVEDAD = 1800      -- px/s²
local VELOCIDAD = 260      -- px/s en horizontal
local IMPULSO = 620        -- px/s al saltar
local CAMARA_DEADZONE = 80 -- px a cada lado del centro sin mover la cámara
local CAMARA_SUAVIZADO = 8 -- constante exponencial independiente de FPS

local function limitarCamara(self, x)
  local maxX = math.max(0, (self.anchoMundo or self.ancho) - self.ancho)
  if x < 0 then return 0 end
  if x > maxX then return maxX end
  return x
end

local function centrarCamara(self)
  local centroJugador = self.jugador.x + self.jugador.w * 0.5
  self.camara.x = limitarCamara(self, centroJugador - self.ancho * 0.5)
end

--- Un mundo nuevo, cargando un nivel desde `data/niveles.lua`.
function motor.nuevo(ancho, alto, indiceNivel)
  local m = setmetatable({}, motor)
  m.ancho, m.alto = ancho or 960, alto or 540
  m.anchoMundo = m.ancho
  m.camara = { x = 0 }
  m.jugador = {
    x = 0, y = 0, vx = 0, vy = 0, w = 28, h = 36,
    enSuelo = false, dobleSaltoDisponible = false, saltoPrevio = false,
  }
  m.niveles = nivelesDatos
  if not m:cargarNivel(indiceNivel or 1) then
    m:cargarNivel(1)
  end
  return m
end

--- Carga el nivel `indice` desde los datos de niveles. Ignora índices fuera de rango.
function motor:cargarNivel(indice)
  local total = #self.niveles
  assert(total > 0, "data/niveles.lua debe definir al menos un nivel")
  if type(indice) ~= "number" or indice < 1 or indice > total or math.floor(indice) ~= indice then
    return false
  end
  local def = self.niveles[indice]

  self.nivelActual = indice
  self.nivelNombre = def.nombre or ("Nivel " .. indice)
  self.anchoMundo = math.max(self.ancho, def.anchoMundo or self.ancho)
  self.plataformas = {}
  for i, p in ipairs(def.plataformas) do
    self.plataformas[i] = {
      x = p.x,
      y = p.y or (self.alto - (p.desdeAbajo or 0)),
      w = p.w,
      h = p.h,
    }
  end
  self.inicio = { x = def.inicio.x, y = def.inicio.y }
  self:reiniciar()
  return true
end

--- Avanza al siguiente nivel de forma cíclica (1 -> 2 -> 3 -> 1).
function motor:siguienteNivel()
  local siguiente = ((self.nivelActual or 1) % #self.niveles) + 1
  return self:cargarNivel(siguiente)
end

local function solapan(a, b)
  return a.x < b.x + b.w and b.x < a.x + a.w and a.y < b.y + b.h and b.y < a.y + a.h
end

--- Un paso de simulación. `entrada` es { izquierda, derecha, saltar }.
function motor:actualizar(dt, entrada)
  local j = self.jugador
  entrada = entrada or {}

  local pulsarSalto = not not entrada.saltar
  local nuevoSalto = pulsarSalto and not j.saltoPrevio
  j.saltoPrevio = pulsarSalto

  j.vx = 0
  if entrada.izquierda then j.vx = -VELOCIDAD end
  if entrada.derecha then j.vx = VELOCIDAD end
  if pulsarSalto and j.enSuelo then
    j.vy = -IMPULSO
    j.enSuelo = false
    j.dobleSaltoDisponible = true
  elseif nuevoSalto and not j.enSuelo and j.dobleSaltoDisponible then
    j.vy = -IMPULSO
    j.dobleSaltoDisponible = false
  end

  j.vy = j.vy + GRAVEDAD * dt

  -- Se mueve un eje cada vez: así una colisión en X no se come la de Y, que es
  -- de donde salen los bugs de atravesar esquinas.
  j.x = j.x + j.vx * dt
  for _, p in ipairs(self.plataformas) do
    if solapan(j, p) then
      if j.vx > 0 then j.x = p.x - j.w elseif j.vx < 0 then j.x = p.x + p.w end
    end
  end

  j.y = j.y + j.vy * dt
  j.enSuelo = false
  for _, p in ipairs(self.plataformas) do
    if solapan(j, p) then
      if j.vy > 0 then
        j.y = p.y - j.h
        j.vy = 0
        j.enSuelo = true
        j.dobleSaltoDisponible = false
      elseif j.vy < 0 then
        j.y = p.y + p.h
        j.vy = 0
      end
    end
  end

  -- No se sale por los lados del mundo.
  if j.x < 0 then j.x = 0 end
  if j.x + j.w > self.anchoMundo then j.x = self.anchoMundo - j.w end

  -- Si se cae del mundo, vuelve a empezar (y reubica la cámara sin barrido).
  if j.y > self.alto + 200 then
    self:reiniciar()
    return self
  end

  -- Cámara horizontal con zona muerta (±CAMARA_DEADZONE) y suavizado exponencial.
  local centroJugador = j.x + j.w * 0.5
  local centroCamara = self.camara.x + self.ancho * 0.5
  local objetivo = self.camara.x
  if centroJugador > centroCamara + CAMARA_DEADZONE then
    objetivo = centroJugador - CAMARA_DEADZONE - self.ancho * 0.5
  elseif centroJugador < centroCamara - CAMARA_DEADZONE then
    objetivo = centroJugador + CAMARA_DEADZONE - self.ancho * 0.5
  end
  objetivo = limitarCamara(self, objetivo)
  if objetivo ~= self.camara.x then
    local factor = 1 - math.exp(-CAMARA_SUAVIZADO * dt)
    self.camara.x = self.camara.x + (objetivo - self.camara.x) * factor
    if math.abs(objetivo - self.camara.x) < 0.05 then
      self.camara.x = objetivo
    end
  end

  return self
end

function motor:reiniciar()
  local j = self.jugador
  j.x, j.y, j.vx, j.vy, j.enSuelo = self.inicio.x, self.inicio.y, 0, 0, false
  j.dobleSaltoDisponible = false
  j.saltoPrevio = false
  centrarCamara(self)
end

return motor
