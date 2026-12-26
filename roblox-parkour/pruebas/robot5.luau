local A = require("./ayuda")
local T, a, f, listo = A.T, A.a, A.f, A.listo
local m = A.mundo(5)
local V, P = T.Vector3, T.Config.Pulso
local dash = 0
T.cadaPaso(function()
	local p = T.raiz.Position
	for _, b in m.bocinas do
		local c = b.parte.Position
		if math.abs(p.X - c.X) < 3.5 and math.abs(p.Z - c.Z) < 3.5 and math.abs(p.Y - 3 - c.Y) < 1 and T.vy() <= 1 then T.ponerVy(b.fuerza) end
	end
	if dash > 0 then dash -= T.DT; return V.new(0, 0, 70) end
end)
local function salto(z, cuando)
	local usado = false
	A.vuela(z, nil, function(aire) if cuando and not usado and aire > cuando then dash = 0.25; usado = true end end)
end
local function losas(z0, z1, cuando)
	for _, p in A.piezas("Losa", z0, z1) do
		A.aparece(p); salto(p.Position.Z - 1, cuando); a(p.Position.Z + p.Size.Z / 2 - 1.5)
	end
end
local function mitades(z0, z1)
	local s = T.saltos()
	while (T.segundos() / P) % 8 > 0.3 do T.paso(0, 0, false) end
	while T.raiz.Position.Z < z1 do
		local x = if (T.segundos() / P) % 8 < 4 then 5 else -5
		T.paso(math.clamp((x - T.raiz.Position.X) / T.DT, -14, 14), 10, false); assert(T.saltos() == s, "murió en mitades")
	end
end
local z = f(1); a(z + 4); losas(z, z + 65); salto(z + 69); listo(1)
z = f(2); T.espera("muere", 0, z + 35); a(z + 5); salto(z + 32, 0.25); salto(z + 64, 0.25); listo(2)
listo(3)
z = f(4); a(z + 3); A.corre({ { z + 69 } }); listo(4)
z = f(5); a(z + 4); mitades(z + 6, z + 64); listo(5)
z = f(6); for i = 1, 4 do a(z + i * 14 - 7, 6.5); A.corre({ { z + i * 14 + 7, 6.5 } }) end; listo(6)
z = f(7); a(z + 6); losas(z, z + 85, 0.25); salto(z + 102, 0.25); listo(7)
z = f(8); for i = 1, 5 do a(z + i * 11 - 4); A.corre({ { z + i * 11 + 4 } }) end; a(z + 62); T.esperar(1); assert(T.estado().reliquias == 1, "reliquia 1"); listo(8)
z = f(9); a(z + 3); salto(z + 38, 0.55); listo(9)
z = f(10); a(z + 10); T.esperar(1); a(z + 26, -6); A.corre({ { z + 46, -6 }, { z + 47, 6 } }); assert(T.estado().puertas["PuertaG" .. T.estado().etapa], "llaves"); listo(10)
z = f(11); a(z + 3); A.corre({ { z + 39 } }); a(z + 40); mitades(z + 42, z + 72); a(z + 74); losas(z + 70, z + 125); salto(z + 125); listo(11)
z = f(12); a(z + 7); salto(z + 30, 0.25); a(z + 43); A.corre({ { z + 51 } }); a(z + 51); A.corre({ { z + 85 } }); a(z + 100); a(z + 105); losas(z + 107, z + 163, 0.2); salto(z + 165, 0.2); a(z + 169); T.esperar(1); listo(12)
z = f(13); a(z + 3)
do
	while (T.segundos() / P) % 5 < 4.3 do T.paso(0, 0, false) end
	local s, n = T.saltos(), 0
	while T.estado().olas < 30 do
		-- Casilla que no se quemará en este compás
		local t = T.segundos()
		local quema = (math.floor(t / (P * 5) + 0.15) + 0.68) * P * 5
		local mejor, cerca
		for _, p in m.peligros do
			local c = p.parte.Position
			if c.Z > z and c.Z < z + 48 and not p.mover(quema) then
				local d = (V.new(c.X, 0, c.Z) - V.new(T.raiz.Position.X, 0, T.raiz.Position.Z)).Magnitude
				if not cerca or d < cerca then mejor, cerca = c, d end
			end
		end
		if (t / P) % 5 > 2.7 and (t / P) % 5 < 4.2 then A.quieto(T.raiz.Position.Z, T.raiz.Position.X) else
			local d = V.new(mejor.X - T.raiz.Position.X, 0, mejor.Z - T.raiz.Position.Z)
			local u = if d.Magnitude > 0.3 then d.Unit * 16 else V.new(0, 0, 0)
			T.paso(u.X, u.Z, false)
		end
		n += 1; assert(T.saltos() == s, "murió con el DJ"); assert(n < 3000)
	end
end
A.corre({ { z + 53, math.clamp(T.raiz.Position.X, -5, 5) } }); listo(13); A.fin()
assert(T.guardado.j_1.reliquias[13] and T.guardado.j_1.reliquias[14] and T.guardado.j_1.reliquias[15], "faltan reliquias")
