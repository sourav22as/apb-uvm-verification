# Waves Utility Script for QuestaSim
# This script provides easy commands to reload and switch between testcases.

onerror {resume}
onbreak {resume}

# Procedure to reload the current dataset
proc r {} {
    set cur [dataset current]
    if {$cur != ""} {
        echo "Reloading dataset: $cur"
        dataset restart $cur
        wave zoom full
    } else {
        echo "No active dataset to reload. Use 'u' to load a test."
    }
}

# Procedure to update to the latest run or a specific test
proc u {{name ""}} {
    if {$name == ""} {
        if {[file exists ".last_test"]} {
            set fp [open ".last_test" r]
            set name [string trim [read $fp]]
            close $fp
        } else {
            echo "Error: No test name provided and .last_test not found."
            return
        }
    }
    
    set wlf_path "./wlfs/$name.wlf"
    if {[file exists $wlf_path]} {
        echo "Updating to dataset: $name"
        
        # 1. Close all existing datasets to prevent mixing old and new data
        foreach ds [dataset list] {
            dataset close $ds
        }
        
        # 2. Open the new dataset
        if {[catch {dataset open $wlf_path} dsn]} {
            echo "Error opening dataset: $dsn"
            return
        }
        
        # 3. Use the dataset name (usually the same as the test name) for adding waves
        set dsn [dataset current]
        
        # Ensure wave window is open and clean
        view wave
        catch {delete wave *}
        
        # 4. Add wave groups using the specific dataset prefix
        add wave -group TB $dsn:/apb_testbench/pclk $dsn:/apb_testbench/presetn $dsn:/apb_testbench/apb_if/*
        add wave -group DUT $dsn:/apb_testbench/DUT/*
        
        wave zoom full
        echo "Successfully updated waves to: $name"
    } else {
        echo "Error: WLF file $wlf_path not found. Make sure you ran the test in batch mode first."
    }
}

echo "*****************************************************"
echo "  Waves Utility Loaded!"
echo "  Commands:"
echo "    r       - Reload current waves (after re-running test)"
echo "    u       - Load latest test (from .last_test)"
echo "    u <name>- Load specific test (e.g., u apb_test_wr)"
echo "*****************************************************"
