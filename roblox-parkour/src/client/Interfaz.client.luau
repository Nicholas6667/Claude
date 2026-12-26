-- Pantalla del jugador: nivel, pista, ecos y botones (también sirve en celular).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ContextActionService = game:GetService("ContextActionService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")

local jugador = Players.LocalPlayer
local Config = require(ReplicatedStorage:WaitForChild("Config"))
local Espejo = require(ReplicatedStorage:WaitForChild("Espejo"))
local Linterna = require(ReplicatedStorage:WaitForChild("Linterna"))
local Iman = require(ReplicatedStorage:WaitForChild("Iman"))
local estado = ReplicatedStorage:WaitForChild("Estado")
local accion = ReplicatedStorage:WaitForChild("Accion")

local gui = Instance.new("ScreenGui")
gui.Name = "ParkourEco"
gui.ResetOnSpawn = false
gui.Parent = jugador:WaitForChild("PlayerGui")

local function texto(nombre, posicion, tamano, color)
	local t = Instance.new("TextLabel")
	t.Name = nombre
	t.AnchorPoint = Vector2.new(0.5, 0)
	t.Position = posicion
	t.Size = tamano
	t.BackgroundTransparency = 1
	t.Font = Enum.Font.FredokaOne
	t.TextColor3 = color
	t.TextStrokeTransparency = 0.4
	t.TextScaled = true
	t.Text = ""
	t.Parent = gui
	return t
end

local titulo = texto("Titulo", UDim2.fromScale(0.5, 0.02), UDim2.fromScale(0.5, 0.055), Color3.fromRGB(255, 225, 160))
local pista = texto("Pista", UDim2.fromScale(0.5, 0.08), UDim2.fromScale(0.6, 0.035), Color3.new(1, 1, 1))
local datos = texto("Datos", UDim2.fromScale(0.5, 0.12), UDim2.fromScale(0.6, 0.032), Color3.fromRGB(150, 220, 255))
local aviso = texto("Aviso", UDim2.fromScale(0.5, 0.28), UDim2.fromScale(0.6, 0.08), Color3.fromRGB(120, 255, 160))
aviso.TextTransparency = 1
aviso.TextStrokeTransparency = 1

local function boton(etiqueta, orden, color, nombreAccion)
	local b = Instance.new("TextButton")
	b.AnchorPoint = Vector2.new(0, 0.5)
	b.Position = UDim2.new(0, 12, 0.45 + orden * 0.13, 0)
	b.Size = UDim2.fromScale(0.15, 0.1)
	b.BackgroundColor3 = color
	b.Font = Enum.Font.FredokaOne
	b.TextColor3 = Color3.new(1, 1, 1)
	b.TextScaled = true
	b.Text = etiqueta
	b.Parent = gui
	local limite = Instance.new("UISizeConstraint")
	limite.MaxSize = Vector2.new(190, 62)
	limite.Parent = b
	local esquina = Instance.new("UICorner")
	esquina.CornerRadius = UDim.new(0, 12)
	esquina.Parent = b
	b.Activated:Connect(function()
		if type(nombreAccion) == "function" then nombreAccion() else accion:FireServer(nombreAccion) end
	end)
	return b
end

---------------------------------------------------------------- Invertir la gravedad
local actual = nil -- último estado que mandó el servidor
local puedeVoltear, ultimoVolteo, giro = true, 0, 0

