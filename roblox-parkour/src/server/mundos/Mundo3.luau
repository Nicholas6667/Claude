-- Mundo 3: Casa Gigante. Cambias entre chiquito (0.4) y gigante (1.6).
return function(Kit, Config, mapa, z)
	local C = Color3.fromRGB
	local k = Kit.nuevo(Config, mapa, 3, z, {
		piso = C(196, 140, 84), base = C(230, 90, 80), acento = C(80, 170, 240), texto = C(255, 240, 200), material = Enum.Material.WoodPlanks,
	})
	local m = k.m
	local COLORES = { C(240, 80, 80), C(80, 160, 240), C(250, 200, 60), C(100, 200, 110) }
	local plastico = Enum.Material.SmoothPlastic

	-- Hueco de 3 studs de alto: solo cabe el chiquito
	local function tunel(largo)
		local medio = k.z + largo / 2
		table.insert(m.techos, k.caja("Mueble", Vector3.new(16, 22, largo), 0, 14, medio, C(150, 95, 60)))
		for _, l in { -1, 1 } do
			k.caja("Mueble", Vector3.new(5, 3, largo), 5.5 * l, 1.5, medio, C(150, 95, 60))
		end
		k.piso(largo)
	end
	local function galletas(n)
		for _ = 1, n do
			k.hueco(4)
			local p = k.piso(6, { ancho = 9, nombre = "Galleta", color = C(222, 170, 100), material = Enum.Material.Sand, grosor = 1 })
			table.insert(m.fragiles, { parte = p, vuelve = 0 })
		end
		k.hueco(4)
	end
	local function bloques(dz)
		for i = 0, 3 do
			local p = k.caja("Bloque", Vector3.new(4, 18, 3), -6 + i * 4, 9, k.z + dz, COLORES[i + 1], plastico)
			table.insert(m.rompibles, { parte = p, vuelve = 0 })
		end
	end
	-- Columna de aire: levanta solo al chiquito
	local function ventilador(largo, alto)
		local p = k.caja("Viento", Vector3.new(14, alto + 14, largo), 0, (alto + 14) / 2 - 12, k.z + largo / 2, C(200, 240, 255), Enum.Material.ForceField, false)
		p.Transparency = 0.7
		table.insert(m.viento, { z0 = k.z - 1, z1 = k.z + largo + 1, y = k.y + alto })
		k.hueco(largo)
	end
	local GRIS = C(90, 90, 105)

	k.base() -- 1 Encógete
	k.piso(10) tunel(16) k.piso(10)
	k.base() -- 2 Pasos de gigante
	k.piso(8) k.hueco(13) k.piso(12) k.hueco(13) k.piso(12)
	k.base() -- 3 Escalón
	k.piso(12) tunel(12) k.piso(14) k.subir(10, 12)
	k.base() -- 4 Galletas
	k.reliquia(0, 17, 4)
	k.piso(8) galletas(6) k.piso(8)
	k.base() -- 5 Ventilador
	k.piso(8) ventilador(26, 14) k.y += 10 k.piso(14)
	k.base() -- 6 Muro de bloques
	k.piso(14) bloques(0) k.piso(14) tunel(12) k.piso(16) bloques(0) k.piso(10)
	k.base() -- 7 Aspiradoras
	for i = 1, 4 do k.barredora(k.z + i * 14, Vector3.new(6, 4, 5), 5, 0.9 + i * 0.12, i * 2, GRIS) end
	k.piso(68)
	k.base() -- 8 El zapato
	for i = 1, 4 do k.prensa(k.z + i * 15, Vector3.new(15, 12, 8), 3.2, i * 0.9, COLORES[i]) end
	k.reliquia(6, 17, 66)
	k.piso(72)
	k.base() -- 9 La cocina
	k.piso(8) k.hueco(13) k.piso(12) galletas(3) k.piso(10) ventilador(22, 12) k.y += 8 k.piso(14)
	k.base() -- 10 Tres llaves
	k.llave(0, 1.5, 18)
	k.piso(10) tunel(16) k.piso(4)
	k.llave(5, 19, 10)
	k.llave(-6, 2, 24)
	k.barredora(k.z + 24, Vector3.new(5, 4, 5), 5, 1.2, 0, GRIS)
	k.puertaPropia(34)
	k.piso(42)
	k.base() -- 11 Torre de libros
	k.piso(12)
	for i = 1, 3 do
		k.subir(10, 14)
		if i < 3 then tunel(8) k.piso(12) end
	end
	k.base() -- 12 El examen
	k.reliquia(0, 1.5, 20)
	k.piso(10) tunel(12) k.piso(12) k.hueco(13) k.piso(14) bloques(0) k.piso(12) galletas(3) k.piso(10)
	k.prensa(k.z + 8, Vector3.new(15, 12, 8), 3, 0, COLORES[1])
	k.piso(20) ventilador(20, 12) k.y += 8 k.piso(12)
	k.base() -- 13 El gato
	local z0 = k.z
	k.piso(12)
	for _ = 1, 4 do
		tunel(10) k.piso(12) k.hueco(13) k.piso(16) bloques(0) k.piso(12)
	end
	local gato = C(245, 150, 60)
	local ojo = C(120, 255, 90)
	k.caza(z0, k.z, 11, {
		{ k.caja("Gato", Vector3.new(16, 14, 16), 0, 9, z0, gato, Enum.Material.Fabric, false), 0, 9, -8 },
		{ k.caja("Gato", Vector3.new(4, 5, 3), -5, 18, z0, gato, Enum.Material.Fabric, false), -5, 18, -3 },
		{ k.caja("Gato", Vector3.new(4, 5, 3), 5, 18, z0, gato, Enum.Material.Fabric, false), 5, 18, -3 },
		{ k.caja("Gato", Vector3.new(3, 3, 1), -4, 12, z0, ojo, Enum.Material.Neon, false), -4, 12, 0.5 },
		{ k.caja("Gato", Vector3.new(3, 3, 1), 4, 12, z0, ojo, Enum.Material.Neon, false), 4, 12, 0.5 },
	})
	k.meta()

	-- Juguetes gigantes de adorno
	local azar = Random.new(3)
	for dz = z, k.z, 40 do
		for _, l in { -1, 1 } do
			local t = azar:NextNumber(14, 30)
			k.caja("Juguete", Vector3.new(t, t, t), l * azar:NextNumber(48, 75), azar:NextNumber(-70, -10), dz, COLORES[math.floor(azar:NextNumber(1, 4.99))], plastico)
		end
	end
	return k.z
end
