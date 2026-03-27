IVERILOG := iverilog
VVP := vvp
VCS := vcs

ASSIGN_SRC := 1_assign/alu_assign.v
ASSIGN_TB := 1_assign/alu_assign_tb.v
ASSIGN_OUT_DIR := 1_assign/output
ASSIGN_OUT := $(ASSIGN_OUT_DIR)/assign.out

ALWAYS_SRC := 2_always/alu_always.v
ALWAYS_TB := 2_always/alu_always_tb.v
ALWAYS_OUT_DIR := 2_always/output
ALWAYS_OUT := $(ALWAYS_OUT_DIR)/always.out

.PHONY: compile_assign sim_assign vcs_assign compile_always sim_always vcs_always clean

compile_assign:
	mkdir -p $(ASSIGN_OUT_DIR)
	$(IVERILOG) -o $(ASSIGN_OUT) $(ASSIGN_SRC) $(ASSIGN_TB)

sim_assign: compile_assign
	$(VVP) $(ASSIGN_OUT)

vcs_assign:
	mkdir -p $(ASSIGN_OUT_DIR)
	cd $(ASSIGN_OUT_DIR) && $(VCS) ../alu_assign.v ../alu_assign_tb.v -full64 -R +v2k -debug_access+all -o simv_assign -R

compile_always:
	mkdir -p $(ALWAYS_OUT_DIR)
	$(IVERILOG) -o $(ALWAYS_OUT) $(ALWAYS_SRC) $(ALWAYS_TB)

sim_always: compile_always
	$(VVP) $(ALWAYS_OUT)

vcs_always:
	mkdir -p $(ALWAYS_OUT_DIR)
	cd $(ALWAYS_OUT_DIR) && $(VCS) ../alu_always.v ../alu_always_tb.v -full64 -R +v2k -debug_access+all -o simv_always -R

clean:
	rm -rf $(ASSIGN_OUT_DIR) $(ALWAYS_OUT_DIR)
