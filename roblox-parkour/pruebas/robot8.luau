local A = require("./ayuda")
local T, a, f, listo = A.T, A.a, A.f, A.listo
local m = A.mundo(8)
local function puerta(z)
	a(z - 4)
	local n = 0
	for _, p in m.puertas do if math.abs(p.parte.Position.Z - z) < 1 then while p.parte.CanCollide do T.paso(0, 0, false); n += 1; assert(n < 300, "el reflejo no abrió") end end end
	a(z + 4)
end
local function alternas(z0, z1)
	for _, p in A.piezas("Piso", z0, z1) do
		if p.Size.X == 10 then
			while not p.CanCollide or p.Transparency > 0.2 do T.paso(0, 0, false) end
			A.vuela(p.Position.Z); a(p.Position.Z + 2.5)
		end
	end
end
local z = f(1); a(z + 6)
do local s = T.saltos(); T.esperar(4); assert(T.saltos() > s, "el reflejo no quema") end
listo(1)
z = f(2); assert(m.puertas[1].parte.CanCollide); puerta(z + 42); listo(2)
z = f(3); a(z + 10, 0); a(z + 24, -21); a(z + 40, 21); a(z + 46, 0); listo(3)
z = f(4); alternas(z + 8, z + 78); listo(4)
z = f(5); a(z + 6); a(z + 2, 4); a(z + 8, -4); a(z + 9, 4); a(z + 7, 0); a(z + 20, 0, false); T.esperar(0.3); assert(T.raiz.Position.Y < T.mapa.bases[A.i0 + 5].y - 5, "no bajó")
do
	local s = T.saltos(); T.remotos.Accion.OnServerEvent:Fire(T.jugador, "cambio"); T.esperar(0.3)
	assert(T.saltos() == s + 1 and T.raiz.Position.Y > T.mapa.bases[A.i0 + 5].y, "el cambio no te sacó del pozo")
	assert(T.estado().puertas["PuertaG" .. T.estado().etapa], "llave del pozo")
end
a(z + 8.5, 7); a(z + 13, 13); a(z + 36, 14); listo(5)
z = f(6); puerta(z + 42); puerta(z + 86); listo(6)
z = f(7); a(z - 2); A.corre({ { z + 72 } }); listo(7)
z = f(8); a(z + 6); T.paso(0, 0, true); T.esperar(0.8)
for i = 1, 4 do local b, x = z + 10 + (i - 1) * 18, if i % 2 == 1 then -6 else 6; a(b - 1, x); a(b + 15.5, x) end; listo(8)
z = f(9); a(z - 2); for i = 1, 4 do A.corre({ { z + i * 15 - 7.5, 6.5 }, { z + i * 15 + 7.5, 6.5 } }) end; listo(9)
z = f(10); a(z + 12, -21); a(z + 9, 0); a(z + 12, 21); A.corre({ { z + 38, 21 }, { z + 40, 0 } }); assert(T.estado().puertas["PuertaG" .. T.estado().etapa], "llaves"); a(z + 52); T.paso(0, 0, true); T.esperar(0.8); listo(10)
z = f(11); a(z + 6)
do
	local l = A.piezas("Piso", z + 8, z + 106)
	for i, p in l do
		if p.Size.X == 10 then
			while not p.CanCollide or p.Transparency > 0.2 do T.paso(0, 0, false) end
			A.vuela(p.Position.Z); a(p.Position.Z + 2.5)
		end
	end
end
listo(11)
z = f(12); puerta(z + 42); alternas(z + 50, z + 95); a(z + 98); A.corre({ { z + 141, 6.5 } }); A.corre({ { z + 157, 6.5 } }); a(z + 159, 0); T.paso(0, 0, true); T.esperar(0.6); listo(12)
z = f(13); a(z - 2)
do
	local brazo
	for _, p in m.peligros do if p.parte.Size.X == 60 then brazo = p.parte end end
	local s, n = T.saltos(), 0
	while T.estado().olas < 30 do
		local c = brazo.CFrame * T.Vector3.new(0, 0, if n < 0 then 14 else -14)
		local d = T.Vector3.new(c.X - T.raiz.Position.X, 0, c.Z - T.raiz.Position.Z)
		if n == 0 and c.Z > z + 21 then T.paso(0, 0, false); A.espera = (A.espera or 0) + 1; assert(A.espera < 600, "sin entrada") else
			n += 1
			local u = if d.Magnitude > 0.27 then d.Unit * 16 else d / T.DT
			T.paso(u.X, u.Z, false)
		end
		assert(T.saltos() == s, "murió en la arena"); assert(n < 3000)
	end
	A.corre({ { z + 65, 4 } })
end
listo(13); assert(T.estado().reliquias == 3, "faltan reliquias"); A.fin()
