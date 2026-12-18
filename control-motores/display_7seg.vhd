library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
entity display_7seg is
    Port ( clk : in STD_LOGIC;
        -- Entradas independientes por cada dígito (0 al 9, 10=Espacio, 11=Menos)
        d7, d6, d5, d4, d3, d2, d1, d0 : in integer range 0 to 15;
        en_disp : in STD_LOGIC;
        anodos : out STD_LOGIC_VECTOR (7 downto 0);
        catodos : out STD_LOGIC_VECTOR (6 downto 0)
    );
end display_7seg;
architecture Behavioral of display_7seg is
    signal cuenta_mux : unsigned(16 downto 0) := (others => '0');
    signal digit_sel : integer range 0 to 7 := 0;
    signal num_actual : integer range 0 to 15 := 10;
begin
    process(clk)
    begin
        if rising_edge(clk) then
            cuenta_mux <= cuenta_mux + 1;
        end if;
    end process;

    digit_sel <= to_integer(cuenta_mux(16 downto 14));
    -- MULTIPLEXOR: Selecciona qué dígito (entero) mostrar
    process(digit_sel, d7, d6, d5, d4, d3, d2, d1, d0, en_disp)
    begin
        anodos <= (others => '1'); -- Apaga todos los ánodos ('1')
        num_actual <= 10; -- Por defecto manda a borrar

        if en_disp = '1' then
            anodos(digit_sel) <= '0'; -- Enciende el ánodo correspondiente ('0')
            case digit_sel is
                when 0 => num_actual <= d0;
                when 1 => num_actual <= d1;
                when 2 => num_actual <= d2;
                when 3 => num_actual <= d3;
                when 4 => num_actual <= d4;
                when 5 => num_actual <= d5;
                when 6 => num_actual <= d6;
                when 7 => num_actual <= d7;
            end case;
        end if;
    end process;
    -- DECODIFICADOR ÁNODO COMÚN (Segmentos en '0' encienden)
    process(num_actual)
    begin
        case num_actual is
            when 0 => catodos <= "1000000"; -- 0
            when 1 => catodos <= "1111001"; -- 1
            when 2 => catodos <= "0100100"; -- 2
            when 3 => catodos <= "0110000"; -- 3
            when 4 => catodos <= "0011001"; -- 4
            when 5 => catodos <= "0010010"; -- 5
            when 6 => catodos <= "0000010"; -- 6
            when 7 => catodos <= "1111000"; -- 7
            when 8 => catodos <= "0000000"; -- 8
            when 9 => catodos <= "0010000"; -- 9
            when 10 => catodos <= "1111111"; -- 10 = ESPACIO EN BLANCO (Apagado)
            when 11 => catodos <= "0111111"; -- 11 = SIGNO DE MENOS '-'
            when others => catodos <= "1111111";
        end case;
    end process;
end Behavioral;
