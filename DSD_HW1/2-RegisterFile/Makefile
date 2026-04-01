IVERILOG := iverilog
VVP := vvp
VCS := vcs

SRC := register_file.v
TB := register_file_tb.v
OUT_DIR := output
OUT := register_file.out

.PHONY: compile sim vcs clean sync_up

compile:
	mkdir -p $(OUT_DIR)
	$(IVERILOG) -o $(OUT) $(SRC) $(TB)

sim: compile
	$(VVP) $(OUT)

vcs:
	mkdir -p $(OUT_DIR)
	cd $(OUT_DIR) && $(VCS) ../register_file.v ../register_file_tb.v -full64 -R +v2k -debug_access+all -o simv_register_file -R

clean:
	rm -rf $(OUT_DIR)

sync_up:
	rsync -avz --exclude='output/' --exclude='*.out' . b12148@cad33.ee.ntu.edu.tw:DSD/HW1/2-RegisterFile/
