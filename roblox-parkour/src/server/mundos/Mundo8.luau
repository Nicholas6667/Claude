-- Mundo 8: El Espejo. Tu reflejo repite tus pasos 3 segundos después y quema.
return function(Kit, Config, mapa, z)
	local C = Color3.fromRGB
	local k = Kit.nuevo(Config, mapa, 8, z, {
		piso = C(235, 235, 240), base = C(30, 30, 36), acento = C(255, 255, 255), texto = C(255, 255, 255), material = Enum.Material.SmoothPlastic,
	})
	local m = k.m
	m.sombra = true
	local NEGRO = C(28, 28, 34)

	-- El botón abre la puerta 1.5 s: tu reflejo tiene que pisarlo mientras tú esperas adelante
	local function puertaReflejo(dzBoton, dzPuerta)
		local b = { parte = k.caja("Boton", Vector3.new(16, 0.4, 6), 0, 0.2, k.z + dzBoton, C(255, 200, 60), Enum.Material.Neon, false), hasta = 0 }
		table.insert(m.botones, b)
		table.insert(m.puertas, { parte = k.caja("PuertaReflejo", Vector3.new(24, 28, 2), 0, 14, k.z + dzPuerta, C(120, 120, 140), Enum.Material.Neon), boton = b })
	end
	local function alternas(n, largo, hueco)
		for i = 1, n do
			k.hueco(hueco)
			local p = k.piso(largo, { ancho = 10, color = if i % 2 == 0 then NEGRO else nil })
			local fase = (i % 2) * 2
			k.visible(p, function(t) local b = (t + fase) % 4 return b < 2.7, b > 2.1 end)
		end
		k.hueco(hueco)
	end
	local function ola(n)
		for i = 1, n do
			k.quema(k.z, 7, function(t)
				local b = (t - i * 0.6) % 3.6
				return b >= 0.6 and b < 1.4, b < 0.6
			end)
			k.piso(7)
		end
	end

	k.base() -- 1 No te detengas
	k.piso(12) for _ = 1, 4 do k.hueco(6) k.piso(12) end
	k.base() -- 2 Ayúdate a ti mismo
	puertaReflejo(10, 42) k.piso(52)
	k.base() -- 3 Ida y vuelta
	k.piso(16) k.llave(-24, 3, 8) k.llave(24, 3, 24) k.puertaPropia(34, 64) k.piso(44, { ancho = 60 })
	k.base() -- 4 Blanco y negro
	k.piso(8) alternas(5, 9, 5) k.piso(8)
	k.base() -- 5 El pozo: baja por la llave y cambia de lugar con tu reflejo
	k.piso(10) k.llave(0, -13, 12)
	k.placa(k.z, 20, { dy = -16, x = 0, color = NEGRO })
	k.placa(k.z, 24, { x = -14, ancho = 10 })
	k.z += 24
	k.placa(k.z - 24, 24, { x = 14, ancho = 10 })
	k.puertaPropia(14, 44) k.piso(24, { ancho = 40 })
	k.base() -- 6 Doble puerta
	puertaReflejo(10, 42) puertaReflejo(54, 86) k.piso(96)
	k.base() -- 7 Marea
	k.piso(6) ola(9) k.piso(6)
	k.base() -- 8 La cuerda floja
	k.reliquia(0, 10, 6)
	k.piso(10)
	for i = 1, 4 do
		local x = if i % 2 == 1 then -6 else 6
		k.placa(k.z, 16, { x = x, ancho = 3.5, color = NEGRO })
		k.placa(k.z + 14, 4, { x = 0, ancho = 16 })
		k.z += 18
	end
	k.piso(10)
	k.base() -- 9 Péndulos
	for i = 1, 4 do k.brazo(k.z + i * 15, Vector3.new(15, 2.5, 1.5), if i % 2 == 0 then 1.5 else -1.5, i) end
	k.piso(74)
	k.base() -- 10 Tres llaves
	k.llave(-24, 3, 12) k.llave(24, 3, 12) k.llave(0, 3, 36)
	k.brazo(k.z + 28, Vector3.new(30, 2.5, 1.5), 1.2, 0)
	k.puertaPropia(48, 64) k.piso(56, { ancho = 60 })
	k.reliquia(0, 10, -4)
	k.base() -- 11 Escalera al cielo
	k.piso(8)
	for i = 1, 8 do
		k.hueco(3) k.y += 5.5
		local p = k.piso(9, { ancho = 10, color = if i % 2 == 0 then NEGRO else nil })
		if i % 3 == 0 then k.visible(p, function(t) local b = t % 4 return b < 2.9, b > 2.2 end) end
	end
	k.hueco(3) k.piso(8)
	k.base() -- 12 El examen
	puertaReflejo(10, 42) k.piso(50) alternas(3, 9, 5) k.piso(8) ola(5)
	k.brazo(k.z + 10, Vector3.new(15, 2.5, 1.5), 1.6, 0) k.piso(20)
	k.reliquia(0, 10, -4)
	k.base() -- 13 Tu reflejo
	k.piso(12)
	local z0 = k.z
	k.placa(z0, 44, { ancho = 44 })
	k.brazo(z0 + 22, Vector3.new(60, 2.5, 1.5), -0.9, 0)
	k.aguanta(z0, z0 + 44)
	k.z += 44
	k.puertaPropia(13, 44)
	k.piso(18)
	k.meta()

	local azar = Random.new(8)
	for dz = z, k.z, 34 do
		for _, l in { -1, 1 } do
			local t = azar:NextNumber(8, 22)
			local suelo = 0
			for _, b in mapa.bases do if b.z0 <= dz then suelo = b.y end end
			k.caja("Cubo", Vector3.new(t, t, t), l * azar:NextNumber(46, 72), suelo - k.y + azar:NextNumber(-30, 40), dz, if azar:NextNumber(0, 1) < 0.5 then NEGRO else C(245, 245, 250), Enum.Material.Glass)
		end
	end
	return k.z
end
