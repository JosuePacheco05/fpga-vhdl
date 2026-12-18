library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
entity servomotor is
    Port ( clk : in STD_LOGIC;
        btn : in STD_LOGIC;
        en_motor : in STD_LOGIC;
        pwm_servo : out STD_LOGIC;
        signo : out STD_LOGIC;
        angulo : out STD_LOGIC_VECTOR (7 downto 0)
    );
end servomotor;
architecture Behavioral of servomotor is
    constant FREQ_CLK : integer := 100000000;
    constant PERIODO_20MS : integer := 2000000; -- 20 ms exactos (100MHz / 50Hz)

    -- Calibración REAL para servomotor (0.5 ms a 2.5 ms)
    constant PULSO_N90 : integer := 50000; -- 0.5 ms (-90 grados)
    constant PULSO_N45 : integer := 100000; -- 1.0 ms (-45 grados)
    constant PULSO_0 : integer := 150000; -- 1.5 ms (0 grados, centro)
    constant PULSO_45 : integer := 200000; -- 2.0 ms (45 grados)
    constant PULSO_90 : integer := 250000; -- 2.5 ms (90 grados)
    signal cuenta_periodo : integer range 0 to PERIODO_20MS := 0;
    signal ancho_pulso : integer := PULSO_0;

    type t_estado is (S_0_A, S_N45_A, S_N90, S_N45_B, S_0_B, S_45_A, S_90, S_45_B);
    signal estado : t_estado := S_0_A;

    -- Señales para el Antirrebote (Debouncer)
    signal btn_sync : std_logic_vector(1 downto 0) := "00";
    signal btn_stable : std_logic := '0';
    signal debounce_cnt : integer range 0 to 2000000 := 0;
    signal btn_last : std_logic := '0';
    signal btn_presionado : std_logic := '0';
begin
    -- Filtro Antirrebote (20ms de estabilidad) y Detector de Flanco
    process(clk)
    begin
        if rising_edge(clk) then
            btn_sync <= btn_sync(0) & btn;
            if btn_sync(1) /= btn_stable then
                debounce_cnt <= debounce_cnt + 1;
                if debounce_cnt = 2000000 then
                    btn_stable <= btn_sync(1);
                    debounce_cnt <= 0;
                end if;
            else
                debounce_cnt <= 0;
            end if;
            btn_last <= btn_stable;
            if btn_stable = '1' and btn_last = '0' then
                btn_presionado <= '1';
            else
                btn_presionado <= '0';
            end if;
        end if;
    end process;
    -- Máquina de estados
    process(clk)
    begin
        if rising_edge(clk) then
            if en_motor = '0' then
                estado <= S_0_A;
            elsif btn_presionado = '1' then
                case estado is
                    when S_0_A => estado <= S_N45_A;
                    when S_N45_A => estado <= S_N90;
                    when S_N90 => estado <= S_N45_B;
                    when S_N45_B => estado <= S_0_B;
                    when S_0_B => estado <= S_45_A;
                    when S_45_A => estado <= S_90;
                    when S_90 => estado <= S_45_B;
                    when S_45_B => estado <= S_0_A;
                end case;
            end if;
        end if;
    end process;
    -- Asignación de anchos calibrados para el servo
    process(estado)
    begin
        case estado is
            when S_0_A | S_0_B =>
                ancho_pulso <= PULSO_0;
                signo <= '0';
                angulo <= std_logic_vector(to_unsigned(0, 8));

            when S_N45_A | S_N45_B =>
                ancho_pulso <= PULSO_N45;
                signo <= '1';
                angulo <= std_logic_vector(to_unsigned(45, 8));

            when S_N90 =>
                ancho_pulso <= PULSO_N90;
                signo <= '1';
                angulo <= std_logic_vector(to_unsigned(90, 8));

            when S_45_A | S_45_B =>
                ancho_pulso <= PULSO_45;
                signo <= '0';
                angulo <= std_logic_vector(to_unsigned(45, 8));

            when S_90 =>
                ancho_pulso <= PULSO_90;
                signo <= '0';
                angulo <= std_logic_vector(to_unsigned(90, 8));
        end case;
    end process;
    -- Generador PWM del Servo
    process(clk)
    begin
        if rising_edge(clk) then
            if cuenta_periodo < PERIODO_20MS - 1 then
                cuenta_periodo <= cuenta_periodo + 1;
            else
                cuenta_periodo <= 0;
            end if;

            if cuenta_periodo < ancho_pulso then
                pwm_servo <= '1';
            else
                pwm_servo <= '0';
            end if;
        end if;
    end process;
end Behavioral;
