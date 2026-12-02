library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.NUMERIC_STD.all;
use ieee.math_real.all;


use work.RISCV_types.all;

library  std;
use std.env.all;

entity tb_pipeline_regs is
    generic(
        DATA_WIDTH : INTEGER := 32;
        N          : INTEGER := DATA_WIDTH
    );
end tb_pipeline_regs;

architecture structure of tb_pipeline_regs is

  component MEM_WB_REG is
    generic(
      DATA_WIDTH : integer := 32
    );
    port (
      i_CLK           : in STD_LOGIC;
      i_RST           : in STD_LOGIC;
      i_WE            : in STD_LOGIC;
      i_FLUSH         : in STD_LOGIC;
      i_MEM_WB_SIGS   : in MEM_WB_SIGS;
      o_MEM_WB_SIGS    : out MEM_WB_SIGS
    );
  end component;

    component IF_DE_REG is
      generic(
          DATA_WIDTH  : integer   := 32
      );
      port (
          i_CLK           : in STD_LOGIC;
          i_RST           : in STD_LOGIC;
          i_WE            : in STD_LOGIC;
          i_FLUSH         : in STD_LOGIC;
          i_IF_DE_SIGS    : in IF_DE_SIGS;
          o_IF_DE_SIGS    : out IF_DE_SIGS
      );
  end component;

  component DE_EX_REG is
    generic(
        DATA_WIDTH  : integer   := 32
    );
    port (
        i_CLK           : in STD_LOGIC;
        i_RST           : in STD_LOGIC;
        i_WE            : in STD_LOGIC;
        i_FLUSH         : in STD_LOGIC;
        i_WB_DATA       : in STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0); 
        i_CAPTURE_RS1   : in STD_LOGIC;                               
        i_CAPTURE_RS2   : in STD_LOGIC;
        i_DE_EX_SIGS    : in DE_EX_SIGS;
        o_DE_EX_SIGS    : out DE_EX_SIGS
    );
  end component;

  component EX_MEM_REG is
    generic(
        DATA_WIDTH  : integer   := 32
    );
    port (
        i_CLK           : in STD_LOGIC;
        i_RST           : in STD_LOGIC;
        i_WE            : in STD_LOGIC;
        i_FLUSH         : in STD_LOGIC;
        i_EX_MEM_SIGS   : in EX_MEM_SIGS;
        o_EX_MEM_SIGS    : out EX_MEM_SIGS
    );
  end component;

    ---------------
    -- CONSTANTS --
    ---------------
    constant NUM_REGS   : INTEGER := 32;

    -- for pipeline stages
      signal s_IF_DE_IN   : IF_DE_SIGS;
      signal s_IF_DE_OUT  : IF_DE_SIGS;

      signal s_DE_EX_IN   : DE_EX_SIGS;
      signal s_DE_EX_OUT  : DE_EX_SIGS;

      signal s_EX_MEM_IN  : EX_MEM_SIGS;
      signal s_EX_MEM_OUT : EX_MEM_SIGS;

      signal s_MEM_WB_IN  : MEM_WB_SIGS;
      signal s_MEM_WB_OUT : MEM_WB_SIGS;

    -----------------------
    -- TESTBENCH SIGNALS --
    -----------------------

    constant CLK_PERIOD : time := 10 ns; -- 100 MHz clock

    signal i_CLK            : STD_LOGIC;
    signal i_RST            : STD_LOGIC;

    signal s_CAPTURE_RS1    : STD_LOGIC;
    signal s_CAPTURE_RS2    : STD_LOGIC;

    signal s_INSTR          : STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0);

    signal s_WB_DATA        : STD_LOGIC_VECTOR(DATA_WIDTH-1 downto 0);
    -------------------
    -- STALL SIGNALS --
    -------------------

    signal s_BUBBLE     : STD_LOGIC;
    signal s_DE_STALL   : STD_LOGIC;
    signal s_EX_STALL   : STD_LOGIC;
    signal s_MEM_STALL  : STD_LOGIC;
    signal s_MEM_WB     : STD_LOGIC;
    signal s_WB_STALL   : STD_LOGIC;

