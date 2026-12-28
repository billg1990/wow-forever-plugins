# Dungeon Maps

**Mapas de mazmorras y bandas para WoW Forever.** Muestra tu posición dentro de las
instancias en el minimapa, en el mapa del mundo y en el atlas de su ventana. En los campos de
batalla y las arenas se aparta: allí el juego ya da el mapa, tu posición y la de los tuyos (sus
mapas siguen en el atlas).

## Qué hace

- **Bandas de Forever.** Cima Hyjal y Cavernas del Túmulo incluyen el suelo para el localizador,
  los encuentros y consejos en español. Los marcadores iniciales de jefe son aproximados.
  Cuando hay una medición fiable aprendida en partida, el mapa le da prioridad.
  Cavernas cuenta ocho encuentros para el logro y muestra a Umbrinoth con un signo +.
- **Encargos de Pix Xizzix.** Cada mazmorra muestra sus propios objetivos. Comprueba en Bahía
  del Botín qué encargo semanal está disponible. Las ofertas sin confirmar aparecen aparte.

- **Mapa del mundo (M):** dentro de una instancia, el mapa del mundo muestra la planta de la
  instancia con los colores reales del juego, piezas unidas sin marcos, y tu flecha del juego.
  - La rueda hace zoom y arrastrar mueve el mapa. El clic derecho vuelve a seguirte.
  - En la esquina superior derecha del mapa, una fila de iconos cuadrados (planta de la
    instancia, mapa del mundo, solo mi planta, atlas y opciones); al pasar el ratón, un tooltip
    dice qué hace cada uno.
- **Minimapa:** dibuja la planta bajo tu posición, a la escala del minimapa, con la flecha del
  minimapa del juego. Funciona con minimapa redondo o cuadrado y con "girar minimapa".
- **Flecha del jugador:** por defecto, la original del WoW (la del minimapa y la del mapa) al
  tamaño del juego. En Minimapa › Flecha del jugador hay seis estilos, con una muestra que gira:
  la original, la original en HD, la original teñida del color de clase, la de Dungeon Maps
  (plateada), la plateada de color de clase y la dorada; un deslizador de tamaño (50-200 %) y otro de
  suavidad del movimiento (50-200 %: más alto, más tranquila pero con algo más de retraso).
  Las originales son texturas del propio cliente de Forever; los cambios se ven al momento.
- **Ventana de Dungeon Maps (`/dmaps`):** diseño "Piedra rúnica" (basalto con vetas de ámbar y
  bronce). La primera pestaña es el **atlas**:
  - a la izquierda, el listado de todas las instancias con su miniatura, un buscador y filtros
    (todas, mazmorras, bandas, JcJ); la instancia donde estás lleva la marca "Estás aquí";
  - a la derecha, la galería de miniaturas grandes o el mapa de la instancia elegida, con tu
    flecha, el rastro de tus pasos, rosa de los vientos, escala y las espirales de entrada.
  - Las miniaturas se pintan con las texturas reales del juego (`tools/make_previews.py`).
  - **Vista 3D (maqueta):** el botón del pie del atlas, `/dmaps 3d` o la opción de Mapa del
    mundo muestran la instancia como una maqueta de mesa: cada sala a su altura real y con
    canto, girada e inclinada con el ratón (`Maqueta.lua`). Con "solo mi planta", las salas de
    encima se vuelven casi transparentes para que no te tapen.
  - Las demás pestañas son las opciones. El tamaño de la ventana va del 50 al 150 %
    (deslizador de abajo o Ctrl + rueda).
- **Bosses, raros y patrullas:** cada boss en su sitio del mapa (M, minimapa y atlas), con su
  retrato (del modelo de la criatura) en un aro de bronce y el número del encuentro; los raros,
  con su retrato en un borde de raro plateado; los derrotados se ponen grises. Los raros salen con todos sus sitios
  posibles y los que caminan, con su ruta punteada y flechas en el sentido de la marcha.
  - A la izquierda del mapa (M y atlas), una columna de casillas con el retrato y el número de
    cada boss en orden: derrotados en gris con una marca, sin localizar con un interrogante.
    El nombre sale al pasar el ratón y un clic centra el mapa en él.
  - Al pasar el ratón por un boss o un raro (en el mapa o en la lista) sale su modelo 3D
    ampliado junto al tooltip, girando despacio: marco de bronce para los bosses y plateado con
    las alas de raro para los raros. Se apaga en Opciones › General › Bosses y raros.
  - Los retratos de los jefes de Forever salen del modelo de cada NPC en Wowhead Forever
    (`known_bosses.json` → `portraits`); los que faltan los aprende el addon en el juego.
  - Datos de las instancias clásicas: base abierta de cMaNGOS (classic-db, GPL-3), generados
    con `tools/find_bosses.py`; los nombres de los encuentros salen de DungeonEncounter de Forever.
  - Instancias propias de Forever: al empezar un encuentro se guarda tu posición como la del
    boss (`db.learned`) y se comparte con el grupo al salir de combate (mensaje `B1:`).
  - Se ocultan con el icono de la calavera del mapa M, `/dmaps bosses` o en las opciones
    (bosses, raros y rutas por separado).
