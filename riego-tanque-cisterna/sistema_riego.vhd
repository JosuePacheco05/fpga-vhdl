library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
entity sistema_riego is
    Port (
        clk_sistema : in STD_LOGIC;
        reset : in STD_LOGIC;
        -- Sensores de humedad
        suelo_seco : in STD_LOGIC_VECTOR(1 downto 0);
        es_noche : in STD_LOGIC;
        -- Sensores (entrada digital tipo interruptor momentaneo) de nivel de agua
        tanque_vacio : in STD_LOGIC;
        tanque_lleno : in STD_LOGIC;
        cisterna_vacia : in STD_LOGIC;
        cisterna_media : in STD_LOGIC;
        -- Actuadores
        electrovalvula : out STD_LOGIC;
        bomba_agua : out STD_LOGIC;
        motor_opto : out STD_LOGIC;
        -- Display derecho (este es el que vamos a usar)
        segmentos : out STD_LOGIC_VECTOR(6 downto 0);
        anodos_der : out STD_LOGIC_VECTOR(3 downto 0);
        -- Display izquierdo apagado (este no lo tocamos no esta activo)
        anodos_izq : out STD_LOGIC_VECTOR(3 downto 0)
    );
end sistema_riego;
architecture funcionamiento of sistema_riego is
    -- Temporizadores
    signal pulso_1ms : std_logic := '0';
    signal cont_1ms : integer range 0 to 99999 := 0;
    signal pulso_1s : std_logic := '0';
    signal cont_1s : integer range 0 to 99999999 := 0;
    -- Antirrebote de botones
    signal entradas : std_logic_vector(3 downto 0);
    type registro_shift is array(3 downto 0) of std_logic_vector(7 downto 0);
    signal buffer_btn : registro_shift := (others => (others => '0'));
    signal btn_estable : std_logic_vector(3 downto 0) := "0000";
    alias tanque_vacio_db : std_logic is btn_estable(0);
    alias tanque_lleno_db : std_logic is btn_estable(1);
    alias cisterna_vacia_db : std_logic is btn_estable(2);
    alias cisterna_media_db : std_logic is btn_estable(3);
    -- Maquina de estados bomba
    type estados is (REPOSO, BOMBEO, DESCANSO, ESPERA_CISTERNA);
    signal estado_actual, estado_siguiente : estados := REPOSO;
    signal contador_seg : integer range 0 to 31 := 0;
    signal reset_cont : std_logic := '0';
    signal bomba_int : std_logic := '0';
    -- Display
    signal decenas, unidades : integer range 0 to 9;
    signal multiplexado : integer range 0 to 3 := 0;
