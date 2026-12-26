local A = require("./ayuda")
local T, a, f, listo = A.T, A.a, A.f, A.listo
local m = A.mundo(7)
local V, I = T.Vector3, T.Iman
local lanza = 0
local objetivo, ultimo, tiempo, soltado = nil, nil, 0, -9
local function iman()
	local p = I.elegir(m.imanes, T.raiz.Position, V.new(0, 0, 1), if T.segundos() - soltado < 1.2 then ultimo else nil)
	if p then objetivo, ultimo, tiempo = p, p, 0 end
	return p
end
T.cadaPaso(function()
	if lanza > 0 then lanza -= T.DT; return V.new(0, I.Sube, I.Lanza) end
	if not objetivo then return end
	local d = objetivo.Position - T.raiz.Position
	tiempo += T.DT
	if d.Magnitude < I.Llegada or tiempo > 1.2 then
		objetivo, soltado = nil, T.segundos(); lanza = I.TiempoLanza
		return
	end
	return d.Unit * I.Velocidad
end)
-- Usa n imanes y aterriza después de z
local function vuelo(n, z, x)
	assert(iman(), "sin imán a la mano en nivel " .. T.estado().etapa - A.i0); n -= 1
	A.vuela(z, x, function() if n > 0 and not objetivo and T.segundos() - soltado > 0.25 and iman() then n -= 1 end end)
end
local function falla(z)
	for _, p in m.imanes do if math.abs(p.Position.Z - z) < 1 then while p.Transparency < 0.6 do T.paso(0, 0, false) end; while p.Transparency > 0.4 do T.paso(0, 0, false) end end end
end
local function prensas(z, n, d) for i = 1, n do A.corre({ { z + i * d - 6 }, { z + i * d + 6 } }) end end
local z = f(1); T.espera("muere", 0, z + 45); a(z + 8); vuelo(1, z + 43); listo(1)
z = f(2); a(z + 8); vuelo(2, z + 69); listo(2)
z = f(3); a(z + 2); prensas(z, 4, 14); listo(3)
z = f(4); a(z + 6); vuelo(1, z + 25); a(z + 34); vuelo(1, z + 53); listo(4)
z = f(5); a(z + 4); A.corre({ { z + 24, 6.5 } }); A.corre({ { z + 46, 6.5 } }); listo(5)
z = f(6); a(z + 8); falla(z + 28); vuelo(1, z + 43); a(z + 54); falla(z + 74); vuelo(1, z + 89); listo(6)
z = f(7); a(z + 6); T.paso(0, 0, true); T.esperar(1); assert(T.estado().reliquias == 1, "reliquia 1"); for i = 1, 5 do A.corre({ { z + i * 12 - 4, 6.5 }, { z + i * 12 + 4, 6.5 } }) end; listo(7)
z = f(8); a(z + 8); vuelo(4, z + 109, 0); listo(8)
z = f(9); a(z + 3); prensas(z + 6, 3, 14); a(z + 60); A.corre({ { z + 86, 6.5 } }); listo(9)
z = f(10); a(z + 8); vuelo(1, z + 43); a(z + 50, -6); a(z + 52, -6); A.corre({ { z + 62, 6 } }); assert(T.estado().puertas["PuertaG" .. T.estado().etapa], "llaves"); listo(10)
z = f(11); for i = 0, 3 do a(z + 8 + i * 41 + (if i > 0 then 1 else 0)); vuelo(1, z + 43 + i * 41) end; T.paso(0, 0, true); T.esperar(1); listo(11)
z = f(12); a(z + 2); prensas(z, 2, 13); a(z + 36); falla(z + 56); vuelo(1, z + 71); A.corre({ { z + 90, 6.5 } }); a(z + 88, 0); vuelo(1, z + 107); a(z + 114); T.paso(0, 0, true); T.esperar(1); a(z + 120); vuelo(2, z + 181); listo(12)
z = f(13); a(z + 6)
do local s = T.saltos(); T.esperar(12); assert(T.saltos() > s, "el metal no alcanzó") end
local margen = math.huge
for i = 0, 7 do a(z + 10 + i * 28); vuelo(1, z + 29 + i * 28); margen = math.min(margen, T.raiz.Position.Y - 3 - m.caza.pos) end
print(string.format("Metal: ventaja mínima %.0f studs", margen))
listo(13)
assert(T.estado().reliquias == 3, "faltan reliquias")
A.fin()
