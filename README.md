# Sistemas digitales en FPGA con VHDL

Siete proyectos de la materia Dispositivos Lógicos Programables, descritos en **VHDL** con **Vivado** e implementados en la **Real Digital Boolean Board** (AMD Spartan-7 XC7S50, reloj de 100 MHz). Van de lógica combinacional y máquinas de estados a PWM para motores, teclado matricial, pantalla LCD y displays multiplexados.

Ingeniería Mecatrónica, IPN UPIIH.

| Proyecto | Qué hace | Temas |
|---|---|---|
| [Computadora de automóvil](#computadora-de-automóvil) | Vigila puertas, cinturones y cajuela; un solo zumbador con un tono por falla | Diseño jerárquico, FSM, generación de tonos |
| [Control de motores](#control-de-motores) | Motor DC, servomotor y motor a pasos desde la misma tarjeta | PWM, FSM, antirrebote, 7 segmentos |
| [Llenado de pastillas](#llenado-de-pastillas) | Llena botes con el número de pastillas que se teclea | FSM de proceso, teclado, LCD, sensores |
| [Teclado matricial y LCD](#teclado-matricial-y-lcd) | Compara un código de switches con uno tecleado | Escaneo de teclado, LCD, BCD |
| [Riego con tanque y cisterna](#riego-con-tanque-y-cisterna) | Llena un tanque elevado desde una cisterna y riega según la humedad | FSM, temporizadores, display multiplexado |
| [Zona de riego](#zona-de-riego) | Riego por humedad y luz con control de bomba | Lógica combinacional y con memoria |
| [Seguidor de línea](#seguidor-de-línea) | Controlador de un robot seguidor de línea | FSM de cuatro estados |

---

## Computadora de automóvil

<p align="center">
  <img src="computadora-automovil/fotos/tarjeta_boolean.jpg" width="48%" alt="Boolean Board con el diseño cargado"/>
  <img src="computadora-automovil/fotos/panel_interruptores.jpg" width="48%" alt="Panel de interruptores que simula los sensores del auto"/>
</p>

Una pequeña computadora de a bordo que vigila las cuatro puertas, los cinturones del conductor y del acompañante y la cajuela. Con el auto encendido, cada subsistema prende un testigo cuando detecta una condición insegura; si además el auto se mueve, genera una alerta.

- **Diseño jerárquico:** tres subsistemas combinacionales (`sub1_puertas`, `sub2_cinturones`, `sub3_cajuela`) y un bloque superior `proyecto_top`.
- **Cinturones:** un asiento es peligroso solo si está ocupado y sin cinturón, C = O<sub>c</sub>·B̄<sub>c</sub> + O<sub>a</sub>·B̄<sub>a</sub>; un asiento vacío no genera alerta.
- **Un zumbador para tres alertas:** una máquina de estados las atiende por turnos rotatorios y da a cada una su tono, generado con contadores sobre el reloj de 100 MHz:

| Alerta | Frecuencia | Duración |
|---|---|---|
| Puertas | 1 kHz | 0.5 s |
| Cinturones | 500 Hz | 1.0 s |
| Cajuela | ≈ 1.5 kHz | 1.5 s |

Código, restricciones (`proyecto.xdc`) y [reporte](computadora-automovil/reporte_computadora_automovil.pdf) en [`computadora-automovil/`](computadora-automovil).

## Control de motores

Un solo diseño controla tres motores, elegidos con dos switches:

- **Motor DC** con PWM a 300 Hz y puente H L298N; el ciclo de trabajo sale de los switches (0 a 100 %).
- **Servomotor** con posiciones de −90° a 90° que se recorren con un botón.
- **Motor a pasos** con botones para dirección y velocidad.
- El ángulo, la velocidad y el ciclo de trabajo se muestran en los displays de 7 segmentos.

El módulo `main.vhd` instancia los otros cuatro. Código, [reporte](control-motores/reporte_control_motores.pdf) y [listados con restricciones](control-motores/codigos_y_restricciones.pdf) en [`control-motores/`](control-motores).

## Llenado de pastillas

<p align="center">
  <img src="llenado-pastillas/fotos/foto_2.jpg" width="48%" alt="Boolean Board con sensores y LCD"/>
  <img src="llenado-pastillas/fotos/foto_1.jpg" width="24%" alt="Captura de datos con el teclado matricial"/>
</p>

Con el teclado matricial se captura cuántos botes llenar y cuántas pastillas lleva cada uno. Una máquina de estados coordina el proceso: avanza la banda hasta detectar un bote, abre la electroválvula, cuenta las pastillas con un sensor y pasa al siguiente bote, con pausa y reinicio. La LCD muestra el avance; la banda y la válvula se simulan con LEDs. [Reporte](llenado-pastillas/reporte_llenado_pastillas.pdf).

## Teclado matricial y LCD

<p align="center">
  <img src="teclado-lcd/fotos/foto_1.jpg" width="40%" alt="Sistema completo: teclado, Boolean Board y LCD"/>
  <img src="teclado-lcd/fotos/foto_4.jpg" width="28%" alt="Código en los displays de 7 segmentos"/>
  <img src="teclado-lcd/fotos/foto_5.jpg" width="28%" alt="La LCD indica que los códigos son iguales"/>
</p>

Se ingresa un código BCD de cuatro dígitos con los switches y otro con el teclado matricial (escaneo por filas y columnas). Cada uno aparece en su display de 7 segmentos y la LCD, manejada con una máquina de estados, indica si son iguales o diferentes. El código VHDL viene dentro del [reporte](teclado-lcd/reporte_teclado_lcd.pdf).

## Riego con tanque y cisterna

<p align="center">
  <img src="riego-tanque-cisterna/diagramas/diagrama_bloques.jpg" width="48%" alt="Diagrama de bloques: sensores, FPGA y actuadores"/>
  <img src="riego-tanque-cisterna/diagramas/maquina_estados.jpg" width="48%" alt="Máquina de estados del tanque elevado y la cisterna"/>
</p>

Una máquina de estados (reposo, bombeo, descanso y espera de cisterna) llena el tanque elevado desde la cisterna, con temporizadores para proteger la bomba. El riego se activa según la humedad del suelo y la hora del día. Los botones de nivel llevan antirrebote digital y los tiempos de operación se ven en un display multiplexado. Código en [`sistema_riego.vhd`](riego-tanque-cisterna/sistema_riego.vhd).

## Zona de riego

<p align="center">
  <img src="zona-riego/simulaciones/simulacion_4.jpg" width="70%" alt="Simulación en Vivado del sistema multizona"/>
</p>

La válvula se abre con sequedad extrema a cualquier hora, o con sequedad normal solo de noche, y nunca si el tanque está vacío. La bomba llena el tanque cuando está vacío y la cisterna tiene agua, y **conserva su estado** mientras se llena (lógica con memoria). Se validó con simulaciones en Vivado. Código en [`zona-riego/`](zona-riego).

## Seguidor de línea

<p align="center">
  <img src="seguidor-linea/capturas/simulacion_1.jpg" width="70%" alt="Simulación del seguidor de línea en Vivado"/>
</p>

Máquina de estados de cuatro estados (alto, adelante, izquierda, derecha) que lee dos sensores ópticos y decide qué rueda mover para volver a centrarse en la línea. Código en [`seguidor_linea_fsm.vhd`](seguidor-linea/seguidor_linea_fsm.vhd).

---

## Equipo

Trabajé estos proyectos con Brayan Huitzil García; en control de motores, teclado y LCD y llenado de pastillas también con Marco David Montiel Larios y Cristian Jiménez León.

## Notas

- Los archivos `.vhd` de control de motores, riego y zona de riego se recuperaron de los listados entregados (incluidos como PDF), así que su sangría se rehízo.
- Para abrirlos: crea un proyecto en Vivado para la parte `xc7s50csga324-1`, agrega los `.vhd` y las restricciones de la tarjeta.
