-- Construye el Mundo 2: Ciudad al Revés. Todo se crea dos veces (normal y volteado).
local Mundo2 = {}

function Mundo2.construir(Config, Espejo, mapa, z)
	local carpeta = Instance.new("Folder")
	carpeta.Name = "Mundo2"
	carpeta.Parent = mapa.carpeta
	local y = mapa.bases[#mapa.bases].y
	local H = 26 -- distancia entre piso y techo
	local sumaY = 2 * y + H
	local m = {
		y = y, H = H, sumaY = sumaY,
		rojos = {}, barras = {}, cintas = {}, llaves = {}, jefe = {},
	}
	mapa.m2 = m

	local NOCHE = Color3.fromRGB(38, 40, 66)
	local CIAN = Color3.fromRGB(60, 230, 255)
	local ROSA = Color3.fromRGB(255, 70, 200)
	local ROJO = Color3.fromRGB(255, 40, 50)
	local neon = Enum.Material.Neon

	local function par(nombre, tamano, pos, color, material, choca)
		local lista = {}
		for i, p3 in { pos, Espejo.punto(pos, sumaY) } do
			local p = Instance.new("Part")
			p.Name = nombre
			p.Anchored = true
			p.Size = tamano
			p.CFrame = CFrame.new(p3)
			p.Color = color
			p.Material = material or Enum.Material.SmoothPlastic
			p.TopSurface = Enum.SurfaceType.Smooth
			p.BottomSurface = Enum.SurfaceType.Smooth
			p.CanCollide = choca ~= false
			p.Parent = carpeta
			lista[i] = p
		end
		return lista
	end

	-- lado: "s" = suelo, "t" = techo
	local function placa(lado, z0, largo, ancho)
		ancho = ancho or 14
		local cy = if lado == "s" then y - 1 else y + H + 1
		local partes = par("Placa", Vector3.new(ancho, 2, largo), Vector3.new(0, cy, z0 + largo / 2), NOCHE)
		local color = if lado == "s" then CIAN else ROSA
		for _, l in { -1, 1 } do
			par("Borde", Vector3.new(0.4, 2.1, largo), Vector3.new(l * (ancho / 2 - 0.2), cy, z0 + largo / 2), color, neon, false)
		end
		return partes
	end

	-- Zona roja: mata al tocarla. Con "fase" se prende y apaga.
	local function rojo(lado, z0, largo, fase)
		local cy = if lado == "s" then y + 0.2 else y + H - 0.2
		local r = {
			partes = par("Rojo", Vector3.new(13, 0.4, largo), Vector3.new(0, cy, z0 + largo / 2), ROJO, neon, false),
			lado = lado, z0 = z0, z1 = z0 + largo, fase = fase, activo = true,
		}
		table.insert(m.rojos, r)
		return r
	end

	-- Avanza creando suelo y/o techo
	local function tramo(largo, suelo, techo)
		if suelo then placa("s", z, largo) end
		if techo then placa("t", z, largo) end
		z += largo
	end

	-- Muro que sale del suelo o del techo y deja paso solo por el otro lado
	local function muro(lado, dz)
		local alto = 15
		local cy = if lado == "s" then y + alto / 2 else y + H - alto / 2
		par("Muro", Vector3.new(14, alto, 2), Vector3.new(0, cy, z + dz), if lado == "s" then CIAN else ROSA, Enum.Material.Glass)
	end

	local function barra(dz, ritmo, fase)
		table.insert(m.barras, {
			partes = par("Barra", Vector3.new(16, 1, 1), Vector3.new(0, y + H / 2, z + dz), ROJO, neon, false),
			z = z + dz, ritmo = ritmo, fase = fase, y = y + H / 2,
		})
	end

	local function cinta(lado, z0, largo, velocidad)
		local partes = placa(lado, z0, largo)
		for _, p in partes do
			p.Color = if velocidad > 0 then Color3.fromRGB(40, 150, 90) else Color3.fromRGB(150, 90, 30)
			table.insert(m.cintas, { parte = p, velocidad = Vector3.new(0, 0, velocidad) })
		end
	end

	-- Puerta que cada jugador abre solo para sí mismo
	local function puertaPropia(nombre, dz)
		par(nombre, Vector3.new(20, H, 2), Vector3.new(0, y + H / 2, z + dz), Color3.fromRGB(120, 60, 200), neon)
	end

	local function reliquia(cy, dz)
		local pos = Vector3.new(0, y + cy, z + dz)
		local partes = par("Reliquia", Vector3.new(3, 3, 3), pos, Color3.fromRGB(255, 210, 70), neon, false)
		table.insert(mapa.reliquias, { parte = partes[1], posicion = pos, mundo = 2 })
	end

	local function base()
		local i = #mapa.bases + 1
		local n = i - Config.Mundos[2].inicio + 1
		placa("s", z, 14, 20)
		placa("t", z, 14, 20)
		local luz = par("Luz" .. i, Vector3.new(20, 0.2, 1), Vector3.new(0, y + 0.1, z + 1), Color3.fromRGB(110, 110, 130), neon, false)
		for lado, p in luz do
			local cartel = Instance.new("BillboardGui")
			cartel.Size = UDim2.fromScale(16, 3)
			cartel.StudsOffsetWorldSpace = Vector3.new(0, if lado == 1 then 13 else -13, 0)
			cartel.MaxDistance = 140
			cartel.Parent = p
			local t = Instance.new("TextLabel")
			t.Size = UDim2.fromScale(1, 1)
			t.BackgroundTransparency = 1
			t.TextScaled = true
			t.Font = Enum.Font.FredokaOne
			t.TextColor3 = CIAN
			t.TextStrokeTransparency = 0.3
			t.Rotation = if lado == 1 then 0 else 180
			t.Text = (if n <= 12 then n .. ". " else "") .. Config.Niveles[i][1]
			t.Parent = cartel
		end
		table.insert(mapa.bases, { z0 = z, z1 = z + 14, y = y, luz = luz[1] })
		z += 14
	end

	local inicio = z
	-- 1. Arriba es abajo
	base()
	tramo(12, true, true)
	tramo(26, false, true)
	tramo(14, true, true)
	-- 2. Zigzag
	base()
	for _ = 1, 2 do
		tramo(10, true, true)
		tramo(16, false, true)
		tramo(12, true, true)
		tramo(16, true, false)
	end
	-- 3. Pisos rojos
	base()
	for i = 1, 4 do
		rojo(if i % 2 == 1 then "s" else "t", z + 12, 14)
		tramo(26, true, true)
	end
	tramo(8, true, true)
	-- 4. Salto de fe: hay que voltear en el aire
	base()
	tramo(8, true, false)
	for i = 1, 5 do
		z += 4
		tramo(14, i % 2 == 0, i % 2 == 1)
	end
	tramo(10, true, true)
	-- 5. Rascacielos
	base()
	reliquia(H / 2, 5)
	for i = 1, 5 do
		muro(if i % 2 == 1 then "s" else "t", i * 15)
	end
	tramo(84, true, true)
	-- 6. Semáforo
	base()
	rojo("s", z + 6, 60, 0)
	rojo("t", z + 6, 60, 2)
	tramo(72, true, true)
	-- 7. Elevadores láser
	base()
	for i = 1, 5 do barra(i * 12, 1.1 + i * 0.1, i * 1.3) end
	tramo(68, true, true)
	-- 8. La isla: una placa flotante a media altura
	base()
	reliquia(19, 14)
	tramo(8, true, false)
	par("Isla", Vector3.new(14, 2, 40), Vector3.new(0, y + 13, z + 20), CIAN, Enum.Material.Glass)
	tramo(12, true, false)
	z += 16
	tramo(26, false, true)
	tramo(14, true, true)
	-- 9. Cintas
	base()
	tramo(12, true, true)
	cinta("s", z, 40, -22)
	cinta("t", z, 40, 6)
	z += 40
	tramo(16, true, true)
	cinta("s", z, 40, 6)
	cinta("t", z, 40, -22)
	rojo("s", z + 14, 5)
	z += 40
	tramo(10, true, true)
	-- 10. Tres llaves
	base()
	for i, k in { { 1.5, 12 }, { H - 3, 30 }, { 3, 48 } } do
		local pos = Vector3.new(0, y + k[1] + 1.5, z + k[2])
		local partes = par("Llave" .. i, Vector3.new(2, 2, 2), pos, Color3.fromRGB(255, 220, 60), neon, false)
		m.llaves[i] = { partes = partes, posicion = pos }
	end
	rojo("s", z + 20, 20)
	rojo("t", z + 38, 16)
	reliquia(H / 2, 56)
	puertaPropia("PuertaLlaves", 62)
	tramo(70, true, true)
	-- 11. Losas del cielo
	base()
	tramo(6, true, false)
	for i = 1, 8 do
		z += 4
		tramo(9, i % 2 == 0, i % 2 == 1)
	end
	tramo(10, true, true)
	-- 12. El examen
	base()
	muro("s", 16)
	muro("t", 32)
	tramo(42, true, true)
	rojo("s", z + 4, 30, 0)
	rojo("t", z + 4, 30, 2)
	tramo(38, true, true)
	tramo(8, true, false)
	z += 4
	tramo(14, false, true)
	z += 4
	tramo(10, true, false)
	barra(8, 1.4, 0)
	tramo(14, true, true)
	-- 13. El Dron
	base()
	m.jefe.z0 = z
	m.jefe.s = rojo("s", z + 4, 52)
	m.jefe.t = rojo("t", z + 4, 52)
	m.jefe.s.jefe, m.jefe.t.jefe = true, true
	local centro = Vector3.new(0, y + H / 2, z + 48)
	m.jefe.dron = par("Dron", Vector3.new(7, 7, 7), centro, Color3.fromRGB(25, 25, 40), Enum.Material.Metal, false)
	m.jefe.ojo = par("OjoDron", Vector3.new(4, 4, 1), centro - Vector3.new(0, 0, 3.4), CIAN, neon, false)
	for _, p in m.jefe.dron do p.Shape = Enum.PartType.Ball end
	puertaPropia("PuertaDron", 58)
	tramo(56, true, true)
	m.jefe.z1 = z
	tramo(8, true, true)
	-- 14. Meta
	base()
	tramo(24, true, true)
	for _, p in par("Portal", Vector3.new(12, 14, 1), Vector3.new(0, y + 7, z - 4), CIAN, neon, false) do p.Transparency = 0.3 end
	mapa.portales[2] = z - 6

	-- Rascacielos de adorno
	local azar = Random.new(11)
	for dz = inicio, z, 32 do
		for _, l in { -1, 1 } do
			local alto = azar:NextNumber(90, 170)
			local px, ancho = l * azar:NextNumber(45, 75), azar:NextNumber(16, 26)
			local cy = y + azar:NextNumber(25, 60) - alto / 2
			par("Edificio", Vector3.new(ancho, alto, ancho), Vector3.new(px, cy, dz), Color3.fromRGB(24, 24, 44))
			for k = 1, 3 do
				par("Ventanas", Vector3.new(ancho + 0.4, 1.2, ancho + 0.4), Vector3.new(px, cy + alto / 2 - k * 14, dz), if k % 2 == 0 then CIAN else ROSA, neon, false)
			end
		end
	end
	return z
end

return Mundo2
