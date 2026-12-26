-- Aquí puedes cambiar el juego fácilmente.
return {
	MaxEcos = 3, -- cuántas estatuas puede tener cada jugador
	TamanoEco = Vector3.new(4.5, 5, 4.5),
	VelocidadGuardian = 13.5, -- el jugador corre a 16
	EsperaGuardian = 2, -- segundos de ventaja
	FrenoPorEco = 2, -- segundos que cada estatua frena al Guardián

	Niveles = {
		{ "Primeros pasos", "Salta de bloque en bloque." },
		{ "Tu primer eco", "Ese salto es imposible... Cae en la lava y mira qué pasa." },
		{ "Peso muerto", "El botón necesita peso. Párate encima y congélate (Q)." },
		{ "Doble eco", "Una estatua no alcanza. Usa dos." },
		{ "Escalón de piedra", "Muy alto para saltar. Congélate junto al muro y súbete." },
		{ "Parpadeo", "Los bloques aparecen y desaparecen. Espera tu momento." },
		{ "Barredoras", "Pasa por el lado contrario de cada barra." },
		{ "Escudo humano", "Tu estatua bloquea el rayo. Muere cerca de donde nace." },
		{ "Dos lugares a la vez", "Dos botones, una puerta." },
		{ "La torre", "Congélate ENCIMA de tu estatua. Luego pon otra al lado para subir." },
		{ "Tres vidas, un puente", "Necesitarás tus tres ecos." },
		{ "El examen", "Tres ecos exactos: botón, lava y rayo." },
		{ "EL GUARDIÁN", "¡Corre! Los ecos que dejes en el camino lo frenan." },
		{ "¡Mundo 1 completado!", "Próximo mundo: la Ciudad al Revés." },
	},
}
