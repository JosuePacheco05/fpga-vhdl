-----------------------------------------------------------------
-- PROYECTO: Computadora de Automóvil en FPGA
-- SUBSISTEMA 1: Monitoreo de las Cuatro Puertas
-- Tarjeta: Boolean Board (Spartan-7 XC7S50)
--
-- SALIDA buzzer_f1 ahora es señal de ALERTA (no tono PWM)
-- El tono lo genera buzzer_concatenador.vhd
-----------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity sub1_puertas is
    Port (
        clk             : in  STD_LOGIC;
        encendido       : in  STD_LOGIC;
        movimiento      : in  STD_LOGIC;
        puertas         : in  STD_LOGIC_VECTOR(3 downto 0);
        led_encendido   : out STD_LOGIC;
        testigo_puertas : out STD_LOGIC;
        buzzer_f1       : out STD_LOGIC  -- Alerta: puerta abierta en movimiento
    );
end sub1_puertas;

architecture Behavioral of sub1_puertas is
    signal alguna_puerta_abierta : STD_LOGIC;
begin

    alguna_puerta_abierta <= puertas(0) OR puertas(1) OR puertas(2) OR puertas(3);

    led_encendido   <= encendido;
    testigo_puertas <= alguna_puerta_abierta AND encendido;

    -- Alerta activa si puerta abierta Y en movimiento
    -- movimiento ya viene como movimiento_real desde el top
    buzzer_f1 <= alguna_puerta_abierta AND movimiento;

end Behavioral;