local function voltear()
	local personaje = jugador.Character
	local raiz = personaje and personaje:FindFirstChild("HumanoidRootPart")
	local humanoide = personaje and personaje:FindFirstChildOfClass("Humanoid")
	if not actual or actual.mundo ~= 2 or not raiz or not humanoide or humanoide.Health <= 0 then return end
	if not puedeVoltear or os.clock() - ultimoVolteo < 0.2 then return end
	puedeVoltear, ultimoVolteo = false, os.clock()

	local camara = workspace.CurrentCamera
	local distancia = (camara.CFrame.Position - raiz.Position).Magnitude
	local mira, frente = camara.CFrame.LookVector, raiz.CFrame.LookVector
	local velocidad = raiz.AssemblyLinearVelocity
	local nueva = Espejo.punto(raiz.Position, actual.sumaY)
	raiz.CFrame = CFrame.lookAt(nueva, nueva + Vector3.new(-frente.X, 0, frente.Z))
	raiz.AssemblyLinearVelocity = Espejo.velocidad(velocidad)
	humanoide:ChangeState(Enum.HumanoidStateType.Freefall)
	-- La cámara conserva la dirección y da media vuelta para que se sienta el giro
	local nuevaMira = Vector3.new(-mira.X, mira.Y, mira.Z)
	camara.CFrame = CFrame.lookAt(nueva - nuevaMira * distancia, nueva)
	giro = math.pi
end

RunService.Heartbeat:Connect(function()
	local personaje = jugador.Character
	local humanoide = personaje and personaje:FindFirstChildOfClass("Humanoid")
	-- Una voltereta por salto: se recarga al tocar el piso
	if humanoide and humanoide.FloorMaterial ~= Enum.Material.Air and os.clock() - ultimoVolteo > 0.2 then
		puedeVoltear = true
	end
end)
RunService:BindToRenderStep("GiroCamara", Enum.RenderPriority.Camera.Value + 1, function(dt)
	if giro <= 0 then return end
	giro = math.max(0, giro - dt * math.pi / 0.25)
	workspace.CurrentCamera.CFrame *= CFrame.Angles(0, 0, giro)
end)

---------------------------------------------------------------- Poderes de los mundos 3 al 8
local function cuerpo()
	local personaje = jugador.Character
	local raiz = personaje and personaje:FindFirstChild("HumanoidRootPart")
	local humanoide = personaje and personaje:FindFirstChildOfClass("Humanoid")
	if raiz and humanoide and humanoide.Health > 0 then return raiz, humanoide end
	return nil
end
local function mundoCarpeta(n)
	local todo = workspace:FindFirstChild("Mundo1")
	return todo and todo:FindFirstChild("Mundo" .. n)
end
-- Piezas del mundo actual con cierto nombre
local function piezas(n, ...)
	local lista, carpeta = {}, mundoCarpeta(n)
	for _, p in if carpeta then carpeta:GetChildren() else {} do
		if table.find({ ... }, p.Name) then table.insert(lista, p) end
	end
	return lista
end
local function avisoLocal(mensaje)
	aviso.Text = mensaje
	aviso.TextTransparency = 0
	aviso.TextStrokeTransparency = 0.3
	TweenService:Create(aviso, TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, 0.6), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
end

-- Mundo 4: viajar en el tiempo
local ultimoViaje = 0
local function viajar()
	local raiz = cuerpo()
	if not raiz or os.clock() - ultimoViaje < 0.25 then return end
	local salto = Vector3.new(if raiz.Position.X > 200 then -400 else 400, 0, 0)
	-- No se puede aparecer dentro de una pared
	local filtro = OverlapParams.new()
	filtro.FilterDescendantsInstances = { jugador.Character }
	for _, p in workspace:GetPartBoundsInBox(CFrame.new(raiz.Position + salto), Vector3.new(1.6, 3, 1.6), filtro) do
		if p.CanCollide and p.Anchored then
			avisoLocal("En la otra época hay algo aquí")
			return
		end
	end
	ultimoViaje = os.clock()
	local velocidad = raiz.AssemblyLinearVelocity
	raiz.CFrame += salto
	raiz.AssemblyLinearVelocity = velocidad
	workspace.CurrentCamera.CFrame += salto
end

