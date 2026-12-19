# Sistemas digitales en FPGA con VHDL

Siete proyectos de Dispositivos Lógicos Programables en VHDL, hechos con Vivado para la Real Digital **Boolean Board** (AMD Spartan-7 XC7S50, reloj de 100 MHz): desde lógica combinacional hasta máquinas de estados, PWM para motores, teclado matricial, LCD y displays multiplexados.

Ingeniería Mecatrónica, IPN UPIIH. Hechos en equipo con Brayan Huitzil García; en control de motores, teclado y LCD y llenado de pastillas también con Marco David Montiel Larios y Cristian Jiménez León.

<p align="center">
  <img src="computadora-automovil/fotos/tarjeta_boolean.jpg" width="48%" alt="Boolean Board con el diseño cargado"/>
  <img src="computadora-automovil/fotos/panel_interruptores.jpg" width="48%" alt="Panel de interruptores que simula los sensores del auto"/>
</p>

## Proyectos

| Carpeta | Qué hace | Entidad top | Código |
|---|---|---|---|
| [`computadora-automovil/`](computadora-automovil) | Vigila puertas, cinturones y cajuela; un zumbador con un tono por falla | `proyecto_top` | `.vhd` + `proyecto.xdc` |
| [`control-motores/`](control-motores) | Motor DC, servo y motor a pasos, elegidos con dos switches | `main` | `.vhd`; restricciones en el PDF |
| [`riego-tanque-cisterna/`](riego-tanque-cisterna) | Llena un tanque elevado desde una cisterna y riega según la humedad | `sistema_riego` | `.vhd`; restricciones en el PDF |
| [`zona-riego/`](zona-riego) | Válvula por humedad y luz, y bomba con memoria | `ZonaRiego` y `Bomba`, por separado (`zona_riego` es la primera versión) | `.vhd`; restricciones en el PDF |
| [`seguidor-linea/`](seguidor-linea) | FSM de 4 estados para un robot seguidor de línea | `seguidor_linea_fsm` | `.vhd` |
| [`llenado-pastillas/`](llenado-pastillas) | Llena botes con las pastillas que se teclean | — | dentro del reporte |
| [`teclado-lcd/`](teclado-lcd) | Compara un código de switches con uno tecleado | — | dentro del reporte |

## Requisitos

- AMD Vivado (la edición gratuita alcanza para la XC7S50)
- Boolean Board, o cualquier tarjeta con una Spartan-7 `xc7s50csga324-1` ajustando las restricciones
- Para algunos proyectos: puente H L298N, servomotor, motor a pasos con su driver, teclado matricial 4 × 4 y LCD 16 × 2

## Cómo sintetizarlo y cargarlo

1. En Vivado: *Create Project* > *RTL Project* y elige la parte **`xc7s50csga324-1`**.
2. *Add Sources*: agrega todos los `.vhd` de la carpeta del proyecto.
3. *Add Constraints*: en la computadora de automóvil usa `proyecto.xdc`. En control de motores, riego y zona de riego las restricciones vienen en `codigos_y_restricciones.pdf`; cópialas a un `.xdc` nuevo.
4. Marca la entidad top de la tabla con *Set as Top*.
5. *Generate Bitstream*, luego *Open Hardware Manager* > *Auto Connect* > *Program Device*.

Para los proyectos sin restricciones (seguidor de línea, zona de riego) se puede usar la simulación: *Run Simulation* > *Run Behavioral Simulation* y forzar las entradas desde el panel de objetos.

## Computadora de automóvil

Tres subsistemas combinacionales y un top que los junta:

- `sub1_puertas`: alerta si alguna de las 4 puertas está abierta con el auto en movimiento.
- `sub2_cinturones`: un asiento solo alerta si está ocupado y sin cinturón, C = O<sub>c</sub>·B̄<sub>c</sub> + O<sub>a</sub>·B̄<sub>a</sub>.
- `sub3_cajuela`: alerta si la cajuela está abierta en movimiento.
- `proyecto_top`: una máquina de estados atiende las tres alertas por turnos y genera el tono de cada una contando ciclos del reloj de 100 MHz:

| Alerta | Frecuencia | Duración |
|---|---|---|
| Puertas | 1 kHz | 0.5 s |
| Cinturones | 500 Hz | 1.0 s |
| Cajuela | ≈ 1.5 kHz | 1.5 s |

Pendiente: el subsistema 4, activar los seguros de las puertas.

## Control de motores

`main` instancia cuatro módulos; dos switches eligen el motor:

| Switches | Motor | Cómo se controla |
|---|---|---|
| `01` | DC con L298N | PWM a 300 Hz; ciclo de trabajo de 0 a 100 % con los switches |
| `10` | Servomotor | Pulsos de 0.5 a 2.5 ms cada 20 ms: −90°, −45°, 0°, 45°, 90° con un botón |
| `11` | A pasos | Medio paso; botones de dirección y 4 velocidades |

`display_7seg` muestra el ángulo, la velocidad o el ciclo de trabajo.

## Riego con tanque y cisterna y zona de riego

- `sistema_riego`: FSM con reposo, bombeo, descanso y espera de cisterna. Lleva temporizadores para que la bomba descanse, antirrebote en los botones de nivel y el estado en un display multiplexado.
- `ZonaRiego`: la válvula abre con sequedad extrema a cualquier hora, o con sequedad normal solo de noche, y nunca con el tanque vacío. `Bomba` llena el tanque cuando está vacío y la cisterna tiene agua, y conserva su estado mientras se llena.

## Seguidor de línea

`seguidor_linea_fsm` lee dos sensores ópticos y pasa entre alto, adelante, izquierda y derecha para volver a centrarse en la línea.

## Llenado de pastillas y teclado con LCD

El código de estos dos está dentro de sus reportes. El llenado captura con el teclado cuántos botes y cuántas pastillas por bote, y una FSM mueve la banda, abre la válvula y cuenta pastillas, con avance en la LCD. El de teclado compara un código BCD de 4 dígitos en los switches con uno tecleado y dice en la LCD si son iguales.

## Notas

Los `.vhd` de control de motores, riego y zona de riego se recuperaron de los listados entregados en PDF, así que su sangría se rehízo.

## Documentación

Cada carpeta trae su reporte en PDF con el planteamiento, los diagramas, el código y las pruebas en la tarjeta o en simulación.
