; esxDOS 0.9.0 NMI.SYS, above the display scratch area $2D6C..$2DA7.
        org 0x2da8
        jp enter_disk
        jp attach
enter_disk:
        dec a
        jr z,trd
        dec a
        jp z,0x25ae
        jp 0x2555
trd:
        inc hl
        ld a,1
        jr mount
attach:
        cp 6
        jp c,0x23a9
        jp nz,0x25f5
        ld a,d
        cp 4
        ld a,6
        jp nz,0x25f5
        xor a
mount:
        ld (launch),a
        ld a,0x51
        out (0xf3),a
        in a,(0xf3)
        cp 0xa4
        jp nz,error
        ld a,42
        ld b,1
        rst 8
        db 0x9a
        jp c,error
        ld (handle),a
        ld de,1280
block:
        push de
        ld hl,0x4000
        ld bc,512
        ld a,(handle)
        rst 8
        db 0x9d
        pop de
        jp c,fail
        ld a,b
        cp 2
        jp nz,fail
        ld a,c
        or a
        jp nz,fail
        ld hl,0x4000
        ld c,0xf7
rowloop:
        ld b,16
        otir
        ld b,0
poll:
        in a,(0xf3)
        bit 0,a
        jr z,check
        djnz poll
        jr fail
check:
        and 0xfd
        cp 0xa4
        jr nz,fail
        bit 1,h
        jr z,rowloop
        dec de
        ld a,d
        or e
        jr nz,block
        ld hl,0x4000
        ld bc,1
        ld a,(handle)
        rst 8
        db 0x9d
        jr c,fail
        ld a,b
        or c
        jr nz,fail
        call closefile
        jr c,error
        ld a,0xac
        out (0xf3),a
        in a,(0xf3)
        cp 0xaa
        jr nz,error
        ld a,(launch)
        or a
        jr z,resume
; Return through the original NMI epilogue, leaving BASIC's PC on stack.
; 128 editor should first switch to BASIC 48. Never alter a game's stack on A.
        ld a,(0x3aad)
        and 16
        jr z,resume
        ld hl,(0x3aa6)
; esxDOS $35A6 adjusts SP by +2 for type 2, then undoes it at $35C3.
        ld a,(0x3aaa)
        cp 2
        jr nz,stack_ok
        dec hl
        dec hl
stack_ok:
        ld a,h
        cp 0x61
        jr c,resume
        dec hl
        ld (hl),0x3d
        dec hl
        ld (hl),0
; First M1 after DivMMC exit must be outside $3Dxx. Both BASIC ROMs
; have RET at $0052. This clears the latched automap before $3D00.
        dec hl
        ld (hl),0
        dec hl
        ld (hl),0x52
        ld a,(0x3aaa)
        cp 2
        jr nz,save_sp
        inc hl
        inc hl
save_sp:
        ld (0x3aa6),hl
resume:
        ret
closefile:
        ld a,(handle)
        rst 8
        db 0x9b
        ret
fail:
        call closefile
error:
        xor a
        out (0xf3),a
        call 0x2aaf
        ld a,1
        ld (0x2bc7),a
        ld (0x2bc8),a
        pop hl
        jp 0x200e
launch: db 0
handle: db 0
