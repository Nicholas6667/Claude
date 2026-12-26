-- Prueba del mundo 1: `lune run pruebas/robot` desde roblox-parkour.
local T = require("./comun")
local entra, sale, jugador, raiz, guardado, mapa = T.entra, T.sale, T.jugador, T.raiz, T.guardado, T.mapa
local estado, paso, esperar, espera, accion = T.estado, T.paso, T.esperar, T.espera, T.accion
local fin, meta, pasado = T.fin, T.meta, T.pasado

entra:Fire(jugador)
esperar(0.5)
assert(estado().etapa == 1)

espera("llega", 0, meta(1)); pasado(1)
espera("muere", 0, meta(2)); assert(estado().ecos == 1)
espera("llega", 0, meta(2)); pasado(2)
-- 3: sin peso la puerta no abre
espera("atorado", 0, meta(3))
accion("borrar"); espera("llega", 0, fin(3) - 8)
espera("llega", -4, fin(3) + 12); accion("congelar"); assert(estado().ecos == 1)
espera("llega", 0, fin(3) + 5); espera("llega", 0, meta(3)); pasado(3)
espera("muere", 0, meta(4)); espera("muere", 0, meta(4)); espera("llega", 0, meta(4)); pasado(4)
-- 5: sin eco no se puede
espera("atorado", 0, meta(5)); accion("congelar"); espera("llega", 0, meta(5)); pasado(5)
-- 6: salta cuando el siguiente bloque acaba de aparecer
do
	local zs = mapa.parpadeos
	espera("llega", 0, fin(6) - 0.5)
	for i = 1, #zs do
		while zs[i].parte.CanCollide do paso(0, 0, false) end
		while not zs[i].parte.CanCollide do paso(0, 0, false) end
		espera("llega", 0, zs[i].parte.Position.Z + 2.5)
	end
	espera("llega", 0, meta(6)); pasado(6)
end
-- 7: se para antes de cada barra y pasa por el lado contrario
for _, b in mapa.barras do
	espera("llega", 0, b.z - 4)
	local n = 0
	while b.parte.Position.X < 5 do paso(0, 0, false); n += 1; assert(n < 2000) end
	espera("llega", -5, b.z - 3); espera("llega", -5, b.z + 3)
end
espera("llega", 0, meta(7)); pasado(7)
-- 8
espera("llega", -5, fin(8) + 8); espera("muere", -5, fin(8) + 20); assert(estado().ecos == 1)
espera("llega", 4, fin(8) + 10); espera("llega", 4, fin(8) + 24)
espera("muere", 5, fin(8) + 36)
espera("llega", 4, fin(8) + 10); espera("llega", 4, fin(8) + 24); espera("llega", -4, fin(8) + 28)
espera("llega", -4, meta(8)); pasado(8)
-- 9: con un solo botón sigue cerrada
espera("llega", -4, fin(9) + 10); accion("congelar")
espera("llega", 4, fin(9) + 5); espera("llega", 4, fin(9) + 18); accion("congelar")
espera("llega", 0, fin(9) + 5); espera("llega", 0, meta(9)); pasado(9)
-- 10: torre
local pie = mapa.bases[11].z0 - 12 - 3
espera("atorado", 0, meta(10)); accion("congelar")
espera("atorado", 0, meta(10)) -- una estatua no alcanza
accion("borrar"); espera("llega", 0, pie); accion("congelar")
espera("llega", 0, pie); accion("congelar"); assert(estado().ecos == 2)
espera("llega", 0, pie - 5.5); accion("congelar")
espera("llega", 0, meta(10)); pasado(10)
-- 11
for _ = 1, 3 do espera("muere", 0, meta(11)) end
espera("llega", 0, meta(11)); pasado(11)
-- 12
espera("llega", -4, fin(12) + 10); accion("congelar")
espera("llega", 0, fin(12) + 5); espera("muere", 0, meta(12))
espera("llega", 0, fin(12) + 5); espera("llega", 0, fin(12) + 34 + 17 + 4); espera("llega", 5, fin(12) + 34 + 17 + 8); espera("muere", 5, meta(12))
espera("llega", 0, fin(12) + 5); espera("llega", 0, fin(12) + 34 + 17 + 4); espera("llega", -4, fin(12) + 34 + 17 + 8)
espera("llega", -4, meta(12)); pasado(12)
-- 13: quedarse quieto = te alcanza; correr = ganas
local z0 = mapa.jefe.z0
espera("llega", 0, z0 + 5)
local s = T.saltos(); esperar(6); assert(T.saltos() > s, "el Guardián no atrapó"); assert(estado().ecos == 1)
local margen = math.huge
for i = 1, 8 do
	local lado = if i % 2 == 0 then -1 else 1
	espera("llega", 8 * lado, z0 + (i - 1) * 31 + 12)
	espera("llega", 8 * lado, z0 + (i - 1) * 31 + 17)
	margen = math.min(margen, raiz.Position.Z - mapa.jefe.guardian.Position.Z)
end
espera("llega", 0, meta(13)); pasado(13)
print(string.format("Guardián: ventaja mínima %.0f studs", margen))
assert(guardado.j_1 and guardado.j_1.victorias == 1 and guardado.j_1.etapa == 14, "no guardó")

-- Reliquias: desde el piso no se alcanzan, con un eco sí
accion("repetir"); assert(estado().etapa == 1)
espera("llega", 0, meta(1)); espera("muere", 0, meta(2)); espera("llega", 0, meta(2))
local rz = mapa.reliquias[1].posicion.Z
espera("llega", 0, rz); esperar(0.6); paso(0, 0, true); esperar(1); assert(estado().reliquias == 0)
accion("congelar"); espera("llega", 0, rz); esperar(0.6); paso(0, 0, true); esperar(1)
assert(estado().reliquias == 1, "reliquia inalcanzable")
-- Salir guarda y limpia las estatuas
sale:Fire(jugador)
assert(guardado.j_1.reliquias[1] and guardado.j_1.etapa == 3 and guardado.j_1.abierto == 2)
print("TODO BIEN")
