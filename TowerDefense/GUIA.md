# Guía del Tower Defense de Gothic 2

Todo lo que se puede contratar, qué lleva cada uno, cuánto cuesta y de dónde sale el oro. La genera `guia.py` a partir de los números del mod, así que siempre coincide con el juego.

## Qué incluye el mod

- **Dos mini-mapas en uno:** el campo de batalla, con un camino de 184 m y 4 de ancho entre vallas, 12 torres, la cueva de los orcos, el cuartel, la casa de los magos y el corral; y la base, detrás de una muralla, con el maestro, la herrería, el gremio y la mina. Se va de uno a otro con la **Runa de viaje** que llevas en el inventario, o andando por la puerta que guarda tu líder.
- **8 oleadas** en cuatro dificultades. Al final de cada una sale su jefe: un orco especial más fuerte o, en la 3, la 5 y la 8, el Gran chamán, el General orco y el Caudillo.
- **Ocho líderes y facciones** a elegir (Hagen, Lee, Greg, Cor Angar, Pyrokar, Saturas, Vatras y Xardas), cada uno con su ventaja y su último recurso.
- **Ocho clases de tropa** mejorables, arqueros, ballesteros, huargos y gólems. Puedes tomar el control de un luchador del camino.
- **Botín:** mejoras y oro extra de los minijefes, y armas de orco que se cambian por oro.
- **Música propia:** cinco temas con los instrumentos del juego.
- **Menú propio** de cuatro opciones: Empezar partida, Guardar / Cargar, Configuración y Salir del juego. Es también el de pausa (Esc).
- **Final propio:** pantalla de victoria o de derrota y, si ganas, los créditos sobre el barco del final del juego y con su música. Intro o la tecla de acción los pasa, y Esc también.
- **137 texturas ampliadas hasta 2K:** orcos, armaduras, armas, objetos del mapa y suelo.
- **Lluvia y hierba a tu gusto:** en *Configuración > Visualización* eliges si llueve durante las oleadas y hasta dónde se ve la hierba (del 20 al 300 %; menos, más rápido). *Rendimiento/Calidad* ajusta todo de una vez. Ahí mismo se encienden los **FPS**, que salen debajo del oro.
- **Doce idiomas:** español, inglés, alemán, francés, italiano, polaco, checo, húngaro, rumano, ruso, ucraniano y chino simplificado (este, con los menús en inglés).
- **Dos aspectos, a elegir en el juego:** en *Configuración > Visualización > Gráficos*, clásicos, para PC modestos, o modernos. Se nota al volver a abrir. Hace falta nuestro mod «Tower Defense: Graphics» (GD3D11 17.9.7), activado en el launcher. En modernos, la tecla F11 abre sus ajustes: sombras, luces, antialias y escala de resolución con FSR 1. Si no arrancan en tu PC, mantén pulsada Mayúsculas al abrir el juego. El trazado de rayos solo está en versiones de prueba de GD3D11, y DLSS no existe para Gothic 2.

**Regla de oro:** en el camino, luchadores y criaturas. En las torres, arqueros, ballesteros y magos. Los que caen vuelven gratis al acabar la oleada, y los demás se curan. Tu líder no: si cae, pierdes.

**El duelo:** cuando el jefe de la oleada llega hasta tu líder y pelea con él, **mueren todos los arqueros, ballesteros y magos de las torres**. No sueltan nada, y vuelven a su torre al acabar la oleada. Desde ahí deciden tu líder y los luchadores del camino: conviene que el jefe llegue ya tocado.

**Empezar ya:** los segundos entre oleadas son un máximo. Si acabas antes de comprar, dile al maestro *Que venga la siguiente oleada*, la primera opción de su lista.

## 1. De dónde sale el oro (Normal)

Al anunciarse cada oleada recibes un fijo, y el resto lo ganas matando orcos. Aparte van las armas que recojas y las mejoras gratis (apartado 2). El último en salir, 15 segundos después del resto, es el jefe de la oleada: si no es uno de los tres grandes, es un especial con un 15 % más de vida y 20 más de fuerza.

