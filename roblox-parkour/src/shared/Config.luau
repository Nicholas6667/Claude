-- Aquí puedes cambiar el juego fácilmente.
return {
	MaxEcos = 3, -- cuántas estatuas puede tener cada jugador
	TamanoEco = Vector3.new(4.5, 5, 4.5),
	VelocidadGuardian = 13.5, -- el jugador corre a 16
	EsperaGuardian = 2, -- segundos de ventaja
	FrenoPorEco = 2, -- segundos que cada estatua frena al Guardián

	OlasDron = 10, -- descargas que hay que aguantar contra el Dron

	-- Qué puntos de control pertenecen a cada mundo
	Mundos = {
		{ nombre = "Templo de los Ecos", inicio = 1, fin = 14 },
		{ nombre = "Ciudad al Revés", inicio = 15, fin = 28 },
	},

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
		{ "¡Mundo 1 completado!", "Entra al portal para ir a la Ciudad al Revés." },
		-- Mundo 2
		{ "Arriba es abajo", "Presiona Q para invertir la gravedad." },
		{ "Zigzag", "Voltea antes de que se acabe el piso." },
		{ "Zona roja", "Lo rojo quema. Cámbiate de lado." },
		{ "Salto de fe", "Corre, sal de la orilla y voltea en el aire." },
		{ "Rascacielos", "Rodea cada muro por el lado libre." },
		{ "Semáforo", "El rojo cambia de lado. Voltea a tiempo." },
		{ "Elevadores láser", "Espera a que cada láser se aleje." },
		{ "La isla", "Voltea debajo de la isla." },
		{ "Cintas", "Una cinta te ayuda y la otra te regresa." },
		{ "Tres llaves", "Junta las 3 llaves para abrir la puerta." },
		{ "Losas del cielo", "Una voltereta por salto. No te detengas." },
		{ "El examen", "Todo lo que aprendiste, seguido." },
		{ "EL DRON", "Avisa en amarillo antes de quemar. ¡Voltea y aguanta!" },
		{ "¡Mundo 2 completado!", "Próximo mundo: la Casa Gigante." },
	},
}
