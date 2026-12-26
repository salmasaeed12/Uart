
###################################################################
######################## Project Paths ############################
###################################################################

set PNR_DIR [file dirname [file normalize [info script]]]
set top_module SYS_TOP

set NETLIST [file join $PNR_DIR netlist SYS_TOP_DFT.v]
set LIB_DIR [file join $PNR_DIR std_cells libs]
set LEF_DIR [file join $PNR_DIR std_cells lef]

set FFLIB [file join $LIB_DIR scmetro_tsmc_cl013g_rvt_ff_1p32v_m40c.lib]
set SSLIB [file join $LIB_DIR scmetro_tsmc_cl013g_rvt_ss_1p08v_125c.lib]
set TTLIB [file join $LIB_DIR scmetro_tsmc_cl013g_rvt_tt_1p2v_25c.lib]

set TECH_LEF [file join $LEF_DIR tsmc13fsg_7lm_tech.lef]
set CELL_LEF [file join $LEF_DIR tsmc13_m_macros.lef]
set CAP_TABLE [file join $PNR_DIR std_cells captables tsmc13fsg.capTbl]
set FUNC_SDC [file join $PNR_DIR sdc SYS_TOP_func.sdc]
set MMMC_FILE [file join $PNR_DIR import MMMC.tcl]

###################################################################
######################## Check Input Files ########################
###################################################################

foreach path [list $NETLIST $FFLIB $SSLIB $TTLIB $TECH_LEF  $CELL_LEF $CAP_TABLE $FUNC_SDC $MMMC_FILE] {
    if {![file isfile $path]} {
        error "Missing input file: $path"
    }
}

###################################################################
######################## Design Import ############################
###################################################################

setUIVar rda_Input ui_topcell $top_module
setUIVar rda_Input ui_netlist $NETLIST

setUIVar rda_Input ui_timelib,min $FFLIB
setUIVar rda_Input ui_timelib,max $SSLIB
setUIVar rda_Input ui_timelib $TTLIB

setUIVar rda_Input ui_leffile [list $TECH_LEF $CELL_LEF]
setUIVar rda_Input ui_captbl_file $CAP_TABLE
setUIVar rda_Input ui_timingcon_file $FUNC_SDC

setUIVar rda_Input ui_pwrnet VDD
setUIVar rda_Input ui_gndnet VSS

commitConfig

###################################################################
######################## MMMC Setup ###############################
###################################################################

source $MMMC_FILE

