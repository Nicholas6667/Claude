-- Piezas que comparten los mundos 3 al 8. "k.z" y "k.y" son el cursor de construcción.
local Kit = {}

local neon = Enum.Material.Neon
local ROJO = Color3.fromRGB(255, 40, 50)

function Kit.nuevo(Config, mapa, numero, z, tema)
	local carpeta = Instance.new("Folder")
	carpeta.Name = "Mundo" .. numero
	carpeta.Parent = mapa.carpeta
	local info = Config.Mundos[numero]
	local m = {
		carpeta = carpeta, peligros = {}, visibles = {}, llaves = {}, aguante = {}, techos = {},
		fragiles = {}, rompibles = {}, viento = {}, cintas = {}, botones = {}, puertas = {}, copiaX = nil,
	}
	mapa.mundos[numero] = m
	local k = { z = z, y = mapa.bases[#mapa.bases].y, m = m, tema = tema }

	-- Pieza en posición absoluta en Z y relativa a la altura actual
	function k.caja(nombre, tam, x, dy, pz, color, material, choca)
		local p = Instance.new("Part")
		p.Name = nombre
		p.Anchored = true
		p.Size = tam
		p.CFrame = CFrame.new(x, k.y + dy, pz)
		p.Color = color
		p.Material = material or tema.material
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.CanCollide = choca ~= false
		p.Parent = carpeta
		return p
	end

	-- Placa de piso en el cursor, sin avanzar
	function k.placa(pz, largo, o)
		o = o or {}
		return k.caja(o.nombre or "Piso", Vector3.new(o.ancho or 16, o.grosor or 2, largo), o.x or 0, (o.dy or 0) - (o.grosor or 2) / 2, pz + largo / 2, o.color or tema.piso, o.material)
	end
	function k.piso(largo, o)
		local p = k.placa(k.z, largo, o)
		k.z += largo
		return p
	end
	function k.hueco(largo) k.z += largo end
	-- Sube el nivel: la siguiente placa tiene cara completa hacia abajo
	function k.subir(alto, largo)
		k.y += alto
		return k.piso(largo, { grosor = alto + 2 })
	end

	-- mover(t, parte) devuelve (activo, aviso). Sin "mover" siempre quema.
	function k.peligro(parte, mover)
		parte.CanCollide = false
		table.insert(m.peligros, { parte = parte, mover = mover, activo = true })
		return parte
	end
	function k.visible(parte, prueba)
		table.insert(m.visibles, { parte = parte, prueba = prueba })
	end
	-- Zona de piso que se prende por turnos
	function k.quema(pz, largo, prueba, o)
		o = o or {}
		return k.peligro(k.caja("Rojo", Vector3.new(o.ancho or 15, 0.4, largo), o.x or 0, 0.2, pz + largo / 2, ROJO, neon), prueba)
	end
	-- Objeto que va y viene de lado a lado
	function k.barredora(pz, tam, amplitud, ritmo, fase, color)
		local cy = k.y + tam.Y / 2
		local p = k.caja("Barredora", tam, 0, tam.Y / 2, pz, color or ROJO, neon)
		k.peligro(p, function(t, parte)
			parte.CFrame = CFrame.new(math.sin(t * ritmo + fase) * amplitud, cy, pz)
			return true
		end)
	end
	-- Cae cada "periodo" segundos: arriba 60%, abajo 15%
	function k.prensa(pz, tam, periodo, fase, color)
		local base = k.y + tam.Y / 2
		local p = k.caja("Prensa", tam, 0, tam.Y / 2 + 16, pz, color or tema.acento)
		k.peligro(p, function(t, parte)
			local f = ((t + fase) % periodo) / periodo
			local alto = if f < 0.6 then 16 elseif f < 0.7 then 16 * (0.7 - f) / 0.1 elseif f < 0.85 then 0 else 16 * (f - 0.85) / 0.15
			parte.CFrame = CFrame.new(0, base + alto, pz)
			return true
		end)
	end
	-- Brazo que gira alrededor de un punto
	function k.brazo(pz, tam, ritmo, fase, x)
		x = x or 0
		local cy = k.y + tam.Y / 2
		local p = k.caja("Brazo", tam, x, tam.Y / 2, pz, ROJO, neon)
		k.peligro(p, function(t, parte)
			parte.CFrame = CFrame.new(x, cy, pz) * CFrame.Angles(0, t * ritmo + fase, 0)
			return true
		end)
	end
	-- Cortina de láser que se prende y apaga
	function k.cortina(pz, prueba, x)
		return k.peligro(k.caja("Cortina", Vector3.new(16, 16, 0.8), x or 0, 8, pz, ROJO, neon), prueba)
	end

	function k.llave(x, dy, dz)
		local etapa = #mapa.bases
		m.llaves[etapa] = m.llaves[etapa] or {}
		local lista = m.llaves[etapa]
		local pos = Vector3.new(x, k.y + dy, k.z + dz)
		k.caja("LlaveG" .. etapa .. "_" .. (#lista + 1), Vector3.new(2, 2, 2), x, dy, pos.Z, Color3.fromRGB(255, 220, 60), neon, false)
		table.insert(lista, pos)
		return pos
	end
	-- Muro que cada jugador abre solo para sí mismo (con llaves o aguantando)
	function k.puertaPropia(dz, ancho, x)
		return k.caja("PuertaG" .. #mapa.bases, Vector3.new(ancho or 24, 30, 2), x or 0, 15, k.z + dz, Color3.fromRGB(120, 60, 200), neon)
	end
	function k.aguanta(z0, z1)
		m.aguante[#mapa.bases] = { z0 = z0, z1 = z1 }
	end
	function k.reliquia(x, dy, dz)
		local pos = Vector3.new(x, k.y + dy, k.z + dz)
		local p = k.caja("Reliquia", Vector3.new(3, 3, 3), x, dy, pos.Z, Color3.fromRGB(255, 210, 70), neon, false)
		p.Shape = Enum.PartType.Ball
		table.insert(mapa.reliquias, { parte = p, posicion = pos, mundo = numero })
	end

	function k.base()
		local i = #mapa.bases + 1
		local n = i - info.inicio + 1
		for _, dx in if m.copiaX then { 0, m.copiaX } else { 0 } do
			k.placa(k.z, 14, { nombre = "Base", ancho = 20, x = dx, color = tema.base })
			local luz = k.caja("Luz" .. i, Vector3.new(20, 0.2, 1), dx, 0.1, k.z + 1, Color3.fromRGB(110, 110, 130), neon, false)
			for _, l in { -1, 1 } do
				k.caja("Poste", Vector3.new(1, 12, 1), dx + 9.5 * l, 6, k.z + 1, tema.acento, neon)
			end
			local cartel = Instance.new("BillboardGui")
			cartel.Size = UDim2.fromScale(16, 3)
			cartel.StudsOffsetWorldSpace = Vector3.new(0, 14, 0)
			cartel.MaxDistance = 140
			cartel.Parent = luz
			local t = Instance.new("TextLabel")
			t.Size = UDim2.fromScale(1, 1)
			t.BackgroundTransparency = 1
			t.TextScaled = true
			t.Font = Enum.Font.FredokaOne
			t.TextColor3 = tema.texto
			t.TextStrokeTransparency = 0.3
			t.Text = (if n <= 12 then n .. ". " else "") .. Config.Niveles[i][1]
			t.Parent = cartel
		end
		table.insert(mapa.bases, { z0 = k.z, z1 = k.z + 14, y = k.y })
		k.z += 14
	end

	-- Meta con portal al siguiente mundo
	function k.meta()
		k.base()
		for _, dx in if m.copiaX then { 0, m.copiaX } else { 0 } do
			k.placa(k.z, 20, { ancho = 30, x = dx })
			k.caja("Portal", Vector3.new(12, 14, 1), dx, 7, k.z + 16, tema.acento, neon, false).Transparency = 0.3
		end
		mapa.portales[numero] = k.z + 14
		k.z += 20
	end

	-- Persecución: "partes" son {parte, x, dy, dz}. eje "Z" persigue; eje "Y" sube.
	function k.caza(z0, z1, velocidad, partes, eje)
		m.caza = {
			etapa = #mapa.bases, z0 = z0, z1 = z1, velocidad = velocidad, partes = partes, eje = eje or "Z",
			y = k.y, activo = false, pos = 0, tiempo = 0, freno = 0,
		}
		local reja = k.caja("Reja", Vector3.new(30, 26, 1), 0, 13, z0, ROJO, neon, false)
		reja.Transparency = 1
		m.caza.reja = reja
	end
	return k
end

return Kit
