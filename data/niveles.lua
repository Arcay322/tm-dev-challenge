--[[
  Datos puros del nivel único de demo (R-13 + R-82). Sin lógica ni dependencias de LÖVE.
  Conserva el inicio base (suelo, dos plataformas escalonadas y foso jugable) y se
  extiende hasta anchoMundo = 1600 para aprovechar el doble salto (R-20/R-23) y la
  cámara suave sin temblor (R-26).
]]
return {
  {
    nombre = "Demo",
    anchoMundo = 1600,
    inicio = { x = 80, y = 100 },
    plataformas = {
      -- Tramo inicial: suelo con foso a la derecha + 2 escalones base
      { x = 0,    desdeAbajo = 40,  w = 760, h = 40 },
      { x = 220,  desdeAbajo = 130, w = 180, h = 18 },
      { x = 480,  desdeAbajo = 220, w = 200, h = 18 },
      -- Tramo extendido tras el foso (alcanzable con doble salto; hace lucir la cámara)
      { x = 900,  desdeAbajo = 150, w = 160, h = 18 },
      { x = 1130, desdeAbajo = 220, w = 160, h = 18 },
      { x = 1360, desdeAbajo = 150, w = 190, h = 24 },
    },
  },
}
