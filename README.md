# AHB-to-APB Bridge

A synthesizable, modular RTL implementation of an AMBA AHB-to-APB bridge,
designed and verified in Xilinx Vivado. The bridge converts high-performance
AHB master transactions into APB-compliant transfers for a single APB slave,
with the design split into four distinct modules for clean separation of
protocol handling, control logic, and interfacing.

## Key Features

- Modular RTL architecture: separate AHB slave interface, APB controller
  (FSM), APB interface, and top-level integration module
- AHB slave interface: responds to a single AHB master, decodes valid transfers
- APB controller: finite state machine driving AHB-to-APB protocol conversion
  (IDLE → SETUP → ENABLE phases)
- APB interface: drives PSEL, PENABLE, PWRITE, PADDR, PWDATA for the
  connected APB slave
- Supports both read and write transactions
- Address decoding logic for the connected APB slave
- Directed testbench covering read/write functional scenarios

## Architecture

The bridge sits between an AHB master (initiating high-speed transfers) and
a single APB slave (a simpler, lower-power peripheral interface). The design
is split into four modules, each with a focused responsibility:

| Module | Responsibility |
|---|---|
| `AHB_Slave_Interface.v` | Interfaces with the AHB master; decodes HTRANS, HWRITE, HADDR, HWDATA and detects valid transfers |
| `APB_Controller.v` | Core FSM driving the AHB-to-APB protocol conversion (IDLE → SETUP → ENABLE phases) |
| `APB_Interface.v` | Drives the APB slave-facing signals (PSEL, PENABLE, PWRITE, PADDR, PWDATA) and captures PRDATA/PREADY |
| `bridge_top.v` | Top-level module instantiating and connecting the three blocks above |

Data/control flow:

1. `AHB_Slave_Interface` detects a valid AHB transfer and latches address/data/control signals
2. `APB_Controller` sequences the transfer through APB's SETUP and ENABLE phases
3. `APB_Interface` drives the APB slave and returns PRDATA (for reads) or completion status
4. `bridge_top` ties the above together and signals completion back to the AHB master (HREADY)

```
<img width="940" height="233" alt="image" src="https://github.com/user-attachments/assets/ffa2a089-9945-4daa-86a7-8017b6757c9a" />

```

## Tools & Flow

| Stage | Tool |
|---|---|
| RTL Design | Verilog (Xilinx Vivado) |
| Simulation | Vivado Simulator (XSIM) |
| Verification | Directed testbench |
| Synthesis | Vivado Synthesis |

## Results

- **Functional verification**: directed read and write transactions passing in simulation
- **Synthesis**: completed successfully with 0 errors, 0 critical warnings, 7 warnings (Vivado 2025.1, target part `xc7a35tcpg236-1`, Artix-7)
- **Resource utilization** (post-synthesis cell usage):

| Resource | Count |
|---|---|
| Total cells | 350 |
| Flip-flops (FDCE + FDPE + FDRE) | 136 |
| LUTs (LUT1–LUT6) | 9 |
| Input buffers (IBUF) | 102 |
| Output buffers (OBUF) | 102 |
| Global clock buffer (BUFG) | 1 |

- **Timing**: no timing constraints (XDC) were applied for this run, so no max-frequency figure is available yet — see Next Steps
- **FSM encoding**: Vivado inferred and auto-encoded the controller's 3-state FSM (`ST_IDLE`, `ST_SETUP`, `ST_ENABLE`) using one-hot encoding

Include a screenshot of your waveform or synthesized schematic if available:

```
<img width="1313" height="858" alt="wavefrorm png" src="https://github.com/user-attachments/assets/0d850732-8c71-4e2f-96a1-b4d732a839da" />

<img width="1920" height="1080" alt="schematic png" src="https://github.com/user-attachments/assets/21232c3f-cd46-488b-8581-db304dc3834d" />


```

## Repository Structure

```
├── rtl/
│   ├── AHB_Slave_Interface.v
│   ├── APB_Controller.v
│   ├── APB_Interface.v
│   └── bridge_top.v
├── tb/
│   └── tb_bridge_top.v      # Directed testbench
├── sim/                     # Simulation waveforms / logs (XSIM)
├── synth/                   # Vivado synthesis reports
└── docs/                    # FSM diagram, notes
```

## How to Run

1. Open Xilinx Vivado and create a new project (or open `bridge_top.xpr` if included).
2. Add the RTL files from `rtl/` as design sources.
3. Add `tb/tb_bridge_top.v` as a simulation source.
4. Run **Behavioral Simulation** (Flow Navigator → Simulation → Run Simulation) to view waveforms.
5. Run **Synthesis** (Flow Navigator → Synthesis → Run Synthesis) to generate the utilization/timing reports.

## What I Learned

Implementing the AHB-to-APB bridge deepened my understanding of AMBA bus
protocol conversion, FSM-based control logic design, and the handshaking
mechanisms (PSEL/PENABLE/HREADY) that coordinate transfers across
differently-paced bus interfaces — a core building block in real SoC
interconnect design.

## Next Steps (optional, strengthens the project further)

- Add timing constraints (XDC file with clock definition) and run timing analysis to report max clock frequency
- Fix the synthesis warning on `addr_reg_reg`/`write_reg_reg` having set and reset at the same priority (can cause simulation/hardware mismatches) — worth revisiting the reset logic for these registers
- Extend to support multiple APB slaves (2–4) with address-range decoding
- Add a self-checking/randomized testbench (assertions or scoreboard) instead of purely directed tests
- Attempt FPGA implementation (bitstream generation) for on-board validation

## References

- AMBA 2.0 Specification (specifically AHB 2.0 and APB 2.0).
- Maven Silicon VLSI Design Internship
