
** !! WARNING CHANGE THE FOLLOWING ADDRESS BEFORE RUNNING !! **
** 1.0 MEG = $0d8000
** 2.5 MEG = $258000
** 4.0 MEG = $3d8000
** THESE VALUES ARE THE HIGHEST, PREFERABLY LOWER AT A $8000 ADDRESS

base_adr equ $003d8000

              ; PART 'Constants'
screen_size equ 200*160
system equ 1

              ; PATH /Users/thomas/Projects/Atari/Megademo/Credits.ssd

              if system
              ; DEFAULT 1
              ; OUTPUT 'D:\CREDITS.PRG'
              else
              ; DEFAULT 2
              ; OUTPUT 'D:\CREDITS.SYN'
              endif
              ; ENDPART

              text
base: ; >PART

              if system
                bsr     go_super
                move    #$2700,sr
                lea     stack,sp
                bsr     clear_bss
                bsr     save_regs
                bsr     clear_regs
                bsr     flush_keyboard
                bsr     main
                bsr     clear_regs
                bsr     rest_regs
                bsr     flush_keyboard
                bra     go_user

;----------------------------------------------------------;
go_super:       clr.l   -(sp)
                move.w  #32,-(sp)
                trap    #1
                addq.l  #6,sp
                move.l  d0,go_user2+2
                move    usp,a0
                move.l  a0,go_user+2
                rts
;----------------------------------------------------------;
go_user:        lea     $12345678,a0
                move    a0,usp
go_user2:       pea     0
                move.w  #32,-(sp)
                trap    #1
                addq.l  #6,sp
                clr.w   -(sp)
                trap    #1
;----------------------------------------------------------;
save_regs:      lea     store_screen,a0
                move.l  $ffff8200.w,(a0)+
                move.b  $ffff820a.w,(a0)+
                move.b  $ffff8260.w,(a0)+
                movem.l $ffff8240.w,d0-d7
                movem.l d0-d7,(a0)

                lea     store_mfp,a0
                lea     $fffffa00.w,a1
                movep.w $0007(a1),d0
                movep.l $0013(a1),d1
                movep.l $001b(a1),d2
                move.w  d0,(a0)+
                move.l  d1,(a0)+
                move.l  d2,(a0)+
                move.l  $00000068.w,(a0)+
                move.l  $00000070.w,(a0)+
                move.l  $00000110.w,(a0)+
                move.l  $00000114.w,(a0)+
                move.l  $00000118.w,(a0)+
                move.l  $00000120.w,(a0)+
                move.l  $00000134.w,(a0)+

                rts
;----------------------------------------------------------;
rest_regs:      lea     store_screen,a0
                stop    #$2300
                move.l  (a0)+,$ffff8200.w
                move.b  (a0)+,$ffff820a.w
                move.b  (a0)+,$ffff8260.w
                stop    #$2300
                movem.l (a0),d0-d7
                movem.l d0-d7,$ffff8240.w

                move    #$2700,sr
                lea     store_mfp,a0
                lea     $fffffa00.w,a1
                move.w  (a0)+,d0
                move.l  (a0)+,d1
                move.l  (a0)+,d2
                movep.w d0,$0007(a1)
                movep.l d1,$0013(a1)
                movep.l d2,$001b(a1)
                move.l  (a0)+,$00000068.w
                move.l  (a0)+,$00000070.w
                move.l  (a0)+,$00000110.w
                move.l  (a0)+,$00000114.w
                move.l  (a0)+,$00000118.w
                move.l  (a0)+,$00000120.w
                move.l  (a0)+,$00000134.w
                move    #$2300,sr

                move.l  #$0700ff00,$ffff8800.w
                rts
;----------------------------------------------------------;
clear_regs:     move    #$2700,sr
                lea     $fffffa00.w,a0
                lea     rte_rout,a1
                moveq   #0,d0
                movep.w d0,$0007(a0)
                movep.l d0,$0013(a0)
                movep.l d0,$001b(a0)
                move.b  #$40,$0017(a0)
                move.l  a1,$00000068.w
                move.l  a1,$00000070.w
                move.l  a1,$00000110.w
                move.l  a1,$00000114.w
                move.l  a1,$00000118.w
                move.l  a1,$00000120.w
                move.l  a1,$00000134.w

                move.l  #$08080000,$ffff8800.w
                move.l  #$09090000,$ffff8800.w
                move.l  #$0a0a0000,$ffff8800.w

                rts
rte_rout:       rte
;----------------------------------------------------------;
              else

                move.l  (sp),return_adr
                lea     stack,sp
                lea     stack2,a0
                move    a0,usp
                bsr.s   clear_bss
                bsr.s   flush_keyboard
                bsr     main
exit2:          move    #$2700,sr
                movea.l return_adr(pc),a0
                jmp     (a0)

return_adr:   DS.L 1

              endif
;----------------------------------------------------------;
flush_keyboard:
                btst    #0,$fffffc00.w
                beq.s   no_flush
                move.b  $fffffc02.w,d0
                bra.s   flush_keyboard
no_flush:       rts
;----------------------------------------------------------;

clear_bss:      lea     start_bss,a0
                move.l  #end_bss-start_bss-1,d0
                bsr     clear_it
                lea     base_adr,a0
                move.l  #$00028000-1,d0
clear_it:       move.w  d0,d1
                lsr.l   #4,d0
                subq.w  #1,d0
                moveq   #0,d2
cbss:           move.l  d2,(a0)+
                move.l  d2,(a0)+
                move.l  d2,(a0)+
                move.l  d2,(a0)+
                dbra    d0,cbss
                and.w   #$000f,d1
                subq.w  #1,d1
cbss2:          move.b  d2,(a0)+
                dbra    d1,cbss2
                rts

              ; ENDPART

              ; >PART 'textje'
              DC.B "Welcome to the credits screen. Some technical info: "
              DC.B " plasma bobs by B.A.T -> realtime double sinus on both x & y. "
              DC.B "-> 120 4*4 4-plane with backerasing, 240 without ! "
              DC.B "-> 40 16*16 4-plane backerasing, 80 without ! "
              DC.B "These are the FASTEST shaded bobs on the ST, both on algoritmic and code level. "
              DC.B "It's a complete clockcycle fuck. "
              DC.B " If you can ever optimize the plasma bob routines, I will "
              DC.B "treat you on McDonald's or Burger King dinner. "
              DC.B " 80 16*8 14 color shaded sprites by Relayer are not optimised fully like "
              DC.B "the plasma bobs. The idea for this routine is brilliant, it "
              DC.B "was concieved a long long time ago and it's still great. "
              DC.B "And it's so fucking easy, probably so easy nobody (except Relayer) ever thought about it. "
              DC.B "The original routines were slow, but showed the idea behind it. "
              DC.B "They took all CPU-time, so I had to optimize it a little to get it "
              DC.B "running with the music and rest of the code. I optimized the algoritmic level fully and "
              DC.B "some of the code, but that still needs a little work. "
              DC.B "That's all for code of this screen, B.A.T "
              EVEN
              ; ENDPART

main:           bsr     init_sequencer
                bsr     init_back
                lea     music,a0
                jsr     music_player
                bsr     fade_out
                bsr     init_screens
                bsr     init_mfp
                bsr     main_sequencer
                rts

*** General Initialisation *****************************************************

init_screens: ; >PART
                move.l  #base_adr+$00010000,d0
                move.l  #base_adr+$00018000,d1
                move.l  d0,screen1
                move.l  d1,screen2
                lsr.w   #8,d0
                stop    #$2300
                move.l  d0,$ffff8200.w
              if system
                move.b  #2,$ffff820a.w
                move.b  #0,$ffff8260.w
              endif
                stop    #$2300
                movem.l no_pal,d0-d7
                movem.l d0-d7,$ffff8240.w


                rts
              ; ENDPART
init_mfp: ; >PART
                move    #$2700,sr
                move.l  #vbl_rout,$00000070.w
                move.l  #trap0_rout,$00000080.w
                move    #$2300,sr
                rts
              ; ENDPART
fade_out: ; >PART
                movem.l $ffff8240.w,d0-d7
                movem.l d0-d7,start_up_pal

                lea     start_up_pal,a0
                move.l  #$07770777,d0
                moveq   #8-1,d1
fo_loop1:       and.l   d0,(a0)+
                dbra    d1,fo_loop1

                move.l  #start_up_block,fade_block
                moveq   #16-1,d0
fo_loop2:       move.l  d0,-(sp)
                bsr     fader
                move.l  (sp)+,d0
                stop    #$2300
                movem.l current_pal,d1-a0
                movem.l d1-a0,$ffff8240.w
                dbra    d0,fo_loop2
                stop    #$2300
                rts

start_up_block:DC.L start_up_pal
              DC.L no_pal
              DC.L current_pal
              DC.W 0
              DC.W 16-1

              ; ENDPART

*** General Routines ***********************************************************

wvbl: ; >PART
                move.w  d0,-(sp)
                move.w  vbl_ctr,d0
wvbl_l:         cmp.w   vbl_ctr,d0
                beq     wvbl_l
                move.w  (sp)+,d0
                rts
              ; ENDPART
fader: ; >PART
* Gradient Fader
* Allways fades in 16 parts
*
* Use:  L:fade_block = pointer to FadeStruct
*
* FadeStruct:  +0  .L = source palette
*              +4  .L = destination palette
*              +8  .L = fading palette
*              +12 .W = fade gradient
*              +14 .W = number of colors to fade - 1

                movem.l d0-a6,-(sp)
                movea.l fade_block,a6
                tst.l   4(a6)
                beq     no_fader

                movem.l (a6),a0-a2

                move.w  12(a6),d7
                move.w  14(a6),d6

col_loop:       move.w  (a0)+,d0
                move.w  (a1)+,d1
                move.w  d0,d2
                move.w  d1,d3
                move.w  #$0777,d4
                and.w   d4,d0
                and.w   d4,d1
                not.w   d4
                and.w   d4,d2
                and.w   d4,d3
                add.w   d0,d0
                add.w   d1,d1
                lsr.w   #3,d2
                lsr.w   #3,d3
                or.w    d2,d0
                or.w    d3,d1

                move.w  d0,d2           ;copy dest color
                move.w  d1,d3           ;copy source color
                lsr.w   #8,d2           ;get R dest value
                lsr.w   #8,d3           ;get R source value
                sub.w   d2,d3           ;R source - R dest
                muls    d7,d3           ;$00-$f0 ;signed => two way fade
                moveq   #0,d5           ;
                move.b  d3,d5           ;copy new col
                lsl.w   #4,d5           ;shift in R position
                add.w   d0,d5           ;add R dest value

                move.w  d0,d2           ;copy dest color
                move.w  d1,d3           ;copy source color
                lsr.w   #4,d2           ;get G dest value
                lsr.w   #4,d3           ;get G source value
                moveq   #$0f,d4         ;mask for G value
                and.w   d4,d2           ;mask out R dest value
                and.w   d4,d3           ;mask out R source value
                sub.w   d2,d3           ;G source - G dest
                muls    d7,d3           ;0-$f0
                move.b  d3,d5           ;G position
                add.b   d0,d5           ;add G dest value

                and.w   d4,d0           ;mask out B dest value
                and.w   d4,d1           ;mask out B source value
                sub.w   d0,d1           ;B source - B dest
                muls    d7,d1           ;0-$f0
                lsr.w   #4,d1           ;chop off floating point
                add.w   d0,d1           ;add B dest value

                and.w   d4,d1           ;only B dest value
                not.w   d4              ;invert mask
                and.w   d4,d5           ;chop off old B dest value
                or.w    d1,d5           ;insert new B dest value

                move.w  d5,d4           ;copy new color
                and.w   #$0eee,d5       ;chop off lower bits each value
                eor.b   d5,d4           ;generate only lower bits
                lsr.w   #1,d5           ;shift RGB into correct place
                lsl.w   #3,d4           ;shift STE bits into 4th bit place
                or.w    d4,d5           ;mix them
                move.w  d5,(a2)+        ;into color register
                dbra    d6,col_loop

                addq.w  #1,12(a6)
                cmpi.w  #16+1,12(a6)
                bne.s   no_fader
                move.w  #1,12(a6)
                clr.l   4(a6)
no_fader:       movem.l (sp)+,d0-a6
                rts

              ; ENDPART

*** Exceptions *****************************************************************

vbl_rout: ; >PART
                movem.l d0-a6,-(sp)

                movem.l current_pal,d0-d7
                movem.l d0-d7,$ffff8240.w

                tst.b   sound_fader
                beq.s   sound_ok
                subq.b  #1,delay
                bpl.s   sound_ok
                move.b  #6,delay
                subq.w  #1,volume
                bpl.s   sound_ok2
                sf      sound_fader
                clr.w   volume
sound_ok2:      move.w  volume,d0
                jsr     music_player+12
sound_ok:       jsr     music_player+4

                cmpi.b  #98,$fffffc02.w
                bne.s   no_timer
                not.w   $ffff8240.w
no_timer:       bsr     vbl_sequencer
                move.w  current_pal,$ffff8240.w

                addq.w  #1,vbl_ctr
                movem.l (sp)+,d0-a6
                rte

sound_fader:  DS.B 1
delay:        DS.B 1
volume:       DC.W 15
              ; ENDPART
trap0_rout: ; >PART
                rtr
              ; ENDPART

*** Sequencer ******************************************************************

              ; >PART 'INFO Sequencer'
