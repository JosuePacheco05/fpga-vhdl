library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
entity main is
    Port ( clk : in STD_LOGIC;
        selector : in STD_LOGIC_VECTOR (1 downto 0);
        sw_motor_cd : in STD_LOGIC_VECTOR (9 downto 0);
        btn1 : in STD_LOGIC;
        btn2 : in STD_LOGIC;

        -- PINES PARA EL PUENTE H L298N
        cd_ena : out STD_LOGIC;
        cd_in1 : out STD_LOGIC;
        cd_in2 : out STD_LOGIC;

        pwm_servo : out STD_LOGIC;
        pasos_out : out STD_LOGIC_VECTOR (3 downto 0);

        anodos : out STD_LOGIC_VECTOR (7 downto 0);
        catodos_izq : out STD_LOGIC_VECTOR (6 downto 0);
        catodos_der : out STD_LOGIC_VECTOR (6 downto 0)
    );
end main;
architecture Behavioral of main is
    signal k_motor : integer range 0 to 100;

    -- Señales internas del motor CD
    signal cd_ena_int : STD_LOGIC;
    signal cd_in1_int : STD_LOGIC;
    signal cd_in2_int : STD_LOGIC;

    signal servo_ang : STD_LOGIC_VECTOR(7 downto 0);
    signal servo_signo : STD_LOGIC;
    signal pasos_vel : STD_LOGIC_VECTOR(3 downto 0);

    signal d7, d6, d5, d4, d3, d2, d1, d0 : integer range 0 to 15 := 10;
    signal en_global_disp : STD_LOGIC := '0';
    signal en_servo, en_pasos : STD_LOGIC := '0';

    signal servo_ang_int : integer range 0 to 255;
    signal pasos_vel_int : integer range 0 to 15;

    signal catodos_comun : STD_LOGIC_VECTOR(6 downto 0);
begin
    U_MotorCD: entity work.motor_cd
    port map(clk => clk, switches => sw_motor_cd,
        ena_out => cd_ena_int, in1_out => cd_in1_int, in2_out => cd_in2_int,
        k_val => k_motor);
    U_Servo: entity work.servomotor
    port map(clk => clk, btn => btn1, en_motor => en_servo,
        pwm_servo => pwm_servo, signo => servo_signo, angulo => servo_ang);
    U_Pasos: entity work.motor_pasos
    port map(clk => clk, btn_dir => btn1, btn_vel => btn2, en_motor => en_pasos,
        bobinas => pasos_out, vel_out => pasos_vel);
    U_Display: entity work.display_7seg
    port map(clk => clk, d7 => d7, d6 => d6, d5 => d5, d4 => d4,
        d3 => d3, d2 => d2, d1 => d1, d0 => d0,
        en_disp => en_global_disp, anodos => anodos, catodos => catodos_comun);
    catodos_izq <= catodos_comun;
    catodos_der <= catodos_comun;

    -- ENRUTADOR DE POTENCIA: Manda la señal solo si está en modo "01"

    cd_ena <= cd_ena_int when selector = "01" else '0';
    cd_in1 <= cd_in1_int when selector = "01" else '0';
    cd_in2 <= cd_in2_int when selector = "01" else '0';
    servo_ang_int <= to_integer(unsigned(servo_ang));
    pasos_vel_int <= to_integer(unsigned(pasos_vel));
    process(clk)
    begin
        if rising_edge(clk) then
            en_servo <= '0';
            en_pasos <= '0';

            case selector is
                when "00" =>
                    en_global_disp <= '0';
                    d7<=10; d6<=10; d5<=10; d4<=10; d3<=10; d2<=10; d1<=10; d0<=10;

                when "01" => -- MOTOR CD
                    en_global_disp <= '1';
                    if k_motor = 0 then
                        d3<=10; d2<=10; d1<=10; d0<=0;
                        d7<=10; d6<=1; d5<=0; d4<=0;
                    elsif k_motor = 10 then
                        d3<=10; d2<=10; d1<=1; d0<=0;
                        d7<=10; d6<=10; d5<=9; d4<=0;
                    elsif k_motor = 20 then
                        d3<=10; d2<=10; d1<=2; d0<=0;
                        d7<=10; d6<=10; d5<=8; d4<=0;
                    elsif k_motor = 30 then
                        d3<=10; d2<=10; d1<=3; d0<=0;
                        d7<=10; d6<=10; d5<=7; d4<=0;
                    elsif k_motor = 40 then
                        d3<=10; d2<=10; d1<=4; d0<=0;
                        d7<=10; d6<=10; d5<=6; d4<=0;
                    elsif k_motor = 50 then
                        d3<=10; d2<=10; d1<=5; d0<=0;
                        d7<=10; d6<=10; d5<=5; d4<=0;
                    elsif k_motor = 60 then
                        d3<=10; d2<=10; d1<=6; d0<=0;
                        d7<=10; d6<=10; d5<=4; d4<=0;
                    elsif k_motor = 70 then
                        d3<=10; d2<=10; d1<=7; d0<=0;
                        d7<=10; d6<=10; d5<=3; d4<=0;
                    elsif k_motor = 80 then
                        d3<=10; d2<=10; d1<=8; d0<=0;
                        d7<=10; d6<=10; d5<=2; d4<=0;
                    elsif k_motor = 90 then
                        d3<=10; d2<=10; d1<=9; d0<=0;
                        d7<=10; d6<=10; d5<=1; d4<=0;
                    elsif k_motor = 100 then
                        d3<=10; d2<=1; d1<=0; d0<=0;
                        d7<=10; d6<=10; d5<=10; d4<=0;
                    else
                        d7<=10; d6<=10; d5<=10; d4<=10; d3<=10; d2<=10; d1<=10; d0<=10;
                    end if;

                when "10" => -- SERVOMOTOR
                    en_global_disp <= '1';
                    en_servo <= '1';
                    d7<=10; d6<=10; d5<=10; d4<=10;

                    if servo_signo = '1' then d3 <= 11; else d3 <= 10; end if;

                    if servo_ang_int = 0 then
                        d2<=10; d1<=10; d0<=0;
                    elsif servo_ang_int = 45 then
                        d2<=10; d1<=4; d0<=5;
                    elsif servo_ang_int = 90 then
                        d2<=10; d1<=9; d0<=0;
                    else
                        d2<=10; d1<=10; d0<=0;
                    end if;

                when "11" => -- MOTOR A PASOS
                    en_global_disp <= '1';
                    en_pasos <= '1';
                    d7<=10; d6<=10; d5<=10; d4<=10; d3<=10; d2<=10; d1<=10;
                    d0 <= pasos_vel_int;

                when others =>
                    en_global_disp <= '0';
                    d7<=10; d6<=10; d5<=10; d4<=10; d3<=10; d2<=10; d1<=10; d0<=10;
            end case;
        end if;
    end process;
end Behavioral;
