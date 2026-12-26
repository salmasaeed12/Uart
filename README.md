# UART-Controlled Multi-Clock Digital System
### Verilog RTL Design | Functional Verification | ASIC Design Flow

## Overview

This project implements a **UART-controlled digital system** using Verilog HDL. It combines serial communication, a Register File, an Arithmetic Logic Unit (ALU), clock management, and asynchronous FIFO-based data buffering within a multi-clock architecture.

The system receives commands through a UART interface, processes them through a dedicated control unit, performs register or ALU operations, and transmits the corresponding responses back to the host.

The project focuses on practical digital IC design concepts, including:

- Modular RTL design and integration.
- UART communication protocol implementation.
- Multi-clock domain architecture.
- Clock Domain Crossing (CDC) synchronization.
- Asynchronous FIFO design.
- Functional verification using testbenches.
- RTL analysis and ASIC implementation flow exploration.

---

## System Architecture

The system is built around a central controller that coordinates communication, register access, and ALU operations.

```mermaid
flowchart LR
    HOST["UART Host"] --> RX["UART_RX"]
    RX --> DS["DATA_SYNC"]
    DS --> CTRL["SYS_CTRL"]

    CTRL <--> RF["Register File"]
    CTRL --> ALU["ALU"]

    CTRL --> FIFO["Asynchronous FIFO"]
    FIFO --> TX["UART_TX"]
    TX --> HOST

    REF["REF_CLK"] --> CTRL
    REF --> RF
    REF --> FIFO

    UCLK["UART_CLK"] --> RX
    UCLK --> TX

    GATE["Clock Gating"] --> ALU
    REF --> GATE
```

### Main Data Paths

**Command Reception**
1. The host transmits a command through the UART interface.
2. `UART_RX` receives and validates the serial frame.
3. `DATA_SYNC` transfers the received data safely into the system reference clock domain.
4. `SYS_CTRL` decodes the command and initiates the requested operation.

**Command Processing**
- The Register File stores operands and configuration values.
- The ALU executes the selected arithmetic or logical operation.
- The controller manages register access, operation sequencing, and response generation.

**Response Transmission**
1. The controller writes response data into the asynchronous FIFO using `REF_CLK`.
2. The FIFO transfers the response across clock domains.
3. `UART_TX` reads the buffered data and transmits it serially to the host.

---

## Main Features

### 1. UART Communication

The UART interface supports:

- 8-bit data frames.
- Least Significant Bit (LSB) first transmission.
- Start and stop bit validation.
- Configurable parity:
  - Parity disabled.
  - Even parity.
  - Odd parity.
- Parity and framing error detection.
- Configurable receiver oversampling: 8, 16, or 32 samples per bit.
- Handling of consecutive UART frames.

Malformed frames are rejected before they are processed by the system controller.

### 2. Command-Based Control

The system supports four main commands:

| Opcode | Operation | Input Payload | Response |
|---|---|---|---|
| `0xAA` | Register Write | Address + Data | No data response |
| `0xBB` | Register Read | Address | 8-bit register value |
| `0xCC` | ALU Operation with New Operands | Operand A + Operand B + Function | 16-bit result |
| `0xDD` | ALU Operation with Stored Operands | Function | 16-bit result |

For 16-bit ALU responses, the **least significant byte is transmitted first**.

### 3. Register File

The Register File stores operands, configuration settings, and general-purpose data.

| Register | Function |
|---|---|
| `REG0` | Operand A |
| `REG1` | Operand B |
| `REG2` | UART configuration |
| `REG3` | UART TX clock division ratio |
| `REG4` and above | General-purpose registers |

**UART Configuration Register (`REG2`)**

| Bits | Description |
|---|---|
| `[0]` | Parity Enable |
| `[1]` | Parity Type: Even / Odd |
| `[7:2]` | Receiver Prescale Configuration |

Reset configuration:

- `REG2 = 0x81`
- `REG3 = 0x20`

### 4. Arithmetic Logic Unit (ALU)

The ALU supports a range of arithmetic, logical, comparison, and shift operations.

**Arithmetic Operations**
- Addition
- Subtraction
- Multiplication
- Division

