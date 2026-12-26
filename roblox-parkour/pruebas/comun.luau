-- Robot que juega contra la lógica real. Lo usan robot.luau (mundo 1) y robot2.luau (mundo 2).
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local task = require("@lune/task")
local roblox = require("@lune/roblox")
local Vector3, CFrame = roblox.Vector3, roblox.CFrame

local function cargarModulo(ruta, extra)
	local env = {
		Vector3 = Vector3, CFrame = CFrame, Color3 = roblox.Color3, UDim2 = roblox.UDim2, UDim = roblox.UDim,
		Vector2 = roblox.Vector2, Enum = roblox.Enum, Instance = roblox.Instance, task = task,
		Random = { new = function() return { NextNumber = function(_, a, b) return a + (b - a) * math.random() end } end },
	}
	for k, v in extra or {} do env[k] = v end
	return luau.load(luau.compile(fs.readFile(ruta)), { debugName = ruta, environment = env, injectGlobals = true })()
end
luau.compile(fs.readFile("src/client/Interfaz.client.luau"))
local Config = cargarModulo("src/shared/Config.luau")
local Espejo = cargarModulo("src/shared/Espejo.luau")
local real = cargarModulo("src/server/Constructor.luau").construir(Config)
local Linterna = cargarModulo("src/shared/Linterna.luau")
local Iman = cargarModulo("src/shared/Iman.luau")
do
	local z = cargarModulo("src/server/Mundo2.luau").construir(Config, Espejo, real, real.finZ + 120)
	for n = 3, 8 do
		z = cargarModulo("src/server/mundos/Mundo" .. n .. ".luau")(cargarModulo("src/server/Kit.luau"), Config, real, z + 120)
	end
	for i, m in Config.Mundos do
		local n = 0
		for _, x in real.reliquias do if x.mundo == i then n += 1 end end
		assert(n == 3, "reliquias mundo " .. i .. ": " .. n)
	end
