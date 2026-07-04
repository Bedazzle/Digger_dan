; =============================================================================
; 65C8-660E play_sfx
; =============================================================================

; --- play_sfx -----------------------------------------------------
; @done
; Beeper sound: play the $FF-terminated list of 3-byte tone records
; at ix (period-x, period-y, repeat count).
play_sfx:
	nop
.next_record:
	ld a,(ix+TONE.p1)
	cp $FF
	ret z
	call play_tone
	inc ix
	inc ix
	inc ix
	jr .next_record

; --- play_tone ----------------------------------------------------
; @done
; One tone record: XOR square wave on the beeper, two interleaved
; period counters give the pitch/timbre.
play_tone:
	ld d,(ix+TONE.p1)
	ld e,(ix+TONE.p2)
	ld c,$00
	ld b,(ix+TONE.len)
.pulse:
	and $F8
	out ($FE),a
	or h
	dec d
	ld a,d
	cp $00
	jr nz,.count2
	ld d,(ix+TONE.p1)
	xor $20
.count2:
	dec e
	ld a,e
	cp $00
	jr nz,.count3
	ld e,(ix+TONE.p2)
	xor $00
	or h
.count3:
	dec c
	ld a,c
	cp $00
	jr nz,.pulse
	djnz .pulse
	ret

; --- exit_to_basic ------------------------------------------------
; @done
; DEAD (unreferenced): restore BASIC's SP and ret - the original
; quit-to-BASIC that no caller uses any more.
exit_to_basic:
	ld sp,(saved_sp)
	ret
