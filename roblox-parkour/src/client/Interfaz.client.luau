-- Pantalla del jugador: nivel, pista, ecos y botones (también sirve en celular).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ContextActionService = game:GetService("ContextActionService")
local TweenService = game:GetService("TweenService")

local jugador = Players.LocalPlayer
local Config = require(ReplicatedStorage:WaitForChild("Config"))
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
	b.Activated:Connect(function() accion:FireServer(nombreAccion) end)
	return b
end

boton("Congelarme (Q)", 0, Color3.fromRGB(60, 140, 210), "congelar")
boton("Borrar ecos (R)", 1, Color3.fromRGB(130, 80, 160), "borrar")
local repetir = boton("Jugar otra vez", 2, Color3.fromRGB(60, 170, 100), "repetir")
repetir.Visible = false

local function tecla(nombreAccion, codigo)
	ContextActionService:BindAction(nombreAccion, function(_, fase)
		if fase == Enum.UserInputState.Begin then accion:FireServer(nombreAccion) end
		return Enum.ContextActionResult.Pass
	end, false, codigo)
end
tecla("congelar", Enum.KeyCode.Q)
tecla("borrar", Enum.KeyCode.R)

local animacion
estado.OnClientEvent:Connect(function(e)
	local nivel = Config.Niveles[e.etapa]
	titulo.Text = (if e.etapa <= 12 then e.etapa .. ". " else "") .. nivel[1]
	pista.Text = nivel[2]
	datos.Text = string.format("Ecos %d/%d   |   Muertes %d   |   Reliquias %d/3", e.ecos, Config.MaxEcos, e.muertes, e.reliquias)
	if e.mejorTiempo then
		datos.Text ..= string.format("   |   Récord %d:%02d", e.mejorTiempo // 60, e.mejorTiempo % 60)
	end
	repetir.Visible = e.etapa == #Config.Niveles
	-- Ilumina los puntos de control que ya pasaste
	local mundo = workspace:FindFirstChild("Mundo1")
	for i = 1, #Config.Niveles do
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
