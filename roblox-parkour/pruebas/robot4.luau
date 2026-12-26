local A = require("./ayuda")
local T, f = A.T, A.f
local m = A.mundo(4)
local raiz, V = T.raiz, T.Vector3
local function fut() return raiz.Position.X > 200 end
local function v() raiz.Position += V.new(if fut() then -400 else 400, 0, 0) end
local function epoca(x) if (x == "f") ~= fut() then v() end; T.esperar(0.2) end
local function a(z, x, s) A.a(z, (x or 0) + (if fut() then 400 else 0), s) end
local function listo(n) a(T.meta(A.i0 + n)); T.pasado(A.i0 + n); epoca("p") end
local function salto(z, letra)
	local hecho = false
	A.vuela(z, nil, function(aire) if letra and not hecho and aire > 0.12 then if (letra == "f") ~= fut() then v() end; hecho = true end end)
end
local function turnos(z1)
	local q = {}
	for _, p in m.peligros do
		if p.parte.Name == "Rojo" and p.parte.Position.Z > raiz.Position.Z and p.parte.Position.Z < z1 then q[if p.parte.Position.X > 200 then "f" else "p"] = p end
	end
	while q.p.activo or not q.p.modo do T.paso(0, 0, false) end
	local pausa, s = 0, T.saltos()
	while raiz.Position.Z < z1 do
		pausa -= T.DT
		local mio, otro = if fut() then q.f else q.p, if fut() then q.p else q.f
		if pausa <= 0 and mio.modo == 1 and not otro.activo then v(); pausa = 1 end
		T.paso(0, 16, false); assert(T.saltos() == s, "murió en corriente alterna")
	end
end
local z = f(1); T.espera("muere", 0, z + 45); a(z + 6); epoca("f"); a(z + 40); epoca("p"); listo(1)
z = f(2); for i = 1, 5 do a(z + i * 13 - 5); epoca(if i % 2 == 1 then "f" else "p") end; a(z + 70); listo(2)
z = f(3); for i = 0, 6 do a(z + 8 + i * 11, 0, false); epoca(if i % 2 == 0 then "f" else "p") end; listo(3)
z = f(4); for i = 1, 5 do salto(z + 8 + i * 15 - 6, if i % 2 == 1 then "f" else "p") end; salto(z + 90); listo(4)
z = f(5); epoca("f"); a(z + 3); T.esperar(0.6)
do local hecho; T.paso(0, 0, true); for _ = 1, 60 do T.paso(0, 0, false); if not hecho and T.vy() < 5 then v(); hecho = true end end; assert(T.estado().reliquias == 1, "reliquia 1") end
a(z + 7); epoca("f"); a(z + 17); epoca("p"); a(z + 27); epoca("f"); a(z + 37); epoca("p"); a(z + 47); epoca("f"); listo(5)
z = f(6); a(z + 1); turnos(z + 68); epoca("p"); listo(6)
z = f(7); for i = 1, 7 do salto(z + 10 + i * 12 - 6, if i % 2 == 1 then "f" else "p") end; salto(z + 100); listo(7)
z = f(8); for i = 1, 4 do a(z + i * 15 - 7.5, 6.5); A.corre({ { z + i * 15 + 7.5, 6.5 } }) end; listo(8)
z = f(9); for i = 1, 7 do a(z + i * 11 - 4); epoca(if i % 2 == 1 then "f" else "p") end; a(z + 82); listo(9)
z = f(10); a(z + 8); epoca("f"); a(z + 18); epoca("p"); T.esperar(0.2); a(z + 22, 12); a(z + 30, 12); assert(T.estado().reliquias == 2, "reliquia 2")
epoca("f"); a(z + 31); a(z + 42); epoca("p"); assert(T.estado().puertas["PuertaG" .. T.estado().etapa], "llaves"); listo(10)
z = f(11); do local c = "ffpfppfpf"; for i = 1, #c do salto(z + 8 + i * 14 - 5, c:sub(i, i)) end end; salto(z + 145); listo(11)
z = f(12); a(z + 7); epoca("f"); a(z + 19); epoca("p"); a(z + 28); for i, c in { "p", "f", "p" } do salto(z + 32 + i * 15 - 6, c) end; salto(z + 86); a(z + 91); turnos(z + 129); epoca("p"); a(z + 135); A.corre({ { z + 142 } })
a(z + 145); T.paso(0, 0, true); T.esperar(1); assert(T.estado().reliquias == 3, "reliquia 3"); listo(12)
z = f(13); a(z - 2)
do
	local brazos = {}
	for _, p in m.peligros do if p.parte.Size.X == 51 then brazos[if p.parte.Position.X > 200 then "f" else "p"] = p.parte end end
	local function lejos(letra)
		local p = raiz.Position
		return math.abs(brazos[letra].CFrame:PointToObjectSpace(V.new((p.X > 200 and p.X - 400 or p.X) + (if letra == "f" then 400 else 0), p.Y, p.Z)).Z)
	end
	A.corre({ { z + 17, 11 } })
	local s, n = T.saltos(), 0
	-- Aguanta en su lugar y luego sale, viajando cada vez que se acerca la manecilla
	while raiz.Position.Z < z + 53.5 do
		local yo = if fut() then "f" else "p"
		if lejos(yo) < 5 and lejos(if yo == "f" then "p" else "f") > 7 then v() end
		local sale = T.estado().olas >= 30
		local x = (if fut() then 405 else 5) - raiz.Position.X
		T.paso(if sale then math.clamp(x / T.DT, -4, 4) else 0, if sale then 15 else 0, false); n += 1; assert(T.saltos() == s, "murió con el reloj"); assert(n < 3000)
	end
	epoca("p")
end
listo(13); A.fin()
