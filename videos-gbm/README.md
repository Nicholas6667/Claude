# Cómo invertir en GBM: curso animado

Cuatro videos en español (1080p, con voz y subtítulos), presentados por Axel el ajolote.

Contenido educativo independiente, sin relación con GBM. No es asesoría financiera. Voz generada por computadora.

## Fuentes (consultadas en diciembre de 2026 a través de un buscador)

- Comisión 0.25% + IVA: [Guía de Servicios de GBM, sept. 2026](https://global.gbm.com/wp-content/uploads/2026/10/29143736/Guia-de-Servicios-GBM-V0926.pdf)
- Menores de edad: [ayuda de GBM](https://gbm.com/faqs/puedo-tener-una-cuenta-en-gbm-si-soy-menor-de-edad/)
- Documentos: [Cómo comenzar con GBM+](https://media.gbm.com/inversion/como-comenzar-con-gbm-plus)
- [Smart Cash](https://gbm.com/smart-cash/)
- ISR por venta de acciones: [ayuda de GBM](https://gbm.com/faqs/como-funcionan-los-impuestos-por-las-acciones-de-empresas-extranjeras-en-el-sic)

## Volver a generarlos

El guion está en `fuente/guion.py`. Se necesita ffmpeg, Node con Playwright y `pip install piper-tts numpy`.
Voz: [es_MX-claude-high](https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/vits-piper-es_MX-claude-high.tar.bz2) (Piper).

    cd fuente
    python3 audio.py RUTA/es_MX-claude-high.onnx /tmp/salida
    node render.js /tmp/salida video 0    # 0 a 3

Tipografía: Bricolage Grotesque (licencia OFL).