| Oleada | Orcos | Vida total | Oro al empezar | Oro por matarlos a todos | Extra de los minijefes (de media) | Acumulado |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | 2 guerreros + 1 especial | 1.947 | 120 | 60 | 150 | 330 |
| 2 | 4 guerreros (uno, chamán) + 1 especial | 4.644 | 140 | 96 | 150 | 716 |
| 3 | 2 guerreros + **Gran chamán** | 5.010 | 160 | 140 | 150 | 1.166 |
| 4 | 3 especiales | 14.868 | 180 | 192 | 450 | 1.988 |
| 5 | 2 guerreros (uno, chamán) + 1 especial + **General orco** | 15.750 | 200 | 252 | 300 | 2.740 |
| 6 | 4 especiales | 33.532 | 220 | 320 | 600 | 3.880 |
| 7 | 2 guerreros (uno, chamán) + 4 especiales | 46.779 | 240 | 396 | 600 | 5.116 |
| 8 | 3 especiales + **Caudillo** | 57.720 | 260 | 488 | 600 | 6.464 |

- **Mina** (nivel 1 a 3): +40 de oro por nivel en cada oleada.
- **Mercenarios como facción principal:** +15 % de oro por orco muerto.

| Dificultad | Espera entre oleadas | Vida de los orcos | Fuerza de los orcos | Oro | Especiales de más |
| --- | --- | --- | --- | --- | --- |
| Fácil | sin límite: la llamas tú | 75 % | 90 % | 130 % | 0 |
| Normal | 90 s | 100 % | 100 % | 100 % | 0 |
| Difícil | 60 s | 110 % | 106 % | 95 % | 0 |
| Gothic | 30 s | 138 % | 120 % | 95 % | 1 |

## 2. Botín

**Los minijefes** (los orcos especiales y los tres jefes) llevan de 1 a 3 mejoras al azar en el cuerpo, y pagan un extra sobre su oro: cuantas menos mejoras llevan, más oro dan. Registra su cuerpo para cogerlas.

| Mejoras que lleva | Oro extra |
| --- | --- |
| 1 | +200 |
| 2 | +150 |
| 3 | +100 |

Cada mejora (de arma, de armadura o de técnica) sube gratis un nivel a una tropa: habla con ella y elige *Mejorar*. No pide herrería ni gremio. La de arma vale también para un arquero o un ballestero: úsala junto a su torre.

**Los demás orcos** desaparecen a los 3 segundos, pero su arma se queda en el suelo. Recógela y cámbiala por oro en la herrería:

| Arma | La lleva | Oro |
| --- | --- | --- |
| Hacha pesada orca | Guerrero | 15 |
| Hacha brutal orca | Berserker | 40 |
| Espada de guerra orca | Acorazado y Caudillo | 40 |
| Hacha de guerra | General orco | 60 |
| Cualquier arma de los tuyos | Luchadores y guardaespaldas caídos | 10 |

**Los tuyos** desaparecen a los 5 segundos y también dejan su arma. Los de las torres no dejan nada.

## 3. Luchadores del camino

Se colocan en las esquinas del camino. Son los únicos que puedes controlar tú (háblales; con **M** los sueltas): ni al líder, ni a sus guardaespaldas, ni a las torres, ni a las criaturas. Caben 8 de cada clase, y 8 de cada criatura.

| Contrato | Precio | Con tu facción principal (-20 %) | Mejorando poco a poco sale por |
| --- | --- | --- | --- |
| Recluta (todo a nivel 1) | 75 | 60 | 75 |
| Veterano (todo a nivel 2) | 234 | 187 | 195 |
| Élite (todo a nivel 3) | 522 | 417 | 435 |

**Subir un nivel** de arma, armadura o técnica, cada una por separado: 40 de oro del 1 al 2, y 80 del 2 al 3. Hace falta la herrería (arma y armadura) o el gremio (técnica). Comprarlo ya hecho cuesta un 20 % más, pero no pide edificios.

A igual nivel, todas las clases tienen los mismos números; cambian el aspecto y la habilidad:

| Nivel | Daño por golpe (arma) | Defensa (armadura) | Vida (armadura) | Acierto (técnica) | Golpe especial (técnica) |
| --- | --- | --- | --- | --- | --- |
| 1 | 230 | 70 | 800 | 50 % | cada 4 golpes, +40 |
| 2 | 290 | 110 | 1.100 | 70 % | cada 3 golpes, +80 |
| 3 | 350 | 150 | 1.400 | 90 % | cada 2 golpes, +120 |

