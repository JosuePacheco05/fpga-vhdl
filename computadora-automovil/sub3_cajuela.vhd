-----------------------------------------------------------------
-- PROYECTO: Computadora de Automóvil en FPGA
-- SUBSISTEMA 3: Monitoreo de Cajuela
-- Tarjeta: Boolean Board (Spartan-7 XC7S50)
--
-- SALIDA buzzer_f3 ahora es señal de ALERTA (no tono PWM)
-- El tono lo genera buzzer_concatenador.vhd
-----------------------------------------------------------------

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