*
* Sequencer
*
* - init1, init2, vbl, exit ptrs
*
* - init1 = init routines  (main loop)
* - init2 = fade in etc..  (main loop)
* - vbl   = vbl routine    (vbl)
* - exit  = fade out etc.. (main loop)
*
              ; ENDPART
              ; >PART 'INIT Sequencer'

              ; BASE A6,sequence_block

init_sequencer: lea     sequence_block,a6
                move.l  #sequence_list,sequence_ptr-sequence_block(a6)
                clr.w   sequence_timer-sequence_block(a6)
                clr.w   sequence_timer2-sequence_block(a6)
                lea     no_routine(pc),a0
                move.l  a0,vbl_routine-sequence_block(a6)
                lea     old_routines-sequence_block(a6),a1
                move.l  a0,(a1)+
                move.l  a0,(a1)+
                move.l  a0,(a1)+
                move.l  a0,(a1)+
                move.l  a0,(a1)+
                lea     new_routines-sequence_block(a6),a1
                move.l  a0,(a1)+
                move.l  a0,(a1)+
                move.l  a0,(a1)+
                move.l  a0,(a1)+
                move.l  a0,(a1)+
no_routine:     rts

              ; BASE A6,OFF
              ; ENDPART
              ; >PART 'MAIN Sequencer'

              ; BASE A6,sequence_block

main_sequencer: lea     sequence_block,a6
                tst.w   sequence_timer-sequence_block(a6)
                bne     no_sequencer

                move.w  sequence_timer2-sequence_block(a6),sequence_timer-sequence_block(a6)
                movea.l old_routines+16-sequence_block(a6),a0
                jsr     (a0)            ;    exit old routine

                move.l  #no_routine,vbl_routine-sequence_block(a6)

                movem.l new_routines-sequence_block(a6),a0-a4
                movem.l a0-a4,old_routines-sequence_block(a6)
                jsr     (a1)

                move.l  old_routines+12-sequence_block(a6),vbl_routine-sequence_block(a6)
                movea.l old_routines+8-sequence_block(a6),a0
                jsr     (a0)

                movea.l sequence_ptr-sequence_block(a6),a0
                move.w  (a0)+,d0
                bpl.s   no_loop_sequence
                lea     sequence_loop,a0
                move.w  (a0)+,d0
no_loop_sequence:move.w (a0)+,d1
                move.l  a0,sequence_ptr-sequence_block(a6)
                move.w  d1,sequence_timer2-sequence_block(a6)

                lea     sequence_routs,a0
                movem.l 0(a0,d0.w),a0-a4
                movem.l a0-a4,new_routines-sequence_block(a6)
                jsr     (a0)            ;init new sequence

no_sequencer:   cmpi.b  #28,$fffffc02.w
                bne.s   no_skip
                clr.w   sequence_timer-sequence_block(a6)
no_skip:        cmpi.b  #57,$fffffc02.w
                bne     main_sequencer

                st      sound_fader

                movea.l old_routines+16-sequence_block(a6),a0
                jsr     (a0)

ws1:            tst.b   sound_fader
                bne.s   ws1
                rts

              ; BASE A6,OFF
              ; ENDPART
              ; >PART ' VBL Sequencer'
              ; BASE A6,sequence_block

vbl_sequencer:  lea     sequence_block,a6
                move.w  sequence_timer-sequence_block(a6),d0
                subq.w  #1,d0
                bmi.s   no_sequence_update
                move.w  d0,sequence_timer-sequence_block(a6)
no_sequence_update:movea.l vbl_routine-sequence_block(a6),a0
                jsr     (a0)
                rts

              ; BASE A6,OFF
              ; ENDPART

*** Delay **********************************************************************

init1_delay: ; >PART
                rts
              ; ENDPART
init2_delay: ; >PART
                rts
              ; ENDPART
init3_delay: ; >PART
                rts
              ; ENDPART
exit_delay: ; >PART
                rts
              ; ENDPART
vbl_delay: ; >PART
                rts
              ; ENDPART

*** Intro Picture **************************************************************

init1_intro_pic: ; >PART
                movea.l pic_list_ptr,a0
                tst.l   (a0)
                bpl.s   no_wrap
                lea     pic_list,a0
no_wrap:        move.l  (a0)+,pic_ptr
                move.l  a0,pic_list_ptr
                rts
              ; ENDPART
init2_intro_pic: ; >PART
                movea.l pic_ptr,a0
                movea.l screen1,a1
                cmpi.w  #"CA",(a0)
                beq.s   pic_packed
                lea     32+4(a0),a0
                move.w  #32000/8-1,d0
i2ip_l1:        move.l  (a0)+,(a1)+
                move.l  (a0)+,(a1)+
                dbra    d0,i2ip_l1
                addq.l  #2,pic_ptr
                rts

pic_packed:     bsr     depack
                addq.l  #4,pic_ptr
                rts

              ; ENDPART
init3_intro_pic: ; >PART

                move.l  pic_ptr,pic_ptr2

                lea     intro_block,a0
                move.l  #no_pal,(a0)+
                move.l  pic_ptr2,(a0)

                moveq   #16-1,d0
i2ip_l2:        bsr     wvbl
                move.l  #intro_block,fade_block
                bsr     fader
                dbra    d0,i2ip_l2
                rts

intro_block:  DC.L no_pal
              DC.L intro_pic
              DC.L current_pal
              DC.W 1
              DC.W 16-1

              ; ENDPART
exit_intro_pic: ; >PART

                lea     intro_block2,a0
                move.l  pic_ptr2,(a0)+
                move.l  #no_pal,(a0)

                moveq   #16-1,d0
eip_l1:         bsr     wvbl
                move.l  #intro_block2,fade_block
                bsr     fader
                dbra    d0,eip_l1
                bsr     wvbl
                rts

intro_block2: DC.L intro_pic
              DC.L no_pal
              DC.L current_pal
              DC.W 1
              DC.W 16-1
              ; ENDPART
vbl_intro_pic: ; >PART
                move.l  screen1,d0
                lsr.w   #8,d0
                move.l  d0,$ffff8200.w
                rts
              ; ENDPART

depack: ; >PART
* a0 - source
* a1 - dest

; Dekomprimierung von CRACK ART Bildern (CA?)
; Copyright ½ Detlef R”ttger 04.03.1990

                movem.l d0-d6/a0-a4,-(sp)

                lea     4+32(a0),a0
                movea.l a1,a2
                lea     32000(a1),a3

                clr.w   d6
                move.b  (a0)+,d7_add    ; ESC
                move.b  (a0)+,d6        ; DELTA

                move.w  (a0)+,d0        ; Offset
                and.l   #$00007fff,d0
                move.l  d0,a5_add

                move.b  d6,d1           ; DELTA in Langwoerter bringen
                lsl.w   #8,d1
                move.b  d6,d1
                move.w  d1,d2
                swap    d1
                move.w  d2,d1
                move.l  d1,d2
                move.l  d1,d3
                move.l  d1,d4
                move.l  d1,d5

                move.l  a3,-(sp)        ; Ziel mit DELTA fuellen
                move.w  #1599,d0
delta:          movem.l d1-d5,-(a3)
                dbra    d0,delta
                movea.l (sp)+,a3

                move.l  a5_add,d0       ; Offset
                subq.w  #1,d0           ; Durchlaeufe
                bmi.s   endmain
cmain:          clr.w   d1
                move.b  (a0)+,d1        ; Erstes Byte holen
                cmp.b   d7_add,d1
                beq.s   esccode

writeone:       move.b  d1,(a2)         ; Wenn kein ESC, dann gleich schreiben
                adda.l  a5_add,a2
                cmpa.l  a3,a2
                blt.s   cmain
                addq.l  #1,a1
                movea.l a1,a2
                dbra    d0,cmain

endmain:        movem.l (sp)+,d0-d6/a0-a4
                rts

; Hier wurde ein ESC gefunden

esccode:        move.b  (a0)+,d1        ; zweites Byte
                cmp.b   d7_add,d1
                beq.s   writeone        ; ESC schreiben

                tst.b   d1              ; COMP0
                bne.s   code1
                clr.w   d2              ; ESC 00 ANZAHL-1 BYTE
                move.b  (a0)+,d2        ; Anzahl 3-255 ist bedeutet 4-256
                move.b  (a0)+,d1        ; gleiche Bytes
loop0:          move.b  d1,(a2)
                adda.l  a5_add,a2
                cmpa.l  a3,a2
                blt.s   drin0
                addq.l  #1,a1
                movea.l a1,a2
                subq.w  #1,d0           ; Ueberschlag gemacht
                bmi.s   endmain
drin0:          dbra    d2,loop0
                bra.s   cmain

code1:          cmpi.b  #1,d1           ; COMP1
                bne.s   code2
                clr.w   d2              ; ESC 01 MULT REST-1 BYTE
                clr.w   d3
                move.b  (a0)+,d3        ; Multiplikator
                lsl.w   #8,d3
                move.b  (a0)+,d2        ; Anzahl 1-256
                add.w   d3,d2
                move.b  (a0)+,d1        ; komprimiertes Byte
loop1:          move.b  d1,(a2)
                adda.l  a5_add,a2
                cmpa.l  a3,a2
                blt.s   drin1
                addq.l  #1,a1
                movea.l a1,a2
                subq.w  #1,d0           ; Ueberschlag gemacht
                bmi.s   endmain
drin1:          dbra    d2,loop1
                bra     cmain

code2:          cmpi.b  #2,d1           ; SAME
                bne.s   multiple        ; Komprimiert 3<n<=256
                clr.w   d3
                move.b  (a0)+,d3        ; Multiplikator
                beq.s   endmain         ; Abbruchcode ESC 02 00
                lsl.w   #8,d3
                clr.w   d2              ; ESC 02 MULT REST-1
                move.b  (a0)+,d2        ; Anzahl 1-256
                add.w   d3,d2
loop2:          adda.l  a5_add,a2       ; DELTAs 'schreiben'
                cmpa.l  a3,a2
                blt.s   drin2
                addq.l  #1,a1
                movea.l a1,a2
                subq.w  #1,d0           ; Ueberschlag gemacht
                bmi     endmain
drin2:          dbra    d2,loop2
                bra     cmain

multiple:       clr.w   d2              ; ESC ANZAHL-1 BYTE
                move.b  (a0)+,d2        ; Byte
loop3:          move.b  d2,(a2)
                adda.l  a5_add,a2
                cmpa.l  a3,a2
                blt.s   drin3
                addq.l  #1,a1
                movea.l a1,a2
                subq.w  #1,d0           ; Ueberschlag gemacht
                bmi     endmain
drin3:          dbra    d1,loop3
                bra     cmain

a5_add:       DC.L 0
d7_add:       DC.W 0

              ; ENDPART

*** Text Writer ****************************************************************

init_back: ; >PART 'PreInit Story'
                lea     raw_back,a0
                lea     ext_back,a1
                move.w  #16000/8-1,d0
_copy_back:     move.l  (a0)+,(a1)+
                move.l  (a0)+,(a1)+
                dbra    d0,_copy_back

                lea     back_code,a0
                moveq   #0,d0
                move.w  #$2358,d0
                swap    d0
                move.w  #200*20-1,d1
init_back2:     move.l  d0,(a0)+
                addq.w  #8,d0
                dbra    d1,init_back2
                move.w  #$4e75,(a0)

                move.l  #raw_back,back_ptr
                rts
              ; ENDPART

init1_story: ; >PART

                move.w  sequence_timer2,story_cnt

                lea     temp_story_buffer,a0
                moveq   #0,d1
                move.w  #16000/8-1,d0
_clr_buffer:    move.l  d1,(a0)+
                move.l  d1,(a0)+
                dbra    d0,_clr_buffer

                movea.l storytxt_ptr,a1
                lea     (a1),a0
                lea     prop_table,a2
                lea     tempwidth_buf,a4

story_nextline: cmpi.b  #-2,(a1)        ; Check for end of page
                beq.s   end_of_page

                moveq   #0,d1

story_nextchar: cmpi.b  #-1,(a1)        ; Measure line width
                beq.s   end_of_line
                moveq   #0,d0
                move.b  (a1)+,d0
                add.w   d0,d0
                lea     (a2),a3
                adda.w  d0,a3
                add.w   (a3),d1
                addq.w  #1,d1
                bra.s   story_nextchar
end_of_line:    addq.l  #1,a1
                move.w  d1,(a4)+
                bra.s   story_nextline

end_of_page:    addq.l  #1,a1           ; Add till next char
                cmpi.b  #-3,(a1)
                beq     end_of_text
tea:            move.l  a1,storytxt_ptr

                lea     tempwidth_buf,a4 ; Center line
                lea     (a4),a1
                move.w  #320,d1
                move.w  #11-1,d3
center_line:    move.w  (a4),d0
                move.w  d1,d2
                sub.w   d0,d2
                lsr.w   #1,d2
                move.w  d2,(a4)+
                dbra    d3,center_line

* d0=cursor relative screen offset vertical
* d1=cursor x position
* a0=textpointer
* a1=copy of a3
* a2=proportional values table
* a3=characterset bitmap data
* a4=screenpointer

                move.l  #temp_story_buffer+18*80,cursor_adr
                lea     raw_chars,a3
                lea     tempwidth_buf,a1
                moveq   #0,d1
                move.w  (a1)+,d1
                move.l  a1,tempwidth_ptr

write_line:     cmpi.b  #-1,(a0)
                bne.s   no_new_line
                addq.l  #1,a0
                cmpi.b  #-2,(a0)
                beq     new_page
                addi.l  #15*80,cursor_adr
                movea.l tempwidth_ptr,a1
                moveq   #0,d1
                move.w  (a1)+,d1
                move.l  a1,tempwidth_ptr

