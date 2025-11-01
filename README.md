# UVM Testbench with RAL for Synchronous Memory Module Verification

## Project Overview

This project implements a comprehensive UVM testbench with Register Abstraction Layer (RAL) for verifying a synchronous memory module RTL. The testbench demonstrates a complete verification environment including RAL-based register access, scoreboard checking, and functional coverage collection.

## Synchronous Memory DUT

### Memory Module (`memory_rtl.sv`)

The DUT is a synchronous write/read memory module. Design details:
- **Memory Array**: 16 locations (`MEM_SIZE=16`) addressable via 4-bit addresses (0-15)
- **Data Width**: 32-bit data width (`DATA_WIDTH=31`)
- **Address Width**: 8-bit address bus
- **Operation**: Synchronous write and read operations controlled by a `wr` signal
  - Write: `wr=1` writes data to the specified address
  - Read: `wr=0` reads data from the specified address

### Control and Status Registers (CSRs)

The memory module includes these control and status registers:

1. **csr1_wr_count** (Address: 0x18) - Read-Only
   - bits [7:0]: Write transaction counter
   - bits [15:8]: Read transaction counter

2. **csr2_CHIP_EN** (Address: 0x20) - Read/Write
   - 8-bit chip enable register
   - Bit[0] must be set to '1' to enable memory operations
   - Memory array access is only allowed when `csr2_CHIP_EN[0] = 1`

3. **csr3** (Address: 0x24) - Read/Write
   - 32-bit control register

4. **csr4_dropped** (Address: 0x26)
   - Tracks dropped/invalid transactions

### Memory Access Rules

- Memory array locations (addresses 0-15) are only accessible when chip is enabled (`csr2_CHIP_EN[0] = 1`)
- Write operations to memory array increment the write counter (csr1_wr_count[7:0])
- Read operations from memory array increment the read counter (csr1_wr_count[15:8])
- Invalid transactions (chip disabled or invalid addresses) increment the dropped counter

## UVM Testbench
![Testbench Architecture](./testbench_architecture.png)
### Package (`mem_env_pkg.pkg`)

The testbench is organized into a SystemVerilog package that includes all UVM components:

- Transaction items and sequences
- Register model and RAL components
- Agents (master and slave)
- Environment and test components
- Coverage and scoreboard components

### Register Abstraction Layer (RAL)

#### Register Model (`reg_model.sv`)

The RAL register model defines two registers:

1. **csr2_CHIP_EN Register** (`csr2_CHIP_EN`)
   - 8-bit read/write register
   - Mapped to address 0x20
   - Single field `F` covering all 8 bits

2. **csr1_wr_count Register** (`csr1_wr_count`)
   - 32-bit read-only register
   - Mapped to address 0x18
   - Fields:
     - `wr_count` [7:0]: Write counter (read-only)
     - `rd_count` [15:8]: Read counter (read-only)

#### RAL Adapter (`ral_adapter.sv`)

The `reg2bus_adapter` converts between:
- RAL register operations (`uvm_reg_bus_op`) and bus transactions (`packet`)
- Supports both `reg2bus` and `bus2reg` conversions
- Maps RAL read/write operations to corresponding packet transaction types

### Agents

#### Master Agent (`master_agent.sv`)

Active agent containing:
- **Driver** (`driver.sv`): Drives transactions to the DUT
- **Sequencer** (`sequencer.sv`): Manages transaction sequences
- **Input Monitor** (`iMonitor.sv`): Monitors DUT input signals and converts the signal-level information into transactions
- **Analysis Port**: Broadcasts monitored transactions to scoreboard and coverage components

The driver supports multiple transaction types:
- `RESET`: Drives reset sequence
- `CONFIG`: Configuration transactions
- `REG_WRITE`/`REG_READ`: RAL-based register operations
- `WRITE`/`READ`: Standard memory operations

#### Slave Agent (`slave_agent.sv`)

Passive agent containing:
- **Output Monitor** (`oMonitor.sv`): Monitors DUT output signals and captures read data into transactions
- **Analysis Port**: Broadcasts monitored output transactions

### Packet (`packet.sv`)

The basic transaction item extends `uvm_sequence_item` with:
- **Address**: 8-bit address field
- **Data**: 32-bit data field
- **Operation Type**: Enumeration of operation modes
  - `PACKET`, `RESET`, `CONFIG`, `REG_WRITE`, `REG_READ`, `WRITE`, `READ`
- **Response Type**: `OK` or `ERROR`
- **Constraints**: Address range 0-15, data range 10-9999, ensures unique consecutive transactions

### Sequences

1. **Reset Sequence** (`reset_sequence.sv`)
   - Drives reset signal to initialize the DUT
   - Executed in reset phase

2. **Configuration Sequence** (`config_sequence.sv`)
   - Enables the chip by writing 0x1 to address 0x20 (csr2_CHIP_EN)
   - Executed in configure phase

3. **RAL Sequence** (`ral_sequence.sv`)
   - Demonstrates RAL register access
   - Writes and reads csr2_CHIP_EN register
   - Reads csr1_wr_count register to check counters
   - Executed in configure phase

4. **Read/Write Sequence** (`rw_sequence.sv`)
   - Generates random read/write transactions to memory
   - Configurable transaction count (default: 10)
   - Executed in main phase

### Scoreboard (`scoreboard.sv`)

- Uses `uvm_in_order_class_comparator` to compare input and output transactions
- Tracks matches and mismatches
- Reports comparison results at end of test

### Coverage (`coverage.sv`)

- Functional coverage model is built using `uvm_subscriber`
- Coverage group for address space coverage
- Tracks coverage percentage during test execution

### Environment (`environment.sv`)

Top-level environment that:
- Instantiates master and slave agents
- Connects scoreboard and coverage components
- Collects test results and generates pass/fail reports
- Performs packet count verification
- Reports final test status with match/mismatch counts and coverage score

### Interface (`if_memory.sv`)

SystemVerilog interface with:
- Clocking blocks for synchronous signal sampling
- Modports for testbench (`tb`), input monitoring (`tb_mon_in`), and output monitoring (`tb_mon_out`)
- Parameterizable address width, data width, and memory size

## Test Cases

### Base Test (`base_test.sv`)

Base test class providing:
- Environment instantiation
- Interface configuration via config database
- Default drain time of 100ns

### Memory Test 1 (`mem_test1.sv`)

Standard memory test that:
- Configures 30 random transactions (`item_count=30`)
- Executes reset, configuration, and read/write sequences

### RAL Test (`ral_test.sv`)

RAL-focused test that:
- Instantiates and configures the register model
- Creates and connects the RAL adapter
- Executes reset, RAL configuration sequence, and read/write sequences
- Reads register values in shutdown phase to verify operation
- Uses auto-prediction mode for register mirror updates

## Testbench Top (`testbench.sv`)

The top-level module:
- Instantiates clock generator
- Creates memory interface instance
- Instantiates DUT with interface connections
- Contains program block (`program_mem.sv`) that sets up UVM environment and runs tests
```