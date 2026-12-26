-- La ciudad existe dos veces: la normal y una copia girada 180 grados.
-- Invertir la gravedad es pasar de una a la otra en el punto equivalente.
local Espejo = {}
Espejo.X = 400 -- la copia está centrada en X = 400

function Espejo.volteado(pos)
	return pos.X > Espejo.X / 2
end

-- "sumaY" = altura del piso + altura del techo. Sirve de ida y de vuelta.
function Espejo.punto(pos, sumaY)
	return Vector3.new(Espejo.X - pos.X, sumaY - pos.Y, pos.Z)
end

function Espejo.velocidad(v)
	return Vector3.new(-v.X, -v.Y, v.Z)
end

return Espejo