no_new_line:    moveq   #0,d2
                move.b  (a0)+,d2
                move.l  d2,d3
                add.w   d3,d3
                lea     (a2),a1
                adda.w  d3,a1
                move.w  (a1),d3         ; d3=Next character width

                mulu    #11*4,d2
                lea     (a3),a1
                adda.l  d2,a1           ; a1=absolute charbase

                move.l  d1,d4           ; copy char width
                move.l  d1,d2           ; ...and again
                lsr.w   #4,d4           ; check no columns (/16)
                lsl.w   #2,d4           ; multiply by column size (8b)
                movea.l cursor_adr,a4   ; get absolute cursor address
                adda.w  d4,a4           ; add to screenbase
                lsl.w   #2,d4           ; back to old (*16)
                sub.w   d4,d2           ; d2=(charwidth div 16)
                add.w   d3,d1           ; add next charwidth to xpos
                addq.w  #1,d1           ; Adjusting proptable (+1)

z set 0
              REPT 11           ; Charheight=11

                moveq   #0,d5
                move.w  (a1),d5
                or.w    2(a1),d5
                not.l   d5
                ror.l   d2,d5

                moveq   #0,d4           ; First plane
                move.w  (a1)+,d4
                ror.l   d2,d4
                and.w   d5,z(a4)
                or.w    d4,z(a4)
                swap    d4
                swap    d5
                and.w   d5,z+4(a4)
                or.w    d4,z+4(a4)

                moveq   #0,d4           ; Second plane
                move.w  (a1)+,d4
                ror.l   d2,d4
                swap    d5
                and.w   d5,z+2(a4)
                or.w    d4,z+2(a4)
                swap    d4
                swap    d5
                and.w   d5,z+6(a4)
                or.w    d4,z+6(a4)

z set z+80
              ENDR

                bra     write_line

end_of_text:    lea     storytxt_tab,a1 ; Just formal
                bra     tea

new_page:       rts
              ; ENDPART
init2_story: ; >PART
                movea.l screen1,a0
                lea     temp_story_buffer,a1
                move.l  #32000/4-1,d0
i2s_l1:         move.l  (a1)+,4(a0)
                addq.l  #8,a0
                dbra    d0,i2s_l1

                moveq   #0,d0
                move.w  story_cnt,d0
                divu    #20,d0
                subq.w  #1,d0
                clr.w   countr_frame
                move.w  d0,story_cnt2
                move.w  d0,story_cnt3
                rts
              ; ENDPART
init3_story: ; >PART
                movea.l story_pal_ptr,a0
                tst.l   (a0)
                bpl     story_pal_ok
                lea     story_pals,a0
story_pal_ok:   movea.l (a0)+,a1
                move.l  a0,story_pal_ptr
                move.l  a1,story_block+4
                move.l  a1,story_block2

                moveq   #16-1,d0
i2s_l2:         bsr     wvbl
                move.l  #story_block,fade_block
                bsr     fader
                dbra    d0,i2s_l2
                bsr     wvbl
                rts

story_block:  DC.L no_pal
              DC.L story_pal1
              DC.L current_pal
              DC.W 1
              DC.W 16-1

              ; ENDPART
exit_story: ; >PART

                move.l  #no_pal,story_block2+4

                moveq   #16-1,d0
es_l1:          bsr     wvbl
                move.l  #story_block2,fade_block
                bsr     fader
                dbra    d0,es_l1
                bsr     wvbl
                rts

story_block2: DC.L story_pal1
              DC.L no_pal
              DC.L current_pal
              DC.W 1
              DC.W 16-1

              ; ENDPART
vbl_story: ; >PART
                move.l  screen1,d0
                lsr.w   #8,d0
                move.l  d0,$ffff8200.w

put_back:       movea.l back_ptr,a0
                lea     40*2(a0),a0
                cmpa.l  #ext_back,a0
                bmi.s   put_back1
                lea     raw_back-ext_back(a0),a0
put_back1:      move.l  a0,back_ptr
                movea.l screen1,a1
                jsr     back_code

show_counter:   move.w  countr_frame,d0
                subq.w  #1,story_cnt2
                bpl.s   countr_ok
                move.w  story_cnt3,story_cnt2
                cmp.w   #20,d0
                beq.s   countr_ok
                addq.w  #1,d0
countr_ok:      move.w  d0,countr_frame

                mulu    #9*4,d0
                movea.l screen1,a0
                lea     160*191+19*8(a0),a0
                lea     raw_counter,a1
                adda.w  d0,a1

.offset set 4
              REPT 9
                move.l  (a1)+,.offset(a0)
.offset set .offset+160
              ENDR
                rts

              ; ENDPART

*** Jurie **********************************************************************

              ; >PART 'INFO Jurie'
; Sprite-field
; Written by J.Horneman a.k.a Relayer
; ½ 6-10-1990 The Quartermass Experiment

; **********************************
; Under exclusive license to SYNERGY
; **********************************

; [ Width ] bepaalt de breedte van het sprite-field, i.e. hoeveel sprites
; elke keer worden gewist/getekend.

max_width equ 80

              ; ENDPART

init1_jurie: ; >PART
; Dit is de initialisatie-routine. De sprite moet natuurlijk worden gepreshift,
; en de X- en Y-omrekentabellen moeten worden gevuld. Aangezien de eigenlijke
; track uit relatieve koordinaten bestaat (m.a.w. offsets) moeten de start-
; koordinaten worden geinitialiseerd.

                movea.l track_list_ptr,a0
                tst.l   (a0)
                bpl.s   track_list_ok
                lea     track_list,a0
track_list_ok:  movem.l (a0)+,a1-a3
                move.l  (a0)+,d0
                move.l  a0,track_list_ptr
                move.w  d0,d1
                subq.w  #1,d1
                move.w  d1,w1+2
                move.w  d1,w2+2
                move.w  d1,w3+2
                move.w  d0,d1
                add.w   d1,d1
                move.w  d1,w4+2
                add.w   d1,d1
                neg.w   d1
                move.w  d1,w5+2
                muls    #-56,d0
                move.w  d0,w6+2

                move.l  (a1),d0
                move.l  4(a1),d1
                move.l  8(a1),d2
                add.l   a1,d0
                add.l   a1,d1
                add.l   a1,d2
                move.l  d0,sf_abso+2
                move.l  d1,track_ptr
                move.l  d1,sf_rela+2
                move.l  d2,sf_trae+2
                move.l  a3,spr_ptr+2

                move.l  a2,jurie_pal_ptr
                lea     jurie_pal,a3
                move.w  #31-1,d0
cjp:            clr.w   (a3)+
                dbra    d0,cjp

                lea     screen_ptrs,a0
                move.l  #base_adr,d0
                add.l   #10*256,d0
                move.l  d0,yuri_screen
                move.l  d0,(a0)+
                add.l   #32000+10*256,d0
                move.l  d0,(a0)+
                add.l   #32000+10*256,d0
                move.l  d0,(a0)+
                add.l   #32000+10*256,d0
                move.l  d0,(a0)+

spr_ptr:        lea     $12345678,a0    ; Preshift sprite
                lea     sprite_base2,a1
                move.w  (a0)+,yuri_height
                moveq   #7,d7           ; 7 lines
loop_1:         moveq   #0,d0           ; Load raw line
                move.w  (a0)+,d0
                moveq   #1,d6           ; 2 columns
loop_2:         lea     (a1),a2         ; Duplicate pointer
                moveq   #15,d5          ; 16 shifts
loop_3:         move.w  d0,(a2)
                ror.l   #1,d0
                lea     32(a2),a2
                dbra    d5,loop_3
                addq.l  #2,a1
                dbra    d6,loop_2
                dbra    d7,loop_1

                lea     sprite_base,a0
                lea     sprite_base2,a1
                move.l  a2,d0
                sub.l   a1,d0
                lsr.w   #1,d0
                subq.w  #1,d0
sw:             move.l  (a1)+,d1
                swap    d1
                move.l  d1,(a0)+
                dbra    d0,sw

                lea     x_calc,a0       ; Fill X-calc table
                moveq   #0,d0
                moveq   #19,d7
loop_1a:        moveq   #0,d1
                moveq   #15,d6
loop_2a:        move.w  d0,(a0)+
                move.w  d1,(a0)+
                addi.w  #32,d1
                dbra    d6,loop_2a
                addq.l  #8,d0
                dbra    d7,loop_1a

                lea     y_calc,a0       ; Fill Y-calc table
                moveq   #0,d0
                move.w  #160,d1
                move.w  #199,d2
loopb:          move.w  d0,(a0)+
                add.w   d1,d0
                dbra    d2,loopb

                clr.w   colour_index
                clr.w   screen_index

sf_abso:        lea     $12345678,a0    ; Set current coordinates
                lea     cur_coords,a1
                lea     x_calc,a2
                lea     y_calc,a3
w1:             move.w  #max_width-1,d7
loopc:          lea     (a2),a4
                adda.w  (a0)+,a4
                move.l  a4,(a1)+
                lea     (a3),a4
                adda.w  (a0)+,a4
                move.l  a4,(a1)+
                dbra    d7,loopc

                rts
              ; ENDPART
init2_jurie: ; >PART

                lea     screen_ptrs,a0
                moveq   #0,d0
                moveq   #4-1,d1
i2j_l2:         movea.l (a0)+,a1
                suba.l  #10*256,a1
                move.w  #(32000+10*256)/8-1,d2
i2j_l1:         move.l  d0,(a1)+
                move.l  d0,(a1)+
                dbra    d2,i2j_l1
                dbra    d1,i2j_l2

                rts
              ; ENDPART
init3_jurie: ; >PART
                move.l  jurie_pal_ptr,jurie_block+4
                move.l  #no_pal,jurie_block

                moveq   #16-1,d0
i3j_l1:         bsr     wvbl
                move.l  #jurie_block,fade_block
                bsr     fader
                dbra    d0,i3j_l1
                bsr     wvbl
                rts

jurie_block:  DC.L no_pal
              DC.L 0
              DC.L jurie_pal
              DC.W 1
              DC.W 31-1

              ; ENDPART
exit_jurie: ; >PART

                move.l  jurie_pal_ptr,jurie_block2
                move.l  #no_pal,jurie_block2+4

                moveq   #16-1,d0
ej_l1:          bsr     wvbl
                move.l  #jurie_block2,fade_block
                bsr     fader
                dbra    d0,ej_l1
                bsr     wvbl
                bsr     wvbl
                rts

jurie_block2: DC.L 0
              DC.L no_pal
              DC.L jurie_pal
              DC.W 1
              DC.W 31-1

              ; ENDPART
vbl_jurie: ; >PART

; Every VBI :
; Nu ja, dit spreekt voor zich. Dit is de hoofd-routine. Elke 4 VBL's   worden
; de kleuren gewisseld, geloof ik...

                move.l  yuri_screen,d0
                lsr.w   #8,d0
                move.l  d0,$ffff8200.w
                move.w  screen_index,d0 ; Switch to next screen
                addq.w  #4,d0
                andi.w  #$000c,d0
                move.w  d0,screen_index
                lea     screen_ptrs,a0  ; Get screen-pointer
                move.l  0(a0,d0.w),yuri_screen

                cmpi.w  #4,screen_index
                bne.s   skip
col_ptr:        lea     jurie_pal+26,a0
                move.w  colour_index,d0
                lea     current_pal,a1
                clr.w   (a1)+
                suba.w  d0,a0
                move.l  (a0)+,(a1)+
                move.l  (a0)+,(a1)+
                addq.l  #2,a1
                move.l  (a0)+,(a1)+
                move.l  (a0)+,(a1)+
                move.l  (a0)+,(a1)+
                move.l  (a0)+,(a1)+
                move.l  (a0)+,(a1)+
skip:

                cmpi.w  #0,screen_index
                bne.s   skipa
                move.w  colour_index,d0
                addq.w  #2,d0
                cmpi.w  #28,d0
                bmi.s   no_reset
                moveq   #0,d0
no_reset:       move.w  d0,colour_index
skipa:

                movea.l yuri_screen,a6

; Screen-base pointer         - a6
; Erase-routine pointer       - a5
; Erase-data pointer          - a4

; PAS OP !
; Hier wordt een van mijn fantastische technieken gebruikt :
; Tussen de beeldschermen schrijven.
; Klink gaver als het is eigenlijk. Bij double-buffering heb je vaak het
; probleem dat je uitwis-informatie (X- en Y-koordinaat) twee keer moet saven
; (1 keer voor elk beeldscherm) en dat je logica nodig hebt om tussen die
; twee om te schakelen. Ik heb dit zo opgelost :

;       Uitwis informatie scherm 1
;       Beeldscherm geheugen 1
;       Uitwis informatie scherm 2
;       Beeldscherm geheugen 2

; Je begrijpt dat de uitwis-informatie een lengte moet hebben die deelbaar
; is door  256. Aangezien ik mijn beelscherm-basis altijd in a6 heb, kom ik dus
; bij mijn uitwis-informatie door -Width*56(a6) in a4 te laden. 56 is   trouwens
; twee keer 28 en moet dus worden veranderd als je de fout uit Draw_5/Erase_5
; haalt.

w6:             lea     -max_width*56(a6),a4 ; Initialize registers
                move.w  colour_index,d0 ; x 2
                move.w  d0,d1
w4:             mulu    #max_width*2,d0
                adda.w  d0,a4
                lea     drawerase+4,a5
                lsl.w   #2,d1           ; 2 x 4 =       8
                movea.l 0(a5,d1.w),a5
