library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
entity ZonaRiego is
    Port (
        SensorH1 : in STD_LOGIC;
        SensorH2 : in STD_LOGIC;
        SensorLuz : in STD_LOGIC;
        TE_vacio : in STD_LOGIC;
        Valvula : out STD_LOGIC
    );
end ZonaRiego;
architecture Behavioral of ZonaRiego is
begin
    process(SensorH1, SensorH2, SensorLuz, TE_vacio)
    begin
        if (TE_vacio = '1') then
            Valvula <= '0'; -- No hay agua en tanque
        elsif (SensorH1 = '1' and SensorH2 = '1') then
            Valvula <= '1'; -- Sequedad extrema (cualquier horario)
        elsif ((SensorH1 = '1' or SensorH2 = '1') and SensorLuz = '1') then
            Valvula <= '1'; -- Sequedad normal (solo noche)
        else
            Valvula <= '0'; -- No riega
        end if;
    end process;
end Behavioral;
