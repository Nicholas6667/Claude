# Video 2 · Control de inventario en Google Sheets desde cero

Graba tu pantalla con `plantillas/2-inventario.xlsx` abierta en Google Sheets como referencia, y construye la tuya desde cero.
**Antes de grabar:** cronometra contar 5 productos a mano y revisarlos en la hoja. A mano ______ · con hoja ______

### 0:00 Gancho
**[Pantalla: un producto cambia de OK a PEDIR YA al registrar una venta]**
Acabo de registrar una venta, y mira lo que pasó: la hoja me dijo que pida café, y cuánto. Todavía tengo seis bolsas. Me avisó antes de quedarme sin nada. Vamos a construirla desde cero.

### 0:30 El problema
**[A cámara]**
Hay dos formas de perder dinero con tu mercancía. Una es la que todos conocen: llega el cliente, pide, y no hay. La otra no se nota: compras de más, por miedo, y tu dinero se queda parado en una repisa.

Las dos vienen de lo mismo. No sabes qué tienes hasta que vas y cuentas.

### 1:10 Paso 1: dos hojas, no una
Crea una pestaña que se llame Productos y otra que se llame Movimientos. Este es el error más común: borrar la cantidad y escribir la nueva. Si haces eso, pierdes la historia. Nosotros nunca vamos a borrar. Solo registramos lo que entra y lo que sale.

En Movimientos escribe: Fecha, Producto, Tipo y Cantidad. En Tipo pon un menú con dos opciones: Entrada y Salida.

### 2:10 Paso 2: tus productos
En Productos escribe: Producto, Existencia inicial, Mínimo, Costo unitario, Entradas, Salidas, Existencia actual, Estado y Pedir.

El Mínimo es la columna importante. Pregúntate: ¿cuánto vendo mientras llega mi proveedor? Si vendes dos al día y tarda cuatro días, tu mínimo es ocho.

En Movimientos, haz que Producto sea un menú que lea tu lista. Así nadie escribe "cafe" sin acento y rompe la cuenta.

### 3:30 Paso 3: que sume solo
Celda E2, entradas:
```
=IF(A2="","",SUMIFS(Movimientos!D:D,Movimientos!B:B,A2,Movimientos!C:C,"Entrada"))
```
Celda F2, salidas:
```
=IF(A2="","",SUMIFS(Movimientos!D:D,Movimientos!B:B,A2,Movimientos!C:C,"Salida"))
```
Celda G2, existencia actual:
```
=IF(A2="","",B2+E2-F2)
```
En español: lo que tenías, más lo que entró, menos lo que salió.

### 5:00 Paso 4: el aviso
Celda H2:
```
=IF(A2="","",IF(G2<=0,"AGOTADO",IF(G2<=C2,"PEDIR YA","OK")))
```
Celda I2, cuánto pedir:
```
=IF(A2="","",IF(G2<=C2,C2*2-G2,0))
```
La sugerencia te lleva al doble de tu mínimo. Es un punto de partida: si tu producto caduca, usa menos. Ahora ponle color con Formato condicional: rojo para AGOTADO, amarillo para PEDIR YA.

### 6:20 La prueba
**[Los dos cronómetros, tiempos reales]**
Contar a mano: ______. Con la hoja: ______. Y un límite honesto: la hoja sabe lo que tú le dices. Si no registras una venta, no existe. Por eso, una vez al mes, cuenta de verdad y compara.

### 7:00 Tres aprendizajes
Uno: no borres cantidades, registra movimientos. Dos: tu mínimo depende de cuánto tarda tu proveedor. Tres: un aviso a tiempo vale más que un reporte bonito.

### 7:35 Llamada a la acción
La plantilla está gratis en la descripción. Dime en los comentarios qué vendes y te sugiero cómo calcular tu mínimo.

### 7:55 Pantalla final
Ya controlas tus cobros y tu mercancía. ¿Qué pasa si hacemos lo mismo con todo un negocio en un solo día? La próxima semana le quito cinco tareas a un negocio real, con cronómetro. Te veo ahí.
