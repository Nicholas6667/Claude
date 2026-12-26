-- Lógica del Mundo 1. El servidor decide todo lo importante.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataStoreService = game:GetService("DataStoreService")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local Constructor = require(script.Parent:WaitForChild("Constructor"))

local mapa = Constructor.construir(Config)
mapa.carpeta.Parent = workspace
local carpetaEcos = Instance.new("Folder")
carpetaEcos.Name = "Ecos"
carpetaEcos.Parent = workspace

local estadoRemoto = Instance.new("RemoteEvent")
estadoRemoto.Name = "Estado"
estadoRemoto.Parent = ReplicatedStorage
local accionRemota = Instance.new("RemoteEvent")
accionRemota.Name = "Accion"
accionRemota.Parent = ReplicatedStorage

local TAM = Config.TamanoEco
local META = #mapa.bases
local JEFE = META - 1
local datos = {} -- datos de cada jugador
local reloj = 0
local jefe = { activo = false, z = 0, tiempo = 0, freno = 0 }

---------------------------------------------------------------- Guardado
local almacen
do
	local ok, resultado = pcall(function()
		return DataStoreService:GetDataStore("ParkourEco_v1")
	end)
	if ok then almacen = resultado else warn("Guardado desactivado:", resultado) end
end

local function cargar(jugador)
	if not almacen then return nil, false end
	for intento = 1, 3 do
		local ok, guardado = pcall(function()
			return almacen:GetAsync("j_" .. jugador.UserId)
		end)
		if ok then return guardado, true end
		if intento == 3 then warn("No se pudo cargar el progreso:", guardado) end
		task.wait(1)
	end
	return nil, false
end

local function guardar(jugador)
	local d = datos[jugador]
	-- Si no se pudo cargar, no guardamos: así nunca borramos progreso real
	if not d or not d.cargado then return end
	local ok, err = pcall(function()
		almacen:UpdateAsync("j_" .. jugador.UserId, function(viejo)
			viejo = viejo or {}
			local reliquias = {}
			for i = 1, #mapa.reliquias do
				reliquias[i] = d.reliquias[i] == true or (viejo.reliquias ~= nil and viejo.reliquias[i] == true)
			end
			local tiempo = d.mejorTiempo
			if viejo.mejorTiempo and (not tiempo or viejo.mejorTiempo < tiempo) then tiempo = viejo.mejorTiempo end
			return {
				etapa = d.etapa,
				victorias = math.max(d.victorias, viejo.victorias or 0),
				muertes = math.max(d.muertes, viejo.muertes or 0),
				mejorTiempo = tiempo,
				reliquias = reliquias,
			}
		end)
	end)
	if not ok then warn("No se pudo guardar:", err) end
end

---------------------------------------------------------------- Ayudas
local function contarReliquias(d)
	local n = 0
	for i = 1, #mapa.reliquias do
		if d.reliquias[i] then n += 1 end
	end
	return n
end

local function avisar(jugador, mensaje)
	local d = datos[jugador]
	if not d then return end
	estadoRemoto:FireClient(jugador, {
		etapa = d.etapa, ecos = #d.ecos, muertes = d.muertes,
		reliquias = contarReliquias(d), mejorTiempo = d.mejorTiempo, mensaje = mensaje,
	})
	if d.marcaNivel then d.marcaNivel.Value = d.etapa end
	if d.marcaVictorias then d.marcaVictorias.Value = d.victorias end
end

-- Devuelve la raíz del personaje y la posición de sus pies
local function cuerpo(jugador)
	local personaje = jugador.Character
	local raiz = personaje and personaje:FindFirstChild("HumanoidRootPart")
	local humanoide = personaje and personaje:FindFirstChildOfClass("Humanoid")
	if not raiz or not humanoide or humanoide.Health <= 0 then return nil end
	local altura = if humanoide.HipHeight > 0 then humanoide.HipHeight + raiz.Size.Y / 2 else 3
	return raiz, raiz.Position - Vector3.new(0, altura, 0)
end

local function encima(parte, pos, margen)
	local c, t = parte.Position, parte.Size / 2
	return math.abs(pos.X - c.X) <= t.X + margen and math.abs(pos.Z - c.Z) <= t.Z + margen
end

local function borrarEcos(d)
	for _, eco in d.ecos do eco.caja:Destroy() end
	table.clear(d.ecos)
end

local function enBase(pos)
	for _, b in mapa.bases do
		if pos.Z > b.z0 - 2 and pos.Z < b.z1 + 2 and math.abs(pos.Y - b.y) < 20 then return true end
	end
	return false
end

