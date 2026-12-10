--[[
  Datos puros de niveles. Sin lógica ni dependencias de LÖVE.
  Cada plataforma usa `desdeAbajo` (px medidos desde el borde inferior del mundo)
  para mantenerse consistente si cambia la altura de la ventana.
  Salto máximo del motor: ~107 px verticales (IMPULSO² / 2·GRAVEDAD).
]]
return {
  {
    nombre = "Escalones",
    inicio = { x = 80, y = 100 },
    plataformas = {
      -- Suelo con foso de 200 px a la derecha (en ventana 960 px)
      { x = 0,   desdeAbajo = 40,  w = 760, h = 40 },
      { x = 220, desdeAbajo = 130, w = 180, h = 18 },
      { x = 480, desdeAbajo = 220, w = 200, h = 18 },
    },
  },
  {
    nombre = "Islas",
    anchoMundo = 1600,
    inicio = { x = 50, y = 360 },
    plataformas = {
      { x = 20,   desdeAbajo = 60,  w = 170, h = 24 },
      { x = 250,  desdeAbajo = 125, w = 140, h = 18 },
      { x = 450,  desdeAbajo = 195, w = 140, h = 18 },
      { x = 650,  desdeAbajo = 135, w = 160, h = 18 },
      { x = 880,  desdeAbajo = 190, w = 150, h = 18 },
      { x = 1100, desdeAbajo = 250, w = 160, h = 18 },
      { x = 1340, desdeAbajo = 170, w = 200, h = 24 },
    },
  },
  {
    nombre = "Torre en zigzag",
    inicio = { x = 80, y = 380 },
    plataformas = {
      { x = 40,  desdeAbajo = 40,  w = 240, h = 30 },
      { x = 330, desdeAbajo = 120, w = 190, h = 18 },
      { x = 110, desdeAbajo = 205, w = 190, h = 18 },
      { x = 350, desdeAbajo = 290, w = 210, h = 18 },
      { x = 140, desdeAbajo = 375, w = 200, h = 18 },
    },
  },
}
