Update: 2026/03/30

Source:
    >	source /usr/cad/cadence/cshrc
    >	source /usr/cad/synopsys/CIC/vcs.cshrc
    >	source /usr/cad/synopsys/CIC/verdi.cshrc
    >	source /usr/cad/synopsys/CIC/synthesis.cshrc

RTL simulation (under 01_RTL folder):
    >   vcs -f 01_rtl.f -full64 -R +v2k -debug_access+all | tee vcs_sim.log
or
    >   source 01_run
    
--------------------------------------------------------------------------
Files for synthesis:
- .synopsys_dc.setup
- CHIP_syn.tcl

Synthesis command (under 02_SYN folder):
    >   dc_shell -f CHIP_syn.tcl
or
    >   source 02_run

- To reopen the design:
    dc_shell> read_ddc CHIP_syn.ddc
- Close Design Compiler:
    dc_shell> exit
    
--------------------------------------------------------------------------
Post-synthesis simulation:
- Check if you have a SDF file (CHIP_syn.sdf)

- Gate-level simulation (under 03_GATE folder):
    >   vcs -f 03_gate.f +define+SDF -full64 -R +v2k -debug_access+all | tee vcs_sim.log
or
    >   source 03_run

--------------------------------------------------------------------------
Pattern generation:
- Open the python script in ./pattern/pattern_gen.py
- Change the variables in the script
- Run the script, and there will be two new files:
	data.txt
	ans.txt