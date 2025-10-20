library ieee;
  use ieee.std_logic_1164.all;
  use ieee.std_logic_arith.all;
  use ieee.std_logic_unsigned.all;

entity test_env is
  port (
    clk : in std_logic;
    btn : in  std_logic_vector(4  downto 0);
    sw  : in  std_logic_vector(15 downto 0);
    led : out std_logic_vector(15 downto 0);
    an  : out std_logic_vector(7  downto 0);
    cat : out std_logic_vector(6  downto 0)
  );
end entity test_env;

architecture behavioral of test_env is
  signal s_mpg_out   : std_logic_vector(4  downto 0) := (others => '0');
  signal s_digits    : std_logic_vector(31 downto 0) := (others => '0');
 
    
  component mono_pulse_gen
  port (
    clk    : in  std_logic;
    btn    : in  std_logic_vector(4  downto 0);
    enable : out std_logic_vector(4  downto 0)
  );
  end component;
  
  component seven_seg_disp 
  port (
    clk    : in  std_logic;
    digits : in  std_logic_vector(31 downto 0);   
    an     : out std_logic_vector(7  downto 0);
    cat    : out std_logic_vector(6  downto 0)
  );
  end component;
  
  component inst_fetch
  port (
    clk                   : in  std_logic;
    branch_target_address : in  std_logic_vector(15 downto 0);
    jump_address          : in  std_logic_vector(15 downto 0);
    jump                  : in  std_logic;
    pc_src                : in  std_logic;
    pc_en                 : in  std_logic;
    pc_reset              : in  std_logic;
    instruction           : out std_logic_vector(15 downto 0);
    pc_plus_one           : out std_logic_vector(15 downto 0)
  );
  end component;
  signal s_pc_out : std_logic_vector (15 downto 0):= (others => '0');
  signal s_rom_out : std_logic_vector (15 downto 0):= (others => '0');
  signal s_pc_plus_one : std_logic_vector (15 downto 0):= (others => '0');
  
  component inst_dec
  port (
    clk       : in  std_logic;
    instr     : in  std_logic_vector(15 downto 0);
    wd        : in  std_logic_vector(15 downto 0);
    ext_op    : in  std_logic;
    reg_dst   : in  std_logic;
    reg_write : in  std_logic;
    ext_imm   : out std_logic_vector(15 downto 0);
    func      : out std_logic_vector(2  downto 0);
    rd1       : out std_logic_vector(15 downto 0);
    rd2       : out std_logic_vector(15 downto 0);
    sa        : out std_logic
  );
  end component;
  
  signal s_if_out_instruction: std_logic_vector(15 downto 0) := (others => '0');
  signal s_id_in_wd: std_logic_vector(15 downto 0) := (others => '0');
  signal s_ctrl_ext_op: std_logic := '0';
  signal s_ctrl_reg_dst: std_logic := '0';
  signal s_id_in_reg_write: std_logic := '0';
  signal s_id_out_ext_imm: std_logic_vector(15 downto 0) := (others => '0');
  signal s_id_out_func: std_logic_vector(2  downto 0) := (others => '0');
  signal s_id_out_rd1: std_logic_vector(15 downto 0) := (others => '0');
  signal s_id_out_rd2: std_logic_vector(15 downto 0) := (others => '0');
  signal s_id_out_sa: std_logic := '0';
begin

  mpg_inst : mono_pulse_gen
  port map (
      clk    => clk,    
      btn    => btn,    
      enable => s_mpg_out
  );
  
  ssd_inst : seven_seg_disp 
  port map (
    clk => clk,
    digits => s_digits, 
    an => an,
    cat => cat
  );
  
  inst_infe : inst_fetch
  port map (
    clk                    => clk,
    branch_target_address  => x"0002",
    jump_address           => x"0000",
    jump                   => sw(0),
    pc_src                 => sw(1),
    pc_en                  => s_mpg_out(0),
    pc_reset               => s_mpg_out(1),
    instruction            => s_pc_out,
    pc_plus_one            => s_pc_plus_one
  );
  
  --s_rom_out <= s_rom(conv_integer(s_pc_out(7 downto 0)));
  s_digits <= s_pc_plus_one & s_pc_out;
  
  inst_indcd : inst_dec
  port map (
    clk       => clk,
    instr     => s_if_out_instruction,
    wd        => s_id_in_wd,
    ext_op    => s_ctrl_ext_op,
    reg_dst   => s_ctrl_reg_dst,
    reg_write => s_id_in_reg_write,
    ext_imm   => s_id_out_ext_imm,
    func      => s_id_out_func,
    rd1       => s_id_out_rd1,
    rd2       => s_id_out_rd2,
    sa        => s_id_out_sa
  );
    
  
end behavioral;