# Parkour de mundos

Abre `ParkourMundos.rbxlx` en Roblox Studio y presiona **Play (F5)**. El mapa aparece al iniciar.

- **Q**: poder del mundo (1: congelarte, 2: invertir la gravedad). **R**: borrar estatuas.
- Velocidad del jefe, textos y número de estatuas: `ReplicatedStorage > Config`.
- Niveles: `ServerScriptService > Constructor` y `Mundo2`.
- Guardado: publica el juego y activa *Game Settings > Security > Enable Studio Access to API Services*.

Reconstruir: `rojo build -o ParkourMundos.rbxlx`. Probar: `lune run pruebas/robot` y `robot2`.