begin
    -- apagar display izquierdo, no lo usamos wey
    anodos_izq <= "1111";
    entradas <= cisterna_media & cisterna_vacia & tanque_lleno & tanque_vacio;
    -- Generador de tiempos
    process(clk_sistema)
    begin
        if rising_edge(clk_sistema) then
            if cont_1ms = 99999 then
                cont_1ms <= 0;
                pulso_1ms <= '1';
            else
                cont_1ms <= cont_1ms + 1;
                pulso_1ms <= '0';
            end if;
            if reset = '1' then
                cont_1s <= 0;
                pulso_1s <= '0';
            else
                if cont_1s = 99999999 then
                    cont_1s <= 0;
                    pulso_1s <= '1';
                else
                    cont_1s <= cont_1s + 1;
                    pulso_1s <= '0';
                end if;
            end if;
        end if;
    end process;
    -- Antirrebote
    process(clk_sistema)
    begin
        if rising_edge(clk_sistema) then
            if pulso_1ms = '1' then
                for i in 0 to 3 loop
                    buffer_btn(i) <= buffer_btn(i)(6 downto 0) & entradas(i);
                end loop;
            end if;
        end if;
    end process;
    process(clk_sistema)
    begin
        if rising_edge(clk_sistema) then
            for i in 0 to 3 loop
                if buffer_btn(i) = "11111111" then
                    btn_estable(i) <= '1';
                elsif buffer_btn(i) = "00000000" then
                    btn_estable(i) <= '0';
                end if;
            end loop;
        end if;
    end process;
    -- electroválvula
    process(reset, tanque_vacio_db, suelo_seco, es_noche)
    begin
        if reset = '1' or tanque_vacio_db = '1' then
            electrovalvula <= '0';
        else
            if suelo_seco = "11" then
                electrovalvula <= '1';
            elsif (suelo_seco = "10" or suelo_seco = "01") and es_noche = '1' then
                electrovalvula <= '1';
            else
                electrovalvula <= '0';
            end if;
        end if;
    end process;
    -- Registro de estados
    process(clk_sistema)
    begin
        if rising_edge(clk_sistema) then
            if reset = '1' then
                estado_actual <= REPOSO;
                contador_seg <= 0;
            else
                estado_actual <= estado_siguiente;
                if reset_cont = '1' then
                    contador_seg <= 0;
                elsif pulso_1s = '1' then
                    if contador_seg < 31 then
                        contador_seg <= contador_seg + 1;
                    end if;
                end if;
            end if;
        end if;
    end process;
    -- Lógica
    process(estado_actual, contador_seg, tanque_vacio_db, tanque_lleno_db,
        cisterna_vacia_db, cisterna_media_db)
    begin
        estado_siguiente <= estado_actual;
        reset_cont <= '0';
        bomba_int <= '0';
        if tanque_lleno_db = '1' and estado_actual /= REPOSO then
            estado_siguiente <= REPOSO;
            reset_cont <= '1';
        else
            case estado_actual is
                when REPOSO =>
                    reset_cont <= '1';
                    if tanque_vacio_db = '1' and cisterna_media_db = '1' then
                        estado_siguiente <= BOMBEO;
                        reset_cont <= '1';
                    end if;
                when BOMBEO =>
                    bomba_int <= '1';
                    if cisterna_vacia_db = '1' then
                        estado_siguiente <= ESPERA_CISTERNA;
                        reset_cont <= '1';
                    elsif contador_seg >= 20 then
                        estado_siguiente <= DESCANSO;
                        reset_cont <= '1';
                    end if;
                when DESCANSO =>
                    if contador_seg >= 15 then
                        if cisterna_vacia_db = '0' then
                            estado_siguiente <= BOMBEO;
                        else
                            estado_siguiente <= ESPERA_CISTERNA;
                        end if;
                        reset_cont <= '1';
                    end if;
                when ESPERA_CISTERNA =>
                    reset_cont <= '1';
                    if cisterna_media_db = '1' then
                        estado_siguiente <= BOMBEO;
                        reset_cont <= '1';
                    end if;
            end case;
        end if;
    end process;
    bomba_agua <= bomba_int;
    motor_opto <= bomba_int;
    -- Conversión BCD
    decenas <= contador_seg / 10;
    unidades <= contador_seg mod 10;
    -- Multiplexado display
    process(clk_sistema)
    begin
        if rising_edge(clk_sistema) then
            if pulso_1ms = '1' then
                if multiplexado = 3 then
                    multiplexado <= 0;
                else
                    multiplexado <= multiplexado + 1;
                end if;
            end if;
        end if;
    end process;
    process(multiplexado, estado_actual, decenas, unidades)
        variable seg_char : std_logic_vector(6 downto 0);
    begin
        anodos_der <= "1111";
        seg_char := "1111111";
        case multiplexado is
            when 0 =>
                anodos_der <= "1110";
                case unidades is
                    when 0 => seg_char := "1000000";
                    when 1 => seg_char := "1111001";
                    when 2 => seg_char := "0100100";
                    when 3 => seg_char := "0110000";
                    when 4 => seg_char := "0011001";
                    when 5 => seg_char := "0010010";
                    when 6 => seg_char := "0000010";
                    when 7 => seg_char := "1111000";
                    when 8 => seg_char := "0000000";
                    when 9 => seg_char := "0010000";
                    when others => seg_char := "1111111";
                end case;
            when 1 =>
                anodos_der <= "1101";
                case decenas is
                    when 0 => seg_char := "1000000";
                    when 1 => seg_char := "1111001";
                    when 2 => seg_char := "0100100";
                    when others => seg_char := "1111111";
                end case;
            when 2 =>
                anodos_der <= "1011";
                seg_char := "1111111";
            when 3 =>
                anodos_der <= "0111";
                case estado_actual is
                    when BOMBEO => seg_char := "0000000"; -- B
                    when DESCANSO => seg_char := "1000000"; -- D
                    when ESPERA_CISTERNA => seg_char := "1000110"; -- C
                    when REPOSO => seg_char := "0101111"; -- R aproximada
                end case;
        end case;
        segmentos <= seg_char;
    end process;
end funcionamiento;
