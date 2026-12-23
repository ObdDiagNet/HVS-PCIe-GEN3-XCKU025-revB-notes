# -----------------------------------------------------------------------------
# qc.tcl - QSFP control-pin tester (v2), Vivado Hardware Manager helpers.
#   source d:/FPGA/xcku025/qsfp_ctl/scripts/qc.tcl
#   qc_program                 ;# load out/qsfp_ctl.bit (+ .ltx)
#   qc_levels                  ;# level of every QSFP pin
#   qc_rd 0                    ;# read one module register (retried), -1 on failure
#   qc_dump 0 16               ;# hex dump of registers
#   qc_info                    ;# identifier, vendor, part number, power class
#   qc_intl_test               ;# clear the flags: does AF8 follow the IntL bit?
#   qc_reset_test              ;# pulse AH12 / AE8 / AH13 low: does the module reset?
#   qc_modsel_test             ;# drive AK12 high: does the module stop answering?
#   qc_low AH12                ;# hold candidates low by hand; qc_low = release all
#   qc_ak12_high 1             ;# drive AK12 high by hand; 0 = release
#
# Pins: SCL AE10, SDA AD10, IntL AF8, ModPrsL AF9 (known)
#       candidates 0 AE8, 1 AH12, 2 AH13, 3 AK12
# Only AK12 can ever be driven high, and only by qc_modsel_test / qc_ak12_high.
# The I2C side only reads registers; it never writes module settings.
# -----------------------------------------------------------------------------
set ::qc_root  [file normalize [file join [file dirname [info script]] ..]]
set ::qc_cands {AE8 AH12 AH13 AK12}
set ::qc_lvl_names {SCL SDA IntL ModPrsL AE8 AH12 AH13 AK12}

proc qc__vio {} { lindex [get_hw_vios -of_objects [current_hw_device]] 0 }

# find a VIO probe by its net name (last path segment, exact)
proc qc__probe {name} {
    foreach pr [get_hw_probes -of_objects [qc__vio]] {
        if {[lindex [split $pr /] end] eq $name} { return $pr }
    }
    error "probe $name not found: [get_hw_probes -of_objects [qc__vio]]"
}

proc qc__in {name} {
    set pr [qc__probe $name]
    set_property INPUT_VALUE_RADIX HEX $pr
    return [expr {"0x[get_property INPUT_VALUE $pr]"}]
}

proc qc__out {name value} {
    set pr [qc__probe $name]
    set_property OUTPUT_VALUE_RADIX UNSIGNED $pr
    set_property OUTPUT_VALUE $value $pr
    commit_hw_vio [qc__vio]
}

proc qc__mask {pins} {
    set m 0
    foreach p $pins {
        set i [lsearch -exact $::qc_cands $p]
        if {$i < 0} { error "$p is not a candidate ($::qc_cands)" }
        set m [expr {$m | (1 << $i)}]
    }
    return $m
}

# level of one named pin (SCL SDA IntL ModPrsL AE8 AH12 AH13 AK12)
proc qc__lvl {name} {
    refresh_hw_vio [qc__vio]
    set i [lsearch -exact $::qc_lvl_names $name]
    expr {([qc__in qc_levels] >> $i) & 1}
}

proc qc__ms {} { clock milliseconds }

# ---- setup ------------------------------------------------------------------
proc qc_program {} {
    open_hw_manager -quiet
    if {[llength [get_hw_servers -quiet]] == 0} { connect_hw_server }
    catch {open_hw_target}
    set dev [lindex [get_hw_devices xcku025*] 0]
    current_hw_device $dev
    set_property PROGRAM.FILE $::qc_root/out/qsfp_ctl.bit $dev
    set_property PROBES.FILE  $::qc_root/out/qsfp_ctl.ltx $dev
    program_hw_devices $dev
    refresh_hw_device $dev
    qc__out cand_low 0
    qc__out ak12_high 0
    qc__out rd_start_vio 0
    qc__out dev_addr 80        ;# 0x50
    puts "qsfp_ctl loaded"
    qc_levels
}

