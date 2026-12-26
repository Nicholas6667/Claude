-- Ejecuta la interfaz con instancias reales y prueba los 8 poderes. `lune run pruebas/pantalla`
local fs, luau, R = require("@lune/fs"), require("@lune/luau"), require("@lune/roblox")
local V, CF, Inst = R.Vector3, R.CFrame, R.Instance
local function senal()
	local l = {}
	return { Connect = function(_, f) table.insert(l, f) end, Fire = function(_, ...) for _, f in l do f(...) end end }
end
local botones, enviados = {}, {}
-- Envuelve instancias para tener eventos en los botones
local function nueva(clase)
	local real = Inst.new(clase)
	local ev = senal()
	local o = setmetatable({}, {
		__index = function(_, k)
			if k == "Activated" then return ev end
			if k == "Play" then return function() end end
			if k == "Destroy" then return function() real:Destroy() end end
			if k == "_real" then return real end
			if k == "SpotLight" then return real:FindFirstChildOfClass("SpotLight") end
			return real[k]
		end,
		__newindex = function(_, k, v)
			-- Estos objetos simulados no pueden ser padre de instancias reales
			if k == "Parent" and type(v) == "table" then v = v._real end
			if (k == "Attachment0" or k == "Attachment1") then v = v._real end
			real[k] = v
		end,
	})
	if clase == "TextButton" then table.insert(botones, o) end
	return o
end
local base = { Vector3 = V, Vector2 = R.Vector2, CFrame = CF, Color3 = R.Color3, UDim2 = R.UDim2, UDim = R.UDim, Enum = R.Enum,
	ColorSequence = R.ColorSequence, NumberSequence = R.NumberSequence, Random = { new = function() return { NextNumber = function(_, a) return a end } end } }
local function carga(ruta, extra)
	local env = table.clone(base); env.Instance = Inst
	for k, v in extra or {} do env[k] = v end
	return luau.load(luau.compile(fs.readFile(ruta)), { debugName = ruta, environment = env, injectGlobals = true })()
end
local mods = { Config = carga("src/shared/Config.luau"), Espejo = carga("src/shared/Espejo.luau"), Linterna = carga("src/shared/Linterna.luau"), Iman = carga("src/shared/Iman.luau") }
local mapa = carga("src/server/Constructor.luau").construir(mods.Config)
local z = carga("src/server/Mundo2.luau").construir(mods.Config, mods.Espejo, mapa, mapa.finZ + 120)
for n = 3, 8 do z = carga("src/server/mundos/Mundo" .. n .. ".luau")(carga("src/server/Kit.luau"), mods.Config, mapa, z + 120) end

-- Lune no calcula Position a partir de CFrame
for _, p in mapa.carpeta:GetDescendants() do if p:IsA("BasePart") then p.Position = p.CFrame.Position end end

