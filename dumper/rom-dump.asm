; ============================================================================
; ROM copy routine of rom-dump.bas -- Sharp PC-1500 / PC-1500A
;
; Copies whole pages of ME0 or ME1 to RAM, with PV and PU as asked,
; and returns the 16-bit sum of the bytes. rom-dump.bas holds these bytes in
; its DATA lines and POKEs them into free RAM: the routine runs at any address
; (relative branches only) and has no variables of its own.
;
; rom-dump-check.sh compares the DATA lines with this source.
;
; Call:  CALL address,N   N := sum mod 65536 (as a signed 16-bit number)
; The caller POKEs the operands marked "+n" first.
;
; Interrupts are off during the copy: the system ROM's interrupt handler sets
; PV from its own copy at 79D0 when it returns.
; ============================================================================

        .cpu    lh5801
        .machine pc1500
        .org    0x4000          ; any address will do

SUM     = 0x7A00                ; 2 bytes, high first: AR-X, free during a CALL

COPY:
        rie
        rpv                     ; +2   B8 = PV 0, A8 = PV 1
        rpu                     ; +3   E3 = PU 0, E1 = PU 1
        ldi     xh,0x80         ; +5   first page of the source
        ldi     xl,0x00
        ldi     yh,0x41         ; +9   first page of the buffer
        ldi     yl,0x00
        ldi     uh,0x20         ; +13  number of pages
        ldi     a,0x00
        sta     (SUM)
        sta     (SUM+1)
PAGE:
        ldi     ul,0xFF         ; 256 bytes
BYTE:
        nop                     ; +24  38 = ME0, FD = ME1: lda (x) becomes lda #(x)
        lda     (x)
        inc     x
        sin     y
        rec
        adc     (SUM+1)
        sta     (SUM+1)
        bcr     NO_CARRY
        lda     (SUM)
        inc     a
        sta     (SUM)
NO_CARRY:
        lop     ul,BYTE
        dec     uh
        bzr     PAGE

        rpu
        vmj     0xA0            ; PV as the system ROM wants it (79D0 b0)
        sie
        lda     (SUM)
        sta     xh
        lda     (SUM+1)
        sta     xl
        sec                     ; X-Reg goes into the CALL's variable
        rtn