-- Mundo 5: impulso, uno por salto
local impulso, dirImpulso, tieneImpulso = 0, Vector3.zero, true
local function impulsar()
	local raiz, humanoide = cuerpo()
	if not raiz or not tieneImpulso then return end
	local d = humanoide.MoveDirection
	if d.Magnitude < 0.1 then d = raiz.CFrame.LookVector end
	dirImpulso = Vector3.new(d.X, 0, d.Z).Unit
	impulso, tieneImpulso = 0.25, false
end

-- Mundo 6: linterna
local encendida, hojas, memoria, foco = true, {}, {}, nil
local function linterna()
	encendida = not encendida
end

-- Mundo 7: imanes
local imanes, objetivo, ultimoIman, soltado, jalando, lanza, dirLanza = {}, nil, nil, 0, 0, 0, Vector3.zero
local function iman()
	local raiz = cuerpo()
	if not raiz or objetivo then return end
	local p = Iman.elegir(imanes, raiz.Position, workspace.CurrentCamera.CFrame.LookVector, if os.clock() - soltado < 1.2 then ultimoIman else nil)
	if p then
		objetivo, ultimoIman, jalando, lanza = p, p, 0, 0
	else
		avisoLocal("No hay un imán cerca")
	end
end

RunService.Heartbeat:Connect(function(dt)
	local raiz, humanoide = cuerpo()
	local n = actual and actual.mundo
	if not raiz or not n then return end
	local pos = raiz.Position
	if n == 3 and actual.viento then
		for _, v in piezas(3, "Viento") do
			local c, t = v.Position, v.Size / 2
			-- El aire empuja hasta 2 studs antes de la punta visible
			if math.abs(pos.X - c.X) < t.X and math.abs(pos.Z - c.Z) < t.Z + 1 and pos.Y - 1.2 < c.Y + t.Y - 2 and pos.Y > c.Y - t.Y - 2 then
				local a = raiz.AssemblyLinearVelocity
				raiz.AssemblyLinearVelocity = Vector3.new(a.X, 30, a.Z)
			end
		end
	elseif n == 5 then
		if humanoide.FloorMaterial ~= Enum.Material.Air then tieneImpulso = true end
		if impulso > 0 then
			impulso -= dt
			raiz.AssemblyLinearVelocity = dirImpulso * 70
		end
		for _, b in piezas(5, "Bocina") do
			local c = b.Position
			local pies = pos.Y - humanoide.HipHeight - raiz.Size.Y / 2
			if math.abs(pos.X - c.X) < 3.5 and math.abs(pos.Z - c.Z) < 3.5 and math.abs(pies - c.Y) < 1 and raiz.AssemblyLinearVelocity.Y < 20 then
				local a = raiz.AssemblyLinearVelocity
				humanoide:ChangeState(Enum.HumanoidStateType.Freefall)
				raiz.AssemblyLinearVelocity = Vector3.new(a.X, 95, a.Z)
			end
		end
	elseif n == 6 then
		local mira = workspace.CurrentCamera.CFrame.LookVector
		Linterna.actualizar(memoria, hojas, pos, mira, encendida, os.clock())
		if not foco then
			foco = Instance.new("Part")
			foco.Name = "Linterna"
			foco.Size = Vector3.new(0.2, 0.2, 0.2)
			foco.Anchored, foco.CanCollide, foco.CanQuery, foco.Transparency = true, false, false, 1
			local luz = Instance.new("SpotLight")
			luz.Face, luz.Angle, luz.Range, luz.Brightness = Enum.NormalId.Front, 80, 60, 5
			luz.Parent = foco
			foco.Parent = workspace
		end
		foco.CFrame = CFrame.lookAt(pos, pos + mira)
		foco.SpotLight.Enabled = encendida
	elseif n == 7 then
		if lanza > 0 then
			lanza -= dt
			raiz.AssemblyLinearVelocity = dirLanza * Iman.Lanza + Vector3.new(0, Iman.Sube, 0)
		elseif objetivo then
			local d = objetivo.Position - pos
			jalando += dt
			if d.Magnitude < Iman.Llegada or jalando > 1.2 then
				objetivo, soltado, lanza = nil, os.clock(), Iman.TiempoLanza
				local m = workspace.CurrentCamera.CFrame.LookVector
				dirLanza = Vector3.new(m.X, 0, m.Z).Unit
			else
				humanoide:ChangeState(Enum.HumanoidStateType.Freefall)
				raiz.AssemblyLinearVelocity = d.Unit * Iman.Velocidad
			end
		end
	end
end)