| Clase | Arma (niveles 1 / 2 / 3) | Armadura (niveles 1 / 2 / 3) | Habilidad |
| --- | --- | --- | --- |
| **Paladín** | Espada ancha basta / Mandoble de paladín / Ejecutora sagrada | Armadura pesada de milicia / Armadura de caballero / Armadura de paladín | Golpe sagrado: daño extra. Por debajo de media vida se cura solo. |
| **Mercenario** | Mandoble basto / Hacha de batalla / Sajadora de dragones | Armadura intermedia de mercenario / Armadura intermedia de cazador de dragones / Armadura pesada de cazador de dragones | Furia: 8 segundos con más fuerza, y su golpe especial hace el doble. |
| **Pirata** | Machete viejo / Machete / El Bastardo | Ropa de pirata / Armadura de pirata / Ropa de capitán | Molinete: su golpe especial alcanza también al orco de al lado. |
| **Templario** | Mandoble herrumbroso / Poder rúnico / Mandoble pesado | Túnica de Lester / Armadura de placas de reptador / Armadura de Cor Angar | Magia del Durmiente: paraliza al orco 4 s (la mitad a los especiales). |

### Criaturas

| Criatura | Precio | Vida | Fuerza |
| --- | --- | --- | --- |
| Huargo | 60 | 500 | 230 |
| Gólem de piedra | 250 | 3.000 | 300 |

## 4. Tropas de torre

Una por torre. Los orcos no pueden alcanzarlas.

| Tirador | Precio de cada nivel | Arma (niveles 1 / 2 / 3) | Daño por disparo | Alcance |
| --- | --- | --- | --- | --- |
| Arquero | 50 | Arco compuesto / Arco largo / Arco de dragón | 125 / 190 / 320 | 10 m |
| Ballestero | 80 | Ballesta / Ballesta de guerra / Ballesta de cazador de dragones | 180 / 250 / 400 | 10 m |

Usar otro contrato igual en la misma torre, o una mejora de arma del botín, le sube un nivel (máximo 3).

### Magos

Nunca llevan armas: su nivel de arma es el poder de sus hechizos.

| Contrato | Precio | Con tu facción principal (-20 %) | Mejorando poco a poco sale por |
| --- | --- | --- | --- |
| Recluta (todo a nivel 1) | 100 | 80 | 100 |
| Veterano (todo a nivel 2) | 264 | 211 | 220 |
| Élite (todo a nivel 3) | 552 | 441 | 460 |

| Nivel | Daño por hechizo (arma) | Vida (armadura) |
| --- | --- | --- |
| 1 | 125 | 500 |
| 2 | 165 | 800 |
| 3 | 215 | 1.100 |

| Mago | Ropa (niveles 1 / 2 / 3) | Hechizos (técnica 1 / 2 / 3) | Efecto |
| --- | --- | --- | --- |
| **Mago de fuego** | Túnica de novicio / Túnica de mago de fuego / Túnica pesada de fuego | Bola de fuego / + gran bola de fuego / + lluvia de fuego | Quema: daño extra cada pocos impactos. |
| **Mago de agua** | Armadura del Anillo del Agua / Cota de malla ligera / Túnica de mago de agua | Puño de agua / + rayo / (más frecuentes) | El rayo salta al orco de al lado. |
| **Mago de hielo** | Cota de malla ligera / Túnica de mago de agua / Armadura de Raven | Rayo de hielo / + lanza de hielo / (más frecuentes) | Congela unos segundos. |
| **Nigromante** | Armadura del Anillo del Agua / Capa oscura de buscador / Túnica de Xardas | Rayo de muerte / + ira de Beliar y un esqueleto aliado / + ola de muerte | Roba energía: se cura con el daño. |

## 5. Tu líder y su facción

Vida 5.000, defensa 170 contra armas y 100 contra magia. Elige el que más te guste: sus armas son distintas, pero todos hacen más o menos el mismo daño, unos 150 por segundo.

