-- Mundo 5: Disco Infinita. Todo va al ritmo de Config.Pulso y tienes un impulso.
return function(Kit, Config, mapa, z)
	local C = Color3.fromRGB
	local k = Kit.nuevo(Config, mapa, 5, z, {
		piso = C(45, 30, 70), base = C(80, 40, 130), acento = C(255, 80, 220), texto = C(255, 180, 250), material = Enum.Material.SmoothPlastic,
	})
	local P = Config.Pulso
	local neon = Enum.Material.Neon
	local LUCES = { C(255, 80, 200), C(80, 220, 255), C(255, 220, 70), C(120, 255, 130) }
	k.m.bocinas = {}

	-- Losas que existen 5 de cada 8 pulsos, la mitad desfasadas
	local function losas(n, largo, hueco)
		for i = 1, n do
			k.hueco(hueco)
			local p = k.piso(largo, { ancho = 10, color = LUCES[i % 4 + 1], material = neon, nombre = "Losa" })
			local fase = (i % 2) * 4
			k.visible(p, function(t)
				local b = (t / P + fase) % 8
				return b < 5, b > 4
			end)
		end
		k.hueco(hueco)
	end
	-- Franjas que se prenden en ola
	local function ola(n)
		for i = 1, n do
			k.quema(k.z, 6, function(t)
				local b = (t / P - i) % 6
				return b >= 1 and b < 2.5, b < 1
			end)
			k.piso(6)
		end
	end
	-- Mitad izquierda y mitad derecha se turnan
	local function mitades(largo)
		for l = 0, 1 do
			k.quema(k.z, largo, function(t)
				local b = (t / P + l * 4) % 8
				return b >= 1.5 and b < 4, b < 1.5
			end, { ancho = 8, x = l * 8 - 4 })
		end
		k.piso(largo)
	end
	local function bocina(dz, fuerza, x)
		local p = k.caja("Bocina", Vector3.new(7, 0.6, 7), x or 0, 0.3, k.z + dz, LUCES[2], neon, false)
		table.insert(k.m.bocinas, { parte = p, fuerza = fuerza or 95 })
	end
	local function cortina(dz, fase)
		k.cortina(k.z + dz, function(t)
			local b = (t / P + fase) % 4
			return b < 2, b > 3
		end)
	end

	k.base() -- 1 Siente el ritmo
	k.piso(6) losas(4, 9, 5) k.piso(8)
	k.base() -- 2 Impulso
	k.piso(10) k.hueco(19) k.piso(14) k.hueco(19) k.piso(12)
	k.base() -- 3 Bocinas
	bocina(8) k.piso(14) k.subir(16, 16) bocina(-6) k.subir(16, 14)
	k.base() -- 4 Ecualizador
	k.piso(6) ola(10) k.piso(6)
	k.base() -- 5 Izquierda, derecha
	k.piso(6) mitades(56) k.piso(6)
	k.base() -- 6 Discos giratorios
	for i = 1, 4 do k.brazo(k.z + i * 14, Vector3.new(15, 2, 1.5), if i % 2 == 0 then 1.7 else -1.7, i) end
	k.piso(70)
	k.base() -- 7 Losas lejanas
	k.piso(8) losas(3, 12, 14) k.piso(10)
	k.base() -- 8 Luces láser
	for i = 1, 5 do cortina(i * 11, i) end
	k.reliquia(0, 25, 62)
	bocina(62)
	k.piso(70)
	k.base() -- 9 Rebote e impulso
	bocina(9) k.piso(12) k.hueco(24) k.piso(14)
	k.base() -- 10 Tres llaves
	k.llave(0, 24, 10) bocina(10)
	k.llave(-5, 3, 30) k.llave(5, 3, 44)
	k.brazo(k.z + 37, Vector3.new(15, 2, 1.5), 1.8, 0)
	k.puertaPropia(56)
	k.piso(64)
	k.base() -- 11 Solo de batería
	k.piso(6) ola(5) k.piso(6) mitades(28) k.piso(6) losas(3, 9, 5) k.piso(8)
	k.reliquia(0, 10, -34)
	k.base() -- 12 El examen
	k.piso(10) k.hueco(19) k.piso(12) cortina(6, 0) k.piso(12) ola(5) bocina(8) k.piso(12) k.subir(16, 12) losas(2, 10, 12) k.piso(12)
	k.reliquia(0, 25, -6) bocina(-6)
	k.base() -- 13 El DJ
	k.piso(6, { ancho = 42 })
	local z0 = k.z
	for f = 0, 2 do
		for c = 0, 2 do
			k.quema(z0 + f * 14, 14, function(t)
				-- Cada 5 pulsos cambian las casillas seguras: una por fila
				local n = math.floor(t / (P * 5))
				local b = (t / P) % 5
				local segura = ((n * 7 + math.floor(n / 3)) + f * (n % 2 + 1)) % 3
				if c == segura then return false end
				return b > 2.6 and b < 4.2, b <= 2.6
			end, { ancho = 14, x = c * 14 - 14 })
		end
	end
	k.placa(z0, 42, { ancho = 42 })
	k.caja("DJ", Vector3.new(12, 8, 6), 0, 22, z0 + 46, LUCES[1], neon, false)
	k.aguanta(z0, z0 + 42)
	k.z += 42
	k.puertaPropia(1, 42)
	k.piso(12)
	k.meta()

	local azar = Random.new(5)
	for dz = z, k.z, 30 do
		for _, l in { -1, 1 } do
			for b = 0, 2 do
				local alto = azar:NextNumber(20, 80)
				k.caja("Barra", Vector3.new(5, alto, 5), l * (46 + b * 8), alto / 2 - 50, dz, LUCES[b + 1], neon)
			end
		end
	end
	return k.z
end