-- Mundo 6: si volteas a ver a la Sombra con la linterna, se detiene
task.spawn(function()
	while true do
		task.wait(0.3)
		local raiz = cuerpo()
		if raiz and actual and actual.mundo == 6 and encendida then
			for _, p in piezas(6, "Sombra") do
				if p.Size.Y > 20 and p.Transparency < 0.5 and Linterna.alumbra(raiz.Position, workspace.CurrentCamera.CFrame.LookVector, p.Position) then
					accion:FireServer("alumbrar")
				end
			end
		end
	end
end)

-- Mundo 5: el ritmo de la Disco (notas hechas con un sonido incluido en Roblox)
task.spawn(function()
	local nota = Instance.new("Sound")
	nota.SoundId = "rbxasset://sounds/electronicpingshort.wav"
	nota.Volume = 0.35
	nota.Parent = gui
	local melodia, i = { 1, 1.5, 1.25, 1.5, 0.9, 1.35, 1.12, 1.35 }, 0
	while true do
		task.wait(Config.Pulso)
		if actual and actual.mundo == 5 then
			i = i % #melodia + 1
			nota.PlaybackSpeed = melodia[i]
			nota:Play()
		end
	end
end)

local PODERES = {
	{ "Congelarme (Q)", function() accion:FireServer("congelar") end },
	{ "Invertir (Q)", voltear },
	{ "Cambiar tamaño (Q)", function() accion:FireServer("tamano") end },
	{ "Viajar (Q)", viajar },
	{ "Impulso (Q)", impulsar },
	{ "Linterna (Q)", linterna },
	{ "Imán (Q)", iman },
	{ "Cambiar lugar (Q)", function() accion:FireServer("cambio") end },
}
local function usarPoder()
	if actual then PODERES[actual.mundo][2]() end
end

---------------------------------------------------------------- Botones
local poder = boton("Poder (Q)", 0, Color3.fromRGB(60, 140, 210), usarPoder)
local borrar = boton("Borrar ecos (R)", 1, Color3.fromRGB(130, 80, 160), "borrar")
local repetir = boton("Jugar otra vez", 2, Color3.fromRGB(60, 170, 100), "repetir")
repetir.Visible = false

-- Menú de mundos
local menu = Instance.new("Frame")
menu.AnchorPoint = Vector2.new(0.5, 0.5)
menu.Position = UDim2.fromScale(0.5, 0.5)
menu.Size = UDim2.fromScale(0.5, 0.6)
menu.BackgroundColor3 = Color3.fromRGB(25, 22, 40)
menu.BackgroundTransparency = 0.1
menu.Visible = false
menu.Parent = gui
local esquinaMenu = Instance.new("UICorner")
esquinaMenu.CornerRadius = UDim.new(0, 16)
esquinaMenu.Parent = menu
local rejilla = Instance.new("UIGridLayout")
rejilla.CellSize = UDim2.fromScale(0.46, 0.21)
rejilla.CellPadding = UDim2.fromScale(0.03, 0.03)
rejilla.HorizontalAlignment = Enum.HorizontalAlignment.Center
rejilla.VerticalAlignment = Enum.VerticalAlignment.Center
rejilla.SortOrder = Enum.SortOrder.LayoutOrder
rejilla.Parent = menu
local botonesMundo = {}
for i, m in Config.Mundos do
	local b = Instance.new("TextButton")
	b.LayoutOrder = i
	b.Font = Enum.Font.FredokaOne
	b.TextScaled = true
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Text = i .. ". " .. m.nombre
	b.Parent = menu
	local e = Instance.new("UICorner")
	e.CornerRadius = UDim.new(0, 10)
	e.Parent = b
	b.Activated:Connect(function()
		if actual and i <= actual.abierto then
			accion:FireServer("mundo" .. i)
			menu.Visible = false
		end
	end)
	botonesMundo[i] = b
