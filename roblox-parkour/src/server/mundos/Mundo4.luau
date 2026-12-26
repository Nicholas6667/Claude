-- Mundo 4: Laboratorio del Tiempo. El pasado está en X = 0 y el futuro en X = 400.
return function(Kit, Config, mapa, z)
	local C = Color3.fromRGB
	local k = Kit.nuevo(Config, mapa, 4, z, {
		piso = C(170, 130, 80), base = C(90, 100, 120), acento = C(90, 255, 220), texto = C(170, 255, 235), material = Enum.Material.Metal,
	})
	local F = 400
	k.m.copiaX = F
	local PAS, FUT = C(176, 134, 82), C(60, 90, 130)

	-- Silueta transparente de lo que existe en la otra época, para no saltar a ciegas
	local function fantasma(tam, x, dy, pz, color)
		local p = k.caja("Fantasma", tam, x, dy, pz, color, Enum.Material.Neon, false)
		p.Transparency = 0.8
	end

	-- Agrega placas en el pasado, en el futuro o en ambos
	local function tramo(largo, pasado, futuro, o)
		o = o or {}
		if pasado then k.placa(k.z, largo, { color = PAS, material = Enum.Material.Wood, grosor = o.grosor }) end
		if futuro then k.placa(k.z, largo, { x = F, color = FUT, grosor = o.grosor }) end
		if pasado ~= futuro then
			fantasma(Vector3.new(16, 0.4, largo), if pasado then F else 0, -0.2, k.z + largo / 2, if pasado then C(255, 190, 100) else C(90, 220, 255))
		end
		k.z += largo
	end
	local function muro(dz, x)
		k.caja("Muro", Vector3.new(18, 24, 2), x, 12, k.z + dz, if x == 0 then C(120, 80, 50) else C(40, 60, 90))
		-- Marca en el piso de la otra época: ahí hay un muro
		fantasma(Vector3.new(16, 0.3, 2), F - x, 0.15, k.z + dz, if x == 0 then C(255, 190, 100) else C(90, 220, 255))
	end
	local function alterna(lista, largo, hueco)
		for i = 1, #lista do
			k.hueco(hueco)
			local c = lista:sub(i, i)
			tramo(largo, c == "p", c == "f")
		end
		k.hueco(hueco)
	end
	local function turno(fase)
		return function(t)
			t = (t + fase) % 4
			return t > 0.8 and t < 2.3, t <= 0.8
		end
	end
	local function pulso(fase)
		return function(t) return (t + fase) % 2.4 < 1.2 end
	end

	k.base() -- 1 Dos épocas
	tramo(12, true, true) tramo(24, false, true) tramo(14, true, true)
	k.base() -- 2 Muros del ayer
	for i = 1, 5 do muro(i * 13, if i % 2 == 1 then 0 else F) end
	tramo(76, true, true)
	k.base() -- 3 Puente partido
	tramo(8, true, true) alterna("fpfpfp", 11, 0) tramo(8, true, true)
	k.base() -- 4 Cambio en el aire
	tramo(8, true, true) alterna("fpfpf", 9, 6) tramo(10, true, true)
	k.base() -- 5 Láseres viejos
	k.reliquia(0, 17, 6)
	for _, dz in { 12, 32, 52 } do k.cortina(k.z + dz, pulso(dz)) end
	for _, dz in { 22, 42 } do muro(dz, F) end
	k.placa(k.z + 1, 4, { x = F, dy = 6, color = FUT })
	tramo(62, true, true)
	k.base() -- 6 Corriente alterna
	k.quema(k.z + 6, 60, turno(0))
	k.quema(k.z + 6, 60, turno(2), { x = F })
	tramo(72, true, true)
	k.base() -- 7 Escalera temporal
	tramo(10, true, true)
	for i = 1, 7 do
		k.hueco(3)
		k.y += 5.5
		tramo(9, i % 2 == 0, i % 2 == 1)
	end
	k.hueco(3)
	tramo(10, true, true)
	k.base() -- 8 Engranajes
	for i = 1, 4 do
		k.brazo(k.z + i * 15, Vector3.new(15, 2.5, 1.5), 1.6, i)
		k.brazo(k.z + i * 15, Vector3.new(15, 2.5, 1.5), -1.6, i + 1.5, F)
	end
	tramo(76, true, true)
	k.base() -- 9 Pasillo de paradojas
	for i = 1, 7 do muro(i * 11, if i % 2 == 1 then 0 else F) end
	k.cortina(k.z + 27.5, pulso(0), F) k.cortina(k.z + 49.5, pulso(1), F)
	tramo(88, true, true)
	k.base() -- 10 Tres llaves
	k.llave(0, 3, 20) k.llave(F, 3, 32) k.llave(0, 3, 44)
	muro(14, 0) muro(26, F) muro(26, 0) muro(38, 0)
	-- El muro 26 tapa ambas épocas: se rodea por la pasarela del futuro
	k.placa(k.z + 20, 14, { x = F + 14, ancho = 12, color = FUT })
	k.puertaPropia(54) k.puertaPropia(54, 24, F)
	k.reliquia(14, 3, 27)
	k.placa(k.z + 20, 14, { x = 14, ancho = 12, color = PAS })
	tramo(62, true, true)
	k.base() -- 11 Contra el reloj
	tramo(8, true, true) alterna("ffpfppfpf", 8, 6) tramo(10, true, true)
	k.base() -- 12 El examen
	muro(12, 0) muro(24, F)
	tramo(32, true, true) alterna("pfp", 9, 6) tramo(10, true, true)
	k.quema(k.z + 2, 32, turno(0)) k.quema(k.z + 2, 32, turno(2), { x = F })
	tramo(38, true, true)
	k.cortina(k.z + 8, pulso(0)) muro(8, F)
	k.reliquia(0, 10, 14)
	tramo(18, true, true)
	k.base() -- 13 El reloj
	tramo(10, true, true)
	local z0 = k.z
	for _, x in { 0, F } do
		k.placa(k.z, 36, { x = x, ancho = 36, color = if x == 0 then PAS else FUT })
		k.brazo(k.z + 18, Vector3.new(51, 9, 1.5), if x == 0 then 1.5 else -1.5, 0, x)
		k.caja("Eje", Vector3.new(4, 14, 4), x, 7, k.z + 18, C(255, 210, 90), Enum.Material.Neon)
	end
	k.aguanta(z0, z0 + 36)
	k.z += 36
	k.puertaPropia(9) k.puertaPropia(9, 24, F)
	tramo(16, true, true)
	k.meta()

	local azar = Random.new(4)
	for dz = z, k.z, 36 do
		for _, l in { -1, 1 } do
			local alto = azar:NextNumber(40, 90)
			local x = l * azar:NextNumber(48, 70)
			k.caja("Pilar", Vector3.new(8, alto, 8), x, -20, dz, C(110, 80, 50), Enum.Material.Brick)
			k.caja("Tubo", Vector3.new(6, alto, 6), F + x, -20, dz, C(60, 220, 230), Enum.Material.Neon).Transparency = 0.4
		end
	end
	return k.z
end
