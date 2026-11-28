# omsx_titulo_juego.tcl - la pantalla de titulo de un juego del disco (o de su cartucho), para compararlas,
# sincronizado con el programa (no con el reloj):
#  - con OMSX_JUEGO (el numero en el menu del disco): en el titulo del disco (OMSX_BP_TITULO) se pulsa ESPACIO;
#    en la primera vuelta de menu_elige (OMSX_BP_ELIGE) se pone 0xD540 = el juego y se pulsa ESPACIO
#  - cuando el juego acaba de pintar su pantalla (OMSX_BP_FIN), medio segundo despues: la VRAM (OMSX_SALIDA.vram),
#    los registros 0-7 (.regs) y la pantalla (.png, screenshot -raw); OMSX_FIRMA_DIR/OMSX_FIRMA, ver es_el_juego
set ::t 0
set ::m 0
proc captura {} {
    set f [open "$::env(OMSX_SALIDA).vram" wb]
    puts -nonewline $f [debug read_block VRAM 0 16384]
    close $f
    set f [open "$::env(OMSX_SALIDA).regs" w]
    for {set r 0} {$r < 8} {incr r} { puts -nonewline $f "[vdpreg $r] " }
    close $f
    screenshot -raw "$::env(OMSX_SALIDA).png"
    exit
}
if {[info exists ::env(OMSX_JUEGO)] && $::env(OMSX_JUEGO) ne ""} {
    debug set_bp $::env(OMSX_BP_TITULO) {} {
        if {!$::t} { set ::t 1 ; keymatrixdown 8 1 ; after time 0.3 { keymatrixup 8 1 } }
    }
    debug set_bp $::env(OMSX_BP_ELIGE) {} {
        if {!$::m} {
            set ::m 1
            debug write memory 0xD540 $::env(OMSX_JUEGO)
            after time 0.5 { keymatrixdown 8 1 ; after time 0.3 { keymatrixup 8 1 } }
        }
    }
}
# solo si en OMSX_FIRMA_DIR estan los bytes OMSX_FIRMA (que sea el juego y no la ROM del disco, que tambien
# corre por la pagina 1 al arrancar)
proc es_el_juego {} {
    set a $::env(OMSX_FIRMA_DIR)
    foreach {h l} [split $::env(OMSX_FIRMA) ""] {
        if {[debug read memory $a] != [expr 0x$h$l]} { return 0 }
        incr a
    }
    return 1
}
set ::c 0
debug set_bp $::env(OMSX_BP_FIN) {} { if {!$::c && [es_el_juego]} { set ::c 1 ; after time 0.5 captura } }
after time 120 { exit }
