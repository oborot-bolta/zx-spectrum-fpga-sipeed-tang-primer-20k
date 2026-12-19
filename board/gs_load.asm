; ---------------------------------------------------------------------------
; .gsload [file] -- ZX side of the General Sound BIOS preload (rtl/gs_load.v)
;
;   .gsload                loads GS105B.ROM from the current directory
;   .gsload other.rom      loads any 32 KiB image
;
; The 32 KiB file is streamed through two ports; every byte becomes one write
; to GS page 0 (DDR banks 416..419), which is the read-only BIOS window:
;
;   out ($BF),$51   start   (count = 0, error = 0, GS CPU held in reset)
;   out ($B7),b     next image byte; poll bit 0 of ($B7) after each one
;   out ($BF),$AC   commit  (releases the GS CPU when all 32768 bytes arrived)
;   in  ($B7)       status  {4'ha, bios_ok, err, full, busy}
;
; A short file, a wrong file, an aborted load or a DDR3 fault leaves bios_ok
; clear, so the GS stays in reset instead of running half an image.  The DDR
; copy survives a ZX reset: after a successful load the GS needs no reload.
;
; esxDOS 0.9.0 dot command: loaded at $2000, HL = command-line tail, and the
; RST 8 pointer arguments go in HL (not IX) while a dot command is running.
; ---------------------------------------------------------------------------
CTRL:    equ 0xbf
DATA:    equ 0xb7
; The dot command file is read into $2000..$3CFF (esxDOS 0.9.0 reads at most
; $1D00 bytes, board/esxdos090.hex $0DEB).  $3D00..$3DFF belongs to esxDOS
; itself while the command runs: $3DF9 holds the DivMMC port value that the
; RST 8 dispatcher restores (esxdos090.hex $0149 writes it, $09A1 reads it)
; and $3DFD holds the RET used by its calls.  Writing an image byte over
; $3DF9 makes every later RST 8 restore the wrong bank, so the block buffer
; must stay below $3D00.  The offset between the code and the buffer is
; checked by board/prepare_gs_load.py (BUF - 0x2000 bytes of code allowed).
BUF:    equ 0x3000              ; 512-byte block buffer, inside the dot bank
BLOCK:    equ 512
BLOCKS:    equ 64                  ; 64 * 512 = 32768
SIGLEN:    equ 4

        org 0x2000
start:
        ld a,h
        or l
        jr nz,skip_spaces
        ld hl,defname
        jr copy_name
skip_spaces:
        ld a,(hl)
        cp 0x20
        jr nz,copy_name
        inc hl
        jr skip_spaces
copy_name:
        ld de,BUF
        ld b,31
        xor a
        ld (de),a               ; an empty tail must leave BUF[0] = 0
name_loop:
        ld a,(hl)
        or a
        jr z,name_done
        cp 13
        jr z,name_done
        cp 0x20
        jr z,name_done
        ld (de),a
        inc de
        inc hl
        djnz name_loop
name_done:
        ld a,(BUF)
        or a
        jr nz,name_ok
; Only spaces after the command: fall back to the built-in name.
        ld hl,defname
        ld de,BUF
        ld bc,11                ; "GS105B.ROM" plus the terminator
        ldir
name_ok:
        xor a
        ld (de),a
; --- open the image for reading
        ld a,0x2a                ; current drive
        ld b,1                  ; FA_READ
        ld hl,BUF
        rst 8
        db 0x9a                 ; F_OPEN
        jp c,open_failed        ; esxDOS already put its code in A
        ld (handle),a
; --- start the preload
        ld a,0x51
        out (CTRL),a
        ld a,BLOCKS
        ld (left),a
read_block:
        ld hl,BUF
        ld bc,BLOCK
        ld a,(handle)
        rst 8
        db 0x9d                 ; F_READ, BC = bytes read
        jp c,read_failed
        ld a,b
        cp 2                    ; BLOCK / 256
        jr nz,short_file
        ld a,c
        or a
        jr nz,short_file
; --- the first block must be the 1.05b BIOS ("DI : JP $0148")
        ld a,(left)
        cp BLOCKS
        jr nz,stream
        ld hl,BUF
        ld de,sig
        ld b,SIGLEN
sig_loop:
        ld a,(de)
        cp (hl)
        jr nz,bad_file
        inc hl
        inc de
        djnz sig_loop
; --- 512 bytes to the GS, one at a time, polling the busy flag
stream:
        ld hl,BUF
        ld c,DATA
        ld b,0                  ; 256
half_1:
        ld a,(hl)
        out (c),a
        inc hl
        call wait
        jp c,gs_failed
        djnz half_1
        ld b,0
half_2:
        ld a,(hl)
        out (c),a
        inc hl
        call wait
        jp c,gs_failed
        djnz half_2
        ld hl,left
        dec (hl)
        jr nz,read_block
; An over-long file is accepted on purpose: only the first 32768 bytes are
; streamed and they are already validated (signature + 64 full blocks).  A
; probe read past the end was tried and dropped: it depends on how F_READ
; reports a zero-length read at EOF, and a wrong guess would break the normal
; 32 KiB case on hardware, which no bench here can check.
; --- commit
        ld a,0xac
        out (CTRL),a
        in a,(DATA)
        cp 0xaa
        jr nz,commit_failed
        call close_file         ; the image is committed: a close error here
                                ; cannot undo it, so it is not reported
        ld hl,msg_ok
        call print
        xor a
        ret
; --- helpers ---------------------------------------------------------------
; Returns carry set if the GS reported a rejected write (sticky DDR fault) or
; did not accept the byte at all.  D is free here (the stream loops use HL, BC
; and A), so it carries the poll budget: 256 * ~47 T is ~12 ms at 3.5 MHz,
; far above the few microseconds a 16-byte line write needs.
wait:
        ld d,0
wait_poll:
        in a,(DATA)
        bit 0,a
        jr z,wait_idle
        dec d
        jr nz,wait_poll
        scf                     ; bridge stuck: treat it as a failure
        ret
wait_idle:
        bit 2,a
        jr nz,wait_error
; BIT leaves the carry alone, and the stream loop runs right after a CP
; (block 1's signature test, block 2's counter compare) that can leave it set.
; Clear it explicitly, or every byte after a taken CP would fail.
        or a
        ret
wait_error:
        scf
        ret
close_file:
        ld a,(handle)
        rst 8
        db 0x9b                 ; F_CLOSE
        ret
; RST $10 keeps HL, so the string pointer can stay in it.
print:
        ld a,(hl)
        or a
        ret z
        rst 0x10
        inc hl
        jr print
; --- errors: A = code, carry set; esxDOS prints the matching message ------
read_failed:
        jr fail
short_file:
        ld a,3                  ; statement/file ended early
        jr fail
bad_file:
        ld a,4                  ; wrong file type
        jr fail
gs_failed:
        ld a,6                  ; I/O error
        jr fail
commit_failed:
        ld a,6
        jr fail
open_failed:
        ret
fail:
        ld (errno),a
        call close_file
print_fail:
        ld hl,msg_fail
        call print
        ld a,(errno)
        scf
        ret

defname: defm "GS105B.ROM",0
msg_ok:  defm "GS BIOS 1.05b loaded",13,0
msg_fail: defm "GS BIOS load failed",13,0
sig:     db 0xf3,0xc3,0x48,0x01
left:    db 0
handle:  db 0
errno:   db 0