w2:             move.w  #max_width-1,d7
loop_1d:        lea     (a6),a2         ; Erase sprite
                lea     sprite_base2,a3
                adda.w  (a4)+,a2
                adda.w  (a4)+,a3
                move.w  yuri_height,d6
                jsr     (a5)
                dbra    d7,loop_1d      ; Next sprite

; Current coordinate table pointer  - a0
; Track pointer                     - a1
; Work registers                    - a2/a3
; Erase-data pointer                - a4
; Draw pointer                      - a5
; Screen-base pointer               - a6

                lea     cur_coords,a0   ; Initialize registers
                movea.l track_ptr,a1
w5:             lea     -4*max_width(a4),a4
                lea     drawerase,a5
                move.w  colour_index,d0 ; x 2
                lsl.w   #2,d0           ; 2 x 4 =       8
                movea.l 0(a5,d0.w),a5
                move.w  yuri_height,d0
                addq.w  #1,d0
                move.w  #8,d2
                sub.w   d0,d2
                add.w   d2,d2
                add.w   d2,d2
                movea.l 0(a5,d2.w),a5

w3:             move.w  #max_width-1,d7
loop_2e:        movea.l (a0),a2         ; Load X
                move.b  (a1)+,d2        ; Load & process dX
                ext.w   d2
                adda.w  d2,a2
                move.l  a2,(a0)+        ; Store new X
                movea.l (a0),a3         ; Load Y
                move.b  (a1)+,d2        ; Load & process dY
                ext.w   d2
                adda.w  d2,a3
                move.l  a3,(a0)+        ; Store new Y

; RSA = Relative Screen Address
; RGA = Relative Graphics Address

                move.w  (a2)+,d0        ; Load X-RSA
                add.w   (a3),d0         ; Add Y-RSA
                move.w  (a2),d1         ; Load RGA
                move.w  d0,(a4)+        ; Store RSA & RGA
                move.w  d1,(a4)+
                lea     0(a6,d0.w),a2   ; Draw sprite
                lea     sprite_base,a3
                adda.w  d1,a3
                move.w  yuri_height,d6
                jsr     (a5)
                dbra    d7,loop_2e      ; Next sprite

sf_trae:        cmpa.l  #$12345678,a1   ; Check for end of track
                bmi.s   no_resetf
sf_rela:        lea     $12345678,a1
no_resetf:      move.l  a1,track_ptr    ; Store track pointer

                rts

; Dat was het. Vrij simpel dus. De volgende routines zijn de teken- en
; uitwis-routines voor alle 15 kleuren, behalve 5 want daar zit een bug in
; die ik NIET vind.

draw_1:       REPT 8
                move.l  (a3)+,d0        ;12 Load line
                move.l  d0,d1           ;4
                not.l   d1              ;4
                or.w    d0,(a2)+        ;12 Plane 0
                and.w   d1,(a2)+        ;12 Plane 1
                and.w   d1,(a2)+        ;12 Plane 2
                and.w   d1,(a2)+        ;12 Plane 3
                swap    d0              ;4
                swap    d1              ;4
                or.w    d0,(a2)+        ;12
                and.w   d1,(a2)+        ;12
                and.w   d1,(a2)+        ;12
                and.w   d1,(a2)+        ;12 = 124
                lea     144(a2),a2      ; Next line
              ENDR
ed1:            rts
.offset set 0
              REPT 8
              DC.L draw_1+.offset
.offset set .offset+(ed1-draw_1)/8
              ENDR


draw_2:       REPT 8
                move.l  (a3)+,d0        ;12 Load line
                move.l  d0,d1           ;4
                not.l   d1              ;4
                and.w   d1,(a2)+        ;12 Plane 0
                or.w    d0,(a2)+        ;12 Plane 1
                and.w   d1,(a2)+        ;12 Plane 2
                swap    d0              ;4
                swap    d1              ;4
                and.l   d1,(a2)+        ;20
                or.w    d0,(a2)+        ;12
                and.w   d1,(a2)+        ;12
                and.w   d1,(a2)+        ;12 = 120

                lea     144(a2),a2      ; Next line
              ENDR
ed2:            rts
.offset set 0
              REPT 8
              DC.L draw_2+.offset
.offset set .offset+(ed2-draw_2)/8
              ENDR

draw_3:       REPT 8
                move.l  (a3)+,d0        ;12 Load line
                move.l  d0,d1           ;4
                not.l   d1              ;4
                or.w    d0,(a2)+        ;12 Plane 0
                or.w    d0,(a2)+        ;12 Plane 1
                and.w   d1,(a2)+        ;12 Plane 2
                and.w   d1,(a2)+        ;12 Plane 3
                swap    d0              ;4
                swap    d1              ;4
                or.w    d0,(a2)+        ;12 Plane 0
                or.w    d0,(a2)+        ;12 Plane 1
                and.w   d1,(a2)+        ;12 Plane 2
                and.w   d1,(a2)+        ;12 = 124
                lea     144(a2),a2      ; Next line
              ENDR
ed3:            rts
.offset set 0
              REPT 8
              DC.L draw_3+.offset
.offset set .offset+(ed3-draw_3)/8
              ENDR

draw_4:       REPT 8
                move.l  (a3)+,d0        ;12 Load line
                move.l  d0,d1           ;4
                not.l   d1              ;4
                and.w   d1,(a2)+        ;12 Plane 0
                and.w   d1,(a2)+        ;12 Plane 1
                or.w    d0,(a2)+        ;12 Plane 2
                swap    d0              ;4
                swap    d1              ;4
                and.l   d1,(a2)+        ;20 Plane 0
                and.w   d1,(a2)+        ;12 Plane 1
                or.w    d0,(a2)+        ;12 Plane 2
                and.w   d1,(a2)+        ;12 = 120
                lea     144(a2),a2      ; Next line
              ENDR
ed4:            rts
.offset set 0
              REPT 8
              DC.L draw_4+.offset
.offset set .offset+(ed4-draw_4)/8
              ENDR

draw_5:       REPT 8
                move.l  (a3)+,d0        ;12 Load line
                move.l  d0,d1           ;4
                not.l   d1              ;4
                or.w    d0,(a2)+        ;12 Plane 0
                and.w   d1,(a2)+        ;12 Plane 1
                or.w    d0,(a2)+        ;12 Plane 2
                and.w   d1,(a2)+        ;12 Plane 3
                swap    d0              ;4
                swap    d1              ;4
                or.w    d0,(a2)+        ;12 Plane 0
                and.w   d1,(a2)+        ;12 Plane 1
                or.w    d0,(a2)+        ;12 Plane 2
                and.w   d1,(a2)+        ;12 = 124
                lea     144(a2),a2      ; Next line
              ENDR
ed5:            rts
.offset set 0
              REPT 8
              DC.L draw_5+.offset
.offset set .offset+(ed5-draw_5)/8
              ENDR

draw_6:       REPT 8
                move.l  (a3)+,d0        ;12 Load line
                move.l  d0,d1           ;4
                not.l   d1              ;4
                and.w   d1,(a2)+        ;12 Plane 0
                or.w    d0,(a2)+        ;12 Plane 1
                or.w    d0,(a2)+        ;12 Plane 2
                swap    d0              ;4
                swap    d1              ;4
                and.l   d1,(a2)+        ;20 Plane 0
                or.w    d0,(a2)+        ;12 Plane 1
                or.w    d0,(a2)+        ;12 Plane 2
                and.w   d1,(a2)+        ;12 = 120
                lea     144(a2),a2      ; Next line
              ENDR
ed6:            rts
.offset set 0
              REPT 8
              DC.L draw_6+.offset
.offset set .offset+(ed6-draw_6)/8
              ENDR

draw_7:       REPT 8
                move.l  (a3)+,d0        ; Load line
                move.l  d0,d1
                not.l   d1
                or.w    d0,(a2)+        ; Plane 0
                or.w    d0,(a2)+        ; Plane 1
                or.w    d0,(a2)+        ; Plane 2
                and.w   d1,(a2)+        ; Plane 3
                swap    d0
                swap    d1
                or.w    d0,(a2)+        ; Plane 0
                or.w    d0,(a2)+        ; Plane 1
                or.w    d0,(a2)+        ; Plane 2
                and.w   d1,(a2)+        ; Plane 3
                lea     144(a2),a2      ; Next line
              ENDR
ed7:            rts
.offset set 0
              REPT 8
              DC.L .offset+draw_7
.offset set .offset+(ed7-draw_7)/8
              ENDR

draw_8:       REPT 8
                move.l  (a3)+,d0        ; Load line
                move.l  d0,d1
                not.l   d1
                and.w   d1,(a2)+        ; Plane 0
                and.w   d1,(a2)+        ; Plane 1
                and.w   d1,(a2)+        ; Plane 2
                or.w    d0,(a2)+        ; Plane 3
                swap    d0
                swap    d1
                and.w   d1,(a2)+        ; Plane 0
                and.w   d1,(a2)+        ; Plane 1
                and.w   d1,(a2)+        ; Plane 2
                or.w    d0,(a2)+        ; Plane 3
                lea     144(a2),a2      ; Next line
              ENDR
ed8:            rts
.offset set 0
              REPT 8
              DC.L draw_8+.offset
.offset set .offset+(ed8-draw_8)/8
              ENDR

draw_9:       REPT 8
                move.l  (a3)+,d0        ; Load line
                move.l  d0,d1
                not.l   d1
                or.w    d0,(a2)+        ; Plane 0
                and.w   d1,(a2)+        ; Plane 1
                and.w   d1,(a2)+        ; Plane 2
                swap    d0
                swap    d1
                or.l    d0,(a2)+        ; Plane 0
                and.w   d1,(a2)+        ; Plane 1
                and.w   d1,(a2)+        ; Plane 2
                or.w    d0,(a2)+        ; Plane 3
                lea     144(a2),a2      ; Next line
              ENDR
ed9:            rts
.offset set 0
              REPT 8
              DC.L draw_9+.offset
.offset set .offset+(ed9-draw_9)/8
              ENDR

draw_10:      REPT 8
                move.l  (a3)+,d0        ; Load line
                move.l  d0,d1
                not.l   d1
                and.w   d1,(a2)+        ; Plane 0
                or.w    d0,(a2)+        ; Plane 1
                and.w   d1,(a2)+        ; Plane 2
                or.w    d0,(a2)+        ; Plane 3
                swap    d0
                swap    d1
                and.w   d1,(a2)+        ; Plane 0
                or.w    d0,(a2)+        ; Plane 1
                and.w   d1,(a2)+        ; Plane 2
                or.w    d0,(a2)+        ; Plane 3
                lea     144(a2),a2      ; Next line
              ENDR
ed10:           rts
.offset set 0
              REPT 8
              DC.L draw_10+.offset
.offset set .offset+(ed10-draw_10)/8
              ENDR

draw_11:      REPT 8
                move.l  (a3)+,d0        ; Load line
                move.l  d0,d1
                not.l   d1
                or.w    d0,(a2)+        ; Plane 0
                or.w    d0,(a2)+        ; Plane 1
                and.w   d1,(a2)+        ; Plane 2
                swap    d0
                swap    d1
                or.l    d0,(a2)+        ; Plane 0
                or.w    d0,(a2)+        ; Plane 1
                and.w   d1,(a2)+        ; Plane 2
                or.w    d0,(a2)+        ; Plane 3
                lea     144(a2),a2      ; Next line
              ENDR
ed11:           rts
.offset set 0
              REPT 8
              DC.L draw_11+.offset
.offset set .offset+(ed11-draw_11)/8
              ENDR

draw_12:      REPT 8
                move.l  (a3)+,d0        ; Load line
                move.l  d0,d1
                not.l   d1
                and.w   d1,(a2)+
                and.w   d1,(a2)+
                or.w    d0,(a2)+
                or.w    d0,(a2)+
                swap    d0
                swap    d1
                and.w   d1,(a2)+
                and.w   d1,(a2)+
                or.w    d0,(a2)+
                or.w    d0,(a2)+
                lea     144(a2),a2      ; Next line
              ENDR
ed12:           rts
.offset set 0
              REPT 8
              DC.L draw_12+.offset
.offset set .offset+(ed12-draw_12)/8
              ENDR

draw_13:      REPT 8
                move.l  (a3)+,d0        ; Load line
                move.l  d0,d1
                not.l   d1
                or.w    d0,(a2)+        ; Plane 0
                and.w   d1,(a2)+        ; Plane 1
                or.w    d0,(a2)+        ; Plane 2
                swap    d0
                swap    d1
                or.l    d0,(a2)+        ; Plane 0
                and.w   d1,(a2)+        ; Plane 1
                or.w    d0,(a2)+        ; Plane 2
                or.w    d0,(a2)+        ; Plane 3
                lea     144(a2),a2      ; Next line
              ENDR
ed13:           rts
.offset set 0
              REPT 8
              DC.L draw_13+.offset
.offset set .offset+(ed13-draw_13)/8
              ENDR

draw_14:      REPT 8
                move.l  (a3)+,d0        ; Load line
                move.l  d0,d1
                not.l   d1
                and.w   d1,(a2)+        ; Plane 0
                or.w    d0,(a2)+        ; Plane 1
                or.w    d0,(a2)+        ; Plane 2
                or.w    d0,(a2)+        ; Plane 3
                swap    d0
                swap    d1
                and.w   d1,(a2)+        ; Plane 0
                or.w    d0,(a2)+        ; Plane 1
                or.w    d0,(a2)+        ; Plane 2
                or.w    d0,(a2)+        ; Plane 3
                lea     144(a2),a2      ; Next line
              ENDR
