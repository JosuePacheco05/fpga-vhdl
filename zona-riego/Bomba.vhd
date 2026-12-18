library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
entity Bomba is
    Port(
        TE_vacio : in STD_LOGIC;
        TE_lleno : in STD_LOGIC;
        C_vacio : in STD_LOGIC;
        C_medio : in STD_LOGIC;
        B : out STD_LOGIC
    );
end Bomba;
architecture Behavioral of Bomba is
    signal bomba_estado : STD_LOGIC := '0'; -- Estado interno con memoria
begin
    process(TE_vacio, TE_lleno, C_vacio, C_medio, bomba_estado)
    begin
        -- PRIORIDAD 1: Desactivación (tanque lleno O cisterna vacía)
        if (TE_lleno = '1' or C_vacio = '1') then
            bomba_estado <= '0';

            -- PRIORIDAD 2: Activación (tanque vacío Y cisterna en nivel medio)
        elsif (TE_vacio = '1' and C_medio = '1') then
            bomba_estado <= '1';

            -- PRIORIDAD 3: Mantener estado (cuando está llenando: TE_vacio=0, TE_lleno=0)
        else
            bomba_estado <= bomba_estado; -- MEMORIA: conserva el valor anterior
        end if;

        -- Asignar la salida
        B <= bomba_estado;
    end process;
end Behavioral;