-- Altura de la superficie más alta que haya debajo de los pies
local function suelo(pies)
	local mejor
	local function probar(parte)
		if not parte.CanCollide or not encima(parte, pies, 0.8) then return end
		local tope = parte.Position.Y + parte.Size.Y / 2
		if tope <= pies.Y + 1.5 and (not mejor or tope > mejor) then mejor = tope end
	end
	for _, p in mapa.solidos do probar(p) end
	for _, d in datos do
		for _, eco in d.ecos do probar(eco.caja) end
	end
	return mejor
end

local function crearEco(jugador, d, pies)
	local tope = suelo(pies)
	if not tope or enBase(pies) then return false end
	local caja = Instance.new("Part")
	caja.Name = "Eco"
	caja.Anchored = true
	caja.Size = TAM
	caja.CFrame = CFrame.new(pies.X, tope + TAM.Y / 2, pies.Z)
	local oro = contarReliquias(d) == #mapa.reliquias
	caja.Color = if oro then Color3.fromRGB(255, 200, 60) else Color3.fromRGB(150, 220, 255)
	caja.Material = Enum.Material.Glass
	caja.Transparency = 0.55
	-- Copia de tu personaje convertida en piedra, solo de adorno
	pcall(function()
		local personaje = jugador.Character
		personaje.Archivable = true
		local copia = personaje:Clone()
		for _, x in copia:GetDescendants() do
			if x:IsA("BasePart") then
				x.Anchored = true
				x.CanCollide = false
				x.CanTouch = false
				x.CanQuery = false
				x.Color = if oro then Color3.fromRGB(230, 170, 40) else Color3.fromRGB(125, 125, 140)
				x.Material = if oro then Enum.Material.Metal else Enum.Material.Slate
			elseif x:IsA("LuaSourceContainer") or x:IsA("Humanoid") or x:IsA("Sound") then
				x:Destroy()
			end
		end
		copia:PivotTo(CFrame.new(pies.X, tope + 3, pies.Z) * CFrame.Angles(0, math.pi, 0))
		copia.Parent = caja
	end)
	caja.Parent = carpetaEcos
	table.insert(d.ecos, { caja = caja })
	if #d.ecos > Config.MaxEcos then
		table.remove(d.ecos, 1).caja:Destroy()
	end
	return true
end

local function colocar(jugador)
	local d = datos[jugador]
	local personaje = jugador.Character
	if not d or not personaje then return end
	local b = mapa.bases[d.etapa]
	local destino = Vector3.new(0, b.y + 4, b.z0 + 7)
	personaje:PivotTo(CFrame.new(destino) * CFrame.Angles(0, math.pi, 0))
	local raiz = personaje:FindFirstChild("HumanoidRootPart")
	if raiz then raiz.AssemblyLinearVelocity = Vector3.zero end
	-- Ignoramos al jugador hasta confirmar que ya llegó
	d.espera = { destino = destino, limite = reloj + 1.5 }
	d.ultimo = nil
end

local function morir(jugador, d, pies, dejaEco)
	d.muertes += 1
	if dejaEco then crearEco(jugador, d, pies) end
	colocar(jugador)
	avisar(jugador)
end

