# omsx_scc.tcl - cotejo de tools/musica.py con openMSX y el cartucho SCC+ (-ext scc+):
# en el menu del disco se elige el juego (SCC_ABAJO veces abajo y ESPACIO) y, ya en el juego,
# se apunta en orden, durante SCC_SEG segundos: "I" la entrada 0x4000 de la imagen SCC, "F" cada
# cuadro del motor (call 0x4006 del gancho), "P n" cada peticion (call 0x4003/0x4009 con A = n), y
# "W reg valor" cada escritura en los registros del SCC (0xB800-0xB8AF) hecha DENTRO de esas
# llamadas (las direcciones de vuelta del gancho las cierran: SCC_VUELTAS), con la seleccion de
# ranuras (puerto 0xA8) del momento: coteja_scc.py se queda con las de la seleccion del ultimo suceso (I, F, P, Q).
set ::dir $::env(OMSX_DIR)
set ::log [open "$::dir/scc.txt" w]
set ::dentro 0
set ::paso 0
proc tecla {fila bit cuando} {
    after time $cuando "keymatrixdown $fila $bit"
    after time [expr {$cuando + 0.2}] "keymatrixup $fila $bit"
}
# el titulo y el menu de cada disco: OMSX_BP_TITULO (Vol. 2 0xC3EC, Vol. 1 0xC205), OMSX_TEXTO (Vol. 2 0x3A69;
# "-" si el titulo no tiene texto: una variable de entorno vacia, PowerShell la borra) y OMSX_BP_MENU (la vuelta de pinta_menu: Vol. 2 0xC69E, Vol. 1 0xC662)
proc var {n d} { if {[info exists ::env($n)] && $::env($n) ne ""} { return $::env($n) } ; return $d }
set ::bp_titulo [var OMSX_BP_TITULO 0xC3EC]
set ::texto [expr {[info exists ::env(OMSX_TEXTO)] ? $::env(OMSX_TEXTO) : "0x3A69"}]
set ::bp_menu [var OMSX_BP_MENU 0xC69E]
debug set_bp $::bp_titulo {} {
    if {$::paso == 0 && ($::texto eq "" || $::texto eq "-" || [debug read VRAM $::texto] != 0)} { set ::paso 1 ; tecla 8 1 0.1 }
}
debug set_bp $::bp_menu {} {
    if {$::paso == 1} {
        set ::paso 2
        set t 1.0
        for {set i 0} {$i < $::env(SCC_ABAJO)} {incr i} { tecla 8 0x40 $t ; set t [expr {$t + 0.6}] }
        tecla 8 1 [expr {$t + 0.4}]
        after time [expr {$t + 0.4 + $::env(SCC_SEG)}] { close $::log ; exit }
    }
}
debug set_bp 0x4000 {} { if {$::paso == 2} { puts $::log "I [format %02X [debug read ioports 0xA8]]" ; set ::dentro 1 } }
set ::motor ""
# SCC_MOTOR: las ranuras (0xA8) de la imagen SCC, si se saben (Hyper Sports 2 tiene codigo propio en 0x4003-0x4009)
if {[info exists ::env(SCC_MOTOR)]} { set ::motor [expr {$::env(SCC_MOTOR)}] }
debug set_bp 0x4006 {} { if {$::paso == 2} { if {![info exists ::env(SCC_MOTOR)]} { set ::motor [debug read ioports 0xA8] } ; puts $::log "F [format %02X [debug read ioports 0xA8]]" ; set ::dentro 1 } }
# SCC_FUERZA (a 0x4003) o SCC_FUERZA9 (a 0x4009): la primera peticion con las ranuras del motor (las del
# ultimo cuadro "F"; las otras llamadas a esas direcciones son codigo del juego en su RAM) se cambia por ese numero (una musica), para cotejar el motor
set ::forzado 0
debug set_bp 0x4003 {} {
    if {$::paso == 2} {
        if {!$::forzado && [info exists ::env(SCC_FUERZA)] && [debug read ioports 0xA8] == $::motor} { reg A $::env(SCC_FUERZA) ; set ::forzado 1 }
        puts $::log "P [reg A] [format %02X [debug read ioports 0xA8]]" ; set ::dentro 1
    }
}

debug set_bp 0x4009 {} {
    if {$::paso == 2} {
        if {!$::forzado && [info exists ::env(SCC_FUERZA9)] && [debug read ioports 0xA8] == $::motor} { reg A $::env(SCC_FUERZA9) ; set ::forzado 1 }
        puts $::log "Q [reg A] [format %02X [debug read ioports 0xA8]]" ; set ::dentro 1
    }
}
foreach v $::env(SCC_VUELTAS) {
    debug set_bp $v {} { set ::dentro 0 }
}
debug set_watchpoint write_mem {0xB800 0xB8AF} {} {
    if {$::dentro} { puts $::log "W [format %02X [expr {$::wp_last_address - 0xB800}]] [format %02X $::wp_last_value] [format %02X [debug read ioports 0xA8]]" }
}
after time 200 { close $::log ; exit }