proc qc_levels {} {
    refresh_hw_vio [qc__vio]
    set v [qc__in qc_levels]
    for {set i 0} {$i < 8} {incr i} {
        puts [format "  %-8s %d" [lindex $::qc_lvl_names $i] [expr {($v >> $i) & 1}]]
    }
}

proc qc_low {args} {
    qc__out cand_low [qc__mask $args]
    puts "held low: [expr {[llength $args] ? $args : {none}}]"
}

proc qc_ak12_high {on} {
    qc__out ak12_high [expr {$on ? 1 : 0}]
    puts "AK12 [expr {$on ? {driven high} : {released}}]"
}

# ---- I2C reads --------------------------------------------------------------
# One read attempt. Returns the byte, or -1 (NACK / bus error / timeout).
proc qc__rd1 {off} {
    set vio [qc__vio]
    qc__out reg_offset $off
    refresh_hw_vio $vio
    set n0 [expr {[qc__in qc_status] & 0xFF}]
    qc__out rd_start_vio 1
    qc__out rd_start_vio 0
    set t0 [qc__ms]
    while {[qc__ms] - $t0 < 500} {
        refresh_hw_vio $vio
        set st [qc__in qc_status]
        if {($st & 0xFF) != $n0 && !(($st >> 8) & 1)} {
            if {($st >> 11) & 1} { return [qc__in rd_data] }
            return -1
        }
    }
    return -1
}

# Read a register, up to `tries` attempts. Returns the byte or -1.
proc qc_rd {off {tries 3}} {
    for {set t 0} {$t < $tries} {incr t} {
        set v [qc__rd1 $off]
        if {$v >= 0} { return $v }
    }
    return -1
}

# Does the module answer at all? (byte 0, a few attempts) -> 1/0
proc qc__alive {{tries 3}} { expr {[qc_rd 0 $tries] >= 0} }

proc qc_dump {off n} {
    set line ""
    for {set a $off} {$a < $off + $n} {incr a} {
        if {($a - $off) % 16 == 0} {
            if {$line ne ""} { puts $line }
            set line [format "  %3d:" $a]
        }
        set v [qc_rd $a]
        append line [expr {$v < 0 ? " --" : [format " %02X" $v]}]
    }
    puts $line
}

proc qc__str {off n} {
    set s ""
    for {set a $off} {$a < $off + $n} {incr a} {
        set v [qc_rd $a]
        if {$v < 0} { append s "?" } elseif {$v >= 32 && $v < 127} { append s [format %c $v] } else { append s "." }
    }
    string trimright $s
}

proc qc_info {} {
    set id [qc_rd 0]
    if {$id < 0} { puts "no answer from the module at 0x50"; return }
    set idname [dict create 3 "SFP/SFP+ (QSA?)" 12 "QSFP" 13 "QSFP+" 17 "QSFP28"]
    puts [format "  identifier   0x%02X %s" $id [expr {[dict exists $idname $id] ? [dict get $idname $id] : ""}]]
    if {$id == 3} { puts "  (SFP map: use qc_dump; the rest below is QSFP-only)"; return }
    set b2 [qc_rd 2]
    puts [format "  status b2    0x%02X  Data_Not_Ready=%d IntL_bit=%d" $b2 [expr {$b2 & 1}] [expr {($b2 >> 1) & 1}]]
    set pc [qc_rd 129]
    puts [format "  ext id b129  0x%02X  power class %d" $pc [expr {(($pc >> 6) & 3) + 1}]]
    puts "  vendor       [qc__str 148 16]"
    puts "  part number  [qc__str 168 16]"
    puts "  revision     [qc__str 184 2]"
    puts "  serial       [qc__str 196 16]"
    puts "  IntL pin     [qc__lvl IntL]  (AF8, 0 = asserted)"
}

# Read all latched flag bytes (3..21), which clears them. Returns {offset value}
# pairs for every non-zero byte.
proc qc_clear_flags {} {
    set nz {}
    for {set a 3} {$a <= 21} {incr a} {
        set v [qc_rd $a]
        if {$v != 0} { lappend nz $a [format 0x%02X [expr {$v & 0xFF}]] }
    }
    return $nz
}

