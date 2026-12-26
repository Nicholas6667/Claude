-- Reglas comunes de los mundos 3 al 8 y lo especial de cada uno.
local Motor = {}

local AVISO, ROJO = Color3.fromRGB(255, 220, 60), Color3.fromRGB(255, 40, 50)
local RETRASO = 3 -- segundos de ventaja sobre tu reflejo

function Motor.nuevo(ctx)
	local Config, mapa, datos = ctx.Config, ctx.mapa, ctx.datos
	local M = {}
	local carpetaSombras = Instance.new("Folder")
	carpetaSombras.Name = "Reflejos"
	carpetaSombras.Parent = workspace

	---------------------------------------------------- Tamaño (mundo 3)
	function M.ponerTamano(jugador, d, e)
		local personaje = jugador.Character
		local h = personaje and personaje:FindFirstChildOfClass("Humanoid")
		if not h or d.escala == e then return end
		d.cadera = d.cadera or h.HipHeight
		local ok, err = pcall(function() personaje:ScaleTo(e) end)
		if not ok then warn("No se pudo cambiar el tamaño:", err) return end
		h.HipHeight = d.cadera * e
		h.WalkSpeed = if e > 1 then 22 else 16
		h.JumpHeight = if e > 1 then 13 elseif e < 1 then 5.5 else 7.2
		d.escala = e
	end

	local function cambiarTamano(jugador, d)
		local raiz, pies = ctx.cuerpo(jugador)
		if not raiz then return end
		if d.escala > 1 then
			M.ponerTamano(jugador, d, 0.4)
			ctx.avisar(jugador)
			return
		end
		for _, t in mapa.mundos[3].techos do
			local c, s = t.Position, t.Size / 2
			if math.abs(pies.X - c.X) < s.X + 1.7 and math.abs(pies.Z - c.Z) < s.Z + 1.7 and pies.Y + 8.2 > c.Y - s.Y and pies.Y < c.Y + s.Y then
				ctx.avisar(jugador, "Aquí no cabes gigante")
				return
			end
		end
		-- Sube la raíz para que las piernas no queden dentro del piso
		raiz.CFrame = raiz.CFrame + Vector3.new(0, 3.7, 0)
		M.ponerTamano(jugador, d, 1.6)
		ctx.avisar(jugador)
	end

	---------------------------------------------------- Reflejo (mundo 8)
	function M.quitarReflejo(d)
		d.historia = nil
		if d.reflejo then
			d.reflejo:Destroy()
			d.reflejo = nil
		end
	end

	local function moverReflejo(jugador, d, raiz, pies, t)
		local b = mapa.bases[d.etapa]
		if pies.Z < b.z1 + 1 then
			M.quitarReflejo(d)
			return
		end
		d.historia = d.historia or {}
		table.insert(d.historia, { t = t, pos = raiz.Position })
		while d.historia[2] and d.historia[2].t <= t - RETRASO do table.remove(d.historia, 1) end
		local viejo = d.historia[1]
		if viejo.t > t - RETRASO then return end
		if not d.reflejo then
			local p = Instance.new("Part")
			p.Name = "Reflejo"
			p.Anchored = true
			p.CanCollide = false
			p.Size = Vector3.new(3, 5, 2)
			p.Color = Color3.fromRGB(10, 10, 14)
			p.Material = Enum.Material.Neon
			p.Transparency = 0.25
			p.Parent = carpetaSombras
			d.reflejo = p
		end
		d.reflejo.CFrame = CFrame.new(viejo.pos)
		local dif = raiz.Position - viejo.pos
		return math.abs(dif.X) < 2 and math.abs(dif.Z) < 1.8 and math.abs(dif.Y) < 4.5
	end

	---------------------------------------------------- Acciones del jugador
	function M.accion(jugador, d, mundo, accion)
		if mundo == 3 and accion == "tamano" then
			cambiarTamano(jugador, d)
		elseif mundo == 8 and accion == "cambio" then
			local personaje = jugador.Character
			if d.reflejo and personaje then
				local destino = d.reflejo.Position
				M.quitarReflejo(d)
				personaje:PivotTo(CFrame.new(destino) * CFrame.Angles(0, math.pi, 0))
			else
				ctx.avisar(jugador, "Tu reflejo todavía no aparece")
			end
		elseif mundo == 6 and accion == "alumbrar" then
			local c = mapa.mundos[6].caza
			local raiz, pies = ctx.cuerpo(jugador)
			if raiz and c.activo and d.etapa == c.etapa and pies.Z - c.pos < 45 and ctx.reloj() > (c.descanso or 0) then
				c.freno, c.descanso = 1.5, ctx.reloj() + 5
				ctx.avisar(jugador, "¡La Sombra se detuvo!")
			end
		end
	end

	---------------------------------------------------- Mover el mundo
	local function moverCaza(m, dt)
		local c = m.caza
		local dentro = false
		for jugador, d in datos do
			if d.etapa == c.etapa and not d.espera then
				local raiz, pies = ctx.cuerpo(jugador)
				if raiz and pies.Z > c.z0 + 2 and pies.Z < c.z1 + 1 then dentro = true end
			end
		end
		if dentro and not c.activo then
			c.activo, c.tiempo, c.freno, c.descanso = true, 0, 0, 0
			c.pos = if c.eje == "Y" then c.y + c.pos0 else c.z0 - 8
		elseif not dentro then
			c.activo = false
		end
		c.tiempo += dt
		if c.activo and c.tiempo > Config.EsperaGuardian then
			if c.freno > 0 then c.freno -= dt else c.pos += c.velocidad * dt end
		end
		local cerrada = c.activo and c.tiempo > 3
		c.reja.CanCollide = cerrada
		c.reja.Transparency = if cerrada then 0.5 else 1
		for _, p in c.partes do
			p[1].Transparency = if c.activo then 0 else 1
			p[1].CFrame = if c.eje == "Y" then CFrame.new(p[2], c.pos + p[3], c.z0 + p[4]) else CFrame.new(p[2], c.y + p[3], c.pos + p[4])
		end
	end

	function M.mover(t, dt, ocupados)
		for n, m in mapa.mundos do
			-- Los mundos vacíos descansan
			if not ocupados[n] then continue end
			for _, p in m.peligros do
				if p.mover then
					local activo, aviso = p.mover(t, p.parte)
					local modo = if activo then 2 elseif aviso then 1 else 0
					p.activo = activo
					if modo ~= p.modo then
						p.modo = modo
						if p.parte.Name == "Rojo" or p.parte.Name == "Cortina" then
							p.parte.Transparency = if activo then 0.1 elseif aviso then 0.5 else 1
							p.parte.Color = if activo then ROJO else AVISO
						end
					end
				end
			end
			for _, v in m.visibles do
				local si, aviso = v.prueba(t)
				local modo = if not si then 0 elseif aviso then 1 else 2
				if modo ~= v.modo then
					v.modo = modo
					if v.parte.Name ~= "Iman" then v.parte.CanCollide = si end
					v.parte.Transparency = if not si then 0.9 elseif aviso then 0.5 else 0
				end
			end
			for _, lista in { m.fragiles, m.rompibles } do
				for _, f in lista do
					if f.roto and t > f.vuelve then
						f.roto = false
						f.parte.CanCollide = true
						f.parte.Transparency = 0
					end
				end
			end
			for _, p in m.puertas do
				local abierta = t < p.boton.hasta
				p.parte.CanCollide = not abierta
				p.parte.Transparency = if abierta then 0.9 else 0.2
			end
			if m.caza then moverCaza(m, dt) end
		end
	end

	local function romper(f, t, segundos)
		f.roto, f.vuelve = true, t + segundos
		f.parte.CanCollide = false
		f.parte.Transparency = 0.9
	end

	---------------------------------------------------- Revisar a un jugador. Devuelve true si murió
	function M.revisar(jugador, d, mundo, raiz, pies, t, dt)
		local m = mapa.mundos[mundo]
		local e = d.escala
		local centro = pies + Vector3.new(0, 2.5 * e, 0)
		-- Al vencer la arena, el jefe ya no te daña
		local vencida = m.aguante[d.etapa] ~= nil and d.olas >= Config.Aguante
		for _, p in m.peligros do
			local parte = p.parte
			if p.activo and not vencida and math.abs(parte.Position.Z - centro.Z) < 50 then
				local l, s = parte.CFrame:PointToObjectSpace(centro), parte.Size / 2
				if math.abs(l.X) < s.X + 0.7 * e and math.abs(l.Y) < s.Y + 2.4 * e and math.abs(l.Z) < s.Z + 0.7 * e then
					ctx.morir(jugador, d, pies, false)
					return true
				end
			end
		end
		local c = m.caza
		if c and c.activo and d.etapa == c.etapa and pies.Z > c.z0 then
			if (if c.eje == "Y" then pies.Y < c.pos + 0.5 else pies.Z < c.pos + 2) then
				ctx.morir(jugador, d, pies, false)
				return true
			end
		end
		if e > 1 then
			for _, f in m.fragiles do
				if not f.roto and ctx.encima(f.parte, pies, 0.5) and math.abs(pies.Y - f.parte.Position.Y - 0.5) < 1 then romper(f, t, 3) end
			end
			for _, f in m.rompibles do
				if not f.roto and math.abs(pies.Z - f.parte.Position.Z) < 5 and math.abs(pies.Y + 9 - f.parte.Position.Y) < 6 then romper(f, t, 8) end
			end
		end
		for _, b in m.botones do
			local pisado = ctx.encima(b.parte, pies, 0) and math.abs(pies.Y - b.parte.Position.Y) < 1.5
			local r = d.reflejo
			if r and ctx.encima(b.parte, r.Position, 0) and math.abs(r.Position.Y - 3 - b.parte.Position.Y) < 2 then pisado = true end
			if pisado then b.hasta = t + 1.5 end
		end
		if m.sombra and moverReflejo(jugador, d, raiz, pies, t) and not vencida then
			ctx.morir(jugador, d, pies, false)
			return true
		end
		for i, pos in m.llaves[d.etapa] or {} do
			if not d.llaves[i] and (raiz.Position - pos).Magnitude < 5 then
				d.llaves[i] = true
				local n, total = ctx.contarLlaves(d)
				ctx.avisar(jugador, if n == total then "¡Puerta abierta!" else "Llave " .. n .. " de " .. total)
			end
		end
		local a = m.aguante[d.etapa]
		if a and d.olas < Config.Aguante and pies.Z > a.z0 and pies.Z < a.z1 then
			d.aguanta = (d.aguanta or 0) + dt
			if math.floor(d.aguanta) > d.olas then
				d.olas = math.floor(d.aguanta)
				ctx.avisar(jugador, if d.olas >= Config.Aguante then "¡Lo lograste! ¡Sal!" else nil)
			end
		end
		return false
	end
	return M
end

return Motor
