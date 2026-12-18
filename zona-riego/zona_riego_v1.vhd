library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
entity zona_riego is
    Port (
        SensorH1 : in STD_LOGIC;
        SensorH2 : in STD_LOGIC;
        SensorLuz : in STD_LOGIC;
        TE_vacio : in STD_LOGIC;
        Valvula : out STD_LOGIC
    );
end zona_riego;
architecture Behavioral of zona_riego is
begin
    process(SensorH1, SensorH2, SensorLuz, TE_vacio)
    begin

        if (TE_vacio = '1') then
            Valvula <= '0';

        else

            if (SensorH1 = '1' and SensorH2 = '1') then
                Valvula <= '1';

            elsif (SensorH1 = '1' or SensorH2 = '1') then
                if (SensorLuz = '1') then
                    Valvula <= '1';
                else
                    Valvula <= '0';
                end if;

            else
                Valvula <= '0';
            end if;

        end if;
    end process;
end Behavioral;
