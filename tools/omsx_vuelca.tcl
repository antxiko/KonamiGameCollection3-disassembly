# omsx_vuelca.tcl - la VRAM (16 KB) y los registros 0-7 la vez OMSX_VECES que el Z80 pasa por OMSX_BP,
# sincronizado con el programa y no con el reloj (disco 2 del Vol. 1: KING.USR). Si hay OMSX_TECLAS
# (ver abajo), se pulsan esas teclas. Sale al volcar.
# OMSX_DIR: carpeta de salida; OMSX_NOMBRE: nombre de los ficheros (.vram, .regs y .ram, la RAM de 0x8000).
set ::dir $::env(OMSX_DIR)
set ::n 0
proc vuelca {nombre} {
    set f [open "$::dir/$nombre.vram" wb]
    puts -nonewline $f [debug read_block VRAM 0 16384]
    close $f
    set f [open "$::dir/$nombre.regs" w]
    for {set r 0} {$r < 8} {incr r} { puts -nonewline $f "[vdpreg $r] " }
    close $f
    set f [open "$::dir/$nombre.ram" wb]
    puts -nonewline $f [debug read_block memory 0x8000 0x8000]
    close $f
}
# OMSX_TECLAS: "fila:bit:segundos[:direccion] ...": cada tecla cuenta desde la primera pasada por su direccion
# (sin ella, por OMSX_BP_TECLAS; sin las dos, desde el arranque)
proc pulsa {fila bit seg} {
    after time $seg "keymatrixdown $fila [expr {1 << $bit}]"
    after time [expr {$seg + 0.2}] "keymatrixup $fila [expr {1 << $bit}]"
}
proc toca {i} {
    if {$::hecha($i)} { return }
    set ::hecha($i) 1
    pulsa {*}$::tecla($i)
}
if {[info exists ::env(OMSX_TECLAS)]} {
    set i 0
    foreach t $::env(OMSX_TECLAS) {
        lassign [split $t :] fila bit seg desde
        if {$desde eq "" && [info exists ::env(OMSX_BP_TECLAS)]} { set desde $::env(OMSX_BP_TECLAS) }
        if {$desde eq ""} { pulsa $fila $bit $seg ; continue }
        set ::hecha($i) 0
        set ::tecla($i) [list $fila $bit $seg]
        debug set_bp $desde {} [list toca $i]
        incr i
    }
}
debug set_bp $::env(OMSX_BP) {} {
    incr ::n
    if {$::n == $::env(OMSX_VECES)} { vuelca $::env(OMSX_NOMBRE) ; exit }
}
after time 120 { exit }
