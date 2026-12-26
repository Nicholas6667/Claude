-- Mundo 6: decide qué hojas son sólidas para ti según tu linterna.
local Linterna = { Alcance = 42, Memoria = 2.5 }

function Linterna.alumbra(pos, mira, objetivo)
	local d = objetivo - pos
	local lejos = d.Magnitude
	return lejos < Linterna.Alcance and lejos > 0.1 and d:Dot(mira) / lejos > 0.77
end

-- "memoria" guarda cuándo se alumbró cada hoja por última vez
function Linterna.actualizar(memoria, hojas, pos, mira, encendida, t)
	for _, p in hojas do
		if math.abs(p.Position.Z - pos.Z) < 90 then
			local luz = encendida and Linterna.alumbra(pos, mira, p.Position)
			if luz then memoria[p] = t end
			if p.Name == "Solar" then
				local queda = Linterna.Memoria - (t - (memoria[p] or -99))
				p.CanCollide = queda > 0
				p.Transparency = if queda <= 0 then 0.93 elseif queda < 0.8 then 0.55 else 0
			elseif p.Name == "Nocturna" then
				-- Tarda en volver: no basta con dejar de mirarla al llegar
				local oscura = t - (memoria[p] or -99) > 0.8
				p.CanCollide = oscura
				p.Transparency = if oscura then 0.1 else 0.9
			else
				p.CanCollide = false
				p.Transparency = if luz then 0.4 else 0.93
			end
		end
	end
end

return Linterna
