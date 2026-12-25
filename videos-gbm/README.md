# Cómo invertir en GBM: curso animado

Videos en español (1080p, con voz y subtítulos), presentados por Axel el ajolote.

- `serie-1-como-funciona/`: qué es GBM, abrir cuenta, primera compra y riesgos (4 videos).
- `serie-2-como-decidir/`: analizar una empresa, P/U, gráficas, noticias y decidir (5 videos). Las empresas y cifras son inventadas.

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

## Volver a generarlos

Los guiones están en `fuente/guion.py` y `fuente/guion2.py`. Se necesita ffmpeg, Node con Playwright y `pip install piper-tts numpy`.
Voz: [es_MX-claude-high](https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/vits-piper-es_MX-claude-high.tar.bz2) (Piper).

    cd fuente
    python3 audio.py RUTA/es_MX-claude-high.onnx /tmp/salida
    node render.js /tmp/salida video 0    # 0 a 3

Para la serie 2, agrega `guion2` al final del comando de audio, usa otra carpeta de salida y genera los videos 0 a 4.

Tipografía: Bricolage Grotesque (licencia OFL).
