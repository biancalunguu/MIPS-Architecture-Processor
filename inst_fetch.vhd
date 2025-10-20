library ieee;
  use ieee.std_logic_1164.all;
  use ieee.std_logic_arith.all;
  use ieee.std_logic_unsigned.all;

entity inst_fetch is
  port (
    -- inputs
    clk                   : in  std_logic;
    branch_target_address : in  std_logic_vector(15 downto 0);
    jump_address          : in  std_logic_vector(15 downto 0);
    pc_en                 : in  std_logic;
    pc_reset              : in  std_logic;
    -- control signal based inputs
    jump                  : in  std_logic;
    pc_src                : in  std_logic;
    -- outputs
    instruction           : out std_logic_vector(15 downto 0);
    pc_plus_one           : out std_logic_vector(15 downto 0)
  );
end inst_fetch;

architecture behavioral of inst_fetch is

  type t_rom is array (0 to 255) of std_logic_vector(15 downto 0);
  signal s_rom : t_rom := (
    --                    opc  rs   rt   rd sa func         
    b"000_001_010_011_0_000",  -- #00 add  $3 <= $1 + $2
    b"000_110_100_010_0_001",  -- #01 sub  $2 <= $6 - $4
    b"000_000_000_111_1_010",  -- #02 sll  $7 <= $0 << 1
    b"000_000_000_111_1_011",  -- #03 srl  $7 <= $0 >> 1
    b"000_101_010_110_0_100",  -- #04 and  $6 <= $5 & $2
    b"000_101_010_110_0_101",  -- #05 or   $6 <= $5 | $2

    b"001_111_001_0000101",    -- #06 addi $1 <= $7 + 5
    b"001_111_000_1000001",    -- #07 addi $4 <= $7 - 63

    -- NOP to break the $1?sub RAW hazard (inst06?inst08)
    b"000_000_000_000_0_000",  -- #08 NOP

    b"000_001_111_000_0_001",  -- #09 sub  $0 <= $1 - $7
    b"011_000_101_0000000",    -- #0A sw   MEM[$0 + 0] <= $5
    b"010_000_100_0000000",    -- #0B lw   $4 <= MEM[$0 + 0]

    -- NOP to break the load?use hazard (inst0B?inst0C)
    b"000_000_000_000_0_000",  -- #0C NOP

    b"001_100_000_0000000",    -- #0D addi $0 <= $4 + 0

    -- NOP to break the ALU?branch RAW hazard (inst0D?inst0E)
    b"000_000_000_000_0_000",  -- #0E NOP

    b"100_000_100_0000010",    -- #0F beq  $4 == $0 ? PC+2
    b"100_000_100_0000010",    -- #10 (same skip)
    b"100_000_100_0000010",    -- #11 (same skip)

    b"111_0000000000011",      -- #12 j    0003

    others => (others => '1')
  );
  
 -- *
  signal s_pc_out : std_logic_vector(15 downto 0) := (others => '0');
  signal s_data_out : std_logic_vector(15 downto 0) := (others => '0');
  signal s_adder_out : std_logic_vector(15 downto 0) := (others => '0');
  
  signal s_mux_jump_out : std_logic_vector(15 downto 0) := (others => '0');
  signal s_mux_branch_out : std_logic_vector(15 downto 0) := (others => '0');

begin

 -- **
    
 -- PC
 process(clk)
 begin
    if rising_edge(clk) then 
        if pc_reset = '1' then 
            s_pc_out <= (others => '0');
        elsif pc_en = '1' then 
            s_pc_out <= s_mux_jump_out;
        end if;
    end if;
 end process;
 
 -- ROM
 s_data_out <= s_rom(conv_integer( s_pc_out(7 downto 0) ));
 
 --adder
 s_adder_out <= s_pc_out + 1;
 
 --branch mux
 process(pc_src)
 begin 
    case pc_src is
        when '0' => s_mux_branch_out <= s_adder_out;
        when others => s_mux_branch_out <= branch_target_address;
    end case;
 end process;
 
 --jump mux
 process(jump)
 begin 
    case jump is
        when '0' => s_mux_jump_out <= s_mux_branch_out;
        when others => s_mux_jump_out <= jump_address;
    end case;
 end process;
 
 --pc_plus_one 
 pc_plus_one <= s_adder_out;
 instruction <= s_data_out;
 
end behavioral;