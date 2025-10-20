library ieee;
 use ieee.std_logic_1164.all;
 use ieee.std_logic_arith.all;
 use ieee.std_logic_unsigned.all;

entity counter is
    port (
     clk : in std_logic;
     btn : in std_logic_vector(4 downto 0);
     led : out std_logic_vector(15 downto 0)
     );
end counter;

architecture Behavioral of counter is
    signal cnt: std_logic_vector(15 downto 0) := x"0000"; 
begin
    process(clk, btn)
    begin
        if rising_edge(clk) then
            if (btn(0) = '1') then
                cnt <= cnt + 1;  
            end if;
        end if;
    end process;
    led <= cnt;
 
end Behavioral;
