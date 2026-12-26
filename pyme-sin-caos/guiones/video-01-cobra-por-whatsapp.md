# Video 1 · Cobra por WhatsApp con Google Sheets (gratis)

Lee solo el texto normal. Lo que está **[entre corchetes]** es lo que se ve.
Los clips de `videos/` no tienen voz: ponlos encima de tu grabación y congela el último cuadro si hablas más tiempo.

**Antes de grabar:** cronometra dos veces con tu hoja y 10 contactos de prueba. Anota: a mano ______ · con hoja ______

### 0:00 Gancho
**[Clip 1-gancho]**
Mira esto. Un clic, y el recordatorio de cobro ya está escrito: nombre, monto y fecha. No escribí nada. No pagué ninguna aplicación. Es una hoja de cálculo gratis, y en los próximos minutos vas a tener la tuya.

**[Tu cronómetro]**
Pero primero, el cronómetro. Voy a cobrarles a diez clientes a mano, y luego con la hoja.

### 0:30 El problema
**[Tú a cámara, o tu celular en la mano]**
Si vendes a crédito, conoces esta escena. Es viernes, necesitas pagar, y te acuerdas de que alguien te debe. Buscas el chat. Subes. ¿Cuánto era? ¿Ya había pagado? Le escribes... y te da pena, así que lo dejas para el lunes.

El lunes se te olvida.

Y muchas veces no es que el cliente no quiera pagar. Es que nadie se lo recordó a tiempo. Tú ya hiciste el trabajo. Ese dinero ya es tuyo. Solo que tu sistema de cobranza es tu memoria.

### 1:20 Paso 1: la tabla
**[Clip 2-tabla]**
Abre una hoja nueva y escribe estos encabezados: Cliente, Teléfono, Monto, Vence, Estado, Días, Mensaje y Enviar. El teléfono va a diez dígitos, sin el cincuenta y dos. En Estado crea un menú desplegable con dos opciones: Pendiente y Pagado.

### 2:20 Paso 2: los días
**[Clip 3-dias]** · Celda F2:
```
=IF(OR(D2="",E2="Pagado"),"",D2-TODAY())
```
Aquí calculamos cuántos días faltan. Si sale negativo, ya se venció. ¿Te salió una fecha rara? Cambia el formato de la columna a Número.

### 3:10 Paso 3: el mensaje
**[Clip 4-mensaje]** · Celda G2:
```
=IF(F2="","",IFS(
F2>0,"Hola "&A2&", te recuerdo tu pago de "&TEXT(C2,"$#,##0.00")&", que vence el "&TEXT(D2,"dd/mm/yyyy")&". ¡Gracias!",
F2=0,"Hola "&A2&", hoy vence tu pago de "&TEXT(C2,"$#,##0.00")&". ¿Me confirmas cuando lo realices?",
F2<0,"Hola "&A2&", tu pago de "&TEXT(C2,"$#,##0.00")&" venció el "&TEXT(D2,"dd/mm/yyyy")&". ¿Qué día podrías cubrirlo?"))
```
No le hablas igual a quien vence mañana que a quien ya se atrasó. La hoja elige el tono por ti. Fíjate en el último. No reclama: pregunta qué día. Es más fácil contestar una fecha que un regaño.

### 4:40 Paso 4: el botón
**[Clip 5-boton]** · Celda H2:
```
=IF(G2="","",HYPERLINK("https://wa.me/52"&REGEXREPLACE(TO_TEXT(B2),"\D","")&"?text="&ENCODEURL(G2),"Enviar"))
```
Ahora convertimos ese mensaje en un enlace de WhatsApp. El cincuenta y dos es México; cámbialo si estás en otro país. Si te marca error, quizá tu hoja usa punto y coma en lugar de comas. Arrastra las fórmulas hacia abajo, y listo.

### 5:40 La prueba
**[Los dos cronómetros, tiempos reales]**
Regresamos al cronómetro. A mano tardé ______. Con la hoja, ______. Esos minutos se van al marcador del canal.

Y te soy honesto: esto no envía solo. Tú das el último clic. Para empezar me parece una ventaja, porque revisas antes de mandar. Úsalo con tus clientes, no para mensajes masivos.

### 6:20 Tres aprendizajes
**[Clip 6-aprendizajes]**
Llévate tres cosas. Uno: cobra antes del vencimiento, no después. Un recordatorio amable evita una conversación incómoda. Dos: el tono se decide una vez, con calma, y no cada viernes con estrés. Tres: no necesitas un sistema caro. Necesitas que tus datos vivan en un solo lugar.

### 7:10 Llamada a la acción
La plantilla ya armada está gratis en el primer enlace de la descripción, con doce mensajes para elegir. Y escríbeme en los comentarios qué tarea te roba más tiempo: de ahí sale el próximo rescate.

### 7:35 Pantalla final
**[Clip 7-pantalla-final. Pon el elemento "video" sobre el recuadro punteado]**
Ya sabes quién te debe. ¿Pero sabes qué producto se te va a acabar esta semana? En el próximo video armamos un inventario que te avisa antes de quedarte sin mercancía. Suscríbete y te veo ahí.
