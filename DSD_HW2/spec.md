# DSD HW2: Single-cycle RISC-V Processor

## 1. Problem Statement
The goal of this assignment is to implement a **single-cycle RISC-V processor** using **Verilog**. You are provided with a testbench and memory models (black boxes), but hidden testbenches will also be used for grading.

### Supported Instructions:
*   **Arithmetic/Logic:** `add`, `sub`, `and`, `or`, `slt`
*   **Memory Access:** `lw`, `sw`
*   **Branch:** `beq`
*   **Jump:** `jal`, `jalr`

---

## 2. Hardware Specifications

### Clock and Reset
*   **Clock:** Positive edge triggered.
*   **Reset:** Active low **synchronous** reset.

### Register File
*   **Reset Behavior:** All registers must be reset to 0 when reset occurs.
*   **Register x0:** Must always remain 0.
*   **Endianness:** There is no endianness issue when storing data in registers (e.g., storing `32'h12345678` in `x8` results in `RF_8_w[31:0] = 32'h12345678`).

### Memory Architecture
*   **Instruction ROM (mem_I):** Contains testing instructions; treat as a non-synthesizable black box.
*   **Data Memory (mem_D):** Used for storing and testing data; treat as a non-synthesizable black box.
*   **Memory Size:** Both memories are **32 words x 32 bits**.
*   **Addressing:**
    *   RISC-V uses **byte addressing**.
    *   The provided Instruction ROM and Data Memory use **word addressing** (1 word = 4 bytes).
    *   Input addresses for these memories are **5 bits**.
*   **Data Memory Control (`mem_wen_D`):** When high, data is written to memory at the next clock edge; otherwise, it performs a read.
*   **Endianness Conversion:** For memory layout, use the following conversion: `out[31:0] = {in[7:0], in[15:8], in[23:16], in[31:24]}`.

---

## 3. Provided Files and Directory Structure
*   **`00_MEMORY/`**: RTL code for memory files.
*   **`00_TESTBED/`**: Testbench files. Clock frequency can be modified in `tb_define.v`.
*   **`01_RTL/`**: RTL coding and simulation. You must complete **`core.v`**.
*   **`02_SYN/`**: Synthesis files. Cycle time can be adjusted in `CHIP_syn.tcl`.
*   **`03_GATE/`**: Gate-level simulation files.
*   **`README.txt`**: Additional information.

---

## 4. Synthesis and Notice
*   **No Latches:** Latches are strictly forbidden in gate-level code; use **Flip-flops** instead.
*   **Timing:** Negative slack and timing violations are not allowed after synthesis.
*   **Legal Restriction:** The `tsmc13.v` file is protected and **must not be downloaded**.

---

## 5. Grading Policy
*   **RTL (40%):** Function correctness (includes 10% for hidden testbench).
*   **Synthesis (30%):** Correctness (includes 10% for hidden testbench).
*   **Report (20%):** Based on the required documentation.
*   **Area*Timing (10%):** Performance ranking based on passing testbenches.

---

## 6. Submission Requirements

### Required Files
Your submission should be a single ZIP file named `DSD_HW2_學號.zip` containing:
1.  **`RISCV/` folder:**
    *   `core.v`
    *   `CHIP_syn.v`
    *   `CHIP_syn.sdf`
    *   `CHIP_syn.ddc`
2.  **`report.pdf`:** Must include a screenshot of "Inferred memory devices" (ensuring no latches were created).
3.  **`performance.txt`:** Must contain the gate-level simulation clock cycle (ns) and the total area ($um^2$).

### Deadline and Penalties
*   **Deadline:** 2026/04/23 23:59 via NTUCOOL.
*   **Late Penalty:** 20% deduction per day.