-- Lógica de los mundos. El servidor decide todo lo importante.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataStoreService = game:GetService("DataStoreService")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local Constructor = require(script.Parent:WaitForChild("Constructor"))

local Espejo = require(ReplicatedStorage:WaitForChild("Espejo"))
local Mundo2 = require(script.Parent:WaitForChild("Mundo2"))

local mapa = Constructor.construir(Config)
local Kit = require(script.Parent:WaitForChild("Kit"))
do
	local z = Mundo2.construir(Config, Espejo, mapa, mapa.finZ + 120)
	local mundos = script.Parent:WaitForChild("Mundos")
	for n = 3, #Config.Mundos do
		z = require(mundos:WaitForChild("Mundo" .. n))(Kit, Config, mapa, z + 120)
	end
end
assert(#mapa.bases == #Config.Niveles, "Config.Niveles no coincide con los mundos")
local m2 = mapa.m2
for _, c in m2.cintas do c.parte.AssemblyLinearVelocity = c.velocidad end
for _, c in mapa.mundos[7].cintas do c.parte.AssemblyLinearVelocity = c.velocidad end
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
local JEFE = 13 -- el Guardián
local NIVEL_LLAVES, NIVEL_DRON = 24, 27
local datos = {} -- datos de cada jugador
local reloj = 0
local motor -- se crea más abajo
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
			local tiempos = table.clone(viejo.tiempos or {})
			for k, t in d.tiempos do
				tiempos[k] = math.min(t, tiempos[k] or t)
			end
			return {
				etapa = d.etapa,
				victorias = math.max(d.victorias, viejo.victorias or 0),
				muertes = math.max(d.muertes, viejo.muertes or 0),
				tiempos = tiempos,
				avance = d.avance,
				abierto = math.max(d.abierto, viejo.abierto or 1),
				reliquias = reliquias,
			}
		end)
	end)
	if not ok then warn("No se pudo guardar:", err) end
end

---------------------------------------------------------------- Ayudas
local function mundoDe(etapa)
	for i, m in Config.Mundos do
		if etapa <= m.fin then return i, m end
	end
	return #Config.Mundos, Config.Mundos[#Config.Mundos]
end

-- Cuántas reliquias tiene de un mundo, y cuántas hay
local function contarReliquias(d, mundo)
	local n, total = 0, 0
	for i, r in mapa.reliquias do
		if r.mundo == mundo then
			total += 1
			if d.reliquias[i] then n += 1 end
		end
	end
	return n, total
end

-- Llaves que tiene y llaves que pide su nivel
local function contarLlaves(d)
	local mundo = mundoDe(d.etapa)
	local total = 0
	if d.etapa == NIVEL_LLAVES then
		total = #m2.llaves
	elseif mapa.mundos[mundo] then
		total = #(mapa.mundos[mundo].llaves[d.etapa] or {})
	end
	local n = 0
	for i = 1, total do
		if d.llaves[i] then n += 1 end
	end
	return n, total
end

-- Segundos o descargas que pide su nivel
local function resistencia(d)
	local mundo = mundoDe(d.etapa)
	if d.etapa == NIVEL_DRON then return Config.OlasDron end
	if mapa.mundos[mundo] and mapa.mundos[mundo].aguante[d.etapa] then return Config.Aguante end
	return 0
end

local function puertaAbierta(d)
	local n, total = contarLlaves(d)
	return n >= total and d.olas >= resistencia(d)
end

