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

---------------------------------------------------------------- Botones
local congelar = boton("Congelarme (Q)", 0, Color3.fromRGB(60, 140, 210), "congelar")
local borrar = boton("Borrar ecos (R)", 1, Color3.fromRGB(130, 80, 160), "borrar")
local invertir = boton("Invertir (Q)", 0, Color3.fromRGB(220, 60, 170), voltear)
invertir.Visible = false
local repetir = boton("Jugar otra vez", 2, Color3.fromRGB(60, 170, 100), "repetir")
repetir.Visible = false
local cambiar = boton("Mundo 2", 3, Color3.fromRGB(70, 80, 120), function()
	if actual then accion:FireServer(if actual.mundo == 1 then "mundo2" else "mundo1") end
end)
cambiar.Visible = false

local function tecla(nombre, codigo, hacer)
	ContextActionService:BindAction(nombre, function(_, fase)
		if fase == Enum.UserInputState.Begin then hacer() end
		return Enum.ContextActionResult.Pass
	end, false, codigo)
end
tecla("principal", Enum.KeyCode.Q, function()
	if actual and actual.mundo == 2 then voltear() else accion:FireServer("congelar") end
end)
tecla("borrar", Enum.KeyCode.R, function() accion:FireServer("borrar") end)

local AMBIENTES = {
	{ ClockTime = 18.2, FogColor = Color3.fromRGB(56, 31, 77), Ambient = Color3.fromRGB(89, 71, 115), OutdoorAmbient = Color3.fromRGB(102, 82, 128) },
	{ ClockTime = 0, FogColor = Color3.fromRGB(14, 12, 40), Ambient = Color3.fromRGB(95, 95, 150), OutdoorAmbient = Color3.fromRGB(85, 85, 140) },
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
		for propiedad, valor in AMBIENTES[e.mundo] do Lighting[propiedad] = valor end
	end
	titulo.Text = (if numero <= 12 then numero .. ". " else "") .. nivel[1]
	pista.Text = nivel[2]
	local extra = ""
	if e.mundo == 1 then
		extra = string.format("Ecos %d/%d   |   ", e.ecos, Config.MaxEcos)
	elseif numero == 13 then
		extra = string.format("Descargas %d/%d   |   ", e.olas, Config.OlasDron)
	end
	datos.Text = extra .. string.format("Muertes %d   |   Reliquias %d/3", e.muertes, e.reliquias)
	if e.mejorTiempo then
		datos.Text ..= string.format("   |   Récord %d:%02d", e.mejorTiempo // 60, e.mejorTiempo % 60)
	end
	repetir.Visible = e.etapa == info.fin
	congelar.Visible, borrar.Visible, invertir.Visible = e.mundo == 1, e.mundo == 1, e.mundo == 2
	cambiar.Visible = e.abierto >= 2
	cambiar.Text = if e.mundo == 1 then "Ir al Mundo 2" else "Ir al Mundo 1"
	if e.estela then task.spawn(ponerEstela, jugador.Character) end
	-- Ilumina los puntos de control que ya pasaste
	local mundo = workspace:FindFirstChild("Mundo1")
	-- Puertas y llaves propias: solo cambian en tu pantalla
	local ciudad = mundo and mundo:FindFirstChild("Mundo2")
	for _, p in if ciudad then ciudad:GetChildren() else {} do
		if e.puertas[p.Name] ~= nil then
			p.CanCollide = not e.puertas[p.Name]
			p.Transparency = if e.puertas[p.Name] then 0.9 else 0.2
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
