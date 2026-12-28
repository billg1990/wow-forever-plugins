-- Dungeon Maps: fases de contenido de WoW Forever (se escribe a mano; ningún script lo genera).
-- Ni el cliente ni Wowhead dicen qué está cerrado: esta lista la mantiene el autor al salir cada parche.
-- Lo que se aprende en el juego (alguien con Dungeon Maps ve la misión ofrecida o la coge) manda sobre
-- ella: una misión vista abierta cuenta como abierta aunque aquí ponga "closed".
--
-- Phases[clave] = { state = "closed" | "open" | "unknown", name = "texto", quests = { ids de misión } }
--   closed: cerrada · open: abierta · unknown: sin confirmar (sale como "Sin confirmar" hasta que alguien
--   la vea abierta). Una misión que no está aquí no es de fase.
-- Ejemplo:
--   aq = { state = "closed", name = "La guerra de Ahn'Qiraj", quests = { 8286, 8288 } },

local _, ns = ...
ns.Phases = {
  -- Fichas de la rotación sin oferta comprobada. El registro del personaje manda.
  pix = { state = "unknown", name = "Pix Xizzix", quests = { 96087 } },
}