- **Misiones y botín:** en el atlas, los botones Misiones y Botín (arriba a la derecha) abren un
  panel sobre el lado derecho del mapa (`QuestLoot.lua`).
  - Misiones de la mazmorra de tu bando, por nivel y con el color de dificultad, con sus previas
    debajo y una marca de hecha, en el registro o lista para entregar. Un clic la marca en el mapa
    (objetivos, quién la da y quién la recoge si están dentro) y enseña quién la da y en qué zona,
    con un botón que pone un punto de ruta (del juego y de TomTom si está), y sus premios.
  - **Guiarme**, junto a Compartir en la ficha de cada misión: la flecha de TomTom hasta donde
    toca ir ahora (quien la da o quien la recoge); sin TomTom, el punto de ruta del juego. Si
    está dentro, el plano.
  - **Seguir**, en el panel de misiones y en la lista del libro: una ventana flotante fuera del
    atlas con las misiones de esa mazmorra y sus objetivos (las cadenas, agrupadas bajo su
    cabecera con sus pasos numerados), que se mueve, recuerda su sitio y se actualiza sola
    (`QuestFloat.lua`). Clic en una misión: en el mapa y con la flecha de TomTom a la vez.
  - Los nombres de quien da y recoge cada misión, de los objetos y de los enemigos del botín,
    en los diez idiomas (`Data/NpcNames.lua`, `tools/find_npc_names.py`, de Wowhead).
  - La **Feria de la Luna Negra** sigue el calendario del juego (o el de la build si aún no ha
    cargado): Morja sale donde está la Feria esta semana, o adonde llega la próxima
    (`Darkmoon.lua`).
  - **Consejos** de cada misión (escolta, tiempo, no compartible, objeto que te dan, reputación…)
    de cMaNGOS (`Data/QuestTips.lua`, `tools/find_quest_tips.py`), y lo que se aprende en el
    juego (cogerla o entregarla siendo fantasma, tiempo y si se comparte), compartido (`T:`).
  - Las cadenas de misiones van juntas en una tarjeta que se despliega, y **Ver cadena**, abajo a
    la derecha de la ficha, abre la lista corta de la cadena entera.
  - Las que aún no se pueden coger porque falta una previa llevan el candado y "Antes: …".
  - En el índice y la galería del atlas, el libro de misiones de cada mazmorra despliega la
    lista de todas sus misiones; una, abre el mapa con su ficha.
  - Las que llevas de la instancia en la que estás se marcan solas en el mapa M, el minimapa y el
    atlas (se quita en Opciones › Mapa del mundo).
  - Botín de cada jefe en el orden de los encuentros y lo mejor de los enemigos, con la
    probabilidad. Mayús+clic enlaza el objeto en el chat y Ctrl+clic te lo prueba.
  - Las misiones de clase que se hacen dentro salen solo a tu clase, con su nombre.
  - Datos: `Data/Dungeons.lua` (`tools/find_quests_loot.py`), con el esquema fijo
    `Dungeons[mapa] = { name, mapID, levelRange, bosses = {{id, name, loot}}, quests = {{id, name,
    giverNPC, giverZone, minLevel, prereqQuests, nextQuests}} }` y campos de más para el mapa. Clásicas
    de cMaNGOS; las de Forever de Wowhead Forever (`-- src:` con la URL en cada línea). El nombre,
    el icono y la calidad de los objetos los da el cliente. El cliente de Forever no trae el Diario
    de mazmorras (tablas `Journal*`), así que el panel es propio.
  - Lo que el addon ve al jugar en Forever se suma (`QuestLearn.lua`, `db.qlLearned`). Con la casilla de compartir viajan por el canal del addon (mensajes `M:`,
    `O:` y `L:`; de quien da una misión fuera, solo la zona) y lo recibido (`db.qlShared`) sale
    cuando lo dan dos fuentes. `tools/import_quests_loot.py` lo pasa a los datos.
- **Atajo de teclado:** Mayús+J por defecto (se pone una sola vez, la primera vez que entras sin tecla
  para él; si lo cambias o lo quitas se respeta). En General, un botón para elegir la tecla que abre y
  cierra las opciones (acción `DUNGEONMAPS_OPTIONS` de `Bindings.xml`; también en el menú Teclado del juego, AddOns).
