-- Ayudas para los robots de los mundos 3 al 8.
local T = require("./comun")
local A = { T = T, margen = 0.8 }
local V = T.Vector3
local raiz, paso, DT = T.raiz, T.paso, T.DT

function A.mundo(n)
	local info = T.Config.Mundos[n]
	T.guardado.j_1 = { etapa = info.inicio, abierto = n, avance = {} }
	T.entra:Fire(T.jugador)
	T.esperar(0.5)
	assert(T.estado().mundo == n)
	A.n, A.m, A.i0 = n, T.mapa.mundos[n], info.inicio - 1
	return A.m
end
function A.f(nivel) return T.fin(A.i0 + nivel) end
function A.a(z, x, salta) T.espera("llega", x or 0, z, salta) end
function A.listo(nivel, x)
	A.a(T.meta(A.i0 + nivel), x)
	T.pasado(A.i0 + nivel)
end
-- Se queda en su lugar aunque haya banda
function A.quieto(z, x)
	local p, b = raiz.Position, T.choca(raiz.Position - V.new(0, 0.1, 0))
	local banda = if b and b.AssemblyLinearVelocity then b.AssemblyLinearVelocity.Z else 0
	paso(math.clamp((x - p.X) / DT, -16, 16), math.clamp((z - p.Z) / DT - banda, -16, 16), false)
end
local function peligro(t, centro, e)
	for _, p in A.m.peligros do
		if math.abs(p.parte.Position.Z - centro.Z) < 60 then
			local activo = true
			if p.mover then activo = p.mover(t, p.parte) end
			if activo then
				local l, s = p.parte.CFrame:PointToObjectSpace(centro), p.parte.Size / 2
				if math.abs(l.X) < s.X + A.margen * e and math.abs(l.Y) < s.Y + 2.4 * e and math.abs(l.Z) < s.Z + A.margen * e then return true end
			end
		end
	end
	return false
end
-- Recorre puntos {z, x} por el piso: busca el momento en que todo el recorrido es seguro
function A.corre(puntos)
	local e, vel = T.escala(), T.humanoide.WalkSpeed
	local ini = raiz.Position
	local banda = 0
	local function seguro(espera)
		local t, p = T.segundos(), ini
		for _ = 1, espera / 0.05 do
			if peligro(t, p - V.new(0, 0.5 * e, 0), e) then return false end
			t += 0.05
		end
		for _, q in puntos do
			local destino = V.new(q[2] or 0, ini.Y, q[1])
			while (destino - p).Magnitude > 0.4 do
				local piso = T.choca(p - V.new(0, 0.1, 0))
				banda = if piso and piso.AssemblyLinearVelocity then piso.AssemblyLinearVelocity.Z else 0
				local d = destino - p
				p += d.Unit * math.min(d.Magnitude, vel / 60) + V.new(0, 0, banda / 60)
				t += 1 / 60
				if peligro(t, p - V.new(0, 0.5 * e, 0), e) then return false end
			end
		end
		return true
	end
	local espera
	for d = 0, 120 do
		if seguro(d / 10) then espera = d / 10 break end
	end
	assert(espera, "sin momento seguro en nivel " .. T.estado().etapa - A.i0)
	for _ = 1, espera / DT do A.quieto(ini.Z, ini.X) end
	for _, q in puntos do T.espera("llega", q[2] or 0, q[1], false) end
end
-- Espera a que una pieza intermitente acabe de aparecer
function A.aparece(p)
	local z, x = raiz.Position.Z, raiz.Position.X
	while p.CanCollide do A.quieto(z, x) end
	while not p.CanCollide do A.quieto(z, x) end
end
function A.piezas(nombre, z0, z1)
	local l = {}
	for p in T.partes do
		if p.Name == nombre and p.Position.Z > z0 and p.Position.Z < z1 then table.insert(l, p) end
	end
	table.sort(l, function(a, b) return a.Position.Z < b.Position.Z end)
	return l
end
function A.enPiso() return T.choca(raiz.Position - V.new(0, 0.1, 0)) ~= nil and T.vy() <= 0 end
-- Avanza hacia (z, x) llamando a "hacer(aire)" en cada paso; "aire" = segundos sin tocar piso
function A.vuela(z, x, hacer)
	local s, aire, n = T.saltos(), 0, 0
	while raiz.Position.Z < z or not A.enPiso() do
		local p = raiz.Position
		local orilla = not T.choca(p + V.new(0, -0.5, 0.4), true)
		aire = if A.enPiso() then 0 else aire + DT
		if hacer then hacer(aire) end
		paso(math.clamp(((x or raiz.Position.X) - raiz.Position.X) / DT, -10, 10), if raiz.Position.Z < z then T.humanoide.WalkSpeed else 0, orilla)
		n += 1
		if T.saltos() ~= s or n > 1500 then
			error(string.format("falló el vuelo a z+%.0f en nivel %d; pos %s", z - A.f(T.estado().etapa - A.i0), T.estado().etapa - A.i0, tostring(raiz.Position)), 2)
		end
	end
	T.esperar(0.1)
end
function A.fin()
	local g = T.guardado.j_1
	assert(g.victorias == 1 and g.avance["m" .. A.n] == T.Config.Mundos[A.n].fin, "no guardó la victoria")
	if A.n < 8 then
		T.ir(0, T.mapa.portales[A.n] + 3)
		assert(T.estado().mundo == A.n + 1, "el portal no funcionó")
	end
	print("TODO BIEN mundo " .. A.n)
end
return A
