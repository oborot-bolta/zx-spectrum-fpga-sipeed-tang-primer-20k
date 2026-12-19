; esxDOS 0.9.0 shared F_READ return ($02DB). AF is still on the stack.
; $1000..$1FFF is temporarily backed by the installer ROM.
        org 0x1000
        jr c,finish
        push bc
        push de
        push hl
        ld a,b
        cp 0x0d
        jr nz,restore
        ld a,c
        cp 0x74
        jr nz,restore
        ld hl,0x2000
        ld de,0x1200
verify:
        ld a,(de)
        cp (hl)
        jr nz,restore
        inc hl
        inc de
        dec bc
        ld a,b
        or c
        jr nz,verify
        ld hl,0x1080
        ld de,0x2da8
        ld bc,246
        ldir
        ld hl,0x1180
        ld de,0x254f
        ld bc,6
        ldir
        ld de,0x25f0
        ld bc,5
        ldir
restore:
        pop hl
        pop de
        pop bc
finish:
        pop af
        jp 0x02f8
