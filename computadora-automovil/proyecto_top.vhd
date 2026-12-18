-----------------------------------------------------------------
-- PROYECTO: Computadora de Automóvil en FPGA
-- ARCHIVO:  proyecto_top.vhd
-- Tarjeta: Boolean Board (Spartan-7 XC7S50)
--
-- SUBSISTEMAS:
--   [x] Sub1  - Monitoreo de las cuatro puertas
--   [x] Sub2  - Monitoreo de cinturones de seguridad
--   [x] Sub3  - Monitoreo de cajuela
--   [x] Buzzer concatenador integrado
--   [ ] Sub4  - Activación de seguros de puertas (pendiente)
-----------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity proyecto_top is
    Port (
        clk                : in  STD_LOGIC;
        encendido          : in  STD_LOGIC;
        movimiento         : in  STD_LOGIC;
        puertas            : in  STD_LOGIC_VECTOR(3 downto 0);
        ocupante_conductor : in  STD_LOGIC;
        cinturon_conductor : in  STD_LOGIC;
        ocupante_acomp     : in  STD_LOGIC;
        cinturon_acomp     : in  STD_LOGIC;
        cajuela            : in  STD_LOGIC;
        led_encendido      : out STD_LOGIC;
        testigo_puertas    : out STD_LOGIC;
        testigo_cinturones : out STD_LOGIC;
        testigo_cajuela    : out STD_LOGIC;
        buzzer             : out STD_LOGIC
    );
end proyecto_top;

architecture Behavioral of proyecto_top is

    component sub1_puertas is
        Port (
            clk             : in  STD_LOGIC;
            encendido       : in  STD_LOGIC;
            movimiento      : in  STD_LOGIC;
            puertas         : in  STD_LOGIC_VECTOR(3 downto 0);
            led_encendido   : out STD_LOGIC;
            testigo_puertas : out STD_LOGIC;
            buzzer_f1       : out STD_LOGIC
        );
    end component;

    component sub2_cinturones is
        Port (
            clk                : in  STD_LOGIC;
            encendido          : in  STD_LOGIC;
            movimiento         : in  STD_LOGIC;
            ocupante_conductor : in  STD_LOGIC;
            cinturon_conductor : in  STD_LOGIC;
            ocupante_acomp     : in  STD_LOGIC;
            cinturon_acomp     : in  STD_LOGIC;
            testigo_cinturones : out STD_LOGIC;
            buzzer_f2          : out STD_LOGIC
        );
    end component;

    component sub3_cajuela is
        Port (
            clk             : in  STD_LOGIC;
            encendido       : in  STD_LOGIC;
            movimiento      : in  STD_LOGIC;
            cajuela         : in  STD_LOGIC;
            testigo_cajuela : out STD_LOGIC;
            buzzer_f3       : out STD_LOGIC
        );
    end component;

    signal movimiento_real : STD_LOGIC := '0';
    signal alerta_f1       : STD_LOGIC := '0';
    signal alerta_f2       : STD_LOGIC := '0';
    signal alerta_f3       : STD_LOGIC := '0';

    constant DUR_F1  : integer := 50000000;
    constant DUR_F2  : integer := 100000000;
    constant DUR_F3  : integer := 150000000;
    constant F1_HALF : integer := 50000;
    constant F2_HALF : integer := 100000;
    constant F3_HALF : integer := 33333;

    type estado_t is (IDLE, SONAR_F1, SONAR_F2, SONAR_F3);
    signal estado    : estado_t := IDLE;
    signal cont_tono : integer range 0 to 150000000 := 0;
    signal cont_freq : integer range 0 to 100000    := 0;
    signal tono      : STD_LOGIC := '0';

begin

    movimiento_real <= movimiento AND encendido;

    U_SUB1 : sub1_puertas
        port map (
            clk             => clk,
            encendido       => encendido,
            movimiento      => movimiento_real,
            puertas         => puertas,
            led_encendido   => led_encendido,
            testigo_puertas => testigo_puertas,
            buzzer_f1       => alerta_f1
        );

    U_SUB2 : sub2_cinturones
        port map (
            clk                => clk,
            encendido          => encendido,
            movimiento         => movimiento_real,
            ocupante_conductor => ocupante_conductor,
            cinturon_conductor => cinturon_conductor,
            ocupante_acomp     => ocupante_acomp,
            cinturon_acomp     => cinturon_acomp,
            testigo_cinturones => testigo_cinturones,
            buzzer_f2          => alerta_f2
        );

    U_SUB3 : sub3_cajuela
        port map (
            clk             => clk,
            encendido       => encendido,
            movimiento      => movimiento_real,
            cajuela         => cajuela,
            testigo_cajuela => testigo_cajuela,
            buzzer_f3       => alerta_f3
        );

    process(clk)
    begin
        if rising_edge(clk) then
            if encendido = '0' then
                estado    <= IDLE;
                tono      <= '0';
                cont_tono <= 0;
                cont_freq <= 0;
            else
                case estado is
                    when IDLE =>
                        tono      <= '0';
                        cont_tono <= 0;
                        cont_freq <= 0;
                        if alerta_f1 = '1' then estado <= SONAR_F1;
                        elsif alerta_f2 = '1' then estado <= SONAR_F2;
                        elsif alerta_f3 = '1' then estado <= SONAR_F3;
                        end if;

                    when SONAR_F1 =>
                        if cont_freq = F1_HALF - 1 then
                            cont_freq <= 0; tono <= NOT tono;
                        else cont_freq <= cont_freq + 1; end if;
                        if cont_tono = DUR_F1 - 1 then
                            cont_tono <= 0; cont_freq <= 0; tono <= '0';
                            if alerta_f2 = '1' then estado <= SONAR_F2;
                            elsif alerta_f3 = '1' then estado <= SONAR_F3;
                            elsif alerta_f1 = '1' then estado <= SONAR_F1;
                            else estado <= IDLE; end if;
                        else cont_tono <= cont_tono + 1; end if;

                    when SONAR_F2 =>
                        if cont_freq = F2_HALF - 1 then
                            cont_freq <= 0; tono <= NOT tono;
                        else cont_freq <= cont_freq + 1; end if;
                        if cont_tono = DUR_F2 - 1 then
                            cont_tono <= 0; cont_freq <= 0; tono <= '0';
                            if alerta_f3 = '1' then estado <= SONAR_F3;
                            elsif alerta_f1 = '1' then estado <= SONAR_F1;
                            elsif alerta_f2 = '1' then estado <= SONAR_F2;
                            else estado <= IDLE; end if;
                        else cont_tono <= cont_tono + 1; end if;

                    when SONAR_F3 =>
                        if cont_freq = F3_HALF - 1 then
                            cont_freq <= 0; tono <= NOT tono;
                        else cont_freq <= cont_freq + 1; end if;
                        if cont_tono = DUR_F3 - 1 then
                            cont_tono <= 0; cont_freq <= 0; tono <= '0';
                            if alerta_f1 = '1' then estado <= SONAR_F1;
                            elsif alerta_f2 = '1' then estado <= SONAR_F2;
                            elsif alerta_f3 = '1' then estado <= SONAR_F3;
                            else estado <= IDLE; end if;
                        else cont_tono <= cont_tono + 1; end if;
                end case;
            end if;
        end if;
    end process;

    buzzer <= tono AND encendido;

end Behavioral;