# omsx_disco_b.tcl - la pantalla de la 5a entrada del menu del Vol. 1 ("SET DISK B"): espacio en el titulo
# (espera_espacio, 0xC205), y acabado el menu (pinta_menu vuelve en 0xC662) abajo cuatro veces y espacio;
# medio segundo despues de que disco_b acabe (su `ret`, 0xC73F), la VRAM y los registros. Velocidad normal.
set ::dir $::env(OMSX_DIR)
set ::paso 0
proc vuelca {nombre} {
    set f [open "$::dir/$nombre.vram" wb]
    puts -nonewline $f [debug read_block VRAM 0 16384]
    close $f
    set f [open "$::dir/$nombre.regs" w]
    for {set r 0} {$r < 8} {incr r} { puts -nonewline $f "[vdpreg $r] " }
    close $f
}
proc tecla {fila bit cuando} {
    after time $cuando "keymatrixdown $fila $bit"
    after time [expr {$cuando + 0.2}] "keymatrixup $fila $bit"
}
debug set_bp 0xC205 {} { if {$::paso == 0} { set ::paso 1 ; tecla 8 1 0.1 } }
debug set_bp 0xC662 {} {
    if {$::paso == 1} {
        set ::paso 2
        set t 1.0
        for {set i 0} {$i < 4} {incr i} { tecla 8 0x40 $t ; set t [expr {$t + 0.6}] }
        tecla 8 1 [expr {$t + 0.4}]
    }
}
debug set_bp 0xC73F {} { if {$::paso == 2} { set ::paso 3 ; after time 0.5 { vuelca disco_b ; exit } } }
after time 90 { exit }
