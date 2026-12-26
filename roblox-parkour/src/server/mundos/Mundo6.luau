-- Mundo 6: Bosque de Sombras.
-- "Solar" solo es sólida si tu linterna la alumbra; "Nocturna" solo si NO la alumbra. Eso lo decide tu cliente.
return function(Kit, Config, mapa, z)
	local C = Color3.fromRGB
	local k = Kit.nuevo(Config, mapa, 6, z, {
		piso = C(50, 62, 48), base = C(70, 60, 50), acento = C(255, 200, 90), texto = C(255, 225, 150), material = Enum.Material.Grass,
	})
	local neon = Enum.Material.Neon

	local function hoja(letra, pz, largo, o)
		o = o or {}
		return k.placa(pz, largo, {
			x = o.x, dy = o.dy, ancho = o.ancho or 10, grosor = 1, material = neon,
			nombre = if letra == "s" then "Solar" elseif letra == "n" then "Nocturna" else "Falsa",
			color = if letra == "s" then C(255, 220, 110) elseif letra == "n" then C(110, 90, 255) else C(160, 40, 40),
		})
	end
	-- Fila de hojas: s = solar, n = nocturna. xs = desvío a los lados
	local function fila(letras, largo, hueco, xs)
		for i = 1, #letras do
			k.hueco(hueco)
			hoja(letras:sub(i, i), k.z, largo, { x = if xs then xs * (if i % 2 == 0 then 1 else -1) else 0 })
			k.z += largo
		end
		k.hueco(hueco)
	end
	local function espectro(dz, ritmo, fase)
		k.barredora(k.z + dz, Vector3.new(5, 7, 4), 5.5, ritmo, fase, C(120, 60, 200))
	end
	-- Raíces que despiertan por turnos
	local function raices(n)
		for i = 1, n do
			k.quema(k.z, 7, function(t)
				local b = (t - i * 0.7) % 3.5
				return b >= 0.6 and b < 1.4, b < 0.6
			end)
			k.piso(7)
		end
	end

	k.base() -- 1 Enciende el camino
	k.piso(8) fila("ssss", 9, 5) k.piso(8)
	k.base() -- 2 Camino falso
	k.piso(8)
	for i = 1, 5 do
		k.hueco(5)
		local lado = if i == 1 or i == 4 or i == 5 then -5 else 5
		hoja("s", k.z, 9, { x = lado, ancho = 8 })
		hoja("f", k.z, 9, { x = -lado, ancho = 8 })
		k.z += 9
	end
	k.hueco(5) k.piso(8)
	k.base() -- 3 Apaga la luz
	k.piso(8) fila("nnnn", 9, 5) k.piso(8)
	k.base() -- 4 Prende y apaga
	k.piso(8) fila("snsnsn", 10, 4) k.piso(8)
	k.base() -- 5 Espectros
	k.reliquia(0, 9, 7)
	for i = 1, 5 do espectro(i * 12, 0.9 + i * 0.1, i * 2.1) end
	k.piso(72)
	k.base() -- 6 Troncos
	k.piso(8) k.placa(k.z, 24, { ancho = 3, color = C(110, 75, 45), material = Enum.Material.Wood }) k.z += 24
	k.piso(8)
	for i = 1, 3 do hoja(if i == 2 then "n" else "s", k.z, 9, { ancho = 4 }) k.z += 9 end
	k.piso(8)
	k.base() -- 7 Hongos
	k.piso(8)
	for i = 1, 6 do
		k.hueco(3) k.y += 5
		hoja("s", k.z, 9, { x = if i % 2 == 0 then 2 else -2 }) k.z += 9
	end
	k.hueco(3) k.piso(10)
	k.base() -- 8 Raíces
	k.piso(6) raices(9) k.piso(6)
	k.base() -- 9 Zigzag de sombras
	k.piso(8) fila("snnssn", 10, 3, 3.5) k.piso(8)
	k.base() -- 10 Tres llaves
	k.llave(-17, 3, 12) k.llave(17, 3, 28) k.llave(0, 3, 44)
	hoja("s", k.z + 8, 9, { x = -14, ancho = 14 })
	hoja("n", k.z + 24, 9, { x = 14, ancho = 14 })
	espectro(38, 1.2, 0)
	k.puertaPropia(52)
	k.piso(60)
	k.reliquia(0, 9, 12)
	k.base() -- 11 Noche cerrada
	k.piso(8) fila("ssnn", 10, 4) espectro(9, 1.2, 0) k.piso(18) fila("nsns", 10, 4) k.piso(8)
	k.base() -- 12 El examen
	k.piso(6) raices(4) k.piso(6) fila("sn", 10, 4) espectro(9, 1.3, 1) k.piso(18)
	k.y += 5 k.hueco(3) hoja("s", k.z, 9) k.z += 9 k.y += 5 k.hueco(3) k.piso(12) fila("ns", 10, 4) k.piso(8)
	k.reliquia(0, 9, -3)
	k.base() -- 13 La Sombra
	local z0 = k.z
	k.piso(16)
	for i = 1, 6 do
		fila(if i % 3 == 0 then "ss" else "s", 11, 4)
		k.piso(18)
	end
	local negro, blanco = C(8, 5, 15), C(255, 250, 220)
	k.caza(z0, k.z, 11.5, {
		{ k.caja("Sombra", Vector3.new(26, 26, 5), 0, 13, z0, negro, neon, false), 0, 13, -3 },
		{ k.caja("Sombra", Vector3.new(4, 5, 1), -6, 18, z0, blanco, neon, false), -6, 18, 0 },
		{ k.caja("Sombra", Vector3.new(4, 5, 1), 6, 18, z0, blanco, neon, false), 6, 18, 0 },
	})
	k.m.caza.luz = true -- alumbrarla la frena
	k.meta()

	local azar = Random.new(6)
	for dz = z, k.z, 22 do
		for _, l in { -1, 1 } do
			local x, alto = l * azar:NextNumber(34, 62), azar:NextNumber(70, 110)
			k.caja("Arbol", Vector3.new(5, alto, 5), x, alto / 2 - 60, dz, C(45, 32, 28), Enum.Material.Wood)
			k.caja("Copa", Vector3.new(20, 12, 20), x, alto - 60, dz, C(25, 45, 35), Enum.Material.Grass)
		end
	end
	return k.z
end