# ---- tests ------------------------------------------------------------------
# IntL: the module's own copy of its IntL output is byte 2 bit 1. Reading the
# latched flags (bytes 3..21) should release IntL, so AF8 should go to 1 and
# agree with that bit.
proc qc_intl_test {} {
    set b2 [qc_rd 2]
    puts "before: AF8=[qc__lvl IntL]  b2.IntL=[expr {($b2 >> 1) & 1}]  (b2=[format 0x%02X $b2])"
    for {set r 1} {$r <= 3} {incr r} {
        set nz [qc_clear_flags]
        after 50
        set b2 [qc_rd 2]
        set pin [qc__lvl IntL]
        set bit [expr {($b2 >> 1) & 1}]
        puts "clear $r: flags set were {$nz}  ->  AF8=$pin  b2.IntL=$bit"
        if {$pin == 1} { break }
    }
    if {$pin == 1 && $bit == 1} {
        puts "RESULT: IntL = AF8 confirmed (released when the flags were read, matches byte 2)"
    } elseif {[llength $nz] > 0} {
        puts "RESULT: inconclusive - flags {$nz} re-latch after every read, so IntL stays asserted"
    } else {
        puts "RESULT: no flags pending but AF8 stays low: AF8 may not be IntL"
    }
}

# ResetL: pull each candidate low for hold_ms, release, then watch for the
# module re-initializing:
#   - no I2C answer while held low
#   - Data_Not_Ready (byte 2 bit 0) set just after release
#   - IntL (AF8) asserted again after we cleared it
#   - init-complete flag (byte 6 bit 0) or other latched flags set again
proc qc_reset_test {{pins {AH12 AE8 AH13}} {hold_ms 200}} {
    foreach p $pins {
        if {$p eq "AK12"} { puts "AK12 skipped (board pull-down: already low all the time)"; continue }
        puts "---- $p ----"
        qc__out cand_low 0
        qc_clear_flags
        qc_clear_flags
        set intl0 [qc__lvl IntL]
        qc__out cand_low [qc__mask $p]
        set t0 [qc__ms]
        set ans_held [qc__alive 2]
        while {[qc__ms] - $t0 < $hold_ms} { after 10 }
        qc__out cand_low 0
        set t1 [qc__ms]
        # watch for up to 3 s
        set dnr 0; set intl_drop 0; set back_ms -1
        while {[qc__ms] - $t1 < 3000} {
            set b2 [qc__rd1 2]
            if {$b2 >= 0} {
                if {$back_ms < 0} { set back_ms [expr {[qc__ms] - $t1}] }
                if {$b2 & 1} { set dnr 1 }
            }
            if {[qc__lvl IntL] == 0} { set intl_drop 1 }
            if {$back_ms >= 0 && !$dnr && [qc__ms] - $t1 > 1000} { break }
        }
        set b6 [qc_rd 6]
        set nz [qc_clear_flags]
        puts "  IntL before pulse     : $intl0"
        puts "  answers while held low: [expr {$ans_held ? {yes} : {NO}}]"
        puts "  first answer after    : [expr {$back_ms < 0 ? {never (3 s)} : "$back_ms ms"}]"
        puts "  Data_Not_Ready seen   : [expr {$dnr ? {YES} : {no}}]"
        puts "  IntL dropped          : [expr {($intl0 == 1 && $intl_drop) ? {YES} : ($intl0 == 1 ? {no} : {n/a (was low before)})}]"
        puts "  byte 6 / flags after  : [format 0x%02X [expr {$b6 & 0xFF}]] / {$nz}"
        set score [expr {!$ans_held + $dnr + ($intl0 == 1 && $intl_drop) + (($b6 & 1) && $b6 > 0) + ([llength $nz] > 0)}]
        puts "  -> $score/5 reset signs[expr {$score >= 2 ? "   <== $p looks like ResetL" : ""}]"
    }
    qc_low
}

