# Cómo invertir en GBM: curso animado

Videos en español (1080p, con voz y subtítulos), presentados por Axel el ajolote.

- `serie-1-como-funciona/`: qué es GBM, abrir cuenta, primera compra y riesgos (4 videos).
- `serie-2-como-decidir/`: analizar una empresa, P/U, gráficas, noticias y decidir (5 videos). Las empresas y cifras son inventadas.
- `serie-3-explicado-facil/`: lo mismo con palabras sencillas, casos reales y pausas para responder (5 videos).
- `juego/`: «¿Sube o baja?», para practicar con empresas ficticias. Sirve la carpeta con `python3 -m http.server` y abre la página.
- `asesor/`: «Axel, tu asesor», un chat que busca noticias y da su opinión según tu perfil. Solo contesta publicado como artefacto de claude.ai, con los permisos `sample` (con `webSearch`), `db`, `user`, `tts`, `dictation` y `ui`.

Contenido educativo independiente, sin relación con GBM. No es asesoría financiera. Voz generada por computadora.

## Fuentes (consultadas en diciembre de 2026 a través de un buscador)

- Comisión 0.25% + IVA: [Guía de Servicios de GBM, sept. 2026](https://global.gbm.com/wp-content/uploads/2026/10/29143736/Guia-de-Servicios-GBM-V0926.pdf)
- Menores de edad: [ayuda de GBM](https://gbm.com/faqs/puedo-tener-una-cuenta-en-gbm-si-soy-menor-de-edad/)
- Documentos: [Cómo comenzar con GBM+](https://media.gbm.com/inversion/como-comenzar-con-gbm-plus)
- [Smart Cash](https://gbm.com/smart-cash/)
- ISR por venta de acciones: [ayuda de GBM](https://gbm.com/faqs/como-funcionan-los-impuestos-por-las-acciones-de-empresas-extranjeras-en-el-sic)

### Serie 2

- [Múltiplos: básicos del análisis fundamental](https://academy.gbm.com/ebook/multiplos-basicos-del-analisis-fundamental/) y [análisis técnico y fundamental](https://gbm.com/media/the-academy/tipos-de-analisis-financiero-tecnico-y-fundamental/), GBM Academy
- [Cómo leer un reporte 10-K/10-Q](https://www.investor.gov/introduction-investing/general-resources/news-alerts/alerts-bulletins/investor-bulletins/how-read), SEC
- [Por qué las acciones ignoran buenas o malas noticias](https://www.schwab.com/learn/story/why-stocks-sometimes-ignore-good-or-bad-news), Schwab
- [Day trading for a living?](https://repositorio.fgv.br/items/e87d04fc-4b4c-4a56-ab5a-1c84c1afde1b) (97% perdió dinero), Chague, De-Losso y Giovannetti
- [SPIVA Latinoamérica, mitad de 2026](https://www.spglobal.com/spdji/en/documents/spiva/spiva-latin-america-mid-year-2026.pdf), S&P

### Serie 3: casos reales

- Alsea, 18 de marzo de 2020, cerca de –23%: [Merca2.0](https://www.merca20.com/?p=545244), Forbes México
- Volaris, 19 de diciembre de 2025, cerca de +14%: [Infobae](https://www.infobae.com/mexico/2025/12/20/incrementan-acciones-de-volaris-tras-acuerdo-con-viva-aerobus/); precio de marzo de 2026: [Expansión](https://expansion.mx/empresas/2026/03/27/volaris-y-viva-crean-gigante-aereo)
- Nvidia, 28 de agosto de 2024, más de –6% tras el cierre: [Fortune](https://fortune.com/2024/08/28/nvidia-earnings-q2-record-ai-optimism-growth-blackwell-change/)
- Netflix, 20 de abril de 2022, –35%: [CNBC](https://www.cnbc.com/amp/2022/04/20/netflix-plunges-trading-subscriber-loss.html)

## Simulador

`simulador/` es «Bolsa de práctica»: compra y venta con dinero ficticio y precios reales de Yahoo Finance, en pesos. `precios.py base` trae dos años de cierres y `precios.py ahora` trae el último precio. Una tarea programada escribe `ahora.json` en el documento `mercado/ahora` de la base del artefacto. Si vuelves a correr `base`, publica también `precios.json`.

## Volver a generarlos

Los guiones están en `fuente/guion.py` y `fuente/guion2.py`. Se necesita ffmpeg, Node con Playwright y `pip install piper-tts numpy`.
Voz: [es_MX-claude-high](https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/vits-piper-es_MX-claude-high.tar.bz2) (Piper).

    cd fuente
    python3 audio.py RUTA/es_MX-claude-high.onnx /tmp/salida
    node render.js /tmp/salida video 0    # 0 a 3

Para la serie 2, agrega `guion2` al final del comando de audio, usa otra carpeta de salida y genera los videos 0 a 4.

Tipografía: Bricolage Grotesque (licencia OFL).

La serie 3 usa `guion3`. La voz del juego se genera con `python3 voz_juego.py RUTA/es_MX-claude-high.onnx`.