local raiz = { Position = V.new(0, 0, 0), Size = V.new(2, 2, 1), AssemblyLinearVelocity = V.new(0, 0, 0), trail = Inst.new("Part") }
local rz = setmetatable({}, {
	__index = function(_, k)
		if k == "CFrame" then return CF.new(raiz.Position) end
		if k == "FindFirstChild" then return function() return nil end end
		if k == "_real" then return raiz.trail end
		return raiz[k]
	end,
	__newindex = function(_, k, v) if k == "CFrame" then raiz.Position = v.Position else raiz[k] = v end end,
})
local hum = { Health = 100, HipHeight = 2, MoveDirection = V.new(0, 0, 1), FloorMaterial = R.Enum.Material.Slate, ChangeState = function() end }
local personaje = { FindFirstChild = function() return rz end, FindFirstChildOfClass = function() return hum end, WaitForChild = function() return rz end }
local gui = Inst.new("Folder")
local latido, estado = senal(), senal()
local acciones = {}
local servicios = {
	Players = { LocalPlayer = { Character = personaje, WaitForChild = function() return gui end } },
	ReplicatedStorage = { WaitForChild = function(_, n) return if n == "Estado" then { OnClientEvent = estado } elseif n == "Accion" then { FireServer = function(_, a) table.insert(enviados, a) end } else n end },
	ContextActionService = { BindAction = function(_, n, f) acciones[n] = f end },
	TweenService = { Create = function() return { Play = function() end, Cancel = function() end } end },
	RunService = { Heartbeat = latido, BindToRenderStep = function() end },
	Lighting = Inst.new("Lighting"),
}
local camara = { CFrame = CF.lookAt(V.new(0, 5, -10), V.new(0, 0, 0)) }
local reloj = 100
-- Atributos que en Roblox existen y aquí se simulan: Part.SpotLight por nombre
carga("src/client/Interfaz.client.luau", {
	game = { GetService = function(_, n) return servicios[n] end }, require = function(n) return mods[n] end,
	workspace = { CurrentCamera = camara, FindFirstChild = function(_, n) return if n == "Mundo1" then mapa.carpeta else nil end, GetPartBoundsInBox = function() return {} end },
	Instance = { new = function(c) return nueva(c) end }, TweenInfo = { new = function() end }, OverlapParams = { new = function() return {} end },
	task = { spawn = function(f, ...) coroutine.wrap(f)(...) end, wait = function() coroutine.yield() end },
	os = { clock = function() return reloj end },
})
local function paso(n) for _ = 1, n or 1 do reloj += 1 / 60; latido:Fire(1 / 60) end end
local function manda(mundo, extra)
	local info = mods.Config.Mundos[mundo]
	for etapa = info.inicio, info.fin do
		local e = { etapa = etapa, mundo = mundo, abierto = 8, sumaY = mapa.m2.sumaY, ecos = 0, muertes = 0, reliquias = 0, olas = 0, resistencia = 0, llaves = { false, false, false }, puertas = { ["PuertaG" .. etapa] = true }, estela = false, mejorTiempo = 65 }
		for k, v in extra or {} do e[k] = v end
		estado:Fire(e); paso()
	end
	raiz.Position = V.new(0, mapa.bases[info.inicio].y + 3, mapa.bases[info.inicio].z0 + 7)
	raiz.AssemblyLinearVelocity = V.new(0, 0, 0)
end
local function Q() reloj += 1; acciones.principal(nil, R.Enum.UserInputState.Begin) end
manda(1); Q(); assert(enviados[#enviados] == "congelar")
manda(2); Q(); assert(raiz.Position.X == 400, "voltear"); paso(20)
manda(3, { viento = true }); Q(); assert(enviados[#enviados] == "tamano")
do local v = mapa.mundos[3].viento[1]; raiz.Position = V.new(0, v.y - 5, (v.z0 + v.z1) / 2); paso(); assert(raiz.AssemblyLinearVelocity.Y == 30, "viento"); raiz.Position = V.new(0, v.y + 3, (v.z0 + v.z1) / 2); raiz.AssemblyLinearVelocity = V.new(0, 0, 0); paso(); assert(raiz.AssemblyLinearVelocity.Y == 0, "viento muy alto") end
manda(4); Q(); assert(raiz.Position.X == 400, "viajar"); Q(); assert(raiz.Position.X == 0)
manda(5); Q(); paso(); assert(raiz.AssemblyLinearVelocity.Z == 70, "impulso")
do paso(30); local b = mapa.mundos[5].bocinas[1].parte.Position; raiz.Position = b + V.new(0, 3, 0); raiz.AssemblyLinearVelocity = V.new(0, 0, 0); paso(); assert(raiz.AssemblyLinearVelocity.Y == 95, "bocina") end
manda(6); camara.CFrame = CF.lookAt(V.new(0, 5, -10), V.new(0, 0, 10)); paso()
local solar, minimo
for _, p in mapa.carpeta:FindFirstChild("Mundo6"):GetChildren() do if p.Name == "Solar" and (not minimo or p.Position.Z < minimo) then solar, minimo = p, p.Position.Z end end
raiz.Position = V.new(0, solar.Position.Y + 3, solar.Position.Z - 15); paso(); assert(solar.CanCollide, "linterna"); Q(); paso(200); assert(not solar.CanCollide, "apagar")
manda(7); raiz.Position = mapa.mundos[7].imanes[1].Position - V.new(0, 14, 20); Q(); paso(); assert(raiz.AssemblyLinearVelocity.Magnitude > 70, "imán")
raiz.Position = mapa.mundos[7].imanes[1].Position - V.new(0, 0, 3); paso(2); assert(raiz.AssemblyLinearVelocity.Y == mods.Iman.Sube, "lanza")
manda(8, { estela = true, mensaje = "hola" }); Q(); assert(enviados[#enviados] == "cambio")
for _, b in botones do b.Activated:Fire() end
print("PANTALLA BIEN:", #botones, "botones,", #gui:GetDescendants(), "elementos")