end
boton("Mundos", 3, Color3.fromRGB(70, 80, 120), function() menu.Visible = not menu.Visible end)

local function tecla(nombre, codigo, hacer)
	ContextActionService:BindAction(nombre, function(_, fase)
		if fase == Enum.UserInputState.Begin then hacer() end
		return Enum.ContextActionResult.Pass
	end, false, codigo)
end
tecla("principal", Enum.KeyCode.Q, usarPoder)
tecla("borrar", Enum.KeyCode.R, function() accion:FireServer("borrar") end)

local AMBIENTES = {
	{ ClockTime = 18.2, FogColor = Color3.fromRGB(56, 31, 77), Ambient = Color3.fromRGB(89, 71, 115), OutdoorAmbient = Color3.fromRGB(102, 82, 128) },
	{ ClockTime = 0, FogColor = Color3.fromRGB(14, 12, 40), Ambient = Color3.fromRGB(95, 95, 150), OutdoorAmbient = Color3.fromRGB(85, 85, 140) },
	{ ClockTime = 13, FogColor = Color3.fromRGB(255, 225, 190), Ambient = Color3.fromRGB(150, 135, 120), OutdoorAmbient = Color3.fromRGB(150, 140, 125) },
	{ ClockTime = 6.2, FogColor = Color3.fromRGB(40, 70, 80), Ambient = Color3.fromRGB(100, 120, 125), OutdoorAmbient = Color3.fromRGB(95, 115, 120) },
	{ ClockTime = 0, FogColor = Color3.fromRGB(40, 5, 50), Ambient = Color3.fromRGB(120, 80, 140), OutdoorAmbient = Color3.fromRGB(105, 70, 125) },
	{ ClockTime = 0, FogColor = Color3.fromRGB(6, 9, 14), Ambient = Color3.fromRGB(45, 50, 65), OutdoorAmbient = Color3.fromRGB(35, 42, 55), FogEnd = 260 },
	{ ClockTime = 17.6, FogColor = Color3.fromRGB(80, 50, 30), Ambient = Color3.fromRGB(120, 105, 95), OutdoorAmbient = Color3.fromRGB(125, 105, 90) },
	{ ClockTime = 12, FogColor = Color3.fromRGB(200, 200, 210), Ambient = Color3.fromRGB(130, 130, 140), OutdoorAmbient = Color3.fromRGB(135, 135, 145) },
}

-- Estela de neón: premio por las reliquias del Mundo 2
local function ponerEstela(personaje)
	local raiz = personaje and personaje:WaitForChild("HumanoidRootPart", 5)
	if not raiz or raiz:FindFirstChild("EstelaNeon") then return end
	local arriba, abajo = Instance.new("Attachment"), Instance.new("Attachment")
	arriba.Position, abajo.Position = Vector3.new(0, 1, 0), Vector3.new(0, -1, 0)
	arriba.Parent, abajo.Parent = raiz, raiz
	local estela = Instance.new("Trail")
	estela.Name = "EstelaNeon"
	estela.Attachment0, estela.Attachment1 = arriba, abajo
	estela.Color = ColorSequence.new(Color3.fromRGB(60, 230, 255), Color3.fromRGB(255, 70, 200))
	estela.Transparency = NumberSequence.new(0.2, 1)
	estela.LightEmission = 1
	estela.Lifetime = 0.5
	estela.Parent = raiz
end

