local A = require("./ayuda")
local T, a, f, listo = A.T, A.a, A.f, A.listo
local m = A.mundo(3)
local function talla(g) if (T.escala() > 1) ~= g then T.accion("tamano") end; assert((T.escala() > 1) == g, "no cambió") end
T.cadaPaso(function()
	if T.escala() >= 1 then return end
	local p = T.raiz.Position
	for _, v in m.viento do
		if p.Z > v.z0 and p.Z < v.z1 and math.abs(p.X) < 7 and p.Y - 1.2 < v.y then T.ponerVy(30) end
	end
end)
local z = f(1); assert(T.ir(0, z + 30) == "atorado"); a(z + 5); talla(false); a(z + 18); T.accion("tamano"); assert(T.escala() < 1, "creció en el túnel"); listo(1)
z = f(2); T.espera("muere", 0, z + 30); talla(true); listo(2)
z = f(3); a(z + 6); talla(false); a(z + 30); talla(true); listo(3)
z = f(4); T.accion("borrar"); talla(true)
do local s = T.saltos(); a(z + 15); T.esperar(1.5); assert(T.saltos() > s, "la galleta aguantó") end
a(z + 4); T.paso(0, 0, true); T.esperar(1); assert(T.estado().reliquias == 1, "reliquia 1")
T.esperar(3); talla(false); listo(4)
z = f(5); listo(5)
z = f(6); talla(true); a(z + 23); talla(false); a(z + 46); talla(true); listo(6)
z = f(7); talla(false); for i = 1, 4 do A.corre({ { z + i * 14 - 5, 6 }, { z + i * 14 + 5, 6 } }) end; listo(7)
z = f(8); for i = 1, 4 do a(z + i * 15 - 6.5); A.corre({ { z + i * 15 + 6.5 } }) end; listo(8)
z = f(9); talla(true); a(z + 28); talla(false); listo(9)
z = f(10); a(z + 18); a(z + 33); talla(true); a(z + 40, 5); T.paso(0, 0, true); T.esperar(1); talla(false)
A.corre({ { z + 48, -6 }, { z + 54, -6 }, { z + 60, -6 } }); listo(10)
z = f(11); talla(true); a(z + 21); talla(false); a(z + 41); talla(true); a(z + 55); talla(false); a(z + 75); talla(true); listo(11)
z = f(12); a(z + 5); talla(false); a(z + 28); talla(true); a(z + 67); talla(false); a(z + 118); A.corre({ { z + 133 } }); listo(12)
z = f(13); a(z + 6)
do local s = T.saltos(); T.esperar(8); assert(T.saltos() > s, "el gato no atrapó") end
a(z - 3); talla(true); a(z + 5)
for i = 0, 3 do
	local b = z + 12 + i * 63
	a(b - 4); talla(false); a(b + 13); talla(true); a(b + 55)
end
listo(13); A.fin()
