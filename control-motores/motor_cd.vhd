library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
entity motor_cd is
    Port ( clk : in STD_LOGIC;
        switches : in STD_LOGIC_VECTOR (9 downto 0);
        ena_out : out STD_LOGIC;
        in1_out : out STD_LOGIC;
        in2_out : out STD_LOGIC;
        k_val : out integer range 0 to 100
    );
end motor_cd;
architecture Behavioral of motor_cd is
    -- Para 300 Hz con reloj de 100 MHz
    constant PERIODO_PWM : integer := 333333;
    signal cuenta : integer range 0 to PERIODO_PWM := 0;

    signal k_val_int : integer range 0 to 100 := 0;
    signal pwm_target : integer range 0 to 100 := 0;
    signal limite_duty : integer := 0;
    signal pwm_base : STD_LOGIC := '0';

    signal in1_int : STD_LOGIC := '0';
    signal in2_int : STD_LOGIC := '0';
begin
    -- 1. Decodificador de prioridad de los interruptores (k_val = 0 a 100)
    process(switches)
    begin
        if switches(9) = '1' then k_val_int <= 100;
    elsif switches(8) = '1' then k_val_int <= 90;
    elsif switches(7) = '1' then k_val_int <= 80;
    elsif switches(6) = '1' then k_val_int <= 70;
    elsif switches(5) = '1' then k_val_int <= 60;
    elsif switches(4) = '1' then k_val_int <= 50;
    elsif switches(3) = '1' then k_val_int <= 40;
    elsif switches(2) = '1' then k_val_int <= 30;
    elsif switches(1) = '1' then k_val_int <= 20;
    elsif switches(0) = '1' then k_val_int <= 10;
    else k_val_int <= 0;
    end if;
end process;
k_val <= k_val_int;
-- 2. Lógica de Control Magnitud-Signo RECALIBRADA
process(k_val_int)
begin
    if k_val_int = 0 then
        pwm_target <= 100; in1_int <= '0'; in2_int <= '1'; -- Max vel (Sentido A)
    elsif k_val_int = 10 then
        pwm_target <= 90; in1_int <= '0'; in2_int <= '1';
    elsif k_val_int = 20 then
        pwm_target <= 80; in1_int <= '0'; in2_int <= '1';
    elsif k_val_int = 30 then
        pwm_target <= 65; in1_int <= '0'; in2_int <= '1';
    elsif k_val_int = 40 then
        pwm_target <= 50; in1_int <= '0'; in2_int <= '1'; -- Min vel (Suficiente para mover
        el rotor)

    elsif k_val_int = 50 then
        -- FRENO ELECTRODINÁMICO: Cortocircuita bobinas, detenido duro pero
        energizado.
        pwm_target <= 100; in1_int <= '1'; in2_int <= '1';

    elsif k_val_int = 60 then
        pwm_target <= 50; in1_int <= '1'; in2_int <= '0'; -- Min vel opuesta
    elsif k_val_int = 70 then
        pwm_target <= 65; in1_int <= '1'; in2_int <= '0';
    elsif k_val_int = 80 then
        pwm_target <= 80; in1_int <= '1'; in2_int <= '0';
    elsif k_val_int = 90 then
        pwm_target <= 90; in1_int <= '1'; in2_int <= '0';
    elsif k_val_int = 100 then
        pwm_target <= 100; in1_int <= '1'; in2_int <= '0'; -- Max vel (Sentido B)
    else
        pwm_target <= 0; in1_int <= '0'; in2_int <= '0';
    end if;
end process;
-- 3. Generador PWM
limite_duty <= (PERIODO_PWM / 100) * pwm_target;
process(clk)
begin
    if rising_edge(clk) then
        if cuenta < PERIODO_PWM - 1 then
            cuenta <= cuenta + 1;
        else
            cuenta <= 0;
        end if;

        if cuenta < limite_duty then
            pwm_base <= '1';
        else
            pwm_base <= '0';
        end if;
    end if;
end process;
-- 4. Salidas hacia el main
ena_out <= pwm_base;
in1_out <= in1_int;
in2_out <= in2_int;
end Behavioral;