end
assert(#real.bases == #Config.Niveles, "faltan bases")
print("Mapa real:", #real.carpeta:GetDescendants(), "piezas;", #real.bases, "bases")

-- Instancias simuladas
local partes = {}
local cercanas, centroZ = nil, 0 -- piezas cerca del robot
local function senal()
	local fs_ = {}
	return { Connect = function(_, f) table.insert(fs_, f) end, Fire = function(_, ...) for _, f in fs_ do f(...) end end }
end
local remotos = {}
local function nueva(clase)
	local p = { ClassName = clase, CanCollide = true, Anchored = false, Transparency = 0 }
	local o = setmetatable({}, {
		__index = function(_, k) return p[k] end,
		__newindex = function(_, k, v)
			p[k] = v
			if k == "CFrame" then p.Position = v.Position end
			if k == "Name" then remotos[v] = p end
		end,
	})
	p.Destroy = function() partes[o] = nil; cercanas = nil end
	if clase == "RemoteEvent" then p.OnServerEvent = senal(); p.FireClient = function(_, _, e) p.ultimo = e end end
	if clase == "Part" then partes[o] = true; cercanas = nil end
	return o
end

local latido, entra, sale = senal(), senal(), senal()
local guardado = {}
local constructor, mapa
constructor = cargarModulo("src/server/Constructor.luau", { Instance = { new = nueva } })
local mundo2 = cargarModulo("src/server/Mundo2.luau", { Instance = { new = nueva } })
local original = constructor.construir
constructor = { construir = function(c) mapa = original(c); return mapa end }
local servicios = {
	Players = { PlayerAdded = entra, PlayerRemoving = sale, GetPlayers = function() return {} end },
	RunService = { Heartbeat = latido, IsStudio = function() return false end },
	ReplicatedStorage = { WaitForChild = function(_, n) return n end },
	DataStoreService = { GetDataStore = function() return {
		GetAsync = function(_, k) return guardado[k] end,
		UpdateAsync = function(_, k, f) guardado[k] = f(guardado[k]) end,
	} end },
}
cargarModulo("src/server/Principal.server.luau", {
	game = { GetService = function(_, n) return servicios[n] end, BindToClose = function() end },
	workspace = {}, Instance = { new = nueva }, warn = print,
	script = { Parent = { WaitForChild = function(_, n)
		return if n == "Mundos" then { WaitForChild = function(_, x) return x end } else n
	end } },
	require = function(n)
		return if n == "Config" then Config elseif n == "Espejo" then Espejo elseif n == "Mundo2" then mundo2 elseif n == "Constructor" then constructor elseif n == "Kit" or n == "Motor" then cargarModulo("src/server/" .. n .. ".luau", { Instance = { new = nueva }, workspace = {}, warn = print }) else cargarModulo("src/server/mundos/" .. n .. ".luau", { Instance = { new = nueva } })
	end,
	-- El guardado automático (90 s) no corre aquí
	task = { spawn = function(f, ...) task.spawn(f, ...) end, wait = function(t) if t == 90 then coroutine.yield() end end },
})

-- Robot
local DT, G = 1 / 60, 196.2
local E = 1 -- tamaño del robot
local antesDePaso -- poderes que actúan en cada paso
local raiz = { Position = Vector3.new(0, 50, 0), Size = Vector3.new(2, 2, 1) }
local vy, saltos = 0, 0
local raizReal = raiz
raiz = setmetatable({}, {
	__index = function(_, k) return if k == "CFrame" then CFrame.new(raizReal.Position) else raizReal[k] end,
	__newindex = function(_, k, v) if k == "CFrame" then raizReal.Position = v.Position else raizReal[k] = v end end,
})
local humanoide = { WalkSpeed = 16, JumpHeight = 7.2, Health = 100, HipHeight = 2, Died = senal() }
local ultimaMuerte
local personaje = {
	WaitForChild = function(_, n) return if n == "Humanoid" then humanoide else raiz end,
	FindFirstChild = function() return raiz end,
	FindFirstChildOfClass = function() return humanoide end,
	PivotTo = function(_, cf) ultimaMuerte = raiz.Position; raiz.Position = cf.Position; vy = 0; saltos += 1 end,
	ScaleTo = function(_, e) E = e; raiz.Size = Vector3.new(2, 2, 1) * e end,
}
local jugador = { UserId = 1, Character = personaje, CharacterAdded = senal() }

local R = 0.75
local function solapa(p, pos, y0, y1)
	if not p.CanCollide then return false end
	local c, t = p.Position, p.Size / 2
	return math.abs(pos.X - c.X) < t.X + R * E and math.abs(pos.Z - c.Z) < t.Z + R * E and y1 > c.Y - t.Y and y0 < c.Y + t.Y
end
local function choca(pos, soloPiso)
	local y0 = pos.Y - 3 * E
	local puertas = remotos.Estado and remotos.Estado.ultimo and remotos.Estado.ultimo.puertas or {}
	if not cercanas or math.abs(pos.Z - centroZ) > 25 then
		cercanas, centroZ = {}, pos.Z
		for p in partes do
			if math.abs(p.Position.Z - pos.Z) < 45 + p.Size.Z / 2 and p.Name ~= "Guardian" then table.insert(cercanas, p) end
		end
	end
	for _, p in cercanas do
		if not puertas[p.Name] and not (soloPiso and p.Name == "Lava") and solapa(p, pos, y0 + 0.01, y0 + 5 * E) then return p end
	end
end
local function estado() return remotos.Estado.ultimo end
local segundos = 0
local function paso(dx, dz, saltar)
	local empuje
	if antesDePaso then empuje = antesDePaso() end
	if empuje then dx, dz, vy = empuje.X, empuje.Z, empuje.Y end
	local pos = raiz.Position
	local abajo = choca(pos - Vector3.new(0, 0.1, 0))
	if abajo and vy <= 0 then
		vy = 0
		if saltar then vy = math.sqrt(2 * G * humanoide.JumpHeight) end
	elseif not empuje then
		vy -= G * DT
	end
	local bloqueado = false
	if abajo and abajo.AssemblyLinearVelocity then dz += abajo.AssemblyLinearVelocity.Z end
	for _, m in { Vector3.new(dx * DT, 0, 0), Vector3.new(0, 0, dz * DT) } do
		if m.Magnitude > 0 then
			if choca(pos + m) then bloqueado = true else pos += m end
		end
	end
	local ny = pos + Vector3.new(0, vy * DT, 0)
	local golpe = choca(ny)
	if golpe then
		if vy < 0 then pos = Vector3.new(pos.X, golpe.Position.Y + golpe.Size.Y / 2 + 3 * E, pos.Z) end
		vy = 0
	else
		pos = ny
	end
	raiz.Position = pos
	segundos += DT
	latido:Fire(DT)
	return bloqueado, abajo ~= nil
end
local function esperar(t) for _ = 1, t / DT do paso(0, 0, false) end end

-- Camina a (x,z). Salta en orillas y obstáculos. Devuelve "llega", "muere" o "atorado".
local function ir(x, z, salta)
	local antes, inicio, bloqueado = saltos, segundos, false
	while segundos - inicio < 25 do
		local pos = raiz.Position
		local dx, dz = x - pos.X, z - pos.Z
		local m = math.sqrt(dx * dx + dz * dz)
		if m < 0.4 then return "llega" end
		local ux, uz = dx / m, dz / m
		local v = math.min(humanoide.WalkSpeed, m / DT)
		local orilla = not choca(pos + Vector3.new(ux * 0.4, -0.5, uz * 0.4), true)
		bloqueado = paso(ux * v, uz * v, salta ~= false and (orilla or bloqueado))
		if saltos > antes then esperar(0.1); return "muere" end
	end
	return "atorado"
end
local function espera(esperado, x, z, salta)
	local r = ir(x, z, salta)
	if r ~= esperado then
		error(string.format("nivel %d: esperaba %s y fue %s; pos=%s ecos=%d; última salida en z+%.0f y=%.0f x=%.0f", estado().etapa, esperado, r, tostring(raiz.Position), estado().ecos, ultimaMuerte.Z - mapa.bases[estado().etapa].z1, ultimaMuerte.Y - mapa.bases[estado().etapa].y, ultimaMuerte.X), 2)
	end
end
local function accion(n) esperar(0.5); remotos.Accion.OnServerEvent:Fire(jugador, n); esperar(0.3) end
local function fin(i) return mapa.bases[i].z1 end
local function meta(i) return mapa.bases[i + 1].z0 + 5 end
local function pasado(i)
	esperar(0.2)
	assert(estado().etapa == i + 1, "no avanzó del nivel " .. i)
	print(string.format("  nivel %2d superado (%.0f s, %d muertes)", i, segundos, estado().muertes))
end

-- Igual que el cliente: pasa al punto equivalente de la ciudad volteada
local function voltear()
	raiz.Position = Espejo.punto(raiz.Position, mapa.m2.sumaY)
	vy = -vy
end
return {
	entra = entra, sale = sale, jugador = jugador, raiz = raiz, guardado = guardado, mapa = mapa,
	estado = estado, paso = paso, esperar = esperar, ir = ir, espera = espera, accion = accion,
	fin = fin, meta = meta, pasado = pasado, voltear = voltear, Espejo = Espejo, choca = choca,
	saltos = function() return saltos end, segundos = function() return segundos end,
	Vector3 = Vector3, DT = DT, Config = Config, Linterna = Linterna, Iman = Iman, partes = partes, remotos = remotos,
	escala = function() return E end, vy = function() return vy end, ponerVy = function(v) vy = v end,
	cadaPaso = function(f) antesDePaso = f end, humanoide = humanoide,
}
