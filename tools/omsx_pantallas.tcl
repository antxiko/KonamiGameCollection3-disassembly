# omsx_pantallas.tcl - cotejo de tools/pantallas.py, sincronizado con el cargador (no con el reloj):
#  - titulo: la primera vez que corre la rutina del estado 1 (OMSX_BP_TITULO: Vol. 2 0xC3EC pulsa_espacio,
#    Vol. 1 0xC205 espera_espacio) con, si hay OMSX_TEXTO, ese byte de VRAM distinto de 0 (el "push space key"
#    del Vol. 2 en 0x3A69): la VRAM (16 KB) y los registros 0-7; y se pulsa ESPACIO
#  - menu: medio segundo despues de que pinta_menu acabe (OMSX_BP_MENU: Vol. 2 0xC69E, Vol. 1 0xC662)
# Velocidad normal. OMSX_DIR: carpeta de salida (titulo.vram/.regs, menu.vram/.regs).
set ::dir $::env(OMSX_DIR)
set ::hecho 0
proc vuelca {nombre} {
    set f [open "$::dir/$nombre.vram" wb]
    puts -nonewline $f [debug read_block VRAM 0 16384]
    close $f
    set f [open "$::dir/$nombre.regs" w]
    for {set r 0} {$r < 8} {incr r} { puts -nonewline $f "[vdpreg $r] " }
    close $f
}
proc listo {} {
    if {![info exists ::env(OMSX_TEXTO)] || $::env(OMSX_TEXTO) eq ""} { return 1 }
    expr {[debug read VRAM $::env(OMSX_TEXTO)] != 0}
}
debug set_bp $::env(OMSX_BP_TITULO) {} {
    if {!$::hecho && [listo]} {
        set ::hecho 1
        vuelca titulo
        keymatrixdown 8 1
        after time 0.3 { keymatrixup 8 1 }
    }
}
debug set_bp $::env(OMSX_BP_MENU) {} {
    after time 0.5 { vuelca menu ; exit }
}
after time 60 { exit }
