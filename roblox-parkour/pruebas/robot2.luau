-- Prueba del mundo 2: `lune run pruebas/robot2` desde roblox-parkour.
local T = require("./comun")
local raiz, mapa, estado, paso, esperar = T.raiz, T.mapa, T.estado, T.paso, T.esperar
local m = mapa.m2
local function lado() return if T.Espejo.volteado(raiz.Position) then "t" else "s" end
local function a(z, x)
	x = x or 0
	T.espera("llega", if lado() == "t" then 400 - x else x, z, false)
end
local function flip() T.voltear(); esperar(0.6) end
-- Avanza sin parar hasta z; en "en" da la voltereta
local function volar(en, z)
	local s, dado = T.saltos(), false
	while raiz.Position.Z < z do
		if not dado and raiz.Position.Z >= en then T.voltear(); dado = true end
		paso(0, 16, false)
		assert(T.saltos() == s, "murió volando a " .. z .. " en nivel " .. estado().etapa)
	end
	esperar(0.3)
end
local function cruzarSemaforo(z)
	local s = T.saltos()
	local r = {}
	for _, x in m.rojos do
		if x.fase and x.z0 < z and x.z1 > raiz.Position.Z then r[x.lado] = x end
	end
	local espera = 0
	while raiz.Position.Z < z do
		espera -= T.DT
		local mio, otro = r[lado()], r[if lado() == "s" then "t" else "s"]
		if espera <= 0 and mio.partes[1].Transparency == 0.4 and not otro.activo then T.voltear(); espera = 1 end
		paso(0, 16, false)
		assert(T.saltos() == s, "murió en el semáforo")
	end
	esperar(0.6)
end
local function listo(i) T.espera("llega", if lado() == "t" then 400 else 0, T.meta(i), false); T.pasado(i); if lado() == "t" then flip() end end

T.guardado.j_1 = { etapa = 15, abierto = 2, avance = { m1 = 14 } }
T.entra:Fire(T.jugador)
esperar(0.5)
assert(estado().etapa == 15 and estado().mundo == 2)
local f = T.fin(15)
T.espera("muere", 0, T.meta(15), false); assert(estado().ecos == 0) -- sin voltear caes
a(f + 8); flip(); assert(lado() == "t"); a(f + 44); flip(); listo(15)
f = T.fin(16)
for k = 0, 1 do a(f + k * 54 + 5); flip(); a(f + k * 54 + 32); flip() end
listo(16)
f = T.fin(17)
T.espera("muere", 0, T.meta(17), false)
for _, z in { 6, 32, 58, 84 } do a(f + z); flip() end
listo(17)
f = T.fin(18)
a(f + 5); volar(f + 8.9, f + 20)
for _, z in { 26, 44, 62, 80 } do volar(f + z + 0.9, f + z + 12) end
listo(18)
f = T.fin(19)
a(f + 5); flip(); assert(estado().reliquias == 1); a(f + 22); flip(); a(f + 37); flip(); a(f + 52); flip(); a(f + 67); flip()
listo(19)
f = T.fin(20); a(f + 1)
while m.rojos[5].activo do paso(0, 0, false) end
cruzarSemaforo(f + 68); listo(20)
f = T.fin(21)
if lado() == "t" then flip() end
for i, b in m.barras do
	if b.z < f + 70 then
		a(b.z - 4)
		local antes = b.y
		repeat antes = b.y; paso(0, 0, false) until b.y > m.y + 9 and b.y > antes
		a(b.z + 3)
	end
end
listo(21)
f = T.fin(22)
a(f + 14); flip(); a(f + 52); esperar(0.6)
a(f + 44); flip(); assert(lado() == "s"); a(f + 14); assert(estado().reliquias == 2, "reliquia isla"); a(f + 40); flip()
a(f + 68); flip(); listo(22)
f = T.fin(23)
assert(T.ir(0, f + 40, false) == "atorado", "la cinta no frena")
a(f + 4); flip(); a(f + 58); flip(); a(f + 80.5); paso(0, 22, true)
while not T.choca(raiz.Position - T.Vector3.new(0, 0.1, 0)) do paso(0, 16, false) end
listo(23)
f = T.fin(24)
a(f + 14); flip(); a(f + 30); volar(f + 34, f + 43); a(f + 48)
assert(estado().puertas.PuertaLlaves, "faltan llaves")
a(f + 56); flip(); flip(); assert(estado().reliquias == 3 and estado().estela)
listo(24)
f = T.fin(25)
a(f + 3)
for i = 0, 7 do volar(f + 6 + i * 13 + 0.9, f + 6 + i * 13 + 9.5) end
listo(25)
f = T.fin(26)
a(f + 8); flip(); a(f + 23); flip(); a(f + 40)
do
	local r
	for _, x in m.rojos do if x.fase == 0 and x.z0 > f and x.z0 < f + 60 then r = x end end
	while r.activo do paso(0, 0, false) end
	cruzarSemaforo(f + 78)
end
if lado() == "t" then flip() end
volar(f + 88.9, f + 100); volar(f + 106.9, f + 117)
do
	local b = m.barras[#m.barras]
	a(b.z - 4)
	local antes
	repeat antes = b.y; paso(0, 0, false) until b.y > m.y + 9 and b.y > antes
end
listo(26)
f = T.fin(27)
-- Quieto pierdes
a(f + 20)
local s = T.saltos(); esperar(30); assert(T.saltos() > s, "el Dron no atrapó")
a(f + 20); s = T.saltos()
local pausa = 0
local inicio = T.segundos()
while estado().olas < 10 do
	pausa -= T.DT
	local j = m.jefe[lado()]
	if pausa <= 0 and j.partes[1].Transparency == 0.4 then T.voltear(); pausa = 1 end
	paso(0, 0, false)
	assert(T.saltos() == s, "murió contra el Dron")
	assert(T.segundos() - inicio < 60)
end
listo(27)
local g = T.guardado.j_1
assert(g.victorias == 1 and g.avance.m2 == 28 and g.etapa == 28)
T.accion("mundo1"); assert(estado().etapa == 1)
T.accion("mundo2"); assert(estado().etapa == 15)
print("TODO BIEN")