- **Aliados dentro de la instancia**. Las marcas usan el color de clase. El borde rojo indica
  muerte o fantasma, y el gris indica desconexión. En el atlas y en M, pasa el ratón sobre
  la marca para ver el estado y la distancia. Las flechas verticales indican desnivel.
  Las marcas antiguas se atenúan a los seis segundos y caducan a los doce, o al minuto
  si el cliente bloquea temporalmente los mensajes. Si el juego oculta las coordenadas,
  tus compañeros deben usar Dungeon Maps y compartir su posición. En General se pueden
  desactivar por separado la visualización y el envío de tu posición.
- **Idiomas:** todos los del cliente (enUS, esES, esMX, deDE, frFR, itIT, ptBR, ruRU, koKR,
  zhCN y zhTW), incluidos los nombres de las instancias. En General hay un desplegable para
  usar otro idioma que el del cliente; el cambio se aplica al recargar la interfaz.
- **Bienvenida:** la primera vez que entras al juego con el addon sale una ventana que explica
  cómo te encuentra, dónde mirar y que los del grupo que también lo tengan se ven entre sí.
  Se vuelve a abrir con `/dmaps bienvenida` o desde Acerca de. `/dmaps bienvenida reset` hace que
  vuelva a salir sola tras `/reload`.
- **Versión en el chat:** al entrar sale en el chat la versión instalada. Los que usan
  Dungeon Maps se dicen su versión por mensajes de addon (hermandad y grupo); si alguien tiene
  una más nueva, sale un aviso una vez, y se recuerda al entrar hasta que actualices.
- **Movimiento suave:** la posición y el rumbo se suavizan sin perder precisión.

## Cómo sabe dónde estás

Dungeon Maps prefiere las coordenadas del juego cuando son válidas para la instancia.
También puede combinar distancias a puntos de vuelo mediante un filtro de Kalman extendido.
La altura mostrada se ajusta al suelo cercano sin cambiar las medidas del filtro.

Si esas distancias faltan, se usan los marcadores de navegación que proyecta la cámara,
tu movimiento y los datos disponibles de terreno y enemigos. Si no hay datos de suelo,
la cámara necesita dos estimaciones coherentes antes de compartir una posición.
El seguimiento del juego se usa temporalmente para observar los marcadores.

Una flecha tenue indica una estimación provisional. El minimapa conserva su mapa nativo
cuando funciona el motor propio y añade los aliados si puede situarlos. Si el localizador
te pide girar la cámara, hazlo despacio y deja un momento la vista quieta.

## Opciones

El panel de opciones está en **Opciones del juego (Esc) → AddOns → Dungeon Maps**. También se
abre con `/dmaps opciones`, con el icono del engranaje de la esquina superior derecha del mapa
del mundo y con clic en Dungeon Maps dentro del compartimento de addons del minimapa (el clic
derecho ahí abre el atlas).

## Comandos

| Comando | |
|---|---|
| `/dmaps` | abre o cierra el atlas (la ventana en su pestaña) |
| `/dmaps <nombre>` | abre el mapa de una instancia |
| `/dmaps opciones` | abre el panel de opciones |
| `/dmaps indice` | galería de instancias |
| `/dmaps minimapa` | capa del minimapa sí/no |
| `/dmaps mapa` | planta de la instancia dentro del mapa del mundo sí/no |
| `/dmaps localizar` | localizador sí/no |
| `/dmaps escala 80` | tamaño de la ventana (50-150 %) |
| `/dmaps estado` | diagnóstico, estado personal y aliados con posición reciente |
| `/dmaps grupo` | estado y distancias en yardas. ≈ indica una estimación en línea recta que incluye la altura |
| `/dmaps modo` | cambia el método de dibujo de las teselas, si se ven mal |
| `/dmaps version` | muestra la versión instalada |
| `/dmaps bienvenida` | vuelve a abrir la bienvenida |
| `/dmaps 3d` | atlas en 3D (maqueta) o plano |

Los comandos también funcionan en inglés: `index`, `minimap`, `worldmap`, `locate`, `scale`,
`status`, `mode`.

En el mapa del atlas: la rueda hace zoom, arrastrar mueve el mapa y el clic derecho lo encaja.
En la maqueta 3D, arrastrar gira e inclina, Mayús + arrastrar mueve y el clic derecho vuelve a
la vista inicial.
La ventana se mueve arrastrándola desde cualquier sitio fuera del mapa.

## Datos

Los genera `tools/` a partir de los archivos del cliente de WoW Forever publicados en
wago.tools: tablas DB2, WDT, ADT y WMO. Para regenerarlos:

```
python -I tools/extract.py
python -I tools/find_portals.py
python -I tools/build_data.py
python -I tools/make_previews.py
```