ed14:           rts
.offset set 0
              REPT 8
              DC.L draw_14+.offset
.offset set .offset+(ed14-draw_14)/8
              ENDR

draw_15:      REPT 8
                move.l  (a3)+,d0        ; Load line
                or.w    d0,(a2)+        ; Plane 0
                or.w    d0,(a2)+        ; Plane 1
                or.w    d0,(a2)+        ; Plane 2
                swap    d0
                or.l    d0,(a2)+        ; Plane 0
                or.w    d0,(a2)+        ; Plane 1
                or.w    d0,(a2)+        ; Plane 2
                or.w    d0,(a2)+        ; Plane 3
                lea     144(a2),a2      ; Next line
              ENDR
ed15:           rts
.offset set 0
              REPT 8
              DC.L draw_15+.offset
.offset set .offset+(ed15-draw_15)/8
              ENDR

erase_1:        movem.w (a2)+,d0-d3
                or.w    d2,d1
                or.w    d3,d1
                not.w   d1
                and.w   d1,d0
                not.w   d0
                and.w   d0,-8(a2)       ; Erase
                movem.w (a2),d0-d3
                or.w    d2,d1
                or.w    d3,d1
                not.w   d1
                and.w   d1,d0
                not.w   d0
                and.w   d0,(a2)         ; Erase
                lea     160-8(a2),a2    ; Next line
                dbra    d6,erase_1
                rts

erase_2:        movem.w (a2)+,d0-d3
                or.w    d2,d0
                or.w    d3,d0
                not.w   d0
                and.w   d1,d0
                not.w   d0
                and.w   d0,-6(a2)
                movem.w (a2),d0-d3
                or.w    d2,d0
                or.w    d3,d0
                not.w   d0
                and.w   d1,d0
                not.w   d0
                and.w   d0,2(a2)
                lea     160-8(a2),a2    ; Next line
                dbra    d6,erase_2
                rts

erase_3:        movem.w (a2)+,d0-d3
                or.w    d3,d2
                not.w   d2
                and.w   d1,d0
                and.w   d2,d0
                not.w   d0
                and.w   d0,-8(a2)       ; Erase
                and.w   d0,-6(a2)
                movem.w (a2),d0-d3
                or.w    d3,d2
                not.w   d2
                and.w   d1,d0
                and.w   d2,d0
                not.w   d0
                and.w   d0,(a2)+        ; Erase
                and.w   d0,(a2)
                lea     160-10(a2),a2   ; Next line
                dbra    d6,erase_3
                rts

erase_4:        movem.w (a2)+,d0-d3     ;0100
                or.w    d1,d0
                or.w    d3,d0
                not.w   d0
                and.w   d2,d0
                not.w   d0
                and.w   d0,-4(a2)
                movem.w (a2),d0-d3
                or.w    d1,d0
                or.w    d3,d0
                not.w   d0
                and.w   d2,d0
                not.w   d0
                and.w   d0,4(a2)
                lea     160-8(a2),a2    ; Next line
                dbra    d6,erase_4
                rts

erase_5:        movem.w (a2)+,d0-d3     ;0101
                or.w    d3,d1
                not.w   d1
                and.w   d2,d0
                not.w   d0
                and.w   d0,-8(a2)       ; Erase
                and.w   d0,-4(a2)
                movem.w (a2),d0-d3
                or.w    d3,d1
                not.w   d1
                and.w   d2,d0
                not.w   d0
                and.w   d0,(a2)         ; Erase
                and.w   d0,4(a2)
                lea     160-8(a2),a2    ; Next line
                dbra    d6,erase_5
                rts

erase_6:        movem.w (a2)+,d0-d3     ;0110
                or.w    d3,d0
                not.w   d0
                and.w   d1,d0
                and.w   d2,d0
                not.w   d0
                and.w   d0,-6(a2)
                and.w   d0,-4(a2)
                movem.w (a2),d0-d3
                or.w    d3,d0
                not.w   d0
                and.w   d1,d0
                and.w   d2,d0
                not.w   d0
                and.w   d0,2(a2)        ; Erase
                and.w   d0,4(a2)
                lea     160-8(a2),a2    ; Next line
                dbra    d6,erase_6
                rts

erase_7:        movem.w (a2)+,d0-d3     ;0111
                not.w   d3
                and.w   d1,d0
                and.w   d2,d0
                and.w   d3,d0
                not.w   d0
                and.w   d0,-8(a2)
                and.w   d0,-6(a2)
                and.w   d0,-4(a2)
                movem.w (a2),d0-d3
                not.w   d3
                and.w   d1,d0
                and.w   d2,d0
                and.w   d3,d0
                not.w   d0
                and.w   d0,(a2)
                and.w   d0,2(a2)
                and.w   d0,4(a2)
                lea     160-8(a2),a2    ; Next line
                dbra    d6,erase_7
                rts

erase_8:        movem.w (a2)+,d0-d3     ;1000
                or.w    d1,d0
                or.w    d2,d0
                not.w   d0
                and.w   d3,d0
                not.w   d0
                and.w   d0,-2(a2)       ; Erase
                movem.w (a2),d0-d3
                or.w    d1,d0
                or.w    d2,d0
                not.w   d0
                and.w   d3,d0
                not.w   d0
                and.w   d0,6(a2)        ; Erase
                lea     160-8(a2),a2    ; Next line
                dbra    d6,erase_8
                rts

erase_9:        movem.w (a2)+,d0-d3     ;1001
                or.w    d2,d1
                not.w   d1
                and.w   d1,d0
                and.w   d3,d0
                not.w   d0
                and.w   d0,-8(a2)
                and.w   d0,-2(a2)
                movem.w (a2),d0-d3
                or.w    d2,d1
                not.w   d1
                and.w   d1,d0
                and.w   d3,d0
                not.w   d0
                and.w   d0,(a2)
                and.w   d0,6(a2)
                lea     160-8(a2),a2    ; Next line
                dbra    d6,erase_9
                rts

erase_10:       movem.w (a2)+,d0-d3     ;1010
                or.w    d2,d0
                not.w   d0
                and.w   d1,d0
                and.w   d3,d0
                not.w   d0
                and.w   d0,-6(a2)
                and.w   d0,-2(a2)
                movem.w (a2),d0-d3
                or.w    d2,d0
                not.w   d0
                and.w   d1,d0
                and.w   d3,d0
                not.w   d0
                and.w   d0,2(a2)
                and.w   d0,6(a2)
                lea     160-8(a2),a2    ; Next line
                dbra    d6,erase_10
                rts

erase_11:       movem.w (a2)+,d0-d3     ;1011
                not.w   d2
                and.w   d1,d0
                and.w   d2,d0
                and.w   d3,d0
                not.w   d0
                and.w   d0,-8(a2)
                and.w   d0,-6(a2)
                and.w   d0,-2(a2)
                movem.w (a2),d0-d3
                not.w   d2
                and.w   d1,d0
                and.w   d2,d0
                and.w   d3,d0
                not.w   d0
                and.w   d0,(a2)
                and.w   d0,2(a2)
                and.w   d0,6(a2)
                lea     160-8(a2),a2    ; Next line
                dbra    d6,erase_11
                rts

erase_12:       movem.w (a2)+,d0-d3     ;1100
                or.w    d1,d0
                not.w   d0
                and.w   d2,d0
                and.w   d3,d0
                not.w   d0
                and.w   d0,-4(a2)
                and.w   d0,-2(a2)
                movem.w (a2),d0-d3
                or.w    d1,d0
                not.w   d0
                and.w   d2,d0
                and.w   d3,d0
                not.w   d0
                and.w   d0,4(a2)
                and.w   d0,6(a2)
                lea     160-8(a2),a2    ; Next line
                dbra    d6,erase_12
                rts

erase_13:       movem.w (a2)+,d0-d3     ;1101
                not.w   d1
                and.w   d1,d0
                and.w   d2,d0
                and.w   d3,d0
                not.w   d0
                and.w   d0,-8(a2)
                and.w   d0,-4(a2)
                and.w   d0,-2(a2)
                movem.w (a2),d0-d3
                not.w   d1
                and.w   d1,d0
                and.w   d2,d0
                and.w   d3,d0
                not.w   d0
                and.w   d0,(a2)
                and.w   d0,4(a2)
                and.w   d0,6(a2)
                lea     160-8(a2),a2    ; Next line
                dbra    d6,erase_13
                rts

erase_14:       movem.w (a2)+,d0-d3     ;1110
                not.w   d0
                and.w   d1,d0
                and.w   d2,d0
                and.w   d3,d0
                not.w   d0
                and.w   d0,-6(a2)
                and.w   d0,-4(a2)
                and.w   d0,-2(a2)
                movem.w (a2),d0-d3
                not.w   d0
                and.w   d1,d0
                and.w   d2,d0
                and.w   d3,d0
                not.w   d0
                and.w   d0,2(a2)
                and.w   d0,4(a2)
                and.w   d0,6(a2)
                lea     160-8(a2),a2    ; Next line
                dbra    d6,erase_14
                rts

erase_15:       move.w  (a2)+,d0        ;8 Plane 0 col 1
                and.w   (a2)+,d0        ;8 Plane 1 col 1
                and.w   (a2)+,d0        ;8 Plane 2 col 1
                and.w   (a2)+,d0        ;8 Plane 3 col 1
                move.w  (a2)+,d1        ;8 Plane 0 col 2
                and.w   (a2)+,d1        ;8 Plane 1 col 2
                and.w   (a2)+,d1        ;8 Plane 2 col 2
                and.w   (a2),d1         ;8 Plane 3 col 2
                not.w   d0              ;4
                not.w   d1              ;4
                and.w   d1,(a2)         ;8
                and.w   d1,-(a2)        ;12
                and.w   d1,-(a2)        ;12
                and.w   d1,-(a2)        ;12
                and.w   d0,-(a2)        ;12
                and.w   d0,-(a2)        ;12
                and.w   d0,-(a2)        ;12
                and.w   d0,-(a2)        ;12 = 180
                lea     160(a2),a2      ; Next line
                dbra    d6,erase_15
                rts
              ; ENDPART

*** Shades *********************************************************************

              ; >PART 'INFO Shades'

sprite_code equ base_adr

max_hline_size equ 60
max_spr_height equ 16
max_sprites equ 256
max_extension equ 20

track_size equ 1799
overflow equ 10

lea_opcode equ $00004fef;lea    xxxx(sp),sp
addq_opcode equ $0000508f;addq.l #x,sp
jmp_a7_opcode equ $00004ed7;jmp    (sp)
jmp_a5_opcode equ $4ef50000;jmp    (a5,d0.w)
jmp_l_opcode equ $00004ef9;jmp    xxxxxxxx.l
movel_opcode equ $00002e3c;move.l #xxxxxxxx,d7
movew_opcode equ $00003e3c;move.w #xxxx,d7
moveq_opcode equ $00007e00;moveq  #x,d7
move_era_offset_opc equ $000038fc;move.w #xxxx,(a4)+
move_era_screen_opc equ $000028cf;move.l sp,(a4)+
move_screen_adr equ $00002e41;move.l d1,sp

              ; ENDPART

init1_shades: ; >PART

                move.l  #sprite_code+$8000,sscreen1
                move.l  #sprite_code+$00010000,sscreen2
                move.l  #sprite_code+$00018000,sscreen3
                move.l  #sprite_code+$00020000,sscreen4

                movea.l info_tab_ptr,a0
                tst.l   (a0)
                bpl.s   info_ptrs_ok
                lea     info_ptrs,a0
info_ptrs_ok:   movea.l (a0)+,a1
                move.l  a0,info_tab_ptr

                move.l  (a1)+,sprite_ptr
                move.l  (a1)+,sprite_pal
                move.l  a1,sprite_info

                bsr     init_tracks
                bsr     init_current_track

                movea.l sprite_ptr,a0
                lea     sprite_dest,a1
                bsr     preshift_sprite

                lea     sprite_dest,a0
                move.l  #shade_opcode_1,d6
                move.l  #shade_opcode_2,d7
                bsr     code_sprite

                lea     sprite_dest,a0
                move.l  #shade_opcode_3,d6
                move.l  #shade_opcode_4,d7
                bsr     code_sprite2

                move.l  #shade_return,$0000000c.w

                rts
              ; ENDPART
init2_shades: ; >PART

                move.l  sscreen1,d0
                lsr.w   #8,d0
                move.l  d0,$ffff8200.w

                movea.l sscreen1,a0
                movea.l sscreen2,a1
                movea.l sscreen3,a2
                movea.l sscreen4,a3
                moveq   #0,d1
                move.w  #32000/4-1,d0
i2ss_l1:        move.l  d1,(a0)+
                move.l  d1,(a1)+
                move.l  d1,(a2)+
                move.l  d1,(a3)+
                dbra    d0,i2ss_l1

                rts
              ; ENDPART
init3_shades: ; >PART

                move.l  sprite_pal,shade_block+4
                moveq   #16-1,d0
i3s_l2:         bsr     wvbl
                move.l  #shade_block,fade_block
                bsr     fader
                dbra    d0,i3s_l2
                bsr     wvbl
                rts

shade_block:  DC.L no_pal
              DC.L 0
              DC.L current_pal
              DC.W 1
              DC.W 16-1

              ; ENDPART
exit_shades: ; >PART
                move.l  sprite_pal,shade_block2
                move.l  #no_pal,shade_block2+4

                moveq   #16-1,d0
