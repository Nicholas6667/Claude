-- Mundo 7: Fábrica de Imanes. Q te jala al imán más cercano y te lanza.
return function(Kit, Config, mapa, z)
	local C = Color3.fromRGB
	local k = Kit.nuevo(Config, mapa, 7, z, {
		piso = C(100, 102, 112), base = C(200, 140, 40), acento = C(255, 170, 40), texto = C(255, 215, 130), material = Enum.Material.DiamondPlate,
	})
	local neon = Enum.Material.Neon
	k.m.imanes = {}
	local function iman(x, dy, dz, prueba)
		local p = k.caja("Iman", Vector3.new(4, 4, 4), x, dy, k.z + dz, C(60, 140, 255), neon, false)
		p.Shape = Enum.PartType.Ball
		table.insert(k.m.imanes, p)
		if prueba then k.visible(p, prueba) end
	end
	local function sierra(dz, ritmo, fase)
		k.barredora(k.z + dz, Vector3.new(6, 5, 1.5), 5, ritmo, fase, C(220, 225, 235))
	end
	local function cinta(largo, velocidad)
		local p = k.piso(largo, { color = if velocidad < 0 then C(150, 80, 40) else C(60, 130, 80), nombre = "Cinta" })
		table.insert(k.m.cintas, { parte = p, velocidad = Vector3.new(0, 0, velocidad) })
	end
	local function prensas(n, paso)
		for i = 1, n do k.prensa(k.z + i * paso, Vector3.new(15, 12, 7), 3, i * 0.8) end
	end

	k.base() -- 1 Tu primer imán
	k.piso(10) iman(0, 14, 18) k.hueco(32) k.piso(14)
	k.base() -- 2 De imán en imán
	k.piso(10) iman(0, 14, 18) iman(0, 14, 44) k.hueco(58) k.piso(14)
	k.base() -- 3 Prensas
	prensas(4, 14) k.piso(70)
	k.base() -- 4 Hacia arriba
	k.piso(12) iman(0, 28, 8) k.hueco(12) k.y += 20 k.piso(16) iman(0, 28, 8) k.hueco(12) k.y += 20 k.piso(14)
	k.base() -- 5 Banda contraria
	k.piso(6) sierra(14, 1.1, 0) sierra(34, 1.3, 2) cinta(48, -7) k.piso(8)
	k.base() -- 6 Imanes con falla
	local function falla(fase) return function(t) local b = (t + fase) % 3.4 return b < 2.4, b > 1.9 end end
	k.piso(10) iman(0, 14, 18, falla(0)) k.hueco(32) k.piso(14) iman(0, 14, 18, falla(1)) k.hueco(32) k.piso(12)
	k.base() -- 7 Sierras
	k.reliquia(0, 10, 6)
	for i = 1, 5 do sierra(i * 12, 1 + i * 0.1, i * 1.9) end
	k.piso(72)
	k.base() -- 8 Zigzag aéreo
	k.piso(10) iman(-8, 14, 18) iman(8, 14, 40) iman(-8, 14, 62) iman(0, 14, 84) k.hueco(98) k.piso(16, { ancho = 24 })
	k.base() -- 9 Línea de montaje
	k.piso(6) prensas(3, 14) cinta(52, 5) k.piso(8) sierra(12, 1.3, 0) cinta(24, -7) k.piso(8)
	k.base() -- 10 Tres llaves
	k.piso(10) k.llave(0, 14, 18) iman(0, 14, 18) k.hueco(32) k.llave(-6, 3, 8) k.llave(6, 3, 20) sierra(14, 1.2, 0)
	k.puertaPropia(28) k.piso(36)
	k.base() -- 11 Vuelo largo
	k.piso(10)
	for i = 1, 4 do iman(0, 14, 18) k.hueco(32) k.piso(9, { ancho = 10 }) end
	k.reliquia(0, 10, -4)
	k.piso(6)
	k.base() -- 12 El examen
	prensas(2, 13) k.piso(38) iman(0, 14, 18, falla(0)) k.hueco(32) sierra(12, 1.3, 0) k.piso(24) iman(0, 28, 8) k.hueco(12) k.y += 20
	k.reliquia(0, 10, 8)
	k.piso(16) iman(0, 14, 18) iman(0, 14, 44) k.hueco(58) k.piso(14)
	k.base() -- 13 Metal fundido: sube antes de que te alcance
	local z0, y0 = k.z, k.y
	k.piso(16)
	local largo = 16 + 8 * 28
	local metal = k.caja("Metal", Vector3.new(60, 2, largo), 0, -30, z0 + largo / 2, C(255, 110, 20), neon, false)
	k.caza(z0, z0 + largo, 6, { { metal, 0, -1, largo / 2 } }, "Y")
	k.m.caza.pos0 = -30
	for i = 1, 8 do
		iman(0, 28, 8) k.hueco(12) k.y += 20
		k.piso(16)
	end
	k.meta()

	local azar = Random.new(7)
	for dz = z, k.z, 34 do
		for _, l in { -1, 1 } do
			local alto = azar:NextNumber(60, 130)
			-- Las chimeneas siguen la altura del camino
			local suelo = y0
			for _, b in mapa.bases do if b.z0 <= dz then suelo = b.y end end
			k.caja("Chimenea", Vector3.new(9, alto, 9), l * azar:NextNumber(46, 70), suelo - k.y - 10, dz, C(80, 60, 55), Enum.Material.Brick)
		end
	end
	return k.z
end
