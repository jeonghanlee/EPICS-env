# SPDX-License-Identifier: GPL-2.0-or-later
# Sequencer program startup for the installed iocsh.bash loader.
#
# Runs the program delayDo, which the std module compiles with the sequencer
# compiler into its library, on the database delayDo.db of that module. The
# program writes the name of its state to the record $(P)$(R):state: "idle"
# once every channel is connected, "disable" after $(P)$(R):enable is set to
# 0, and "idle" again after it is set to 1.
#
# The module directive loads std with the modules it depends on, the
# sequencer among them, and sets the macro STD to the installed directory of
# the module.

on error break

module std

epicsEnvSet("P", "$(P=SEQPROG:)")
epicsEnvSet("R", "$(R=delayDo1)")

dbLoadRecords("$(STD)/db/delayDo.db", "P=$(P),R=$(R)")

iocInit()

seq delayDo, "P=$(P),R=$(R)"