e3s_l2:         bsr     wvbl
                move.l  #shade_block2,fade_block
                bsr     fader
                dbra    d0,e3s_l2
                bsr     wvbl
                rts

shade_block2: DC.L 0
              DC.L no_pal
              DC.L current_pal
              DC.W 1
              DC.W 16-1

              ; ENDPART
vbl_shades: ; >PART

**********************************************************************

                move.l  sscreen4,d0
                move.l  sscreen3,sscreen4
                move.l  sscreen2,sscreen3
                move.l  sscreen1,sscreen2
                move.l  d0,sscreen1
                lsr.w   #8,d0
                move.l  d0,$ffff8200.w

;; Switch to user mode, leaves me another register a7 !! ;;;;;;;;;;;;;

                move    #$0300,sr

;; Swap erase table pointers, 'coz of 2 screens. ;;;;;;;;;;;;;;;;;;;;;

                movea.l era_tab_ptr4,a4
                move.l  era_tab_ptr3,era_tab_ptr4
                move.l  era_tab_ptr2,era_tab_ptr3
                move.l  era_tab_ptr1,era_tab_ptr2
                move.l  a4,era_tab_ptr1

;; Check for tail end, if so then start erasing the last ones. ;;;;;;;

extension_ctr:  move.w  #0,d0
                addq.w  #1,d0
extension_quote:cmp.w   #0,d0
                bne     sprite_return3

;; Update erase buffers, for tail buffering. ;;;;;;;;;;;;;;;;;;;;;;;;;

                adda.l  era_tab_add,a4

;; Start erasing sprite, return at : sprite_return2 ;;;;;;;;;;;;;;;;;;

                lea     sprite_era_code,a5
                jmp     ehandler_opcode

;; Update tail counter. ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

sprite_return3: move.w  d0,extension_ctr+2

**********************************************************************
sprite_return2:

;; Update X1 sinus. ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

sinus_x1_ptr:   lea     0,a0
sinus_x1_speed: adda.w  #0,a0
                cmpa.l  #sprite_sinus_x+track_size*4,a0
                blt.s   sinus_x1_ok
                suba.l  #track_size*4,a0
sinus_x1_ok:    move.l  a0,sinus_x1_ptr+2

;; Update Y1 sinus. ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

sinus_y1_ptr:   lea     0,a1
sinus_y1_speed: adda.w  #0,a1
                cmpa.l  #sprite_sinus_y+track_size*2,a1
                blt.s   sinus_y1_ok
                suba.l  #track_size*2,a1
sinus_y1_ok:    move.l  a1,sinus_y1_ptr+2

;; Update X2 sinus. ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

sinus_x2_ptr:   lea     0,a2
sinus_x2_speed: adda.w  #0,a2
                cmpa.l  #sprite_sinus_x+track_size*4,a2
                blt.s   sinus_x2_ok
                suba.l  #track_size*4,a2
sinus_x2_ok:    move.l  a2,sinus_x2_ptr+2

;; Update Y2 sinus. ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

sinus_y2_ptr:   lea     0,a3
sinus_y2_speed: adda.w  #0,a3
                cmpa.l  #sprite_sinus_y+track_size*2,a3
                blt.s   sinus_y2_ok
                suba.l  #track_size*2,a3
sinus_y2_ok:    move.l  a3,sinus_y2_ptr+2

;; Set exit by creating an address error. ;;;;;;;;;;;;;;;;;;;;;;;;;;;;

                movea.l a0,a4
error_add:      adda.l  #0,a4
                addq.w  #1,(a4)
                move.l  a4,error_adr+2

;; Fix the X-sinussen. ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

                addq.l  #2,a0
                addq.l  #2,a2

;; Get and calc erase buffer address. ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

                movea.l era_tab_ptr1,a4
                adda.l  era_tab_add,a4

;; Start drawing sprites. Returns at : shade_return ;;;;;;;;;;;;;;;;;;

                lea     sprite_code,a5
                movea.l sscreen1,a6
                jmp     handler_opcode

**********************************************************************
shade_return:

;; Fix stack. ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

                lea     14(sp),sp

;; Set exit code in erase buffer. ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

                move.w  #sprite_return-sprite_era_code,(a4)+

;; Fix address error. ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

error_adr:      subq.w  #1,0

;; Update erase buffers. ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

era_ctr:        move.w  #4,d0
                subq.w  #1,d0
                beq     fix_era
                move.w  d0,era_ctr+2
                rts

fix_era:        move.w  #4,era_ctr+2
                move.l  era_tab_add,d0
                add.l   era_tab_add2,d0
                cmp.l   era_tab_add_end,d0
                blt.s   era_tab_add_ok
                moveq   #0,d0
era_tab_add_ok: move.l  d0,era_tab_add

**********************************************************************
                rts
              ; ENDPART

init_tracks: ; >PART

**** Initialize X track

                lea     sinus_table1,a0
                lea     sprite_sinus_x,a1
                move.w  #track_size-1,d0
sx_1:           move.w  (a0)+,d1
                lsr.w   #1,d1
                move.w  d1,d2
                and.w   #$000f,d1
xxx:            mulu    #max_hline_size*max_spr_height,d1
                move.w  d1,(a1)+
                and.w   #$fff0,d2
                lsr.w   #1,d2
                move.w  d2,(a1)+
                dbra    d0,sx_1

                lea     sprite_sinus_x,a0
                move.w  #track_size*(overflow-1)-1,d0
sx_2:           move.l  (a0)+,(a1)+
                dbra    d0,sx_2

**** Initialize Y track

                lea     sinus_table2,a0
                lea     sprite_sinus_y,a1
                move.w  #track_size-1,d0
sy_1:           move.w  (a0)+,d1
                lsr.w   #1,d1
                mulu    #160,d1
                move.w  d1,(a1)+
                dbra    d0,sy_1

                lea     sprite_sinus_y,a0
                move.w  #track_size*(overflow-1)-1,d0
sy_2:           move.w  (a0)+,(a1)+
                dbra    d0,sy_2

                rts

              ; ENDPART
init_current_track: ; >PART

                movea.l sprite_info,a0
                lea     handler_opcode,a1

                move.w  (a0)+,d0
                addq.w  #1,d0
                move.w  6(a0),d1
                addq.w  #2,d1
                mulu    d0,d1
                move.l  d1,error_add+2

                move.w  (a0)+,d1
                move.w  d1,extension_quote+2
                mulu    d0,d1
                mulu    #6,d1
                move.l  d1,era_tab_add_end
                mulu    #6,d0
                move.l  d0,era_tab_add
                move.l  d0,era_tab_add2

                lea     sprite_sinus_x,a2
                adda.w  (a0)+,a2
                move.l  a2,sinus_x1_ptr+2
                move.w  (a0)+,sinus_x1_speed+2
                move.w  (a0)+,2(a1)

                lea     sprite_sinus_x,a2
                adda.w  (a0)+,a2
                move.l  a2,sinus_x2_ptr+2
                move.w  (a0)+,sinus_x2_speed+2
                move.w  (a0)+,10(a1)

                lea     sprite_sinus_y,a2
                adda.w  (a0)+,a2
                move.l  a2,sinus_y1_ptr+2
                move.w  (a0)+,sinus_y1_speed+2
                move.w  (a0)+,6(a1)

                lea     sprite_sinus_y,a2
                adda.w  (a0)+,a2
                move.l  a2,sinus_y2_ptr+2
                move.w  (a0)+,sinus_y2_speed+2
                move.w  (a0)+,14(a1)

                clr.w   extension_ctr+2
                move.w  #jmp_l_opcode,sprite_return
                move.l  #sprite_return2,sprite_return+2

                move.l  #erase_table1,era_tab_ptr1
                move.l  #erase_table2,era_tab_ptr2
                move.l  #erase_table3,era_tab_ptr3
                move.l  #erase_table4,era_tab_ptr4

                lea     erase_table1,a0
                lea     erase_table2,a1
                lea     erase_table3,a2
                lea     erase_table4,a3
                move.w  #sprite_return-sprite_era_code,d0
                move.w  #max_sprites*3*max_extension-1,d1
era_init:       move.w  d0,(a0)+
                move.w  d0,(a1)+
                move.w  d0,(a2)+
                move.w  d0,(a3)+
                dbra    d1,era_init

                rts

              ; ENDPART
preshift_sprite: ; >PART
; in a0= sprite source adr
;    a1= sprite destination adr


                moveq   #16-1,d0
preshift_1:     move.w  (a0)+,(a1)+
                clr.w   (a1)+
                dbra    d0,preshift_1
                moveq   #15-1,d1
preshift_4:     lea     -16*4(a1),a0
                moveq   #16-1,d0
preshift_2:     move.l  (a0)+,(a1)+
                dbra    d0,preshift_2
                moveq   #16*2-1,d0
preshift_3:     roxr.w  (a0)+
                dbra    d0,preshift_3
                dbra    d1,preshift_4
                rts

              ; ENDPART
sort_sprite: ; >PART

                movea.l a1,a2
                moveq   #16-1,d1
sort_2:         move.l  (a0)+,d0
                beq.s   sort_next_line_l
                movea.l a1,a3
                moveq   #16-1,d2
sort_1:         cmp.l   (a3)+,d0
                beq.s   sort_line_found_l
                addq.w  #2,a3
                dbra    d2,sort_1
                move.l  d0,(a2)+
                move.w  #1,(a2)+
                bra.s   sort_next_line_l
sort_line_found_l:addq.w #1,(a3)+
sort_next_line_l:dbra   d1,sort_2

                movea.l a1,a2
                move.l  a1,d2
                moveq   #0,d1
                moveq   #16-1,d0
sort_3:         cmp.w   4(a2),d1
                bgt.s   sort_next
                move.w  4(a2),d1
                move.l  (a2),d2
sort_next:      addq.l  #6,a2
                dbra    d0,sort_3

                lea     -16*4(a0),a0
                movea.l a0,a2
sort_5:         cmp.l   (a2)+,d2
                bne.s   sort_5
                move.l  a2,d2
                sub.l   a0,d2
                subq.l  #4,d2

                moveq   #16-1,d0
sort_4:         move.l  0(a0,d2.w),(a1)+
                lea     16*4(a0),a0
                dbra    d0,sort_4

                rts
              ; ENDPART
code_sprite: ; >PART

                lea     sprite_code,a1
                lea     sprite_draw_list,a2

                moveq   #0,d5

                moveq   #16-1,d1
code_loop2:     move.l  a1,(a2)+
                move.w  #move_screen_adr,(a1)+
                move.w  #move_era_offset_opc,(a1)+
                move.w  d5,(a1)+
                move.w  #move_era_screen_opc,(a1)+
                moveq   #16-1,d2
code_loop1:     move.l  (a0)+,d0
                beq     code_next_line
                tst.w   d0
                beq     code_left_line
                swap    d0
                tst.w   d0
                beq     code_right_line

                move.w  #movel_opcode,(a1)+
                move.l  d0,(a1)+
                movea.l d6,a5
                bsr     copy_code
                bra     code_next_line

code_right_line:cmpi.w  #lea_opcode,-4(a1)
                bne.s   code_right_add
                addq.w  #8,-2(a1)
                bra.s   code_right_lea
code_right_add: move.w  #addq_opcode,(a1)+
code_right_lea: swap    d0
                move.w  #movew_opcode,(a1)+
                move.w  d0,(a1)+
                movea.l d7,a5
                bsr     copy_code
                subq.w  #8,-2(a1)
                bra     code_next_line

code_left_line: swap    d0
                move.w  #movew_opcode,(a1)+
                move.w  d0,(a1)+
                movea.l d7,a5
                bsr     copy_code

code_next_line: cmpi.w  #lea_opcode,-4(a1)
                beq.s   code_next_lea
                move.w  #lea_opcode,(a1)+
                clr.w   (a1)+
code_next_lea:  addi.w  #160,-2(a1)
                dbra    d2,code_loop1

                subq.l  #4,a1
                lea     handler_opcode,a5
code_handler:   move.w  (a5)+,(a1)+
                cmpi.w  #jmp_a7_opcode,-2(a1)
                bne.s   code_handler

                move.w  #max_hline_size*16,d2
                add.w   d2,d5

                move.l  a1,d0
                sub.l   -4(a2),d0
                sub.w   d0,d2
                adda.w  d2,a1
                dbra    d1,code_loop2

                movea.l -16*4(a2),a4
                moveq   #0,d5
                moveq   #16-1,d0
code_loop3:     move.l  a1,(a2)+
                move.w  (a4)+,(a1)+
                move.w  #addq_opcode,(a1)+
                move.l  (a4)+,(a1)+
                move.w  d5,-2(a1)
                move.w  #(max_hline_size*16-2)/2-4,d1
code_copy2:     move.w  (a4)+,(a1)+
                dbra    d1,code_copy2
                add.w   #max_hline_size*16,d5
                addq.l  #2,a4
                dbra    d0,code_loop3
                rts

copy_code:      move.w  (a5)+,(a1)+
                cmpi.w  #lea_opcode,-4(a1)
                bne.s   copy_code
                rts

              ; ENDPART
code_sprite2: ; >PART

                lea     sprite_era_code,a1
                lea     sprite_backerase_list,a2

                moveq   #16-1,d1
ecode_loop2:    move.l  a1,(a2)+

                moveq   #16-1,d2
ecode_loop1:    move.l  (a0)+,d0
                beq     ecode_next_line
                tst.w   d0
                beq     ecode_left_line
                swap    d0
                tst.w   d0
                beq     ecode_right_line

                move.w  #movel_opcode,(a1)+
                move.l  d0,(a1)+
                movea.l d6,a5
                bsr     copy_code
                bra     ecode_next_line