**Logical Operations**
- AND
- OR
- NAND
- NOR
- XOR
- XNOR

**Comparison Operations**
- Equality
- Greater Than

**Shift Operations**
- Logical Left Shift
- Logical Right Shift

The ALU returns a 16-bit result, allowing wider operations such as multiplication to be transferred correctly.

### 5. Multi-Clock Architecture

The design uses multiple clock domains to separate system control, UART communication, and ALU operation.

| Clock Domain | Frequency / Configuration | Purpose |
|---|---|---|
| `REF_CLK` | 50 MHz | Main system reference clock |
| `UART_CLK` | 3.6864 MHz | UART-related clock |
| `TX_CLK` | 115.2 kHz at default division ratio | UART transmission |
| `RX_CLK` | Configurable through receiver prescale | UART reception |
| `ALU_CLK` | Gated `REF_CLK` | ALU operation |

The default TX clock division ratio is 32.

The receiver prescale and oversampling configuration are programmable, allowing the receiver timing to be adjusted.

### 6. Clock Domain Crossing (CDC)

Dedicated synchronization mechanisms are used to handle communication between asynchronous clock domains.

The design includes:

- `DATA_SYNC` for received data synchronization.
- `CFG_SYNC` for configuration synchronization.
- `BIT_SYNC` for synchronization of FIFO pointer-related signals.
- `RST_SYNC` for reset synchronization.
- `ASYNC_FIFO` for buffered data transfer between clock domains.

The reset architecture uses asynchronous assertion with synchronized deassertion in the relevant clock domains.

---

## RTL Module Breakdown

The design is organized into 18 functional RTL modules.

| Module | Description |
|---|---|
| `SYS_TOP` | Top-level system integration |
| `SYS_CTRL` | Main command decoder and system controller |
| `UART_RX` | UART receiver |
| `UART_TX` | UART transmitter |
| `PULSE_GEN` | Pulse generation logic |
| `RegFile` | Register storage and access |
| `ALU` | Arithmetic and logical operations |
| `CLK_GATE` | Clock gating control |
| `ClkDiv` | Clock division |
| `UART_RX_CLK_RATIO` | Receiver clock ratio control |
| `DATA_SYNC` | Data synchronization |
| `CFG_SYNC` | Configuration synchronization |
| `BIT_SYNC` | Bit-level synchronization |
| `RST_SYNC` | Reset synchronization |
| `ASYNC_FIFO` | Asynchronous FIFO integration |
| `FIFO_MEM` | FIFO memory |
| `FIFO_WR` | FIFO write control |
| `FIFO_RD` | FIFO read control |

---

## Functional Verification

The project includes standalone and system-level testbenches to verify individual modules and integrated system behavior.

### Verification Scope

The system-level testbench (`SYS_TOP_tb`) is structured to cover the following scenarios:

1. Reset behavior and default configuration.
2. Register write and read operations.
3. ALU operations using newly supplied operands.
4. ALU operations using stored operands.
5. Full-width 16-bit multiplication results.
6. FIFO backpressure handling.
7. Invalid command and address handling.
8. UART parity error detection and recovery.
9. UART framing error detection and recovery.
10. Parity disabling and odd parity configuration.
11. Different UART prescale and baud-rate configurations.
12. Reset during a partially received command and subsequent recovery.

### Testbench Files

- `UART_RX_tb`: Standalone UART receiver verification.
- `SYS_CTRL_tb`: Controller-level functional verification.
- `SYS_TOP_tb`: Integrated system-level verification.

Waveform inspection is also used to examine signal transitions, command processing, clock-domain interactions, and response transmission.

**Verification results should be evaluated using the actual simulation logs and testbench PASS/FAIL summaries.** The listed scenarios describe the intended verification coverage and should not be interpreted as a claim that every integration test has passed.

---

## EDA Tools and Design Flow

The project explores an RTL-to-ASIC implementation workflow using industry-standard EDA tools.