local animacion
estado.OnClientEvent:Connect(function(e)
	local cambioMundo = not actual or actual.mundo ~= e.mundo
	actual = e
	local info = Config.Mundos[e.mundo]
	local numero = e.etapa - info.inicio + 1
	local nivel = Config.Niveles[e.etapa]
	if cambioMundo then
		Lighting.FogEnd = 700
		for propiedad, valor in AMBIENTES[e.mundo] do Lighting[propiedad] = valor end
		-- Reinicia los poderes al llegar a otro mundo
		objetivo, lanza, impulso, encendida = nil, 0, 0, true
		if foco then
			foco:Destroy()
			foco = nil
		end
		hojas = piezas(6, "Solar", "Nocturna", "Falsa")
		imanes = piezas(7, "Iman")
	end
	titulo.Text = (if numero <= 12 then numero .. ". " else "") .. nivel[1]
	pista.Text = nivel[2]
	local extra = ""
	if e.mundo == 1 then
		extra = string.format("Ecos %d/%d   |   ", e.ecos, Config.MaxEcos)
	elseif e.resistencia > 0 then
		extra = string.format("Aguanta %d/%d   |   ", e.olas, e.resistencia)
	end
	datos.Text = extra .. string.format("Muertes %d   |   Reliquias %d/3", e.muertes, e.reliquias)
	if e.mejorTiempo then
		datos.Text ..= string.format("   |   Récord %d:%02d", e.mejorTiempo // 60, e.mejorTiempo % 60)
	end
	repetir.Visible = e.etapa == info.fin
	borrar.Visible = e.mundo == 1
	poder.Text = PODERES[e.mundo][1]
	for i, b in botonesMundo do
		local libre = i <= e.abierto
		b.Text = if libre then i .. ". " .. Config.Mundos[i].nombre else "Bloqueado"
		b.BackgroundColor3 = if i == e.mundo then Color3.fromRGB(60, 170, 100) elseif libre then Color3.fromRGB(70, 90, 160) else Color3.fromRGB(60, 60, 70)
	end
	if e.estela then task.spawn(ponerEstela, jugador.Character) end
	-- Ilumina los puntos de control que ya pasaste
	local mundo = workspace:FindFirstChild("Mundo1")
	-- Puertas y llaves propias: solo cambian en tu pantalla
	local ciudad = if e.mundo > 1 then mundoCarpeta(e.mundo) else nil
	for _, p in if ciudad then ciudad:GetChildren() else {} do
		if p.Name:match("^Puerta") and p.Name ~= "PuertaReflejo" then
			local abierta = e.puertas[p.Name] == true
			p.CanCollide = not abierta
			p.Transparency = if abierta then 0.9 else 0.2
		elseif p.Name:match("^LlaveG") then
			local etapa, n = p.Name:match("^LlaveG(%d+)_(%d+)$")
			p.Transparency = if tonumber(etapa) == e.etapa and e.llaves[tonumber(n)] then 1 else 0
		elseif p.Name:match("^Llave%d$") then
			p.Transparency = if e.llaves[tonumber(p.Name:sub(6))] then 1 else 0
		elseif p.Name:match("^Luz%d+$") then
			p.Color = if tonumber(p.Name:sub(4)) <= e.etapa then Color3.fromRGB(90, 255, 130) else Color3.fromRGB(110, 110, 130)
		end
	end
	for i = 1, Config.Mundos[1].fin do
		local luz = mundo and mundo:FindFirstChild("Luz" .. i)
		if luz then luz.Color = if i <= e.etapa then Color3.fromRGB(90, 255, 130) else Color3.fromRGB(110, 110, 130) end
	end
	if e.mensaje then
		if animacion then animacion:Cancel() end
		aviso.Text = e.mensaje
		aviso.TextTransparency = 0
		aviso.TextStrokeTransparency = 0.3
		animacion = TweenService:Create(aviso, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, 1.5), { TextTransparency = 1, TextStrokeTransparency = 1 })
		animacion:Play()
	end
end)
