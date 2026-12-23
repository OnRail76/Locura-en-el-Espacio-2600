# LOCURA EN EL ESPACIO — Atari 2600

<p align="center"><img src="caratula/LOCURA_EN_EL_ESPACIO_Caratula_Michi.webp" alt="Carátula oficial: Michi y el Diablo Estelar" width="420"></p>

**¡Salva a Michi y derrota al Diablo Estelar!**

Cuarta entrega de la saga **LOCURA**, de Tony C. Ware (2026). Un multi-arcade original para Atari 2600, con cuatro desafíos que se encadenan en una ronda. Tras la victoria, comienza otra ronda más difícil.

## Versión 1.0

- Atari 2600 / VCS, NTSC, ROM de 16 KiB con conmutación F6.
- Un jugador, joystick y un botón.
- Modos Normal y Colapso.
- Cuatro fases, marcador de puntuación y dificultad creciente.

**[Descargar la edición V1.0 y sus documentos](../../releases/tag/V1.0)**

[ROM de 16 KiB](juego/LOCURA_EN_EL_ESPACIO_v1.0.bin) · [Instrucciones](../../releases/download/V1.0/Instrucciones.pdf) · [Atlas ilustrado](../../releases/download/V1.0/Atlas_ilustrado.pdf) · [Memoria](../../releases/download/V1.0/Memoria_del_proyecto.pdf) · [Paquete completo](../../releases/download/V1.0/Locura_en_el_Espacio_v1.0.zip)

Abre la ROM en Stella o en un dispositivo Atari 2600 compatible con cartuchos F6. La edición NTSC no es una conversión PAL.

## Cuatro desafíos

| Fase | Objetivo |
|---|---|
| 01 · Despejar las minas | Defiende la torreta y deja llegar a los gatos droides; el octavo es Michi. |
| 02 · Protege el núcleo | Elimina 12 invasores y protege el núcleo y tu traje bípedo. |
| 03 · Reactor | Desde el ascensor, intercepta a los invasores y evita que alcancen el reactor. |
| 04 · El Diablo Estelar | Recoge las bombas que lanza Michi y arremete contra el Diablo. |

<p align="center"><img src="capturas/00_todas.png" alt="Capturas de las pantallas del juego" width="720"></p>

## Mandos

- **FIRE:** iniciar la partida y disparar.
- **Joystick:** orientar la torreta, mover el traje o controlar el ascensor según la fase.
- **SELECT:** elegir Normal/Colapso en el título, pausar durante el juego.
- **RESET:** regresar al título.
- **COLOR / B-N:** alto contraste.

Consulta las [instrucciones completas](../../releases/download/V1.0/Instrucciones.pdf) para conocer las reglas, enemigos y puntuaciones. El [LEEME original](LEEME.txt) incluye detalles de la versión final, compilación y pruebas.

## Código fuente

La carpeta [fuentes/](fuentes/) contiene el código ensamblador 6502, las tablas gráficas y los generadores y pruebas en Python. El paquete completo de la release incluye también el banco de trabajo, las capturas restantes y la documentación.

Para compilar, con Python 3 y DASM disponible en el directorio indicado:

```sh
cd fuentes
DASM=/ruta/dasm ./build.sh
```

El resultado de la compilación se llama `ESPACIO.bin`. Consulta `LEEME.txt` para conocer las opciones de prueba con Stella libretro.

ROM oficial V1.0, SHA-256:

```text
0ac63f33acde4d1fe0f2a1a88469dc7380a6ccd99816c3035a4418e76b714e23
```

Concepto, dirección y autoría: **Tony C. Ware**. Licencia del repositorio: [MIT](LICENSE).
