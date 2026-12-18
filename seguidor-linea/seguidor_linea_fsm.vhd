library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity seguidor_linea_fsm is
    Port ( 
        clk    : in  STD_LOGIC;
        EN     : in  STD_LOGIC;
        S_izq  : in  STD_LOGIC;
        S_der  : in  STD_LOGIC;
        M_izq  : out STD_LOGIC;
        M_der  : out STD_LOGIC
    );
end seguidor_linea_fsm;

architecture Behavioral of seguidor_linea_fsm is

    type tipo_estado is (ALTO, DELANTE, IZQUIERDA, DERECHA);
    
    signal estado_actual : tipo_estado := ALTO;
    signal siguiente_estado    : tipo_estado;

    signal sensores : STD_LOGIC_VECTOR(1 downto 0);

begin

    
    sensores <= S_izq & S_der;

    process(clk)
    begin
        if rising_edge(clk) then
            estado_actual <= siguiente_estado;
        end if;
    end process;

    
    process(estado_actual, EN, sensores)
    begin
        if EN = '0' then
            siguiente_estado <= ALTO;
        else
            case sensores is
                when "11" =>
                    siguiente_estado <= DELANTE;
                when "10" =>
                    siguiente_estado <= DERECHA;
                when "01" =>
                    siguiente_estado <= IZQUIERDA;
                when others =>
                    siguiente_estado <= ALTO;
            end case;
        end if;
    end process;

    
    process(estado_actual, EN)
    begin
        if EN = '0' then
            M_izq <= '0';
            M_der <= '0';
        else
            case estado_actual is
                when ALTO =>
                    M_izq <= '0';
                    M_der <= '0';
                when DELANTE =>
                    M_izq <= '1';
                    M_der <= '1';
                when IZQUIERDA =>
                    M_izq <= '0';
                    M_der <= '1';
                when DERECHA =>
                    M_izq <= '1';
                    M_der <= '0';
            end case;
        end if;
    end process;

end Behavioral;