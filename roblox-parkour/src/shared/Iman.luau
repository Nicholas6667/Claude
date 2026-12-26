-- Mundo 7: a qué imán te jala el poder.
local Iman = { Alcance = 45, Velocidad = 75, Llegada = 6, Lanza = 45, Sube = 30, TiempoLanza = 0.3 }

function Iman.elegir(imanes, pos, mira, ultimo)
	local mejor, cerca
	for _, p in imanes do
		local d = p.Position - pos
		local lejos = d.Magnitude
		-- Encendido, a tu alcance y no detrás de ti
		if p ~= ultimo and p.Transparency < 0.6 and lejos < Iman.Alcance and d.X * mira.X + d.Z * mira.Z > -2 and (not cerca or lejos < cerca) then
			mejor, cerca = p, lejos
		end
	end
	return mejor
end

return Iman
