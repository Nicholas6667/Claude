-- Construye el Mundo 1. El camino avanza hacia +Z.
-- "z" y "y" son un cursor: dónde empieza la siguiente pieza y la altura del piso.
local Constructor = {}

function Constructor.construir(Config)
	local carpeta = Instance.new("Folder")
	carpeta.Name = "Mundo1"

	local mapa = {
		portales = {}, mundos = {},
		carpeta = carpeta,
		solidos = {}, bases = {}, lavas = {}, parpadeos = {}, barras = {},
		rayos = {}, botones = {}, puertas = {}, reliquias = {}, jefe = {},
	}
	local z, y = 0, 0

	local function pieza(nombre, tamano, posicion, color, material)
		local p = Instance.new("Part")
		p.Name = nombre
		p.Anchored = true
		p.Size = tamano
		p.CFrame = CFrame.new(posicion)
		p.Color = color
		p.Material = material or Enum.Material.Slate
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Parent = carpeta
		return p
	end

	local function solido(nombre, tamano, posicion, color, material)
		local p = pieza(nombre, tamano, posicion, color, material)
		table.insert(mapa.solidos, p)
		return p
	end

	local PIEDRA = Color3.fromRGB(112, 98, 130)
	local OSCURA = Color3.fromRGB(70, 58, 88)
	local LAVA = Color3.fromRGB(255, 95, 20)

	local function piso(largo, ancho, grosor)
		ancho, grosor = ancho or 16, grosor or 4
		local p = solido("Piso", Vector3.new(ancho, grosor, largo), Vector3.new(0, y - grosor / 2, z + largo / 2), PIEDRA)
		z += largo
		return p
	end

	local function lava(largo)
		local p = solido("Lava", Vector3.new(44, 1, largo), Vector3.new(0, y - 4.5, z + largo / 2), LAVA, Enum.Material.Neon)
		table.insert(mapa.lavas, { parte = p, z0 = z, z1 = z + largo, y = y - 4 })
		z += largo
	end

	local function base()
		local i = #mapa.bases + 1
		local largo = 14
		local p = solido("Base" .. i, Vector3.new(20, 4, largo), Vector3.new(0, y - 2, z + largo / 2), OSCURA, Enum.Material.Marble)
		local luz = pieza("Luz" .. i, Vector3.new(20, 0.2, 1), Vector3.new(0, y + 0.1, z + 1), Color3.fromRGB(110, 110, 130), Enum.Material.Neon)
		luz.CanCollide = false
		for _, lado in { -1, 1 } do
			pieza("Columna", Vector3.new(2, 14, 2), Vector3.new(9 * lado, y + 7, z + 1), OSCURA)
		end
		pieza("Arco", Vector3.new(22, 2, 3), Vector3.new(0, y + 15, z + 1), OSCURA)
		local cartel = Instance.new("BillboardGui")
		cartel.Name = "Cartel"
		cartel.Size = UDim2.fromScale(16, 3)
		cartel.StudsOffset = Vector3.new(0, 4, 0)
		cartel.MaxDistance = 140
		cartel.Parent = luz
		cartel.StudsOffsetWorldSpace = Vector3.new(0, 18, 0)
		cartel.StudsOffset = Vector3.new(0, 0, 0)
		local texto = Instance.new("TextLabel")
		texto.Size = UDim2.fromScale(1, 1)
		texto.BackgroundTransparency = 1
		texto.TextScaled = true
		texto.Font = Enum.Font.FredokaOne
		texto.TextColor3 = Color3.fromRGB(255, 225, 160)
		texto.TextStrokeTransparency = 0.3
		texto.Text = (if i <= 12 then i .. ". " else "") .. Config.Niveles[i][1]
		texto.Parent = cartel
		table.insert(mapa.bases, { z0 = z, z1 = z + largo, y = y, luz = luz })
		z += largo
	end

	local function boton(x, dz)
		local p = pieza("Boton", Vector3.new(6, 0.4, 6), Vector3.new(x, y + 0.2, z + dz), Color3.fromRGB(255, 200, 60), Enum.Material.Neon)
		p.CanCollide = false
		local b = { parte = p, x = x, z = z + dz, y = y }
		table.insert(mapa.botones, b)
		return b
	end

	-- Muro de lado a lado con una puerta que se abre mientras haya peso en los botones
	local function puerta(dz, botones)
		local pz = z + dz
		for _, lado in { -1, 1 } do
			solido("Muro", Vector3.new(18, 26, 2), Vector3.new(13 * lado, y + 9, pz), OSCURA)
		end
		solido("Dintel", Vector3.new(8, 12, 2), Vector3.new(0, y + 16, pz), OSCURA)
		local p = solido("Puerta", Vector3.new(8, 10, 1.4), Vector3.new(0, y + 5, pz), Color3.fromRGB(200, 60, 90), Enum.Material.ForceField)
		p.Material = Enum.Material.Neon
		p.Transparency = 0.2
		table.insert(mapa.puertas, { parte = p, botones = botones })
	end

	-- Rayo que cruza el camino. "lado" es de dónde nace (-1 o 1).
	local function rayo(dz, lado)
		local rz = z + dz
		for _, l in { -1, 1 } do
			solido("Emisor", Vector3.new(14, 26, 3), Vector3.new(15 * l, y + 9, rz), if l == lado then Color3.fromRGB(150, 30, 60) else OSCURA)
		end
		local p = pieza("Rayo", Vector3.new(16, 14, 0.8), Vector3.new(0, y + 7, rz), Color3.fromRGB(255, 50, 90), Enum.Material.Neon)
		p.CanCollide = false
		p.Transparency = 0.35
		solido("DintelRayo", Vector3.new(16, 8, 3), Vector3.new(0, y + 18, rz), OSCURA)
		table.insert(mapa.rayos, { parte = p, z = rz, y = y, lado = lado })
	end

	local function reliquia(dz)
		local p = pieza("Reliquia", Vector3.new(3, 3, 3), Vector3.new(0, y + 17, z + dz), Color3.fromRGB(255, 210, 70), Enum.Material.Neon)
		p.Shape = Enum.PartType.Ball
		p.CanCollide = false
		table.insert(mapa.reliquias, { parte = p, posicion = Vector3.new(0, y + 17, z + dz), mundo = 1 })
	end

	-- 1. Primeros pasos
	base()
	for _, hueco in { 5, 6, 6, 7 } do
		lava(hueco)
		piso(8, 10)
	end
	-- 2. Tu primer eco
	base()
	piso(8)
	lava(17)
	piso(8)
	-- 3. Peso muerto
	base()
	reliquia(8)
	puerta(29, { boton(-4, 12) })
	piso(34)
	-- 4. Doble eco
	base()
	piso(8)
	lava(26)
	piso(8)
	-- 5. Escalón de piedra
	base()
	piso(20)
	y += 11
	piso(12, 16, 15)
	-- 6. Parpadeo
	base()
	local inicio = z
	for i = 1, 5 do
		z += 5
		local p = piso(7, 10, 2)
		p.Color = Color3.fromRGB(90, 200, 255)
		p.Material = Enum.Material.Neon
		table.insert(mapa.parpadeos, { parte = p, fase = (i % 2) * 2 })
	end
	z = inicio
	lava(65)
	-- 7. Barredoras
	base()
	reliquia(7)
	for i = 1, 4 do
		local p = pieza("Barra", Vector3.new(5, 10, 2), Vector3.new(0, y + 5, z + 8 + i * 12), Color3.fromRGB(255, 60, 60), Enum.Material.Neon)
		p.CanCollide = false
		table.insert(mapa.barras, { parte = p, y = y + 5, z = z + 8 + i * 12, ritmo = 1 + i * 0.12, fase = i * 1.7 })
	end
	piso(64)
	-- 8. Escudo humano
	base()
	rayo(16, -1)
	rayo(34, 1)
	piso(48)
	-- 9. Dos lugares a la vez
	base()
	reliquia(6)
	puerta(33, { boton(-4, 10), boton(4, 18) })
	piso(38)
	-- 10. La torre
	base()
	piso(24)
	y += 16
	piso(12, 16, 20)
	-- 11. Tres vidas, un puente
	base()
	piso(8)
	lava(41)
	piso(8)
	-- 12. El examen
	base()
	puerta(27, { boton(-4, 10) })
	piso(34)
	lava(17)
	rayo(14, 1)
	piso(26)
	-- 13. El Guardián
	base()
	mapa.jefe.z0 = z
	mapa.jefe.y = y
	local reja = solido("Reja", Vector3.new(44, 26, 1), Vector3.new(0, y + 13, z), Color3.fromRGB(200, 60, 90), Enum.Material.Neon)
	reja.CanCollide = false
	reja.Transparency = 1
	mapa.jefe.reja = reja
	for i = 1, 8 do
		local lado = if i % 2 == 0 then 1 else -1
		solido("Zigzag", Vector3.new(16, 14, 2), Vector3.new(4 * lado, y + 7, z + 14), OSCURA)
		piso(24, 24)
		lava(7)
	end
	mapa.jefe.z1 = z
	local guardian = pieza("Guardian", Vector3.new(34, 30, 6), Vector3.new(0, y + 15, mapa.jefe.z0 - 60), Color3.fromRGB(40, 10, 50), Enum.Material.Basalt)
	guardian.CanCollide = false
	guardian.Transparency = 1
	mapa.jefe.guardian = guardian
	mapa.jefe.ojos = {}
	for _, lado in { -1, 1 } do
		local ojo = pieza("Ojo", Vector3.new(6, 4, 1), Vector3.new(7 * lado, y + 21, 0), LAVA, Enum.Material.Neon)
		ojo.CanCollide = false
		ojo.Transparency = 1
		table.insert(mapa.jefe.ojos, { parte = ojo, x = 7 * lado })
	end
	-- 14. Meta
	base()
	piso(20, 30)
	local portal = pieza("Portal", Vector3.new(12, 14, 1), Vector3.new(0, y + 7, z - 4), Color3.fromRGB(60, 230, 255), Enum.Material.Neon)
	portal.CanCollide = false
	portal.Transparency = 0.3
	mapa.portales[1] = z - 6
	mapa.finZ = z

	-- Decoración: columnas flotantes a los lados
	local azar = Random.new(7)
	for dz = 0, z, 34 do
		local altura = 0
		for _, b in mapa.bases do
			if b.z0 <= dz then altura = b.y end
		end
		for _, lado in { -1, 1 } do
			local alto = azar:NextNumber(30, 60)
			local px = lado * azar:NextNumber(38, 60)
			pieza("Ruina", Vector3.new(6, alto, 6), Vector3.new(px, altura - 10, dz), OSCURA)
			pieza("Cristal", Vector3.new(3, 5, 3), Vector3.new(px, altura - 7 + alto / 2, dz), Color3.fromRGB(255, 150, 60), Enum.Material.Neon)
		end
	end
	return mapa
end

return Constructor
