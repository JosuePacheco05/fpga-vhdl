library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
entity motor_pasos is
    Port ( clk : in STD_LOGIC;
        btn_dir : in STD_LOGIC;
        btn_vel : in STD_LOGIC;
        en_motor : in STD_LOGIC;
        bobinas : out STD_LOGIC_VECTOR (3 downto 0);
        vel_out : out STD_LOGIC_VECTOR (3 downto 0)
    );
end motor_pasos;
architecture Behavioral of motor_pasos is
    constant VEL_1 : integer := 2000000; -- Muy baja
    constant VEL_2 : integer := 1000000; -- Baja
    constant VEL_3 : integer := 500000; -- Media
    constant VEL_4 : integer := 250000; -- Alta

    signal limite_cuenta : integer := VEL_1;
    signal cuenta_paso : integer := 0;

    signal nivel_vel : integer range 1 to 4 := 1;
    signal direccion : STD_LOGIC := '0';
    signal paso_idx : integer range 0 to 7 := 0;

    signal sync_dir : std_logic_vector(1 downto 0) := "00";
    signal stable_dir : std_logic := '0';
    signal deb_cnt_dir : integer range 0 to 2000000 := 0;
    signal last_dir : std_logic := '0';

    signal sync_vel : std_logic_vector(1 downto 0) := "00";
    signal stable_vel : std_logic := '0';
    signal deb_cnt_vel : integer range 0 to 2000000 := 0;
    signal last_vel : std_logic := '0';
begin
    vel_out <= std_logic_vector(to_unsigned(nivel_vel, 4));
    -- PROCESO 1: Antirrebote y Lógica de Botones
    process(clk)
    begin
        if rising_edge(clk) then
            if en_motor = '1' then
                sync_dir <= sync_dir(0) & btn_dir;
                sync_vel <= sync_vel(0) & btn_vel;

                if sync_dir(1) /= stable_dir then
                    deb_cnt_dir <= deb_cnt_dir + 1;
                    if deb_cnt_dir = 2000000 then stable_dir <= sync_dir(1); deb_cnt_dir <= 0;
                end if;
            else deb_cnt_dir <= 0; end if;

                if sync_vel(1) /= stable_vel then
                    deb_cnt_vel <= deb_cnt_vel + 1;
                    if deb_cnt_vel = 2000000 then stable_vel <= sync_vel(1); deb_cnt_vel <= 0;
                end if;
            else deb_cnt_vel <= 0; end if;

                last_dir <= stable_dir;
                if stable_dir = '1' and last_dir = '0' then
                    direccion <= not direccion;
                end if;

                last_vel <= stable_vel;
                if stable_vel = '1' and last_vel = '0' then
                    if nivel_vel = 4 then
                        nivel_vel <= 1;
                    else
                        nivel_vel <= nivel_vel + 1;
                    end if;
                end if;
            else
                nivel_vel <= 1;
                direccion <= '0';
            end if;
        end if;
    end process;
    -- PROCESO 2: Asignación de Frecuencia
    process(nivel_vel)
    begin
        case nivel_vel is
            when 1 => limite_cuenta <= VEL_1;
            when 2 => limite_cuenta <= VEL_2;
            when 3 => limite_cuenta <= VEL_3;
            when 4 => limite_cuenta <= VEL_4;
        end case;
    end process;
    -- PROCESO 3: Generador de pasos
    process(clk)
    begin
        if rising_edge(clk) then
            if en_motor = '1' then
                if cuenta_paso < limite_cuenta - 1 then
                    cuenta_paso <= cuenta_paso + 1;
                else
                    cuenta_paso <= 0;
                    if direccion = '0' then
                        if paso_idx = 7 then paso_idx <= 0; else paso_idx <= paso_idx + 1; end if;
                    else
                        if paso_idx = 0 then paso_idx <= 7; else paso_idx <= paso_idx - 1; end if;
                    end if;
                end if;
            else
                cuenta_paso <= 0;
                paso_idx <= 0; -- Garantiza un punto de partida exacto al activarlo
            end if;
        end if;
    end process;
    -- PROCESO 4: Secuencia Half-Step
    process(paso_idx, en_motor)
    begin
        if en_motor = '0' then
            bobinas <= "0000";
        else
            -- SECUENCIA BINARIA INVERTIDA para giro físico horario
            case paso_idx is
                when 0 => bobinas <= "0001";
                when 1 => bobinas <= "0011";
                when 2 => bobinas <= "0010";
                when 3 => bobinas <= "0110";
                when 4 => bobinas <= "0100";
                when 5 => bobinas <= "1100";
                when 6 => bobinas <= "1000";
                when 7 => bobinas <= "1001";
            end case;
        end if;
    end process;
end Behavioral;
