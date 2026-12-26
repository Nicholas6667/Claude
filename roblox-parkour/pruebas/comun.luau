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
cargarModulo("src/server/Mundo2.luau").construir(Config, Espejo, real, real.finZ + 120)
assert(#real.bases == #Config.Niveles, "faltan bases")
print("Mapa real:", #real.carpeta:GetDescendants(), "piezas;", #real.bases, "bases")

-- Instancias simuladas
local partes = {}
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
	p.Destroy = function() partes[o] = nil end
	if clase == "RemoteEvent" then p.OnServerEvent = senal(); p.FireClient = function(_, _, e) p.ultimo = e end end
	if clase == "Part" then partes[o] = true end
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
	RunService = { Heartbeat = latido },
	ReplicatedStorage = { WaitForChild = function(_, n) return n end },
	DataStoreService = { GetDataStore = function() return {
		GetAsync = function(_, k) return guardado[k] end,
		UpdateAsync = function(_, k, f) guardado[k] = f(guardado[k]) end,
	} end },
}
cargarModulo("src/server/Principal.server.luau", {
	game = { GetService = function(_, n) return servicios[n] end, BindToClose = function() end },
	workspace = {}, Instance = { new = nueva }, warn = print,
	script = { Parent = { WaitForChild = function(_, n) return n end } },
	require = function(n)
		return if n == "Config" then Config elseif n == "Espejo" then Espejo elseif n == "Mundo2" then mundo2 else constructor
	end,
	-- El guardado automático (90 s) no corre aquí
	task = { spawn = function(f, ...) task.spawn(f, ...) end, wait = function(t) if t == 90 then coroutine.yield() end end },
})

-- Robot
local DT, G = 1 / 60, 196.2
local VSALTO = math.sqrt(2 * G * 7.2)
local raiz = { Position = Vector3.new(0, 50, 0), Size = Vector3.new(2, 2, 1) }
local vy, saltos = 0, 0
local humanoide = { Health = 100, HipHeight = 2, Died = senal() }
local personaje = {
	WaitForChild = function(_, n) return if n == "Humanoid" then humanoide else raiz end,
	FindFirstChild = function() return raiz end,
	FindFirstChildOfClass = function() return humanoide end,
	PivotTo = function(_, cf) raiz.Position = cf.Position; vy = 0; saltos += 1 end,
}
local jugador = { UserId = 1, Character = personaje, CharacterAdded = senal() }

local R = 0.75
local function solapa(p, pos, y0, y1)
	if not p.CanCollide then return false end
	local c, t = p.Position, p.Size / 2
	return math.abs(pos.X - c.X) < t.X + R and math.abs(pos.Z - c.Z) < t.Z + R and y1 > c.Y - t.Y and y0 < c.Y + t.Y
end
local function choca(pos, soloPiso)
	local y0 = pos.Y - 3
	local puertas = remotos.Estado and remotos.Estado.ultimo and remotos.Estado.ultimo.puertas or {}
	for p in partes do
		if not puertas[p.Name] and not (soloPiso and p.Name == "Lava") and solapa(p, pos, y0 + 0.01, y0 + 5) then return p end
	end
end
local function estado() return remotos.Estado.ultimo end
local segundos = 0
local function paso(dx, dz, saltar)
	local pos = raiz.Position
	local abajo = choca(pos - Vector3.new(0, 0.1, 0))
	if abajo and vy <= 0 then
		vy = 0
		if saltar then vy = VSALTO end
	else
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
		if vy < 0 then pos = Vector3.new(pos.X, golpe.Position.Y + golpe.Size.Y / 2 + 3, pos.Z) end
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
		local v = math.min(16, m / DT)
		local orilla = not choca(pos + Vector3.new(ux * 0.4, -0.5, uz * 0.4), true)
		bloqueado = paso(ux * v, uz * v, salta ~= false and (orilla or bloqueado))
		if saltos > antes then esperar(0.1); return "muere" end
	end
	return "atorado"
end
local function espera(esperado, x, z, salta)
	local r = ir(x, z, salta)
	if r ~= esperado then
		error(string.format("nivel %d: esperaba %s y fue %s; pos=%s ecos=%d", estado().etapa, esperado, r, tostring(raiz.Position), estado().ecos), 2)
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
	Vector3 = Vector3, DT = DT,
}
