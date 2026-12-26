# Parkour de 8 mundos

Abre `ParkourMundos.rbxlx` en Roblox Studio y presiona **Play (F5)**. El mapa aparece al iniciar.

**Q** (o el botón en pantalla) usa el poder del mundo. **R** borra tus estatuas en el Mundo 1.

| Mundo | Poder |
|---|---|
| 1 Templo de los Ecos | Congelarte como estatua |
| 2 Ciudad al Revés | Invertir la gravedad |
| 3 Casa Gigante | Hacerte chiquito o gigante |
| 4 Laboratorio del Tiempo | Viajar entre pasado y futuro |
| 5 Disco Infinita | Impulso en el aire |
| 6 Bosque de Sombras | Prender y apagar la linterna |
| 7 Fábrica de Imanes | Jalarte a un imán |
| 8 El Espejo | Cambiar de lugar con tu reflejo |

## Cambiar el juego
- Textos, jefes y número de estatuas: `ReplicatedStorage > Config`.
- Para empezar con todos los mundos abiertos mientras pruebas: `ProbarTodo = true` en `Config`. Ponlo en `false` antes de publicar.
- Niveles: `ServerScriptService > Constructor` (mundo 1), `Mundo2` y `Mundos` (3 al 8).
- Guardado: publica el juego y activa *Game Settings > Security > Enable Studio Access to API Services*.

## Desarrollo
Construir: `rojo build -o ParkourMundos.rbxlx`. Probar: `lune run pruebas/robot`, `robot2` a `robot8` y `pantalla`.