# ModSelL: the module ignores I2C while ModSelL is high. AK12 has a board
# pull-down (module always selected); drive it high and see if reads stop.
proc qc_modsel_test {{n 5}} {
    qc_low
    qc_ak12_high 0
    set ok0 0; for {set i 0} {$i < $n} {incr i} { incr ok0 [expr {[qc__rd1 0] >= 0}] }
    qc_ak12_high 1
    after 10
    set lvl [qc__lvl AK12]
    set ok1 0; for {set i 0} {$i < $n} {incr i} { incr ok1 [expr {[qc__rd1 0] >= 0}] }
    qc_ak12_high 0
    after 10
    set ok2 0; for {set i 0} {$i < $n} {incr i} { incr ok2 [expr {[qc__rd1 0] >= 0}] }
    puts "AK12 released    : $ok0/$n reads answered"
    puts "AK12 driven high : $ok1/$n reads answered  (AK12 read back $lvl)"
    puts "AK12 released    : $ok2/$n reads answered"
    if {$lvl == 0} {
        puts "RESULT: AK12 did not go high; something holds it low. Not tested."
    } elseif {$ok0 == $n && $ok1 == 0 && $ok2 == $n} {
        puts "RESULT: ModSelL = AK12 confirmed"
    } elseif {$ok1 == $n} {
        puts "RESULT: module still answers with AK12 high: AK12 is not ModSelL"
    } else {
        puts "RESULT: unclear, run again"
    }
}

# ---- LPMode -----------------------------------------------------------------
# 16-bit big-endian register pair, -1 if either read fails
proc qc__rd16 {off} {
    set h [qc_rd $off]; set l [qc_rd [expr {$off + 1}]]
    expr {($h < 0 || $l < 0) ? -1 : ($h << 8) | $l}
}

# One line of module monitors: temperature, Vcc, TX bias and TX power per lane
proc qc_mon {{label ""}} {
    set t [qc__rd16 22]; if {$t >= 0x8000} { incr t -0x10000 }
    set v [qc__rd16 26]
    set s [format "%-22s T=%5.1fC Vcc=%.3fV  bias mA:" $label [expr {$t / 256.0}] [expr {$v / 10000.0}]]
    for {set l 0} {$l < 4} {incr l} { append s [format " %5.2f" [expr {[qc__rd16 [expr {42 + 2*$l}]] * 0.002}]] }
    append s "  txpwr mW:"
    for {set l 0} {$l < 4} {incr l} { append s [format " %5.3f" [expr {[qc__rd16 [expr {50 + 2*$l}]] * 0.0001}]] }
    puts $s
    return [qc__rd16 42]
}

# LPMode: the module turns its lasers off (TX bias ~0) in low-power mode.
# AH13 has a board pull-up (module in low power now if it is LPMode): pull it low.
# AK12 has a board pull-down (full power now if it is LPMode): drive it high.
proc qc_lpmode_test {{settle_ms 3000}} {
    qc__out cand_low 0
    qc__out ak12_high 0
    after $settle_ms
    set b0 [qc_mon "baseline"]
    qc__out cand_low [qc__mask AH13]
    after $settle_ms
    set b1 [qc_mon "AH13 pulled low"]
    qc__out cand_low 0
    after $settle_ms
    qc_mon "AH13 released"
    qc__out ak12_high 1
    after $settle_ms
    set b2 [qc_mon "AK12 driven high"]
    qc__out ak12_high 0
    after $settle_ms
    qc_mon "AK12 released"
    if {$b0 < 0 || $b1 < 0 || $b2 < 0} { puts "RESULT: monitor reads failed, run again"; return }
    set th [expr {max(50, $b0 / 4)}]
    if {$b1 - $b0 > $th} {
        puts "RESULT: TX bias rose with AH13 low -> LPMode = AH13"
    } elseif {$b0 - $b2 > $th} {
        puts "RESULT: TX bias fell with AK12 high -> LPMode = AK12"
    } else {
        puts "RESULT: no change - this module ignores LPMode (power class 1); needs a higher-power module"
    }
}