local function avisar(jugador, mensaje)
	local d = datos[jugador]
	if not d then return end
	local mundo = mundoDe(d.etapa)
	estadoRemoto:FireClient(jugador, {
		mundo = mundo, abierto = d.abierto, sumaY = m2.sumaY,
		llaves = { d.llaves[1] == true, d.llaves[2] == true, d.llaves[3] == true }, olas = d.olas,
		resistencia = resistencia(d), viento = mundo == 3 and d.escala < 1, escala = d.escala,
		puertas = {
			PuertaLlaves = d.etapa == NIVEL_LLAVES and puertaAbierta(d),
			PuertaDron = d.etapa == NIVEL_DRON and puertaAbierta(d),
			["PuertaG" .. d.etapa] = puertaAbierta(d),
		},
		estela = contarReliquias(d, 2) == 3,
		etapa = d.etapa, ecos = #d.ecos, muertes = d.muertes,
		reliquias = contarReliquias(d, mundo), mejorTiempo = d.tiempos["m" .. mundo], mensaje = mensaje,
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
	local oro = contarReliquias(d, 1) == 3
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
	motor.ponerTamano(jugador, d, if mundoDe(d.etapa) == 3 then 1.6 else 1)
	motor.quitarReflejo(d)
	local destino = Vector3.new(0, b.y + (if d.escala > 1 then 6 else 4), b.z0 + 7)
	personaje:PivotTo(CFrame.new(destino) * CFrame.Angles(0, math.pi, 0))
	local raiz = personaje:FindFirstChild("HumanoidRootPart")
	if raiz then raiz.AssemblyLinearVelocity = Vector3.zero end
	-- Ignoramos al jugador hasta confirmar que ya llegó
	d.espera = { destino = destino, limite = reloj + 1.5 }
	d.ultimo = nil
end

local function morir(jugador, d, pies, dejaEco)
	d.muertes += 1
	d.olas, d.enOla, d.aguanta = 0, false, 0
	if dejaEco then crearEco(jugador, d, pies) end
	colocar(jugador)
	avisar(jugador)
end

---------------------------------------------------------------- Avance
local function avanzar(jugador, d)
	d.etapa += 1
	d.llaves, d.olas, d.aguanta = {}, 0, 0
	motor.quitarReflejo(d)
	borrarEcos(d)
	local mundo, info = mundoDe(d.etapa)
	d.avance["m" .. mundo] = d.etapa
	local mensaje = "¡Punto de control!"
	if d.etapa == info.fin then
		d.victorias += 1
		mensaje = "¡Terminaste el Mundo " .. mundo .. "!"
		d.abierto = math.max(d.abierto, math.min(mundo + 1, #Config.Mundos))
		if d.inicio then
			local t = reloj - d.inicio
			mensaje ..= string.format(" Tiempo: %d:%02d", t // 60, t % 60)
			d.tiempos["m" .. mundo] = math.min(t, d.tiempos["m" .. mundo] or t)
			d.inicio = nil
		end
		task.spawn(guardar, jugador)
	end
	avisar(jugador, mensaje)
end

-- Cambia de mundo. Si ya lo terminó (o pide repetir), empieza de nuevo.
local function irAMundo(jugador, d, mundo, repetir)
	local info = Config.Mundos[mundo]
	if not info or mundo > d.abierto then return end
	local etapa = d.avance["m" .. mundo] or info.inicio
	if repetir or etapa >= info.fin then etapa = info.inicio end
	d.etapa = etapa
	d.avance["m" .. mundo] = etapa
	d.llaves, d.olas, d.aguanta = {}, 0, 0
	d.inicio = if etapa == info.inicio then reloj else nil
	borrarEcos(d)
	colocar(jugador)
	avisar(jugador, info.nombre)
end

local function revisarMundo2(jugador, d, raiz, pies)
	-- Todo se compara en coordenadas de la ciudad normal
	local c = raiz.Position
	local abajo, arriba = pies.Y, raiz.Position.Y + 2
	if Espejo.volteado(c) then
		c = Espejo.punto(c, m2.sumaY)
		abajo, arriba = m2.sumaY - arriba, m2.sumaY - abajo
	end
	if math.abs(c.X) < 9 then
		for _, r in m2.rojos do
			-- Si ya venciste al Dron, sus descargas no te dañan
			if r.activo and not (r.jefe and d.olas >= Config.OlasDron) and c.Z > r.z0 - 0.4 and c.Z < r.z1 + 0.4 then
				if (r.lado == "s" and abajo < m2.y + 0.4) or (r.lado == "t" and arriba > m2.y + m2.H - 0.4) then
					morir(jugador, d, pies, false)
					return
				end
			end
		end
		for _, b in m2.barras do
			if math.abs(c.Z - b.z) < 1.2 and b.y > abajo - 0.3 and b.y < arriba + 0.3 then
				morir(jugador, d, pies, false)
				return
			end
		end
	end
	if d.etapa == NIVEL_LLAVES then
		for i, k in m2.llaves do
			if not d.llaves[i] and (c - k.posicion).Magnitude < 5 then
				d.llaves[i] = true
				local n = contarLlaves(d)
				avisar(jugador, if n == #m2.llaves then "¡Puerta abierta!" else "Llave " .. n .. " de " .. #m2.llaves)
			end
		end
	end
	return c
end

local function revisarJugador(jugador, d, dt)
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
	local mundo, info = mundoDe(d.etapa)
	local centro = raiz.Position
	local x = pies.X
	if mundo == 2 then
		centro = revisarMundo2(jugador, d, raiz, pies)
		if not centro then return end
		x = centro.X
	elseif mapa.mundos[mundo] then
		if motor.revisar(jugador, d, mundo, raiz, pies, reloj, dt) then return end
		if mapa.mundos[mundo].copiaX and x > 200 then x -= mapa.mundos[mundo].copiaX end
	end
	if d.etapa == info.fin and mundo < #Config.Mundos and pies.Z > mapa.portales[mundo] and math.abs(x) < 7 then
		irAMundo(jugador, d, mundo + 1)
		return
	end
	local sig = if d.etapa < info.fin then mapa.bases[d.etapa + 1] else nil
	if not puertaAbierta(d) then sig = nil end
	if sig and pies.Z > sig.z0 and pies.Z < sig.z1 and math.abs(x) < 11 and pies.Y > sig.y - 1 and pies.Y < sig.y + 9 then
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
		if not d.reliquias[i] and r.mundo == mundo and (centro - r.posicion).Magnitude < 4.5 then
			d.reliquias[i] = true
			local n, total = contarReliquias(d, mundo)
			local premio = if mundo == 1 then "¡Tus ecos ahora son de ORO!" elseif mundo == 2 then "¡Ganaste una estela de neón!" else "¡Todas las reliquias del Mundo " .. mundo .. "!"
			avisar(jugador, if n == total then premio else "Reliquia " .. n .. " de " .. total)
		end
	end
end

motor = require(script.Parent:WaitForChild("Motor")).nuevo({
	Config = Config, mapa = mapa, datos = datos, cuerpo = cuerpo, encima = encima,
	morir = morir, avisar = avisar, contarLlaves = contarLlaves, reloj = function() return reloj end,
})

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

-- Mundo 2: semáforos, láseres y el Dron
local dron = { t = 0, objetivo = nil }
local AVISO, QUEMA, CICLO = 1.1, 1.8, 2.4

local function pintarRojo(r, activo, aviso)
	r.activo = activo
	for _, p in r.partes do
		p.Transparency = if activo then 0 elseif aviso then 0.4 else 1
		p.Color = if activo then Color3.fromRGB(255, 40, 50) else Color3.fromRGB(255, 220, 60)
	end
end

local function moverCiudad(dt)
	for _, r in m2.rojos do
		if r.fase then
			-- 4 s por vuelta: aviso de 0.8 s, quema 1.5 s, libre 1.7 s
			local t = (reloj + r.fase) % 4
			pintarRojo(r, t > 0.8 and t < 2.3, t <= 0.8)
		end
	end
	for _, b in m2.barras do
		b.y = m2.y + m2.H / 2 + math.sin(reloj * b.ritmo + b.fase) * (m2.H / 2 - 1)
		local pos = Vector3.new(0, b.y, b.z)
		b.partes[1].CFrame = CFrame.new(pos)
		b.partes[2].CFrame = CFrame.new(Espejo.punto(pos, m2.sumaY))
	end

	local dentro = {}
	for jugador, d in datos do
		if d.etapa == NIVEL_DRON and not d.espera then
			local raiz, pies = cuerpo(jugador)
			if raiz and pies.Z > m2.jefe.z0 + 4 and pies.Z < m2.jefe.z1 then dentro[jugador] = d end
		end
	end
	local j = m2.jefe
	if next(dentro) == nil then
		dron.t, dron.objetivo = 0, nil
	else
		local antes = dron.t
		if not dron.objetivo then dron.objetivo = if math.random() < 0.5 then "s" else "t" end
		dron.t += dt
		if antes <= AVISO and dron.t > AVISO then
			-- Solo cuentan las descargas que viste desde el aviso
			for _, d in dentro do d.enOla = true end
		end
		if dron.t >= CICLO then
			dron.t, dron.objetivo = 0, nil
			for jugador, d in dentro do
				if d.enOla and d.olas < Config.OlasDron then
					d.olas += 1
					avisar(jugador, if d.olas == Config.OlasDron then "¡El Dron se apagó! ¡Sal!" else nil)
				end
				d.enOla = false
			end
		end
	end
	for _, lado in { "s", "t" } do
		local es = dron.objetivo == lado
		pintarRojo(j[lado], es and dron.t > AVISO and dron.t < QUEMA, es and dron.t <= AVISO)
	end
	for _, ojo in j.ojo do
		ojo.Color = if not dron.objetivo then Color3.fromRGB(60, 230, 255) elseif dron.t <= AVISO then Color3.fromRGB(255, 220, 60) else Color3.fromRGB(255, 40, 50)
	end
end

---------------------------------------------------------------- Jugadores
local function alEntrar(jugador)
	if datos[jugador] then return end
	local d = { etapa = 1, ecos = {}, muertes = 0, victorias = 0, reliquias = {}, tiempos = {}, avance = {}, abierto = 1, llaves = {}, olas = 0, escala = 1, cargado = false, ultimaAccion = 0 }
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
		d.etapa = math.clamp(guardado.etapa or 1, 1, #mapa.bases)
		d.victorias = guardado.victorias or 0
		d.muertes = guardado.muertes or 0
		d.tiempos = guardado.tiempos or {}
		d.avance = guardado.avance or {}
		d.abierto = guardado.abierto or 1
		for i, m in Config.Mundos do
			if (d.avance["m" .. i] or 0) >= m.fin then d.abierto = math.max(d.abierto, math.min(i + 1, #Config.Mundos)) end
		end
		d.reliquias = guardado.reliquias or {}
	end
	-- Solo funciona dentro de Studio, por si se te olvida apagarlo
	if Config.ProbarTodo and RunService:IsStudio() then d.abierto = #Config.Mundos end
	local _, info = mundoDe(d.etapa)
	if d.etapa == info.inicio then d.inicio = reloj end

	local function alAparecer(personaje)
		personaje:WaitForChild("HumanoidRootPart")
		local humanoide = personaje:WaitForChild("Humanoid")
		d.escala, d.cadera = 1, nil
		humanoide.Died:Connect(function()
			d.muertes += 1
			local raiz = personaje:FindFirstChild("HumanoidRootPart")
			if raiz and not d.espera and mundoDe(d.etapa) == 1 then crearEco(jugador, d, raiz.Position - Vector3.new(0, 3, 0)) end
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
	motor.quitarReflejo(d)
	borrarEcos(d)
	datos[jugador] = nil
end

accionRemota.OnServerEvent:Connect(function(jugador, accion)
	local d = datos[jugador]
	if not d or d.espera or reloj - d.ultimaAccion < 0.4 then return end
	d.ultimaAccion = reloj
	local mundo, info = mundoDe(d.etapa)
	if accion == "congelar" and mundo == 1 then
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
	elseif accion == "repetir" and d.etapa == info.fin then
		irAMundo(jugador, d, mundo, true)
	elseif type(accion) == "string" and accion:match("^mundo%d$") then
		local otro = tonumber(accion:sub(6))
		if otro ~= mundo then irAMundo(jugador, d, otro) end
	else
		motor.accion(jugador, d, mundo, accion)
	end
end)

moverMecanismos()
RunService.Heartbeat:Connect(function(dt)
	reloj += dt
	moverMecanismos()
	moverJefe(dt)
	moverCiudad(dt)
	local ocupados = {}
	for _, d in datos do ocupados[mundoDe(d.etapa)] = true end
	motor.mover(reloj, dt, ocupados)
	for jugador, d in datos do
		revisarJugador(jugador, d, dt)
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
