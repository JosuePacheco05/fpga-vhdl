## ============================================================
## PROYECTO: Computadora de Automóvil en FPGA
## Tarjeta: Boolean Board (Spartan-7 XC7S50)
## Sub1, Sub2, Sub3 unicamente
## ============================================================

## Reloj Maestro 100 MHz
set_property -dict {PACKAGE_PIN F14 IOSTANDARD LVCMOS33} [get_ports {clk}]
create_clock -period 10.000 -name sys_clk [get_ports {clk}]

## ENTRADAS GLOBALES
set_property -dict {PACKAGE_PIN V2 IOSTANDARD LVCMOS33} [get_ports {encendido}]
set_property -dict {PACKAGE_PIN U2 IOSTANDARD LVCMOS33} [get_ports {movimiento}]

## SUB1 - Puertas (PmodD)
set_property -dict {PACKAGE_PIN N4 IOSTANDARD LVCMOS33} [get_ports {puertas[0]}]
set_property -dict {PACKAGE_PIN L4 IOSTANDARD LVCMOS33} [get_ports {puertas[1]}]
set_property -dict {PACKAGE_PIN N5 IOSTANDARD LVCMOS33} [get_ports {puertas[2]}]
set_property -dict {PACKAGE_PIN K4 IOSTANDARD LVCMOS33} [get_ports {puertas[3]}]

## SUB2 - Cinturones (PmodC pines 1-4)
set_property -dict {PACKAGE_PIN T4 IOSTANDARD LVCMOS33} [get_ports {ocupante_conductor}]
set_property -dict {PACKAGE_PIN R5 IOSTANDARD LVCMOS33} [get_ports {cinturon_conductor}]
set_property -dict {PACKAGE_PIN T5 IOSTANDARD LVCMOS33} [get_ports {ocupante_acomp}]
set_property -dict {PACKAGE_PIN T6 IOSTANDARD LVCMOS33} [get_ports {cinturon_acomp}]

## SUB3 - Cajuela (PmodC pin 7)
set_property -dict {PACKAGE_PIN P5 IOSTANDARD LVCMOS33} [get_ports {cajuela}]

## SALIDAS SUB1
set_property -dict {PACKAGE_PIN G1 IOSTANDARD LVCMOS33} [get_ports {led_encendido}]
set_property -dict {PACKAGE_PIN T3 IOSTANDARD LVCMOS33} [get_ports {testigo_puertas}]

## SALIDAS SUB2
set_property -dict {PACKAGE_PIN R4 IOSTANDARD LVCMOS33} [get_ports {testigo_cinturones}]

## SALIDAS SUB3
set_property -dict {PACKAGE_PIN P6 IOSTANDARD LVCMOS33} [get_ports {testigo_cajuela}]

## BUZZER COMPARTIDO -> PmodD pin 8
set_property -dict {PACKAGE_PIN M4 IOSTANDARD LVCMOS33} [get_ports {buzzer}]

## Configuración general
set_property CFGBVS VCCO [current_design]
set_property CONFIG_VOLTAGE 3.3 [current_design]