| Stage | Tool | Purpose |
|---|---|---|
| RTL Design | Verilog HDL | Hardware description and modular implementation |
| Functional Simulation | ModelSim / QuestaSim | RTL simulation and waveform analysis |
| RTL Linting | Synopsys SpyGlass | RTL quality checks |
| CDC Analysis | Synopsys SpyGlass | Clock-domain crossing analysis |
| Synthesis | Synopsys Design Compiler | RTL synthesis |
| Formal Verification | Synopsys Formality | Formal equivalence checking |
| DFT | Synopsys DFT Compiler | Design-for-Test methodology |
| Physical Design | Cadence First Encounter | Physical implementation and analysis |
| Automation | Python, Tcl, Bash | Flow automation and scripting |

### Implementation Notes

The project includes RTL analysis, flow setup, scripts, and implementation-related reports.

Some important distinctions regarding the available results:

- **SpyGlass:** Lint and CDC analysis were performed. Some CDC setup and verification reports contain findings that require further investigation; the design should not be described as having a clean CDC sign-off.
- **Synthesis:** Design Compiler flow scripts and setup were prepared. Final synthesis results should only be reported where supported by complete tool logs.
- **Formal Verification:** Formality is included in the intended verification flow; a completed equivalence pass is not claimed here.
- **DFT:** DFT preparation and scan methodology are documented. Final scan insertion, fault simulation, and coverage results are not claimed without corresponding tool reports.
- **Physical Design:** Archived First Encounter reports provide implementation snapshots. These reports are not equivalent to complete foundry sign-off or tapeout.

### Archived Physical Design Results

The available archived physical-design reports include:

| Metric | Reported Result |
|---|---:|
| Design Density | 65.336% |
| Hold WNS | +0.037 ns |
| Hold TNS | 0 ns |
| Hold-Violating Paths | 0 |
| Geometry Report | No violations reported in the reviewed report |
| Connectivity Report | No problems or warnings reported in the reviewed report |

These values apply only to the specific archived implementation snapshot and its reported settings. They should not be interpreted as final sign-off results.

The archived GDS export was not fully merged, and additional stream-map and physical verification checks remain outside the scope of a completed tapeout sign-off.

---

## Simulation and Running the Project

### Prerequisites

To run or inspect the project, the following are required:

- ModelSim or QuestaSim.
- A compatible Verilog simulator environment.
- The project RTL source files.
- The corresponding testbench files.
- Correctly configured simulation library paths.

### Running the Simulation

The repository includes simulation automation through project scripts.

Where available, the simulation entry points include:

- `run.py` for Python-based automation.
- `SIM/run.do` for ModelSim / QuestaSim simulation setup.

Before running the scripts:

1. Open the project in the configured simulation environment.
2. Verify the RTL and testbench file paths.
3. Check that the required simulator libraries are available.
4. Execute the relevant simulation script.
5. Review the simulation transcript and waveform results.
6. Check the testbench summary for the final PASS/FAIL status.

Synopsys and Cadence implementation stages require the corresponding licensed EDA tools, technology libraries, and properly configured run environments.

---

## Key Engineering Concepts

This project demonstrates practical implementation and integration of several digital design concepts:

- Modular RTL architecture.
- Finite State Machine (FSM) design.
- UART serial communication.
- Command decoding and control sequencing.
- Register-based data storage.
- Arithmetic and logical datapath design.
- Clock division and clock gating.
- Multi-clock system integration.
- Synchronizer-based CDC handling.
- Asynchronous FIFO architecture.
- Reset-domain considerations.
- Self-checking testbench development.
- Functional waveform analysis.
- RTL linting and CDC analysis.
- ASIC synthesis and physical-design flow exploration.

---

## Project Scope

The main objective of this project is to design, integrate, and analyze a UART-controlled multi-clock digital system while exploring the major stages of a digital IC implementation workflow.

The work combines RTL development, functional verification, clock-domain management, and ASIC-oriented EDA flow preparation into one integrated hardware design project.

**Focus:** Verilog RTL Design, Digital System Integration, Functional Verification, CDC, and ASIC Design Flow.

---

## Author

**Salma Saeed**

Electronics and Communications Engineering Student

El Shorouk Academy

**Areas of Interest:** Digital IC Design, RTL Design, Functional Verification, and ASIC Design.
