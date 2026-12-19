-- Subsistema 3: monitoreo de la cajuela
-- buzzer_f3 es solo la señal de alerta; el tono lo saca la máquina de estados de proyecto_top.vhd

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity sub3_cajuela is
    Port (
        clk             : in  STD_LOGIC;
        encendido       : in  STD_LOGIC;
        movimiento      : in  STD_LOGIC;
        cajuela         : in  STD_LOGIC;
        testigo_cajuela : out STD_LOGIC;
        buzzer_f3       : out STD_LOGIC  -- Alerta: cajuela abierta en movimiento
    );
end sub3_cajuela;

architecture Behavioral of sub3_cajuela is
begin

    testigo_cajuela <= cajuela AND encendido;

    -- Alerta activa si cajuela abierta Y en movimiento
    buzzer_f3 <= cajuela AND movimiento;

end Behavioral;