-- Subsistema 1: monitoreo de las cuatro puertas
-- buzzer_f1 es solo la señal de alerta; el tono lo saca la máquina de estados de proyecto_top.vhd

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