begin

    -- Create a testbench that instantiates all four of the registers in a single design.
    -- Show that values that are stored in the initial IF/ID register are available as
    -- expected four cycles later, and that new values can be inserted into the pipeline
    -- every single cycle.
    -- Most importantly, this testbench should also test that each pipeline register can
    -- be individually stalled or flushed.

    s_IF_DE_IN.INSTR        <= s_INSTR;
    s_IF_DE_IN.PC           <= s_INSTR;
    s_IF_DE_IN.PC_PLUS_4    <= s_INSTR;

    IF_DE_REG_inst: IF_DE_REG
     generic map(
        DATA_WIDTH => DATA_WIDTH
    )
     port map(
        i_CLK => i_CLK,
        i_RST => i_RST,
        i_WE => not s_DE_STALL,
        i_FLUSH => s_BUBBLE,
        i_IF_DE_SIGS => s_IF_DE_IN,
        o_IF_DE_SIGS => s_IF_DE_OUT
    );

    s_DE_EX_IN.PC                       <= s_IF_DE_OUT.PC;
    s_DE_EX_IN.PC_PLUS_4                <= s_IF_DE_OUT.PC_PLUS_4;
    s_DE_EX_IN.RD                       <= s_IF_DE_OUT.INSTR(4 downto 0);
    s_DE_EX_IN.FUNCT3                   <= s_IF_DE_OUT.INSTR(2 downto 0);
    s_DE_EX_IN.OPCODE                   <= s_IF_DE_OUT.INSTR(6 downto 0);
    s_DE_EX_IN.RS1                      <= s_IF_DE_OUT.INSTR(4 downto 0);
    s_DE_EX_IN.RS2                      <= s_IF_DE_OUT.INSTR(4 downto 0);
    s_DE_EX_IN.CTRL_SIGS.ALU_SEL_S1     <= s_IF_DE_OUT.INSTR(1 downto 0);
    s_DE_EX_IN.CTRL_SIGS.ALU_SEL_S2     <= s_IF_DE_OUT.INSTR(1 downto 0);
    s_DE_EX_IN.CTRL_SIGS.REG_SRC        <= s_IF_DE_OUT.INSTR(1 downto 0);
    s_DE_EX_IN.CTRL_SIGS.REG_WE         <= s_IF_DE_OUT.INSTR(0);
    s_DE_EX_IN.CTRL_SIGS.MEM_WRITE      <= s_IF_DE_OUT.INSTR(0);
    s_DE_EX_IN.CTRL_SIGS.WRD            <= s_IF_DE_OUT.INSTR(0);
    s_DE_EX_IN.CTRL_SIGS.HWRD           <= s_IF_DE_OUT.INSTR(0);
    s_DE_EX_IN.CTRL_SIGS.UNSIGNED       <= s_IF_DE_OUT.INSTR(0);
    s_DE_EX_IN.CTRL_SIGS.ALU_CTRL       <= s_IF_DE_OUT.INSTR(3 downto 0);
    s_DE_EX_IN.CTRL_SIGS.N_HALT         <= s_IF_DE_OUT.INSTR(0);
    s_DE_EX_IN.REG_DATA_OUT(0)          <= s_IF_DE_OUT.INSTR;
    s_DE_EX_IN.REG_DATA_OUT(1)          <= s_IF_DE_OUT.INSTR;
    s_DE_EX_IN.IMM                      <= s_IF_DE_OUT.INSTR;

    DE_EX_REG_inst: DE_EX_REG
     generic map(
        DATA_WIDTH => DATA_WIDTH
    )
     port map(
        i_CLK => i_CLK,
        i_RST => i_RST,
        i_WE => not s_EX_STALL,
        i_FLUSH => s_DE_STALL,
        i_WB_DATA => (others => '0'),
        i_CAPTURE_RS1 => '0',
        i_CAPTURE_RS2 => '0',
        i_DE_EX_SIGS => s_DE_EX_IN,
        o_DE_EX_SIGS => s_DE_EX_OUT
    );

    s_EX_MEM_IN.CTRL_SIGS   <= s_DE_EX_OUT.CTRL_SIGS;
    s_EX_MEM_IN.EX_DATA     <= s_DE_EX_OUT.REG_DATA_OUT(0);
    s_EX_MEM_IN.REG_DATA2   <= s_DE_EX_OUT.REG_DATA_OUT(1);
    s_EX_MEM_IN.RD          <= s_DE_EX_OUT.RD;

    EX_MEM_REG_inst: EX_MEM_REG
     generic map(
        DATA_WIDTH => DATA_WIDTH
    )
     port map(
        i_CLK => i_CLK,
        i_RST => i_RST,
        i_WE => not s_MEM_STALL,
        i_FLUSH => s_EX_STALL,
        i_EX_MEM_SIGS => s_EX_MEM_IN,
        o_EX_MEM_SIGS => s_EX_MEM_OUT
    );

    s_MEM_WB_IN.CTRL_SIGS   <= s_EX_MEM_OUT.CTRL_SIGS;
    s_MEM_WB_IN.DMEM_DATA   <= s_EX_MEM_OUT.EX_DATA;
    s_MEM_WB_IN.EX_DATA     <= s_EX_MEM_OUT.REG_DATA2;
    s_MEM_WB_IN.RD          <= s_EX_MEM_OUT.RD;

    MEM_WB_REG_inst: MEM_WB_REG
     generic map(
        DATA_WIDTH => DATA_WIDTH
    )
     port map(
        i_CLK => i_CLK,
        i_RST => i_RST,
        i_WE => not s_WB_STALL,
        i_FLUSH => s_MEM_STALL,
        i_MEM_WB_SIGS => s_MEM_WB_IN,
        o_MEM_WB_SIGS => s_MEM_WB_OUT
    );

    clock_toggle: process
    begin
        i_CLK       <= '0';
        wait for CLK_PERIOD/2;
        while TRUE loop
            -- Toggle the clock every half-period
            i_CLK <= not i_CLK;
            wait for CLK_PERIOD/2;
        end loop;
    end process;

    -- input a random 32-bit value at each clock edge
    random_input: process (i_CLK, i_RST)
        variable seed1 : positive := 1;  
        variable seed2 : positive := 42;
        impure function RANDOM_INT return integer is
            variable rand_real : real;
            constant rand_min : integer := -2**30;
            constant rand_max : integer :=  2**30 - 1;   -- keeps A+B and A-B inside integer range
        begin
            uniform(seed1, seed2, rand_real);
            
            -- 2. Scale it to the desired integer range
            return integer(trunc(rand_real * (real(rand_max) - real(rand_min) + 1.0))) + rand_min;
        end function;
    begin
    if (i_RST = '1') then
      s_INSTR <= (others => '0'); -- Use "(others => '0')" for N-bit values
    elsif (rising_edge(i_CLK)) then
      s_INSTR <= STD_LOGIC_VECTOR(TO_UNSIGNED(RANDOM_INT, 32));
    end if;

  end process;

    p_test_cases: process
    begin
        s_BUBBLE    <= '0';
        s_DE_STALL  <= '0';
        s_EX_STALL  <= '0';
        s_MEM_STALL <= '0';
        s_MEM_WB    <= '0';
        s_WB_STALL  <= '0';

        -- reset
        i_RST <= '1';
        wait for CLK_PERIOD*1.15;
        i_RST <= '0';

        wait for CLK_PERIOD*0.75;

        
        wait for CLK_PERIOD*5;
        
        -- bubble if
        s_BUBBLE <= '1';
        wait for CLK_PERIOD;
        s_BUBBLE <= '0';
        
        wait for CLK_PERIOD*5;

        -- stall if
        s_DE_STALL <= '1';
        wait for CLK_PERIOD;
        s_DE_STALL <= '0';
        
        wait for CLK_PERIOD*5;
        
        -- stall de
        s_DE_STALL <= '1';
        wait for CLK_PERIOD;
        s_DE_STALL <= '0';

        wait for CLK_PERIOD*5;

        -- stall ex
        s_EX_STALL <= '1';
        wait for CLK_PERIOD;
        s_EX_STALL <= '0';

        wait for CLK_PERIOD*5;

        -- stall mem
        s_MEM_STALL <= '1';
        wait for CLK_PERIOD;
        s_MEM_STALL <= '0';
        
        wait for CLK_PERIOD*5;

        -- stall wb
        s_WB_STALL <= '1';
        wait for CLK_PERIOD;
        s_WB_STALL <= '0';
        
        wait for CLK_PERIOD*100;
        stop;

    end process;

end structure;
