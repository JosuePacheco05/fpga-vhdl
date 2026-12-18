-----------------------------------------------------------------
-- PROYECTO: Computadora de Automóvil en FPGA
-- SUBSISTEMA 2: Monitoreo de Cinturones de Seguridad
-- Tarjeta: Boolean Board (Spartan-7 XC7S50)
--
-- SALIDA buzzer_f2 ahora es señal de ALERTA (no tono PWM)
-- El tono lo genera buzzer_concatenador.vhd
-----------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity sub2_cinturones is
    Port (
        clk                : in  STD_LOGIC;
        encendido          : in  STD_LOGIC;
        movimiento         : in  STD_LOGIC;
        ocupante_conductor : in  STD_LOGIC;
        cinturon_conductor : in  STD_LOGIC;
        ocupante_acomp     : in  STD_LOGIC;
        cinturon_acomp     : in  STD_LOGIC;
        testigo_cinturones : out STD_LOGIC;
        buzzer_f2          : out STD_LOGIC  -- Alerta: ocupante sin cinturón en movimiento
    );
end sub2_cinturones;

architecture Behavioral of sub2_cinturones is
    signal conductor_sin_cinturon : STD_LOGIC;
    signal acomp_sin_cinturon     : STD_LOGIC;
    signal alerta_cinturon        : STD_LOGIC;
begin

    conductor_sin_cinturon <= ocupante_conductor AND (NOT cinturon_conductor);
    acomp_sin_cinturon     <= ocupante_acomp     AND (NOT cinturon_acomp);
    alerta_cinturon        <= conductor_sin_cinturon OR acomp_sin_cinturon;

    testigo_cinturones <= alerta_cinturon AND encendido;

    -- Alerta activa si cinturón suelto Y en movimiento
    buzzer_f2 <= alerta_cinturon AND movimiento;

end Behavioral;