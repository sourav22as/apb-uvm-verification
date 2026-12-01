# Makefile for APB RAM UVM Verification

# Variables
TEST ?= apb_test_wr
UVM_TESTNAME = $(TEST)
LOG_DIR = ./logs
WLF_DIR = ./wlfs
WORK_LIB = work
VOPT_ARGS = +acc +cover=sbectf

# List of tests for regression (read from testfile)
TESTS = $(shell cat testfile)

# Targets
.PHONY: all compile run gui regression clean help view view_cov

help:
	@echo "Usage:"
	@echo "  make compile           - Compile the design and testbench"
	@echo "  make run TEST=<name>   - Run a specific test in batch mode (default: apb_test_wr)"
	@echo "  make gui TEST=<name>   - Run a specific test in GUI mode"
	@echo "  make view TEST=<name>  - Open/Reload waves for a specific test"
	@echo "  make regression        - Run all tests"
	@echo "  make clean             - Remove generated files"

# Create directories if they don't exist
prepare:
	@if [ ! -d $(LOG_DIR) ]; then mkdir -p $(LOG_DIR); fi
	@if [ ! -d $(WLF_DIR) ]; then mkdir -p $(WLF_DIR); fi

compile: prepare
	vlib $(WORK_LIB)
	vlog -sv -cover sbectf ./TB/apb_testbench.sv +incdir+./TB -l compile.txt

run: prepare
	@echo "********* STARTING SIMULATION (BATCH): $(UVM_TESTNAME) *********"
	vsim -batch -quiet -coverage -wlf $(WLF_DIR)/$(UVM_TESTNAME).wlf \
		-do "log -r /*; coverage save -onexit $(LOG_DIR)/$(UVM_TESTNAME).ucdb; run -all; quit -f;" \
		$(WORK_LIB).apb_testbench +UVM_TESTNAME=$(UVM_TESTNAME) \
		-voptargs="$(VOPT_ARGS)" \
		-l $(LOG_DIR)/$(UVM_TESTNAME).log
	@echo "********* END OF SIMULATION (BATCH): $(UVM_TESTNAME) *********"
	@echo "Generating HTML coverage report..."
	vcover report -html -htmldir $(LOG_DIR)/$(UVM_TESTNAME)_cov_html $(LOG_DIR)/$(UVM_TESTNAME).ucdb
	@echo "Generating Text coverage report..."
	vcover report -file $(LOG_DIR)/$(UVM_TESTNAME)_cov.txt -details -all $(LOG_DIR)/$(UVM_TESTNAME).ucdb

gui: prepare
	@echo "********* STARTING SIMULATION (GUI): $(UVM_TESTNAME) *********"
	vsim -gui -coverage $(WORK_LIB).apb_testbench +UVM_TESTNAME=$(UVM_TESTNAME) \
		-voptargs="$(VOPT_ARGS)" \
		-do "log -r /*; add wave -r /*; coverage save -onexit $(LOG_DIR)/$(UVM_TESTNAME).ucdb; run -all;" \
		-l $(LOG_DIR)/$(UVM_TESTNAME).log

view:
	@echo "********* OPENING WAVES: $(UVM_TESTNAME) *********"
	vsim -view $(WLF_DIR)/$(UVM_TESTNAME).wlf -do "do waves.do; u $(UVM_TESTNAME)"

regression: compile
	@echo "Starting Regression..."
	@for t in $(TESTS); do \
		echo "Running test: $$t"; \
		vsim -batch -quiet -coverage -do "coverage save -onexit $(LOG_DIR)/$$t.ucdb; run -all; quit -f;" \
			$(WORK_LIB).apb_testbench +UVM_TESTNAME=$$t \
			-voptargs="$(VOPT_ARGS)" \
			-l $(LOG_DIR)/$$t.log; \
	done
	@echo "Merging coverage databases..."
	rm -f $(LOG_DIR)/regression.ucdb
	vcover merge $(LOG_DIR)/regression.ucdb $(LOG_DIR)/apb_*.ucdb
	@echo "Generating HTML coverage report..."
	vcover report -html -htmldir $(LOG_DIR)/coverage_report $(LOG_DIR)/regression.ucdb
	@echo "Generating Text coverage report..."
	vcover report -file $(LOG_DIR)/coverage_report.txt -details -all $(LOG_DIR)/regression.ucdb
	@echo "Regression Finished. Reports generated at: $(LOG_DIR)/coverage_report (HTML) and $(LOG_DIR)/coverage_report.txt (Text)"

view_cov:
	@echo "********* OPENING MERGED COVERAGE IN QUESTASIM GUI *********"
	vsim -viewcov $(LOG_DIR)/regression.ucdb

clean:
	rm -rf $(WORK_LIB) $(LOG_DIR) $(VCD_DIR) compile.txt transcript vsim.wlf