ecode_right_line:cmpi.w #lea_opcode,-4(a1)
                bne.s   ecode_right_add
                addq.w  #8,-2(a1)
                bra.s   ecode_right_lea
ecode_right_add:move.w  #addq_opcode,(a1)+
ecode_right_lea:swap    d0
                move.w  #movew_opcode,(a1)+
                move.w  d0,(a1)+
                movea.l d7,a5
                bsr     copy_code
                subq.w  #8,-2(a1)
                bra     ecode_next_line

ecode_left_line:swap    d0
                move.w  #movew_opcode,(a1)+
                move.w  d0,(a1)+
                movea.l d7,a5
                bsr     copy_code

ecode_next_line:cmpi.w  #lea_opcode,-4(a1)
                beq.s   ecode_next_lea
                move.w  #lea_opcode,(a1)+
                clr.w   (a1)+
ecode_next_lea: addi.w  #160,-2(a1)
                dbra    d2,ecode_loop1

                subq.l  #4,a1
                lea     ehandler_opcode,a5
ecode_handler:  move.w  (a5)+,(a1)+
                cmpi.l  #jmp_a5_opcode,-4(a1)
                bne.s   ecode_handler

                move.w  #max_hline_size*16,d2
                move.l  a1,d0
                sub.l   -4(a2),d0
                sub.w   d0,d2
                adda.w  d2,a1
                dbra    d1,ecode_loop2


                rts

              ; ENDPART

              ; >PART 'shade opcodes'
shade_opcode_1: movem.w (sp),d0-d6      ;40
                eor.w   d7,(sp)+        ;12
                and.w   d0,d7           ;4
                eor.w   d7,(sp)+        ;12
                and.w   d1,d7           ;4
                eor.w   d7,(sp)+        ;12
                and.w   d2,d7           ;4
                swap    d7              ;4
                eor.l   d7,(sp)+        ;20
                and.w   d4,d7           ;4
                eor.w   d7,(sp)+        ;12
                and.w   d5,d7           ;4
                eor.w   d7,(sp)+        ;12
                and.w   d6,d7           ;4
                eor.w   d7,(sp)         ;12
                lea     -14(sp),sp      ;8

*** Opcodes for the drawing of only 1 column

shade_opcode_2: movem.w (sp),d0-d2      ;24
                eor.w   d7,(sp)+        ;12
                and.w   d0,d7           ;4
                eor.w   d7,(sp)+        ;12
                and.w   d1,d7           ;4
                eor.w   d7,(sp)+        ;12
                and.w   d2,d7           ;4
                eor.w   d7,(sp)         ;12
                lea     -6(sp),sp       ;8

*** Opcodes for the backerasing of 2 full columns

shade_opcode_3: movem.w (sp),d0-d6      ;40
                eor.w   d7,d0           ;4
                and.w   d0,d7           ;4
                eor.w   d7,d1           ;4
                and.w   d1,d7           ;4
                eor.w   d7,d2           ;4
                and.w   d2,d7           ;4
                eor.w   d7,d3           ;4
                swap    d7              ;4
                eor.w   d7,d4           ;4
                and.w   d4,d7           ;4
                eor.w   d7,d5           ;4
                and.w   d5,d7           ;4
                eor.w   d7,d6           ;4
                and.w   d6,d7           ;4
                movem.w d0-d6,(sp)      ;36
                eor.w   d7,14(sp)       ;16
                lea     0(sp),sp        ;8

*** Opcodes for the backerasing of only 1 column

shade_opcode_4: movem.w (sp),d0-d3      ;28  ;=> 92 per y step
                eor.w   d7,d0           ;4
                and.w   d0,d7           ;4
                eor.w   d7,d1           ;4
                and.w   d1,d7           ;4
                eor.w   d7,d2           ;4
                and.w   d2,d7           ;4
                eor.w   d7,d3           ;4
                movem.w d0-d3,(sp)      ;24
                lea     0(sp),sp        ;8

*** Opcodes for the erasing of 2 full columns

shade_opcode_5: movem.l d0-d3,(sp)
                lea     0(sp),sp

*** Opcodes for the erasing of only 1 column

shade_opcode_6: move.l  d0,(sp)+
                move.l  d0,(sp)
                lea     -4(sp),sp

              ; ENDPART
              ; >PART 'handler opcodes'
handler_opcode: lea     $1234(a0),a0    ;8  ;update x1
                lea     $1234(a1),a1    ;8  ;update y1
                lea     $1234(a2),a2    ;8  ;update x2
                lea     $1234(a3),a3    ;8  ;update y2
                move.l  a6,d1           ;4
                move.l  a5,d0           ;4
                add.w   (a0)+,d0        ;8
                add.w   (a2)+,d0        ;8
                add.w   (a0),d1         ;8
                add.w   (a1),d1         ;8
                add.w   (a2),d1         ;8
                add.w   (a3),d1         ;8
                movea.l d0,sp           ;4
                jmp     (sp)            ;8           ;=> 100
              ; ENDPART
              ; >PART 'era handler opcodes'
ehandler_opcode:move.w  (a4)+,d0
                movea.l (a4)+,sp
                jmp     0(a5,d0.w)
              ; ENDPART

*** DATA Segment ***************************************************************

              data
              ; >PART 'DATA Sequencer'

              ; BASE DC.W,sequence_routs

sequence_list:
              dc.w seq_delay-sequence_routs, 365
              dc.w seq_jurie-sequence_routs, 50*6; red dots

              dc.w seq_story-sequence_routs, 50*25; Travellers
              dc.w seq_story-sequence_routs, 50*20; Portal
              dc.w seq_jurie-sequence_routs, 50*6; red/yellow checkered balls
              dc.w seq_showpic-sequence_routs, 50*7

              dc.w seq_story-sequence_routs, 50*12; Intro
              dc.w seq_jurie-sequence_routs, 50*6
              dc.w seq_story-sequence_routs, 50*7; Main menu
              dc.w seq_shades-sequence_routs, 50*12
              dc.w seq_story-sequence_routs, 50*9; Chip Mon II
              dc.w seq_jurie-sequence_routs, 50*8
              dc.w seq_story-sequence_routs, 50*10; Crapman, the game for real heroes
              dc.w seq_shades-sequence_routs, 50*4
              dc.w seq_story-sequence_routs, 50*16; Credits screen
              dc.w seq_jurie-sequence_routs, 50*8
              dc.w seq_story-sequence_routs, 50*8; Having a period in 3D space
              dc.w seq_shades-sequence_routs, 50*8
              dc.w seq_story-sequence_routs, 50*8; Odessey
              dc.w seq_jurie-sequence_routs, 50*8
              dc.w seq_story-sequence_routs, 50*8; Pajaro
              dc.w seq_shades-sequence_routs, 50*8

              dc.w seq_story-sequence_routs, 50*23; Sweet as drizzle ...
              dc.w seq_story-sequence_routs, 50*23; Just read

              dc.w seq_jurie-sequence_routs, 50*4

              dc.w seq_story-sequence_routs, 50*25; The fruit and the core
              dc.w seq_story-sequence_routs, 50*16
              dc.w seq_story-sequence_routs, 50*25
              dc.w seq_story-sequence_routs, 50*20

              dc.w seq_shades-sequence_routs, 50*6
              dc.w seq_story-sequence_routs, 50*15
              dc.w seq_jurie-sequence_routs, 50*4
              dc.w seq_story-sequence_routs, 50*12
              dc.w seq_shades-sequence_routs, 50*6
              dc.w seq_story-sequence_routs, 50*15

              dc.w seq_jurie-sequence_routs, 50*4
              dc.w seq_story-sequence_routs, 50*15; Square
              dc.w seq_story-sequence_routs, 50*4; Confusius

              dc.w seq_shades-sequence_routs, 50*6

              dc.w seq_story-sequence_routs, 50*16
              dc.w seq_story-sequence_routs, 50*13
              dc.w seq_story-sequence_routs, 50*15

sequence_loop: dc.w seq_showpic-sequence_routs, 50*10
              dc.w -1
              ; BASE DC.W,OFF

sequence_routs:

seq_showpic:  DC.L init1_intro_pic
              DC.L init2_intro_pic
              DC.L init3_intro_pic
              DC.L vbl_intro_pic
              DC.L exit_intro_pic

seq_story:    DC.L init1_story
              DC.L init2_story
              DC.L init3_story
              DC.L vbl_story
              DC.L exit_story

seq_jurie:    DC.L init1_jurie
              DC.L init2_jurie
              DC.L init3_jurie
              DC.L vbl_jurie
              DC.L exit_jurie

seq_shades:   DC.L init1_shades
              DC.L init2_shades
              DC.L init3_shades
              DC.L vbl_shades
              DC.L exit_shades

seq_delay:    DC.L init1_delay
              DC.L init2_delay
              DC.L init3_delay
              DC.L vbl_delay
              DC.L exit_delay

              ; ENDPART
              ; PART 'DATA Intro Picture'

pic_ptr:      DS.L 1
pic_ptr2:     DS.L 1
pic_list_ptr: DC.L pic_list

pic_list:     DC.L intro_pic
              DC.L photo1_pic
              DC.L photo2_pic
              DC.L photo3_pic
              DC.L barcode_pic
              DC.L -1

intro_pic: incbin "CHINTMP2.CA1"
              EVEN
barcode_pic: incbin "BARCODE.CA1"
              EVEN
photo1_pic: incbin "PHOTOT_1.CA1"
              EVEN
photo2_pic: incbin "PHOTOT_2.CA1"
              EVEN
photo3_pic: incbin "PHOTOT_3.CA1"
              EVEN

              ; ENDPART
              ; >PART 'DATA Story Writer'

story_pal_ptr:DC.L story_pals

story_pals:   DC.L story_pal1   ; Travellers...
              DC.L story_pal1   ; Portal...

              DC.L story_pal3   ; Intro
              DC.L story_pal2   ; Main menu
              DC.L story_pal4   ; Chip Mon
              DC.L story_pal5   ; Crapman
              DC.L story_pal3   ; Credits
              DC.L story_pal5   ; Having a period in 3D space
              DC.L story_pal4   ; Odessey
              DC.L story_pal2   ; Pajaro

              DC.L story_pal5   ; Sweet as drizzle...
              DC.L story_pal5   ; Just read...

              DC.L story_pal1   ; The
              DC.L story_pal1   ; Fruit
              DC.L story_pal1   ; and the
              DC.L story_pal1   ; Core

              DC.L story_pal3   ; Crapman
              DC.L story_pal3   ; Crapman
              DC.L story_pal3   ; Crapman

              DC.L story_pal2   ; Square
              DC.L story_pal2   ; Confusius

              DC.L story_pal4   ; Crapman
              DC.L story_pal4   ; Crapman
              DC.L story_pal4   ; Crapman

              DC.L -1

story_pal1:   DC.W $0000,$0001,$0002,$0003 ; Orange/Gold
              DC.W $0200,$0200,$0200,$0200
              DC.W $0410,$0410,$0410,$0410
              DC.W $0620,$0620,$0620,$0620

story_pal2:   DC.W $0000,$0001,$0002,$0003 ; Yellow
              DC.W $0120,$0120,$0120,$0120
              DC.W $0431,$0431,$0431,$0431
              DC.W $0752,$0752,$0752,$0752

story_pal3:   DC.W $0000,$0001,$0002,$0003 ; Green
              DC.W $0010,$0010,$0010,$0010
              DC.W $0031,$0031,$0031,$0031
              DC.W $0253,$0253,$0253,$0253

story_pal4:   DC.W $0000,$0001,$0002,$0003 ; Pinky
              DC.W $0201,$0201,$0201,$0201
              DC.W $0402,$0402,$0402,$0402
              DC.W $0712,$0712,$0712,$0712

story_pal5:   DC.W $0000,$0001,$0002,$0003 ; Light-blue
              DC.W $0013,$0013,$0013,$0013
              DC.W $0135,$0135,$0135,$0135
              DC.W $0257,$0257,$0257,$0257

prop_table:   DC.W 4
              DC.W 4,5,8,1,1,1,2,4,4,1,1,2,5,2,6,6,5,7,6,7,7,5,5,6,6,3,3,1,1,1,5,1
              DC.W 8,7,9,9,7,8,9,9,4,5,8,7,11,9,9,7,9,8,7,8,8,7,10,9,8,9
              DC.W 1,1,1,1,1,1
              DC.W 5,6,5,6,5,6,7,6,4,6,6,3,10,7,6,7,6,5,5,5,6
              DC.W 5,8,6,7,6

storytxt_ptr: DC.L storytxt_tab

storytxt_tab: incbin "STORYTXT.BIN"
              DC.B -3
              EVEN

raw_chars: incbin "TINYFONT.BIN"
              dcb.w 11*4,0

raw_counter: incbin "COUNTER.BIN"
              dcb.l 9,0

raw_back: incbin "BACKGRND.BIN"
ext_back:     DS.B 16000
              EVEN
              ; ENDPART
              ; >PART 'DATA Jurie'

; Draw_5 en/of Erase_5 werken dus om de een of andere duistere reden niet.
; Mocht je de fout vinden en deze beiden weer in de lijst zetten, moet je
; de palette-cycle-routine aanpassen zodat er 30 i.p.v 28 bytes worden
; gecycled.

drawerase:    DC.L ed1+2,erase_1
              DC.L ed2+2,erase_2
              DC.L ed3+2,erase_3
              DC.L ed4+2,erase_4