| Facción | Líder | A una mano | A dos manos | Ventaja para toda la partida |
| --- | --- | --- | --- | --- |
| Paladines | Lord Hagen | Cólera de Innos | Ejecutora sagrada | 15 % de los golpes de tus luchadores les curan 120 |
| Mercenarios | Lee | Exterminadora de orcos | Sajadora de dragones | +15 % de oro por orco |
| Piratas | Greg | Betty | Alfanje | 5 % de los golpes hacen 500 de más |
| Hermandad del pantano | Cor Angar | Exterminadora de dragones de mineral | Exterminadora de dragones grande | 25 % de los caídos vuelve al momento con media vida |
| Magos de fuego | Pyrokar | magia | magia | Tus torres de mago hacen un 15 % más de daño |
| Magos de agua | Saturas | magia | magia | Tus tropas recuperan 10 de vida por segundo |
| Magos de hielo | Vatras | magia | magia | Congela cada 6 s al orco que se le acerca |
| Nigromantes | Xardas | magia | magia | De tus caídos se levantan esqueletos |

Los líderes guerreros eligen además **ballesta de cazador de dragones** o **arco de dragón**.

**Guardaespaldas** (gratis, una vez por partida): 5 al bajar de 3.000 de vida y 10 más al bajar de 1.000. Cada grupo: 2 guerreros, 2 magos y 1 tirador.

## 6. Edificios, mejoras y servicios

| Qué | Dónde | Precio | Qué hace |
| --- | --- | --- | --- |
| Herrería | Maestro de obras | 150 / 250 | Deja subir arma y armadura a nivel 2 / 3 |
| Gremio de magos | Maestro de obras | 150 / 250 | Deja subir la técnica a nivel 2 / 3 |
| Mina | Maestro de obras | 120 / 160 / 200 | +40 de oro por nivel y oleada |
| Más vida y fuerza | Herrero | 200 / 400 / 600… | Líder: +1.000 de vida y +20 de fuerza. Tropas nuevas: +200 y +20 |
| Más daño a distancia | Mago investigador | 100 / 200 / 300 / 400 | Los orcos pierden 10 de protección contra flechas y magia |
| Más alcance | Mago investigador | 75 / 150 / 225… | +1,5 m a todas las torres |
| Curar al líder | Maestro o herrero | ver abajo | Una parte de su vida, o toda una vez por partida |
| Cambiar armas de orco | Herrero | te paga él | Todas las que lleves, por oro (apartado 2) |
| Curar a una tropa | Hablando con ella | 30 | La deja entera |
| Grito de guerra | Maestro de obras | 150 | 10 s de tropas inmortales, una vez por oleada |

### Curar al líder

Es caro, y cuanto más curas de una vez, más barato sale cada punto. El precio sube con la dificultad.

| Cura | Fácil | Normal | Difícil | Gothic |
| --- | --- | --- | --- | --- |
| 100 de vida | 150 | 200 | 250 | 300 |
| 250 de vida | 262 | 350 | 437 | 525 |
| 500 de vida | 375 | 500 | 625 | 750 |
| Entera, una sola vez por partida | 750 | 1000 | 1250 | 1500 |

## 7. Los orcos (Normal)

Nunca hay más de 6 vivos a la vez.

| Orco | Vida (oleada 1 → 8) | Fuerza (oleada 1 → 8) | Qué hace |
| --- | --- | --- | --- |
| Guerrero | 295 → 3.060 | 125 → 230 | Pega y avanza |
| Chamán orco (desde la 2) | 405 → 2.295 | — | Lanza bolas de fuego desde lejos |
| Berserker | 1.180 → 12.240 | 185 → 290 | A media vida entra en furia: más fuerza y golpes más seguidos |
| Acorazado | igual | igual | Aguanta flechas y espadas; débil contra la magia. Va andando |
| Chamán de fuego | igual | igual | Dispara desde lejos y cura a otros orcos |
| Chamán de hielo | igual | igual | Dispara desde lejos y congela 3 s a tus luchadores |
| **Gran chamán** (oleada 3) | 6.680 | 225 | Rayos, curas y ondas de fuego. Con cada llamada, 6 s invulnerable |
| **General orco** (oleada 5) | 12.600 | 255 | Su grito le hace más fuerte a él y al orco más cercano. Con cada llamada, +40 de armadura |
| **Caudillo** (oleada 8) | 21.000 | 340 | Furia, y un golpe en el suelo que alcanza a 3 de los tuyos; con cada llamada, otro |

**Refuerzos:** los tres jefes llaman a los suyos dos veces, y aparecen a su lado: 2 orcos al bajar del 60 % de vida y 3 más al bajar del 30 %. Uno de cada tres es un chamán. Pagan y sueltan el arma como cualquier otro.
