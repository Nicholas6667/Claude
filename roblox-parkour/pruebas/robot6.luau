local A = require("./ayuda")
local T, a, f, listo = A.T, A.a, A.f, A.listo
A.margen = 1.2
local m = A.mundo(6)
local hojas, memoria, luz = {}, {}, true
for p in T.partes do if p.Name == "Solar" or p.Name == "Nocturna" or p.Name == "Falsa" then table.insert(hojas, p) end end
local mira = T.Vector3.new(0, -0.35, 1).Unit
T.cadaPaso(function() T.Linterna.actualizar(memoria, hojas, T.raiz.Position, mira, luz, T.segundos()) end)
local function camino(z0, z1, rapido)
	local l = {}
	for _, p in hojas do if p.Name ~= "Falsa" and p.Position.Z > z0 and p.Position.Z < z1 then table.insert(l, p) end end
	table.sort(l, function(x, y) return x.Position.Z < y.Position.Z end)
	for _, p in l do
		luz = p.Name == "Solar"; if not rapido then T.esperar(1) end
		A.a(p.Position.Z + 2, p.Position.X)
	end
	luz = true
end
local function pasa(z, ...) for _, d in { ... } do A.corre({ { z + d - 5, 6.5 }, { z + d + 5, 6.5 } }) end end
local z = f(1); luz = false; T.espera("muere", 0, z + 30); camino(z, z + 65); listo(1)
z = f(2); T.espera("muere", 5, z + 26); camino(z, z + 80); listo(2)
z = f(3); T.espera("muere", 0, z + 60); camino(z, z + 65); listo(3)
z = f(4); camino(z, z + 95); listo(4)
z = f(5); a(z + 7, 0); T.paso(0, 0, true); T.esperar(1); assert(T.estado().reliquias == 1, "reliquia 1"); a(z + 5); pasa(z, 12, 24, 36, 48, 60); listo(5)
z = f(6); a(z + 38, 0); camino(z + 38, z + 70); listo(6)
z = f(7); camino(z, z + 82); listo(7)
z = f(8); a(z + 3); A.corre({ { z + 72 } }); listo(8)
z = f(9); camino(z, z + 88); listo(9)
z = f(10); a(z + 12, -5); a(z + 12, -14); a(z + 12, 0); luz = false; T.esperar(1); a(z + 28, 5); a(z + 28, 14); a(z + 28, 0); luz = true; pasa(z, 38); a(z + 46); listo(10)
z = f(11); camino(z, z + 66); a(z + 70); pasa(z + 68, 9); camino(z + 85, z + 145); listo(11)
z = f(12); a(z + 3); A.corre({ { z + 37 } }); camino(z + 40, z + 70); a(z + 74); pasa(z + 72, 9); camino(z + 90, z + 105); camino(z + 114, z + 150); a(z + 150); T.paso(0, 0, true); T.esperar(1); listo(12)
z = f(13); a(z + 8)
do local s = T.saltos(); T.esperar(8); assert(T.saltos() > s, "la Sombra no atrapó") end
a(z + 10); T.esperar(1.5); T.remotos.Accion.OnServerEvent:Fire(T.jugador, "alumbrar"); assert(m.caza.freno > 0, "la luz no frena")
camino(z, m.caza.z1, true); a(m.caza.z1 - 4); listo(13); A.fin()