;               dc.l ed5+2,erase_5
              DC.L ed6+2,erase_6
              DC.L ed7+2,erase_7
              DC.L ed8+2,erase_8
              DC.L ed9+2,erase_9
              DC.L ed10+2,erase_10
              DC.L ed11+2,erase_11
              DC.L ed12+2,erase_12
              DC.L ed13+2,erase_13
              DC.L ed14+2,erase_14
              DC.L ed15+2,erase_15

track_list_ptr:DC.L track_list
track_list:   DC.L jurie_track2,jurie_pal1,jurie_sprite1,40
              DC.L jurie_track4,jurie_pal3,jurie_sprite3,40
              DC.L jurie_track5,jurie_pal4,jurie_sprite2,40
              DC.L jurie_track6,jurie_pal1,jurie_sprite4,40
              DC.L jurie_track7,jurie_pal2,jurie_sprite2,40
              DC.L jurie_track8,jurie_pal3,jurie_sprite3,40
              DC.L -1

; Dit zijn de verschillende shapes.
; Kies er een at random zou ik zeggen.

jurie_sprite1:DC.W 1-1          ; Dot
              DC.W %0001000000000000

jurie_sprite2:DC.W 8-1          ; Filled Ball
              DC.W %0011110000000000
              DC.W %0111111000000000
              DC.W %1111111100000000
              DC.W %1111111100000000
              DC.W %1111111100000000
              DC.W %1111111100000000
              DC.W %0111111000000000
              DC.W %0011110000000000

jurie_sprite3:DC.W 8-1          ; Checkered Ball
              DC.W %0010100000000000
              DC.W %0101010000000000
              DC.W %1010101000000000
              DC.W %0101010100000000
              DC.W %1010101000000000
              DC.W %0101010100000000
              DC.W %0010101000000000
              DC.W %0001010000000000

jurie_sprite4:DC.W 4-1          ; Small ball
              DC.W %0111110000000000
              DC.W %1111111000000000
              DC.W %1111111000000000
              DC.W %0111110000000000

; Dit zijn de twee paletten die ik heb gebruikt. Het ziet er vast fantastisch
; uit als je de ene naar de andere laat overlopen, maar ik had geen zin om na
; te denken over hoe je dat doet tijdens het cyclen.

jurie_pal4:   DC.W 1,2,3,4,5,6,7 ; Blue - Cyan
              DC.W $0017,$0027,$0037,$0047,$0057,$0067,$0077
              DC.W 1,2,3,4,5,6,7
              DC.W $0017,$0027,$0037,$0047,$0057,$0067

jurie_pal3:   DC.W $0100,$0200,$0300,$0400,$0500,$0600,$0700 ; Red - Yellow
              DC.W $0710,$0720,$0730,$0740,$0750,$0760,$0770
              DC.W $0100,$0200,$0300,$0400,$0500,$0600,$0700
              DC.W $0710,$0720,$0730,$0740,$0750,$0760

jurie_pal2:   DC.W $0001,$0002,$0003,$0004,$0005,$0006,$0007 ; Blue - Purple
              DC.W $0107,$0207,$0307,$0407,$0507,$0607,$0707
              DC.W $0001,$0002,$0003,$0004,$0005,$0006,$0007
              DC.W $0107,$0207,$0307,$0407,$0507,$0607,$0707

jurie_pal1:   DC.W $0100,$0200,$0300,$0400,$0500,$0601,$0702 ; Red - Pink
              DC.W $0703,$0704,$0705,$0706,$0716,$0727,$0747
              DC.W $0100,$0200,$0300,$0400,$0500,$0601,$0702
              DC.W $0703,$0704,$0705,$0706,$0716,$0727

jurie_pal5:   DC.W $0100,$0200,$0300,$0400,$0500,$0600,$0700 ; Heart
              DC.W $0710,$0720,$0730,$0740,$0750,$0760,$0770
              DC.W $0100,$0200,$0300,$0400,$0500,$0600,$0700
              DC.W $0710,$0720,$0730,$0740,$0750,$0760,$0770

jurie_track2: incbin "TRACK2.BIN"
;jurie_track3:   ibytes 'TRACK3.BIN'
jurie_track4: incbin "TRACK4.BIN"
jurie_track5: incbin "TRACK5.BIN"
jurie_track6: incbin "TRACK6.BIN"
jurie_track7: incbin "TRACK7.BIN"
jurie_track8: incbin "TRACK8.BIN"

              ; ENDPART
              ; >PART 'DATA Shades'

sscreen1:     DC.L (start_x+$00020000)&$ffff0000
sscreen2:     DC.L (start_x+$00020000)&$ffff0000
sscreen3:     DC.L (start_x+$00020000)&$ffff0000
sscreen4:     DC.L (start_x+$00020000)&$ffff0000

info_tab_ptr: DC.L info_ptrs
info_ptrs:    DC.L info_tab1,info_tab2
              DC.L test,testb,testa,testc,testd
              DC.L -1

test:         DC.L shade_sprite2
              DC.L shade_pal4
              DC.W 20,8
              DC.W $0384*4,$0010*4,$005a*4-2
              DC.W $0384*4,$0000*4,$005a*4-2
              DC.W $01c2*2,$0010*2,$005a*2
              DC.W $01c2*2,$0000*2,$005a*2

testd:        DC.L shade_sprite2
              DC.L shade_pal5
              DC.W 20,10
              DC.W $0384*4,$0002*4,$005a*4-2
              DC.W $0384*4,$0010*4,$0000*4-2
              DC.W $01c2*2,$0002*2,$005a*2
              DC.W $01c2*2,$0010*2,$0000*2

testc:        DC.L shade_sprite1
              DC.L shade_pal5
              DC.W 120,8
              DC.W $0384*4,$0012*4,$000f*4-2
              DC.W $0000*4,$0001*4,$000e*4-2
              DC.W $0100*2,$0012*2,$000f*2
              DC.W $0000*2,$0010*2,$0004*2

testb:        DC.L shade_sprite1
              DC.L shade_pal3
              DC.W 100,8
              DC.W $001e*4,$0010*4,$0010*4-2
              DC.W $0625*4,$0008*4,$0010*4-2
              DC.W $011e*2,$0012*2,$001d*2
              DC.W $0625*2,$0010*2,$0023*2

testa:        DC.L shade_sprite1
              DC.L shade_pal6
              DC.W 120,18
              DC.W $0620*4,$0000*4,$0010*4-2
              DC.W $0620*4,$000b*4,$0010*4-2
              DC.W $0000*2,$0008*2,$0012*2
              DC.W $0000*2,$0008*2,$0012*2

info_tab1:    DC.L shade_sprite1
              DC.L shade_pal2
              DC.W 100,6
              DC.W $001e*4,$0008*4,$0012*4-2 ;x1 start pos, vbl add, shade add
              DC.W $001f*4,$0010*4,$0012*4-2 ;x2
              DC.W $001e*2,$0014*2,$0024*2 ;y1
              DC.W $0625*2,$0018*2,$0024*2 ;y2

info_tab2:    DC.L shade_sprite2
              DC.L shade_pal1
              DC.W 20,9
              DC.W $001e*4,$0010*4,$0020*4-2
              DC.W $0625*4,$0010*4,$0010*4-2
              DC.W $011e*2,$0010*2,$001d*2
              DC.W $0625*2,$0010*2,$0010*2

info_tab3:    DC.L shade_sprite2
              DC.L shade_pal1
              DC.W 20,5
              DC.W $001e*4,$0010*4,$0020*4-2
              DC.W $0625*4,$0012*4,$0010*4-2
              DC.W $001e*2,$0012*2,$0020*2
              DC.W $0625*2,$0010*2,$0010*2


shade_pal1:   DC.W $0000,$0001,$0002,$0003,$0004,$0005,$0006,$0007
              DC.W $0007,$0007,$0006,$0005,$0004,$0003,$0002,$0001

shade_pal2:   DC.W $0000,$0010,$0020,$0030,$0040,$0050,$0060,$0070
              DC.W $0070,$0070,$0060,$0050,$0040,$0030,$0020,$0010

shade_pal3:   DC.W $0000,$0100,$0200,$0300,$0400,$0500,$0600,$0700
              DC.W $0700,$0700,$0600,$0500,$0400,$0300,$0200,$0100

shade_pal4:   DC.W $0000,$0110,$0220,$0330,$0440,$0550,$0660,$0770
              DC.W $0770,$0770,$0660,$0550,$0440,$0330,$0220,$0110

shade_pal5:   DC.W $0000,$0100,$0200,$0300,$0410,$0520,$0630,$0740
              DC.W $0750,$0740,$0630,$0520,$0410,$0300,$0200,$0100

shade_pal6:   DC.W $0000,$0002,$0103,$0204,$0315,$0426,$0537,$0647
              DC.W $0757,$0647,$0537,$0426,$0315,$0204,$0103,$0002

shade_sprite1:DC.W %0110000000000000
              DC.W %1111000000000000
              DC.W %1111000000000000
              DC.W %0110000000000000
              DS.W 14

shade_sprite2:DC.W %0000011111100000
              DC.W %0001111111111000
              DC.W %0011111111111100
              DC.W %0111111111111110
              DC.W %0111111111111110
              DC.W %1111111111111111
              DC.W %1111111111111111
              DC.W %1111111111111111
              DC.W %1111111111111111
              DC.W %1111111111111111
              DC.W %1111111111111111
              DC.W %0111111111111110
              DC.W %0111111111111110
              DC.W %0011111111111100
              DC.W %0001111111111000
              DC.W %0000011111100000

sinus_table1: incbin "TRACK_X.BIN"
              EVEN
sinus_table2: incbin "TRACK_Y.BIN"
              EVEN

              ; ENDPART
              ; PART 'DATA Music'

              ; PATH /Users/thomas/Projects/Atari/Megademo/Credits.ssd
music_player: incbin "CM2_PLAY.BIN"
              EVEN
music: incbin "DEAD.SNG"
              EVEN
              ; ENDPART

*** BSS Segment ****************************************************************

              bss
              ; >PART ' BSS Storage'
              DS.B 1024
stack2:       DS.L 1
              DS.B 1024
stack:        DS.L 1

start_bss:

              if system
store_screen: DS.W 3+16
store_mfp:    DS.W 5+7*2
              endif

              ; ENDPART
              ; >PART ' BSS Sequencer'

sequence_block:
sequence_ptr: DS.L 1
vbl_routine:  DS.L 1
sequence_timer:DS.W 1
sequence_timer2:DS.W 1
old_routines: DS.L 5
new_routines: DS.L 5

              ; ENDPART
              ; >PART ' BSS General'
no_pal:       DS.W 16*2
current_pal:  DS.W 16
start_up_pal: DS.W 16
vbl_ctr:      DS.W 1

fade_block:   DS.L 1
temp_pal_buffer:DS.W 16*16
              ; ENDPART
              ; >PART ' BSS Story Writer'

back_ptr:     DS.L 1

story_cnt:    DS.W 1
story_cnt2:   DS.W 1
story_cnt3:   DS.W 1
countr_frame: DS.W 1

cursor_adr:   DS.L 1
tempwidth_ptr:DS.L 1
tempwidth_buf:DS.W 11

endstory_flag:DS.W 1

back_code:    DS.W (200*20)*2+1

temp_story_buffer:DS.B 16000*2
              ; ENDPART
              ; >PART ' BSS Jurie'
yuri_height:  DS.W 1

track_ptr:    DS.L 1
yuri_screen:  DS.L 1
screen_ptrs:  DS.L 4
palette:      DS.W 16
screen_index: DS.W 1

jurie_pal_ptr:DS.L 1
jurie_pal:    DS.W 31

colour_index: DS.W 1
sprite_base:  DS.L 128*2*2
sprite_base2: DS.L 128*2*2

; Dit zijn koordinaat-omreken-tabellen
x_calc:       DS.L 320
y_calc:       DS.W 200
cur_coords:   DS.L 2*max_width

              ; ENDPART
              ; >PART ' BSS Shades'

era_tab_ptr1: DS.L 1
era_tab_ptr2: DS.L 1
era_tab_ptr3: DS.L 1
era_tab_ptr4: DS.L 1

sprite_pal:   DS.L 1
sprite_ptr:   DS.L 1
sprite_info:  DS.L 1

era_tab_add:  DS.L 1
era_tab_add2: DS.L 1
era_tab_add_end:DS.L 1

temp_buffer:

erase_table1 equ temp_buffer
erase_table2 equ erase_table1+max_sprites*3*max_extension*2
erase_table3 equ erase_table2+max_sprites*3*max_extension*2
erase_table4 equ erase_table3+max_sprites*3*max_extension*2

sprite_dest equ erase_table4+max_sprites*3*max_extension*2
sprite_draw_list equ sprite_dest+16*4*16
sprite_backerase_list equ sprite_draw_list+16*4*2
sprite_era_code equ sprite_backerase_list+16*4*2
sprite_return equ sprite_era_code+max_hline_size*max_spr_height*16
sprite_sinus_x equ sprite_return+6
sprite_sinus_y equ sprite_sinus_x+4*track_size*overflow+10
end_buf equ sprite_sinus_y+2*track_size*overflow+10
              DS.B (end_buf-temp_buffer)


              ; ENDPART
              ; >PART ' BSS Screens'
screen1:      DS.L 1
screen2:      DS.L 1
              ; ENDPART

start_x:      DS.B ($00040000)
end_bss:

*** End Source *****************************************************************
              END
