-- Dungeon Maps: consejos de cada jefe (escritos para este addon; no copiados de ninguna web ni addon).
-- BossTips[encuentro] = { enUS = "...", esES = "...", ... }: una o dos frases cortas.
local _, ns = ...
ns.BossTips = {
  -- Shadowfang Keep
  [2748] = { -- Rethilgore (Shadowfang Keep)
    enUS = "Kill him to free the prisoners in the nearby cells: one of them opens the courtyard door for your faction.",
    esES = "Mátalo para liberar a los presos de las celdas de al lado: uno de ellos abre la puerta del patio a tu facción.",
    deDE = "Tötet ihn, um die Gefangenen in den Zellen daneben zu befreien: einer von ihnen öffnet eurer Fraktion die Tür zum Hof.", frFR = "Tuez-le pour libérer les prisonniers des cellules voisines : l'un d'eux ouvre la porte de la cour à votre faction.", itIT = "Uccidilo per liberare i prigionieri nelle celle vicine: uno di loro apre la porta del cortile alla tua fazione.", ptBR = "Mate-o para libertar os prisioneiros das celas ao lado: um deles abre a porta do pátio para a sua facção.", ruRU = "Убейте его, чтобы освободить пленников в соседних камерах: один из них откроет вашей фракции дверь во двор.", koKR = "처치하면 옆 감방의 포로를 풀어줄 수 있습니다. 그중 한 명이 진영에 맞춰 안뜰 문을 열어 줍니다.", zhCN = "击杀他后可解救旁边牢房里的囚犯，其中一人会为你的阵营打开通往庭院的门。", zhTW = "擊殺他後可解救旁邊牢房裡的囚犯，其中一人會為你的陣營打開通往庭院的門。",
  },
  [2749] = { -- Razorclaw the Butcher (Shadowfang Keep)
    enUS = "Worgen butcher in the kitchen: a plain melee fight. Tank him where he stands and keep the healer in range.",
    esES = "Huargen carnicero de la cocina: un combate cuerpo a cuerpo sencillo. Tanquéalo donde está y que el sanador no se aleje.",
    deDE = "Worgenmetzger in der Küche: ein einfacher Nahkampf. Tankt ihn an Ort und Stelle und bleibt in Reichweite des Heilers.", frFR = "Boucher worgen dans la cuisine : un simple combat au corps à corps. Tankez-le sur place et restez à portée du soigneur.", itIT = "Macellaio worgen nella cucina: uno scontro in mischia semplice. Tankalo dove si trova e resta a portata del guaritore.", ptBR = "Açougueiro worgen na cozinha: luta corpo a corpo simples. Tanque-o onde está e fique ao alcance do curador.", ruRU = "Ворген-мясник на кухне: простой ближний бой. Танкуйте его на месте и держитесь в радиусе лекаря.", koKR = "부엌에 있는 늑대인간 도살자입니다. 단순한 근접전이니 제자리에서 방어하고 치유사 사거리 안에 머무르세요.", zhCN = "厨房里的狼人屠夫，单纯的近战战斗。原地坦住他，大家留在治疗的范围内。", zhTW = "廚房裡的狼人屠夫，單純的近戰戰鬥。原地坦住他，大家留在治療的範圍內。",
  },
  [2750] = { -- Baron Silverlaine (Shadowfang Keep)
    enUS = "His shadow curse greatly reduces healing taken: remove it from the tank quickly.",
    esES = "Su maldición de sombras reduce mucho la sanación recibida: quítasela al tanque cuanto antes.",
    deDE = "Sein Schattenfluch senkt die erhaltene Heilung stark: entfernt ihn schnell vom Tank.", frFR = "Sa malédiction d'ombre réduit fortement les soins reçus : retirez-la vite du tank.", itIT = "La sua maledizione d'ombra riduce molto le cure ricevute: toglila subito al tank.", ptBR = "A maldição sombria dele reduz muito a cura recebida: remova-a do tanque rapidamente.", ruRU = "Его проклятие тьмы сильно снижает получаемое исцеление: быстро снимайте его с танка.", koKR = "암흑 저주가 받는 치유량을 크게 줄입니다. 방어 전담에게서 빨리 해제하세요.", zhCN = "他的暗影诅咒会大幅降低受到的治疗效果，尽快为坦克驱散。", zhTW = "他的暗影詛咒會大幅降低受到的治療效果，盡快為坦克驅散。",
  },
  [2751] = { -- Commander Springvale (Shadowfang Keep)
    enUS = "A fallen paladin: interrupt his Holy Light and expect stuns from his hammer.",
    esES = "Un paladín caído: interrumpe su Luz Sagrada y cuenta con los aturdimientos de su martillo.",
    deDE = "Ein gefallener Paladin: unterbrecht sein Heiliges Licht und rechnet mit Betäubungen durch seinen Hammer.", frFR = "Un paladin déchu : interrompez sa Lumière sacrée et attendez-vous aux étourdissements de son marteau.", itIT = "Un paladino caduto: interrompi la sua Luce Sacra e preparati agli stordimenti del suo martello.", ptBR = "Um paladino caído: interrompa a Luz Sagrada dele e espere atordoamentos do martelo.", ruRU = "Падший паладин: прерывайте его Свет небес и будьте готовы к оглушению молотом.", koKR = "타락한 성기사입니다. 성스러운 빛을 차단하고 망치 기절에 대비하세요.", zhCN = "堕落的圣骑士：打断他的圣光术，并留意他的制裁之锤昏迷。", zhTW = "墮落的聖騎士：打斷他的聖光術，並留意他的制裁之錘昏迷。",
  },
  [2752] = { -- Odo the Blindwatcher (Shadowfang Keep)
    enUS = "He grows stronger as his health drops: save cooldowns and burn him quickly at the end.",
    esES = "Se vuelve más fuerte a medida que pierde salud: guarda las habilidades fuertes y remátalo rápido al final.",
    deDE = "Er wird stärker, je weniger Gesundheit er hat: spart Abklingzeiten auf und erledigt ihn am Ende schnell.", frFR = "Il devient plus fort à mesure que sa vie baisse : gardez vos temps de recharge et achevez-le vite.", itIT = "Diventa più forte man mano che perde salute: tieni da parte le abilità forti e finiscilo in fretta.", ptBR = "Fica mais forte conforme perde vida: guarde as habilidades fortes e acabe com ele rápido no final.", ruRU = "Чем меньше у него здоровья, тем он сильнее: приберегите сильные способности и быстро добейте его.", koKR = "생명력이 줄수록 강해집니다. 주요 기술을 아껴 두었다가 마지막에 빠르게 마무리하세요.", zhCN = "血量越低越强，保留爆发技能，在最后阶段迅速击杀。", zhTW = "血量越低越強，保留爆發技能，在最後階段迅速擊殺。",
  },
  [2753] = { -- Fenrus the Devourer (Shadowfang Keep)
    enUS = "A huge worg whose bite poisons: cure poison on the tank.",
    esES = "Un huargo enorme cuyo mordisco envenena: cúrale el veneno al tanque.",
    deDE = "Ein riesiger Worg mit giftigem Biss: entfernt das Gift vom Tank.", frFR = "Un énorme worg dont la morsure empoisonne : guérissez le poison du tank.", itIT = "Un enorme worg dal morso velenoso: cura il veleno sul tank.", ptBR = "Um worg enorme cuja mordida envenena: cure o veneno do tanque.", ruRU = "Огромный ворг с ядовитым укусом: снимайте яд с танка.", koKR = "물면 중독시키는 거대한 늑대입니다. 방어 전담의 독을 해제하세요.", zhCN = "巨大的座狼，撕咬会使人中毒，记得为坦克驱毒。", zhTW = "巨大的座狼，撕咬會使人中毒，記得為坦克驅毒。",
  },
  [2754] = { -- Wolf Master Nandos (Shadowfang Keep)
    enUS = "The worgs and wolves in his room join the fight: clear them first or be ready to handle extra adds.",
    esES = "Los huargos y lobos de su sala se unen al combate: límpialos antes o prepárate para los añadidos.",
    deDE = "Die Worgs und Wölfe in seinem Raum greifen mit ein: räumt sie vorher weg oder rechnet mit zusätzlichen Gegnern.", frFR = "Les worgs et loups de sa salle rejoignent le combat : éliminez-les avant ou préparez-vous à gérer des renforts.", itIT = "Worg e lupi della sua stanza si uniscono allo scontro: eliminali prima o preparati a gestire i rinforzi.", ptBR = "Os worgs e lobos da sala entram na luta: limpe-os antes ou esteja pronto para os adicionais.", ruRU = "Ворги и волки из его зала вступают в бой: перебейте их заранее или будьте готовы к подкреплению.", koKR = "방 안의 늑대들이 전투에 합류합니다. 미리 처리하거나 추가 적에 대비하세요.", zhCN = "他房间里的狼会加入战斗，先清理掉，或准备好应对额外的敌人。", zhTW = "他房間裡的狼會加入戰鬥，先清理掉，或準備好應對額外的敵人。",
  },
  [2755] = { -- Archmage Arugal (Shadowfang Keep)
    enUS = "He teleports around the room, and his curse turns players into hostile worgen: remove curses fast.",
    esES = "Se teletransporta por la sala y su maldición convierte a los jugadores en huargens hostiles: quita las maldiciones rápido.",
    deDE = "Er teleportiert sich durch den Raum, und sein Fluch verwandelt Spieler in feindliche Worgen: entfernt Flüche schnell.", frFR = "Il se téléporte dans la salle et sa malédiction change les joueurs en worgens hostiles : retirez vite les malédictions.", itIT = "Si teletrasporta per la stanza e la sua maledizione trasforma i giocatori in worgen ostili: rimuovi subito le maledizioni.", ptBR = "Ele se teleporta pela sala e a maldição transforma jogadores em worgens hostis: remova maldições depressa.", ruRU = "Он телепортируется по залу, а его проклятие превращает игроков во враждебных воргенов: быстро снимайте проклятия.", koKR = "방 안을 순간이동하며, 저주로 플레이어를 적대적인 늑대인간으로 만듭니다. 저주를 빨리 해제하세요.", zhCN = "他会在房间里传送，诅咒会把玩家变成敌对的狼人，尽快驱散诅咒。", zhTW = "他會在房間裡傳送，詛咒會把玩家變成敵對的狼人，盡快驅散詛咒。",
  },
  -- The Stockade
  [2756] = { -- Targorr the Dread (The Stockade)
    enUS = "A brute who goes into a frenzy at low health: keep some burst for the end.",
    esES = "Un bruto que entra en frenesí con poca salud: guarda daño fuerte para el final.",
    deDE = "Ein Rohling, der bei wenig Gesundheit rasend wird: hebt euch etwas Schaden für das Ende auf.", frFR = "Une brute qui entre en frénésie à faible vie : gardez de quoi l'achever vite.", itIT = "Un bruto che va in frenesia con poca salute: tieni un po' di danno forte per la fine.", ptBR = "Um bruto que entra em frenesi com pouca vida: guarde dano forte para o final.", ruRU = "Громила, который впадает в бешенство при низком здоровье: оставьте сильные удары на конец.", koKR = "생명력이 낮아지면 광란에 빠지는 난폭한 죄수입니다. 마지막을 위해 순간 화력을 아껴 두세요.", zhCN = "血量低时会进入狂乱状态，留一些爆发伤害在最后用。", zhTW = "血量低時會進入狂亂狀態，留一些爆發傷害在最後用。",
  },
  [2757] = { -- Kam Deepfury (The Stockade)
    enUS = "A dwarf warrior with a shield: a straightforward melee fight. He is a target of an Alliance quest.",
    esES = "Un guerrero enano con escudo: combate cuerpo a cuerpo directo. Es objetivo de una misión de la Alianza.",
    deDE = "Ein Zwergenkrieger mit Schild: ein unkomplizierter Nahkampf. Er ist Ziel einer Allianzquest.", frFR = "Un guerrier nain avec bouclier : un combat au corps à corps simple. Il est la cible d'une quête de l'Alliance.", itIT = "Un guerriero nanico con scudo: scontro in mischia semplice. È l'obiettivo di una missione dell'Alleanza.", ptBR = "Um guerreiro anão com escudo: luta corpo a corpo direta. É alvo de uma missão da Aliança.", ruRU = "Дворф-воин со щитом: простой ближний бой. Он цель задания Альянса.", koKR = "방패를 든 드워프 전사로 단순한 근접전입니다. 얼라이언스 퀘스트 대상입니다.", zhCN = "持盾的矮人战士，直接的近战战斗。他是联盟任务的目标。", zhTW = "持盾的矮人戰士，直接的近戰戰鬥。他是聯盟任務的目標。",
  },
  [2758] = { -- Hamhock (The Stockade)
    enUS = "Ogre caster with chain lightning and bloodlust: don't bunch up, and purge or dispel his bloodlust if you can.",
    esES = "Ogro lanzador con cadena de relámpagos y ansia de sangre: no os amontonéis y púrgale el ansia de sangre si podéis.",
    deDE = "Oger mit Kettenblitzschlag und Kampfrausch: steht nicht zu eng und entfernt seinen Kampfrausch, wenn ihr könnt.", frFR = "Ogre lanceur d'éclairs en chaîne et de furie sanguinaire : ne restez pas groupés et purgez sa furie si possible.", itIT = "Ogre che lancia catena di fulmini e sete di sangue: non ammassatevi ed eliminate il suo potenziamento se potete.", ptBR = "Ogro com cadeia de raios e sede de sangue: não fiquem amontoados e expurguem a sede de sangue se puderem.", ruRU = "Огр с цепной молнией и жаждой крови: не стойте кучей и снимайте с него жажду крови, если можете.", koKR = "연쇄 번개와 피의 욕망을 쓰는 오우거입니다. 뭉치지 말고 가능하면 피의 욕망을 정화하세요.", zhCN = "会施放闪电链和嗜血术的食人魔，不要挤在一起，能驱散就驱散他的嗜血。", zhTW = "會施放閃電鏈和嗜血術的食人魔，不要擠在一起，能驅散就驅散他的嗜血。",
  },
  [2759] = { -- Dextren Ward (The Stockade)
    enUS = "His shout fears the group: fight him away from other prisoners so fleeing players don't pull more.",
    esES = "Su grito asusta al grupo: pelea lejos de otros presos para que quien huya no atraiga a más.",
    deDE = "Sein Schrei versetzt die Gruppe in Furcht: kämpft fern von anderen Gefangenen, damit Fliehende nicht mehr anlocken.", frFR = "Son cri effraie le groupe : combattez-le loin des autres prisonniers pour que les fuyards n'en attirent pas d'autres.", itIT = "Il suo urlo spaventa il gruppo: combattilo lontano dagli altri prigionieri così chi fugge non ne attira altri.", ptBR = "O grito dele amedronta o grupo: lute longe de outros prisioneiros para quem fugir não puxar mais.", ruRU = "Его крик пугает группу: деритесь подальше от других заключённых, чтобы убегающие не притянули новых.", koKR = "외침으로 파티에 공포를 겁니다. 도망치는 플레이어가 다른 죄수를 끌지 않도록 떨어진 곳에서 싸우세요.", zhCN = "他的怒吼会恐惧全队，远离其他囚犯作战，免得逃跑的队友引来更多敌人。", zhTW = "他的怒吼會恐懼全隊，遠離其他囚犯作戰，免得逃跑的隊友引來更多敵人。",
  },
  [2760] = { -- Bazil Thredd (The Stockade)
    enUS = "Leader of the riot; his smoke bombs stun nearby players. His head is needed for a Stormwind quest.",
    esES = "El cabecilla del motín; sus bombas de humo aturden a los cercanos. Su cabeza hace falta para una misión de Ventormenta.",
    deDE = "Anführer des Aufstands; seine Rauchbomben betäuben Spieler in der Nähe. Sein Kopf wird für eine Quest in Sturmwind gebraucht.", frFR = "Meneur de l'émeute ; ses bombes fumigènes étourdissent les joueurs proches. Sa tête sert à une quête de Hurlevent.", itIT = "Capo della rivolta; le sue bombe fumogene stordiscono chi è vicino. La sua testa serve per una missione di Roccavento.", ptBR = "Líder do motim; as bombas de fumaça atordoam quem está perto. A cabeça dele é necessária para uma missão de Ventobravo.", ruRU = "Главарь бунта; его дымовые шашки оглушают стоящих рядом. Его голова нужна для задания Штормграда.", koKR = "폭동의 우두머리로, 연막탄으로 주변을 기절시킵니다. 그의 머리는 스톰윈드 퀘스트에 필요합니다.", zhCN = "暴动的首领，烟雾弹会击晕附近的玩家。他的头颅是暴风城任务物品。", zhTW = "暴動的首領，煙霧彈會擊暈附近的玩家。他的頭顱是暴風城任務物品。",
  },
  -- The Deadmines
  [2741] = { -- Rhahk'Zor (The Deadmines)
    enUS = "Ogre foreman who stuns with a heavy slam. The door behind him opens when he dies.",
    esES = "Capataz ogro que aturde con un golpe fuerte. La puerta que tiene detrás se abre cuando muere.",
    deDE = "Ogervorarbeiter, der mit einem schweren Hieb betäubt. Die Tür hinter ihm öffnet sich, wenn er stirbt.", frFR = "Contremaître ogre qui étourdit d'un coup puissant. La porte derrière lui s'ouvre à sa mort.", itIT = "Caposquadra ogre che stordisce con un colpo pesante. La porta dietro di lui si apre quando muore.", ptBR = "Capataz ogro que atordoa com um golpe pesado. A porta atrás dele abre quando ele morre.", ruRU = "Огр-надсмотрщик, оглушающий мощным ударом. Дверь за ним открывается после его смерти.", koKR = "강타로 기절시키는 오우거 감독관입니다. 죽으면 뒤쪽 문이 열립니다.", zhCN = "食人魔工头，重击会击晕目标。他死后身后的门会打开。", zhTW = "食人魔工頭，重擊會擊暈目標。他死後身後的門會打開。",
  },
  [2742] = { -- Sneed (The Deadmines)
    enUS = "Destroy his shredder first; Sneed jumps out and fights on foot. His death opens the next door.",
    esES = "Destruye primero su trituradora; Sneed salta fuera y pelea a pie. Su muerte abre la siguiente puerta.",
    deDE = "Zerstört zuerst seinen Schredder; Sneed springt heraus und kämpft zu Fuß weiter. Sein Tod öffnet die nächste Tür.", frFR = "Détruisez d'abord son déchiqueteur ; Sneed saute dehors et se bat à pied. Sa mort ouvre la porte suivante.", itIT = "Distruggi prima il suo trituratore; Sneed salta fuori e combatte a piedi. La sua morte apre la porta successiva.", ptBR = "Destrua primeiro o retalhador; Sneed pula para fora e luta a pé. A morte dele abre a próxima porta.", ruRU = "Сначала уничтожьте его крошшер; Снид выпрыгнет и продолжит бой пешком. Его смерть открывает следующую дверь.", koKR = "먼저 벌목기를 부수면 스니드가 뛰어내려 싸웁니다. 그가 죽으면 다음 문이 열립니다.", zhCN = "先摧毁他的伐木机，斯尼德会跳出来徒步作战。他死后下一扇门会打开。", zhTW = "先摧毀他的伐木機，斯尼德會跳出來徒步作戰。他死後下一扇門會打開。",
  },
  [3676] = { -- Miner Johnson (The Deadmines)
    enUS = "Rare elite that doesn't always appear in the mine tunnels. Optional: tank him away from the miner packs.",
    esES = "Élite raro que no siempre aparece en los túneles de la mina. Opcional: tanquéalo lejos de los grupos de mineros.",
    deDE = "Seltener Elitegegner, der nicht immer in den Minentunneln erscheint. Optional: tankt ihn fern der Minenarbeitergruppen.", frFR = "Élite rare qui n'apparaît pas toujours dans les tunnels de la mine. Facultatif : tankez-le loin des groupes de mineurs.", itIT = "Élite raro che non sempre compare nei tunnel della miniera. Facoltativo: tankalo lontano dai gruppi di minatori.", ptBR = "Elite raro que nem sempre aparece nos túneis da mina. Opcional: tanque-o longe dos grupos de mineradores.", ruRU = "Редкий элитный противник, который не всегда появляется в шахтах. Необязателен: танкуйте его вдали от шахтёров.", koKR = "광산 갱도에 항상 나타나지는 않는 희귀 정예입니다. 선택 사항이며, 광부 무리와 떨어진 곳에서 상대하세요.", zhCN = "不一定会出现在矿道里的稀有精英，可选击杀，把他拉离矿工群再打。", zhTW = "不一定會出現在礦道裡的稀有精英，可選擊殺，把他拉離礦工群再打。",
  },
  [2743] = { -- Gilnid (The Deadmines)
    enUS = "Clear the goblin workers around the foundry before pulling him, so they don't join the fight.",
    esES = "Limpia a los trabajadores goblin de la fundición antes de atraerlo para que no se unan al combate.",
    deDE = "Räumt die Goblinarbeiter in der Gießerei weg, bevor ihr ihn angreift, damit sie nicht mitkämpfen.", frFR = "Éliminez les ouvriers gobelins de la fonderie avant de l'attirer, pour qu'ils ne se joignent pas au combat.", itIT = "Elimina gli operai goblin della fonderia prima di attirarlo, così non si uniscono allo scontro.", ptBR = "Limpe os trabalhadores goblins da fundição antes de puxá-lo, para não entrarem na luta.", ruRU = "Перед боем перебейте гоблинов-рабочих в литейной, чтобы они не присоединились.", koKR = "끌어오기 전에 제련소 주변의 고블린 일꾼을 먼저 처리해 전투에 합류하지 않게 하세요.", zhCN = "拉他之前先清理铸造厂周围的地精工人，免得他们加入战斗。", zhTW = "拉他之前先清理鑄造廠周圍的地精工人，免得他們加入戰鬥。",
  },
  [2744] = { -- Captain Greenskin (The Deadmines)
    enUS = "On the ship's deck with goblin helpers; he cleaves, so keep everyone except the tank behind him.",
    esES = "En la cubierta del barco con ayudantes goblin; da golpes amplios, así que todos detrás salvo el tanque.",
    deDE = "Auf dem Schiffsdeck mit Goblinhelfern; er spaltet, also stehen alle außer dem Tank hinter ihm.", frFR = "Sur le pont du navire avec des aides gobelins ; il frappe en arc, tout le monde sauf le tank derrière lui.", itIT = "Sul ponte della nave con aiutanti goblin; colpisce ad arco, quindi tutti dietro di lui tranne il tank.", ptBR = "No convés do navio com ajudantes goblins; ele golpeia em arco, então todos atrás dele menos o tanque.", ruRU = "На палубе корабля с гоблинами-помощниками; бьёт по площади перед собой, все кроме танка — за спиной.", koKR = "고블린 부하와 함께 갑판에 있습니다. 범위 공격을 하니 방어 전담 외에는 뒤에 서세요.", zhCN = "在船甲板上，有地精帮手。他会顺劈，除坦克外都站到他身后。", zhTW = "在船甲板上，有地精幫手。他會順劈，除坦克外都站到他身後。",
  },
  [2745] = { -- Mr. Smite (The Deadmines)
    enUS = "At set health levels he stuns everyone and runs to his chest to swap weapons; use the pause to heal up.",
    esES = "A ciertos niveles de salud aturde a todos y va a su cofre a cambiar de arma; aprovecha la pausa para curar.",
    deDE = "Bei bestimmten Gesundheitswerten betäubt er alle und läuft zu seiner Truhe, um die Waffe zu wechseln; nutzt die Pause zum Heilen.", frFR = "À certains seuils de vie, il étourdit tout le monde et court changer d'arme à son coffre ; profitez-en pour soigner.", itIT = "A certe soglie di salute stordisce tutti e corre al baule a cambiare arma; approfitta della pausa per curare.", ptBR = "Em certos níveis de vida ele atordoa todos e corre ao baú para trocar de arma; use a pausa para curar.", ruRU = "На определённом уровне здоровья он оглушает всех и бежит к сундуку сменить оружие; используйте паузу для лечения.", koKR = "일정 생명력마다 모두를 기절시키고 상자로 달려가 무기를 바꿉니다. 그 틈에 치유하세요.", zhCN = "血量到一定程度会击晕全队并跑到箱子旁换武器，趁空档回血。", zhTW = "血量到一定程度會擊暈全隊並跑到箱子旁換武器，趁空檔回血。",
  },
  [2746] = { -- Cookie (The Deadmines)
    enUS = "The murloc cook stops to cook food that heals him: keep the damage high to outpace it.",
    esES = "El cocinero múrloc se para a cocinar comida que lo cura: mantén el daño alto para superarlo.",
    deDE = "Der Murlockoch kocht zwischendurch Essen, das ihn heilt: haltet den Schaden hoch, um das zu überbieten.", frFR = "Le cuisinier murloc s'arrête pour cuisiner un plat qui le soigne : gardez des dégâts élevés.", itIT = "Il cuoco murloc si ferma a cucinare cibo che lo cura: mantieni alto il danno per superarlo.", ptBR = "O cozinheiro murloc para para cozinhar comida que o cura: mantenha o dano alto para superar.", ruRU = "Мурлок-повар готовит еду, которая его лечит: держите урон высоким, чтобы перебить лечение.", koKR = "멀록 요리사가 요리를 해 체력을 회복합니다. 높은 공격력으로 회복량을 앞지르세요.", zhCN = "鱼人厨师会停下做菜给自己回血，保持高输出压过他的治疗。", zhTW = "魚人廚師會停下做菜給自己回血，保持高輸出壓過他的治療。",
  },
  [2747] = { -- Edwin VanCleef (The Deadmines)
    enUS = "Calls Defias helpers as his health drops: keep crowd control ready. He drops a letter that starts a Stormwind quest.",
    esES = "Llama a ayudantes Defias según pierde salud: ten listo el control de masas. Suelta una carta que inicia una misión de Ventormenta.",
    deDE = "Ruft Defias-Helfer, wenn seine Gesundheit sinkt: haltet Kontrolleffekte bereit. Er hinterlässt einen Brief, der eine Quest in Sturmwind startet.", frFR = "Appelle des aides Défias quand sa vie baisse : gardez du contrôle prêt. Il laisse une lettre qui lance une quête de Hurlevent.", itIT = "Richiama aiutanti Defias quando la salute cala: tieni pronto il controllo. Lascia una lettera che avvia una missione di Roccavento.", ptBR = "Chama ajudantes Défias conforme perde vida: deixe controle de grupo pronto. Ele larga uma carta que inicia uma missão de Ventobravo.", ruRU = "По мере потери здоровья зовёт помощников Братства: держите контроль наготове. С него падает письмо, начинающее задание Штормграда.", koKR = "생명력이 줄면 데피아즈 부하를 부릅니다. 군중 제어를 준비하세요. 스톰윈드 퀘스트를 시작하는 편지를 떨어뜨립니다.", zhCN = "血量下降时会召唤迪菲亚帮手，准备好控制技能。他掉落一封开启暴风城任务的信。", zhTW = "血量下降時會召喚迪菲亞幫手，準備好控制技能。他掉落一封開啟暴風城任務的信。",
  },
  -- Wailing Caverns
  [585] = { -- Lady Anacondra (Wailing Caverns)
    enUS = "Druid of the Fang: interrupt her healing and dispel her sleep from party members.",
    esES = "Druida del Colmillo: interrumpe sus curaciones y disipa el sueño que lanza al grupo.",
    deDE = "Druidin des Giftzahns: unterbrecht ihre Heilung und bannt ihren Schlaf von Gruppenmitgliedern.", frFR = "Druidesse du Croc : interrompez ses soins et dissipez le sommeil qu'elle lance sur le groupe.", itIT = "Druida della Zanna: interrompi le sue cure e dissipa il sonno che lancia sul gruppo.", ptBR = "Druida da Presa: interrompa as curas dela e dissipe o sono do grupo.", ruRU = "Друид Клыка: прерывайте её лечение и рассеивайте сон с членов группы.", koKR = "송곳니 드루이드입니다. 치유를 차단하고 파티원에게 건 수면을 해제하세요.", zhCN = "尖牙德鲁伊：打断她的治疗，驱散队友身上的沉睡。", zhTW = "尖牙德魯伊：打斷她的治療，驅散隊友身上的沉睡。",
  },
  [586] = { -- Lord Cobrahn (Wailing Caverns)
    enUS = "Puts players to sleep and later turns into a large serpent with a poisonous bite: dispel sleep and cure poison.",
    esES = "Duerme a los jugadores y luego se transforma en una gran serpiente de mordisco venenoso: disipa el sueño y cura el veneno.",
    deDE = "Versetzt Spieler in Schlaf und verwandelt sich später in eine große Schlange mit Giftbiss: bannt den Schlaf und entfernt Gift.", frFR = "Endort des joueurs puis se change en grand serpent à la morsure venimeuse : dissipez le sommeil et soignez le poison.", itIT = "Addormenta i giocatori e poi diventa un grosso serpente dal morso velenoso: dissipa il sonno e cura il veleno.", ptBR = "Faz jogadores dormirem e depois vira uma grande serpente de mordida venenosa: dissipe o sono e cure o veneno.", ruRU = "Усыпляет игроков, а потом превращается в большого змея с ядовитым укусом: рассеивайте сон и снимайте яд.", koKR = "플레이어를 재우고, 나중에 독이 있는 큰 뱀으로 변합니다. 수면과 독을 해제하세요.", zhCN = "会让玩家沉睡，之后变成带毒的大蛇：驱散沉睡并解毒。", zhTW = "會讓玩家沉睡，之後變成帶毒的大蛇：驅散沉睡並解毒。",
  },
  [587] = { -- Kresh (Wailing Caverns)
    enUS = "A giant armored turtle near the water. Optional and harmless: a slow fight against heavy armor.",
    esES = "Una tortuga gigante acorazada junto al agua. Opcional e inofensiva: un combate lento por su armadura.",
    deDE = "Eine riesige gepanzerte Schildkröte am Wasser. Optional und harmlos: ein zäher Kampf gegen viel Rüstung.", frFR = "Une tortue géante cuirassée près de l'eau. Facultative et inoffensive : un combat lent à cause de son armure.", itIT = "Una tartaruga gigante corazzata vicino all'acqua. Facoltativa e innocua: scontro lento per la sua armatura.", ptBR = "Uma tartaruga gigante blindada perto da água. Opcional e inofensiva: luta lenta pela armadura.", ruRU = "Гигантская бронированная черепаха у воды. Необязательна и безобидна: бой затянется из-за брони.", koKR = "물가의 거대한 갑옷 거북입니다. 선택 사항이고 위험하지 않지만 방어도가 높아 오래 걸립니다.", zhCN = "水边的巨型装甲龟，可选且无害，只是护甲高打得慢。", zhTW = "水邊的巨型裝甲龜，可選且無害，只是護甲高打得慢。",
  },
  [588] = { -- Lord Pythas (Wailing Caverns)
    enUS = "Druid of the Fang: interrupt his healing, dispel sleep, and expect a thunderclap in melee.",
    esES = "Druida del Colmillo: interrumpe sus curaciones, disipa el sueño y cuenta con un atronador en cuerpo a cuerpo.",
    deDE = "Druide des Giftzahns: unterbrecht seine Heilung, bannt den Schlaf und rechnet im Nahkampf mit Donnerknall.", frFR = "Druide du Croc : interrompez ses soins, dissipez le sommeil et attendez-vous à un coup de tonnerre au contact.", itIT = "Druido della Zanna: interrompi le sue cure, dissipa il sonno e aspettati un tuono in mischia.", ptBR = "Druida da Presa: interrompa as curas, dissipe o sono e espere um trovão no corpo a corpo.", ruRU = "Друид Клыка: прерывайте его лечение, рассеивайте сон и ждите громового удара в ближнем бою.", koKR = "송곳니 드루이드입니다. 치유를 차단하고 수면을 해제하며, 근접에서는 천둥벼락에 대비하세요.", zhCN = "尖牙德鲁伊：打断治疗、驱散沉睡，近战要注意他的雷霆一击。", zhTW = "尖牙德魯伊：打斷治療、驅散沉睡，近戰要注意他的雷霆一擊。",
  },
  [589] = { -- Skum (Wailing Caverns)
    enUS = "Optional thunder lizard in the water channels; a short, simple fight.",
    esES = "Lagarto del trueno opcional en los canales de agua; un combate corto y sencillo.",
    deDE = "Optionale Donnerechse in den Wasserkanälen; ein kurzer, einfacher Kampf.", frFR = "Lézard-tonnerre facultatif dans les canaux ; un combat court et simple.", itIT = "Lucertola del tuono facoltativa nei canali d'acqua; uno scontro breve e semplice.", ptBR = "Lagarto-trovão opcional nos canais de água; uma luta curta e simples.", ruRU = "Необязательный громоящер в водных каналах; короткий и простой бой.", koKR = "수로에 있는 선택 사항인 천둥 도마뱀입니다. 짧고 쉬운 전투입니다.", zhCN = "水道里可选的雷霆蜥蜴，战斗简短简单。", zhTW = "水道裡可選的雷霆蜥蜴，戰鬥簡短簡單。",
  },
  [590] = { -- Lord Serpentis (Wailing Caverns)
    enUS = "Druid of the Fang: interrupt his heals and dispel sleep quickly.",
    esES = "Druida del Colmillo: interrumpe sus curaciones y disipa el sueño enseguida.",
    deDE = "Druide des Giftzahns: unterbrecht seine Heilungen und bannt Schlaf schnell.", frFR = "Druide du Croc : interrompez ses soins et dissipez vite le sommeil.", itIT = "Druido della Zanna: interrompi le sue cure e dissipa subito il sonno.", ptBR = "Druida da Presa: interrompa as curas e dissipe o sono rapidamente.", ruRU = "Друид Клыка: прерывайте его лечение и быстро рассеивайте сон.", koKR = "송곳니 드루이드입니다. 치유를 차단하고 수면을 빨리 해제하세요.", zhCN = "尖牙德鲁伊：打断他的治疗，尽快驱散沉睡。", zhTW = "尖牙德魯伊：打斷他的治療，盡快驅散沉睡。",
  },
  [591] = { -- Verdan the Everliving (Wailing Caverns)
    enUS = "His grasping vines knock down everyone nearby: keep healers at range.",
    esES = "Sus lianas atrapadoras derriban a todos los cercanos: que los sanadores se queden a distancia.",
    deDE = "Seine greifenden Ranken werfen alle in der Nähe zu Boden: Heiler bleiben auf Abstand.", frFR = "Ses lianes agrippantes renversent tous ceux qui sont proches : soigneurs à distance.", itIT = "I suoi viticci afferranti atterrano tutti quelli vicini: i guaritori restino a distanza.", ptBR = "As vinhas dele derrubam todos por perto: curadores à distância.", ruRU = "Его хватающие лозы сбивают с ног всех рядом: лекарям лучше стоять поодаль.", koKR = "휘감는 덩굴로 주변을 넘어뜨립니다. 치유사는 거리를 두세요.", zhCN = "缠绕藤蔓会击倒附近所有人，治疗保持远距离。", zhTW = "纏繞藤蔓會擊倒附近所有人，治療保持遠距離。",
  },
  [592] = { -- Mutanus the Devourer (Wailing Caverns)
    enUS = "Appears only after the four Fang druids are dead and Naralex's disciple finishes his ritual. His nightmare puts a player to sleep.",
    esES = "Solo aparece tras morir los cuatro druidas del Colmillo y acabar el discípulo de Naralex su ritual. Su pesadilla duerme a un jugador.",
    deDE = "Erscheint erst, wenn die vier Druiden des Giftzahns tot sind und Naralex' Jünger sein Ritual beendet. Sein Albtraum lässt einen Spieler einschlafen.", frFR = "N'apparaît qu'une fois les quatre druides du Croc morts et le rituel du disciple de Naralex terminé. Son cauchemar endort un joueur.", itIT = "Compare solo dopo la morte dei quattro druidi della Zanna e la fine del rituale del discepolo di Naralex. Il suo incubo addormenta un giocatore.", ptBR = "Só aparece depois que os quatro druidas da Presa morrem e o discípulo de Naralex termina o ritual. O pesadelo dele faz um jogador dormir.", ruRU = "Появляется, только когда четверо друидов Клыка мертвы и ученик Наралекса завершил ритуал. Его кошмар усыпляет игрока.", koKR = "송곳니 드루이드 넷이 모두 죽고 나랄렉스의 신봉자가 의식을 마쳐야 나타납니다. 악몽으로 한 명을 재웁니다.", zhCN = "必须先击杀四名尖牙德鲁伊，并让纳拉雷克斯的信徒完成仪式才会出现。他的梦魇会让一名玩家沉睡。", zhTW = "必須先擊殺四名尖牙德魯伊，並讓納拉雷克斯的信徒完成儀式才會出現。他的夢魘會讓一名玩家沉睡。",
  },
  -- Razorfen Kraul
  [2773] = { -- Roogug (Razorfen Kraul)
    enUS = "Quilboar elite among other packs: pull him away from them and focus him down.",
    esES = "Élite jabaespín rodeado de otros grupos: apártalo de ellos y céntrate en él.",
    deDE = "Stacheleber-Elite zwischen anderen Gruppen: zieht ihn von ihnen weg und konzentriert euch auf ihn.", frFR = "Élite huran entouré d'autres groupes : éloignez-le d'eux et concentrez-vous sur lui.", itIT = "Élite verrospino tra altri gruppi: allontanalo da loro e concentrati su di lui.", ptBR = "Elite tabaroto entre outros grupos: afaste-o deles e foque nele.", ruRU = "Элитный свинобраз среди других групп: отведите его от них и бейте только его.", koKR = "다른 무리 사이에 있는 가시멧돼지 정예입니다. 무리에서 떼어 내고 집중 공격하세요.", zhCN = "身处其他怪群之间的野猪人精英，把他拉开后集中击杀。", zhTW = "身處其他怪群之間的野豬人精英，把他拉開後集中擊殺。",
  },
  [2774] = { -- Aggem Thorncurse (Razorfen Kraul)
    enUS = "Heals himself and his allies and calls a boar spirit: interrupt the heals and kill the spirit quickly.",
    esES = "Se cura a sí mismo y a sus aliados e invoca un espíritu de jabalí: interrumpe las curas y mata al espíritu rápido.",
    deDE = "Heilt sich und seine Verbündeten und ruft einen Ebergeist: unterbrecht die Heilungen und tötet den Geist schnell.", frFR = "Se soigne, soigne ses alliés et invoque un esprit de sanglier : interrompez les soins et tuez vite l'esprit.", itIT = "Cura sé e i suoi alleati ed evoca uno spirito di cinghiale: interrompi le cure e uccidi subito lo spirito.", ptBR = "Cura a si e aos aliados e invoca um espírito de javali: interrompa as curas e mate o espírito depressa.", ruRU = "Лечит себя и союзников и призывает духа кабана: прерывайте лечение и быстро убейте духа.", koKR = "자신과 아군을 치유하고 멧돼지 정령을 부릅니다. 치유를 차단하고 정령을 빨리 처치하세요.", zhCN = "会治疗自己和同伴并召唤野猪之灵，打断治疗并迅速击杀灵魂。", zhTW = "會治療自己和同伴並召喚野豬之靈，打斷治療並迅速擊殺靈魂。",
  },
  [2775] = { -- Death Speaker Jargba (Razorfen Kraul)
    enUS = "Can take control of a party member: be ready to crowd-control them instead of killing them.",
    esES = "Puede controlar la mente de alguien del grupo: prepárate para inmovilizarlo en vez de matarlo.",
    deDE = "Kann ein Gruppenmitglied übernehmen: haltet Kontrolleffekte bereit, statt es zu töten.", frFR = "Peut contrôler un membre du groupe : préparez du contrôle plutôt que de le tuer.", itIT = "Può controllare un membro del gruppo: preparati a neutralizzarlo invece di ucciderlo.", ptBR = "Pode controlar um membro do grupo: esteja pronto para neutralizá-lo em vez de matá-lo.", ruRU = "Может подчинить члена группы: будьте готовы обездвижить его, а не убивать.", koKR = "파티원을 정신 지배할 수 있습니다. 죽이지 말고 군중 제어로 묶어 두세요.", zhCN = "会精神控制一名队友，准备好控制技能而不是击杀他。", zhTW = "會精神控制一名隊友，準備好控制技能而不是擊殺他。",
  },
  [2776] = { -- Overlord Ramtusk (Razorfen Kraul)
    enUS = "Quilboar warlord with guards around him: clear or control the guards, then tank him away from the group.",
    esES = "Señor de la guerra jabaespín con guardias alrededor: elimina o controla a los guardias y luego tanquéalo lejos del grupo.",
    deDE = "Stacheleber-Kriegsherr mit Wachen: räumt oder kontrolliert die Wachen und tankt ihn dann abseits der Gruppe.", frFR = "Seigneur de guerre huran entouré de gardes : éliminez ou contrôlez les gardes, puis tankez-le à l'écart.", itIT = "Signore della guerra verrospino con guardie attorno: elimina o controlla le guardie e poi tankalo lontano dal gruppo.", ptBR = "Senhor da guerra tabaroto com guardas em volta: elimine ou controle os guardas e tanque-o longe do grupo.", ruRU = "Вожак свинобразов в окружении стражи: уберите или обездвижьте стражу, потом танкуйте его в стороне.", koKR = "경비병에 둘러싸인 가시멧돼지 전쟁군주입니다. 경비병을 처리하거나 묶고 파티와 떨어진 곳에서 방어하세요.", zhCN = "身边有护卫的野猪人督军，先清理或控制护卫，再把他拉离队伍坦住。", zhTW = "身邊有護衛的野豬人督軍，先清理或控制護衛，再把他拉離隊伍坦住。",
  },
  [2777] = { -- Agathelos the Raging (Razorfen Kraul)
    enUS = "A huge boar that fears with its roar and becomes enraged: fear protection helps, and keep the healer in range.",
    esES = "Un jabalí enorme que asusta con su rugido y se enfurece: la protección contra miedo ayuda y el sanador no debe alejarse.",
    deDE = "Ein riesiger Eber, der mit seinem Brüllen Furcht auslöst und wütend wird: Furchtschutz hilft, und bleibt in Heilerreichweite.", frFR = "Un énorme sanglier qui effraie par son rugissement et s'enrage : une protection contre la peur aide, restez à portée du soigneur.", itIT = "Un enorme cinghiale che spaventa col ruggito e si infuria: la protezione dalla paura aiuta, resta a portata del guaritore.", ptBR = "Um javali enorme que amedronta com o rugido e se enfurece: proteção contra medo ajuda, e fique ao alcance do curador.", ruRU = "Огромный кабан, который пугает рёвом и впадает в ярость: пригодится защита от страха, держитесь рядом с лекарем.", koKR = "포효로 공포를 걸고 격노하는 거대한 멧돼지입니다. 공포 방지가 유용하며 치유사 사거리를 유지하세요.", zhCN = "巨大的野猪，咆哮会恐惧并会激怒，防恐惧技能很有用，留在治疗范围内。", zhTW = "巨大的野豬，咆哮會恐懼並會激怒，防恐懼技能很有用，留在治療範圍內。",
  },
  [2778] = { -- Charlga Razorflank (Razorfen Kraul)
    enUS = "Quilboar crone who heals herself and her guards: interrupt her heals and dispel her renew.",
    esES = "Vieja jabaespín que se cura a sí misma y a sus guardias: interrumpe sus curas y disipa su renovar.",
    deDE = "Stacheleber-Vettel, die sich und ihre Wachen heilt: unterbrecht ihre Heilungen und bannt ihre Erneuerung.", frFR = "Vieille hurane qui se soigne et soigne ses gardes : interrompez ses soins et dissipez sa rénovation.", itIT = "Vecchia verrospino che cura sé e le sue guardie: interrompi le sue cure e dissipa il suo rinnovamento.", ptBR = "Velha tabarota que cura a si e aos guardas: interrompa as curas e dissipe a renovação.", ruRU = "Старуха-свинобраз, лечащая себя и стражей: прерывайте лечение и рассеивайте её обновление.", koKR = "자신과 경비병을 치유하는 가시멧돼지 노파입니다. 치유를 차단하고 소생을 해제하세요.", zhCN = "会治疗自己和护卫的野猪人老妪，打断她的治疗并驱散恢复。", zhTW = "會治療自己和護衛的野豬人老嫗，打斷她的治療並驅散恢復。",
  },
  -- Blackfathom Deeps
  [2916] = { -- Ghamoo-ra (Blackfathom Deeps)
    enUS = "A giant, heavily armored turtle: slow but simple. Physical attackers will feel the armor.",
    esES = "Una tortuga gigante muy acorazada: lenta pero sencilla. El daño físico notará su armadura.",
    deDE = "Eine riesige, schwer gepanzerte Schildkröte: langsam, aber einfach. Physischer Schaden leidet unter der Rüstung.", frFR = "Une tortue géante lourdement cuirassée : lente mais simple. Les dégâts physiques sentiront l'armure.", itIT = "Una tartaruga gigante molto corazzata: lenta ma semplice. Il danno fisico risente dell'armatura.", ptBR = "Uma tartaruga gigante muito blindada: lenta, mas simples. Dano físico sofre com a armadura.", ruRU = "Гигантская черепаха в тяжёлой броне: медленно, но просто. Физическому урону мешает броня.", koKR = "방어도가 높은 거대 거북입니다. 느리지만 단순하며, 물리 공격은 방어도의 영향을 받습니다.", zhCN = "护甲很厚的巨龟，打得慢但简单，物理伤害会被护甲削弱。", zhTW = "護甲很厚的巨龜，打得慢但簡單，物理傷害會被護甲削弱。",
  },
  [2915] = { -- Lady Sarevess (Blackfathom Deeps)
    enUS = "Naga with two guards: her forked lightning hits several players in front of her, so don't bunch up there. Handle the guards first.",
    esES = "Naga con dos guardias: su relámpago bifurcado alcanza a varios delante de ella, así que no os juntéis ahí. Ocúpate antes de los guardias.",
    deDE = "Naga mit zwei Wachen: ihr gegabelter Blitz trifft mehrere Spieler vor ihr, also nicht dort zusammenstehen. Kümmert euch zuerst um die Wachen.", frFR = "Naga avec deux gardes : son éclair fourchu touche plusieurs joueurs devant elle, ne restez pas groupés là. Occupez-vous d'abord des gardes.", itIT = "Naga con due guardie: il suo fulmine biforcuto colpisce più giocatori davanti a lei, non ammassatevi lì. Prima le guardie.", ptBR = "Naga com dois guardas: o raio bifurcado atinge vários jogadores à frente dela, não se amontoem ali. Cuide primeiro dos guardas.", ruRU = "Нага с двумя стражами: её раздвоенная молния бьёт нескольких игроков перед ней, не толпитесь там. Сначала разберитесь со стражей.", koKR = "경비병 둘을 거느린 나가입니다. 갈래 번개가 앞쪽 여러 명을 맞히니 정면에 뭉치지 마세요. 경비병을 먼저 처리하세요.", zhCN = "带着两名护卫的纳迦，叉状闪电会击中她前方多名玩家，别聚在正面。先处理护卫。", zhTW = "帶著兩名護衛的納迦，叉狀閃電會擊中她前方多名玩家，別聚在正面。先處理護衛。",
  },
  [2914] = { -- Geilhast (Blackfathom Deeps)
    enUS = "Murloc lord who roots players in place with a net: pull him out of the surrounding murlocs.",
    esES = "Señor múrloc que inmoviliza a los jugadores con una red: sácalo de entre los múrlocs que lo rodean.",
    deDE = "Murlocfürst, der Spieler mit einem Netz festhält: zieht ihn aus den Murlocs um ihn herum heraus.", frFR = "Seigneur murloc qui immobilise les joueurs avec un filet : éloignez-le des murlocs autour de lui.", itIT = "Signore murloc che blocca i giocatori con una rete: allontanalo dai murloc che lo circondano.", ptBR = "Senhor murloc que prende jogadores com uma rede: puxe-o para longe dos murlocs em volta.", ruRU = "Мурлок-владыка, обездвиживающий игроков сетью: выманите его из окружающих мурлоков.", koKR = "그물로 플레이어를 묶는 멀록 군주입니다. 주변 멀록에게서 떼어 내 싸우세요.", zhCN = "会用网定住玩家的鱼人领主，把他从周围的鱼人中拉出来。", zhTW = "會用網定住玩家的魚人領主，把他從周圍的魚人中拉出來。",
  },
  [2913] = { -- Lorgus Jett (Blackfathom Deeps)
    enUS = "Twilight shaman: interrupt his lightning bolts and dispel or purge his lightning shield.",
    esES = "Chamán Crepuscular: interrumpe sus descargas de relámpagos y púrgale el escudo de relámpagos.",
    deDE = "Schamane des Schattenhammers: unterbrecht seine Blitzschläge und entfernt seinen Blitzschlagschild.", frFR = "Chaman du Crépuscule : interrompez ses éclairs et purgez son bouclier de foudre.", itIT = "Sciamano del Crepuscolo: interrompi i suoi fulmini e rimuovi il suo scudo di fulmini.", ptBR = "Xamã do Crepúsculo: interrompa os raios e expurgue o escudo de raios.", ruRU = "Шаман Сумеречного Молота: прерывайте его молнии и снимайте щит молний.", koKR = "황혼의 주술사입니다. 번개 화살을 차단하고 번개 보호막을 정화하세요.", zhCN = "暮光萨满：打断他的闪电箭，驱散他的闪电之盾。", zhTW = "暮光薩滿：打斷他的閃電箭，驅散他的閃電之盾。",
  },
  [2912] = { -- Old Serra'kis (Blackfathom Deeps)
    enUS = "A shark in the flooded passage: you fight him underwater, so watch your breath bar.",
    esES = "Un tiburón en el pasaje inundado: se lucha bajo el agua, así que vigila la barra de respiración.",
    deDE = "Ein Hai im überfluteten Gang: der Kampf ist unter Wasser, achtet auf eure Atemleiste.", frFR = "Un requin dans le passage inondé : le combat se fait sous l'eau, surveillez votre souffle.", itIT = "Uno squalo nel passaggio allagato: si combatte sott'acqua, tieni d'occhio il respiro.", ptBR = "Um tubarão na passagem alagada: a luta é debaixo d'água, fique de olho no fôlego.", ruRU = "Акула в затопленном проходе: бой идёт под водой, следите за запасом воздуха.", koKR = "물에 잠긴 통로의 상어입니다. 물속에서 싸우니 호흡 막대를 확인하세요.", zhCN = "淹没通道里的鲨鱼，要在水下战斗，注意呼吸条。", zhTW = "淹沒通道裡的鯊魚，要在水下戰鬥，注意呼吸條。",
  },
  [2911] = { -- Twilight Lord Kelris (Blackfathom Deeps)
    enUS = "Puts a player to sleep and hits hard with shadow spells: dispel sleep. His head is a quest item.",
    esES = "Duerme a un jugador y golpea fuerte con sombras: disipa el sueño. Su cabeza es objeto de misión.",
    deDE = "Versetzt einen Spieler in Schlaf und trifft hart mit Schattenzaubern: bannt den Schlaf. Sein Kopf ist ein Questgegenstand.", frFR = "Endort un joueur et frappe fort avec des sorts d'ombre : dissipez le sommeil. Sa tête est un objet de quête.", itIT = "Addormenta un giocatore e colpisce forte con incantesimi d'ombra: dissipa il sonno. La sua testa è un oggetto di missione.", ptBR = "Faz um jogador dormir e bate forte com magias sombrias: dissipe o sono. A cabeça dele é item de missão.", ruRU = "Усыпляет игрока и сильно бьёт тёмной магией: рассеивайте сон. Его голова — предмет для задания.", koKR = "한 명을 재우고 암흑 주문으로 강하게 공격합니다. 수면을 해제하세요. 그의 머리는 퀘스트 아이템입니다.", zhCN = "会让一名玩家沉睡，暗影法术伤害很高，记得驱散沉睡。他的头颅是任务物品。", zhTW = "會讓一名玩家沉睡，暗影法術傷害很高，記得驅散沉睡。他的頭顱是任務物品。",
  },
  [2694] = { -- Baron Aquanis (Blackfathom Deeps)
    enUS = "Only appears when someone uses the Fathom Stone in the water; a frost caster. Horde players get a quest item from him.",
    esES = "Solo aparece si alguien usa la piedra de las profundidades del agua; lanza escarcha. La Horda obtiene de él un objeto de misión.",
    deDE = "Erscheint nur, wenn jemand den Tiefenstein im Wasser benutzt; ein Frostzauberer. Hordespieler erhalten von ihm einen Questgegenstand.", frFR = "N'apparaît que si quelqu'un utilise la pierre des profondeurs dans l'eau ; lanceur de givre. La Horde obtient de lui un objet de quête.", itIT = "Compare solo se qualcuno usa la pietra degli abissi nell'acqua; lancia incantesimi di gelo. L'Orda ottiene da lui un oggetto di missione.", ptBR = "Só aparece se alguém usar a pedra das profundezas na água; conjura gelo. A Horda pega dele um item de missão.", ruRU = "Появляется, только если кто-то использует камень глубин в воде; маг льда. Орда получает с него предмет для задания.", koKR = "누군가 물속의 심연의 돌을 사용해야 나타나는 냉기 시전자입니다. 호드는 그에게서 퀘스트 아이템을 얻습니다.", zhCN = "只有在水中使用深渊之石后才会出现，施放冰霜法术。部落玩家可从他身上获得任务物品。", zhTW = "只有在水中使用深淵之石後才會出現，施放冰霜法術。部落玩家可從他身上獲得任務物品。",
  },
  [2910] = { -- Aku'mai (Blackfathom Deeps)
    enUS = "Light the four braziers in the room after Kelris to open her gate; each wakes a wave of enemies. She breathes poison and enrages at low health.",
    esES = "Enciende los cuatro braseros de la sala de Kelris para abrir su puerta; cada uno despierta una oleada. Echa veneno y se enfurece con poca salud.",
    deDE = "Entzündet die vier Kohlenbecken nach Kelris, um ihr Tor zu öffnen; jedes ruft eine Welle Gegner. Sie speit Gift und wird bei wenig Gesundheit wütend.", frFR = "Allumez les quatre braseros après Kelris pour ouvrir sa porte ; chacun fait venir une vague d'ennemis. Elle crache du poison et s'enrage à faible vie.", itIT = "Accendi i quattro bracieri dopo Kelris per aprire il suo cancello; ognuno risveglia un'ondata di nemici. Sputa veleno e si infuria con poca salute.", ptBR = "Acenda os quatro braseiros depois de Kelris para abrir o portão; cada um desperta uma onda de inimigos. Ela solta veneno e se enfurece com pouca vida.", ruRU = "Зажгите четыре жаровни после Келриса, чтобы открыть её ворота; каждая призывает волну врагов. Она выдыхает яд и впадает в ярость при низком здоровье.", koKR = "켈리스 이후 화로 네 개를 밝혀야 문이 열리며, 화로마다 적이 몰려옵니다. 독을 뿜고 생명력이 낮으면 격노합니다.", zhCN = "在克尔里斯之后点燃四个火盆才能打开大门，每个火盆都会引来一波敌人。她会喷毒，低血量时激怒。", zhTW = "在克爾里斯之後點燃四個火盆才能打開大門，每個火盆都會引來一波敵人。她會噴毒，低血量時激怒。",
  },
  -- Uldaman
  [547] = { -- Revelosh (Uldaman)
    enUS = "Trogg caster with guards: deal with the guards first and interrupt his lightning.",
    esES = "Lanzador trogg con guardias: ocúpate antes de los guardias e interrumpe sus relámpagos.",
    deDE = "Troggzauberer mit Wachen: kümmert euch zuerst um die Wachen und unterbrecht seine Blitze.", frFR = "Lanceur de sorts trogg avec des gardes : occupez-vous d'abord des gardes et interrompez ses éclairs.", itIT = "Incantatore trogg con guardie: prima le guardie, poi interrompi i suoi fulmini.", ptBR = "Conjurador trogg com guardas: cuide primeiro dos guardas e interrompa os raios.", ruRU = "Трогг-заклинатель со стражей: сначала разберитесь со стражей и прерывайте его молнии.", koKR = "경비병을 거느린 트로그 시전자입니다. 경비병을 먼저 처리하고 번개를 차단하세요.", zhCN = "带护卫的穴居人施法者，先处理护卫，再打断他的闪电。", zhTW = "帶護衛的穴居人施法者，先處理護衛，再打斷他的閃電。",
  },
  [548] = { -- The Lost Dwarves (Uldaman)
    enUS = "Three dwarves fight at once: focus one at a time and control the others. Their chest waits behind them.",
    esES = "Tres enanos a la vez: céntrate en uno cada vez y controla a los demás. Su cofre está detrás de ellos.",
    deDE = "Drei Zwerge kämpfen gleichzeitig: konzentriert euch auf einen und kontrolliert die anderen. Ihre Truhe steht dahinter.", frFR = "Trois nains se battent ensemble : concentrez-vous sur un à la fois et contrôlez les autres. Leur coffre est derrière eux.", itIT = "Tre nani combattono insieme: concentrati su uno alla volta e controlla gli altri. Il loro forziere è dietro di loro.", ptBR = "Três anões lutam juntos: foque um de cada vez e controle os outros. O baú deles fica atrás.", ruRU = "Три дворфа сражаются вместе: бейте по одному, остальных контролируйте. Их сундук стоит позади.", koKR = "드워프 셋이 함께 싸웁니다. 한 명씩 집중하고 나머지는 묶으세요. 뒤에 그들의 상자가 있습니다.", zhCN = "三个矮人同时作战，逐个击杀并控制其他人。他们身后有宝箱。", zhTW = "三個矮人同時作戰，逐個擊殺並控制其他人。他們身後有寶箱。",
  },
  [549] = { -- Ironaya (Uldaman)
    enUS = "Stone keeper who knocks players away and stomps: tank her with a wall behind so nobody is thrown far.",
    esES = "Guardiana de piedra que lanza por los aires y pisotea: tanquéala con una pared detrás para que nadie salga despedido lejos.",
    deDE = "Steinwächterin, die Spieler wegschleudert und stampft: tankt sie mit einer Wand im Rücken, damit niemand weit fliegt.", frFR = "Gardienne de pierre qui projette les joueurs et piétine : tankez-la dos au mur pour que personne ne soit projeté loin.", itIT = "Guardiana di pietra che scaglia via i giocatori e pesta il suolo: tankala con un muro alle spalle così nessuno vola lontano.", ptBR = "Guardiã de pedra que arremessa jogadores e pisoteia: tanque-a de costas para a parede para ninguém voar longe.", ruRU = "Каменная хранительница, отбрасывающая игроков и топающая: танкуйте её спиной к стене, чтобы никого не отбросило далеко.", koKR = "플레이어를 밀쳐 내고 발 구르기를 하는 바위 문지기입니다. 벽을 등지고 방어해 멀리 날아가지 않게 하세요.", zhCN = "会击退并践踏的石头守护者，背靠墙坦她，免得有人被击飞太远。", zhTW = "會擊退並踐踏的石頭守護者，背靠牆坦她，免得有人被擊飛太遠。",
  },
  [1887] = { -- Obsidian Sentinel (Uldaman)
    enUS = "Breaks off small obsidian shards as it takes damage: kill or AoE the shards so they don't pile up.",
    esES = "Suelta pequeños fragmentos de obsidiana al recibir daño: mátalos o usa daño en área para que no se acumulen.",
    deDE = "Spaltet beim Erleiden von Schaden kleine Obsidiansplitter ab: tötet sie oder nutzt Flächenschaden, damit sie sich nicht häufen.", frFR = "Se détache en petits éclats d'obsidienne en subissant des dégâts : tuez-les ou utilisez des dégâts de zone.", itIT = "Perde piccole schegge di ossidiana quando subisce danni: uccidile o usa danni ad area così non si accumulano.", ptBR = "Solta pequenos fragmentos de obsidiana ao sofrer dano: mate-os ou use dano em área para não acumularem.", ruRU = "Получая урон, откалывает мелкие обсидиановые осколки: убивайте их или бейте по площади, чтобы не копились.", koKR = "피해를 입으면 작은 흑요석 파편이 떨어져 나옵니다. 쌓이지 않게 처치하거나 광역 공격하세요.", zhCN = "受到伤害时会分裂出黑曜石碎片，及时击杀或用范围伤害清理。", zhTW = "受到傷害時會分裂出黑曜石碎片，及時擊殺或用範圍傷害清理。",
  },
  [551] = { -- Ancient Stone Keeper (Uldaman)
    enUS = "Summons sand storms that wander the room: keep moving out of them while you burn him down.",
    esES = "Invoca tormentas de arena que recorren la sala: apártate de ellas mientras lo derribas.",
    deDE = "Beschwört Sandstürme, die durch den Raum ziehen: weicht ihnen aus, während ihr ihn bekämpft.", frFR = "Invoque des tempêtes de sable qui errent dans la salle : écartez-vous-en pendant que vous le tuez.", itIT = "Evoca tempeste di sabbia che vagano per la stanza: spostati per evitarle mentre lo abbatti.", ptBR = "Invoca tempestades de areia que vagam pela sala: saia delas enquanto o derruba.", ruRU = "Призывает песчаные бури, бродящие по залу: уходите от них, пока бьёте его.", koKR = "방 안을 떠도는 모래 폭풍을 소환합니다. 공격하는 동안 폭풍을 피해 움직이세요.", zhCN = "会召唤在房间里游荡的沙暴，输出的同时避开它们。", zhTW = "會召喚在房間裡遊蕩的沙暴，輸出的同時避開它們。",
  },
  [552] = { -- Galgann Firehammer (Uldaman)
    enUS = "Fire caster whose fire nova hits everyone nearby: ranged players and healers should stay back.",
    esES = "Lanzador de fuego cuya nova de fuego alcanza a todos los cercanos: los de distancia y los sanadores, atrás.",
    deDE = "Feuerzauberer, dessen Feuernova alle in der Nähe trifft: Fernkämpfer und Heiler bleiben auf Abstand.", frFR = "Lanceur de feu dont la nova de feu touche tous ceux qui sont proches : distance et soigneurs en retrait.", itIT = "Incantatore di fuoco la cui nova di fuoco colpisce tutti i vicini: chi attacca a distanza e i guaritori stiano indietro.", ptBR = "Conjurador de fogo cuja nova de fogo atinge todos por perto: quem ataca à distância e curadores, fiquem atrás.", ruRU = "Маг огня, чьё кольцо огня бьёт всех рядом: бойцам дальнего боя и лекарям держаться подальше.", koKR = "불꽃 회오리로 주변 모두를 공격하는 화염 시전자입니다. 원거리와 치유사는 떨어져 있으세요.", zhCN = "火焰施法者，火焰新星会伤害附近所有人，远程和治疗保持距离。", zhTW = "火焰施法者，火焰新星會傷害附近所有人，遠程和治療保持距離。",
  },
  [553] = { -- Grimlok (Uldaman)
    enUS = "Trogg chieftain with guards; he shrinks players and throws lightning. Purge his bloodlust if you can.",
    esES = "Caudillo trogg con guardias; encoge a los jugadores y lanza relámpagos. Púrgale el ansia de sangre si puedes.",
    deDE = "Trogghäuptling mit Wachen; er schrumpft Spieler und wirft Blitze. Entfernt seinen Kampfrausch, wenn ihr könnt.", frFR = "Chef trogg avec des gardes ; il rapetisse les joueurs et lance des éclairs. Purgez sa furie sanguinaire si possible.", itIT = "Capo trogg con guardie; rimpicciolisce i giocatori e lancia fulmini. Rimuovi la sua sete di sangue se puoi.", ptBR = "Chefe trogg com guardas; encolhe jogadores e lança raios. Expurgue a sede de sangue se puder.", ruRU = "Вождь троггов со стражей; уменьшает игроков и бросает молнии. Снимайте с него жажду крови, если можете.", koKR = "경비병을 거느린 트로그 족장으로, 플레이어를 축소시키고 번개를 던집니다. 가능하면 피의 욕망을 정화하세요.", zhCN = "带护卫的穴居人首领，会缩小玩家并施放闪电，能驱散就驱散他的嗜血。", zhTW = "帶護衛的穴居人首領，會縮小玩家並施放閃電，能驅散就驅散他的嗜血。",
  },
  [554] = { -- Archaedas (Uldaman)
    enUS = "Waking him also wakes the stone guardians around the room: kill the adds as they come and protect the healer.",
    esES = "Al despertarlo despiertan también los guardianes de piedra de la sala: mata a los añadidos según llegan y protege al sanador.",
    deDE = "Wenn er erwacht, erwachen auch die Steinwächter im Raum: tötet die Gegner, sobald sie kommen, und schützt den Heiler.", frFR = "Le réveiller réveille aussi les gardiens de pierre de la salle : tuez les renforts à mesure et protégez le soigneur.", itIT = "Svegliarlo risveglia anche i guardiani di pietra della sala: uccidi i rinforzi man mano e proteggi il guaritore.", ptBR = "Acordá-lo também acorda os guardiões de pedra da sala: mate os adicionais conforme chegam e proteja o curador.", ruRU = "Вместе с ним пробуждаются каменные стражи зала: убивайте помощников по мере появления и защищайте лекаря.", koKR = "그를 깨우면 방 안의 바위 수호자들도 깨어납니다. 나오는 대로 처치하고 치유사를 보호하세요.", zhCN = "唤醒他时，房间里的石头守卫也会苏醒，出来一个杀一个，并保护好治疗。", zhTW = "喚醒他時，房間裡的石頭守衛也會甦醒，出來一個殺一個，並保護好治療。",
  },
  -- Gnomeregan
  [2768] = { -- Grubbis (Gnomeregan)
    enUS = "Arrives with his crocolisk Chomper at the end of Blastmaster Emi Shortfuse's event: protect Emi until then.",
    esES = "Llega con su crocolisco Chomper al final del evento de Emi Shortfuse: protege a Emi hasta entonces.",
    deDE = "Kommt am Ende des Ereignisses von Emi Shortfuse mit seinem Krokilisken Chomper: schützt Emi bis dahin.", frFR = "Arrive avec son crocilisque Chomper à la fin de l'événement d'Emi Shortfuse : protégez Emi jusque-là.", itIT = "Arriva col suo crocolisco Chomper alla fine dell'evento di Emi Shortfuse: proteggi Emi fino ad allora.", ptBR = "Chega com o crocolisco Chomper no fim do evento de Emi Shortfuse: proteja Emi até lá.", ruRU = "Приходит со своим кроколиском Чомпером в конце события подрывницы Эми: защищайте Эми до этого момента.", koKR = "폭파 전문가 에미 쇼트퓨즈 이벤트 끝에 악어 촘퍼와 함께 나타납니다. 그때까지 에미를 지키세요.", zhCN = "在爆破专家艾米·短线的事件结尾和他的鳄鱼一起出现，在此之前保护好艾米。", zhTW = "在爆破專家艾米·短線的事件結尾和他的鱷魚一起出現，在此之前保護好艾米。",
  },
  [2769] = { -- Viscous Fallout (Gnomeregan)
    enUS = "Optional radioactive ooze near the start: a slow, simple fight. Tank it and burn it down.",
    esES = "Moco radiactivo opcional cerca del principio: un combate lento y sencillo. Tanquéalo y acaba con él.",
    deDE = "Optionaler radioaktiver Schlamm am Anfang: ein langsamer, einfacher Kampf. Tanken und niederbrennen.", frFR = "Limon radioactif facultatif au début : un combat lent et simple. Tankez-le et abattez-le.", itIT = "Melma radioattiva facoltativa all'inizio: scontro lento e semplice. Tankala e abbattila.", ptBR = "Gosma radioativa opcional perto do início: luta lenta e simples. Tanque e derrube.", ruRU = "Необязательная радиоактивная слизь в начале: медленный и простой бой. Танкуйте и добивайте.", koKR = "초반에 있는 선택 사항인 방사능 수액괴물입니다. 느리고 단순하니 방어하며 처치하세요.", zhCN = "开头附近可选的放射性软泥，战斗缓慢简单，坦住打掉即可。", zhTW = "開頭附近可選的放射性軟泥，戰鬥緩慢簡單，坦住打掉即可。",
  },
  [2770] = { -- Electrocutioner 6000 (Gnomeregan)
    enUS = "Its chain lightning jumps between players, so spread out. It drops the Workshop Key for the side doors.",
    esES = "Su cadena de relámpagos salta entre jugadores, así que separaos. Suelta la llave del taller para las puertas laterales.",
    deDE = "Sein Kettenblitzschlag springt zwischen Spielern, also verteilt euch. Er hinterlässt den Werkstattschlüssel für die Seitentüren.", frFR = "Ses éclairs en chaîne sautent d'un joueur à l'autre, dispersez-vous. Il laisse la clé de l'atelier pour les portes latérales.", itIT = "La sua catena di fulmini salta tra i giocatori, quindi sparpagliatevi. Lascia la chiave dell'officina per le porte laterali.", ptBR = "A cadeia de raios pula entre jogadores, então espalhem-se. Ele larga a chave da oficina das portas laterais.", ruRU = "Его цепная молния перескакивает между игроками, расходитесь. С него падает ключ от мастерской для боковых дверей.", koKR = "연쇄 번개가 플레이어 사이를 튀니 흩어지세요. 옆문을 여는 작업장 열쇠를 떨어뜨립니다.", zhCN = "闪电链会在玩家间跳跃，散开站位。他掉落开启侧门的车间钥匙。", zhTW = "閃電鏈會在玩家間跳躍，散開站位。他掉落開啟側門的車間鑰匙。",
  },
  [2771] = { -- Crowd Pummeler 9-60 (Gnomeregan)
    enUS = "Smashes and tramples everything in front of it: only the tank should stand there.",
    esES = "Aplasta y pisotea todo lo que tiene delante: solo el tanque debe estar ahí.",
    deDE = "Zerschmettert und zertrampelt alles vor sich: nur der Tank sollte dort stehen.", frFR = "Écrase et piétine tout ce qui est devant lui : seul le tank doit s'y tenir.", itIT = "Schiaccia e calpesta tutto ciò che ha davanti: solo il tank deve starci.", ptBR = "Esmaga e pisoteia tudo à frente: só o tanque deve ficar ali.", ruRU = "Сокрушает и топчет всех перед собой: там должен стоять только танк.", koKR = "정면의 모든 것을 강타하고 짓밟습니다. 정면에는 방어 전담만 서세요.", zhCN = "会重击并践踏面前的一切，只让坦克站在正面。", zhTW = "會重擊並踐踏面前的一切，只讓坦克站在正面。",
  },
  [2772] = { -- Mekgineer Thermaplugg (Gnomeregan)
    enUS = "Walking bombs pour out of the wall vents: have someone press the button next to each active vent to shut it.",
    esES = "De las rejillas de las paredes salen bombas andantes: que alguien pulse el botón junto a cada rejilla activa para cerrarla.",
    deDE = "Aus den Wandschächten kommen laufende Bomben: jemand drückt den Knopf neben jedem aktiven Schacht, um ihn zu schließen.", frFR = "Des bombes ambulantes sortent des grilles murales : quelqu'un appuie sur le bouton près de chaque grille active pour la fermer.", itIT = "Dalle grate nei muri escono bombe ambulanti: qualcuno prema il pulsante accanto a ogni grata attiva per chiuderla.", ptBR = "Bombas ambulantes saem das grades nas paredes: alguém aperta o botão ao lado de cada grade ativa para fechá-la.", ruRU = "Из вентиляции в стенах выходят ходячие бомбы: кто-то должен нажимать кнопку у каждой активной шахты, чтобы закрыть её.", koKR = "벽의 환풍구에서 걸어 다니는 폭탄이 나옵니다. 한 명이 활성화된 환풍구 옆 단추를 눌러 막으세요.", zhCN = "墙上的通风口会涌出行走炸弹，安排一人按下活动通风口旁的按钮将其关闭。", zhTW = "牆上的通風口會湧出行走炸彈，安排一人按下活動通風口旁的按鈕將其關閉。",
  },
  [2935] = { -- Mechanical Menagerie (Gnomeregan)
    enUS = "Several mechanical creatures at once: agree on a kill order and keep the fight in one place.",
    esES = "Varias criaturas mecánicas a la vez: acordad un orden para matarlas y mantened el combate en un sitio.",
    deDE = "Mehrere mechanische Kreaturen gleichzeitig: legt eine Reihenfolge fest und haltet den Kampf an einer Stelle.", frFR = "Plusieurs créatures mécaniques à la fois : décidez d'un ordre d'élimination et gardez le combat au même endroit.", itIT = "Diverse creature meccaniche insieme: decidete un ordine di uccisione e tenete lo scontro in un punto.", ptBR = "Várias criaturas mecânicas de uma vez: combinem a ordem de abate e mantenham a luta num só lugar.", ruRU = "Несколько механических существ сразу: договоритесь о порядке убийства и держите бой в одном месте.", koKR = "기계 생물 여럿이 동시에 나옵니다. 처치 순서를 정하고 한곳에서 싸우세요.", zhCN = "同时面对多个机械生物，商定击杀顺序，把战斗控制在一个地方。", zhTW = "同時面對多個機械生物，商定擊殺順序，把戰鬥控制在一個地方。",
  },
  -- Sunken Temple
  [492] = { -- Avatar of Hakkar (Sunken Temple)
    enUS = "Needs the Egg of Hakkar: kill the Bloodkeepers that arrive and use their blood to put out the four flames. Then the Avatar appears.",
    esES = "Hace falta el Huevo de Hakkar: mata a los guardianes de sangre que llegan y usa su sangre para apagar las cuatro llamas. Entonces aparece el Avatar.",
    deDE = "Benötigt das Ei von Hakkar: tötet die anrückenden Blutwächter und löscht mit ihrem Blut die vier Flammen. Dann erscheint der Avatar.", frFR = "Il faut l'Œuf d'Hakkar : tuez les gardiens du sang qui arrivent et éteignez les quatre flammes avec leur sang. L'Avatar apparaît ensuite.", itIT = "Serve l'Uovo di Hakkar: uccidi i custodi del sangue che arrivano e usa il loro sangue per spegnere le quattro fiamme. Poi appare l'Avatar.", ptBR = "Precisa do Ovo de Hakkar: mate os guardiões de sangue que chegam e use o sangue deles para apagar as quatro chamas. Aí o Avatar aparece.", ruRU = "Нужно Яйцо Хаккара: убивайте прибывающих хранителей крови и тушите их кровью четыре пламени. Тогда появится Аватара.", koKR = "학카르의 알이 필요합니다. 몰려오는 혈지기를 처치하고 그 피로 네 개의 불꽃을 끄면 화신이 나타납니다.", zhCN = "需要哈卡之卵：击杀赶来的鲜血守护者，用他们的血熄灭四团火焰，之后化身就会出现。", zhTW = "需要哈卡之卵：擊殺趕來的鮮血守護者，用他們的血熄滅四團火焰，之後化身就會出現。",
  },
  [2952] = { -- Atal'alarion (Sunken Temple)
    enUS = "Appears after you activate the statues around the lower circle in the correct order. Hits hard: tank him against a wall.",
    esES = "Aparece tras activar las estatuas del círculo inferior en el orden correcto. Pega fuerte: tanquéalo contra una pared.",
    deDE = "Erscheint, nachdem ihr die Statuen um den unteren Kreis in der richtigen Reihenfolge aktiviert habt. Schlägt hart: tankt ihn an einer Wand.", frFR = "Apparaît après l'activation des statues du cercle inférieur dans le bon ordre. Frappe fort : tankez-le contre un mur.", itIT = "Compare dopo aver attivato le statue del cerchio inferiore nell'ordine giusto. Colpisce forte: tankalo contro un muro.", ptBR = "Aparece depois que as estátuas do círculo inferior são ativadas na ordem certa. Bate forte: tanque-o contra uma parede.", ruRU = "Появляется, если активировать статуи нижнего круга в правильном порядке. Бьёт сильно: танкуйте его у стены.", koKR = "아래쪽 원형 공간의 석상을 올바른 순서로 작동시키면 나타납니다. 강하게 때리니 벽을 등지고 방어하세요.", zhCN = "按正确顺序激活下层圆环周围的雕像后出现。攻击很重，背靠墙坦住他。", zhTW = "按正確順序啟動下層圓環周圍的雕像後出現。攻擊很重，背靠牆坦住他。",
  },
  [488] = { -- Jammal'an the Prophet (Sunken Temple)
    enUS = "Interrupt his Healing Wave and destroy his totems. A barrier protects him until the six troll defenders are dead.",
    esES = "Interrumpe su Ola de sanación y destruye sus tótems. Una barrera lo protege hasta que mueren los seis defensores trols.",
    deDE = "Unterbrecht seine Welle der Heilung und zerstört seine Totems. Eine Barriere schützt ihn, bis die sechs Trollverteidiger tot sind.", frFR = "Interrompez sa Vague de soins et détruisez ses totems. Une barrière le protège tant que les six défenseurs trolls vivent.", itIT = "Interrompi la sua Onda di Guarigione e distruggi i suoi totem. Una barriera lo protegge finché i sei difensori troll sono vivi.", ptBR = "Interrompa a Onda Curativa e destrua os totens. Uma barreira o protege até os seis defensores trolls morrerem.", ruRU = "Прерывайте его Волну исцеления и уничтожайте тотемы. Барьер защищает его, пока живы шесть защитников-троллей.", koKR = "치유의 물결을 차단하고 토템을 부수세요. 트롤 수호병 여섯이 죽을 때까지 방어막이 그를 보호합니다.", zhCN = "打断他的治疗波并摧毁图腾。六名巨魔防御者死前，他受屏障保护。", zhTW = "打斷他的治療波並摧毀圖騰。六名食人妖防衛者死前，他受屏障保護。",
  },
  [486] = { -- Dreamscythe (Sunken Temple)
    enUS = "Green dragonkin: breathes acid in front and knocks back with its wings. Tank it facing away from the group.",
    esES = "Dracónido verde: echa ácido por delante y empuja con las alas. Tanquéalo mirando lejos del grupo.",
    deDE = "Grüner Drachkin: speit Säure nach vorn und stößt mit den Flügeln zurück. Tankt ihn von der Gruppe abgewandt.", frFR = "Dragonnet vert : souffle de l'acide devant lui et repousse avec ses ailes. Tankez-le tourné à l'opposé du groupe.", itIT = "Dragonide verde: soffia acido davanti a sé e respinge con le ali. Tankalo rivolto lontano dal gruppo.", ptBR = "Dracônico verde: sopra ácido à frente e empurra com as asas. Tanque-o virado para longe do grupo.", ruRU = "Зелёный дракон: выдыхает кислоту перед собой и отбрасывает крыльями. Разверните его от группы.", koKR = "녹색 용족입니다. 앞으로 산성 숨결을 뿜고 날개로 밀쳐 냅니다. 파티 반대쪽을 보게 하세요.", zhCN = "绿龙：向前方喷吐酸液，并用翅膀击退。让他背对队伍。", zhTW = "綠龍：向前方噴吐酸液，並用翅膀擊退。讓他背對隊伍。",
  },
  [2953] = { -- Festering Rotslime (Sunken Temple)
    enUS = "A large ooze in the temple: no tricks, just tank it in place and kill it.",
    esES = "Un moco grande del templo: sin trucos, tanquéalo en el sitio y mátalo.",
    deDE = "Ein großer Schlamm im Tempel: keine Tricks, einfach an Ort und Stelle tanken und töten.", frFR = "Un gros limon du temple : pas de piège, tankez-le sur place et tuez-le.", itIT = "Una grossa melma del tempio: nessun trucco, tankala sul posto e uccidila.", ptBR = "Uma gosma grande do templo: sem truques, tanque no lugar e mate.", ruRU = "Большая слизь в храме: без подвохов, танкуйте на месте и убивайте.", koKR = "신전의 커다란 수액괴물입니다. 특별한 기술 없이 제자리에서 방어하며 처치하세요.", zhCN = "神庙里的大型软泥，没有特别技巧，原地坦住击杀即可。", zhTW = "神廟裡的大型軟泥，沒有特別技巧，原地坦住擊殺即可。",
  },
  [487] = { -- Weaver (Sunken Temple)
    enUS = "Green dragonkin: breathes acid in front and knocks back with its wings. Tank it facing away from the group.",
    esES = "Dracónido verde: echa ácido por delante y empuja con las alas. Tanquéalo mirando lejos del grupo.",
    deDE = "Grüner Drachkin: speit Säure nach vorn und stößt mit den Flügeln zurück. Tankt ihn von der Gruppe abgewandt.", frFR = "Dragonnet vert : souffle de l'acide devant lui et repousse avec ses ailes. Tankez-le tourné à l'opposé du groupe.", itIT = "Dragonide verde: soffia acido davanti a sé e respinge con le ali. Tankalo rivolto lontano dal gruppo.", ptBR = "Dracônico verde: sopra ácido à frente e empurra com as asas. Tanque-o virado para longe do grupo.", ruRU = "Зелёный дракон: выдыхает кислоту перед собой и отбрасывает крыльями. Разверните его от группы.", koKR = "녹색 용족입니다. 앞으로 산성 숨결을 뿜고 날개로 밀쳐 냅니다. 파티 반대쪽을 보게 하세요.", zhCN = "绿龙：向前方喷吐酸液，并用翅膀击退。让他背对队伍。", zhTW = "綠龍：向前方噴吐酸液，並用翅膀擊退。讓他背對隊伍。",
  },
  [2954] = { -- Atal'ai Defenders (Sunken Temple)
    enUS = "Six troll guardians on the balconies around the upper floor: all of them must die to drop Jammal'an's barrier.",
    esES = "Seis guardianes trols en los balcones del piso superior: hay que matarlos a todos para quitar la barrera de Jammal'an.",
    deDE = "Sechs Trollwächter auf den Balkonen der oberen Ebene: alle müssen sterben, damit Jammal'ans Barriere fällt.", frFR = "Six gardiens trolls sur les balcons de l'étage : il faut tous les tuer pour faire tomber la barrière de Jammal'an.", itIT = "Sei guardiani troll sui balconi del piano superiore: devono morire tutti per far cadere la barriera di Jammal'an.", ptBR = "Seis guardiões trolls nas sacadas do andar de cima: todos precisam morrer para derrubar a barreira de Jammal'an.", ruRU = "Шесть троллей-стражей на балконах верхнего яруса: все должны умереть, чтобы пал барьер Джаммал'ана.", koKR = "위층 발코니에 있는 트롤 수호병 여섯입니다. 모두 처치해야 잠말란의 방어막이 사라집니다.", zhCN = "上层阳台上的六名巨魔守卫，全部击杀后迦玛兰的屏障才会消失。", zhTW = "上層陽台上的六名食人妖守衛，全部擊殺後迦瑪蘭的屏障才會消失。",
  },
  [3584] = { -- Shade of Eranikus (Sunken Temple)
    enUS = "Puts players into a deep sleep and breathes acid: stay out of his front. He drops an essence that starts a quest.",
    esES = "Sume a los jugadores en un sueño profundo y echa ácido: no te pongas delante. Suelta una esencia que inicia una misión.",
    deDE = "Versetzt Spieler in tiefen Schlaf und speit Säure: meidet seine Vorderseite. Er hinterlässt eine Essenz, die eine Quest startet.", frFR = "Plonge les joueurs dans un sommeil profond et souffle de l'acide : ne restez pas devant. Il laisse une essence qui lance une quête.", itIT = "Fa cadere i giocatori in un sonno profondo e soffia acido: non stargli davanti. Lascia un'essenza che avvia una missione.", ptBR = "Coloca jogadores em sono profundo e sopra ácido: não fique na frente. Ele larga uma essência que inicia uma missão.", ruRU = "Погружает игроков в глубокий сон и выдыхает кислоту: не стойте перед ним. С него падает эссенция, начинающая задание.", koKR = "플레이어를 깊은 잠에 빠뜨리고 산성 숨결을 뿜으니 정면을 피하세요. 퀘스트를 시작하는 정수를 떨어뜨립니다.", zhCN = "会让玩家深度沉睡并喷吐酸液，别站在他正面。掉落一个开启任务的精华。", zhTW = "會讓玩家深度沉睡並噴吐酸液，別站在他正面。掉落一個開啟任務的精華。",
  },
  [3585] = { -- Hazzas (Sunken Temple)
    enUS = "Green dragonkin guarding the way to Eranikus: tank it facing away and avoid its breath.",
    esES = "Dracónido verde que guarda el paso hacia Eranikus: tanquéalo de espaldas al grupo y evita su aliento.",
    deDE = "Grüner Drachkin, der den Weg zu Eranikus bewacht: tankt ihn abgewandt und meidet seinen Atem.", frFR = "Dragonnet vert qui garde le chemin d'Eranikus : tankez-le dos au groupe et évitez son souffle.", itIT = "Dragonide verde a guardia della via per Eranikus: tankalo girato e evita il suo soffio.", ptBR = "Dracônico verde que guarda o caminho até Eranikus: tanque-o virado e evite o sopro.", ruRU = "Зелёный дракон, стерегущий путь к Эраникусу: разверните его от группы и избегайте дыхания.", koKR = "에라니쿠스로 가는 길을 지키는 녹색 용족입니다. 반대쪽을 보게 하고 숨결을 피하세요.", zhCN = "守在通往伊兰尼库斯路上的绿龙，让他背对队伍并躲开吐息。", zhTW = "守在通往伊蘭尼庫斯路上的綠龍，讓他背對隊伍並躲開吐息。",
  },
  [3586] = { -- Morphaz (Sunken Temple)
    enUS = "Green dragonkin guarding the way to Eranikus: tank it facing away and avoid its breath.",
    esES = "Dracónido verde que guarda el paso hacia Eranikus: tanquéalo de espaldas al grupo y evita su aliento.",
    deDE = "Grüner Drachkin, der den Weg zu Eranikus bewacht: tankt ihn abgewandt und meidet seinen Atem.", frFR = "Dragonnet vert qui garde le chemin d'Eranikus : tankez-le dos au groupe et évitez son souffle.", itIT = "Dragonide verde a guardia della via per Eranikus: tankalo girato e evita il suo soffio.", ptBR = "Dracônico verde que guarda o caminho até Eranikus: tanque-o virado e evite o sopro.", ruRU = "Зелёный дракон, стерегущий путь к Эраникусу: разверните его от группы и избегайте дыхания.", koKR = "에라니쿠스로 가는 길을 지키는 녹색 용족입니다. 반대쪽을 보게 하고 숨결을 피하세요.", zhCN = "守在通往伊兰尼库斯路上的绿龙，让他背对队伍并躲开吐息。", zhTW = "守在通往伊蘭尼庫斯路上的綠龍，讓他背對隊伍並躲開吐息。",
  },
  -- Razorfen Downs
  [2780] = { -- Tuten'kash (Razorfen Downs)
    enUS = "Ring the gong: two waves come before Tuten'kash himself. His web and poison hit hard, so cure poison.",
    esES = "Toca el gong: llegan dos oleadas antes que el propio Tuten'kash. Su telaraña y su veneno duelen, así que cura el veneno.",
    deDE = "Schlagt den Gong: zwei Wellen kommen vor Tuten'kash selbst. Sein Netz und Gift tun weh, also entfernt Gift.", frFR = "Frappez le gong : deux vagues arrivent avant Tuten'kash lui-même. Sa toile et son poison font mal, soignez le poison.", itIT = "Suona il gong: arrivano due ondate prima di Tuten'kash. La sua ragnatela e il veleno fanno male, cura il veleno.", ptBR = "Toque o gongo: duas ondas vêm antes do próprio Tuten'kash. A teia e o veneno doem, então cure o veneno.", ruRU = "Ударьте в гонг: две волны придут раньше самого Тутен'каша. Его паутина и яд опасны, снимайте яд.", koKR = "징을 울리면 두 번의 적 무리 뒤에 투텐카쉬가 나옵니다. 거미줄과 독이 아프니 독을 해제하세요.", zhCN = "敲响大锣：图特卡什本人出现前会先来两波敌人。他的蛛网和毒很痛，注意解毒。", zhTW = "敲響大鑼：圖特卡什本人出現前會先來兩波敵人。他的蛛網和毒很痛，注意解毒。",
  },
  [2781] = { -- Plaguemaw the Rotting (Razorfen Downs)
    enUS = "Rotting undead quilboar that spreads disease: cure diseases on the tank.",
    esES = "Jabaespín no muerto y putrefacto que contagia enfermedades: cúraselas al tanque.",
    deDE = "Verrottender untoter Stacheleber, der Krankheiten verbreitet: entfernt Krankheiten vom Tank.", frFR = "Huran mort-vivant pourrissant qui répand des maladies : guérissez les maladies du tank.", itIT = "Verrospino non morto in putrefazione che diffonde malattie: cura le malattie sul tank.", ptBR = "Tabaroto morto-vivo apodrecido que espalha doenças: cure as doenças do tanque.", ruRU = "Гниющий свинобраз-нежить, разносящий болезни: снимайте болезни с танка.", koKR = "질병을 퍼뜨리는 썩어 가는 언데드 가시멧돼지입니다. 방어 전담의 질병을 해제하세요.", zhCN = "散播疾病的腐烂亡灵野猪人，为坦克驱除疾病。", zhTW = "散播疾病的腐爛亡靈野豬人，為坦克驅除疾病。",
  },
  [2782] = { -- Mordresh Fire Eye (Razorfen Downs)
    enUS = "Undead quilboar caster: interrupt his fireballs and stay out of his fire nova range.",
    esES = "Lanzador jabaespín no muerto: interrumpe sus bolas de fuego y aléjate del alcance de su nova de fuego.",
    deDE = "Untoter Stacheleber-Zauberer: unterbrecht seine Feuerbälle und bleibt aus der Reichweite seiner Feuernova.", frFR = "Huran mort-vivant lanceur de sorts : interrompez ses boules de feu et restez hors de portée de sa nova de feu.", itIT = "Incantatore verrospino non morto: interrompi le sue palle di fuoco e resta fuori dalla sua nova di fuoco.", ptBR = "Conjurador tabaroto morto-vivo: interrompa as bolas de fogo e fique fora da nova de fogo.", ruRU = "Свинобраз-нежить, заклинатель: прерывайте огненные шары и не стойте в зоне его кольца огня.", koKR = "언데드 가시멧돼지 시전자입니다. 화염구를 차단하고 불꽃 회오리 범위 밖에 있으세요.", zhCN = "亡灵野猪人施法者，打断他的火球术，远离火焰新星的范围。", zhTW = "亡靈野豬人施法者，打斷他的火球術，遠離火焰新星的範圍。",
  },
  [2783] = { -- Ragglesnout (Razorfen Downs)
    enUS = "Rare quilboar that doesn't always appear: interrupt his heals and dispel his shadow damage over time.",
    esES = "Jabaespín raro que no siempre aparece: interrumpe sus curas y disipa su daño de sombras con el tiempo.",
    deDE = "Seltener Stacheleber, der nicht immer erscheint: unterbrecht seine Heilungen und bannt seinen Schattenschaden über Zeit.", frFR = "Huran rare qui n'apparaît pas toujours : interrompez ses soins et dissipez ses dégâts d'ombre sur la durée.", itIT = "Verrospino raro che non sempre compare: interrompi le sue cure e dissipa i suoi danni d'ombra nel tempo.", ptBR = "Tabaroto raro que nem sempre aparece: interrompa as curas e dissipe o dano sombrio contínuo.", ruRU = "Редкий свинобраз, появляется не всегда: прерывайте лечение и рассеивайте его периодический урон тьмой.", koKR = "항상 나타나지는 않는 희귀 가시멧돼지입니다. 치유를 차단하고 지속 암흑 피해를 해제하세요.", zhCN = "不一定出现的稀有野猪人，打断他的治疗并驱散持续暗影伤害。", zhTW = "不一定出現的稀有野豬人，打斷他的治療並驅散持續暗影傷害。",
  },
  [2784] = { -- Glutton (Razorfen Downs)
    enUS = "Bloated undead that surrounds itself with a disease cloud: cure diseases and finish it quickly.",
    esES = "No muerto hinchado que se rodea de una nube de enfermedad: cura las enfermedades y acaba rápido.",
    deDE = "Aufgeblähter Untoter mit einer Krankheitswolke um sich: entfernt Krankheiten und erledigt ihn schnell.", frFR = "Mort-vivant boursouflé entouré d'un nuage de maladie : guérissez les maladies et finissez-le vite.", itIT = "Non morto gonfio avvolto da una nube di malattia: cura le malattie e finiscilo in fretta.", ptBR = "Morto-vivo inchado cercado por uma nuvem de doença: cure as doenças e acabe rápido.", ruRU = "Раздутая нежить в облаке болезни: снимайте болезни и быстро добивайте.", koKR = "질병 구름을 두른 부풀어 오른 언데드입니다. 질병을 해제하고 빨리 처치하세요.", zhCN = "被疾病之云笼罩的臃肿亡灵，驱除疾病并尽快击杀。", zhTW = "被疾病之雲籠罩的臃腫亡靈，驅除疾病並盡快擊殺。",
  },
  [2785] = { -- Amnennar the Coldbringer (Razorfen Downs)
    enUS = "Summons frost spectres partway through: AoE or control them. Spread out a little to limit his frost nova.",
    esES = "A mitad del combate invoca espectros de escarcha: usa daño en área o contrólalos. Separaos un poco por su nova de escarcha.",
    deDE = "Beschwört im Kampfverlauf Frostgespenster: Flächenschaden oder Kontrolle. Verteilt euch etwas wegen seiner Frostnova.", frFR = "Invoque des spectres de givre en cours de combat : zone ou contrôle. Écartez-vous un peu à cause de sa nova de givre.", itIT = "A metà scontro evoca spettri di gelo: danni ad area o controllo. Sparpagliatevi un po' per la sua nova di gelo.", ptBR = "Invoca espectros de gelo no meio da luta: dano em área ou controle. Espalhem-se um pouco por causa da nova congelante.", ruRU = "По ходу боя призывает ледяных призраков: бейте по площади или контролируйте. Немного рассредоточьтесь из-за кольца льда.", koKR = "전투 중 서리 망령을 소환합니다. 광역 공격이나 군중 제어로 처리하고, 얼음 회오리 대비로 조금 흩어지세요.", zhCN = "战斗中途会召唤冰霜幽灵，用范围伤害或控制处理。稍微散开以减轻冰霜新星。", zhTW = "戰鬥中途會召喚冰霜幽靈，用範圍傷害或控制處理。稍微散開以減輕冰霜新星。",
  },
  -- Scarlet Monastery
  [444] = { -- Interrogator Vishas (Scarlet Monastery)
    enUS = "Graveyard wing. His shadow damage over time hurts: dispel it. An easy fight overall.",
    esES = "Ala del Cementerio. Su daño de sombras con el tiempo duele: disípalo. Un combate fácil en general.",
    deDE = "Friedhofsflügel. Sein Schattenschaden über Zeit tut weh: bannt ihn. Insgesamt ein leichter Kampf.", frFR = "Aile du Cimetière. Ses dégâts d'ombre sur la durée font mal : dissipez-les. Un combat facile dans l'ensemble.", itIT = "Ala del Cimitero. I suoi danni d'ombra nel tempo fanno male: dissipali. Nel complesso uno scontro facile.", ptBR = "Ala do Cemitério. O dano sombrio contínuo dói: dissipe. No geral, uma luta fácil.", ruRU = "Крыло Кладбища. Его периодический урон тьмой болезнен: рассеивайте. В целом лёгкий бой.", koKR = "묘지 구역입니다. 지속 암흑 피해가 아프니 해제하세요. 전체적으로 쉬운 전투입니다.", zhCN = "墓地区。持续暗影伤害较痛，记得驱散，整体很简单。", zhTW = "墓地區。持續暗影傷害較痛，記得驅散，整體很簡單。",
  },
  [2779] = { -- Bloodmage Thalnos (Scarlet Monastery)
    enUS = "Last boss of the Graveyard: interrupt his shadow bolts and stay out of his fire spells.",
    esES = "Último jefe del Cementerio: interrumpe sus descargas de sombras y aléjate de sus hechizos de fuego.",
    deDE = "Letzter Boss des Friedhofs: unterbrecht seine Schattenblitze und meidet seine Feuerzauber.", frFR = "Dernier boss du Cimetière : interrompez ses traits de l'ombre et évitez ses sorts de feu.", itIT = "Ultimo boss del Cimitero: interrompi i suoi dardi d'ombra e stai lontano dai suoi incantesimi di fuoco.", ptBR = "Último chefe do Cemitério: interrompa as setas sombrias e fique longe das magias de fogo.", ruRU = "Последний босс Кладбища: прерывайте его стрелы тьмы и не попадайте под огненные заклинания.", koKR = "묘지의 마지막 우두머리입니다. 어둠의 화살을 차단하고 화염 주문을 피하세요.", zhCN = "墓地的最后首领，打断他的暗影箭，避开火焰法术。", zhTW = "墓地的最後首領，打斷他的暗影箭，避開火焰法術。",
  },
  [446] = { -- Houndmaster Loksey (Scarlet Monastery)
    enUS = "Library wing. He comes with three hounds: kill or control the dogs, and purge his bloodlust if you can.",
    esES = "Ala de la Biblioteca. Viene con tres sabuesos: mata o controla a los perros y púrgale el ansia de sangre si puedes.",
    deDE = "Bibliotheksflügel. Er kommt mit drei Hunden: tötet oder kontrolliert sie und entfernt seinen Kampfrausch, wenn ihr könnt.", frFR = "Aile de la Bibliothèque. Il vient avec trois chiens : tuez-les ou contrôlez-les, et purgez sa furie sanguinaire si possible.", itIT = "Ala della Biblioteca. Arriva con tre segugi: uccidili o controllali e rimuovi la sua sete di sangue se puoi.", ptBR = "Ala da Biblioteca. Vem com três cães: mate ou controle os cães e expurgue a sede de sangue se puder.", ruRU = "Крыло Библиотеки. С ним три гончие: убейте или обездвижьте их и снимите с него жажду крови, если можете.", koKR = "도서관 구역입니다. 사냥개 셋과 함께 오니 개들을 처치하거나 묶고, 가능하면 피의 욕망을 정화하세요.", zhCN = "图书馆区。他带着三条猎犬，击杀或控制猎犬，能驱散就驱散他的嗜血。", zhTW = "圖書館區。他帶著三條獵犬，擊殺或控制獵犬，能驅散就驅散他的嗜血。",
  },
  [447] = { -- Arcanist Doan (Scarlet Monastery)
    enUS = "When he wraps himself in an arcane bubble at about half health, run away from him: a big explosion follows.",
    esES = "Cuando se envuelve en una burbuja arcana hacia la mitad de su salud, aléjate de él: llega una gran explosión.",
    deDE = "Wenn er sich bei etwa halber Gesundheit in eine Arkanblase hüllt, lauft weg: eine große Explosion folgt.", frFR = "Quand il s'entoure d'une bulle arcanique vers la moitié de sa vie, éloignez-vous : une grosse explosion suit.", itIT = "Quando si avvolge in una bolla arcana a metà salute circa, allontanati: segue una grossa esplosione.", ptBR = "Quando ele se envolve numa bolha arcana perto da metade da vida, afaste-se: vem uma grande explosão.", ruRU = "Когда примерно на половине здоровья он окружает себя чародейским пузырём, отбегайте: следом будет мощный взрыв.", koKR = "생명력이 절반쯤 되면 비전 보호막에 싸이는데, 이때 멀리 피하세요. 큰 폭발이 이어집니다.", zhCN = "他在半血左右被奥术护罩包裹时立刻远离，随后会有大爆炸。", zhTW = "他在半血左右被秘法護罩包裹時立刻遠離，隨後會有大爆炸。",
  },
  [448] = { -- Herod (Scarlet Monastery)
    enUS = "Armory wing. Run from his whirlwind. After he dies a wave of Scarlet trainees rushes in: be ready to AoE.",
    esES = "Ala del Arsenal. Huye de su torbellino. Al morir llega una oleada de reclutas Escarlata: prepara el daño en área.",
    deDE = "Waffenkammerflügel. Lauft vor seinem Wirbelwind weg. Nach seinem Tod stürmt eine Welle scharlachroter Rekruten herein: Flächenschaden bereithalten.", frFR = "Aile de l'Armurerie. Fuyez son tourbillon. À sa mort, une vague de recrues écarlates arrive : préparez les dégâts de zone.", itIT = "Ala dell'Armeria. Scappa dal suo turbine. Alla sua morte arriva un'ondata di reclute scarlatte: preparate i danni ad area.", ptBR = "Ala do Arsenal. Fuja do redemoinho. Depois que ele morre, vem uma onda de recrutas escarlates: prepare dano em área.", ruRU = "Крыло Оружейной. Убегайте от его вихря. После его смерти набегает волна алых новобранцев: готовьте урон по площади.", koKR = "무기고 구역입니다. 소용돌이를 피하세요. 죽고 나면 붉은십자군 수련생 무리가 몰려오니 광역 공격을 준비하세요.", zhCN = "军械库区。躲开他的旋风斩。他死后会冲进一波血色学徒，准备范围伤害。", zhTW = "軍械庫區。躲開他的旋風斬。他死後會衝進一波血色學徒，準備範圍傷害。",
  },
  [449] = { -- High Inquisitor Fairbanks (Scarlet Monastery)
    enUS = "Easy to miss: he waits in a side room at the back of the Cathedral. A priest-like caster, so interrupt his heals.",
    esES = "Fácil de pasar por alto: espera en una sala lateral al fondo de la Catedral. Lanza hechizos de sacerdote, así que interrumpe sus curas.",
    deDE = "Leicht zu übersehen: er wartet in einem Nebenraum hinten in der Kathedrale. Ein priesterähnlicher Zauberer, unterbrecht seine Heilungen.", frFR = "Facile à manquer : il attend dans une salle annexe au fond de la Cathédrale. Lanceur de sorts de prêtre, interrompez ses soins.", itIT = "Facile da saltare: aspetta in una stanza laterale in fondo alla Cattedrale. Lancia incantesimi da sacerdote, interrompi le sue cure.", ptBR = "Fácil de passar despercebido: ele espera numa sala lateral no fundo da Catedral. Conjura como sacerdote, então interrompa as curas.", ruRU = "Его легко пропустить: он ждёт в боковой комнате в глубине Собора. Заклинатель вроде жреца, прерывайте его лечение.", koKR = "놓치기 쉽습니다. 대성당 뒤쪽 옆방에 있으며, 사제 같은 시전자이니 치유를 차단하세요.", zhCN = "很容易错过：他在大教堂后方的侧室里。类似牧师的施法者，打断他的治疗。", zhTW = "很容易錯過：他在大教堂後方的側室裡。類似牧師的施法者，打斷他的治療。",
  },
  [450] = { -- High Inquisitor Whitemane (Scarlet Monastery)
    enUS = "Kill Mograine first. When Whitemane is low she puts the group to sleep and raises him: be ready to kill him again.",
    esES = "Mata primero a Mograine. Cuando a Melenablanca le queda poca salud duerme al grupo y lo resucita: prepárate para matarlo otra vez.",
    deDE = "Tötet zuerst Mograine. Wenn Weißsträhne angeschlagen ist, schläfert sie die Gruppe ein und belebt ihn wieder: tötet ihn erneut.", frFR = "Tuez d'abord Mograine. Quand Blanchetête faiblit, elle endort le groupe et le ressuscite : soyez prêts à le retuer.", itIT = "Uccidi prima Mograine. Quando Whitemane è in difficoltà addormenta il gruppo e lo resuscita: preparati a ucciderlo di nuovo.", ptBR = "Mate Mograine primeiro. Quando Cristalba está fraca, ela faz o grupo dormir e o ressuscita: prepare-se para matá-lo de novo.", ruRU = "Сначала убейте Могрейна. Когда у Вайтмейн мало здоровья, она усыпляет группу и воскрешает его: будьте готовы убить его снова.", koKR = "모그레인을 먼저 처치하세요. 화이트메인이 약해지면 파티를 재우고 그를 되살리니 다시 처치할 준비를 하세요.", zhCN = "先击杀莫格莱尼。怀特迈恩血量低时会催眠全队并复活他，准备好再杀一次。", zhTW = "先擊殺莫格萊尼。懷特邁恩血量低時會催眠全隊並復活他，準備好再殺一次。",
  },
  -- Zul'Farrak
  [593] = { -- Hydromancer Velratha (Zul'Farrak)
    enUS = "Water caster at the sacred pool: interrupt her heals and frost spells.",
    esES = "Lanzadora de agua en el estanque sagrado: interrumpe sus curas y hechizos de escarcha.",
    deDE = "Wasserzauberin am heiligen Teich: unterbrecht ihre Heilungen und Frostzauber.", frFR = "Lanceuse de sorts d'eau au bassin sacré : interrompez ses soins et ses sorts de givre.", itIT = "Incantatrice d'acqua alla pozza sacra: interrompi le sue cure e i suoi incantesimi di gelo.", ptBR = "Conjuradora de água no lago sagrado: interrompa as curas e as magias de gelo.", ruRU = "Заклинательница воды у священного пруда: прерывайте её лечение и заклинания льда.", koKR = "성스러운 웅덩이의 물 시전자입니다. 치유와 냉기 주문을 차단하세요.", zhCN = "圣池边的水系施法者，打断她的治疗和冰霜法术。", zhTW = "聖池邊的水系施法者，打斷她的治療和冰霜法術。",
  },
  [594] = { -- Gahz'rilla (Zul'Farrak)
    enUS = "Summon her by striking the gong at the sacred pool with the Mallet of Zul'Farrak. She freezes players and slams them into the air.",
    esES = "Se invoca golpeando el gong del estanque sagrado con el Mazo de Zul'Farrak. Congela a los jugadores y los lanza por los aires.",
    deDE = "Beschwört sie, indem ihr den Gong am heiligen Teich mit dem Hammer von Zul'Farrak schlagt. Sie friert Spieler ein und schleudert sie hoch.", frFR = "Invoquez-la en frappant le gong du bassin sacré avec le Maillet de Zul'Farrak. Elle gèle les joueurs et les projette en l'air.", itIT = "Si evoca colpendo il gong della pozza sacra col Maglio di Zul'Farrak. Congela i giocatori e li scaglia in aria.", ptBR = "Invoque-a batendo no gongo do lago sagrado com o Malho de Zul'Farrak. Ela congela jogadores e os arremessa para o alto.", ruRU = "Призывается ударом Молота Зул'Фаррака в гонг у священного пруда. Замораживает игроков и подбрасывает их в воздух.", koKR = "줄파락의 망치로 성스러운 웅덩이의 징을 쳐서 소환합니다. 플레이어를 얼리고 공중으로 띄웁니다.", zhCN = "用祖尔法拉克之槌敲响圣池边的大锣召唤她。她会冻结玩家并把人击飞到空中。", zhTW = "用祖爾法拉克之槌敲響聖池邊的大鑼召喚她。她會凍結玩家並把人擊飛到空中。",
  },
  [595] = { -- Antu'sul (Zul'Farrak)
    enUS = "Calls basilisks to his side and drops healing and rooting totems: destroy the totems and kill the basilisks.",
    esES = "Llama a basiliscos y planta tótems de sanación y de enraizar: destruye los tótems y mata a los basiliscos.",
    deDE = "Ruft Basilisken herbei und stellt Heil- und Fesseltotems: zerstört die Totems und tötet die Basilisken.", frFR = "Appelle des basilics et pose des totems de soins et d'entrave : détruisez les totems et tuez les basilics.", itIT = "Richiama basilischi e pianta totem di cura e di immobilizzazione: distruggi i totem e uccidi i basilischi.", ptBR = "Chama basiliscos e põe totens de cura e de prender: destrua os totens e mate os basiliscos.", ruRU = "Призывает василисков и ставит тотемы лечения и оков: уничтожайте тотемы и убивайте василисков.", koKR = "바실리스크를 부르고 치유 및 속박 토템을 세웁니다. 토템을 부수고 바실리스크를 처치하세요.", zhCN = "会召唤蜥蜴并放置治疗和缠绕图腾，摧毁图腾并击杀蜥蜴。", zhTW = "會召喚蜥蜴並放置治療和纏繞圖騰，摧毀圖騰並擊殺蜥蜴。",
  },
  [596] = { -- Theka the Martyr (Zul'Farrak)
    enUS = "Troll surrounded by scarabs in his side chamber: clear the bugs around him first, then fight him.",
    esES = "Trol rodeado de escarabajos en su sala lateral: limpia antes los bichos y luego enfréntate a él.",
    deDE = "Troll in seiner Seitenkammer, umgeben von Skarabäen: räumt zuerst die Käfer weg, dann kämpft gegen ihn.", frFR = "Troll entouré de scarabées dans sa salle latérale : éliminez d'abord les insectes, puis affrontez-le.", itIT = "Troll circondato da scarabei nella sua stanza laterale: elimina prima gli insetti, poi affrontalo.", ptBR = "Troll cercado de escaravelhos na sala lateral: limpe os insetos primeiro e depois enfrente-o.", ruRU = "Тролль в окружении скарабеев в боковом зале: сначала перебейте жуков, потом его.", koKR = "옆방에서 딱정벌레에 둘러싸인 트롤입니다. 벌레를 먼저 처리한 뒤 싸우세요.", zhCN = "侧室里被甲虫围绕的巨魔，先清理周围的虫子再打他。", zhTW = "側室裡被甲蟲圍繞的食人妖，先清理周圍的蟲子再打他。",
  },
  [597] = { -- Witch Doctor Zum'rah (Zul'Farrak)
    enUS = "Raises zombies from the graves around him: destroy his ward and burn him before the adds pile up.",
    esES = "Levanta zombis de las tumbas que lo rodean: destruye su guarda y acaba con él antes de que se acumulen.",
    deDE = "Erweckt Zombies aus den Gräbern um ihn: zerstört seine Schutzwache und erledigt ihn, bevor sich die Gegner häufen.", frFR = "Relève des zombies des tombes autour de lui : détruisez sa garde et tuez-le avant que les renforts s'accumulent.", itIT = "Risveglia zombi dalle tombe intorno a lui: distruggi il suo totem e abbattilo prima che i rinforzi si accumulino.", ptBR = "Levanta zumbis dos túmulos ao redor: destrua a proteção dele e acabe com ele antes que os adicionais se acumulem.", ruRU = "Поднимает зомби из могил вокруг: уничтожьте его оберег и убейте его, пока помощников не стало слишком много.", koKR = "주변 무덤에서 좀비를 일으킵니다. 수호물을 부수고 적이 쌓이기 전에 처치하세요.", zhCN = "会从周围坟墓中唤起僵尸，摧毁他的结界并在小怪堆起来前击杀他。", zhTW = "會從周圍墳墓中喚起殭屍，摧毀他的結界並在小怪堆起來前擊殺他。",
  },
  [598] = { -- Nekrum Gutchewer (Zul'Farrak)
    enUS = "Comes with Sezz'ziz at the end of the pyramid stairs event. His medallion is needed for a Horde quest.",
    esES = "Llega con Sezz'ziz al final del evento de las escaleras de la pirámide. Su medallón hace falta para una misión de la Horda.",
    deDE = "Kommt mit Sezz'ziz am Ende des Treppenereignisses an der Pyramide. Sein Medaillon wird für eine Hordequest gebraucht.", frFR = "Arrive avec Sezz'ziz à la fin de l'événement des marches de la pyramide. Son médaillon sert à une quête de la Horde.", itIT = "Arriva con Sezz'ziz alla fine dell'evento della scalinata della piramide. Il suo medaglione serve per una missione dell'Orda.", ptBR = "Chega com Sezz'ziz no fim do evento da escadaria da pirâmide. O medalhão dele é necessário para uma missão da Horda.", ruRU = "Приходит вместе с Шезз'зизом в конце события на лестнице пирамиды. Его медальон нужен для задания Орды.", koKR = "피라미드 계단 이벤트 끝에 세즈지즈와 함께 나옵니다. 그의 메달은 호드 퀘스트에 필요합니다.", zhCN = "在金字塔阶梯事件末尾和塞瑟斯一起出现。他的徽章是部落任务所需物品。", zhTW = "在金字塔階梯事件末尾和塞瑟斯一起出現。他的徽章是部落任務所需物品。",
  },
  [599] = { -- Shadowpriest Sezz'ziz (Zul'Farrak)
    enUS = "Arrives with Nekrum at the end of the stairs event: kill him first and interrupt his heals.",
    esES = "Llega con Nekrum al final del evento de las escaleras: mátalo primero e interrumpe sus curas.",
    deDE = "Kommt mit Nekrum am Ende des Treppenereignisses: tötet ihn zuerst und unterbrecht seine Heilungen.", frFR = "Arrive avec Nekrum à la fin de l'événement des marches : tuez-le en premier et interrompez ses soins.", itIT = "Arriva con Nekrum alla fine dell'evento della scalinata: uccidilo per primo e interrompi le sue cure.", ptBR = "Chega com Nekrum no fim do evento da escadaria: mate-o primeiro e interrompa as curas.", ruRU = "Приходит с Некрумом в конце события на лестнице: убейте его первым и прерывайте его лечение.", koKR = "계단 이벤트 끝에 네크룸과 함께 나옵니다. 먼저 처치하고 치유를 차단하세요.", zhCN = "在阶梯事件末尾和耐克鲁姆一起出现，优先击杀并打断他的治疗。", zhTW = "在階梯事件末尾和耐克魯姆一起出現，優先擊殺並打斷他的治療。",
  },
  [600] = { -- Chief Ukorz Sandscalp (Zul'Farrak)
    enUS = "Fights together with his bodyguard Ruuzlu; both hit in an arc, so keep everyone but the tank behind them.",
    esES = "Pelea junto a su guardaespaldas Ruuzlu; ambos golpean en arco, así que todos detrás salvo el tanque.",
    deDE = "Kämpft zusammen mit seinem Leibwächter Ruuzlu; beide schlagen im Bogen, also alle außer dem Tank hinter ihnen.", frFR = "Combat avec son garde du corps Ruuzlu ; tous deux frappent en arc, tout le monde sauf le tank derrière eux.", itIT = "Combatte insieme alla sua guardia del corpo Ruuzlu; entrambi colpiscono ad arco, tutti dietro tranne il tank.", ptBR = "Luta junto com o guarda-costas Ruuzlu; ambos golpeiam em arco, então todos atrás menos o tanque.", ruRU = "Сражается вместе с телохранителем Руузлу; оба бьют по дуге, все кроме танка — у них за спиной.", koKR = "호위병 루즐루와 함께 싸웁니다. 둘 다 범위로 때리니 방어 전담 외에는 뒤에 서세요.", zhCN = "和他的保镖一起作战，两人都会顺劈，除坦克外都站在身后。", zhTW = "和他的保鏢一起作戰，兩人都會順劈，除坦克外都站在身後。",
  },
  -- Blackrock Spire
  [267] = { -- Highlord Omokk (Blackrock Spire)
    enUS = "Ogre who knocks the tank away: fight with a wall behind the tank. He drops one of the gems for the Upper Spire key quest.",
    esES = "Ogro que aparta al tanque de un golpe: lucha con una pared detrás del tanque. Suelta una de las gemas de la misión de la llave de la Cumbre.",
    deDE = "Oger, der den Tank wegschleudert: kämpft mit einer Wand hinter dem Tank. Er hinterlässt einen der Edelsteine für die Quest zum Schlüssel der Oberen Spitze.", frFR = "Ogre qui projette le tank : combattez dos au mur. Il laisse l'une des gemmes de la quête de la clé du sommet.", itIT = "Ogre che scaglia via il tank: combatti con un muro dietro il tank. Lascia una delle gemme per la missione della chiave della Guglia Superiore.", ptBR = "Ogro que arremessa o tanque: lute com uma parede atrás do tanque. Ele larga uma das gemas da missão da chave do Pico Superior.", ruRU = "Огр, отбрасывающий танка: держите танка спиной к стене. С него падает один из камней для задания на ключ от Верхней части пика.", koKR = "방어 전담을 밀쳐 내는 오우거입니다. 벽을 등지고 싸우세요. 상층 열쇠 퀘스트용 보석 중 하나를 떨어뜨립니다.", zhCN = "会把坦克击飞的食人魔，让坦克背靠墙。他掉落黑石塔上层钥匙任务所需的宝石之一。", zhTW = "會把坦克擊飛的食人魔，讓坦克背靠牆。他掉落黑石塔上層鑰匙任務所需的寶石之一。",
  },
  [268] = { -- Shadow Hunter Vosh'gajin (Blackrock Spire)
    enUS = "Hexes and curses players: dispel the hex and remove curses quickly.",
    esES = "Maldice y embruja a los jugadores: disipa el maleficio y quita las maldiciones rápido.",
    deDE = "Verhext und verflucht Spieler: bannt die Verhexung und entfernt Flüche schnell.", frFR = "Maléficie et maudit les joueurs : dissipez le maléfice et retirez vite les malédictions.", itIT = "Maledice e trasforma i giocatori: dissipa il maleficio e rimuovi subito le maledizioni.", ptBR = "Enfeitiça e amaldiçoa jogadores: dissipe o feitiço e remova maldições rápido.", ruRU = "Накладывает порчу и проклятия: рассеивайте сглаз и быстро снимайте проклятия.", koKR = "플레이어에게 사술과 저주를 겁니다. 사술과 저주를 빨리 해제하세요.", zhCN = "会对玩家施放妖术和诅咒，迅速驱散妖术和诅咒。", zhTW = "會對玩家施放妖術和詛咒，迅速驅散妖術和詛咒。",
  },
  [269] = { -- War Master Voone (Blackrock Spire)
    enUS = "Throws axes at range and hits hard in melee: healers watch the tank. He drops a gem for the Upper Spire key quest.",
    esES = "Lanza hachas a distancia y pega fuerte de cerca: sanadores, atentos al tanque. Suelta una gema para la misión de la llave de la Cumbre.",
    deDE = "Wirft Äxte auf Distanz und schlägt im Nahkampf hart zu: Heiler achten auf den Tank. Er hinterlässt einen Edelstein für die Schlüsselquest der Oberen Spitze.", frFR = "Lance des haches à distance et frappe fort au contact : soigneurs, surveillez le tank. Il laisse une gemme pour la quête de la clé du sommet.", itIT = "Lancia asce a distanza e colpisce forte in mischia: guaritori attenti al tank. Lascia una gemma per la missione della chiave della Guglia Superiore.", ptBR = "Arremessa machados à distância e bate forte de perto: curadores, olho no tanque. Larga uma gema da missão da chave do Pico Superior.", ruRU = "Метает топоры издалека и сильно бьёт вблизи: лекари, следите за танком. С него падает камень для задания на ключ от Верхней части.", koKR = "원거리에서 도끼를 던지고 근접에서 강하게 때립니다. 치유사는 방어 전담을 주시하세요. 상층 열쇠 퀘스트용 보석을 떨어뜨립니다.", zhCN = "远程投掷斧头，近战伤害高，治疗注意坦克。他掉落上层钥匙任务所需的宝石。", zhTW = "遠程投擲斧頭，近戰傷害高，治療注意坦克。他掉落上層鑰匙任務所需的寶石。",
  },
  [270] = { -- Mother Smolderweb (Blackrock Spire)
    enUS = "Spider queen with a poisonous bite: cure poison and kill the small spiders that join her.",
    esES = "Reina araña de mordisco venenoso: cura el veneno y mata a las arañas pequeñas que se unan.",
    deDE = "Spinnenkönigin mit giftigem Biss: entfernt Gift und tötet die kleinen Spinnen, die dazukommen.", frFR = "Reine araignée à la morsure venimeuse : soignez le poison et tuez les petites araignées qui la rejoignent.", itIT = "Regina ragno dal morso velenoso: cura il veleno e uccidi i ragnetti che la raggiungono.", ptBR = "Rainha aranha de mordida venenosa: cure o veneno e mate as aranhas pequenas que vierem.", ruRU = "Королева пауков с ядовитым укусом: снимайте яд и убивайте присоединившихся паучков.", koKR = "독 있는 거미 여왕입니다. 독을 해제하고 합류하는 작은 거미들을 처치하세요.", zhCN = "带毒的蜘蛛女王，注意解毒，并击杀前来助战的小蜘蛛。", zhTW = "帶毒的蜘蛛女王，注意解毒，並擊殺前來助戰的小蜘蛛。",
  },
  [271] = { -- Urok Doomhowl (Blackrock Spire)
    enUS = "Event boss: place Highlord Omokk's head on the pike at Urok's tribute pile. Waves of ogres come before Urok himself.",
    esES = "Jefe de evento: pon la cabeza del Alto Señor Omokk en la pica junto al montón de tributos de Urok. Llegan oleadas de ogros antes que el propio Urok.",
    deDE = "Ereignisboss: steckt Hochlord Omokks Kopf auf die Pike bei Uroks Tributhaufen. Wellen von Ogern kommen vor Urok selbst.", frFR = "Boss d'événement : placez la tête du généralissime Omokk sur la pique près du tas de tributs d'Urok. Des vagues d'ogres précèdent Urok.", itIT = "Boss di evento: metti la testa di Omokk sulla picca presso il mucchio di tributi di Urok. Arrivano ondate di ogre prima di Urok.", ptBR = "Chefe de evento: ponha a cabeça do Grão-lorde Omokk na estaca junto à pilha de tributos de Urok. Ondas de ogros vêm antes do próprio Urok.", ruRU = "Босс события: насадите голову вождя Омокка на пику у кучи даров Урока. Перед самим Уроком придут волны огров.", koKR = "이벤트 우두머리입니다. 우로크의 공물 더미 옆 창에 오모크의 머리를 꽂으세요. 우로크 전에 오우거 무리가 몰려옵니다.", zhCN = "事件首领：把欧莫克大王的头放到乌洛克贡品堆旁的长矛上，乌洛克本人出现前会先来几波食人魔。", zhTW = "事件首領：把歐莫克大王的頭放到烏洛克貢品堆旁的長矛上，烏洛克本人出現前會先來幾波食人魔。",
  },
  [272] = { -- Quartermaster Zigris (Blackrock Spire)
    enUS = "Shoots from range, nets players and drinks healing potions: keep up steady pressure so the potions don't save him.",
    esES = "Dispara a distancia, atrapa con redes y bebe pociones de sanación: mantén la presión para que las pociones no lo salven.",
    deDE = "Schießt auf Distanz, wirft Netze und trinkt Heiltränke: haltet den Druck hoch, damit die Tränke ihn nicht retten.", frFR = "Tire à distance, lance des filets et boit des potions de soins : gardez la pression pour que les potions ne le sauvent pas.", itIT = "Spara a distanza, lancia reti e beve pozioni curative: mantieni la pressione così le pozioni non lo salvano.", ptBR = "Atira à distância, prende com redes e bebe poções de cura: mantenha a pressão para as poções não o salvarem.", ruRU = "Стреляет издалека, бросает сети и пьёт лечебные зелья: держите постоянный урон, чтобы зелья его не спасли.", koKR = "원거리 사격과 그물을 쓰고 치유 물약을 마십니다. 물약이 소용없도록 꾸준히 몰아붙이세요.", zhCN = "会远程射击、用网定人并喝治疗药水，保持持续输出，别让药水救了他。", zhTW = "會遠程射擊、用網定人並喝治療藥水，保持持續輸出，別讓藥水救了他。",
  },
  [274] = { -- Halycon (Blackrock Spire)
    enUS = "Worg matriarch. When she dies, Gizrul the Slavener comes running to avenge her: don't rest straight away.",
    esES = "Matriarca huarga. Al morir, Gizrul el esclavista llega corriendo para vengarla: no os sentéis a descansar enseguida.",
    deDE = "Worgmatriarchin. Stirbt sie, kommt Gizrul der Geifernde, um sie zu rächen: ruht euch nicht sofort aus.", frFR = "Matriarche worg. À sa mort, Gizrul l'esclavagiste accourt pour la venger : ne vous reposez pas tout de suite.", itIT = "Matriarca worg. Quando muore, Gizrul arriva di corsa a vendicarla: non riposatevi subito.", ptBR = "Matriarca worg. Quando ela morre, Gizrul, o Subjugador, vem correndo vingá-la: não descansem logo.", ruRU = "Ворг-матриарх. После её смерти прибегает Гизрул Поработитель, чтобы отомстить: не садитесь отдыхать сразу.", koKR = "늑대 여족장입니다. 죽으면 흉포한 기즈룰이 복수하러 달려오니 바로 쉬지 마세요.", zhCN = "座狼女族长。她死后奴役者基兹鲁尔会冲过来复仇，别急着坐下休息。", zhTW = "座狼女族長。她死後奴役者基茲盧爾會衝過來復仇，別急著坐下休息。",
  },
  [273] = { -- Gizrul the Slavener (Blackrock Spire)
    enUS = "Runs in after Halycon dies and goes into a frenzy: hunters can calm it with Tranquilizing Shot, otherwise burn him fast.",
    esES = "Llega tras la muerte de Halycon y entra en frenesí: los cazadores pueden calmarlo con Disparo tranquilizante; si no, acaba rápido.",
    deDE = "Stürmt nach Halycons Tod herein und wird rasend: Jäger können ihn mit Beruhigender Schuss besänftigen, sonst schnell töten.", frFR = "Arrive après la mort de Halycon et entre en frénésie : les chasseurs peuvent le calmer avec Tir tranquillisant, sinon tuez-le vite.", itIT = "Arriva dopo la morte di Halycon e va in frenesia: i cacciatori possono calmarlo col Tiro Tranquillante, altrimenti abbattilo in fretta.", ptBR = "Chega depois que Halycon morre e entra em frenesi: caçadores podem acalmá-lo com Tiro Tranquilizante; senão, acabe rápido.", ruRU = "Прибегает после смерти Халикон и впадает в бешенство: охотники могут снять его Усмиряющим выстрелом, иначе убивайте быстро.", koKR = "할리콘이 죽으면 달려와 광란에 빠집니다. 사냥꾼은 평정의 사격으로 진정시키고, 아니면 빨리 처치하세요.", zhCN = "哈雷肯死后冲进来并进入狂乱，猎人可用宁神射击解除，否则尽快击杀。", zhTW = "哈雷肯死後衝進來並進入狂亂，獵人可用寧神射擊解除，否則盡快擊殺。",
  },
  [275] = { -- Overlord Wyrmthalak (Blackrock Spire)
    enUS = "Calls two Bloodaxe veterans when his health gets low: keep control ready. He drops a gem for the Upper Spire key quest.",
    esES = "Llama a dos veteranos Hacha de Sangre cuando le queda poca salud: ten el control preparado. Suelta una gema para la misión de la llave de la Cumbre.",
    deDE = "Ruft bei niedriger Gesundheit zwei Veteranen der Blutaxt: Kontrolleffekte bereithalten. Er hinterlässt einen Edelstein für die Schlüsselquest der Oberen Spitze.", frFR = "Appelle deux vétérans Hache-sanglante quand sa vie baisse : gardez du contrôle prêt. Il laisse une gemme pour la quête de la clé du sommet.", itIT = "Chiama due veterani Ascia Insanguinata quando la salute cala: tieni pronto il controllo. Lascia una gemma per la missione della chiave della Guglia Superiore.", ptBR = "Chama dois veteranos Machado Sangrento quando a vida baixa: deixe controle pronto. Larga uma gema da missão da chave do Pico Superior.", ruRU = "При низком здоровье зовёт двух ветеранов Кровавого Топора: держите контроль наготове. С него падает камень для задания на ключ от Верхней части.", koKR = "생명력이 낮아지면 피도끼 노병 둘을 부릅니다. 군중 제어를 준비하세요. 상층 열쇠 퀘스트용 보석을 떨어뜨립니다.", zhCN = "血量低时会召唤两名血斧老兵，准备好控制。他掉落上层钥匙任务所需的宝石。", zhTW = "血量低時會召喚兩名血斧老兵，準備好控制。他掉落上層鑰匙任務所需的寶石。",
  },
  [3062] = { -- Pyroguard Emberseer (Blackrock Spire)
    enUS = "Use the altar in his hall to start: the incarcerators chained to him attack first, then he breaks free. Heavy fire damage to the whole group.",
    esES = "Usa el altar de su sala para empezar: primero atacan los carceleros que lo retienen y después se libera. Mucho daño de fuego a todo el grupo.",
    deDE = "Benutzt den Altar in seiner Halle, um zu beginnen: zuerst greifen die Kerkermeister an, die ihn halten, dann befreit er sich. Viel Feuerschaden auf die ganze Gruppe.", frFR = "Utilisez l'autel de sa salle pour commencer : les geôliers qui le retiennent attaquent d'abord, puis il se libère. Gros dégâts de feu sur tout le groupe.", itIT = "Usa l'altare nella sua sala per iniziare: prima attaccano i carcerieri che lo trattengono, poi si libera. Molti danni da fuoco a tutto il gruppo.", ptBR = "Use o altar do salão para começar: os carcereiros que o prendem atacam primeiro e depois ele se liberta. Muito dano de fogo em todo o grupo.", ruRU = "Начните бой через алтарь в его зале: сначала нападают удерживающие его тюремщики, потом он вырывается. Много урона огнём по всей группе.", koKR = "방의 제단을 사용해 시작합니다. 그를 붙잡고 있던 간수들이 먼저 공격하고 이후 그가 풀려납니다. 파티 전체에 화염 피해가 큽니다.", zhCN = "使用大厅里的祭坛开始：束缚他的禁锢者先发起攻击，随后他挣脱出来。全队会受到大量火焰伤害。", zhTW = "使用大廳裡的祭壇開始：束縛他的禁錮者先發起攻擊，隨後他掙脫出來。全隊會受到大量火焰傷害。",
  },
  [3063] = { -- Warchief Rend Blackhand (Blackrock Spire)
    enUS = "Waves of dragonkin and orcs come first in the stadium, then Rend arrives riding Gyth. Kill the dragon and Rend jumps down.",
    esES = "En el estadio llegan primero oleadas de dragones y orcos; después aparece Rend montado en Gyth. Mata al dragón y Rend salta al suelo.",
    deDE = "Im Stadion kommen erst Wellen von Drachkin und Orcs, dann erscheint Rend auf Gyth. Tötet den Drachen, dann springt Rend herunter.", frFR = "Dans le stade, des vagues de dragons et d'orcs arrivent d'abord, puis Rend surgit sur Gyth. Tuez le dragon et Rend descend.", itIT = "Nello stadio arrivano prima ondate di draghi e orchi, poi Rend in groppa a Gyth. Uccidi il drago e Rend salta giù.", ptBR = "No estádio vêm primeiro ondas de dragões e orcs, depois Rend chega montado em Gyth. Mate o dragão e Rend pula para o chão.", ruRU = "Сначала на стадион выходят волны драконов и орков, затем Ренд прилетает верхом на Гите. Убейте дракона, и Ренд спрыгнет вниз.", koKR = "경기장에 용족과 오크 무리가 먼저 몰려오고, 이어 렌드가 기스를 타고 나타납니다. 용을 잡으면 렌드가 내려옵니다.", zhCN = "竞技场里先来几波龙类和兽人，然后雷德骑着盖斯出现。击杀巨龙后雷德会跳下来。", zhTW = "競技場裡先來幾波龍類和獸人，然後雷德騎著蓋斯出現。擊殺巨龍後雷德會跳下來。",
  },
  [3068] = { -- The Beast (Blackrock Spire)
    enUS = "Fears the group with a roar and knocks players back with fire: tank it against a wall and bring fear protection.",
    esES = "Asusta al grupo con un rugido y empuja con fuego: tanquéalo contra una pared y lleva protección contra el miedo.",
    deDE = "Versetzt die Gruppe mit einem Brüllen in Furcht und stößt Spieler mit Feuer zurück: tankt es an einer Wand und bringt Furchtschutz mit.", frFR = "Effraie le groupe d'un rugissement et repousse les joueurs avec du feu : tankez-le contre un mur et prévoyez une protection contre la peur.", itIT = "Spaventa il gruppo col ruggito e respinge i giocatori col fuoco: tankalo contro un muro e porta protezioni dalla paura.", ptBR = "Amedronta o grupo com um rugido e empurra jogadores com fogo: tanque-a contra uma parede e leve proteção contra medo.", ruRU = "Пугает группу рёвом и отбрасывает игроков огнём: танкуйте у стены и запаситесь защитой от страха.", koKR = "포효로 공포를 걸고 화염으로 밀쳐 냅니다. 벽을 등지고 방어하고 공포 방지를 준비하세요.", zhCN = "会用咆哮恐惧全队，并用火焰击退玩家。背靠墙坦它，准备好防恐惧手段。", zhTW = "會用咆哮恐懼全隊，並用火焰擊退玩家。背靠牆坦它，準備好防恐懼手段。",
  },
  [3069] = { -- General Drakkisath (Blackrock Spire)
    enUS = "Pull his two elite guards away or kill them first. Alliance players doing the Onyxia attunement touch his brand afterwards.",
    esES = "Aparta a sus dos guardias de élite o mátalos primero. Los de la Alianza que hacen la sintonización de Onyxia tocan después su marca.",
    deDE = "Zieht seine zwei Elitewachen weg oder tötet sie zuerst. Allianzspieler mit der Onyxia-Einstimmung berühren danach sein Brandzeichen.", frFR = "Éloignez ses deux gardes d'élite ou tuez-les d'abord. Les joueurs de l'Alliance faisant l'accès à Onyxia touchent ensuite sa marque.", itIT = "Allontana le sue due guardie d'élite o uccidile prima. I giocatori dell'Alleanza che fanno la sintonia di Onyxia toccano poi il suo marchio.", ptBR = "Afaste os dois guardas de elite ou mate-os primeiro. Jogadores da Aliança na sintonização de Onyxia tocam a marca dele depois.", ruRU = "Отведите двух его элитных стражей или убейте их первыми. Игроки Альянса, проходящие допуск к Ониксии, затем касаются его клейма.", koKR = "정예 경비병 둘을 떼어 내거나 먼저 처치하세요. 오닉시아 입장 퀘스트 중인 얼라이언스는 이후 그의 낙인을 만집니다.", zhCN = "把他的两名精英卫兵拉开或先杀掉。做奥妮克希亚钥匙任务的联盟玩家战后要触摸他的烙印。", zhTW = "把他的兩名精英衛兵拉開或先殺掉。做奧妮克希亞鑰匙任務的聯盟玩家戰後要觸摸他的烙印。",
  },
  [3070] = { -- Lord Valthalak (Blackrock Spire)
    enUS = "Only appears when summoned with the brazier from the tier 0.5 armor quest line; otherwise he isn't here.",
    esES = "Solo aparece si se le invoca con el brasero de la cadena de misiones del conjunto de nivel 0.5; si no, no está.",
    deDE = "Erscheint nur, wenn er mit dem Kohlenbecken der Questreihe zum Set der Stufe 0.5 beschworen wird; sonst ist er nicht da.", frFR = "N'apparaît que s'il est invoqué avec le brasero de la suite de quêtes de l'ensemble de palier 0.5 ; sinon il n'est pas là.", itIT = "Compare solo se evocato col braciere della catena di missioni del set di livello 0.5; altrimenti non c'è.", ptBR = "Só aparece se for invocado com o braseiro da série de missões do conjunto nível 0.5; senão, ele não está lá.", ruRU = "Появляется, только если призвать его жаровней из цепочки заданий на комплект 0.5; иначе его нет.", koKR = "0.5 단계 방어구 연계 퀘스트의 화로로 소환해야만 나타나며, 평소에는 없습니다.", zhCN = "只有用0.5套装任务线的火盆召唤才会出现，平时不在。", zhTW = "只有用0.5套裝任務線的火盆召喚才會出現，平時不在。",
  },
  -- Blackrock Depths
  [227] = { -- High Interrogator Gerstahn (Blackrock Depths)
    enUS = "Fears the group, burns mana and puts shadow damage over time on players: dispel it and keep the casters a little spread.",
    esES = "Asusta al grupo, quema maná y aplica daño de sombras con el tiempo: disípalo y que los lanzadores estén algo separados.",
    deDE = "Versetzt die Gruppe in Furcht, verbrennt Mana und belegt Spieler mit Schattenschaden über Zeit: bannt ihn und verteilt die Zauberer etwas.", frFR = "Effraie le groupe, brûle le mana et inflige des dégâts d'ombre sur la durée : dissipez-les et dispersez un peu les lanceurs de sorts.", itIT = "Spaventa il gruppo, brucia mana e infligge danni d'ombra nel tempo: dissipali e tieni gli incantatori un po' sparsi.", ptBR = "Amedronta o grupo, queima mana e aplica dano sombrio contínuo: dissipe e deixe os conjuradores um pouco espalhados.", ruRU = "Пугает группу, сжигает ману и накладывает периодический урон тьмой: рассеивайте его и держите заклинателей чуть порознь.", koKR = "공포를 걸고 마나를 태우며 지속 암흑 피해를 줍니다. 해제하고 시전자들은 조금 흩어지세요.", zhCN = "会恐惧全队、燃烧法力并施加持续暗影伤害，及时驱散，施法者稍微散开。", zhTW = "會恐懼全隊、燃燒法力並施加持續暗影傷害，及時驅散，施法者稍微散開。",
  },
  [228] = { -- Lord Roccor (Blackrock Depths)
    enUS = "Fire elemental lord with shocks and a stunning ground tremor: a steady tank-and-heal fight.",
    esES = "Señor elemental de fuego con choques y un temblor de tierra que aturde: combate de tanquear y curar sin más.",
    deDE = "Feuerelementarlord mit Schocks und einem betäubenden Erdbeben: ein ruhiger Tank-und-Heil-Kampf.", frFR = "Seigneur élémentaire de feu avec des horions et une secousse étourdissante : un combat posé de tank et soins.", itIT = "Signore elementale del fuoco con scosse e un tremore che stordisce: un tranquillo scontro di tank e cure.", ptBR = "Senhor elemental do fogo com choques e um tremor atordoante: luta tranquila de tanque e cura.", ruRU = "Повелитель огненных элементалей с шоками и оглушающим сотрясением земли: спокойный бой «танк и лекарь».", koKR = "충격 주문과 기절시키는 지진을 쓰는 불의 정령 군주입니다. 차분히 방어하고 치유하면 됩니다.", zhCN = "火元素领主，会施放震击和昏迷的地面震颤，稳稳地坦和奶即可。", zhTW = "火元素領主，會施放震擊和昏迷的地面震顫，穩穩地坦和補即可。",
  },
  [229] = { -- Houndmaster Grebmar (Blackrock Depths)
    enUS = "Comes with hounds: kill or control the dogs first, then focus him.",
    esES = "Viene con sabuesos: mata o controla primero a los perros y luego céntrate en él.",
    deDE = "Kommt mit Hunden: tötet oder kontrolliert zuerst die Hunde, dann konzentriert euch auf ihn.", frFR = "Arrive avec des chiens : tuez-les ou contrôlez-les d'abord, puis concentrez-vous sur lui.", itIT = "Arriva con dei segugi: uccidi o controlla prima i cani, poi concentrati su di lui.", ptBR = "Vem com cães: mate ou controle os cães primeiro e depois foque nele.", ruRU = "Приходит с гончими: сначала убейте или обездвижьте собак, потом бейте его.", koKR = "사냥개와 함께 옵니다. 개들을 먼저 처치하거나 묶은 뒤 그를 집중 공격하세요.", zhCN = "带着猎犬出现，先击杀或控制猎犬，再集中打他。", zhTW = "帶著獵犬出現，先擊殺或控制獵犬，再集中打他。",
  },
  [230] = { -- Ring of Law (Blackrock Depths)
    enUS = "Stepping into the arena locks the gates: two waves of beasts come first, then a random champion. Don't enter until everyone is ready.",
    esES = "Al entrar en la arena se cierran las puertas: primero llegan dos oleadas de bestias y luego un campeón al azar. No entréis hasta estar listos.",
    deDE = "Betretet ihr die Arena, schließen sich die Tore: erst kommen zwei Wellen Bestien, dann ein zufälliger Champion. Betretet sie erst, wenn alle bereit sind.", frFR = "Entrer dans l'arène ferme les grilles : deux vagues de bêtes arrivent, puis un champion au hasard. N'entrez que lorsque tout le monde est prêt.", itIT = "Entrare nell'arena chiude i cancelli: arrivano prima due ondate di bestie, poi un campione casuale. Entrate solo quando tutti sono pronti.", ptBR = "Entrar na arena fecha os portões: primeiro vêm duas ondas de feras, depois um campeão aleatório. Só entrem quando todos estiverem prontos.", ruRU = "Шаг на арену запирает ворота: сначала две волны зверей, потом случайный чемпион. Не заходите, пока все не готовы.", koKR = "투기장에 들어서면 문이 닫힙니다. 야수 무리가 두 번 나온 뒤 무작위 투사가 나옵니다. 모두 준비되면 들어가세요.", zhCN = "踏入竞技场后大门会关闭：先来两波野兽，然后是一名随机的勇士。所有人准备好再进去。", zhTW = "踏入競技場後大門會關閉：先來兩波野獸，然後是一名隨機的勇士。所有人準備好再進去。",
  },
  [231] = { -- Pyromancer Loregrain (Blackrock Depths)
    enUS = "Fire caster: interrupt what you can and keep ranged players out of his fire.",
    esES = "Lanzador de fuego: interrumpe lo que puedas y que los de distancia se aparten de su fuego.",
    deDE = "Feuerzauberer: unterbrecht, was ihr könnt, und haltet Fernkämpfer aus seinem Feuer.", frFR = "Lanceur de feu : interrompez ce que vous pouvez et gardez les joueurs à distance hors de son feu.", itIT = "Incantatore di fuoco: interrompi quello che puoi e tieni chi attacca a distanza fuori dal suo fuoco.", ptBR = "Conjurador de fogo: interrompa o que puder e mantenha quem ataca à distância fora do fogo.", ruRU = "Маг огня: прерывайте что можете и держите бойцов дальнего боя вне его огня.", koKR = "화염 시전자입니다. 가능한 주문은 차단하고 원거리는 불길 밖에 있으세요.", zhCN = "火焰施法者，能打断就打断，远程避开他的火焰。", zhTW = "火焰施法者，能打斷就打斷，遠程避開他的火焰。",
  },
  [232] = { -- Lord Incendius (Blackrock Depths)
    enUS = "Fire lord at the Black Anvil: heavy fire damage to everyone nearby, so fire resistance helps.",
    esES = "Señor del fuego del Yunque Negro: mucho daño de fuego a todos los cercanos, así que la resistencia al fuego ayuda.",
    deDE = "Feuerlord am Schwarzen Amboss: viel Feuerschaden auf alle in der Nähe, Feuerwiderstand hilft.", frFR = "Seigneur du feu à l'Enclume noire : gros dégâts de feu sur tous les proches, la résistance au feu aide.", itIT = "Signore del fuoco all'Incudine Nera: molti danni da fuoco a tutti i vicini, la resistenza al fuoco aiuta.", ptBR = "Senhor do fogo na Bigorna Negra: muito dano de fogo em todos por perto, então resistência a fogo ajuda.", ruRU = "Повелитель огня у Чёрной наковальни: сильный урон огнём по всем рядом, сопротивление огню поможет.", koKR = "검은 모루의 불의 군주입니다. 주변 모두에게 화염 피해가 크니 화염 저항이 도움이 됩니다.", zhCN = "黑铁砧旁的火焰领主，对附近所有人造成大量火焰伤害，火抗有帮助。", zhTW = "黑鐵砧旁的火焰領主，對附近所有人造成大量火焰傷害，火抗有幫助。",
  },
  [233] = { -- Warder Stilgiss (Blackrock Depths)
    enUS = "Arrives with his hound Verek. His frost spells root and slow, so stay spread and kill the dog when you can.",
    esES = "Llega con su perro Verek. Sus hechizos de escarcha inmovilizan y ralentizan: separaos y matad al perro cuando podáis.",
    deDE = "Kommt mit seinem Hund Verek. Seine Frostzauber fesseln und verlangsamen: verteilt euch und tötet den Hund, wenn möglich.", frFR = "Arrive avec son chien Verek. Ses sorts de givre immobilisent et ralentissent : dispersez-vous et tuez le chien dès que possible.", itIT = "Arriva col suo segugio Verek. I suoi incantesimi di gelo immobilizzano e rallentano: sparpagliatevi e uccidete il cane appena potete.", ptBR = "Chega com o cão Verek. As magias de gelo prendem e lentificam: espalhem-se e matem o cão quando puderem.", ruRU = "Приходит со своим псом Вереком. Его ледяные чары сковывают и замедляют: расходитесь и убейте пса, когда сможете.", koKR = "사냥개 베렉과 함께 옵니다. 냉기 주문이 묶고 느리게 하니 흩어지고 가능하면 개를 처치하세요.", zhCN = "和他的猎犬一同出现。冰霜法术会定身和减速，散开站位，有机会就先杀狗。", zhTW = "和他的獵犬一同出現。冰霜法術會定身和減速，散開站位，有機會就先殺狗。",
  },
  [234] = { -- Fineous Darkvire (Blackrock Depths)
    enUS = "Dark Iron architect who fights like a paladin: interrupt his heals and keep the damage steady.",
    esES = "Arquitecto Hierro Negro que lucha como un paladín: interrumpe sus curas y mantén el daño constante.",
    deDE = "Dunkeleisen-Architekt, der wie ein Paladin kämpft: unterbrecht seine Heilungen und haltet den Schaden konstant.", frFR = "Architecte Sombrefer qui se bat comme un paladin : interrompez ses soins et maintenez les dégâts.", itIT = "Architetto Ferroscuro che combatte come un paladino: interrompi le sue cure e mantieni il danno costante.", ptBR = "Arquiteto Ferro Negro que luta como paladino: interrompa as curas e mantenha o dano constante.", ruRU = "Архитектор Чёрного Железа, сражающийся как паладин: прерывайте его лечение и держите урон ровным.", koKR = "성기사처럼 싸우는 검은무쇠 건축가입니다. 치유를 차단하고 꾸준히 공격하세요.", zhCN = "像圣骑士一样作战的黑铁建筑师，打断他的治疗并保持稳定输出。", zhTW = "像聖騎士一樣作戰的黑鐵建築師，打斷他的治療並保持穩定輸出。",
  },
  [235] = { -- Bael'Gar (Blackrock Depths)
    enUS = "A huge lava giant that brings small fire elementals into the fight: keep them under control while you burn him.",
    esES = "Un enorme gigante de lava que trae pequeños elementales de fuego al combate: contrólalos mientras lo derribas.",
    deDE = "Ein riesiger Lavariese, der kleine Feuerelementare in den Kampf bringt: haltet sie in Schach, während ihr ihn bekämpft.", frFR = "Un énorme géant de lave qui amène de petits élémentaires de feu : gardez-les sous contrôle pendant que vous le tuez.", itIT = "Un enorme gigante di lava che porta piccoli elementali di fuoco: tienili sotto controllo mentre lo abbatti.", ptBR = "Um enorme gigante de lava que traz pequenos elementais de fogo: mantenha-os sob controle enquanto o derruba.", ruRU = "Огромный лавовый великан, приводящий в бой мелких огненных элементалей: держите их под контролем, пока бьёте его.", koKR = "작은 불의 정령을 끌어들이는 거대한 용암 거인입니다. 그를 공격하는 동안 정령들을 통제하세요.", zhCN = "巨大的熔岩巨人，会带来小型火元素，输出他的同时控制住这些小怪。", zhTW = "巨大的熔岩巨人，會帶來小型火元素，輸出他的同時控制住這些小怪。",
  },
  [236] = { -- General Angerforge (Blackrock Depths)
    enUS = "At low health he calls a group of Anvilrage reinforcements: save AoE and cooldowns for that moment.",
    esES = "Con poca salud llama a un grupo de refuerzos Yunque Colérico: guarda el daño en área y las habilidades fuertes para entonces.",
    deDE = "Bei niedriger Gesundheit ruft er eine Gruppe Verstärkung des Zornambosses: spart Flächenschaden und Abklingzeiten dafür.", frFR = "À faible vie, il appelle un groupe de renforts Enclume-de-rage : gardez la zone et les temps de recharge pour ce moment.", itIT = "Con poca salute chiama un gruppo di rinforzi Incudine Furente: tieni danni ad area e abilità forti per quel momento.", ptBR = "Com pouca vida ele chama um grupo de reforços Bigorna Raivosa: guarde dano em área e habilidades fortes para esse momento.", ruRU = "При низком здоровье зовёт отряд подкрепления Ярости Наковальни: приберегите урон по площади и сильные способности.", koKR = "생명력이 낮아지면 분노의 모루 지원군을 부릅니다. 그때를 위해 광역 공격과 주요 기술을 아껴 두세요.", zhCN = "血量低时会召唤一队铁怒援军，把范围伤害和大招留到那时。", zhTW = "血量低時會召喚一隊鐵怒援軍，把範圍傷害和大招留到那時。",
  },
  [237] = { -- Golem Lord Argelmach (Blackrock Depths)
    enUS = "Pulling him wakes the golems in his room: clear them before engaging, and watch for his chain lightning.",
    esES = "Al atraerlo despiertan los gólems de su sala: límpialos antes y vigila su cadena de relámpagos.",
    deDE = "Greift ihr ihn an, erwachen die Golems in seinem Raum: räumt sie vorher weg und achtet auf seinen Kettenblitzschlag.", frFR = "L'attirer réveille les golems de sa salle : éliminez-les avant et méfiez-vous de ses éclairs en chaîne.", itIT = "Attirarlo risveglia i golem della sua stanza: eliminali prima e attento alla sua catena di fulmini.", ptBR = "Puxá-lo acorda os golens da sala: limpe-os antes e cuidado com a cadeia de raios.", ruRU = "Нападение на него пробуждает големов в зале: перебейте их заранее и следите за цепной молнией.", koKR = "그를 끌면 방 안의 골렘이 깨어납니다. 미리 처리하고 연쇄 번개를 조심하세요.", zhCN = "拉他会唤醒房间里的傀儡，先清理掉，并注意他的闪电链。", zhTW = "拉他會喚醒房間裡的傀儡，先清理掉，並注意他的閃電鏈。",
  },
  [238] = { -- Hurley Blackbreath (Blackrock Depths)
    enUS = "In the Grim Guzzler's back room: he and his cronies arrive when the kegs there are smashed. Watch for his fire breath.",
    esES = "En la trastienda de la taberna: él y sus compinches llegan al romper los barriles de allí. Cuidado con su aliento de fuego.",
    deDE = "Im Hinterzimmer der Taverne: er und seine Kumpane kommen, wenn die Fässer dort zerschlagen werden. Achtet auf seinen Feueratem.", frFR = "Dans l'arrière-salle de la taverne : lui et ses acolytes arrivent quand on casse les tonneaux. Attention à son souffle de feu.", itIT = "Nel retro della taverna: lui e i suoi compari arrivano quando si rompono i barili lì. Attento al suo soffio di fuoco.", ptBR = "Nos fundos da taverna: ele e os comparsas chegam quando os barris dali são quebrados. Cuidado com o sopro de fogo.", ruRU = "В подсобке трактира: он с дружками приходит, когда там разбивают бочки. Берегитесь его огненного дыхания.", koKR = "술집 뒷방에서 술통을 부수면 그와 패거리가 나타납니다. 화염 숨결을 조심하세요.", zhCN = "在黑铁酒吧的后屋：打碎那里的酒桶后，他和他的同伙会出现。小心他的火焰吐息。", zhTW = "在黑鐵酒吧的後屋：打碎那裡的酒桶後，他和他的同夥會出現。小心他的火焰吐息。",
  },
  [239] = { -- Phalanx (Blackrock Depths)
    enUS = "Golem guard of the Grim Guzzler: tank and burn it, and keep non-tanks out of its melee range.",
    esES = "Gólem guardián de la taberna: tanquéalo y acaba con él, y que solo el tanque esté a su alcance cuerpo a cuerpo.",
    deDE = "Golemwache der Taverne: tanken und niederbrennen, Nicht-Tanks bleiben außer Nahkampfreichweite.", frFR = "Golem gardien de la taverne : tankez-le et abattez-le, les non-tanks hors de sa portée de mêlée.", itIT = "Golem guardiano della taverna: tankalo e abbattilo, chi non tanka stia fuori dalla sua portata in mischia.", ptBR = "Golem guardião da taverna: tanque e derrube, e quem não é tanque fique fora do alcance corpo a corpo.", ruRU = "Голем-страж трактира: танкуйте и добивайте, всем кроме танка держаться вне его ближнего боя.", koKR = "술집을 지키는 골렘입니다. 방어하며 처치하고, 방어 전담 외에는 근접 범위 밖에 있으세요.", zhCN = "黑铁酒吧的傀儡守卫，坦住打掉即可，坦克以外的人别站在近战范围内。", zhTW = "黑鐵酒吧的傀儡守衛，坦住打掉即可，坦克以外的人別站在近戰範圍內。",
  },
  [240] = { -- Ribbly Screwspigot (Blackrock Depths)
    enUS = "Goblin in the Grim Guzzler who fights with his friends; his head is wanted for a quest.",
    esES = "Goblin de la taberna que pelea con sus amigos; su cabeza se busca para una misión.",
    deDE = "Goblin in der Taverne, der mit seinen Freunden kämpft; sein Kopf wird für eine Quest gesucht.", frFR = "Gobelin de la taverne qui se bat avec ses amis ; sa tête est demandée pour une quête.", itIT = "Goblin della taverna che combatte coi suoi amici; la sua testa serve per una missione.", ptBR = "Goblin da taverna que luta com os amigos; a cabeça dele é procurada para uma missão.", ruRU = "Гоблин в трактире, дерётся вместе с приятелями; его голова нужна для задания.", koKR = "술집에서 친구들과 함께 싸우는 고블린입니다. 그의 머리는 퀘스트에 필요합니다.", zhCN = "黑铁酒吧里会和朋友一起作战的地精，他的头是任务物品。", zhTW = "黑鐵酒吧裡會和朋友一起作戰的地精，他的頭是任務物品。",
  },
  [241] = { -- Plugger Spazzring (Blackrock Depths)
    enUS = "Attacking him turns the whole Grim Guzzler hostile, so clear it carefully. He drops the key to the bar's back door.",
    esES = "Atacarlo vuelve hostil a toda la taberna, así que limpia con cuidado. Suelta la llave de la puerta trasera del bar.",
    deDE = "Ein Angriff auf ihn macht die ganze Taverne feindlich, also räumt vorsichtig. Er hinterlässt den Schlüssel zur Hintertür der Bar.", frFR = "L'attaquer rend toute la taverne hostile, nettoyez prudemment. Il laisse la clé de la porte arrière du bar.", itIT = "Attaccarlo rende ostile tutta la taverna, quindi pulisci con calma. Lascia la chiave della porta sul retro del bar.", ptBR = "Atacá-lo deixa toda a taverna hostil, então limpe com cuidado. Ele larga a chave da porta dos fundos do bar.", ruRU = "Нападение на него делает весь трактир враждебным, зачищайте осторожно. С него падает ключ от задней двери бара.", koKR = "그를 공격하면 술집 전체가 적대적으로 변하니 조심해서 정리하세요. 술집 뒷문 열쇠를 떨어뜨립니다.", zhCN = "攻击他会让整个黑铁酒吧敌对，清怪要小心。他掉落酒吧后门的钥匙。", zhTW = "攻擊他會讓整個黑鐵酒吧敵對，清怪要小心。他掉落酒吧後門的鑰匙。",
  },
  [2791] = { -- The Vault (Blackrock Depths)
    enUS = "Open the relic coffers with the keys the Dark Keepers carry. Opening the secret safe releases guards and golems, so be ready.",
    esES = "Abre los cofres de reliquias con las llaves que llevan los Guardianes Oscuros. Abrir la caja fuerte secreta libera guardias y gólems: estate listo.",
    deDE = "Öffnet die Reliktkassetten mit den Schlüsseln der Dunkelhüter. Das Öffnen des geheimen Safes ruft Wachen und Golems herbei, seid bereit.", frFR = "Ouvrez les coffres à reliques avec les clés des Gardiens sombres. Ouvrir le coffre secret libère gardes et golems, soyez prêts.", itIT = "Apri gli scrigni delle reliquie con le chiavi dei Custodi Oscuri. Aprire la cassaforte segreta libera guardie e golem: tenetevi pronti.", ptBR = "Abra os cofres de relíquias com as chaves dos Guardiões Sombrios. Abrir o cofre secreto libera guardas e golens, então estejam prontos.", ruRU = "Открывайте ларцы с реликвиями ключами Тёмных хранителей. Открытие тайного сейфа выпускает стражей и големов — будьте готовы.", koKR = "어둠의 수호자가 지닌 열쇠로 유물 상자를 여세요. 비밀 금고를 열면 경비병과 골렘이 나오니 준비하세요.", zhCN = "用黑暗守护者身上的钥匙打开遗物箱。打开秘密保险箱会放出守卫和傀儡，做好准备。", zhTW = "用黑暗守護者身上的鑰匙打開遺物箱。打開秘密保險箱會放出守衛和傀儡，做好準備。",
  },
  [242] = { -- Ambassador Flamelash (Blackrock Depths)
    enUS = "Fire spirits keep walking toward him and empower him when they arrive: kill or slow them before they reach him.",
    esES = "Unos espíritus de fuego caminan hacia él y lo potencian al llegar: mátalos o ralentízalos antes de que lo alcancen.",
    deDE = "Feuergeister laufen ständig auf ihn zu und stärken ihn, wenn sie ankommen: tötet oder verlangsamt sie vorher.", frFR = "Des esprits de feu marchent vers lui et le renforcent en arrivant : tuez-les ou ralentissez-les avant.", itIT = "Spiriti di fuoco camminano verso di lui e lo potenziano quando arrivano: uccidili o rallentali prima.", ptBR = "Espíritos de fogo caminham até ele e o fortalecem ao chegar: mate ou lentifique-os antes.", ruRU = "Огненные духи постоянно идут к нему и усиливают его, когда доходят: убивайте или замедляйте их по пути.", koKR = "불의 정령들이 계속 그에게 걸어가 닿으면 그를 강화합니다. 닿기 전에 처치하거나 느리게 하세요.", zhCN = "火焰之灵会不断走向他，到达后会强化他，在它们抵达前击杀或减速。", zhTW = "火焰之靈會不斷走向他，到達後會強化他，在它們抵達前擊殺或減速。",
  },
  [243] = { -- The Seven (Blackrock Depths)
    enUS = "Talk to Doom'rel to start: the seven dwarves come one by one, each as soon as the previous one dies. Pace your mana.",
    esES = "Habla con Doom'rel para empezar: los siete enanos vienen uno a uno, cada uno en cuanto muere el anterior. Dosifica el maná.",
    deDE = "Sprecht mit Doom'rel, um zu beginnen: die sieben Zwerge kommen einzeln, jeder sobald der vorige stirbt. Teilt euer Mana ein.", frFR = "Parlez à Doom'rel pour commencer : les sept nains arrivent un par un, chacun dès que le précédent meurt. Gérez votre mana.", itIT = "Parla con Doom'rel per iniziare: i sette nani arrivano uno alla volta, ognuno appena muore il precedente. Dosa il mana.", ptBR = "Fale com Doom'rel para começar: os sete anões vêm um a um, cada um assim que o anterior morre. Poupe mana.", ruRU = "Поговорите с Doom'rel, чтобы начать: семь дворфов идут по одному, каждый сразу после смерти предыдущего. Экономьте ману.", koKR = "Doom'rel에게 말을 걸어 시작합니다. 일곱 드워프가 앞 사람이 죽는 대로 하나씩 나오니 마나를 조절하세요.", zhCN = "与Doom'rel对话开始：七名矮人逐个上场，前一个死后下一个立刻出现。注意分配法力。", zhTW = "與Doom'rel對話開始：七名矮人逐個上場，前一個死後下一個立刻出現。注意分配法力。",
  },
  [244] = { -- Magmus (Blackrock Depths)
    enUS = "The statues along his hall breathe fire during the fight: stay out of their lines and kill him quickly.",
    esES = "Las estatuas de su sala escupen fuego durante el combate: apártate de su trayectoria y acaba rápido con él.",
    deDE = "Die Statuen in seiner Halle speien während des Kampfes Feuer: bleibt aus ihren Linien und tötet ihn schnell.", frFR = "Les statues de sa salle crachent du feu pendant le combat : restez hors de leur trajectoire et tuez-le vite.", itIT = "Le statue lungo la sua sala sputano fuoco durante lo scontro: stai fuori dalle loro linee e abbattilo in fretta.", ptBR = "As estátuas do salão cospem fogo durante a luta: fique fora da linha delas e acabe com ele rápido.", ruRU = "Статуи в его зале во время боя изрыгают огонь: не стойте на их линиях и убивайте его быстро.", koKR = "전투 중 통로의 석상들이 불을 뿜습니다. 불길이 닿는 선을 피하고 빨리 처치하세요.", zhCN = "战斗时大厅两侧的雕像会喷火，避开喷火路线，尽快击杀他。", zhTW = "戰鬥時大廳兩側的雕像會噴火，避開噴火路線，盡快擊殺他。",
  },
  [2789] = { -- Princess Moira Bronzebeard (Blackrock Depths)
    enUS = "She heals the Emperor: interrupt or crowd-control her. Alliance players on the princess quest must not kill her.",
    esES = "Cura al Emperador: interrúmpela o contrólala. Los de la Alianza con la misión de la princesa no deben matarla.",
    deDE = "Sie heilt den Imperator: unterbrecht oder kontrolliert sie. Allianzspieler mit der Prinzessinnenquest dürfen sie nicht töten.", frFR = "Elle soigne l'Empereur : interrompez-la ou contrôlez-la. Les joueurs de l'Alliance avec la quête de la princesse ne doivent pas la tuer.", itIT = "Cura l'Imperatore: interrompila o controllala. I giocatori dell'Alleanza con la missione della principessa non devono ucciderla.", ptBR = "Ela cura o Imperador: interrompa ou controle-a. Jogadores da Aliança com a missão da princesa não devem matá-la.", ruRU = "Она лечит императора: прерывайте или обездвиживайте её. Игрокам Альянса с заданием о принцессе нельзя её убивать.", koKR = "제왕을 치유합니다. 차단하거나 군중 제어로 묶으세요. 공주 퀘스트 중인 얼라이언스는 그녀를 죽이면 안 됩니다.", zhCN = "她会治疗大帝，打断或控制她。做公主任务的联盟玩家不能杀她。", zhTW = "她會治療大帝，打斷或控制她。做公主任務的聯盟玩家不能殺她。",
  },
  [2790] = { -- Emperor Dagran Thaurissan (Blackrock Depths)
    enUS = "Clear the guards around the throne first. He stuns with his hand of fire and hits hard; deal with Moira's healing.",
    esES = "Limpia antes a los guardias del trono. Aturde con su mano de fuego y pega fuerte; ocúpate de las curas de Moira.",
    deDE = "Räumt zuerst die Wachen um den Thron weg. Er betäubt mit seiner Feuerhand und schlägt hart zu; kümmert euch um Moiras Heilung.", frFR = "Éliminez d'abord les gardes autour du trône. Il étourdit avec sa main de feu et frappe fort ; gérez les soins de Moira.", itIT = "Elimina prima le guardie attorno al trono. Stordisce con la sua mano di fuoco e colpisce forte; gestisci le cure di Moira.", ptBR = "Limpe primeiro os guardas em volta do trono. Ele atordoa com a mão de fogo e bate forte; cuide das curas de Moira.", ruRU = "Сначала перебейте стражу у трона. Он оглушает огненной рукой и сильно бьёт; не давайте Мойре лечить его.", koKR = "먼저 왕좌 주변 경비병을 처리하세요. 화염의 손으로 기절시키고 강하게 때립니다. 모이라의 치유를 막으세요.", zhCN = "先清理王座周围的卫兵。他会用火焰之手击晕并造成重击，处理好茉艾拉的治疗。", zhTW = "先清理王座周圍的衛兵。他會用火焰之手擊暈並造成重擊，處理好茉艾拉的治療。",
  },
  -- Onyxia's Lair
  [1084] = { -- Onyxia (Onyxia's Lair)
    enUS = "Never stand in front of her or behind her tail. While airborne, dodge her deep breath and kill the whelps; when she lands she fears the raid.",
    esES = "Nunca te pongas delante ni detrás de su cola. Mientras vuela, esquiva su aliento profundo y mata a las crías; al aterrizar asusta a la banda.",
    deDE = "Steht nie vor ihr oder hinter ihrem Schwanz. In der Luftphase weicht ihrem tiefen Atem aus und tötet die Welpen; nach der Landung versetzt sie den Schlachtzug in Furcht.", frFR = "Ne restez jamais devant elle ni derrière sa queue. En vol, évitez son souffle profond et tuez les dragonnets ; à l'atterrissage, elle effraie le raid.", itIT = "Non stare mai davanti a lei né dietro la coda. In volo schiva il suo soffio profondo e uccidi i draghetti; quando atterra spaventa l'incursione.", ptBR = "Nunca fique na frente dela nem atrás da cauda. No ar, desvie do sopro profundo e mate os filhotes; quando pousa, ela amedronta a raide.", ruRU = "Никогда не стойте перед ней и за хвостом. В воздухе уклоняйтесь от глубокого дыхания и убивайте дракончиков; приземлившись, она пугает рейд.", koKR = "정면이나 꼬리 뒤에 절대 서지 마세요. 공중 단계에서는 깊은 숨결을 피하고 새끼 용을 처치하며, 착지하면 공격대에 공포를 겁니다.", zhCN = "绝不要站在她正面或尾巴后面。空中阶段躲开深呼吸并击杀雏龙，落地后她会恐惧团队。", zhTW = "絕不要站在她正面或尾巴後面。空中階段躲開深呼吸並擊殺雛龍，落地後她會恐懼團隊。",
  },
  -- Scholomance
  [2805] = { -- Kirtonos (Scholomance)
    enUS = "Summoned by placing the Blood of Innocents in the brazier on the porch. He switches between bat and human form; kill him fast.",
    esES = "Se invoca poniendo la Sangre de inocentes en el brasero del porche. Alterna entre forma de murciélago y humana; acaba rápido con él.",
    deDE = "Wird beschworen, indem ihr das Blut Unschuldiger in das Kohlenbecken auf der Veranda legt. Er wechselt zwischen Fledermaus- und Menschengestalt; tötet ihn schnell.", frFR = "Invoqué en plaçant le Sang des innocents dans le brasero du porche. Il alterne forme de chauve-souris et forme humaine ; tuez-le vite.", itIT = "Si evoca mettendo il Sangue degli Innocenti nel braciere del portico. Alterna forma di pipistrello e umana; abbattilo in fretta.", ptBR = "Invocado colocando o Sangue dos Inocentes no braseiro da varanda. Alterna entre forma de morcego e humana; mate-o rápido.", ruRU = "Призывается, если положить Кровь невинных в жаровню на крыльце. Меняет облик летучей мыши и человека; убивайте быстро.", koKR = "현관의 화로에 무고한 자의 피를 넣으면 소환됩니다. 박쥐와 인간 형상을 오가니 빠르게 처치하세요.", zhCN = "在门廊的火盆中放入无辜者之血来召唤他。他会在蝙蝠和人形之间切换，尽快击杀。", zhTW = "在門廊的火盆中放入無辜者之血來召喚他。他會在蝙蝠和人形之間切換，盡快擊殺。",
  },
  [2804] = { -- Jandice Barov (Scholomance)
    enUS = "Splits into many illusions: AoE them down or keep track of the real Jandice and keep hitting her. Remove her curse.",
    esES = "Se divide en muchas ilusiones: elimínalas con daño en área o sigue a la Jandice real y no dejes de golpearla. Quita su maldición.",
    deDE = "Teilt sich in viele Illusionen: vernichtet sie mit Flächenschaden oder behaltet die echte Jandice im Blick. Entfernt ihren Fluch.", frFR = "Se divise en de nombreuses illusions : détruisez-les en zone ou suivez la vraie Jandice. Retirez sa malédiction.", itIT = "Si divide in molte illusioni: abbattile con danni ad area o segui la vera Jandice e continua a colpirla. Rimuovi la sua maledizione.", ptBR = "Divide-se em várias ilusões: elimine com dano em área ou acompanhe a Jandice real e continue batendo. Remova a maldição.", ruRU = "Разделяется на множество иллюзий: бейте по площади или следите за настоящей Джандис. Снимайте её проклятие.", koKR = "여러 환영으로 분열합니다. 광역 공격으로 없애거나 진짜 잔다이스를 놓치지 말고 계속 공격하세요. 저주를 해제하세요.", zhCN = "会分裂成许多幻象，用范围伤害清掉，或盯住真正的詹迪斯持续攻击。驱散她的诅咒。", zhTW = "會分裂成許多幻象，用範圍傷害清掉，或盯住真正的詹迪斯持續攻擊。驅散她的詛咒。",
  },
  [2811] = { -- Rattlegore (Scholomance)
    enUS = "Bone golem that stomps and knocks players away: clear the skeletons in his room before pulling him.",
    esES = "Gólem de hueso que pisotea y aparta a los jugadores: limpia los esqueletos de su sala antes de atraerlo.",
    deDE = "Knochengolem, der stampft und Spieler wegschleudert: räumt die Skelette in seinem Raum weg, bevor ihr ihn angreift.", frFR = "Golem d'os qui piétine et projette les joueurs : éliminez les squelettes de sa salle avant de l'attirer.", itIT = "Golem d'ossa che pesta e scaglia via i giocatori: elimina gli scheletri della sua stanza prima di attirarlo.", ptBR = "Golem de ossos que pisoteia e arremessa jogadores: limpe os esqueletos da sala antes de puxá-lo.", ruRU = "Костяной голем, который топает и отбрасывает игроков: перебейте скелетов в его зале перед боем.", koKR = "발 구르기와 밀쳐 내기를 하는 뼈 골렘입니다. 끌기 전에 방 안의 해골을 정리하세요.", zhCN = "会践踏并击飞玩家的骨头傀儡，拉他之前先清掉房间里的骷髅。", zhTW = "會踐踏並擊飛玩家的骨頭傀儡，拉他之前先清掉房間裡的骷髏。",
  },
  [2809] = { -- Marduk Blackpool (Scholomance)
    enUS = "Death knight who cleaves and casts shadow spells: tank him facing away and keep healers out of the cleave.",
    esES = "Caballero de la muerte que golpea en arco y lanza sombras: tanquéalo mirando lejos y que los sanadores no se pongan delante.",
    deDE = "Todesritter, der spaltet und Schattenzauber wirkt: tankt ihn abgewandt, Heiler stehen nicht vor ihm.", frFR = "Chevalier de la mort qui frappe en arc et lance des sorts d'ombre : tankez-le tourné, soigneurs hors de son arc.", itIT = "Cavaliere della morte che colpisce ad arco e lancia incantesimi d'ombra: tankalo girato, guaritori fuori dall'arco.", ptBR = "Cavaleiro da morte que golpeia em arco e lança magias sombrias: tanque-o virado e curadores fora do arco.", ruRU = "Рыцарь смерти, бьющий по дуге и колдующий тьму: разверните его от группы, лекари вне зоны удара.", koKR = "범위 공격과 암흑 주문을 쓰는 죽음의 기사입니다. 반대쪽을 보게 하고 치유사는 범위 밖에 있으세요.", zhCN = "会顺劈和施放暗影法术的死亡骑士，让他背对队伍，治疗避开顺劈范围。", zhTW = "會順劈和施放暗影法術的死亡騎士，讓他背對隊伍，治療避開順劈範圍。",
  },
  [2813] = { -- Vectus (Scholomance)
    enUS = "Fire caster with a blast wave: melee should back off when he casts it, and clear the students nearby first.",
    esES = "Lanzador de fuego con ola explosiva: los de cuerpo a cuerpo deben apartarse cuando la lanza; limpia antes a los alumnos cercanos.",
    deDE = "Feuerzauberer mit Druckwelle: Nahkämpfer weichen zurück, wenn er sie wirkt; räumt zuerst die Schüler in der Nähe weg.", frFR = "Lanceur de feu avec vague explosive : les joueurs de mêlée reculent quand il la lance ; éliminez d'abord les étudiants proches.", itIT = "Incantatore di fuoco con ondata esplosiva: chi è in mischia arretri quando la lancia; elimina prima gli studenti vicini.", ptBR = "Conjurador de fogo com onda explosiva: quem luta corpo a corpo recua quando ele a lança; limpe antes os alunos por perto.", ruRU = "Маг огня с взрывной волной: бойцы ближнего боя отходят, когда он её колдует; сначала перебейте учеников рядом.", koKR = "화염 폭풍을 쓰는 화염 시전자입니다. 시전하면 근접은 물러나고, 주변 학생들을 먼저 처리하세요.", zhCN = "会施放冲击波的火焰施法者，他施法时近战后退，先清理附近的学生。", zhTW = "會施放衝擊波的火焰施法者，他施法時近戰後退，先清理附近的學生。",
  },
  [3055] = { -- Kormok (Scholomance)
    enUS = "Only appears when summoned with the brazier from the tier 0.5 armor quest line. He raises bone minions to help him.",
    esES = "Solo aparece si se le invoca con el brasero de la cadena de misiones del conjunto de nivel 0.5. Levanta esbirros de hueso para ayudarle.",
    deDE = "Erscheint nur, wenn er mit dem Kohlenbecken der Questreihe zum Set der Stufe 0.5 beschworen wird. Er erweckt Knochendiener als Hilfe.", frFR = "N'apparaît que s'il est invoqué avec le brasero de la suite de quêtes de l'ensemble de palier 0.5. Il relève des serviteurs d'os.", itIT = "Compare solo se evocato col braciere della catena di missioni del set di livello 0.5. Rianima servitori d'ossa che lo aiutano.", ptBR = "Só aparece se for invocado com o braseiro da série de missões do conjunto nível 0.5. Ele levanta lacaios de ossos para ajudar.", ruRU = "Появляется, только если призвать его жаровней из цепочки заданий на комплект 0.5. Поднимает костяных прислужников.", koKR = "0.5 단계 방어구 연계 퀘스트의 화로로 소환해야만 나타납니다. 뼈 하수인을 일으켜 돕게 합니다.", zhCN = "只有用0.5套装任务线的火盆召唤才会出现。他会唤起骨头仆从助战。", zhTW = "只有用0.5套裝任務線的火盆召喚才會出現。他會喚起骨頭僕從助戰。",
  },
  [2810] = { -- Ras Frostwhisperer (Scholomance)
    enUS = "Frost lich: interrupt his frostbolts and stay spread so his frost nova catches fewer players.",
    esES = "Exánime de escarcha: interrumpe sus descargas de escarcha y separaos para que su nova de escarcha pille a menos jugadores.",
    deDE = "Frostlich: unterbrecht seine Frostblitze und verteilt euch, damit seine Frostnova weniger Spieler trifft.", frFR = "Liche de givre : interrompez ses éclairs de givre et dispersez-vous pour que sa nova de givre touche moins de joueurs.", itIT = "Lich del gelo: interrompi i suoi dardi di gelo e sparpagliatevi così la sua nova di gelo colpisce meno giocatori.", ptBR = "Lich de gelo: interrompa as setas de gelo e espalhem-se para a nova congelante pegar menos jogadores.", ruRU = "Лич льда: прерывайте его ледяные стрелы и рассредоточьтесь, чтобы кольцо льда задевало меньше игроков.", koKR = "냉기 리치입니다. 얼음 화살을 차단하고 흩어져 얼음 회오리에 걸리는 인원을 줄이세요.", zhCN = "冰霜巫妖，打断他的寒冰箭，分散站位减少被冰霜新星冻住的人数。", zhTW = "冰霜巫妖，打斷他的寒冰箭，分散站位減少被冰霜新星凍住的人數。",
  },
  [2803] = { -- Instructor Malicia (Scholomance)
    enUS = "Interrupt her heals and dispel her renew. She is one of the six bosses that must die before Gandling appears.",
    esES = "Interrumpe sus curas y disipa su renovar. Es uno de los seis jefes que deben morir antes de que aparezca Gandling.",
    deDE = "Unterbrecht ihre Heilungen und bannt ihre Erneuerung. Sie ist einer der sechs Bosse, die sterben müssen, bevor Gandling erscheint.", frFR = "Interrompez ses soins et dissipez sa rénovation. Elle fait partie des six boss à tuer avant l'arrivée de Gandling.", itIT = "Interrompi le sue cure e dissipa il suo rinnovamento. È uno dei sei boss da uccidere prima che compaia Gandling.", ptBR = "Interrompa as curas e dissipe a renovação. Ela é um dos seis chefes que precisam morrer antes de Gandling aparecer.", ruRU = "Прерывайте её лечение и рассеивайте обновление. Она — один из шести боссов, которых нужно убить до появления Гандлинга.", koKR = "치유를 차단하고 소생을 해제하세요. 간들링이 나타나려면 죽여야 하는 여섯 우두머리 중 하나입니다.", zhCN = "打断她的治疗并驱散恢复。她是加丁出现前必须击杀的六名首领之一。", zhTW = "打斷她的治療並驅散恢復。她是加丁出現前必須擊殺的六名首領之一。",
  },
  [2802] = { -- Doctor Theolen Krastinov (Scholomance)
    enUS = "Goes into a frenzy: hunters can remove it with Tranquilizing Shot. One of the six bosses needed for Gandling.",
    esES = "Entra en frenesí: los cazadores pueden quitárselo con Disparo tranquilizante. Uno de los seis jefes necesarios para Gandling.",
    deDE = "Wird rasend: Jäger können das mit Beruhigender Schuss entfernen. Einer der sechs Bosse, die für Gandling nötig sind.", frFR = "Entre en frénésie : les chasseurs peuvent la retirer avec Tir tranquillisant. L'un des six boss nécessaires pour Gandling.", itIT = "Va in frenesia: i cacciatori possono toglierla col Tiro Tranquillante. Uno dei sei boss necessari per Gandling.", ptBR = "Entra em frenesi: caçadores podem remover com Tiro Tranquilizante. Um dos seis chefes necessários para Gandling.", ruRU = "Впадает в бешенство: охотники снимают его Усмиряющим выстрелом. Один из шести боссов, нужных для Гандлинга.", koKR = "광란에 빠지니 사냥꾼은 평정의 사격으로 해제하세요. 간들링을 부르는 데 필요한 여섯 우두머리 중 하나입니다.", zhCN = "会进入狂乱，猎人可用宁神射击解除。他是召出加丁所需的六名首领之一。", zhTW = "會進入狂亂，獵人可用寧神射擊解除。他是召出加丁所需的六名首領之一。",
  },
  [2808] = { -- Lorekeeper Polkelt (Scholomance)
    enUS = "Spreads disease and acid on the group: cure diseases often. One of the six bosses needed for Gandling.",
    esES = "Contagia enfermedades y ácido al grupo: cura las enfermedades a menudo. Uno de los seis jefes necesarios para Gandling.",
    deDE = "Verbreitet Krankheit und Säure in der Gruppe: entfernt Krankheiten häufig. Einer der sechs Bosse, die für Gandling nötig sind.", frFR = "Répand maladie et acide sur le groupe : guérissez souvent les maladies. L'un des six boss nécessaires pour Gandling.", itIT = "Diffonde malattie e acido sul gruppo: cura spesso le malattie. Uno dei sei boss necessari per Gandling.", ptBR = "Espalha doença e ácido no grupo: cure doenças com frequência. Um dos seis chefes necessários para Gandling.", ruRU = "Распространяет болезни и кислоту на группу: часто снимайте болезни. Один из шести боссов, нужных для Гандлинга.", koKR = "파티에 질병과 산을 퍼뜨리니 질병을 자주 해제하세요. 간들링에 필요한 여섯 우두머리 중 하나입니다.", zhCN = "会对队伍散播疾病和酸液，经常驱除疾病。他是召出加丁所需的六名首领之一。", zhTW = "會對隊伍散播疾病和酸液，經常驅除疾病。他是召出加丁所需的六名首領之一。",
  },
  [2812] = { -- The Ravenian (Scholomance)
    enUS = "Hits everything in front of him: only the tank should face him. One of the six bosses needed for Gandling.",
    esES = "Golpea todo lo que tiene delante: solo el tanque debe estar de cara. Uno de los seis jefes necesarios para Gandling.",
    deDE = "Trifft alles vor sich: nur der Tank sollte vor ihm stehen. Einer der sechs Bosse, die für Gandling nötig sind.", frFR = "Frappe tout ce qui est devant lui : seul le tank doit lui faire face. L'un des six boss nécessaires pour Gandling.", itIT = "Colpisce tutto ciò che ha davanti: solo il tank deve stargli di fronte. Uno dei sei boss necessari per Gandling.", ptBR = "Atinge tudo à frente: só o tanque deve ficar de frente. Um dos seis chefes necessários para Gandling.", ruRU = "Бьёт всех перед собой: лицом к нему должен стоять только танк. Один из шести боссов, нужных для Гандлинга.", koKR = "정면의 모든 대상을 공격하니 방어 전담만 정면에 서세요. 간들링에 필요한 여섯 우두머리 중 하나입니다.", zhCN = "会攻击正面所有目标，只让坦克面对他。他是召出加丁所需的六名首领之一。", zhTW = "會攻擊正面所有目標，只讓坦克面對他。他是召出加丁所需的六名首領之一。",
  },
  [2807] = { -- Lord Alexei Barov (Scholomance)
    enUS = "Undead noble with a damaging aura and shadow spells: dispel what you can. One of the six bosses needed for Gandling.",
    esES = "Noble no muerto con un aura dañina y hechizos de sombras: disipa lo que puedas. Uno de los seis jefes necesarios para Gandling.",
    deDE = "Untoter Adliger mit schädlicher Aura und Schattenzaubern: bannt, was ihr könnt. Einer der sechs Bosse, die für Gandling nötig sind.", frFR = "Noble mort-vivant avec une aura nocive et des sorts d'ombre : dissipez ce que vous pouvez. L'un des six boss nécessaires pour Gandling.", itIT = "Nobile non morto con un'aura dannosa e incantesimi d'ombra: dissipa ciò che puoi. Uno dei sei boss necessari per Gandling.", ptBR = "Nobre morto-vivo com aura danosa e magias sombrias: dissipe o que puder. Um dos seis chefes necessários para Gandling.", ruRU = "Нежить-аристократ с вредоносной аурой и тёмной магией: рассеивайте что можете. Один из шести боссов, нужных для Гандлинга.", koKR = "피해를 주는 오라와 암흑 주문을 쓰는 언데드 귀족입니다. 가능한 것은 해제하세요. 간들링에 필요한 여섯 우두머리 중 하나입니다.", zhCN = "带有伤害光环并施放暗影法术的亡灵贵族，能驱散就驱散。他是召出加丁所需的六名首领之一。", zhTW = "帶有傷害光環並施放暗影法術的亡靈貴族，能驅散就驅散。他是召出加丁所需的六名首領之一。",
  },
  [2806] = { -- Lady Illucia Barov (Scholomance)
    enUS = "Fears, silences and can take control of a player: dispel and decurse quickly. One of the six bosses needed for Gandling.",
    esES = "Asusta, silencia y puede controlar a un jugador: disipa y quita maldiciones rápido. Uno de los seis jefes necesarios para Gandling.",
    deDE = "Löst Furcht aus, bringt zum Schweigen und kann einen Spieler übernehmen: schnell bannen und Flüche entfernen. Einer der sechs Bosse für Gandling.", frFR = "Effraie, réduit au silence et peut contrôler un joueur : dissipez et retirez les malédictions vite. L'un des six boss nécessaires pour Gandling.", itIT = "Spaventa, silenzia e può controllare un giocatore: dissipa e rimuovi le maledizioni in fretta. Uno dei sei boss necessari per Gandling.", ptBR = "Amedronta, silencia e pode controlar um jogador: dissipe e remova maldições rápido. Um dos seis chefes necessários para Gandling.", ruRU = "Пугает, накладывает немоту и может подчинить игрока: быстро рассеивайте и снимайте проклятия. Один из шести боссов для Гандлинга.", koKR = "공포, 침묵을 걸고 플레이어를 지배할 수 있습니다. 빠르게 해제하세요. 간들링에 필요한 여섯 우두머리 중 하나입니다.", zhCN = "会恐惧、沉默并可能精神控制玩家，迅速驱散魔法和诅咒。她是召出加丁所需的六名首领之一。", zhTW = "會恐懼、沉默並可能精神控制玩家，迅速驅散魔法和詛咒。她是召出加丁所需的六名首領之一。",
  },
  [2801] = { -- Darkmaster Gandling (Scholomance)
    enUS = "Appears once the six bosses in the lower rooms are dead. He teleports players into side rooms full of undead: fight your way back fast.",
    esES = "Aparece cuando mueren los seis jefes de las salas inferiores. Teletransporta a jugadores a salas llenas de no muertos: vuelve cuanto antes.",
    deDE = "Erscheint, sobald die sechs Bosse der unteren Räume tot sind. Er teleportiert Spieler in Nebenräume voller Untoter: kämpft euch schnell zurück.", frFR = "Apparaît quand les six boss des salles inférieures sont morts. Il téléporte des joueurs dans des salles pleines de morts-vivants : revenez vite.", itIT = "Compare quando i sei boss delle stanze inferiori sono morti. Teletrasporta i giocatori in stanze piene di non morti: torna indietro in fretta.", ptBR = "Aparece quando os seis chefes das salas inferiores morrem. Teleporta jogadores para salas cheias de mortos-vivos: volte rápido.", ruRU = "Появляется, когда мертвы шесть боссов нижних залов. Телепортирует игроков в комнаты, полные нежити: пробивайтесь обратно быстрее.", koKR = "아래층 방의 우두머리 여섯이 죽으면 나타납니다. 플레이어를 언데드가 가득한 방으로 순간이동시키니 빨리 돌아오세요.", zhCN = "下层房间的六名首领都死后出现。他会把玩家传送到满是亡灵的侧室，尽快杀回来。", zhTW = "下層房間的六名首領都死後出現。他會把玩家傳送到滿是亡靈的側室，盡快殺回來。",
  },
  -- Zul'Gurub
  [785] = { -- High Priestess Jeklik (Zul'Gurub)
    enUS = "In the second phase interrupt her big heal, and step out of the fire the bats drop on the ground.",
    esES = "En la segunda fase interrumpe su gran curación y sal del fuego que dejan caer los murciélagos.",
    deDE = "Unterbrecht in der zweiten Phase ihre große Heilung und geht aus dem Feuer, das die Fledermäuse fallen lassen.", frFR = "En deuxième phase, interrompez son gros soin et sortez du feu que lâchent les chauves-souris.", itIT = "Nella seconda fase interrompi la sua grande cura ed esci dal fuoco lasciato cadere dai pipistrelli.", ptBR = "Na segunda fase interrompa a grande cura e saia do fogo que os morcegos derrubam.", ruRU = "Во второй фазе прерывайте её большое исцеление и выходите из огня, который сбрасывают летучие мыши.", koKR = "2단계에서 큰 치유를 차단하고, 박쥐가 떨어뜨리는 불길에서 벗어나세요.", zhCN = "第二阶段打断她的强效治疗，离开蝙蝠投下的火焰。", zhTW = "第二階段打斷她的強效治療，離開蝙蝠投下的火焰。",
  },
  [784] = { -- High Priest Venoxis (Zul'Gurub)
    enUS = "Kill his snake adds and interrupt his heals; in serpent form he leaves poison clouds, so keep moving out of them.",
    esES = "Mata a sus serpientes e interrumpe sus curas; en forma de serpiente deja nubes de veneno, así que sal de ellas.",
    deDE = "Tötet seine Schlangen und unterbrecht seine Heilungen; in Schlangengestalt hinterlässt er Giftwolken, verlasst sie.", frFR = "Tuez ses serpents et interrompez ses soins ; en forme de serpent il laisse des nuages de poison, sortez-en.", itIT = "Uccidi i suoi serpenti e interrompi le sue cure; in forma di serpente lascia nubi di veleno, esci da esse.", ptBR = "Mate as serpentes e interrompa as curas; em forma de serpente ele deixa nuvens de veneno, saia delas.", ruRU = "Убивайте его змей и прерывайте лечение; в облике змея он оставляет ядовитые облака — выходите из них.", koKR = "뱀들을 처치하고 치유를 차단하세요. 뱀 형상에서는 독구름을 남기니 계속 피하세요.", zhCN = "击杀他的蛇并打断治疗；变成蛇形态后会留下毒云，及时离开。", zhTW = "擊殺他的蛇並打斷治療；變成蛇形態後會留下毒雲，及時離開。",
  },
  [786] = { -- High Priestess Mar'li (Zul'Gurub)
    enUS = "Kill the spiderlings from her eggs quickly before they grow, and cure her poison volleys.",
    esES = "Mata rápido a las arañitas de sus huevos antes de que crezcan y cura el veneno de sus andanadas.",
    deDE = "Tötet die Spinnlinge aus ihren Eiern schnell, bevor sie wachsen, und entfernt das Gift ihrer Salven.", frFR = "Tuez vite les araignées sorties de ses œufs avant qu'elles grandissent et soignez le poison de ses salves.", itIT = "Uccidi in fretta i ragnetti delle sue uova prima che crescano e cura il veleno delle sue raffiche.", ptBR = "Mate rápido os filhotes de aranha dos ovos antes que cresçam e cure o veneno das rajadas.", ruRU = "Быстро убивайте паучат из её яиц, пока они не выросли, и снимайте яд её залпов.", koKR = "알에서 나온 새끼 거미가 자라기 전에 빨리 처치하고 독 일제 사격을 해제하세요.", zhCN = "趁蛛卵孵出的小蜘蛛长大前迅速击杀，并驱散她的毒箭齐射。", zhTW = "趁蛛卵孵出的小蜘蛛長大前迅速擊殺，並驅散她的毒箭齊射。",
  },
  [787] = { -- Bloodlord Mandokir (Zul'Gurub)
    enUS = "When he watches you, stop moving and acting until his gaze ends. Fallen players can be revived by the spirits nearby.",
    esES = "Cuando te mira fijamente, no te muevas ni hagas nada hasta que termine. Los espíritus cercanos pueden revivir a los caídos.",
    deDE = "Wenn er euch fixiert, bewegt euch nicht und handelt nicht, bis sein Blick endet. Die Geister in der Nähe können Gefallene wiederbeleben.", frFR = "Quand il vous fixe, ne bougez plus et n'agissez plus jusqu'à la fin de son regard. Les esprits proches peuvent relever les morts.", itIT = "Quando ti fissa, non muoverti e non agire finché lo sguardo non finisce. Gli spiriti vicini possono rianimare i caduti.", ptBR = "Quando ele te encara, não se mexa nem aja até o olhar acabar. Os espíritos próximos podem reviver os caídos.", ruRU = "Когда он смотрит на вас, не двигайтесь и ничего не делайте, пока взгляд не кончится. Духи рядом могут воскресить павших.", koKR = "그가 노려보면 시선이 끝날 때까지 움직이거나 행동하지 마세요. 근처 영혼이 쓰러진 플레이어를 되살릴 수 있습니다.", zhCN = "被他注视时，在注视结束前不要移动或做任何动作。附近的灵魂可以复活倒下的玩家。", zhTW = "被他注視時，在注視結束前不要移動或做任何動作。附近的靈魂可以復活倒下的玩家。",
  },
  [788] = { -- Edge of Madness (Zul'Gurub)
    enUS = "Use Gurubashi Mojo Madness at the brazier to summon the boss: one of four that rotates every few days.",
    esES = "Usa la Locura de mojo Gurubashi en el brasero para invocar al jefe: uno de cuatro que rota cada pocos días.",
    deDE = "Benutzt Gurubashi-Mojo-Wahnsinn am Kohlenbecken, um den Boss zu beschwören: einer von vier, der alle paar Tage wechselt.", frFR = "Utilisez la Folie mojo gurubashi au brasero pour invoquer le boss : l'un de quatre qui change tous les quelques jours.", itIT = "Usa la Follia Mojo Gurubashi al braciere per evocare il boss: uno di quattro che cambia ogni pochi giorni.", ptBR = "Use a Loucura Mojo Gurubashi no braseiro para invocar o chefe: um de quatro que muda a cada poucos dias.", ruRU = "Используйте Безумие моджо Гурубаши у жаровни, чтобы призвать босса: одного из четырёх, меняющихся раз в несколько дней.", koKR = "화로에서 구루바시 광란의 마력을 사용해 우두머리를 소환합니다. 며칠마다 바뀌는 넷 중 하나입니다.", zhCN = "在火盆处使用古拉巴什狂乱魔精召唤首领，四个首领每隔几天轮换一个。", zhTW = "在火盆處使用古拉巴什狂亂魔精召喚首領，四個首領每隔幾天輪換一個。",
  },
  [789] = { -- High Priest Thekal (Zul'Gurub)
    enUS = "Kill Thekal, Zath and Lor'Khan close together or they revive each other. Then Thekal returns in tiger form.",
    esES = "Mata a Thekal, Zath y Lor'Khan casi a la vez o se resucitan entre ellos. Después Thekal vuelve en forma de tigre.",
    deDE = "Tötet Thekal, Zath und Lor'Khan kurz nacheinander, sonst beleben sie sich gegenseitig. Danach kehrt Thekal in Tigergestalt zurück.", frFR = "Tuez Thekal, Zath et Lor'Khan presque en même temps, sinon ils se relèvent. Ensuite Thekal revient en forme de tigre.", itIT = "Uccidi Thekal, Zath e Lor'Khan quasi insieme o si rianimano a vicenda. Poi Thekal torna in forma di tigre.", ptBR = "Mate Thekal, Zath e Lor'Khan quase juntos ou eles se ressuscitam. Depois Thekal volta em forma de tigre.", ruRU = "Убейте Текала, Зата и Лор'Хана почти одновременно, иначе они воскресят друг друга. Затем Текал вернётся в облике тигра.", koKR = "데칼, 자스, 로르칸을 거의 동시에 처치해야 서로 되살리지 않습니다. 그 후 데칼이 호랑이 형상으로 돌아옵니다.", zhCN = "要几乎同时击杀塞卡尔、扎斯和洛卡恩，否则他们会互相复活。之后塞卡尔会以猛虎形态归来。", zhTW = "要幾乎同時擊殺塞卡爾、扎斯和洛卡恩，否則他們會互相復活。之後塞卡爾會以猛虎形態歸來。",
  },
  [790] = { -- Gahz'ranka (Zul'Gurub)
    enUS = "Optional: fish him up from the pool with a Mudskunk Lure. His geyser throws players into the air.",
    esES = "Opcional: se pesca en el estanque con un Cebo de mofeta de barro. Su géiser lanza a los jugadores por los aires.",
    deDE = "Optional: angelt ihn mit einem Schlammstinkerköder aus dem Teich. Sein Geysir schleudert Spieler in die Luft.", frFR = "Facultatif : pêchez-le dans le bassin avec un Leurre de moufette des boues. Son geyser projette les joueurs en l'air.", itIT = "Facoltativo: si pesca nella pozza con un'Esca di Moffetta del Fango. Il suo geyser scaglia i giocatori in aria.", ptBR = "Opcional: pesque-o no lago com uma Isca de Gambá-da-lama. O gêiser dele arremessa jogadores para o alto.", ruRU = "Необязательный: выловите его из пруда на приманку грязевого скунса. Его гейзер подбрасывает игроков в воздух.", koKR = "선택 사항으로, 진흙스컹크 미끼로 웅덩이에서 낚아 올립니다. 간헐천이 플레이어를 공중으로 띄웁니다.", zhCN = "可选首领：用泥鳞鱼诱饵在水池中钓出他。他的间歇泉会把玩家冲到空中。", zhTW = "可選首領：用泥鱗魚誘餌在水池中釣出他。他的間歇泉會把玩家衝到空中。",
  },
  [791] = { -- High Priestess Arlokk (Zul'Gurub)
    enUS = "Her mark makes the panthers go for that player: keep them on tanks. She vanishes and reappears, so be ready to pick her up.",
    esES = "Su marca hace que las panteras vayan a por ese jugador: que las tanqueen otros. Desaparece y reaparece, así que estad atentos.",
    deDE = "Ihr Mal lockt die Panther zu diesem Spieler: haltet sie auf Tanks. Sie verschwindet und taucht wieder auf, seid bereit.", frFR = "Sa marque envoie les panthères sur ce joueur : gardez-les sur des tanks. Elle disparaît puis réapparaît, soyez prêts à la reprendre.", itIT = "Il suo marchio manda le pantere su quel giocatore: tenetele sui tank. Sparisce e riappare, siate pronti a riprenderla.", ptBR = "A marca dela faz as panteras irem atrás daquele jogador: mantenha-as nos tanques. Ela some e reaparece, esteja pronto.", ruRU = "Её метка натравливает пантер на игрока: держите их на танках. Она исчезает и появляется снова — будьте готовы её подхватить.", koKR = "표식이 붙은 플레이어에게 표범이 달려듭니다. 방어 전담이 잡게 하세요. 사라졌다 다시 나타나니 대비하세요.", zhCN = "她的印记会让豹子扑向该玩家，让坦克接住它们。她会消失后再出现，准备好重新拉住她。", zhTW = "她的印記會讓豹子撲向該玩家，讓坦克接住它們。她會消失後再出現，準備好重新拉住她。",
  },
  [792] = { -- Jin'do the Hexxer (Zul'Gurub)
    enUS = "Destroy his totems at once, above all the healing one and the mind-control one. Decurse to see and kill the shades.",
    esES = "Destruye sus tótems al instante, sobre todo el de sanación y el de control mental. Quita la maldición para ver y matar a las sombras.",
    deDE = "Zerstört seine Totems sofort, vor allem das Heiltotem und das Gedankenkontrolltotem. Entfernt den Fluch, um die Schemen zu sehen und zu töten.", frFR = "Détruisez ses totems aussitôt, surtout celui de soins et celui de contrôle mental. Retirez la malédiction pour voir et tuer les ombres.", itIT = "Distruggi subito i suoi totem, soprattutto quello di cura e quello di controllo mentale. Rimuovi la maledizione per vedere e uccidere le ombre.", ptBR = "Destrua os totens na hora, sobretudo o de cura e o de controle mental. Remova a maldição para ver e matar as sombras.", ruRU = "Сразу уничтожайте его тотемы, прежде всего лечащий и подчиняющий разум. Снимайте проклятие, чтобы видеть и убивать тени.", koKR = "토템을 즉시 부수세요. 특히 치유 토템과 정신 지배 토템이 우선입니다. 저주를 해제해야 망령이 보여 처치할 수 있습니다.", zhCN = "立刻摧毁他的图腾，尤其是治疗图腾和精神控制图腾。驱散诅咒才能看到并击杀阴影。", zhTW = "立刻摧毀他的圖騰，尤其是治療圖騰和精神控制圖騰。驅散詛咒才能看到並擊殺陰影。",
  },
  [793] = { -- Hakkar (Zul'Gurub)
    enUS = "Before each blood siphon, players need the poison from a Son of Hakkar's death cloud. Killing the high priests first weakens him.",
    esES = "Antes de cada sifón de sangre los jugadores necesitan el veneno de la nube que deja un Hijo de Hakkar al morir. Matar antes a los sumos sacerdotes lo debilita.",
    deDE = "Vor jedem Bluttrinken brauchen die Spieler das Gift aus der Todeswolke eines Sohns von Hakkar. Die Hohepriester vorher zu töten schwächt ihn.", frFR = "Avant chaque siphon de sang, les joueurs doivent avoir le poison du nuage d'un Fils d'Hakkar mort. Tuer d'abord les grands prêtres l'affaiblit.", itIT = "Prima di ogni prosciugamento di sangue i giocatori devono avere il veleno della nube di un Figlio di Hakkar morto. Uccidere prima i sommi sacerdoti lo indebolisce.", ptBR = "Antes de cada sifão de sangue, os jogadores precisam do veneno da nuvem de um Filho de Hakkar morto. Matar antes os sumos sacerdotes o enfraquece.", ruRU = "Перед каждым вытягиванием крови игрокам нужен яд из облака погибшего Сына Хаккара. Убийство верховных жрецов заранее ослабляет его.", koKR = "피의 착취 전에 학카르의 아들이 죽으며 남긴 독구름의 독을 받아야 합니다. 대사제들을 먼저 처치하면 약해집니다.", zhCN = "每次血液虹吸前，玩家需要沾上哈卡之子死亡毒云的毒。先击杀各位高阶祭司会削弱他。", zhTW = "每次血液虹吸前，玩家需要沾上哈卡之子死亡毒雲的毒。先擊殺各位高階祭司會削弱他。",
  },
  -- Stratholme
  [473] = { -- Hearthsinger Forresten (Stratholme)
    enUS = "Doesn't spawn on every run. Tank him away from the scourge packs around him and burn him down.",
    esES = "No aparece en todas las partidas. Tanquéalo lejos de los grupos de la Plaga que lo rodean y acaba con él.",
    deDE = "Erscheint nicht bei jedem Besuch. Tankt ihn abseits der Geißelgruppen um ihn herum und erledigt ihn.", frFR = "N'apparaît pas à chaque fois. Tankez-le loin des groupes du Fléau autour de lui et abattez-le.", itIT = "Non compare in ogni incursione. Tankalo lontano dai gruppi del Flagello attorno e abbattilo.", ptBR = "Não aparece em todas as vezes. Tanque-o longe dos grupos do Flagelo ao redor e derrube-o.", ruRU = "Появляется не в каждом забеге. Танкуйте его вдали от групп Плети вокруг и добивайте.", koKR = "매번 나타나지는 않습니다. 주변 스컬지 무리와 떨어진 곳에서 방어하며 처치하세요.", zhCN = "并非每次都会出现。把他拉离周围的天灾怪群再击杀。", zhTW = "並非每次都會出現。把他拉離周圍的天譴怪群再擊殺。",
  },
  [474] = { -- Timmy the Cruel (Stratholme)
    enUS = "Appears in the square once the scourge there is cleared. He hits hard in melee: keep healers back.",
    esES = "Aparece en la plaza cuando se limpia la Plaga que hay en ella. Pega fuerte cuerpo a cuerpo: sanadores, atrás.",
    deDE = "Erscheint auf dem Platz, sobald die Geißel dort beseitigt ist. Er schlägt im Nahkampf hart zu: Heiler bleiben zurück.", frFR = "Apparaît sur la place une fois le Fléau qui s'y trouve éliminé. Il frappe fort au contact : soigneurs en retrait.", itIT = "Compare nella piazza una volta eliminato il Flagello presente. Colpisce forte in mischia: guaritori indietro.", ptBR = "Aparece na praça quando o Flagelo dali é eliminado. Bate forte corpo a corpo: curadores atrás.", ruRU = "Появляется на площади, когда там перебита Плеть. Сильно бьёт в ближнем бою: лекари держатся позади.", koKR = "광장의 스컬지를 정리하면 나타납니다. 근접 공격이 강하니 치유사는 뒤에 있으세요.", zhCN = "清理完广场上的天灾后出现。近战伤害高，治疗站远一点。", zhTW = "清理完廣場上的天譴後出現。近戰傷害高，治療站遠一點。",
  },
  [476] = { -- Malor the Zealous (Stratholme)
    enUS = "Scarlet zealot of the Bastion: interrupt his heals and keep the damage on him.",
    esES = "Fanático Escarlata del Bastión: interrumpe sus curas y mantén el daño sobre él.",
    deDE = "Scharlachroter Eiferer der Bastion: unterbrecht seine Heilungen und haltet den Schaden auf ihm.", frFR = "Fanatique écarlate du Bastion : interrompez ses soins et gardez les dégâts sur lui.", itIT = "Zelota scarlatto del Bastione: interrompi le sue cure e mantieni il danno su di lui.", ptBR = "Zelote escarlate do Bastião: interrompa as curas e mantenha o dano nele.", ruRU = "Алый фанатик Бастиона: прерывайте его лечение и не снимайте с него урон.", koKR = "성채의 붉은십자군 광신자입니다. 치유를 차단하고 계속 공격하세요.", zhCN = "堡垒中的血色狂热者，打断他的治疗并持续输出。", zhTW = "堡壘中的血色狂熱者，打斷他的治療並持續輸出。",
  },
  [475] = { -- Cannon Master Willey (Stratholme)
    enUS = "Calls Scarlet riflemen into the fight: kill them quickly or ignore them and burn him.",
    esES = "Llama a fusileros Escarlata al combate: mátalos rápido o ignóralos y céntrate en él.",
    deDE = "Ruft scharlachrote Schützen in den Kampf: tötet sie schnell oder ignoriert sie und konzentriert euch auf ihn.", frFR = "Appelle des fusiliers écarlates : tuez-les vite ou ignorez-les et concentrez-vous sur lui.", itIT = "Chiama fucilieri scarlatti nello scontro: uccidili in fretta o ignorali e concentrati su di lui.", ptBR = "Chama fuzileiros escarlates para a luta: mate-os rápido ou ignore-os e foque nele.", ruRU = "Зовёт в бой алых стрелков: быстро убейте их или игнорируйте и бейте его.", koKR = "붉은십자군 소총병을 부릅니다. 빨리 처치하거나 무시하고 그를 집중 공격하세요.", zhCN = "会召唤血色火枪手加入战斗，迅速击杀他们，或无视并集中打他。", zhTW = "會召喚血色火槍手加入戰鬥，迅速擊殺他們，或無視並集中打他。",
  },
  [477] = { -- Archivist Galford (Stratholme)
    enUS = "Fire caster in the archive: his fire novas hit everyone nearby, so ranged players and healers stay back.",
    esES = "Lanzador de fuego del archivo: sus novas de fuego alcanzan a todos los cercanos; los de distancia y sanadores, atrás.",
    deDE = "Feuerzauberer im Archiv: seine Feuernovas treffen alle in der Nähe, Fernkämpfer und Heiler bleiben zurück.", frFR = "Lanceur de feu des archives : ses novas de feu touchent tous les proches, distance et soigneurs en retrait.", itIT = "Incantatore di fuoco dell'archivio: le sue nove di fuoco colpiscono tutti i vicini, chi è a distanza e i guaritori stiano indietro.", ptBR = "Conjurador de fogo do arquivo: as novas de fogo atingem todos por perto, quem ataca à distância e curadores ficam atrás.", ruRU = "Маг огня в архиве: его кольца огня бьют всех рядом, бойцы дальнего боя и лекари держатся позади.", koKR = "기록 보관소의 화염 시전자입니다. 불꽃 회오리가 주변 모두를 때리니 원거리와 치유사는 물러나 있으세요.", zhCN = "档案馆里的火焰施法者，火焰新星会伤害附近所有人，远程和治疗保持距离。", zhTW = "檔案館裡的火焰施法者，火焰新星會傷害附近所有人，遠程和治療保持距離。",
  },
  [478] = { -- Balnazzar (Stratholme)
    enUS = "Starts as Grand Crusader Dathrohan and turns into the dreadlord at low health. He mind-controls and fears, so bring dispels.",
    esES = "Empieza como el Gran Cruzado Dathrohan y se transforma en el señor del terror con poca salud. Controla mentes y asusta: lleva disipaciones.",
    deDE = "Beginnt als Großkreuzzügler Dathrohan und verwandelt sich bei niedriger Gesundheit in den Schreckenslord. Er übernimmt Gedanken und löst Furcht aus: bannen.", frFR = "Commence en Grand croisé Dathrohan et se change en seigneur de l'effroi à faible vie. Il contrôle les esprits et effraie : prévoyez des dissipations.", itIT = "Inizia come Gran Crociato Dathrohan e si trasforma nel signore del terrore con poca salute. Controlla le menti e spaventa: portate dissipazioni.", ptBR = "Começa como Grão-cruzado Dathrohan e vira o senhor do medo com pouca vida. Controla mentes e amedronta, então tragam dissipações.", ruRU = "Начинает как великий рыцарь Датрохан и при низком здоровье превращается в повелителя ужаса. Подчиняет разум и пугает — нужны рассеивания.", koKR = "대성전사 다스로한으로 시작해 생명력이 낮아지면 공포의 군주로 변합니다. 정신 지배와 공포를 쓰니 해제를 준비하세요.", zhCN = "一开始是大十字军战士达索汉，低血量时变为恐惧魔王。他会精神控制和恐惧，准备好驱散。", zhTW = "一開始是大十字軍戰士達索漢，低血量時變為恐懼魔王。他會精神控制和恐懼，準備好驅散。",
  },
  [472] = { -- The Unforgiven (Stratholme)
    enUS = "Comes out with phantoms when you approach his building. His frost spells freeze and slow, so stay spread.",
    esES = "Sale con fantasmas al acercarte a su edificio. Sus hechizos de escarcha congelan y ralentizan, así que separaos.",
    deDE = "Erscheint mit Phantomen, wenn ihr euch seinem Gebäude nähert. Seine Frostzauber frieren ein und verlangsamen: verteilt euch.", frFR = "Surgit avec des fantômes quand vous approchez de son bâtiment. Ses sorts de givre gèlent et ralentissent : dispersez-vous.", itIT = "Esce con dei fantasmi quando ti avvicini al suo edificio. I suoi incantesimi di gelo congelano e rallentano: sparpagliatevi.", ptBR = "Surge com fantasmas quando vocês se aproximam do prédio. As magias de gelo congelam e lentificam, então espalhem-se.", ruRU = "Появляется вместе с фантомами, когда вы подходите к его зданию. Его ледяные чары замораживают и замедляют — расходитесь.", koKR = "그의 건물에 다가가면 유령들과 함께 나타납니다. 냉기 주문이 얼리고 느리게 하니 흩어지세요.", zhCN = "靠近他的建筑时会带着幽灵出现。冰霜法术会冻结和减速，散开站位。", zhTW = "靠近他的建築時會帶著幽靈出現。冰霜法術會凍結和減速，散開站位。",
  },
  [479] = { -- Baroness Anastari (Stratholme)
    enUS = "Silences casters and can take control of a player: be ready to crowd-control the possessed player until it ends.",
    esES = "Silencia a los lanzadores y puede controlar a un jugador: prepárate para inmovilizar al poseído hasta que termine.",
    deDE = "Bringt Zauberer zum Schweigen und kann einen Spieler übernehmen: kontrolliert den besessenen Spieler, bis es endet.", frFR = "Réduit les lanceurs au silence et peut posséder un joueur : contrôlez le joueur possédé jusqu'à la fin.", itIT = "Silenzia gli incantatori e può possedere un giocatore: tienilo sotto controllo finché non finisce.", ptBR = "Silencia conjuradores e pode possuir um jogador: controle o jogador possuído até acabar.", ruRU = "Накладывает немоту на заклинателей и может вселиться в игрока: обездвижьте одержимого, пока эффект не спадёт.", koKR = "시전자를 침묵시키고 플레이어에게 빙의할 수 있습니다. 빙의가 끝날 때까지 그 플레이어를 묶어 두세요.", zhCN = "会沉默施法者并可能附身一名玩家，控制住被附身的玩家直到效果结束。", zhTW = "會沉默施法者並可能附身一名玩家，控制住被附身的玩家直到效果結束。",
  },
  [480] = { -- Nerub'enkan (Stratholme)
    enUS = "Webs players in place and summons scarabs: AoE the scarabs and keep the tank healed through the webs.",
    esES = "Atrapa a los jugadores en telarañas e invoca escarabajos: usa daño en área contra ellos y mantén curado al tanque.",
    deDE = "Hält Spieler in Netzen fest und beschwört Skarabäen: Flächenschaden auf die Skarabäen und den Tank durchheilen.", frFR = "Emprisonne les joueurs dans des toiles et invoque des scarabées : zone sur les scarabées et gardez le tank soigné.", itIT = "Intrappola i giocatori nelle ragnatele ed evoca scarabei: danni ad area sugli scarabei e tieni curato il tank.", ptBR = "Prende jogadores em teias e invoca escaravelhos: dano em área nos escaravelhos e mantenha o tanque curado.", ruRU = "Опутывает игроков паутиной и призывает скарабеев: бейте скарабеев по площади и держите танка в здоровье.", koKR = "거미줄로 플레이어를 묶고 딱정벌레를 소환합니다. 딱정벌레는 광역으로 처리하고 방어 전담을 계속 치유하세요.", zhCN = "会用蛛网困住玩家并召唤圣甲虫，用范围伤害清掉甲虫，持续治疗坦克。", zhTW = "會用蛛網困住玩家並召喚聖甲蟲，用範圍傷害清掉甲蟲，持續治療坦克。",
  },
  [481] = { -- Maleki the Pallid (Stratholme)
    enUS = "Frost caster who encases players in ice: interrupt his frostbolts and free trapped players.",
    esES = "Lanzador de escarcha que encierra a jugadores en hielo: interrumpe sus descargas de escarcha y libera a los atrapados.",
    deDE = "Frostzauberer, der Spieler in Eis einschließt: unterbrecht seine Frostblitze und befreit eingeschlossene Spieler.", frFR = "Lanceur de givre qui enferme des joueurs dans la glace : interrompez ses éclairs de givre et libérez les prisonniers.", itIT = "Incantatore di gelo che imprigiona i giocatori nel ghiaccio: interrompi i suoi dardi di gelo e libera gli intrappolati.", ptBR = "Conjurador de gelo que prende jogadores no gelo: interrompa as setas de gelo e liberte os presos.", ruRU = "Маг льда, заключающий игроков в лёд: прерывайте ледяные стрелы и освобождайте пойманных.", koKR = "플레이어를 얼음에 가두는 냉기 시전자입니다. 얼음 화살을 차단하고 갇힌 플레이어를 풀어 주세요.", zhCN = "会把玩家冻在冰块里的冰霜施法者，打断他的寒冰箭并解救被困的队友。", zhTW = "會把玩家凍在冰塊裡的冰霜施法者，打斷他的寒冰箭並解救被困的隊友。",
  },
  [482] = { -- Magistrate Barthilas (Stratholme)
    enUS = "He runs off when he sees you, so expect to chase him. He drops the Key to the City for the service entrance.",
    esES = "Huye al verte, así que toca perseguirlo. Suelta la Llave de la ciudad para la entrada de servicio.",
    deDE = "Er läuft weg, wenn er euch sieht, also rechnet mit einer Verfolgung. Er hinterlässt den Schlüssel zur Stadt für den Dienstboteneingang.", frFR = "Il s'enfuit en vous voyant, attendez-vous à le poursuivre. Il laisse la Clé de la ville pour l'entrée de service.", itIT = "Scappa quando ti vede, quindi preparati a inseguirlo. Lascia la Chiave della Città per l'ingresso di servizio.", ptBR = "Ele foge quando te vê, então prepare-se para persegui-lo. Ele larga a Chave da Cidade da entrada de serviço.", ruRU = "Увидев вас, он убегает — придётся догонять. С него падает Ключ от города для служебного входа.", koKR = "당신을 보면 도망치니 쫓아가야 합니다. 관리용 입구를 여는 도시 열쇠를 떨어뜨립니다.", zhCN = "看到你就会逃跑，需要追上他。他掉落通往仆从入口的城市大门钥匙。", zhTW = "看到你就會逃跑，需要追上他。他掉落通往僕從入口的城市大門鑰匙。",
  },
  [483] = { -- Ramstein the Gorger (Stratholme)
    enUS = "Comes out once every abomination in the slaughterhouse is dead. He can knock the tank out, so have a backup ready.",
    esES = "Sale cuando mueren todas las abominaciones del matadero. Puede noquear al tanque, así que ten un relevo preparado.",
    deDE = "Kommt heraus, sobald alle Monstrositäten im Schlachthof tot sind. Er kann den Tank ausknocken, haltet Ersatz bereit.", frFR = "Sort une fois toutes les abominations de l'abattoir mortes. Il peut assommer le tank, prévoyez une relève.", itIT = "Esce quando tutti gli abomini del mattatoio sono morti. Può stordire il tank, tieni pronto un sostituto.", ptBR = "Sai quando todas as abominações do matadouro morrem. Ele pode nocautear o tanque, então tenha um substituto pronto.", ruRU = "Выходит, когда мертвы все поганища на бойне. Может вырубить танка, держите замену наготове.", koKR = "도살장의 누더기골렘이 모두 죽으면 나옵니다. 방어 전담을 기절시킬 수 있으니 대체 인원을 준비하세요.", zhCN = "屠宰场里所有憎恶死后他会出来。他能击倒坦克，准备好替补。", zhTW = "屠宰場裡所有憎惡死後他會出來。他能擊倒坦克，準備好替補。",
  },
  [484] = { -- Baron Rivendare (Stratholme)
    enUS = "Raises skeletons around him and sacrifices them to heal himself: kill or AoE the skeletons fast.",
    esES = "Levanta esqueletos a su alrededor y los sacrifica para curarse: mátalos o usa daño en área rápido.",
    deDE = "Erweckt Skelette um sich und opfert sie, um sich zu heilen: tötet sie schnell oder nutzt Flächenschaden.", frFR = "Relève des squelettes autour de lui et les sacrifie pour se soigner : tuez-les vite ou utilisez la zone.", itIT = "Rianima scheletri attorno a sé e li sacrifica per curarsi: uccidili in fretta o usa danni ad area.", ptBR = "Levanta esqueletos ao redor e os sacrifica para se curar: mate-os rápido ou use dano em área.", ruRU = "Поднимает скелетов вокруг и приносит их в жертву, чтобы исцелиться: быстро убивайте их или бейте по площади.", koKR = "주변에 해골을 일으키고 희생시켜 자신을 치유합니다. 해골을 빨리 처치하거나 광역 공격하세요.", zhCN = "会在身边复活骷髅并献祭它们来治疗自己，迅速击杀或用范围伤害清掉骷髅。", zhTW = "會在身邊復活骷髏並獻祭它們來治療自己，迅速擊殺或用範圍傷害清掉骷髏。",
  },
  [2795] = { -- Black Guard Swordsmith (Stratholme)
    enUS = "Only appears when someone takes the blacksmithing plans nearby. A tough elite: tank and burn.",
    esES = "Solo aparece cuando alguien coge los planos de herrería cercanos. Un élite duro: tanquear y acabar con él.",
    deDE = "Erscheint nur, wenn jemand die Schmiedepläne in der Nähe nimmt. Ein zäher Elitegegner: tanken und niederbrennen.", frFR = "N'apparaît que si quelqu'un prend les plans de forge à proximité. Un élite coriace : tankez et abattez.", itIT = "Compare solo quando qualcuno prende i progetti da fabbro vicini. Un élite tosto: tankalo e abbattilo.", ptBR = "Só aparece quando alguém pega os projetos de ferraria por perto. Um elite duro: tanque e derrube.", ruRU = "Появляется, только когда кто-то берёт кузнечные чертежи рядом. Крепкий элитный противник: танкуйте и добивайте.", koKR = "누군가 근처의 대장기술 도면을 가져가야 나타납니다. 강한 정예이니 방어하며 처치하세요.", zhCN = "只有在有人拿走附近的锻造图纸时才会出现。强力精英，坦住击杀即可。", zhTW = "只有在有人拿走附近的鍛造圖紙時才會出現。強力精英，坦住擊殺即可。",
  },
  [2796] = { -- Crimson Hammersmith (Stratholme)
    enUS = "Only appears when someone takes the blacksmithing plans nearby. A tough elite: tank and burn.",
    esES = "Solo aparece cuando alguien coge los planos de herrería cercanos. Un élite duro: tanquear y acabar con él.",
    deDE = "Erscheint nur, wenn jemand die Schmiedepläne in der Nähe nimmt. Ein zäher Elitegegner: tanken und niederbrennen.", frFR = "N'apparaît que si quelqu'un prend les plans de forge à proximité. Un élite coriace : tankez et abattez.", itIT = "Compare solo quando qualcuno prende i progetti da fabbro vicini. Un élite tosto: tankalo e abbattilo.", ptBR = "Só aparece quando alguém pega os projetos de ferraria por perto. Um elite duro: tanque e derrube.", ruRU = "Появляется, только когда кто-то берёт кузнечные чертежи рядом. Крепкий элитный противник: танкуйте и добивайте.", koKR = "누군가 근처의 대장기술 도면을 가져가야 나타납니다. 강한 정예이니 방어하며 처치하세요.", zhCN = "只有在有人拿走附近的锻造图纸时才会出现。强力精英，坦住击杀即可。", zhTW = "只有在有人拿走附近的鍛造圖紙時才會出現。強力精英，坦住擊殺即可。",
  },
  [2797] = { -- Ezra Grimm (Stratholme)
    enUS = "Optional undead that doesn't always show up: tank him away from other packs and kill him.",
    esES = "No muerto opcional que no siempre aparece: tanquéalo lejos de otros grupos y mátalo.",
    deDE = "Optionaler Untoter, der nicht immer erscheint: tankt ihn abseits anderer Gruppen und tötet ihn.", frFR = "Mort-vivant facultatif qui n'apparaît pas toujours : tankez-le loin des autres groupes et tuez-le.", itIT = "Non morto facoltativo che non sempre compare: tankalo lontano da altri gruppi e uccidilo.", ptBR = "Morto-vivo opcional que nem sempre aparece: tanque-o longe de outros grupos e mate-o.", ruRU = "Необязательная нежить, появляется не всегда: танкуйте её вдали от других групп и убивайте.", koKR = "항상 나타나지는 않는 선택 사항인 언데드입니다. 다른 무리와 떨어진 곳에서 처치하세요.", zhCN = "不一定出现的可选亡灵，拉离其他怪群后击杀。", zhTW = "不一定出現的可選亡靈，拉離其他怪群後擊殺。",
  },
  [2798] = { -- Postmaster Malown (Stratholme)
    enUS = "Summoned by opening the postboxes in the city with the Key to the City; he arrives after the third one.",
    esES = "Se invoca abriendo los buzones de la ciudad con la Llave de la ciudad; llega tras el tercero.",
    deDE = "Wird beschworen, indem ihr die Briefkästen der Stadt mit dem Schlüssel zur Stadt öffnet; er kommt nach dem dritten.", frFR = "Invoqué en ouvrant les boîtes aux lettres de la ville avec la Clé de la ville ; il arrive après la troisième.", itIT = "Si evoca aprendo le cassette postali della città con la Chiave della Città; arriva dopo la terza.", ptBR = "Invocado abrindo as caixas de correio da cidade com a Chave da Cidade; ele chega depois da terceira.", ruRU = "Призывается, если открыть почтовые ящики города Ключом от города; приходит после третьего.", koKR = "도시 열쇠로 도시의 우편함을 열면 소환되며, 세 번째 우편함 뒤에 나타납니다.", zhCN = "用城市大门钥匙打开城中的邮箱来召唤，开完第三个后他会出现。", zhTW = "用城市大門鑰匙打開城中的郵箱來召喚，開完第三個後他會出現。",
  },
  [2799] = { -- Skul (Stratholme)
    enUS = "Rare skeleton that doesn't always appear: interrupt his spells and kill him quickly.",
    esES = "Esqueleto raro que no siempre aparece: interrumpe sus hechizos y mátalo rápido.",
    deDE = "Seltenes Skelett, das nicht immer erscheint: unterbrecht seine Zauber und tötet es schnell.", frFR = "Squelette rare qui n'apparaît pas toujours : interrompez ses sorts et tuez-le vite.", itIT = "Scheletro raro che non sempre compare: interrompi i suoi incantesimi e uccidilo in fretta.", ptBR = "Esqueleto raro que nem sempre aparece: interrompa as magias e mate-o rápido.", ruRU = "Редкий скелет, появляется не всегда: прерывайте его заклинания и убивайте быстро.", koKR = "항상 나타나지는 않는 희귀 해골입니다. 주문을 차단하고 빨리 처치하세요.", zhCN = "不一定出现的稀有骷髅，打断他的法术并迅速击杀。", zhTW = "不一定出現的稀有骷髏，打斷他的法術並迅速擊殺。",
  },
  [2800] = { -- Stonespine (Stratholme)
    enUS = "Rare gargoyle that doesn't always appear: optional, tank it and burn it down.",
    esES = "Gárgola rara que no siempre aparece: opcional, tanquéala y acaba con ella.",
    deDE = "Seltener Gargoyle, der nicht immer erscheint: optional, tanken und niederbrennen.", frFR = "Gargouille rare qui n'apparaît pas toujours : facultative, tankez-la et abattez-la.", itIT = "Gargoyle raro che non sempre compare: facoltativo, tankalo e abbattilo.", ptBR = "Gárgula rara que nem sempre aparece: opcional, tanque e derrube.", ruRU = "Редкая горгулья, появляется не всегда: необязательна, танкуйте и добивайте.", koKR = "항상 나타나지는 않는 희귀 가고일입니다. 선택 사항이니 방어하며 처치하세요.", zhCN = "不一定出现的稀有石像鬼，可选，坦住击杀即可。", zhTW = "不一定出現的稀有石像鬼，可選，坦住擊殺即可。",
  },
  -- Maraudon
  [422] = { -- Noxxion (Maraudon)
    enUS = "Splits into small spawns and can't be hurt while they live: AoE them down. Cure his poison.",
    esES = "Se divide en pequeños engendros y no recibe daño mientras vivan: elimínalos con daño en área. Cura su veneno.",
    deDE = "Teilt sich in kleine Brut und ist unverwundbar, solange sie lebt: Flächenschaden darauf. Entfernt sein Gift.", frFR = "Se divise en petits rejetons et ne peut être blessé tant qu'ils vivent : tuez-les en zone. Soignez son poison.", itIT = "Si divide in piccole progenie ed è invulnerabile finché vivono: abbattile con danni ad area. Cura il suo veleno.", ptBR = "Divide-se em pequenas crias e não recebe dano enquanto elas vivem: use dano em área. Cure o veneno.", ruRU = "Распадается на мелких отпрысков и неуязвим, пока они живы: бейте их по площади. Снимайте его яд.", koKR = "작은 새끼들로 분열하며 그들이 살아 있는 동안 피해를 입지 않습니다. 광역 공격하고 독을 해제하세요.", zhCN = "会分裂出小怪，小怪存活时他免疫伤害，用范围伤害清掉。注意解毒。", zhTW = "會分裂出小怪，小怪存活時他免疫傷害，用範圍傷害清掉。注意解毒。",
  },
  [423] = { -- Razorlash (Maraudon)
    enUS = "Lasher that strikes in an arc in front of it: tank it facing away from the group.",
    esES = "Azotador que golpea en arco por delante: tanquéalo mirando lejos del grupo.",
    deDE = "Peitscher, der im Bogen vor sich zuschlägt: tankt ihn von der Gruppe abgewandt.", frFR = "Fouetteur qui frappe en arc devant lui : tankez-le tourné à l'opposé du groupe.", itIT = "Sferzatore che colpisce ad arco davanti a sé: tankalo rivolto lontano dal gruppo.", ptBR = "Açoitador que golpeia em arco à frente: tanque-o virado para longe do grupo.", ruRU = "Плеточник, бьющий по дуге перед собой: разверните его от группы.", koKR = "정면으로 범위 공격을 하는 채찍덩굴입니다. 파티 반대쪽을 보게 하세요.", zhCN = "会对前方扇形攻击的鞭笞者，让他背对队伍。", zhTW = "會對前方扇形攻擊的鞭笞者，讓他背對隊伍。",
  },
  [427] = { -- Tinkerer Gizlock (Maraudon)
    enUS = "Goblin who shoots and throws bombs from range: close the distance on him and keep the group spread.",
    esES = "Goblin que dispara y lanza bombas a distancia: acércate a él y que el grupo esté separado.",
    deDE = "Goblin, der auf Distanz schießt und Bomben wirft: geht nah an ihn heran und verteilt die Gruppe.", frFR = "Gobelin qui tire et lance des bombes à distance : collez-le et dispersez le groupe.", itIT = "Goblin che spara e lancia bombe a distanza: avvicinati a lui e tieni il gruppo sparso.", ptBR = "Goblin que atira e arremessa bombas à distância: chegue perto dele e mantenha o grupo espalhado.", ruRU = "Гоблин, стреляющий и бросающий бомбы издалека: сократите дистанцию и держите группу порознь.", koKR = "원거리에서 사격하고 폭탄을 던지는 고블린입니다. 가까이 붙고 파티는 흩어지세요.", zhCN = "会远程射击和扔炸弹的地精，贴近他，队伍分散站位。", zhTW = "會遠程射擊和扔炸彈的地精，貼近他，隊伍分散站位。",
  },
  [424] = { -- Lord Vyletongue (Maraudon)
    enUS = "Satyr lord who vanishes and reappears among his guards: clear the satyrs around him first.",
    esES = "Señor sátiro que desaparece y reaparece entre sus guardias: limpia antes a los sátiros que lo rodean.",
    deDE = "Satyrlord, der verschwindet und zwischen seinen Wachen wieder auftaucht: räumt zuerst die Satyrn um ihn weg.", frFR = "Seigneur satyre qui disparaît et réapparaît parmi ses gardes : éliminez d'abord les satyres autour de lui.", itIT = "Signore satiro che sparisce e riappare tra le sue guardie: elimina prima i satiri attorno a lui.", ptBR = "Senhor sátiro que some e reaparece entre os guardas: limpe primeiro os sátiros em volta.", ruRU = "Сатир-владыка, исчезающий и появляющийся среди стражи: сначала перебейте сатиров вокруг.", koKR = "경비병 사이에서 사라졌다 나타나는 사티로스 군주입니다. 주변 사티로스를 먼저 처리하세요.", zhCN = "会消失并在护卫中重新出现的萨特领主，先清理周围的萨特。", zhTW = "會消失並在護衛中重新出現的薩特領主，先清理周圍的薩特。",
  },
  [425] = { -- Celebras the Cursed (Maraudon)
    enUS = "Roots players and casts nature spells. After he dies, his redeemed spirit helps make the Scepter of Celebras for the shortcut.",
    esES = "Enraíza a los jugadores y lanza hechizos de naturaleza. Al morir, su espíritu redimido ayuda a crear el Cetro de Celebras para el atajo.",
    deDE = "Fesselt Spieler und wirkt Naturzauber. Nach seinem Tod hilft sein erlöster Geist, das Zepter von Celebras für die Abkürzung herzustellen.", frFR = "Immobilise les joueurs et lance des sorts de nature. Après sa mort, son esprit racheté aide à créer le Sceptre de Celebras pour le raccourci.", itIT = "Immobilizza i giocatori e lancia incantesimi di natura. Dopo la morte, il suo spirito redento aiuta a creare lo Scettro di Celebras per la scorciatoia.", ptBR = "Prende jogadores e lança magias de natureza. Depois que morre, o espírito redimido ajuda a criar o Cetro de Celebras para o atalho.", ruRU = "Сковывает игроков и колдует магию природы. После смерти его искупленный дух помогает создать Скипетр Келебраса для короткого пути.", koKR = "플레이어를 묶고 자연 주문을 씁니다. 죽은 뒤 구원받은 영혼이 지름길용 셀레브라스의 홀 제작을 돕습니다.", zhCN = "会缠绕玩家并施放自然法术。他死后，被救赎的灵魂会帮助制作走捷径用的塞雷布拉斯节杖。", zhTW = "會纏繞玩家並施放自然法術。他死後，被救贖的靈魂會幫助製作走捷徑用的塞雷布拉斯節杖。",
  },
  [426] = { -- Landslide (Maraudon)
    enUS = "Rock elemental that knocks players away and calls smaller rocks: fight away from ledges and kill the adds.",
    esES = "Elemental de roca que aparta a los jugadores y llama a rocas más pequeñas: lucha lejos de los bordes y mata a los añadidos.",
    deDE = "Felselementar, der Spieler wegschleudert und kleinere Felsen ruft: kämpft fern von Kanten und tötet die Helfer.", frFR = "Élémentaire de roche qui projette les joueurs et appelle de petits rochers : combattez loin des bords et tuez les renforts.", itIT = "Elementale di roccia che scaglia via i giocatori e chiama rocce più piccole: combatti lontano dai bordi e uccidi i rinforzi.", ptBR = "Elemental de rocha que arremessa jogadores e chama rochas menores: lute longe das bordas e mate os adicionais.", ruRU = "Каменный элементаль, отбрасывающий игроков и призывающий мелкие камни: деритесь подальше от обрывов и убивайте помощников.", koKR = "플레이어를 밀쳐 내고 작은 바위들을 부르는 바위 정령입니다. 낭떠러지에서 떨어져 싸우고 추가 적을 처치하세요.", zhCN = "会击飞玩家并召唤小型岩石的岩石元素，远离边缘作战并击杀小怪。", zhTW = "會擊飛玩家並召喚小型岩石的岩石元素，遠離邊緣作戰並擊殺小怪。",
  },
  [428] = { -- Rotgrip (Maraudon)
    enUS = "Big crocolisk by the water: a simple melee fight, keep the tank healed through its bites.",
    esES = "Gran crocolisco junto al agua: combate cuerpo a cuerpo sencillo, mantén curado al tanque frente a sus mordiscos.",
    deDE = "Großer Krokilisk am Wasser: ein einfacher Nahkampf, heilt den Tank durch seine Bisse.", frFR = "Grand crocilisque près de l'eau : simple combat au corps à corps, gardez le tank soigné face à ses morsures.", itIT = "Grosso crocolisco vicino all'acqua: semplice scontro in mischia, tieni curato il tank contro i suoi morsi.", ptBR = "Crocolisco grande perto da água: luta corpo a corpo simples, mantenha o tanque curado contra as mordidas.", ruRU = "Большой кроколиск у воды: простой ближний бой, держите танка в здоровье под его укусами.", koKR = "물가의 큰 악어입니다. 단순한 근접전이니 물기 공격을 받는 방어 전담을 치유하세요.", zhCN = "水边的大鳄鱼，单纯的近战，治疗好被撕咬的坦克。", zhTW = "水邊的大鱷魚，單純的近戰，治療好被撕咬的坦克。",
  },
  [429] = { -- Princess Theradras (Maraudon)
    enUS = "Throws boulders and knocks players back: keep the fight in the middle. Her death brings Zaetar's spirit for the quest.",
    esES = "Lanza rocas y empuja a los jugadores: mantén el combate en el centro. Al morir aparece el espíritu de Zaetar para la misión.",
    deDE = "Wirft Felsbrocken und stößt Spieler zurück: haltet den Kampf in der Mitte. Ihr Tod ruft Zaetars Geist für die Quest.", frFR = "Lance des rochers et repousse les joueurs : gardez le combat au centre. Sa mort fait apparaître l'esprit de Zaetar pour la quête.", itIT = "Lancia macigni e respinge i giocatori: tieni lo scontro al centro. La sua morte fa apparire lo spirito di Zaetar per la missione.", ptBR = "Arremessa rochas e empurra jogadores: mantenha a luta no centro. A morte dela traz o espírito de Zaetar para a missão.", ruRU = "Бросает валуны и отбрасывает игроков: держите бой в центре. После её смерти появляется дух Зейтара для задания.", koKR = "바위를 던지고 밀쳐 내니 가운데에서 싸우세요. 그녀가 죽으면 퀘스트용 자에타르의 영혼이 나타납니다.", zhCN = "会投掷巨石并击退玩家，在中央作战。她死后会出现任务所需的扎尔塔之魂。", zhTW = "會投擲巨石並擊退玩家，在中央作戰。她死後會出現任務所需的札爾塔之魂。",
  },
  -- Ragefire Chasm
  [2732] = { -- Oggleflint (Ragefire Chasm)
    enUS = "Trogg chieftain who strikes in an arc: keep everyone except the tank behind him.",
    esES = "Caudillo trogg que golpea en arco: todos detrás de él salvo el tanque.",
    deDE = "Trogghäuptling, der im Bogen zuschlägt: alle außer dem Tank stehen hinter ihm.", frFR = "Chef trogg qui frappe en arc : tout le monde sauf le tank derrière lui.", itIT = "Capo trogg che colpisce ad arco: tutti dietro di lui tranne il tank.", ptBR = "Chefe trogg que golpeia em arco: todos atrás dele menos o tanque.", ruRU = "Вождь троггов, бьющий по дуге: все кроме танка — у него за спиной.", koKR = "범위 공격을 하는 트로그 족장입니다. 방어 전담 외에는 뒤에 서세요.", zhCN = "会顺劈的穴居人首领，除坦克外都站在他身后。", zhTW = "會順劈的穴居人首領，除坦克外都站在他身後。",
  },
  [2733] = { -- Taragaman the Hungerer (Ragefire Chasm)
    enUS = "His fire nova hits everyone close to him: melee watch your health. His heart is a quest item.",
    esES = "Su nova de fuego alcanza a todos los que están cerca: los de cuerpo a cuerpo, vigilad la salud. Su corazón es objeto de misión.",
    deDE = "Seine Feuernova trifft alle in seiner Nähe: Nahkämpfer achten auf ihre Gesundheit. Sein Herz ist ein Questgegenstand.", frFR = "Sa nova de feu touche tous ceux qui sont proches : joueurs de mêlée, surveillez votre vie. Son cœur est un objet de quête.", itIT = "La sua nova di fuoco colpisce tutti i vicini: chi è in mischia controlli la salute. Il suo cuore è un oggetto di missione.", ptBR = "A nova de fogo atinge todos por perto: quem luta corpo a corpo, olho na vida. O coração dele é item de missão.", ruRU = "Его кольцо огня бьёт всех рядом: бойцы ближнего боя, следите за здоровьем. Его сердце — предмет для задания.", koKR = "불꽃 회오리가 가까운 모두를 때리니 근접은 생명력을 주시하세요. 그의 심장은 퀘스트 아이템입니다.", zhCN = "火焰新星会伤害身边所有人，近战注意血量。他的心脏是任务物品。", zhTW = "火焰新星會傷害身邊所有人，近戰注意血量。他的心臟是任務物品。",
  },
  [2734] = { -- Jergosh the Invoker (Ragefire Chasm)
    enUS = "Weakens players with a curse and burns them with fire: remove the curse and dispel the burn.",
    esES = "Debilita con una maldición y quema con fuego: quita la maldición y disipa la quemadura.",
    deDE = "Schwächt Spieler mit einem Fluch und verbrennt sie: entfernt den Fluch und bannt das Feuer.", frFR = "Affaiblit les joueurs avec une malédiction et les brûle : retirez la malédiction et dissipez la brûlure.", itIT = "Indebolisce i giocatori con una maledizione e li brucia: rimuovi la maledizione e dissipa l'ustione.", ptBR = "Enfraquece jogadores com uma maldição e os queima: remova a maldição e dissipe a queimadura.", ruRU = "Ослабляет игроков проклятием и поджигает их: снимайте проклятие и рассеивайте горение.", koKR = "저주로 약화시키고 불태웁니다. 저주를 해제하고 화상도 해제하세요.", zhCN = "会用诅咒削弱玩家并施加燃烧，驱散诅咒和燃烧效果。", zhTW = "會用詛咒削弱玩家並施加燃燒，驅散詛咒和燃燒效果。",
  },
  [2735] = { -- Bazzalan (Ragefire Chasm)
    enUS = "Satyr rogue whose blades are poisoned: cure poison on the tank.",
    esES = "Sátiro pícaro con hojas envenenadas: cúrale el veneno al tanque.",
    deDE = "Satyrschurke mit vergifteten Klingen: entfernt das Gift vom Tank.", frFR = "Satyre voleur aux lames empoisonnées : soignez le poison du tank.", itIT = "Satiro ladro dalle lame avvelenate: cura il veleno sul tank.", ptBR = "Sátiro ladino com lâminas envenenadas: cure o veneno do tanque.", ruRU = "Сатир-разбойник с отравленными клинками: снимайте яд с танка.", koKR = "독 묻은 칼날을 쓰는 사티로스 도적입니다. 방어 전담의 독을 해제하세요.", zhCN = "刀刃带毒的萨特盗贼，为坦克解毒。", zhTW = "刀刃帶毒的薩特盜賊，為坦克解毒。",
  },
  -- Molten Core
  [663] = { -- Lucifron (Molten Core)
    enUS = "Remove his curse and dispel his doom from players. His two guards can mind-control, so kill or control them first.",
    esES = "Quita su maldición y disipa su condena de los jugadores. Sus dos guardias controlan mentes: mátalos o contrólalos primero.",
    deDE = "Entfernt seinen Fluch und bannt sein Verhängnis von Spielern. Seine zwei Wachen können Gedanken kontrollieren: tötet oder kontrolliert sie zuerst.", frFR = "Retirez sa malédiction et dissipez sa condamnation. Ses deux gardes contrôlent les esprits : tuez-les ou contrôlez-les d'abord.", itIT = "Rimuovi la sua maledizione e dissipa la sua condanna dai giocatori. Le sue due guardie controllano le menti: uccidile o controllale prima.", ptBR = "Remova a maldição e dissipe a perdição dos jogadores. Os dois guardas controlam mentes: mate-os ou controle-os primeiro.", ruRU = "Снимайте его проклятие и рассеивайте с игроков его рок. Двое его стражей подчиняют разум — убейте или обездвижьте их первыми.", koKR = "저주를 해제하고 파멸 효과를 해제하세요. 경비병 둘이 정신 지배를 하니 먼저 처치하거나 묶으세요.", zhCN = "驱散他的诅咒和厄运效果。他的两名护卫会精神控制，先击杀或控制他们。", zhTW = "驅散他的詛咒和厄運效果。他的兩名護衛會精神控制，先擊殺或控制他們。",
  },
  [664] = { -- Magmadar (Molten Core)
    enUS = "Fears the raid often (fear ward, tremor totems) and frenzies: hunters must tranquilize. Move out of the lava bombs.",
    esES = "Asusta a la banda a menudo (protección contra miedo, tótems de tremor) y entra en frenesí: los cazadores deben tranquilizarlo. Sal de las bombas de lava.",
    deDE = "Versetzt den Schlachtzug oft in Furcht (Furchtschutz, Totems des Erdstoßes) und wird rasend: Jäger müssen beruhigen. Geht aus den Lavabomben.", frFR = "Effraie souvent le raid (gardien de peur, totems de séisme) et entre en frénésie : les chasseurs doivent tranquilliser. Sortez des bombes de lave.", itIT = "Spaventa spesso l'incursione (protezione dalla paura, totem del tremore) e va in frenesia: i cacciatori devono tranquillizzarlo. Esci dalle bombe di lava.", ptBR = "Amedronta a raide com frequência (proteção contra medo, totens de tremor) e entra em frenesi: caçadores devem tranquilizar. Saia das bombas de lava.", ruRU = "Часто пугает рейд (защита от страха, тотемы трепета) и впадает в бешенство — охотники обязаны усмирять. Выходите из лавовых бомб.", koKR = "공격대에 자주 공포를 걸고(공포의 수호물, 진동의 토템) 광란에 빠집니다. 사냥꾼은 평정의 사격을 쓰세요. 용암 폭탄에서 벗어나세요.", zhCN = "经常恐惧团队（防护恐惧结界、战栗图腾），并会狂乱，猎人必须宁神。离开熔岩炸弹。", zhTW = "經常恐懼團隊（防護恐懼結界、戰慄圖騰），並會狂亂，獵人必須寧神。離開熔岩炸彈。",
  },
  [665] = { -- Gehennas (Molten Core)
    enUS = "Remove his curse quickly, it cuts healing; step out of his rain of fire. Kill or control his two guards.",
    esES = "Quita rápido su maldición, que reduce la sanación; sal de su lluvia de fuego. Mata o controla a sus dos guardias.",
    deDE = "Entfernt seinen Fluch schnell, er senkt die Heilung; geht aus seinem Feuerregen. Tötet oder kontrolliert seine zwei Wachen.", frFR = "Retirez vite sa malédiction, elle réduit les soins ; sortez de sa pluie de feu. Tuez ou contrôlez ses deux gardes.", itIT = "Rimuovi subito la sua maledizione, riduce le cure; esci dalla sua pioggia di fuoco. Uccidi o controlla le sue due guardie.", ptBR = "Remova logo a maldição, que reduz a cura; saia da chuva de fogo. Mate ou controle os dois guardas.", ruRU = "Быстро снимайте его проклятие — оно режет исцеление; выходите из огненного дождя. Убейте или обездвижьте двух стражей.", koKR = "치유량을 줄이는 저주를 빨리 해제하고 불의 비에서 벗어나세요. 경비병 둘은 처치하거나 묶으세요.", zhCN = "尽快驱散他降低治疗的诅咒，离开火焰之雨。击杀或控制他的两名护卫。", zhTW = "盡快驅散他降低治療的詛咒，離開火焰之雨。擊殺或控制他的兩名護衛。",
  },
  [666] = { -- Garr (Molten Core)
    enUS = "Banish or off-tank his eight Firesworn. They explode when they die, so keep them away from the raid when killing them.",
    esES = "Destierra o tanquea aparte a sus ocho Juramentados de fuego. Explotan al morir, así que mátalos lejos de la banda.",
    deDE = "Verbannt oder tankt seine acht Feuergeschworenen separat. Sie explodieren beim Tod, tötet sie also fern vom Schlachtzug.", frFR = "Bannissez ou tankez à part ses huit Lige du feu. Ils explosent à leur mort : tuez-les loin du raid.", itIT = "Esilia o tanka a parte i suoi otto Giurati del Fuoco. Esplodono quando muoiono, quindi uccidili lontano dall'incursione.", ptBR = "Bana ou tanque à parte os oito Juramentados do Fogo. Eles explodem ao morrer, então mate-os longe da raide.", ruRU = "Изгоняйте или танкуйте отдельно восемь его огненных присяжников. Умирая, они взрываются — убивайте их вдали от рейда.", koKR = "화염서약자 여덟을 추방하거나 따로 방어하세요. 죽을 때 폭발하니 공격대와 떨어진 곳에서 처치하세요.", zhCN = "放逐或分开坦住他的八个火誓者。它们死亡时会爆炸，在远离团队的地方击杀。", zhTW = "放逐或分開坦住他的八個火誓者。它們死亡時會爆炸，在遠離團隊的地方擊殺。",
  },
  [667] = { -- Shazzrah (Molten Core)
    enUS = "Blinks to random players and casts arcane explosions: decurse fast and dispel or remove his magic shield.",
    esES = "Se teletransporta junto a jugadores al azar y lanza explosiones arcanas: quita maldiciones rápido y disipa su escudo mágico.",
    deDE = "Blinzelt zu zufälligen Spielern und wirkt Arkane Explosionen: entfernt Flüche schnell und bannt seinen Magieschild.", frFR = "Se téléporte vers des joueurs au hasard et lance des explosions des arcanes : retirez vite les malédictions et dissipez son bouclier magique.", itIT = "Si teletrasporta da giocatori casuali e lancia esplosioni arcane: rimuovi subito le maledizioni e dissipa il suo scudo magico.", ptBR = "Teleporta-se até jogadores aleatórios e lança explosões arcanas: remova maldições rápido e dissipe o escudo mágico.", ruRU = "Перескакивает к случайным игрокам и колдует чародейские взрывы: быстро снимайте проклятия и рассеивайте его магический щит.", koKR = "무작위 플레이어에게 점멸하며 비전 폭발을 씁니다. 저주를 빨리 해제하고 마법 보호막을 해제하세요.", zhCN = "会闪现到随机玩家身边并施放魔爆术，迅速驱散诅咒并驱散他的魔法护盾。", zhTW = "會閃現到隨機玩家身邊並施放魔爆術，迅速驅散詛咒並驅散他的魔法護盾。",
  },
  [668] = { -- Baron Geddon (Molten Core)
    enUS = "If you become the living bomb, run away from the raid before it goes off. Get out of his inferno and dispel the mana burn.",
    esES = "Si eres la bomba viviente, aléjate de la banda antes de que estalle. Sal de su infierno y disipa la quema de maná.",
    deDE = "Wenn ihr die lebende Bombe seid, lauft vom Schlachtzug weg, bevor sie explodiert. Verlasst sein Inferno und bannt die Manaentzündung.", frFR = "Si vous êtes la bombe vivante, éloignez-vous du raid avant l'explosion. Sortez de son brasier et dissipez la combustion de mana.", itIT = "Se diventi la bomba vivente, allontanati dall'incursione prima che esploda. Esci dal suo inferno e dissipa l'incendio del mana.", ptBR = "Se você virar a bomba viva, afaste-se da raide antes da explosão. Saia do inferno dele e dissipe a queima de mana.", ruRU = "Если вы — живая бомба, отбегите от рейда до взрыва. Уходите из его инферно и рассеивайте возгорание маны.", koKR = "살아있는 폭탄에 걸리면 터지기 전에 공격대에서 멀어지세요. 지옥불에서 벗어나고 마나 점화를 해제하세요.", zhCN = "如果你成了活化炸弹，在爆炸前远离团队。离开他的地狱火范围，驱散点燃法力。", zhTW = "如果你成了活化炸彈，在爆炸前遠離團隊。離開他的地獄火範圍，驅散點燃法力。",
  },
  [669] = { -- Sulfuron Harbinger (Molten Core)
    enUS = "Kill his four priests first and interrupt their heals; then him. He knocks players down and empowers his allies.",
    esES = "Mata primero a sus cuatro sacerdotes e interrumpe sus curas; después a él. Derriba a los jugadores y potencia a sus aliados.",
    deDE = "Tötet zuerst seine vier Priester und unterbrecht ihre Heilungen, dann ihn. Er wirft Spieler zu Boden und stärkt seine Verbündeten.", frFR = "Tuez d'abord ses quatre prêtres en interrompant leurs soins, puis lui. Il renverse les joueurs et renforce ses alliés.", itIT = "Uccidi prima i suoi quattro sacerdoti interrompendone le cure, poi lui. Atterra i giocatori e potenzia i suoi alleati.", ptBR = "Mate primeiro os quatro sacerdotes interrompendo as curas, depois ele. Ele derruba jogadores e fortalece os aliados.", ruRU = "Сначала убейте четырёх его жрецов, прерывая их лечение, затем его. Он сбивает игроков с ног и усиливает союзников.", koKR = "사제 넷을 먼저 처치하며 치유를 차단하고, 그다음 그를 잡으세요. 플레이어를 넘어뜨리고 아군을 강화합니다.", zhCN = "先击杀他的四名祭司并打断治疗，再打他。他会击倒玩家并强化同伴。", zhTW = "先擊殺他的四名祭司並打斷治療，再打他。他會擊倒玩家並強化同伴。",
  },
  [670] = { -- Golemagg the Incinerator (Molten Core)
    enUS = "Tank his two core hounds away from him; they can't die until he does. Tanks swap as his stacking burn builds up.",
    esES = "Tanquea a sus dos canes del Núcleo lejos de él; no mueren hasta que muere él. Los tanques se turnan cuando su quemadura se acumula.",
    deDE = "Tankt seine zwei Kernhunde fern von ihm; sie sterben erst mit ihm. Tanks wechseln, wenn sein stapelndes Brennen wächst.", frFR = "Tankez ses deux chiens du Magma loin de lui ; ils ne meurent qu'avec lui. Les tanks alternent quand sa brûlure cumulée monte.", itIT = "Tanka i suoi due segugi del Nucleo lontano da lui; non muoiono finché non muore lui. I tank si alternano quando la bruciatura si accumula.", ptBR = "Tanque os dois cães do Núcleo longe dele; eles só morrem quando ele morre. Os tanques revezam conforme a queimadura acumula.", ruRU = "Танкуйте двух его гончих Недр отдельно; они не умрут, пока жив он. Танки меняются, когда накапливается его ожог.", koKR = "심장부 사냥개 둘을 그와 떨어진 곳에서 방어하세요. 그가 죽기 전엔 죽지 않습니다. 화상이 중첩되면 방어 전담이 교대하세요.", zhCN = "把他的两只熔火恶犬拉开坦住，他死前它们不会死。灼烧层数叠高时坦克轮换。", zhTW = "把他的兩隻熔火惡犬拉開坦住，他死前牠們不會死。灼燒層數疊高時坦克輪換。",
  },
  [671] = { -- Majordomo Executus (Molten Core)
    enUS = "Appears after all the runes are doused with water quintessence. Kill his healers first and watch for his reflection shields.",
    esES = "Aparece cuando todas las runas se apagan con la quintaesencia de agua. Mata primero a sus sanadores y vigila sus escudos de reflejo.",
    deDE = "Erscheint, wenn alle Runen mit Wasserquintessenz gelöscht sind. Tötet zuerst seine Heiler und achtet auf seine Reflexionsschilde.", frFR = "Apparaît quand toutes les runes sont éteintes avec la quintessence d'eau. Tuez d'abord ses soigneurs et méfiez-vous des boucliers de renvoi.", itIT = "Compare quando tutte le rune sono spente con la quintessenza d'acqua. Uccidi prima i suoi guaritori e attento agli scudi riflettenti.", ptBR = "Aparece quando todas as runas são apagadas com a quintessência de água. Mate primeiro os curadores e cuidado com os escudos de reflexo.", ruRU = "Появляется, когда все руны потушены водной квинтэссенцией. Сначала убейте лекарей и следите за отражающими щитами.", koKR = "모든 룬을 물의 정수로 끄면 나타납니다. 치유사를 먼저 처치하고 반사 보호막을 조심하세요.", zhCN = "用水之精华熄灭所有符文后他会出现。先击杀治疗者，注意反射护盾。", zhTW = "用水之精華熄滅所有符文後他會出現。先擊殺治療者，注意反射護盾。",
  },
  [672] = { -- Ragnaros (Molten Core)
    enUS = "His wrath knocks back the melee, so tank him with fire resistance. When he submerges, the Sons of Flame come: kill them.",
    esES = "Su cólera empuja a los de cuerpo a cuerpo; tanquéalo con resistencia al fuego. Cuando se sumerge llegan los Hijos de la llama: mátalos.",
    deDE = "Sein Zorn stößt Nahkämpfer zurück, tankt ihn mit Feuerwiderstand. Wenn er abtaucht, kommen die Söhne der Flamme: tötet sie.", frFR = "Son courroux repousse la mêlée, tankez-le avec de la résistance au feu. Quand il plonge, les Fils de la flamme arrivent : tuez-les.", itIT = "La sua ira respinge chi è in mischia, tankalo con resistenza al fuoco. Quando si immerge arrivano i Figli della Fiamma: uccideteli.", ptBR = "A ira dele empurra quem está corpo a corpo; tanque-o com resistência a fogo. Quando ele submerge, vêm os Filhos da Chama: mate-os.", ruRU = "Его гнев отбрасывает бойцов ближнего боя, танкуйте с сопротивлением огню. Когда он погружается, приходят Сыны пламени — убейте их.", koKR = "진노로 근접을 밀쳐 내니 화염 저항으로 방어하세요. 그가 잠수하면 화염의 아들들이 나오니 처치하세요.", zhCN = "他的怒火会击退近战，坦克需要火抗。他潜入岩浆时会出现烈焰之子，击杀它们。", zhTW = "他的怒火會擊退近戰，坦克需要火抗。他潛入岩漿時會出現烈焰之子，擊殺它們。",
  },
  [3018] = { -- The Molten Core (Molten Core)
    enUS = "The boss runes around the core must be doused with water quintessence from the Hydraxian Waterlords to bring out Majordomo.",
    esES = "Las runas de los jefes del Núcleo deben apagarse con la quintaesencia de agua de los Señores del Agua de Hydraxis para que salga el Mayordomo.",
    deDE = "Die Bossrunen im Kern müssen mit Wasserquintessenz der Hydraxischen Wasserfürsten gelöscht werden, damit der Majordomus erscheint.", frFR = "Les runes des boss du Cœur doivent être éteintes avec la quintessence d'eau des Seigneurs de l'eau hydraxiens pour faire venir le Chambellan.", itIT = "Le rune dei boss del Nucleo vanno spente con la quintessenza d'acqua dei Signori dell'Acqua Hydraxiani per far comparire il Maggiordomo.", ptBR = "As runas dos chefes do Núcleo devem ser apagadas com a quintessência de água dos Senhores da Água Hidraxianos para o Senescal aparecer.", ruRU = "Руны боссов в Недрах нужно потушить водной квинтэссенцией гидраксианских Повелителей Вод, чтобы появился Мажордом.", koKR = "하이드락시안 물의 군주의 물의 정수로 심장부의 우두머리 룬을 모두 꺼야 청지기가 나타납니다.", zhCN = "必须用海达克西斯水元素领主的水之精华熄灭熔火之心里的首领符文，管理者才会出现。", zhTW = "必須用海達克西斯水元素領主的水之精華熄滅熔火之心裡的首領符文，管理者才會出現。",
  },
  -- Dire Maul
  [343] = { -- Zevrim Thornhoof (Dire Maul)
    enUS = "Satyr who drags a player to his altar to sacrifice them: heal that player hard until it ends.",
    esES = "Sátiro que arrastra a un jugador a su altar para sacrificarlo: cura fuerte a ese jugador hasta que termine.",
    deDE = "Satyr, der einen Spieler zum Opfern auf seinen Altar zieht: heilt diesen Spieler kräftig, bis es vorbei ist.", frFR = "Satyre qui traîne un joueur sur son autel pour le sacrifier : soignez fort ce joueur jusqu'à la fin.", itIT = "Satiro che trascina un giocatore sul suo altare per sacrificarlo: cura molto quel giocatore finché non finisce.", ptBR = "Sátiro que arrasta um jogador ao altar para sacrificá-lo: cure bastante esse jogador até acabar.", ruRU = "Сатир, утаскивающий игрока на алтарь для жертвоприношения: усиленно лечите этого игрока, пока это не закончится.", koKR = "플레이어를 제단으로 끌어가 제물로 바치는 사티로스입니다. 끝날 때까지 그 플레이어를 집중 치유하세요.", zhCN = "会把一名玩家拖上祭坛献祭的萨特，全力治疗该玩家直到效果结束。", zhTW = "會把一名玩家拖上祭壇獻祭的薩特，全力治療該玩家直到效果結束。",
  },
  [344] = { -- Hydrospawn (Dire Maul)
    enUS = "Water elemental whose geysers throw players into the air: spread out so fewer people are hit at once.",
    esES = "Elemental de agua cuyos géiseres lanzan a los jugadores por los aires: separaos para que alcance a menos a la vez.",
    deDE = "Wasserelementar, dessen Geysire Spieler in die Luft schleudern: verteilt euch, damit weniger gleichzeitig getroffen werden.", frFR = "Élémentaire d'eau dont les geysers projettent les joueurs en l'air : dispersez-vous pour limiter les touchés.", itIT = "Elementale d'acqua i cui geyser scagliano i giocatori in aria: sparpagliatevi così ne colpisce meno alla volta.", ptBR = "Elemental de água cujos gêiseres arremessam jogadores para o alto: espalhem-se para menos gente ser atingida.", ruRU = "Водный элементаль, чьи гейзеры подбрасывают игроков: рассредоточьтесь, чтобы задевало меньше людей.", koKR = "간헐천으로 플레이어를 공중에 띄우는 물의 정령입니다. 흩어져서 한 번에 맞는 인원을 줄이세요.", zhCN = "间歇泉会把玩家冲上天的水元素，散开站位减少同时被击中的人数。", zhTW = "間歇泉會把玩家衝上天的水元素，散開站位減少同時被擊中的人數。",
  },
  [345] = { -- Lethtendris (Dire Maul)
    enUS = "Comes with her imp Pimgib: interrupt her shadow bolts and kill or control the imp.",
    esES = "Viene con su diablillo Pimgib: interrumpe sus descargas de sombras y mata o controla al diablillo.",
    deDE = "Kommt mit ihrem Wichtel Pimgib: unterbrecht ihre Schattenblitze und tötet oder kontrolliert den Wichtel.", frFR = "Arrive avec son diablotin Pimgib : interrompez ses traits de l'ombre et tuez ou contrôlez le diablotin.", itIT = "Arriva col suo imp Pimgib: interrompi i suoi dardi d'ombra e uccidi o controlla l'imp.", ptBR = "Vem com o diabrete Pimgib: interrompa as setas sombrias e mate ou controle o diabrete.", ruRU = "Приходит со своим бесом Пимгибом: прерывайте её стрелы тьмы и убейте или обездвижьте беса.", koKR = "임프 핌기브와 함께 옵니다. 어둠의 화살을 차단하고 임프를 처치하거나 묶으세요.", zhCN = "带着她的小鬼皮姆吉布出现，打断她的暗影箭，击杀或控制小鬼。", zhTW = "帶著她的小鬼皮姆吉布出現，打斷她的暗影箭，擊殺或控制小鬼。",
  },
  [2792] = { -- Pusillin (Dire Maul)
    enUS = "Talk to him and chase him through the halls; when he stops he fights with imps. He drops the Crescent Key.",
    esES = "Habla con él y persíguelo por los pasillos; cuando se detiene pelea con diablillos. Suelta la Llave creciente.",
    deDE = "Sprecht ihn an und verfolgt ihn durch die Hallen; wenn er stehen bleibt, kämpft er mit Wichteln. Er hinterlässt den Mondsichelschlüssel.", frFR = "Parlez-lui et poursuivez-le dans les couloirs ; quand il s'arrête, il se bat avec des diablotins. Il laisse la Clé en croissant.", itIT = "Parlagli e inseguilo per i corridoi; quando si ferma combatte con degli imp. Lascia la Chiave a Mezzaluna.", ptBR = "Fale com ele e persiga-o pelos corredores; quando ele para, luta com diabretes. Ele larga a Chave Crescente.", ruRU = "Поговорите с ним и гонитесь за ним по залам; остановившись, он сражается вместе с бесами. С него падает Ключ-полумесяц.", koKR = "말을 걸고 복도를 따라 쫓아가세요. 멈추면 임프들과 함께 싸웁니다. 초승달 열쇠를 떨어뜨립니다.", zhCN = "和他对话后在走廊里追他，他停下后会和小鬼一起战斗。他掉落月牙钥匙。", zhTW = "和他對話後在走廊裡追他，他停下後會和小鬼一起戰鬥。他掉落月牙鑰匙。",
  },
  [346] = { -- Alzzin the Wildshaper (Dire Maul)
    enUS = "Final boss of the eastern wing: clear the area around him first, then keep the tank topped up through a hard-hitting fight.",
    esES = "Jefe final del ala este: limpia antes la zona que lo rodea y mantén al tanque con la salud alta, porque pega fuerte.",
    deDE = "Endboss des Ostflügels: räumt zuerst die Umgebung und haltet den Tank voll geheilt, denn er schlägt hart zu.", frFR = "Boss final de l'aile est : nettoyez d'abord les alentours, puis gardez le tank bien soigné, il frappe fort.", itIT = "Boss finale dell'ala est: pulisci prima la zona attorno e tieni il tank in salute, perché colpisce forte.", ptBR = "Chefe final da ala leste: limpe primeiro a área em volta e mantenha o tanque com vida alta, pois ele bate forte.", ruRU = "Последний босс восточного крыла: сначала зачистите всё вокруг и держите танка с полным здоровьем — бьёт сильно.", koKR = "동쪽 구역의 마지막 우두머리입니다. 주변을 먼저 정리하고, 강하게 때리니 방어 전담의 생명력을 높게 유지하세요.", zhCN = "东区最终首领，先清理周围区域，他攻击很重，保持坦克满血。", zhTW = "東區最終首領，先清理周圍區域，他攻擊很重，保持坦克滿血。",
  },
  [350] = { -- Tendris Warpwood (Dire Maul)
    enUS = "Giant treant that roots players with entangling vines: fight on open ground and clear the protectors nearby first.",
    esES = "Ancestro gigante que enraíza con lianas: lucha en terreno abierto y limpia antes a los protectores cercanos.",
    deDE = "Riesiger Baumhirte, der Spieler mit Ranken fesselt: kämpft auf freier Fläche und räumt zuerst die Beschützer in der Nähe.", frFR = "Tréant géant qui immobilise avec des sarments : combattez à découvert et éliminez d'abord les protecteurs proches.", itIT = "Treant gigante che immobilizza con viticci: combatti in campo aperto ed elimina prima i protettori vicini.", ptBR = "Arvoroso gigante que prende jogadores com vinhas: lute em terreno aberto e limpe antes os protetores por perto.", ruRU = "Гигантский древень, опутывающий игроков лозами: деритесь на открытом месте и сначала перебейте защитников рядом.", koKR = "휘감는 덩굴로 플레이어를 묶는 거대 나무정령입니다. 트인 곳에서 싸우고 주변 수호자를 먼저 처리하세요.", zhCN = "会用缠绕藤蔓定住玩家的巨型树人，在开阔地作战，先清理附近的保护者。", zhTW = "會用纏繞藤蔓定住玩家的巨型樹人，在開闊地作戰，先清理附近的保護者。",
  },
  [347] = { -- Illyanna Ravenoak (Dire Maul)
    enUS = "Hunter with her bear Ferra: her volleys hit the whole group, so stay spread and deal with the bear.",
    esES = "Cazadora con su oso Ferra: sus descargas alcanzan a todo el grupo, así que separaos y ocupaos del oso.",
    deDE = "Jägerin mit ihrem Bären Ferra: ihre Salven treffen die ganze Gruppe, verteilt euch und kümmert euch um den Bären.", frFR = "Chasseresse avec son ours Ferra : ses salves touchent tout le groupe, dispersez-vous et gérez l'ours.", itIT = "Cacciatrice col suo orso Ferra: le sue raffiche colpiscono tutto il gruppo, sparpagliatevi e gestite l'orso.", ptBR = "Caçadora com o urso Ferra: as saraivadas atingem todo o grupo, então espalhem-se e cuidem do urso.", ruRU = "Охотница со своим медведем Феррой: её залпы бьют всю группу, расходитесь и займитесь медведем.", koKR = "곰 페라와 함께 있는 사냥꾼입니다. 일제 사격이 파티 전체를 때리니 흩어지고 곰을 처리하세요.", zhCN = "带着熊费拉的猎人，她的乱射会打到全队，散开站位并处理好熊。", zhTW = "帶著熊費拉的獵人，她的亂射會打到全隊，散開站位並處理好熊。",
  },
  [348] = { -- Magister Kalendris (Dire Maul)
    enUS = "Shadow priest: interrupt his mind blasts and dispel his shadow damage over time.",
    esES = "Sacerdote de las sombras: interrumpe sus explosiones mentales y disipa su daño de sombras con el tiempo.",
    deDE = "Schattenpriester: unterbrecht seine Gedankenschläge und bannt seinen Schattenschaden über Zeit.", frFR = "Prêtre de l'ombre : interrompez ses attaques mentales et dissipez ses dégâts d'ombre sur la durée.", itIT = "Sacerdote d'ombra: interrompi i suoi assalti mentali e dissipa i suoi danni d'ombra nel tempo.", ptBR = "Sacerdote sombrio: interrompa os impactos mentais e dissipe o dano sombrio contínuo.", ruRU = "Жрец тьмы: прерывайте его взрывы разума и рассеивайте периодический урон тьмой.", koKR = "암흑 사제입니다. 정신 분열을 차단하고 지속 암흑 피해를 해제하세요.", zhCN = "暗影牧师，打断他的心灵震爆，驱散持续暗影伤害。", zhTW = "暗影牧師，打斷他的心靈震爆，驅散持續暗影傷害。",
  },
  [349] = { -- Immol'thar (Dire Maul)
    enUS = "Shut down the five crystal pylons first by killing their guardians; that drops his prison. He teleports players and summons eyes.",
    esES = "Apaga antes los cinco pilones de cristal matando a sus guardianes; así cae su prisión. Teletransporta jugadores e invoca ojos.",
    deDE = "Schaltet zuerst die fünf Kristallpylonen aus, indem ihr ihre Wächter tötet; dann fällt sein Gefängnis. Er teleportiert Spieler und beschwört Augen.", frFR = "Désactivez d'abord les cinq pylônes de cristal en tuant leurs gardiens ; sa prison tombe alors. Il téléporte des joueurs et invoque des yeux.", itIT = "Spegni prima i cinque piloni di cristallo uccidendone i guardiani; così cade la sua prigione. Teletrasporta i giocatori ed evoca occhi.", ptBR = "Desligue antes os cinco pilares de cristal matando os guardiões; assim a prisão dele cai. Ele teleporta jogadores e invoca olhos.", ruRU = "Сначала отключите пять кристальных пилонов, убив их стражей, — тогда падёт его темница. Он телепортирует игроков и призывает глаза.", koKR = "먼저 수호자를 처치해 수정 기둥 다섯 개를 끄면 감옥이 사라집니다. 플레이어를 순간이동시키고 눈을 소환합니다.", zhCN = "先击杀守护者关闭五座水晶塔，他的牢笼才会消失。他会传送玩家并召唤眼睛。", zhTW = "先擊殺守護者關閉五座水晶塔，他的牢籠才會消失。他會傳送玩家並召喚眼睛。",
  },
  [361] = { -- Prince Tortheldrin (Dire Maul)
    enUS = "Whirlwinds and counterspells: melee step back during the whirlwind, and casters be careful with long casts.",
    esES = "Hace torbellinos y contrahechizos: los de cuerpo a cuerpo se apartan durante el torbellino y los lanzadores cuidado con los hechizos largos.",
    deDE = "Wirbelwind und Gegenzauber: Nahkämpfer weichen beim Wirbelwind zurück, Zauberer vorsichtig mit langen Zaubern.", frFR = "Tourbillons et contresorts : la mêlée recule pendant le tourbillon, les lanceurs prudents avec les sorts longs.", itIT = "Turbini e controincantesimi: chi è in mischia arretri durante il turbine, gli incantatori attenti agli incantesimi lunghi.", ptBR = "Redemoinhos e contrafeitiços: quem está corpo a corpo recua no redemoinho, e conjuradores cuidado com magias longas.", ruRU = "Вихри и антимагия: бойцы ближнего боя отходят во время вихря, заклинатели осторожнее с долгими заклинаниями.", koKR = "소용돌이와 마법 차단을 씁니다. 소용돌이 동안 근접은 물러나고, 시전자는 긴 주문을 조심하세요.", zhCN = "会旋风斩和法术反制：旋风时近战后退，施法者注意长读条法术。", zhTW = "會旋風斬和法術反制：旋風時近戰後退，施法者注意長讀條法術。",
  },
  [362] = { -- Guard Mol'dar (Dire Maul)
    enUS = "Gordok guard: for a tribute run, leave him alive. The more guards alive when the king dies, the better the chest.",
    esES = "Guardia Gordok: en una partida de tributo, déjalo con vida. Cuantos más guardias vivos al morir el rey, mejor el cofre.",
    deDE = "Gordokwache: lasst ihn für einen Tributlauf am Leben. Je mehr Wachen beim Tod des Königs leben, desto besser die Truhe.", frFR = "Garde gordok : pour un tribut, laissez-le en vie. Plus il reste de gardes vivants à la mort du roi, meilleur est le coffre.", itIT = "Guardia Gordok: per un tributo lascialo in vita. Più guardie vive alla morte del re, migliore il forziere.", ptBR = "Guarda Gordok: num tributo, deixe-o vivo. Quanto mais guardas vivos quando o rei morrer, melhor o baú.", ruRU = "Страж гордоков: ради дани оставьте его в живых. Чем больше стражей живо при смерти короля, тем лучше сундук.", koKR = "고르독 경비병입니다. 공물 진행이라면 살려 두세요. 왕이 죽을 때 살아 있는 경비병이 많을수록 상자가 좋아집니다.", zhCN = "戈多克卫兵：打贡品时别杀他。国王死时活着的卫兵越多，宝箱越好。", zhTW = "戈多克衛兵：打貢品時別殺他。國王死時活著的衛兵越多，寶箱越好。",
  },
  [363] = { -- Stomper Kreeg (Dire Maul)
    enUS = "Gordok ogre: for a tribute run, leave him alive. The more guards alive when the king dies, the better the chest.",
    esES = "Ogro Gordok: en una partida de tributo, déjalo con vida. Cuantos más guardias vivos al morir el rey, mejor el cofre.",
    deDE = "Gordok-Oger: lasst ihn für einen Tributlauf am Leben. Je mehr Wachen beim Tod des Königs leben, desto besser die Truhe.", frFR = "Ogre gordok : pour un tribut, laissez-le en vie. Plus il reste de gardes vivants à la mort du roi, meilleur est le coffre.", itIT = "Ogre Gordok: per un tributo lascialo in vita. Più guardie vive alla morte del re, migliore il forziere.", ptBR = "Ogro Gordok: num tributo, deixe-o vivo. Quanto mais guardas vivos quando o rei morrer, melhor o baú.", ruRU = "Огр-гордок: ради дани оставьте его в живых. Чем больше стражей живо при смерти короля, тем лучше сундук.", koKR = "고르독 오우거입니다. 공물 진행이라면 살려 두세요. 왕이 죽을 때 살아 있는 경비병이 많을수록 상자가 좋아집니다.", zhCN = "戈多克食人魔：打贡品时别杀他。国王死时活着的卫兵越多，宝箱越好。", zhTW = "戈多克食人魔：打貢品時別殺他。國王死時活著的衛兵越多，寶箱越好。",
  },
  [364] = { -- Guard Fengus (Dire Maul)
    enUS = "Gordok guard: for a tribute run, leave him alive. The more guards alive when the king dies, the better the chest.",
    esES = "Guardia Gordok: en una partida de tributo, déjalo con vida. Cuantos más guardias vivos al morir el rey, mejor el cofre.",
    deDE = "Gordokwache: lasst ihn für einen Tributlauf am Leben. Je mehr Wachen beim Tod des Königs leben, desto besser die Truhe.", frFR = "Garde gordok : pour un tribut, laissez-le en vie. Plus il reste de gardes vivants à la mort du roi, meilleur est le coffre.", itIT = "Guardia Gordok: per un tributo lascialo in vita. Più guardie vive alla morte del re, migliore il forziere.", ptBR = "Guarda Gordok: num tributo, deixe-o vivo. Quanto mais guardas vivos quando o rei morrer, melhor o baú.", ruRU = "Страж гордоков: ради дани оставьте его в живых. Чем больше стражей живо при смерти короля, тем лучше сундук.", koKR = "고르독 경비병입니다. 공물 진행이라면 살려 두세요. 왕이 죽을 때 살아 있는 경비병이 많을수록 상자가 좋아집니다.", zhCN = "戈多克卫兵：打贡品时别杀他。国王死时活着的卫兵越多，宝箱越好。", zhTW = "戈多克衛兵：打貢品時別殺他。國王死時活著的衛兵越多，寶箱越好。",
  },
  [365] = { -- Guard Slip'kik (Dire Maul)
    enUS = "Gordok guard: for a tribute run, leave him alive. The more guards alive when the king dies, the better the chest.",
    esES = "Guardia Gordok: en una partida de tributo, déjalo con vida. Cuantos más guardias vivos al morir el rey, mejor el cofre.",
    deDE = "Gordokwache: lasst ihn für einen Tributlauf am Leben. Je mehr Wachen beim Tod des Königs leben, desto besser die Truhe.", frFR = "Garde gordok : pour un tribut, laissez-le en vie. Plus il reste de gardes vivants à la mort du roi, meilleur est le coffre.", itIT = "Guardia Gordok: per un tributo lascialo in vita. Più guardie vive alla morte del re, migliore il forziere.", ptBR = "Guarda Gordok: num tributo, deixe-o vivo. Quanto mais guardas vivos quando o rei morrer, melhor o baú.", ruRU = "Страж гордоков: ради дани оставьте его в живых. Чем больше стражей живо при смерти короля, тем лучше сундук.", koKR = "고르독 경비병입니다. 공물 진행이라면 살려 두세요. 왕이 죽을 때 살아 있는 경비병이 많을수록 상자가 좋아집니다.", zhCN = "戈多克卫兵：打贡品时别杀他。国王死时活着的卫兵越多，宝箱越好。", zhTW = "戈多克衛兵：打貢品時別殺他。國王死時活著的衛兵越多，寶箱越好。",
  },
  [366] = { -- Captain Kromcrush (Dire Maul)
    enUS = "Calls guards to help him when fought. For a tribute run, leave him alive for a better chest.",
    esES = "Llama a guardias en su ayuda al combatirlo. En una partida de tributo, déjalo con vida para un cofre mejor.",
    deDE = "Ruft im Kampf Wachen zu Hilfe. Lasst ihn für einen Tributlauf am Leben, das verbessert die Truhe.", frFR = "Appelle des gardes à l'aide quand on l'attaque. Pour un tribut, laissez-le en vie pour un meilleur coffre.", itIT = "Chiama guardie in aiuto quando lo si affronta. Per un tributo lascialo in vita per un forziere migliore.", ptBR = "Chama guardas para ajudar quando enfrentado. Num tributo, deixe-o vivo para um baú melhor.", ruRU = "В бою зовёт стражей на помощь. Ради дани оставьте его в живых — сундук будет лучше.", koKR = "싸우면 경비병을 불러옵니다. 공물 진행이라면 더 좋은 상자를 위해 살려 두세요.", zhCN = "交战时会呼叫卫兵支援。打贡品时别杀他，宝箱会更好。", zhTW = "交戰時會呼叫衛兵支援。打貢品時別殺他，寶箱會更好。",
  },
  [367] = { -- Cho'Rush the Observer (Dire Maul)
    enUS = "Fights beside King Gordok. Kill only the king, and Cho'Rush stops fighting and names you the new king.",
    esES = "Pelea junto al Rey Gordok. Mata solo al rey y Cho'Rush dejará de luchar y te nombrará nuevo rey.",
    deDE = "Kämpft an der Seite von König Gordok. Tötet nur den König, dann hört Cho'Rush auf zu kämpfen und ernennt euch zum neuen König.", frFR = "Combat aux côtés du roi Gordok. Ne tuez que le roi : Cho'Rush cesse alors le combat et vous nomme nouveau roi.", itIT = "Combatte accanto a Re Gordok. Uccidi solo il re e Cho'Rush smetterà di combattere nominandoti nuovo re.", ptBR = "Luta ao lado do Rei Gordok. Mate só o rei e Cho'Rush para de lutar e te nomeia o novo rei.", ruRU = "Сражается рядом с королём Гордоком. Убейте только короля — Чо'Раш прекратит бой и объявит вас новым королём.", koKR = "고르독 왕 옆에서 싸웁니다. 왕만 처치하면 초루쉬가 싸움을 멈추고 당신을 새 왕으로 선포합니다.", zhCN = "和戈多克大王并肩作战。只击杀大王，克鲁什就会停手并宣布你为新国王。", zhTW = "和戈多克大王並肩作戰。只擊殺大王，克魯什就會停手並宣布你為新國王。",
  },
  [368] = { -- King Gordok (Dire Maul)
    enUS = "Kill him while Cho'Rush is still standing to become king and get the tribute. He hits very hard: keep the tank healed.",
    esES = "Mátalo con Cho'Rush aún en pie para ser rey y conseguir el tributo. Pega muy fuerte: mantén curado al tanque.",
    deDE = "Tötet ihn, solange Cho'Rush noch steht, um König zu werden und den Tribut zu erhalten. Er schlägt sehr hart: heilt den Tank.", frFR = "Tuez-le tant que Cho'Rush est debout pour devenir roi et obtenir le tribut. Il frappe très fort : gardez le tank soigné.", itIT = "Uccidilo mentre Cho'Rush è ancora in piedi per diventare re e ottenere il tributo. Colpisce molto forte: tieni curato il tank.", ptBR = "Mate-o enquanto Cho'Rush ainda está de pé para virar rei e pegar o tributo. Ele bate muito forte: mantenha o tanque curado.", ruRU = "Убейте его, пока Чо'Раш жив, чтобы стать королём и получить дань. Бьёт очень сильно: держите танка в здоровье.", koKR = "초루쉬가 살아 있을 때 처치해야 왕이 되어 공물을 받습니다. 매우 강하게 때리니 방어 전담을 치유하세요.", zhCN = "趁克鲁什还活着时击杀他，即可成为国王并获得贡品。他攻击极重，保持坦克血量。", zhTW = "趁克魯什還活著時擊殺他，即可成為國王並獲得貢品。他攻擊極重，保持坦克血量。",
  },
  [2793] = { -- Lord Hel'nurath (Dire Maul)
    enUS = "Demon lord tied to a warlock ritual in Dire Maul: he only appears when summoned, otherwise he isn't here.",
    esES = "Señor demoníaco ligado a un ritual de brujo en La Masacre: solo aparece si se le invoca; si no, no está.",
    deDE = "Dämonenfürst, der an ein Hexenmeisterritual im Düsterbruch gebunden ist: er erscheint nur, wenn er beschworen wird.", frFR = "Seigneur démon lié à un rituel de démoniste à Hache-Tripes : il n'apparaît que s'il est invoqué.", itIT = "Signore demoniaco legato a un rituale da stregone a Maglio Infausto: compare solo se evocato, altrimenti non c'è.", ptBR = "Senhor demoníaco ligado a um ritual de bruxo em Gládio Cruel: só aparece se for invocado, senão não está lá.", ruRU = "Повелитель демонов, связанный с ритуалом чернокнижников в Забытом Городе: появляется только при призыве.", koKR = "혈투의 전장에서 흑마법사 의식과 관련된 악마 군주입니다. 소환해야만 나타납니다.", zhCN = "与厄运之槌中术士仪式相关的恶魔领主，只有被召唤时才会出现。", zhTW = "與厄運之槌中術士儀式相關的惡魔領主，只有被召喚時才會出現。",
  },
  [2794] = { -- Tsu'zee (Dire Maul)
    enUS = "Rare enemy that doesn't always appear: optional, tank her away from other packs and burn her down.",
    esES = "Enemigo raro que no siempre aparece: opcional, tanquéala lejos de otros grupos y acaba con ella.",
    deDE = "Seltener Gegner, der nicht immer erscheint: optional, tankt sie abseits anderer Gruppen und erledigt sie.", frFR = "Ennemie rare qui n'apparaît pas toujours : facultative, tankez-la loin des autres groupes et abattez-la.", itIT = "Nemica rara che non sempre compare: facoltativa, tankala lontano da altri gruppi e abbattila.", ptBR = "Inimiga rara que nem sempre aparece: opcional, tanque-a longe de outros grupos e derrube-a.", ruRU = "Редкий противник, появляется не всегда: необязателен, танкуйте вдали от других групп и добивайте.", koKR = "항상 나타나지는 않는 희귀 적입니다. 선택 사항이니 다른 무리와 떨어진 곳에서 처치하세요.", zhCN = "不一定出现的稀有敌人，可选，拉离其他怪群后击杀。", zhTW = "不一定出現的稀有敵人，可選，拉離其他怪群後擊殺。",
  },
  -- Blackwing Lair
  [610] = { -- Razorgore the Untamed (Blackwing Lair)
    enUS = "One player controls him through the orb to destroy every egg while the raid holds off the adds; then fight him with a tank.",
    esES = "Un jugador lo controla con el orbe para destruir todos los huevos mientras la banda aguanta a los añadidos; luego se le tanquea.",
    deDE = "Ein Spieler steuert ihn über die Kugel, um alle Eier zu zerstören, während der Schlachtzug die Gegner aufhält; danach wird er getankt.", frFR = "Un joueur le contrôle via l'orbe pour détruire tous les œufs pendant que le raid retient les renforts ; ensuite on le tanke.", itIT = "Un giocatore lo controlla con il globo per distruggere tutte le uova mentre l'incursione trattiene i rinforzi; poi si tanka.", ptBR = "Um jogador o controla pelo orbe para destruir todos os ovos enquanto a raide segura os adicionais; depois ele é tanqueado.", ruRU = "Один игрок управляет им через сферу и уничтожает все яйца, пока рейд сдерживает помощников; затем его танкуют.", koKR = "한 명이 보주로 그를 조종해 알을 모두 부수는 동안 공격대는 추가 적을 막습니다. 그 뒤 방어 전담이 그를 맡습니다.", zhCN = "一名玩家通过宝珠控制他摧毁所有龙蛋，团队挡住小怪；之后由坦克坦住他作战。", zhTW = "一名玩家透過寶珠控制他摧毀所有龍蛋，團隊擋住小怪；之後由坦克坦住他作戰。",
  },
  [611] = { -- Vaelastrasz the Corrupt (Blackwing Lair)
    enUS = "Players hit by burning adrenaline must run away from the raid before it kills them. Tanks rotate when it lands on them.",
    esES = "Quien reciba la adrenalina ardiente debe alejarse de la banda antes de que lo mate. Los tanques se turnan cuando les toca.",
    deDE = "Spieler mit Brennendem Adrenalin laufen vom Schlachtzug weg, bevor es sie tötet. Tanks wechseln, wenn es sie trifft.", frFR = "Les joueurs touchés par l'adrénaline brûlante s'éloignent du raid avant qu'elle les tue. Les tanks tournent quand elle les vise.", itIT = "Chi riceve l'adrenalina ardente deve allontanarsi dall'incursione prima che lo uccida. I tank si alternano quando colpisce loro.", ptBR = "Quem pegar a adrenalina ardente deve se afastar da raide antes de morrer. Os tanques revezam quando ela cai neles.", ruRU = "Игроки с горящим адреналином должны отбежать от рейда, пока он их не убил. Танки меняются, когда он попадает на них.", koKR = "불타는 아드레날린에 걸리면 죽기 전에 공격대에서 멀어지세요. 방어 전담에게 걸리면 교대합니다.", zhCN = "中了燃烧刺激的玩家要在死亡前远离团队。坦克中了就轮换。", zhTW = "中了燃燒刺激的玩家要在死亡前遠離團隊。坦克中了就輪換。",
  },
  [612] = { -- Broodlord Lashlayer (Blackwing Lair)
    enUS = "His mortal strike cuts the tank's healing: heal hard and keep a second tank ready. Turn off the suppression devices on the way.",
    esES = "Su golpe mortal reduce la sanación del tanque: cura fuerte y ten un segundo tanque listo. Desactiva los dispositivos de supresión de camino.",
    deDE = "Sein Tödlicher Stoß senkt die Heilung auf dem Tank: heilt kräftig und haltet einen zweiten Tank bereit. Schaltet unterwegs die Unterdrückungsgeräte ab.", frFR = "Sa frappe mortelle réduit les soins sur le tank : soignez fort et gardez un second tank prêt. Désactivez les dispositifs de suppression en chemin.", itIT = "Il suo colpo mortale riduce le cure sul tank: cura molto e tieni pronto un secondo tank. Disattiva i dispositivi di soppressione lungo la strada.", ptBR = "O golpe mortal reduz a cura no tanque: cure forte e deixe um segundo tanque pronto. Desligue os dispositivos de supressão no caminho.", ruRU = "Его смертельный удар снижает исцеление танка: лечите усиленно и держите второго танка. По пути отключите подавители.", koKR = "죽음의 일격이 방어 전담의 치유를 줄입니다. 집중 치유하고 보조 방어 전담을 준비하세요. 오는 길에 억제 장치를 끄세요.", zhCN = "他的致死打击会降低坦克受到的治疗，加强治疗并准备第二坦克。途中关闭压制装置。", zhTW = "他的致死打擊會降低坦克受到的治療，加強治療並準備第二坦克。途中關閉壓制裝置。",
  },
  [613] = { -- Firemaw (Blackwing Lair)
    enUS = "His flame buffet stacks on everyone in sight: break line of sight to let it fall off. His wing buffet lowers the tank's threat.",
    esES = "Su embate de llamas se acumula en todos los que lo ven: rompe la línea de visión para que se quite. Su bofetón de ala reduce la amenaza del tanque.",
    deDE = "Sein Flammenpuffer stapelt sich auf allen in Sichtweite: unterbrecht die Sichtlinie, damit er abklingt. Sein Flügelstoß senkt die Bedrohung des Tanks.", frFR = "Sa rafale de flammes se cumule sur tous ceux qui le voient : coupez la ligne de vue pour la faire tomber. Sa frappe des ailes réduit la menace du tank.", itIT = "La sua raffica di fiamme si accumula su chiunque lo veda: interrompi la linea di vista per farla scadere. Il colpo d'ala riduce la minaccia del tank.", ptBR = "A rajada de chamas acumula em todos que o veem: quebre a linha de visão para ela sumir. O golpe de asa reduz a ameaça do tanque.", ruRU = "Его огненный удар накапливается на всех в поле зрения: уходите из видимости, чтобы он спал. Удар крыльями снижает угрозу танка.", koKR = "화염 강타가 시야 안의 모두에게 중첩됩니다. 시야를 끊어 사라지게 하세요. 날개 강타는 방어 전담의 위협을 낮춥니다.", zhCN = "烈焰打击会在视野内所有人身上叠加，躲出视线让它消退。他的龙翼打击会降低坦克的仇恨。", zhTW = "烈焰打擊會在視野內所有人身上疊加，躲出視線讓它消退。他的龍翼打擊會降低坦克的仇恨。",
  },
  [614] = { -- Ebonroc (Blackwing Lair)
    enUS = "His shadow mark makes him heal whenever he hits that tank: taunt him onto a second tank while it lasts.",
    esES = "Su marca de sombra hace que se cure cada vez que golpea a ese tanque: que otro tanque lo provoque mientras dure.",
    deDE = "Sein Schattenmal lässt ihn heilen, wann immer er diesen Tank trifft: ein zweiter Tank spottet ihn, solange es anhält.", frFR = "Sa marque d'ombre le soigne chaque fois qu'il frappe ce tank : un second tank le provoque tant qu'elle dure.", itIT = "Il suo marchio d'ombra lo cura ogni volta che colpisce quel tank: un secondo tank lo provochi finché dura.", ptBR = "A marca sombria o cura sempre que ele acerta aquele tanque: um segundo tanque o provoca enquanto durar.", ruRU = "Его теневая метка лечит его при каждом ударе по этому танку: пусть второй танк переагрит его, пока она висит.", koKR = "그림자 표식이 걸린 방어 전담을 때릴 때마다 치유됩니다. 지속되는 동안 다른 방어 전담이 도발하세요.", zhCN = "暗影印记让他每次攻击该坦克都会回血，印记持续期间由第二名坦克嘲讽接手。", zhTW = "暗影印記讓他每次攻擊該坦克都會回血，印記持續期間由第二名坦克嘲諷接手。",
  },
  [615] = { -- Flamegor (Blackwing Lair)
    enUS = "Goes into a frenzy: hunters must tranquilize him. Tank him facing away from the raid.",
    esES = "Entra en frenesí: los cazadores deben tranquilizarlo. Tanquéalo mirando lejos de la banda.",
    deDE = "Wird rasend: Jäger müssen ihn beruhigen. Tankt ihn vom Schlachtzug abgewandt.", frFR = "Entre en frénésie : les chasseurs doivent le tranquilliser. Tankez-le tourné à l'opposé du raid.", itIT = "Va in frenesia: i cacciatori devono tranquillizzarlo. Tankalo rivolto lontano dall'incursione.", ptBR = "Entra em frenesi: caçadores devem tranquilizá-lo. Tanque-o virado para longe da raide.", ruRU = "Впадает в бешенство: охотники должны его усмирять. Разверните его от рейда.", koKR = "광란에 빠지니 사냥꾼이 평정의 사격을 써야 합니다. 공격대 반대쪽을 보게 하세요.", zhCN = "会进入狂乱，猎人必须宁神射击。让他背对团队。", zhTW = "會進入狂亂，獵人必須寧神射擊。讓他背對團隊。",
  },
  [616] = { -- Chromaggus (Blackwing Lair)
    enUS = "Hide behind the pillars from his breaths, and cure the brood afflictions; the bronze one needs Hourglass Sand.",
    esES = "Escóndete tras los pilares para evitar sus alientos y cura las aflicciones de linaje; la de bronce necesita Arena de reloj.",
    deDE = "Versteckt euch vor seinem Atem hinter den Säulen und entfernt die Brutgebrechen; das bronzene braucht Stundenglassand.", frFR = "Cachez-vous derrière les piliers face à ses souffles et soignez les afflictions ; celle de bronze demande du Sable de sablier.", itIT = "Nasconditi dietro i pilastri dai suoi soffi e cura le afflizioni della progenie; quella di bronzo richiede Sabbia di Clessidra.", ptBR = "Esconda-se atrás dos pilares dos sopros e cure as aflições da prole; a de bronze precisa de Areia de Ampulheta.", ruRU = "Прячьтесь от дыханий за колоннами и снимайте недуги стаи; бронзовый требует песка из песочных часов.", koKR = "숨결은 기둥 뒤에 숨어 피하고 혈통의 고통을 해제하세요. 청동은 모래시계 모래가 필요합니다.", zhCN = "躲在柱子后面避开他的吐息，并驱散龙血之痛；青铜色的需要沙漏沙。", zhTW = "躲在柱子後面避開他的吐息，並驅散龍血之痛；青銅色的需要沙漏沙。",
  },
  [617] = { -- Nefarian (Blackwing Lair)
    enUS = "First kill the drakonids at both sides. His class calls change how your class must play; near the end, the dead drakonids rise.",
    esES = "Primero mata a los dracónidos de ambos lados. Sus llamadas de clase cambian cómo debe jugar tu clase; al final se levantan los dracónidos muertos.",
    deDE = "Tötet zuerst die Drakoniden auf beiden Seiten. Seine Klassenrufe ändern, wie eure Klasse spielen muss; gegen Ende erheben sich die toten Drakoniden.", frFR = "Tuez d'abord les drakônides des deux côtés. Ses appels de classe changent votre façon de jouer ; vers la fin, les drakônides morts se relèvent.", itIT = "Prima uccidi i dragonidi ai due lati. I suoi richiami di classe cambiano come deve giocare la tua classe; verso la fine i dragonidi morti si rialzano.", ptBR = "Primeiro mate os dracônidas dos dois lados. Os chamados de classe mudam como sua classe deve jogar; perto do fim, os dracônidas mortos se levantam.", ruRU = "Сначала убейте драконидов с обеих сторон. Его вызовы классов меняют, как должен играть ваш класс; под конец мёртвые дракониды восстают.", koKR = "먼저 양쪽의 용혈족을 처치하세요. 직업 호출이 직업별 플레이를 바꾸며, 막바지엔 죽은 용혈족이 되살아납니다.", zhCN = "先击杀两侧的龙兽。他的职业点名会改变你职业的玩法；接近尾声时死去的龙兽会复活。", zhTW = "先擊殺兩側的龍獸。他的職業點名會改變你職業的玩法；接近尾聲時死去的龍獸會復活。",
  },
  -- Ruins of Ahn'Qiraj
  [718] = { -- Kurinnaxx (Ruins of Ahn'Qiraj)
    enUS = "His wound stacks on the tank, so tanks swap. Move out of the sand traps that open under players.",
    esES = "Su herida se acumula en el tanque, así que los tanques se turnan. Sal de las trampas de arena que se abren bajo los jugadores.",
    deDE = "Seine Wunde stapelt sich auf dem Tank, also wechseln die Tanks. Geht aus den Sandfallen, die sich unter Spielern öffnen.", frFR = "Sa blessure se cumule sur le tank, donc les tanks alternent. Sortez des pièges de sable qui s'ouvrent sous les joueurs.", itIT = "La sua ferita si accumula sul tank, quindi i tank si alternano. Esci dalle trappole di sabbia che si aprono sotto i giocatori.", ptBR = "O ferimento acumula no tanque, então os tanques revezam. Saia das armadilhas de areia que abrem sob os jogadores.", ruRU = "Его рана накапливается на танке — танки меняются. Выходите из песчаных ловушек, открывающихся под игроками.", koKR = "상처가 방어 전담에게 중첩되니 교대하세요. 플레이어 발밑에 열리는 모래 함정에서 벗어나세요.", zhCN = "他的伤口会在坦克身上叠加，坦克需要轮换。离开在玩家脚下出现的流沙陷阱。", zhTW = "他的傷口會在坦克身上疊加，坦克需要輪換。離開在玩家腳下出現的流沙陷阱。",
  },
  [719] = { -- General Rajaxx (Ruins of Ahn'Qiraj)
    enUS = "Waves of qiraji come before the general himself: hold them off and keep Lieutenant General Andorov alive if you can.",
    esES = "Antes del general llegan oleadas de qiraji: contenlas y mantén con vida al teniente general Andorov si puedes.",
    deDE = "Vor dem General selbst kommen Wellen von Qiraji: haltet sie auf und haltet Generalleutnant Andorov am Leben, wenn möglich.", frFR = "Des vagues de qiraji précèdent le général : retenez-les et gardez le lieutenant général Andorov en vie si possible.", itIT = "Prima del generale arrivano ondate di qiraji: contenetele e tenete in vita il tenente generale Andorov se potete.", ptBR = "Ondas de qiraji vêm antes do general: segure-as e mantenha o tenente-general Andorov vivo se puder.", ruRU = "Перед самим генералом идут волны киражи: сдерживайте их и по возможности сохраните жизнь генерал-лейтенанту Андорову.", koKR = "장군에 앞서 퀴라지 무리가 몰려옵니다. 막아 내고 가능하면 부사령관 안도로브를 살려 두세요.", zhCN = "将军本人出现前会先来几波其拉虫人，挡住它们，并尽量让安多洛夫中将活着。", zhTW = "將軍本人出現前會先來幾波其拉蟲人，擋住牠們，並盡量讓安多洛夫中將活著。",
  },
  [720] = { -- Moam (Ruins of Ahn'Qiraj)
    enUS = "Drain his mana before it fills up, or he blasts the raid. When he turns to stone, kill the mana fiends he summons.",
    esES = "Drénale el maná antes de que se llene o dañará a toda la banda. Cuando se vuelva de piedra, mata a los demonios de maná que invoca.",
    deDE = "Entzieht ihm Mana, bevor es voll ist, sonst trifft er den ganzen Schlachtzug. Wird er zu Stein, tötet die Manageister, die er beschwört.", frFR = "Drainez son mana avant qu'il soit plein, sinon il frappe tout le raid. Quand il se pétrifie, tuez les démons de mana qu'il invoque.", itIT = "Prosciuga il suo mana prima che si riempia, o colpirà tutta l'incursione. Quando diventa pietra, uccidi i demoni di mana che evoca.", ptBR = "Drene a mana dele antes que encha, ou ele atinge a raide inteira. Quando virar pedra, mate os demônios de mana que invoca.", ruRU = "Высасывайте его ману, пока она не заполнилась, иначе он ударит по всему рейду. Когда он окаменеет, убивайте призванных духов маны.", koKR = "마나가 가득 차기 전에 흡수하세요. 그렇지 않으면 공격대 전체를 공격합니다. 돌로 변하면 소환된 마나 악마를 처치하세요.", zhCN = "在他法力满之前吸掉，否则会对全团造成伤害。他石化时击杀召唤出的法力恶魔。", zhTW = "在他法力滿之前吸掉，否則會對全團造成傷害。他石化時擊殺召喚出的法力惡魔。",
  },
  [721] = { -- Buru the Gorger (Ruins of Ahn'Qiraj)
    enUS = "He fixates on one player: that player leads him over the eggs, which are broken to hurt him. At low health, burn him.",
    esES = "Se fija en un jugador: ese jugador lo lleva sobre los huevos, que se rompen para dañarlo. Con poca salud, acaba con él.",
    deDE = "Er fixiert einen Spieler: dieser führt ihn über die Eier, die zerstört werden, um ihn zu verletzen. Bei wenig Gesundheit: alles auf ihn.", frFR = "Il fixe un joueur : celui-ci l'emmène sur les œufs, qu'on brise pour le blesser. À faible vie, tout sur lui.", itIT = "Si fissa su un giocatore: quel giocatore lo porta sulle uova, che si rompono per ferirlo. Con poca salute, abbattilo.", ptBR = "Ele se fixa num jogador: esse jogador o leva até os ovos, que são quebrados para feri-lo. Com pouca vida, derrube-o.", ruRU = "Он преследует одного игрока: тот ведёт его к яйцам, которые разбивают, чтобы ранить его. На низком здоровье — добивайте.", koKR = "한 명을 노립니다. 그 플레이어가 그를 알 위로 끌고 가고, 알을 깨서 피해를 줍니다. 생명력이 낮으면 집중 공격하세요.", zhCN = "他会盯住一名玩家，该玩家把他引到虫卵上，打破虫卵来伤害他。低血量时全力输出。", zhTW = "他會盯住一名玩家，該玩家把他引到蟲卵上，打破蟲卵來傷害他。低血量時全力輸出。",
  },
  [722] = { -- Ayamiss the Hunter (Ruins of Ahn'Qiraj)
    enUS = "First she flies, so ranged damage carries. Kill the larvae before they reach the paralyzed player on the altar.",
    esES = "Primero vuela, así que el daño a distancia manda. Mata a las larvas antes de que lleguen al jugador paralizado en el altar.",
    deDE = "Zuerst fliegt sie, also zählt Fernkampfschaden. Tötet die Larven, bevor sie den gelähmten Spieler auf dem Altar erreichen.", frFR = "D'abord elle vole, les dégâts à distance comptent. Tuez les larves avant qu'elles atteignent le joueur paralysé sur l'autel.", itIT = "All'inizio vola, quindi conta il danno a distanza. Uccidi le larve prima che raggiungano il giocatore paralizzato sull'altare.", ptBR = "Primeiro ela voa, então o dano à distância é o que conta. Mate as larvas antes que alcancem o jogador paralisado no altar.", ruRU = "Сначала она летает — важен дальний урон. Убивайте личинок, пока они не добрались до парализованного игрока на алтаре.", koKR = "처음엔 날아다니니 원거리 공격이 중요합니다. 유충이 제단 위 마비된 플레이어에게 닿기 전에 처치하세요.", zhCN = "她一开始在空中，主要靠远程输出。在幼虫爬到祭坛上被麻痹的玩家之前击杀它们。", zhTW = "她一開始在空中，主要靠遠程輸出。在幼蟲爬到祭壇上被麻痺的玩家之前擊殺牠們。",
  },
  [723] = { -- Ossirian the Unscarred (Ruins of Ahn'Qiraj)
    enUS = "Lead him to the crystals around the room: each one ends his supreme mode and gives him a weakness. Avoid the tornadoes.",
    esES = "Llévalo a los cristales de la sala: cada uno acaba con su modo supremo y le da un punto débil. Evita los tornados.",
    deDE = "Führt ihn zu den Kristallen im Raum: jeder beendet seinen Übermachtmodus und gibt ihm eine Schwäche. Meidet die Tornados.", frFR = "Menez-le aux cristaux de la salle : chacun met fin à son mode suprême et lui donne une faiblesse. Évitez les tornades.", itIT = "Portalo ai cristalli della sala: ognuno pone fine alla sua modalità suprema e gli dà una debolezza. Evita i tornado.", ptBR = "Leve-o aos cristais da sala: cada um encerra o modo supremo e lhe dá uma fraqueza. Evite os tornados.", ruRU = "Водите его к кристаллам в зале: каждый снимает его превосходство и даёт уязвимость. Избегайте смерчей.", koKR = "방 안의 수정으로 그를 끌고 가세요. 수정마다 최강 상태를 끝내고 약점을 줍니다. 회오리바람을 피하세요.", zhCN = "把他引到房间里的水晶旁，每个水晶都会解除他的无敌状态并赋予他一个弱点。避开龙卷风。", zhTW = "把他引到房間裡的水晶旁，每個水晶都會解除他的無敵狀態並賦予他一個弱點。避開龍捲風。",
  },
  -- Temple of Ahn'Qiraj
  [709] = { -- The Prophet Skeram (Temple of Ahn'Qiraj)
    enUS = "Splits into copies at set health levels; find and kill the real one. Interrupt his arcane explosion and control mind-controlled players.",
    esES = "Se divide en copias a ciertos niveles de salud; encuentra y mata al real. Interrumpe su explosión arcana y controla a los jugadores dominados.",
    deDE = "Teilt sich bei bestimmten Gesundheitswerten in Kopien; findet und tötet den echten. Unterbrecht seine Arkane Explosion und kontrolliert übernommene Spieler.", frFR = "Se divise en copies à certains seuils ; trouvez et tuez le vrai. Interrompez son explosion des arcanes et contrôlez les joueurs dominés.", itIT = "Si divide in copie a certe soglie di salute; trova e uccidi quello vero. Interrompi la sua esplosione arcana e controlla i giocatori dominati.", ptBR = "Divide-se em cópias em certos níveis de vida; ache e mate o verdadeiro. Interrompa a explosão arcana e controle os jogadores dominados.", ruRU = "На определённом здоровье делится на копии; найдите и убейте настоящего. Прерывайте чародейский взрыв и обездвиживайте подчинённых игроков.", koKR = "일정 생명력마다 분신을 만듭니다. 진짜를 찾아 처치하세요. 비전 폭발을 차단하고 정신 지배된 플레이어를 묶으세요.", zhCN = "血量到一定程度会分身，找出真身击杀。打断他的魔爆术，控制被精神控制的玩家。", zhTW = "血量到一定程度會分身，找出真身擊殺。打斷他的魔爆術，控制被精神控制的玩家。",
  },
  [710] = { -- Silithid Royalty (Temple of Ahn'Qiraj)
    enUS = "Three bugs fight together and the last one alive gets much stronger, so choose the kill order with care.",
    esES = "Tres insectos luchan juntos y el último en quedar vivo se vuelve mucho más fuerte, así que elige bien el orden.",
    deDE = "Drei Käfer kämpfen zusammen, und der letzte Überlebende wird viel stärker: wählt die Reihenfolge mit Bedacht.", frFR = "Trois insectes combattent ensemble et le dernier en vie devient bien plus fort : choisissez l'ordre avec soin.", itIT = "Tre insetti combattono insieme e l'ultimo rimasto in vita diventa molto più forte: scegli con cura l'ordine.", ptBR = "Três insetos lutam juntos e o último vivo fica muito mais forte, então escolha bem a ordem.", ruRU = "Три жука сражаются вместе, а последний выживший сильно крепнет — продумайте порядок убийства.", koKR = "벌레 셋이 함께 싸우며 마지막 남은 하나가 훨씬 강해지니 처치 순서를 신중히 정하세요.", zhCN = "三只虫子一起战斗，最后活着的会变得强很多，谨慎选择击杀顺序。", zhTW = "三隻蟲子一起戰鬥，最後活著的會變得強很多，謹慎選擇擊殺順序。",
  },
  [711] = { -- Battleguard Sartura (Temple of Ahn'Qiraj)
    enUS = "She and her royal guards whirlwind around the room: stun the guards when they spin and keep healers out of reach.",
    esES = "Ella y sus guardias reales giran en torbellino por la sala: aturde a los guardias cuando giren y que los sanadores no estén a su alcance.",
    deDE = "Sie und ihre königlichen Wachen wirbeln durch den Raum: betäubt die Wachen beim Wirbeln und haltet Heiler außer Reichweite.", frFR = "Elle et ses gardes royaux tourbillonnent dans la salle : étourdissez les gardes quand ils tournent et gardez les soigneurs hors de portée.", itIT = "Lei e le sue guardie reali girano in turbine per la sala: stordisci le guardie quando girano e tieni i guaritori lontani.", ptBR = "Ela e os guardas reais giram em redemoinho pela sala: atordoe os guardas quando girarem e mantenha os curadores longe.", ruRU = "Она и королевская стража крутятся вихрем по залу: оглушайте стражей во время вихря и держите лекарей подальше.", koKR = "그녀와 왕실 경비병이 소용돌이를 일으키며 돌아다닙니다. 회전할 때 경비병을 기절시키고 치유사는 거리를 두세요.", zhCN = "她和皇家卫兵会在房间里旋风斩，卫兵旋转时击晕他们，治疗保持距离。", zhTW = "她和皇家衛兵會在房間裡旋風斬，衛兵旋轉時擊暈他們，治療保持距離。",
  },
  [712] = { -- Fankriss the Unyielding (Temple of Ahn'Qiraj)
    enUS = "His wound stacks on the tank, so tanks swap. Kill the worms he spawns before they reach the raid.",
    esES = "Su herida se acumula en el tanque, así que los tanques se turnan. Mata a los gusanos que genera antes de que alcancen a la banda.",
    deDE = "Seine Wunde stapelt sich auf dem Tank, also wechseln die Tanks. Tötet die Würmer, die er erzeugt, bevor sie den Schlachtzug erreichen.", frFR = "Sa blessure se cumule sur le tank, donc les tanks alternent. Tuez les vers qu'il fait apparaître avant qu'ils atteignent le raid.", itIT = "La sua ferita si accumula sul tank, quindi i tank si alternano. Uccidi i vermi che genera prima che raggiungano l'incursione.", ptBR = "O ferimento acumula no tanque, então os tanques revezam. Mate os vermes que ele gera antes que alcancem a raide.", ruRU = "Его рана накапливается на танке — танки меняются. Убивайте призванных червей, пока они не дошли до рейда.", koKR = "상처가 방어 전담에게 중첩되니 교대하세요. 그가 부르는 벌레가 공격대에 닿기 전에 처치하세요.", zhCN = "他的伤口会在坦克身上叠加，坦克需要轮换。在他召出的虫子冲到团队前击杀它们。", zhTW = "他的傷口會在坦克身上疊加，坦克需要輪換。在他召出的蟲子衝到團隊前擊殺牠們。",
  },
  [713] = { -- Viscidus (Temple of Ahn'Qiraj)
    enUS = "Freeze him with frost attacks, then shatter him with melee hits. Kill the globs before they slither back to him.",
    esES = "Congélalo con ataques de escarcha y luego hazlo añicos cuerpo a cuerpo. Mata los glóbulos antes de que vuelvan reptando hasta él.",
    deDE = "Friert ihn mit Frostangriffen ein und zerschlagt ihn dann im Nahkampf. Tötet die Klumpen, bevor sie zu ihm zurückkriechen.", frFR = "Gelez-le avec des attaques de givre, puis brisez-le au corps à corps. Tuez les globules avant qu'ils rampent jusqu'à lui.", itIT = "Congelalo con attacchi di gelo, poi frantumalo in mischia. Uccidi i globuli prima che striscino di nuovo da lui.", ptBR = "Congele-o com ataques de gelo e depois despedace-o corpo a corpo. Mate os glóbulos antes que rastejem de volta a ele.", ruRU = "Заморозьте его ледяными атаками, затем разбейте ударами ближнего боя. Убивайте сгустки, пока они не доползли обратно.", koKR = "냉기 공격으로 얼린 뒤 근접 공격으로 산산조각 내세요. 작은 덩어리가 그에게 돌아가기 전에 처치하세요.", zhCN = "用冰霜攻击冻住他，再用近战击碎。在小软泥爬回他身边之前击杀它们。", zhTW = "用冰霜攻擊凍住他，再用近戰擊碎。在小軟泥爬回他身邊之前擊殺牠們。",
  },
  [714] = { -- Princess Huhuran (Temple of Ahn'Qiraj)
    enUS = "Hunters tranquilize her frenzy. Near the end she goes berserk: stack nature resistance and burn her as fast as possible.",
    esES = "Los cazadores le quitan el frenesí con disparo tranquilizante. Al final entra en rabia: lleva resistencia a la naturaleza y acaba con ella cuanto antes.",
    deDE = "Jäger beruhigen ihre Raserei. Gegen Ende wird sie berserkerhaft: Naturwiderstand stapeln und sie so schnell wie möglich töten.", frFR = "Les chasseurs tranquillisent sa frénésie. Vers la fin elle devient berserk : cumulez la résistance à la nature et tuez-la au plus vite.", itIT = "I cacciatori tranquillizzano la sua frenesia. Verso la fine va in furia: accumula resistenza alla natura e abbattila il più in fretta possibile.", ptBR = "Caçadores tranquilizam o frenesi dela. Perto do fim ela entra em fúria: acumule resistência a natureza e derrube-a o mais rápido possível.", ruRU = "Охотники снимают её бешенство усмирением. Под конец она впадает в неистовство: сопротивление природе и максимальный урон.", koKR = "사냥꾼이 광란을 평정의 사격으로 해제하세요. 막바지엔 광폭해지니 자연 저항을 갖추고 최대한 빨리 처치하세요.", zhCN = "猎人负责宁神射击解除她的狂乱。接近尾声她会狂暴，堆自然抗性并尽快击杀。", zhTW = "獵人負責寧神射擊解除她的狂亂。接近尾聲她會狂暴，堆自然抗性並盡快擊殺。",
  },
  [715] = { -- Twin Emperors (Temple of Ahn'Qiraj)
    enUS = "Melee fight Vek'nilash, casters fight Vek'lor; they teleport and swap places. Keep them apart so they don't heal each other.",
    esES = "El cuerpo a cuerpo con Vek'nilash y los lanzadores con Vek'lor; se teletransportan e intercambian sitio. Mantenlos separados para que no se curen.",
    deDE = "Nahkämpfer kämpfen gegen Vek'nilash, Zauberer gegen Vek'lor; sie teleportieren sich und tauschen die Plätze. Haltet sie getrennt, sonst heilen sie sich.", frFR = "La mêlée sur Vek'nilash, les lanceurs sur Vek'lor ; ils se téléportent et échangent leurs places. Gardez-les séparés pour qu'ils ne se soignent pas.", itIT = "La mischia su Vek'nilash, gli incantatori su Vek'lor; si teletrasportano e si scambiano. Tienili separati così non si curano a vicenda.", ptBR = "Corpo a corpo em Vek'nilash, conjuradores em Vek'lor; eles se teleportam e trocam de lugar. Mantenha-os separados para não se curarem.", ruRU = "Ближний бой — на Век'ниласе, заклинатели — на Век'лоре; они телепортируются и меняются местами. Держите их порознь, иначе они лечат друг друга.", koKR = "근접은 베크닐라쉬, 시전자는 베클로르를 맡습니다. 순간이동으로 자리를 바꾸니 서로 치유하지 않도록 떨어뜨려 두세요.", zhCN = "近战打维克尼拉斯，法系打维克洛尔；他们会传送交换位置。让两人保持距离，以免互相治疗。", zhTW = "近戰打維克尼拉斯，法系打維克洛爾；他們會傳送交換位置。讓兩人保持距離，以免互相治療。",
  },
  [716] = { -- Ouro (Temple of Ahn'Qiraj)
    enUS = "Never stand in front of him: his sweep and sand blast hit hard there, so tanks swap. When he burrows, spread and keep moving.",
    esES = "Nunca te pongas delante: su barrido y su ráfaga de arena pegan fuerte, así que los tanques se turnan. Cuando se entierra, separaos y moveos.",
    deDE = "Steht nie vor ihm: sein Feger und Sandstoß treffen dort hart, also wechseln die Tanks. Wenn er sich eingräbt, verteilt euch und bleibt in Bewegung.", frFR = "Ne restez jamais devant lui : son balayage et son souffle de sable y font mal, les tanks alternent. Quand il s'enfouit, dispersez-vous et bougez.", itIT = "Non stargli mai davanti: la sua spazzata e il getto di sabbia colpiscono forte, quindi i tank si alternano. Quando si interra, sparpagliatevi e muovetevi.", ptBR = "Nunca fique na frente dele: a varredura e a rajada de areia batem forte ali, então os tanques revezam. Quando ele se enterra, espalhem-se e mexam-se.", ruRU = "Не стойте перед ним: его размах и песчаный удар там опасны, танки меняются. Когда он зарывается, расходитесь и двигайтесь.", koKR = "정면에 서지 마세요. 휩쓸기와 모래 폭발이 강해 방어 전담이 교대합니다. 땅속으로 들어가면 흩어져 계속 움직이세요.", zhCN = "不要站在他正面，横扫和沙尘爆裂伤害很高，坦克需要轮换。他钻入地下时散开并持续移动。", zhTW = "不要站在他正面，橫掃和沙塵爆裂傷害很高，坦克需要輪換。他鑽入地下時散開並持續移動。",
  },
  [717] = { -- C'thun (Temple of Ahn'Qiraj)
    enUS = "First phase: spread out against the eye beam and run from the dark glare. Second phase: groups go into the stomach to kill the tentacles.",
    esES = "Primera fase: separaos contra el rayo ocular y huid de la mirada oscura. Segunda fase: unos grupos entran en el estómago a matar los tentáculos.",
    deDE = "Erste Phase: verteilt euch gegen den Augenstrahl und lauft vor dem dunklen Blick weg. Zweite Phase: Gruppen gehen in den Magen, um die Tentakel zu töten.", frFR = "Première phase : dispersez-vous contre le rayon de l'œil et fuyez le regard sombre. Deuxième phase : des groupes entrent dans l'estomac pour tuer les tentacules.", itIT = "Prima fase: sparpagliatevi contro il raggio oculare e scappate dallo sguardo oscuro. Seconda fase: dei gruppi entrano nello stomaco a uccidere i tentacoli.", ptBR = "Primeira fase: espalhem-se contra o raio ocular e fujam do olhar sombrio. Segunda fase: grupos entram no estômago para matar os tentáculos.", ruRU = "Первая фаза: рассредоточьтесь от луча глаза и убегайте от тёмного взгляда. Вторая фаза: группы входят в желудок и убивают щупальца.", koKR = "1단계: 눈 광선에 대비해 흩어지고 어둠의 시선을 피하세요. 2단계: 일부 파티가 위 속으로 들어가 촉수를 처치합니다.", zhCN = "第一阶段：分散站位应对眼棱，并躲开黑暗凝视。第二阶段：小队进入胃里击杀触须。", zhTW = "第一階段：分散站位應對眼稜，並躲開黑暗凝視。第二階段：小隊進入胃裡擊殺觸鬚。",
  },
  -- Naxxramas
  [1107] = { -- Anub'Rekhan (Naxxramas)
    enUS = "When he casts locust swarm, the tank kites him around the room. Kill the crypt guards and keep away from his impale line.",
    esES = "Cuando lanza el enjambre de langostas, el tanque lo pasea por la sala. Mata a los guardias de cripta y apártate de la línea de su empalar.",
    deDE = "Wenn er den Heuschreckenschwarm wirkt, führt der Tank ihn durch den Raum. Tötet die Gruftwachen und bleibt aus der Linie seines Pfählens.", frFR = "Quand il lance la nuée de sauterelles, le tank le promène dans la salle. Tuez les gardes de la crypte et évitez la ligne de son empalement.", itIT = "Quando lancia lo sciame di locuste, il tank lo trascina in giro per la stanza. Uccidi le guardie della cripta e stai fuori dalla linea dell'impalamento.", ptBR = "Quando ele lança o enxame de gafanhotos, o tanque o leva pela sala. Mate os guardas da cripta e saia da linha do empalamento.", ruRU = "Когда он вызывает рой саранчи, танк водит его по залу. Убивайте стражей склепа и не стойте на линии его прокалывания.", koKR = "메뚜기 떼를 시전하면 방어 전담이 그를 끌고 방을 돕니다. 지하묘지 경비병을 처치하고 꿰뚫기 직선에서 벗어나세요.", zhCN = "他施放虫群风暴时，坦克带着他在房间里绕圈。击杀地穴卫士，避开他的穿刺直线。", zhTW = "他施放蟲群風暴時，坦克帶著他在房間裡繞圈。擊殺地穴衛士，避開他的穿刺直線。",
  },
  [1110] = { -- Grand Widow Faerlina (Naxxramas)
    enUS = "Priests mind-control her worshippers and sacrifice them next to her to remove her enrage.",
    esES = "Los sacerdotes controlan la mente de sus adoradores y los sacrifican junto a ella para quitarle la ira.",
    deDE = "Priester übernehmen ihre Anbeter per Gedankenkontrolle und opfern sie neben ihr, um ihre Raserei zu entfernen.", frFR = "Les prêtres contrôlent ses adorateurs et les sacrifient près d'elle pour retirer son enrager.", itIT = "I sacerdoti controllano mentalmente i suoi adoratori e li sacrificano accanto a lei per toglierle la furia.", ptBR = "Sacerdotes controlam a mente dos adoradores e os sacrificam perto dela para remover a fúria.", ruRU = "Жрецы подчиняют её почитателей и приносят их в жертву рядом с ней, чтобы снять бешенство.", koKR = "사제가 숭배자를 정신 지배해 그녀 옆에서 희생시켜 격노를 해제합니다.", zhCN = "牧师精神控制她的崇拜者，在她身边献祭以解除她的激怒。", zhTW = "牧師精神控制她的崇拜者，在她身邊獻祭以解除她的激怒。",
  },
  [1116] = { -- Maexxna (Naxxramas)
    enUS = "Free players wrapped in webs on the wall, cure poison, and be ready for the web spray that stuns the whole raid.",
    esES = "Libera a los jugadores envueltos en telarañas en la pared, cura el veneno y prepárate para la telaraña que aturde a toda la banda.",
    deDE = "Befreit Spieler, die in Netzen an der Wand hängen, entfernt Gift und seid bereit für den Netzsprüher, der den ganzen Schlachtzug betäubt.", frFR = "Libérez les joueurs enveloppés dans les toiles au mur, soignez le poison et préparez-vous au jet de toile qui étourdit tout le raid.", itIT = "Libera i giocatori avvolti nelle ragnatele sul muro, cura il veleno e preparati allo spruzzo di ragnatela che stordisce tutta l'incursione.", ptBR = "Liberte os jogadores enrolados em teias na parede, cure o veneno e esteja pronto para o jato de teia que atordoa a raide toda.", ruRU = "Освобождайте игроков, опутанных паутиной на стене, снимайте яд и будьте готовы к паутине, оглушающей весь рейд.", koKR = "벽에 거미줄로 감긴 플레이어를 구하고 독을 해제하며, 공격대 전체를 기절시키는 거미줄 분사에 대비하세요.", zhCN = "解救被蛛网缠在墙上的玩家，驱散中毒，并准备好应对会击晕全团的蛛网喷射。", zhTW = "解救被蛛網纏在牆上的玩家，驅散中毒，並準備好應對會擊暈全團的蛛網噴射。",
  },
  [1117] = { -- Noth the Plaguebringer (Naxxramas)
    enUS = "Remove his curse quickly. When he blinks, the tank must pick him up again; kill the skeletons he raises.",
    esES = "Quita su maldición enseguida. Cuando parpadea, el tanque debe recuperarlo; mata a los esqueletos que levanta.",
    deDE = "Entfernt seinen Fluch schnell. Wenn er blinzelt, muss der Tank ihn wieder aufnehmen; tötet die Skelette, die er erweckt.", frFR = "Retirez vite sa malédiction. Quand il transfère, le tank doit le reprendre ; tuez les squelettes qu'il relève.", itIT = "Rimuovi subito la sua maledizione. Quando traslocca, il tank deve riprenderlo; uccidi gli scheletri che rianima.", ptBR = "Remova logo a maldição. Quando ele teleporta, o tanque precisa pegá-lo de novo; mate os esqueletos que ele levanta.", ruRU = "Быстро снимайте его проклятие. Когда он перескакивает, танк должен снова взять его; убивайте поднятых скелетов.", koKR = "저주를 빨리 해제하세요. 점멸하면 방어 전담이 다시 잡아야 하며, 그가 일으킨 해골을 처치하세요.", zhCN = "迅速驱散他的诅咒。他闪现后坦克要重新拉住，击杀他唤起的骷髅。", zhTW = "迅速驅散他的詛咒。他閃現後坦克要重新拉住，擊殺他喚起的骷髏。",
  },
  [1112] = { -- Heigan the Unclean (Naxxramas)
    enUS = "Learn the dance: eruptions sweep across the floor zones in turn, so move to the safe zone each time. Cure his disease.",
    esES = "Aprende el baile: las erupciones recorren las zonas del suelo por turnos, así que muévete cada vez a la zona segura. Cura su enfermedad.",
    deDE = "Lernt den Tanz: Eruptionen ziehen der Reihe nach über die Bodenzonen, wechselt jedes Mal in die sichere Zone. Entfernt seine Krankheit.", frFR = "Apprenez la danse : les éruptions balaient les zones du sol tour à tour, allez à chaque fois dans la zone sûre. Soignez sa maladie.", itIT = "Impara la danza: le eruzioni attraversano a turno le zone del pavimento, spostati ogni volta in quella sicura. Cura la sua malattia.", ptBR = "Aprenda a dança: as erupções varrem as zonas do chão em sequência, vá sempre para a zona segura. Cure a doença dele.", ruRU = "Выучите танец: извержения по очереди проходят по зонам пола, каждый раз переходите в безопасную. Снимайте его болезнь.", koKR = "춤을 익히세요. 분출이 바닥 구역을 차례로 휩쓰니 매번 안전 구역으로 이동하세요. 질병을 해제하세요.", zhCN = "学会跳舞：喷发会轮流扫过地面各区域，每次都移动到安全区。驱散他的疾病。", zhTW = "學會跳舞：噴發會輪流掃過地面各區域，每次都移動到安全區。驅散他的疾病。",
  },
  [1115] = { -- Loatheb (Naxxramas)
    enUS = "Healers can only heal once in a while, so they take turns. Stand in the spores when they burst for a big critical boost.",
    esES = "Los sanadores solo pueden curar de vez en cuando, así que se turnan. Ponte en las esporas cuando revientan para ganar mucho crítico.",
    deDE = "Heiler können nur ab und zu heilen und wechseln sich ab. Stellt euch in die Sporen, wenn sie platzen, für einen großen Kritbonus.", frFR = "Les soigneurs ne peuvent soigner que de temps en temps, ils se relaient. Placez-vous dans les spores quand elles éclatent pour un gros bonus de critique.", itIT = "I guaritori possono curare solo ogni tanto, quindi si alternano. Mettiti nelle spore quando esplodono per un grosso bonus ai critici.", ptBR = "Curadores só podem curar de vez em quando, então revezam. Fique nas esporas quando estourarem para um grande bônus de crítico.", ruRU = "Лекари могут лечить лишь изредка, поэтому чередуются. Вставайте в споры, когда они лопаются, — это сильно поднимает крит.", koKR = "치유사는 가끔씩만 치유할 수 있으니 순서대로 돌아가며 치유하세요. 포자가 터질 때 그 안에 서면 치명타가 크게 오릅니다.", zhCN = "治疗每隔一段时间才能施放一次治疗，需要轮流。孢子爆开时站进去可大幅提升暴击。", zhTW = "治療每隔一段時間才能施放一次治療，需要輪流。孢子爆開時站進去可大幅提升致命一擊。",
  },
  [1113] = { -- Instructor Razuvious (Naxxramas)
    enUS = "Priests mind-control the understudies to tank him, using their shield to absorb his hits. His shout hurts mana users.",
    esES = "Los sacerdotes controlan a los aprendices para que lo tanqueen, usando su escudo para absorber los golpes. Su grito daña a quien usa maná.",
    deDE = "Priester übernehmen die Zweitbesetzungen, um ihn zu tanken, und nutzen ihren Schild gegen seine Schläge. Sein Ruf schadet Manaklassen.", frFR = "Les prêtres contrôlent les doublures pour le tanker et utilisent leur bouclier contre ses coups. Son cri blesse les utilisateurs de mana.", itIT = "I sacerdoti controllano gli apprendisti per tankarlo, usando il loro scudo contro i colpi. Il suo urlo danneggia chi usa mana.", ptBR = "Sacerdotes controlam os aprendizes para tanqueá-lo, usando o escudo deles contra os golpes. O grito dele fere quem usa mana.", ruRU = "Жрецы подчиняют дублёров, чтобы те танковали его и прикрывались щитом от ударов. Его крик бьёт по владельцам маны.", koKR = "사제가 수련생을 정신 지배해 방어하게 하고 방패로 공격을 흡수합니다. 외침은 마나 사용자에게 피해를 줍니다.", zhCN = "牧师精神控制替补学员来坦他，并用它们的盾牌吸收伤害。他的怒吼会伤害法力职业。", zhTW = "牧師精神控制替補學員來坦他，並用牠們的盾牌吸收傷害。他的怒吼會傷害法力職業。",
  },
  [1109] = { -- Gothik the Harvester (Naxxramas)
    enUS = "Split the raid between the living and the dead side; each side handles its adds until Gothik comes down to fight.",
    esES = "Divide la banda entre el lado de los vivos y el de los muertos; cada lado se ocupa de sus añadidos hasta que Gothik baja a luchar.",
    deDE = "Teilt den Schlachtzug auf die Seite der Lebenden und der Toten auf; jede Seite kümmert sich um ihre Gegner, bis Gothik herabkommt.", frFR = "Répartissez le raid entre le côté des vivants et celui des morts ; chaque côté gère ses renforts jusqu'à ce que Gothik descende.", itIT = "Dividi l'incursione tra il lato dei vivi e quello dei morti; ogni lato gestisce i suoi rinforzi finché Gothik scende a combattere.", ptBR = "Divida a raide entre o lado dos vivos e o dos mortos; cada lado cuida dos adicionais até Gothik descer para lutar.", ruRU = "Разделите рейд на сторону живых и сторону мёртвых; каждая сторона бьёт своих противников, пока Готик не спустится.", koKR = "공격대를 산 자와 죽은 자 구역으로 나누세요. 고딕이 내려올 때까지 각 구역이 추가 적을 처리합니다.", zhCN = "把团队分为生者与亡者两侧，各自处理小怪，直到戈提克下来作战。", zhTW = "把團隊分為生者與亡者兩側，各自處理小怪，直到高希下來作戰。",
  },
  [1121] = { -- The Four Horsemen (Naxxramas)
    enUS = "Their marks stack and get deadly, so tanks and healers rotate between the four corners on a set schedule.",
    esES = "Sus marcas se acumulan y se vuelven letales, así que tanques y sanadores rotan entre las cuatro esquinas con un plan fijo.",
    deDE = "Ihre Male stapeln sich und werden tödlich, also rotieren Tanks und Heiler nach festem Plan zwischen den vier Ecken.", frFR = "Leurs marques se cumulent et deviennent mortelles : tanks et soigneurs tournent entre les quatre coins selon un plan.", itIT = "I loro marchi si accumulano e diventano letali, quindi tank e guaritori ruotano tra i quattro angoli secondo un piano.", ptBR = "As marcas acumulam e ficam mortais, então tanques e curadores revezam entre os quatro cantos num plano fixo.", ruRU = "Их метки накапливаются и становятся смертельными, поэтому танки и лекари ходят по четырём углам по чёткой схеме.", koKR = "표식이 중첩되어 치명적이 되니, 방어 전담과 치유사가 정해진 순서로 네 모서리를 돌아가며 맡습니다.", zhCN = "他们的印记会叠加并变得致命，坦克和治疗按既定顺序在四个角之间轮换。", zhTW = "他們的印記會疊加並變得致命，坦克和治療按既定順序在四個角之間輪換。",
  },
  [1118] = { -- Patchwerk (Naxxramas)
    enUS = "His hateful strike hits a high-health melee in range: stack off-tanks next to the main tank and heal them hard.",
    esES = "Su golpe odioso alcanza al cuerpo a cuerpo con más salud a su alcance: pon tanques secundarios junto al principal y cúralos fuerte.",
    deDE = "Sein Hasserfüllter Stoß trifft einen Nahkämpfer mit viel Gesundheit in Reichweite: stellt Nebentanks neben den Haupttank und heilt sie kräftig.", frFR = "Sa frappe haineuse touche un joueur de mêlée à la vie élevée : placez des tanks secondaires près du principal et soignez-les fort.", itIT = "Il suo colpo d'odio colpisce un giocatore in mischia con molta salute: metti tank secondari accanto al principale e curali molto.", ptBR = "O golpe odioso atinge quem está corpo a corpo com mais vida: ponha tanques secundários ao lado do principal e cure-os forte.", ruRU = "Его удар ненависти бьёт по ближнему бойцу с большим запасом здоровья: ставьте вторых танков рядом с основным и усиленно лечите.", koKR = "증오의 일격이 사거리 내 생명력 높은 근접에게 들어갑니다. 보조 방어 전담을 주 방어 전담 옆에 두고 집중 치유하세요.", zhCN = "仇恨打击会命中近战范围内血量高的人，副坦站在主坦旁边，治疗全力加血。", zhTW = "仇恨打擊會命中近戰範圍內血量高的人，副坦站在主坦旁邊，治療全力補血。",
  },
  [1111] = { -- Grobbulus (Naxxramas)
    enUS = "Players with the mutating injection must leave the raid before it bursts. Tank him around the edge to keep slime out of the way.",
    esES = "Quien tenga la inyección mutante debe salir de la banda antes de que estalle. Tanquéalo por el borde para no llenar el centro de baba.",
    deDE = "Spieler mit der Mutagenen Injektion verlassen den Schlachtzug, bevor sie platzt. Tankt ihn am Rand entlang, damit der Schleim nicht stört.", frFR = "Les joueurs avec l'injection mutante quittent le raid avant qu'elle éclate. Tankez-le le long du bord pour éloigner la gelée.", itIT = "Chi ha l'iniezione mutante deve lasciare l'incursione prima che esploda. Tankalo lungo il bordo per tenere la melma fuori dai piedi.", ptBR = "Quem tiver a injeção mutante deve sair da raide antes que estoure. Tanque-o pela borda para manter a gosma longe.", ruRU = "Игроки с мутагенной инъекцией должны отойти от рейда до взрыва. Танкуйте его по краю, чтобы слизь не мешала.", koKR = "돌연변이 주입에 걸리면 터지기 전에 공격대에서 벗어나세요. 가장자리를 따라 방어해 점액이 방해되지 않게 하세요.", zhCN = "中了变异注射的玩家要在爆发前离开团队。沿边缘坦他，免得毒液堆在中间。", zhTW = "中了變異注射的玩家要在爆發前離開團隊。沿邊緣坦他，免得毒液堆在中間。",
  },
  [1108] = { -- Gluth (Naxxramas)
    enUS = "Zombies stream in and heal him if they reach him: slow and kill them. His decimate drops everyone to low health.",
    esES = "Los zombis entran sin parar y lo curan si llegan a él: ralentízalos y mátalos. Su diezmar deja a todos con poca salud.",
    deDE = "Zombies strömen herein und heilen ihn, wenn sie ihn erreichen: verlangsamt und tötet sie. Sein Dezimieren bringt alle auf wenig Gesundheit.", frFR = "Des zombies affluent et le soignent s'ils l'atteignent : ralentissez-les et tuez-les. Sa décimation met tout le monde à faible vie.", itIT = "Gli zombi arrivano di continuo e lo curano se lo raggiungono: rallentali e uccidili. Il suo decimare porta tutti a poca salute.", ptBR = "Zumbis chegam sem parar e o curam se o alcançarem: lentifique-os e mate-os. A dizimação dele deixa todos com pouca vida.", ruRU = "Зомби идут потоком и лечат его, если дойдут: замедляйте и убивайте их. Его истребление опускает здоровье всех до минимума.", koKR = "좀비가 계속 들어와 그에게 닿으면 그를 치유합니다. 느리게 하고 처치하세요. 척살로 모두의 생명력이 크게 줄어듭니다.", zhCN = "僵尸不断涌入，碰到他就会给他回血，减速并击杀它们。他的残杀会让所有人掉到低血量。", zhTW = "殭屍不斷湧入，碰到他就會給他回血，減速並擊殺牠們。他的殘殺會讓所有人掉到低血量。",
  },
  [1120] = { -- Thaddius (Naxxramas)
    enUS = "After his two helpers fall, he shifts polarities: stand with players of the same charge, as mixed charges hurt.",
    esES = "Tras caer sus dos ayudantes, cambia las polaridades: colócate con los de tu misma carga, porque las cargas mezcladas hacen daño.",
    deDE = "Nach dem Fall seiner zwei Helfer wechselt er die Polarität: stellt euch zu Spielern mit gleicher Ladung, gemischte Ladungen schaden.", frFR = "Après la chute de ses deux aides, il inverse les polarités : placez-vous avec les joueurs de même charge, les charges mélangées blessent.", itIT = "Dopo la caduta dei suoi due aiutanti cambia le polarità: stai con i giocatori della stessa carica, quelle miste fanno male.", ptBR = "Depois que os dois ajudantes caem, ele troca as polaridades: fique com quem tem a mesma carga, cargas misturadas machucam.", ruRU = "Когда падут два его помощника, он меняет полярность: вставайте к игрокам с тем же зарядом, разные заряды наносят урон.", koKR = "두 조력자가 쓰러지면 극성을 바꿉니다. 같은 전하끼리 모여 서세요. 서로 다른 전하가 섞이면 피해를 입습니다.", zhCN = "他的两个助手倒下后会转换极性：与同极性的玩家站在一起，不同极性混站会受到伤害。", zhTW = "他的兩個助手倒下後會轉換極性：與同極性的玩家站在一起，不同極性混站會受到傷害。",
  },
  [1119] = { -- Sapphiron (Naxxramas)
    enUS = "Frost resistance is key. In the air phase hide behind an ice block from his frost breath; remove his life drain curse.",
    esES = "La resistencia a la escarcha es clave. En la fase aérea escóndete tras un bloque de hielo de su aliento; quita su maldición de drenar vida.",
    deDE = "Frostwiderstand ist entscheidend. In der Luftphase versteckt euch hinter einem Eisblock vor seinem Frostatem; entfernt seinen Lebensentzugsfluch.", frFR = "La résistance au givre est essentielle. En phase aérienne, cachez-vous derrière un bloc de glace face à son souffle ; retirez sa malédiction de drain de vie.", itIT = "La resistenza al gelo è fondamentale. Nella fase in volo nasconditi dietro un blocco di ghiaccio dal suo soffio; rimuovi la sua maledizione di risucchio vitale.", ptBR = "Resistência a gelo é essencial. Na fase aérea, esconda-se atrás de um bloco de gelo do sopro; remova a maldição de drenar vida.", ruRU = "Сопротивление льду обязательно. В воздушной фазе прячьтесь за глыбой льда от его ледяного дыхания; снимайте проклятие похищения жизни.", koKR = "냉기 저항이 핵심입니다. 공중 단계에서는 얼음덩이 뒤에 숨어 숨결을 피하고, 생명력 흡수 저주를 해제하세요.", zhCN = "冰霜抗性是关键。空中阶段躲在冰块后面避开冰霜吐息；驱散他的生命吸取诅咒。", zhTW = "冰霜抗性是關鍵。空中階段躲在冰塊後面避開冰霜吐息；驅散他的生命吸取詛咒。",
  },
  [1114] = { -- Kel'Thuzad (Naxxramas)
    enUS = "First kill the waves of undead. Then interrupt his frostbolt, step out of shadow fissures and stay spread for his frost blast.",
    esES = "Primero mata las oleadas de no muertos. Después interrumpe su descarga de escarcha, sal de las fisuras de sombra y separaos por su explosión de escarcha.",
    deDE = "Tötet zuerst die Wellen von Untoten. Dann unterbrecht seinen Frostblitz, verlasst die Schattenspalten und bleibt wegen seines Frostschlags verteilt.", frFR = "Tuez d'abord les vagues de morts-vivants. Ensuite, interrompez son éclair de givre, sortez des fissures d'ombre et restez dispersés face à sa déflagration de givre.", itIT = "Prima uccidi le ondate di non morti. Poi interrompi il suo dardo di gelo, esci dalle fessure d'ombra e restate sparsi per la sua esplosione di gelo.", ptBR = "Primeiro mate as ondas de mortos-vivos. Depois interrompa a seta de gelo, saia das fissuras sombrias e fiquem espalhados para a explosão de gelo.", ruRU = "Сначала перебейте волны нежити. Затем прерывайте его ледяную стрелу, выходите из теневых разломов и держитесь порознь от ледяного взрыва.", koKR = "먼저 언데드 무리를 처치하세요. 이후 얼음 화살을 차단하고 암흑 균열에서 벗어나며, 냉기 폭발에 대비해 흩어지세요.", zhCN = "先击杀一波波亡灵。之后打断他的寒冰箭，离开暗影裂隙，并分散站位应对冰霜冲击。", zhTW = "先擊殺一波波亡靈。之後打斷他的寒冰箭，離開暗影裂隙，並分散站位應對冰霜衝擊。",
  },
  -- WoW Forever 71427. Mecánicas de las bandas y criterios de los logros 62034 y 62035.
  [3337] = {
    enUS = "Watch the treants and roots. Allow for damage from Thorns when planning heals.",
    esES = "Reserva sanación para el daño de Espinas. Vigila a los antárboles y las raíces.",
  },
  [3338] = {
    enUS = "Move the boss away from enemies that regain health in the fog.",
    esES = "Separa al jefe de los enemigos que recuperan salud en la niebla.",
  },
  [3339] = {
    enUS = "Watch for reinforcements and give the target of Boulder Toss room.",
    esES = "Vigila los refuerzos y deja espacio al jugador al que lanzan la roca.",
  },
  [3340] = {
    enUS = "The pair share health. Switch targets when Elune shields Sylvestris.",
    esES = "Sylvestris y su compañero comparten vida. Cambia de objetivo cuando la proteja Elune.",
  },
  [3341] = {
    enUS = "Move out of falling stars and away from the center of Anara’s singularity.",
    esES = "Con Anara, sal de los impactos de las estrellas y aléjate del centro de la singularidad.",
  },
  [3342] = {
    enUS = "Use fire damage when Elder Minderel is trapped in ice.",
    esES = "Cuando el hielo atrape al anciano Minderel, aprovecha su vulnerabilidad al fuego.",
  },
  [3343] = {
    enUS = "Leave room to avoid freezing traps. Spread out for Multi-Shot.",
    esES = "Deja espacio para esquivar las trampas de hielo. Evita agruparte durante el multidisparo.",
  },
  [3344] = {
    enUS = "Move away from the raid if marked for detonation. Avoid the frontal breath.",
    esES = "Si te marcan para detonar, sepárate de la banda. Evita el aliento frontal.",
  },
  [3345] = {
    enUS = "Get out of boiling water and call out possession.",
    esES = "Sal del agua hirviendo y avisa si te afecta la posesión.",
  },
  [3346] = {
    enUS = "Fight away from other packs so fear cannot send you into them.",
    esES = "Evita pelear junto a otros grupos. El miedo puede hacer que te acerques a ellos.",
  },
  [3347] = {
    enUS = "Watch for council heals and move out of Hurricane.",
    esES = "Vigila las curas del consejo y sal del área del huracán.",
  },
  [3348] = {
    enUS = "Use the stun when Nythus wakes up. Watch for brambles.",
    esES = "Aprovecha el aturdimiento al despertar Nythus. Vigila las zarzas.",
  },
  [3349] = {
    enUS = "Dreambound Pinnacle is separate from the main map. Keep away from approaching spirits before they explode.",
    esES = "La Cumbre Vinculasueño está separada del resto del mapa. Los espíritus explotan al acercarse.",
  },
  [3491] = {
    enUS = "Move out of Blizzard and leave a path clear to dodge snowballs.",
    esES = "Sal de la ventisca y deja libre una vía para esquivar las bolas de nieve.",
  },
  [3483] = {
    enUS = "Track stacks of Power Overwhelming and save defensives for the flood.",
    esES = "Vigila las acumulaciones de Poder sobrecogedor y reserva defensivos para la inundación.",
  },
  [3484] = {
    enUS = "Avoid the cleave and prepare for damage when Amethrax releases energy.",
    esES = "Evita el ataque frontal y prepárate para el daño cuando Amethrax libere energía.",
  },
  [3489] = {
    enUS = "Khalith shares health with a mate. Keep both in view.",
    esES = "Khalith comparte vida con su pareja. Mantén a ambos a la vista.",
  },
  [3486] = {
    enUS = "Focus the totems when they appear. The wind totem speeds up the boss’s attacks.",
    esES = "Ataca los tótems al aparecer. El de viento acelera los ataques del jefe.",
  },
  [3485] = {
    enUS = "Ravus and Darlissa share health. Balance the two groups of followers to avoid an enrage.",
    esES = "Ravus y Darlissa comparten vida. Reparte las afinidades para evitar que uno de los dos enfurezca.",
  },
  [3487] = {
    enUS = "Stay over five yards from others while marked with a rune. Move out of arcane residue.",
    esES = "Si tienes la runa, mantente a más de cinco yardas de tus compañeros. Sal de la esencia arcana.",
  },
  [3490] = {
    enUS = "Move away from Fan of Knives and track Sonya as she disappears into shadow.",
    esES = "Aléjate del abanico de cuchillos y sigue la posición de Sonya cuando se oculte.",
  },
  [3488] = {
    enUS = "Optional boss. Only the other eight encounters count toward the raid achievement. Watch for marks and Rain of Chaos.",
    esES = "Jefe opcional. El logro de la banda solo exige los otros ocho encuentros. Vigila las marcas y la lluvia de caos.",
  },
}