---------------------------------------------------------------- Avance
local function avanzar(jugador, d)
	d.etapa += 1
	borrarEcos(d)
	local mensaje = "¡Punto de control!"
	if d.etapa == META then
		d.victorias += 1
		mensaje = "¡Venciste al Guardián!"
		if d.inicio then
			local t = reloj - d.inicio
			mensaje ..= string.format(" Tiempo: %d:%02d", t // 60, t % 60)
			if not d.mejorTiempo or t < d.mejorTiempo then d.mejorTiempo = t end
			d.inicio = nil
		end
		task.spawn(guardar, jugador)
	end
	avisar(jugador, mensaje)
end

local function revisarJugador(jugador, d)
	local raiz, pies = cuerpo(jugador)
	if not raiz then return end
	if d.espera then
		if (raiz.Position - d.espera.destino).Magnitude < 10 then
			d.espera = nil
		elseif reloj > d.espera.limite then
			colocar(jugador)
			return
		else
			return
		end
	end
	local antes = d.ultimo or pies
	d.ultimo = pies

	-- Siguiente punto de control (siempre en orden)
	local sig = mapa.bases[d.etapa + 1]
	if sig and pies.Z > sig.z0 and pies.Z < sig.z1 and math.abs(pies.X) < 11 and pies.Y > sig.y - 1 and pies.Y < sig.y + 9 then
		avanzar(jugador, d)
		return
	end
	-- Vacío (aquí no queda eco)
	if pies.Y < mapa.bases[d.etapa].y - 40 then
		return morir(jugador, d, pies, false)
	end
	-- Lava
	for _, l in mapa.lavas do
		if pies.Z > l.z0 and pies.Z < l.z1 and math.abs(pies.X) < 22 and pies.Y < l.y + 0.6 and pies.Y > l.y - 6 then
			return morir(jugador, d, Vector3.new(pies.X, l.y + 0.1, pies.Z), true)
		end
	end
	-- Barredoras
	for _, b in mapa.barras do
		local c = b.parte.Position
		if math.abs(pies.X - c.X) < 3.2 and math.abs(pies.Z - c.Z) < 1.6 and math.abs(pies.Y - b.y) < 10 then
			return morir(jugador, d, pies, true)
		end
	end
	-- Rayos: también cuenta si los cruzó de golpe
	for _, r in mapa.rayos do
		local cruza = (antes.Z - r.z) * (pies.Z - r.z) < 0
		if (cruza or math.abs(pies.Z - r.z) < 1) and pies.Y > r.y - 3 and pies.Y < r.y + 14 and pies.X > r.desde and pies.X < r.hasta then
			return morir(jugador, d, Vector3.new(pies.X, pies.Y, r.z), true)
		end
	end
	-- Guardián
	if jefe.activo and d.etapa == JEFE and pies.Z > mapa.jefe.z0 and pies.Z < jefe.z + 3 then
		return morir(jugador, d, pies, true)
	end
	-- Reliquias
	for i, r in mapa.reliquias do
		if not d.reliquias[i] and (raiz.Position - r.posicion).Magnitude < 4.5 then
			d.reliquias[i] = true
			local n = contarReliquias(d)
			avisar(jugador, if n == #mapa.reliquias then "¡Tus ecos ahora son de ORO!" else "Reliquia " .. n .. " de " .. #mapa.reliquias)
		end
	end
end

---------------------------------------------------------------- Mecanismos
local function moverMecanismos()
	for _, p in mapa.parpadeos do
		local t = (reloj + p.fase) % 4
		local visible = t < 2.6
		p.parte.CanCollide = visible
		p.parte.Transparency = if not visible then 0.9 elseif t > 2 then 0.5 else 0
	end
	for _, b in mapa.barras do
		b.parte.CFrame = CFrame.new(math.sin(reloj * b.ritmo + b.fase) * 5.5, b.y, b.z)
	end
	for _, b in mapa.botones do
		b.pulsado = false
		for jugador, d in datos do
			for _, eco in d.ecos do
				if encima(b.parte, eco.caja.Position, 1) and math.abs(eco.caja.Position.Y - TAM.Y / 2 - b.y) < 1 then b.pulsado = true end
			end
			local raiz, pies = cuerpo(jugador)
			if raiz and encima(b.parte, pies, 0) and math.abs(pies.Y - b.y) < 2 then b.pulsado = true end
		end
		b.parte.Color = if b.pulsado then Color3.fromRGB(90, 255, 130) else Color3.fromRGB(255, 200, 60)
	end
	for _, p in mapa.puertas do
		local abierta = true
		for _, b in p.botones do
			if not b.pulsado then abierta = false end
		end
		p.parte.CanCollide = not abierta
		p.parte.Transparency = if abierta then 0.9 else 0.2
	end
	-- Cada rayo llega hasta la primera estatua que encuentre
	for _, r in mapa.rayos do
		local alcance = 8
		for _, d in datos do
			for _, eco in d.ecos do
				local c = eco.caja.Position
				if math.abs(c.Z - r.z) < TAM.Z / 2 and math.abs(c.Y - TAM.Y / 2 - r.y) < 2 then
					alcance = math.min(alcance, c.X * -r.lado)
				end
			end
		end
		-- Coordenada medida desde el emisor: -8 es donde nace, "alcance" donde termina
		local largo = math.max(alcance + 8, 0.1)
		local a, b = 8 * r.lado, -alcance * r.lado
		r.desde, r.hasta = math.min(a, b), math.max(a, b)
		if r.largo ~= largo then
			r.largo = largo
			r.parte.Size = Vector3.new(largo, 14, 0.8)
			r.parte.CFrame = CFrame.new((r.desde + r.hasta) / 2, r.y + 7, r.z)
		end
	end
end

local function moverJefe(dt)
	local j = mapa.jefe
	local corredores = 0
	for jugador, d in datos do
		if d.etapa == JEFE and not d.espera then
			local raiz, pies = cuerpo(jugador)
			if raiz and pies.Z > j.z0 + 2 and pies.Z < j.z1 + 1 then corredores += 1 end
		end
	end
	if not jefe.activo then
		if corredores == 0 then return end
		jefe.activo, jefe.z, jefe.tiempo, jefe.freno = true, j.z0 - 8, 0, 0
	elseif corredores == 0 then
		jefe.activo = false
	end
	jefe.tiempo += dt
	if jefe.activo and jefe.tiempo > Config.EsperaGuardian then
		if jefe.freno > 0 then
			jefe.freno -= dt
		else
			jefe.z += Config.VelocidadGuardian * dt
			for _, d in datos do
				for i = #d.ecos, 1, -1 do
					local c = d.ecos[i].caja.Position
					if c.Z > j.z0 and c.Z < j.z1 and c.Z < jefe.z + 5 then
						table.remove(d.ecos, i).caja:Destroy()
						jefe.freno += Config.FrenoPorEco
					end
				end
			end
		end
	end
	-- La reja evita que alguien entre a media persecución
	local cerrada = jefe.activo and jefe.tiempo > 3
	j.reja.CanCollide = cerrada
	j.reja.Transparency = if cerrada then 0.5 else 1
	local t = if jefe.activo then 0 else 1
	j.guardian.Transparency = t
	j.guardian.CFrame = CFrame.new(0, j.y + 15, jefe.z)
	for _, ojo in j.ojos do
		ojo.parte.Transparency = t
		ojo.parte.Color = if jefe.freno > 0 then Color3.fromRGB(120, 200, 255) else Color3.fromRGB(255, 95, 20)
		ojo.parte.CFrame = CFrame.new(ojo.x, j.y + 21, jefe.z + 3.3)
	end
end

---------------------------------------------------------------- Jugadores
local function alEntrar(jugador)
	if datos[jugador] then return end
	local d = { etapa = 1, ecos = {}, muertes = 0, victorias = 0, reliquias = {}, cargado = false, ultimaAccion = 0 }
	datos[jugador] = d
	local marcas = Instance.new("Folder")
	marcas.Name = "leaderstats"
	d.marcaNivel = Instance.new("IntValue")
	d.marcaNivel.Name = "Nivel"
	d.marcaNivel.Parent = marcas
	d.marcaVictorias = Instance.new("IntValue")
	d.marcaVictorias.Name = "Victorias"
	d.marcaVictorias.Parent = marcas
	marcas.Parent = jugador

	-- Mientras carga, el jugador no puede avanzar
	d.espera = { destino = Vector3.new(0, -1e6, 0), limite = math.huge }
	local guardado, ok = cargar(jugador)
	if datos[jugador] ~= d then return end
	d.cargado = ok
	if guardado then
		d.etapa = math.clamp(guardado.etapa or 1, 1, META)
		d.victorias = guardado.victorias or 0
		d.muertes = guardado.muertes or 0
		d.mejorTiempo = guardado.mejorTiempo
		d.reliquias = guardado.reliquias or {}
	end
	if d.etapa == 1 then d.inicio = reloj end

	local function alAparecer(personaje)
		personaje:WaitForChild("HumanoidRootPart")
		local humanoide = personaje:WaitForChild("Humanoid")
		humanoide.Died:Connect(function()
			d.muertes += 1
			local raiz = personaje:FindFirstChild("HumanoidRootPart")
			if raiz and not d.espera then crearEco(jugador, d, raiz.Position - Vector3.new(0, 3, 0)) end
			avisar(jugador)
		end)
		task.wait(0.1)
		colocar(jugador)
		avisar(jugador)
	end
	jugador.CharacterAdded:Connect(alAparecer)
	if jugador.Character then alAparecer(jugador.Character) end
end

local function alSalir(jugador)
	local d = datos[jugador]
	if not d then return end
	guardar(jugador)
	borrarEcos(d)
	datos[jugador] = nil
end

accionRemota.OnServerEvent:Connect(function(jugador, accion)
	local d = datos[jugador]
	if not d or d.espera or reloj - d.ultimaAccion < 0.4 then return end
	d.ultimaAccion = reloj
	if accion == "congelar" then
		local raiz, pies = cuerpo(jugador)
		if not raiz then return end
		if crearEco(jugador, d, pies) then
			colocar(jugador)
			avisar(jugador)
		else
			avisar(jugador, "Aquí no puedes congelarte")
		end
	elseif accion == "borrar" then
		borrarEcos(d)
		avisar(jugador)
	elseif accion == "repetir" and d.etapa == META then
		d.etapa = 1
		d.inicio = reloj
		borrarEcos(d)
		colocar(jugador)
		avisar(jugador)
	end
end)

moverMecanismos()
RunService.Heartbeat:Connect(function(dt)
	reloj += dt
	moverMecanismos()
	moverJefe(dt)
	for jugador, d in datos do
		revisarJugador(jugador, d)
	end
end)

Players.PlayerAdded:Connect(alEntrar)
Players.PlayerRemoving:Connect(alSalir)
for _, jugador in Players:GetPlayers() do task.spawn(alEntrar, jugador) end

task.spawn(function()
	while true do
		task.wait(90)
		for _, jugador in Players:GetPlayers() do guardar(jugador) end
	end
end)

game:BindToClose(function()
	local faltan = 0
	for _, jugador in Players:GetPlayers() do
		faltan += 1
		task.spawn(function()
			guardar(jugador)
			faltan -= 1
		end)
	end
	local limite = os.clock() + 20
	while faltan > 0 and os.clock() < limite do task.wait() end
end)
