
********************************************************************************
*                                                                              *
*                                                                              *
*                       Introscreen for our demo                               *
*                                                                              *
*                                                                              *
*                                                                              *
*    Concept & design   Eric Zomer, Joris de Man                               *
*    Programming        Thomas van der Heijden                                 *
*    Graphic design     Eric Zomer                                             *
*    Graphics           Eric Zomer, Joris de Man, John de Wit,                 *
*                       Erik Winkels, Sasja Barentsen                          *
*    Music              Joris de Man                                           *
*                                                                              *
*                                                                              *
*                                                                              *
*    (c)1993 Synergy Software Development, The Hague, The Netherlands          *
*                                                                              *
*                                                                              *
********************************************************************************


                ; >PART 'Constants'
screen_size equ 200*160
                ; endpart

TRUE equ -1
FALSE equ 0

system equ 1
                ; PATH /Users/thomas/Projects/Atari/Megademo/HARTBEAT.SSD/BINARY

                text
base: ; >PART
                if system
                bsr.s   go_super
                move    #$2700,sr
                lea     stack,sp
                bsr.s   save_regs
                bsr     clear_regs
                bsr     flush_keyboard
                bsr     main
exit2:          bsr     clear_regs
                bsr     rest_regs
                bsr     flush_keyboard
                bra.s   go_user

;----------------------------------------------------------;
go_super:       clr.l   -(sp)
                move.w  #32,-(sp)
                trap    #1
                addq.l  #6,sp
                move.l  d0,go_user+2
                rts
;----------------------------------------------------------;
go_user:        pea     0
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
                lea     rte_rout(pc),a1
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

return_adr:     ds.l 1

                endif

clear_bss:      lea     start_bss,a0
                move.l  #end_bss-start_bss-1,d0
                move.w  d0,d1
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

;----------------------------------------------------------;
flush_keyboard:
                btst    #0,$fffffc00.w
                beq.s   no_flush
                move.b  $fffffc02.w,d0
                bra.s   flush_keyboard
no_flush:       rts
;----------------------------------------------------------;
                ; endpart
                ; >PART 'text'
                dc.b "Welcome to the IntroScreen of the -=>Synergy<=- "
                dc.b "Megademo. As you can see this demo has no real protection, "
                dc.b "only a Lamer's Lock and some low memory .w accesses. "
                dc.b "Most graphics are Crackart files, so if you want to look at them "
                dc.b "search for the CA1 header. You won't find any usefull code in "
                dc.b "this screen, so if you're after some interesting routines I suggest you continue your quest. "
                dc.b "B.A.T"
                even
                ; endpart

; possible new values
; $4e8 = max vol
; $554 = max left
; $514 = max right
; $486 = 0db treble
; $446 = 0db bass

main:           bsr     decrypt_mod
                lea     module,a0
                move.w  #15000,d0
                moveq   #1,d1
                moveq   #0,d2
                jsr     mod_player
                bsr.s   fade_out
                bsr     init_screens
                bsr     init_fades
                jsr     mod_player+4
                bsr     init_mfp

                bsr     do_texts
                bsr     do_logos
                bsr     do_texts
                bsr     timer
                bsr     finish
                bsr     timer
                rts

exit:           bsr.s   fade_out2
                bsr     finish
                bra     exit2

fade_out: ; >PART
                movem.l $ffff8240.w,d0-d7
                movem.l d0-d7,start_up_pal

                lea     start_up_pal,a0
                move.l  #$07770777,d0
                moveq   #8-1,d1
fo_loop1:       and.l   d0,(a0)+
                dbra    d1,fo_loop1

                lea     start_up_pal,a0
                lea     fade_out_fades,a1
                moveq   #16,d6
                bsr     precalc_fades

                lea     fade_out_fades+15*32,a0
                moveq   #16-1,d0
fo_loop2:       stop    #$2300
                movem.l (a0),d1-d7/a1
                movem.l d1-d7/a1,$ffff8240.w
                lea     -32(a0),a0
                dbra    d0,fo_loop2

                rts

fade_out2:      movem.l current_pal(pc),d0-d6/a0
                movem.l d0-d6/a0,start_up_pal

                lea     start_up_pal,a0
                lea     fade_out_fades,a1
                moveq   #16,d6
                bsr     precalc_fades

                lea     fade_out_fades+15*32,a0
                moveq   #16-1,d0
fo_loop3:       bsr     wvbl
                movem.l (a0),d1-d6/a1-a2
                movem.l d1-d6/a1-a2,current_pal
                lea     -32(a0),a0
                dbra    d0,fo_loop3
                rts

                ; endpart
finish: ; >PART

                movea.l screen1,a0
                movea.l screen2,a1
                lea     synergy_logo+34,a2
                moveq   #0,d2
                move.w  #(40*160)/8-1,d0
loop4:          move.l  d2,(a0)+
                move.l  d2,(a1)+
                move.l  d2,(a0)+
                move.l  d2,(a1)+
                dbra    d0,loop4

                move.w  #11040/8-1,d0
loop:           move.l  (a2)+,d1
                move.l  d1,(a0)+
                move.l  d1,(a1)+
                move.l  (a2)+,d1
                move.l  d1,(a0)+
                move.l  d1,(a1)+
                dbra    d0,loop

                move.w  #(200-40-69)*160/8-1,d0
loop5:          move.l  d2,(a0)+
                move.l  d2,(a1)+
                move.l  d2,(a0)+
                move.l  d2,(a1)+
                dbra    d0,loop5

                lea     synergy_fades,a3
                moveq   #16-1,d4
fix_loop:       bsr     wvbl
                lea     current_pal(pc),a4
                move.l  (a3)+,(a4)+
                move.l  (a3)+,(a4)+
                move.l  (a3)+,(a4)+
                move.l  (a3)+,(a4)+
                move.l  (a3)+,(a4)+
                move.l  (a3)+,(a4)+
                move.l  (a3)+,(a4)+
                move.l  (a3)+,(a4)+
                dbra    d4,fix_loop
                bsr     wvbl
                rts
                ; endpart

init_screens: ; >PART
                move.l  #rscreen1+255,d0
                move.l  #rscreen2+255,d1
                clr.b   d0
                clr.b   d1
                move.l  d0,screen1
                move.l  d1,screen2
                lsr.w   #8,d0
                stop    #$2300
                move.l  d0,$ffff8200.w
                stop    #$2300
                movem.l no_pal,d0-d7
                movem.l d0-d7,$ffff8240.w
                rts
                ; endpart
init_mfp: ; >PART
                move    #$2700,sr
                bsr     flush_keyboard
                move.l  #vbl_rout,$00000070.w
                move.l  #trap0_rout,$00000080.w
                move.l  #keyboard_rout,$00000118.w
                bset    #6,$fffffa09.w
                bset    #6,$fffffa15.w
                move    #$2300,sr
                rts
                ; endpart
vbl_rout: ; >PART
                movem.l d0-d6/a0-a4,-(sp)
                clr.b   $ffff8260.w
                move.b  #2,$ffff820a.w

                movem.l current_pal(pc),d0-d6/a0
                movem.l d0-d6/a0,$ffff8240.w

                jsr     mod_player+12
                addq.w  #1,vbl_flag
                movem.l (sp)+,d0-d6/a0-a4
                cmpi.b  #57,current_key
ok2:            bne.s   ok
                move.b  #$60,ok2
                move.l  #exit,2(sp)
ok:             rte

vbl_rout2:      movem.l d0-d6/a0-a4,-(sp)
                jsr     mod_player+12
                addq.w  #1,vbl_flag
                movem.l (sp)+,d0-d6/a0-a4
                rte
                ; endpart
trap0_rout: ; >PART
                rtr
                ; endpart
keyboard_rout: ; >PART
                move.b  $fffffc02.w,current_key
                rte
current_key:    ds.w 1
                ; endpart

wvbl: ; >PART
                move.l  d0,-(sp)
                move.w  vbl_flag,d0
wvbl_l:         cmp.w   vbl_flag,d0
                beq.s   wvbl_l
                move.l  (sp)+,d0
                rts
                ; endpart
screen_switch: ; >PART
                move.l  d0,-(sp)
                move.l  screen2,d0
                move.l  screen1,screen2
                move.l  d0,screen1
                lsr.w   #8,d0
                move.l  d0,$ffff8200.w
                move.l  (sp)+,d0
                rts
                ; endpart
cls: ; >PART
                movem.l d0-d1/a3,-(sp)
                moveq   #0,d1
                move.w  #32000/8-1,d0
_cls:           move.l  d1,(a3)+
                move.l  d1,(a3)+
                dbra    d0,_cls
                movem.l (sp)+,d0-d1/a3
                rts
                ; endpart
cls2: ; >PART
                movem.l d0-d1/a3,-(sp)
                moveq   #0,d1
                move.w  #32000/8-1,d0
_cls2:          move.l  d1,(a3)+
                move.w  d1,(a3)+
                addq.l  #2,a3
                dbra    d0,_cls2
                movem.l (sp)+,d0-d1/a3
                rts
                ; endpart

init_fades: ; >PART

                lea     text_pal(pc),a0
                lea     text_fades,a1
                moveq   #16,d6
                bsr.s   precalc_fades

                lea     text2_pal(pc),a0
                lea     text2_fades,a1
                moveq   #3,d6
                bsr.s   precalc_fades

                lea     icon_pal(pc),a0
                lea     icon_fades,a1
                moveq   #16,d6
                bsr.s   precalc_fades

                lea     astro_color(pc),a0
                lea     astro_fades,a1
                moveq   #1,d6
                bsr.s   precalc_fades

                lea     synergy_logo+2,a0
                lea     synergy_fades,a1
                moveq   #16,d6
                bsr.s   precalc_fades
                rts
                ; endpart
precalc_fades: ; >PART

;in:
;   a0=new palette ptr
;   a1=destination grades
;   d6=numb of colors

                movem.l d0-d6/a0-a4,-(sp)

                lea     rgb_tables(pc),a2
                move.w  d6,d5
                add.w   d6,d6
                subq.w  #1,d5

precalc_rast_2: move.w  d5,-(sp)
                move.w  (a0)+,d0
                add.w   d0,d0
                move.w  d0,d1
                lsl.w   #8,d1
                and.l   #$0000f000,d1
                move.w  d0,d2
                swap    d2
                lsr.l   #4,d2
                and.l   #$0000f000,d2
                lsl.w   #4,d0
                and.l   #$0000f000,d0

                suba.l  a3,a3
                suba.l  a4,a4
                move.l  a0,-(sp)
                suba.l  a0,a0
                move.l  a1,-(sp)
                addq.l  #2,(sp)
                moveq   #16-1,d5
precalc_rast_1: lea     0(a3,d0.l),a3
                lea     0(a4,d1.l),a4
                lea     0(a0,d2.l),a0
                move.l  a3,d3
                swap    d3
                add.w   d3,d3
                move.w  0(a2,d3.w),d4
                move.l  a4,d3
                swap    d3
                add.w   d3,d3
                or.w    32(a2,d3.w),d4
                move.l  a0,d3
                swap    d3
                add.w   d3,d3
                or.w    64(a2,d3.w),d4
                move.w  d4,(a1)
                adda.w  d6,a1
                dbra    d5,precalc_rast_1
                movea.l (sp)+,a1
                movea.l (sp)+,a0
                move.w  (sp)+,d5
                dbra    d5,precalc_rast_2

                movem.l (sp)+,d0-d6/a0-a4
                rts

rgb_tables:     dc.w 0*256,8*256,1*256,9*256,2*256,10*256,3*256,11*256,4*256,12*256,5*256,13*256,6*256,14*256,7*256,15*256
                dc.w 0*16,8*16,1*16,9*16,2*16,10*16,3*16,11*16,4*16,12*16,5*16,13*16,6*16,14*16,7*16,15*16
                dc.w 0,8,1,9,2,10,3,11,4,12,5,13,6,14,7,15

                ; endpart

do_texts: ; >PART
                movem.l text_seq_ptrs(pc),a0-a1
seq_loop:       move.w  (a0)+,d0
                jsr     text_seq_routs(pc,d0.w)
                bra.s   seq_loop

text_seq_routs:

set_abnormal_pal:move.l #icon_fades,norm_1+2
                move.l  #icon_fades+16*16*2,norm_2+2
                rts

init_text:      move.l  a3,-(sp)
                movea.l (a1)+,a3
                movea.l screen2,a4
                bsr     depack
                movea.l (sp)+,a3
                rts

fade_text_in:   move.l  a3,-(sp)
                bsr     screen_switch
norm_1:         lea     text_fades,a4
                moveq   #16-1,d1
_dti2:          bsr     wvbl
                lea     current_pal(pc),a3
                moveq   #16-1,d0
_dti1:          move.w  (a4)+,(a3)+
                dbra    d0,_dti1
                dbra    d1,_dti2
                movea.l (sp)+,a3
                rts

fade_text_out:  move.l  a3,-(sp)
norm_2:         lea     text_fades+16*16*2,a4
                moveq   #16-1,d1
_dto2:          bsr     wvbl
                lea     current_pal+16*2(pc),a3
                moveq   #16-1,d0
_dto1:          move.w  -(a4),-(a3)
                dbra    d0,_dto1
                dbra    d1,_dto2
                movea.l (sp)+,a3
                rts

texts_done:     addq.l  #4,sp
                movem.l a0-a1,text_seq_ptrs
                rts

                ; BASE dc.w,text_seq_routs

text_seq_ptrs:  dc.l text_seq1,text_seq2

text_seq1:
                dc.w init_text-text_seq_routs

                rept 2
                dc.w timer-text_seq_routs
                dc.w fade_text_in-text_seq_routs
                dc.w init_text-text_seq_routs
                dc.w timer-text_seq_routs
                dc.w fade_text_out-text_seq_routs
                endr
                dc.w timer-text_seq_routs
                dc.w fade_text_in-text_seq_routs
                dc.w timer-text_seq_routs
                dc.w fade_text_out-text_seq_routs
                dc.w texts_done-text_seq_routs

                dc.w set_abnormal_pal-text_seq_routs
                dc.w init_text-text_seq_routs

                rept 9
                dc.w timer-text_seq_routs
                dc.w fade_text_in-text_seq_routs
                dc.w init_text-text_seq_routs
                dc.w timer-text_seq_routs
                dc.w fade_text_out-text_seq_routs
                endr
                dc.w timer-text_seq_routs
                dc.w fade_text_in-text_seq_routs
                dc.w timer-text_seq_routs
                dc.w fade_text_out-text_seq_routs
                dc.w texts_done-text_seq_routs

                ; BASE dc.w,OFF


text_seq2:      dc.l text1,text2,text3
                dc.l text4,text5,text6,text7,text8,text9,text10,text11,text12,text13

                ; endpart
do_logos: ; >PART

                lea     logo_seq(pc),a0
person_done:    lea     logo_seq2(pc),a1
                lea     logo_ptrs(pc),a2
                tst.w   (a0)
                bmi.s   logos_done
                adda.w  (a0)+,a2
logo_loop:      move.w  (a1)+,d0
                bmi.s   person_done
                jsr     logo_routs(pc,d0.w)
                bra.s   logo_loop
logos_done:     rts

                ; endpart

logo_routs:

init_logo: ; >PART

* a0= logo ptr list
* a1= logo sequence list
* a2= logo info block


                movem.l a0-a2,-(sp)

                movea.l (a2),a3         ;
                movea.l screen2,a4      ;
                bsr     depack

                movea.l (a2),a0
                addq.l  #4,a0
                lea     logo_fades,a1
                moveq   #16,d6
                bsr     precalc_fades

                bsr     screen_switch

                movem.l (sp)+,a0-a2
                rts
                ; endpart
fade_in_logo: ; >PART

* a0= logo ptr list
* a1= logo sequence list
* a2= logo info block

                lea     logo_fades,a3
                moveq   #16-1,d4
fi_loop:        bsr     wvbl
                lea     current_pal(pc),a4
                move.l  (a3)+,(a4)+
                move.l  (a3)+,(a4)+
                move.l  (a3)+,(a4)+
                move.l  (a3)+,(a4)+
                move.l  (a3)+,(a4)+
                move.l  (a3)+,(a4)+
                move.l  (a3)+,(a4)+
                move.l  (a3)+,(a4)+
                dbra    d4,fi_loop
                rts
                ; endpart
fade_out_logo: ; >PART

* a0= logo ptr list
* a1= logo sequence list
* a2= logo info block

                lea     logo_fades+15*16*2,a3
                moveq   #16-1,d4
fo_loop:        bsr     wvbl
                lea     current_pal(pc),a4
                move.l  (a3)+,(a4)+
                move.l  (a3)+,(a4)+
                move.l  (a3)+,(a4)+
                move.l  (a3)+,(a4)+
                move.l  (a3)+,(a4)+
                move.l  (a3)+,(a4)+
                move.l  (a3)+,(a4)+
                move.l  (a3)+,(a4)+
                lea     -16*2*2(a3),a3
                dbra    d4,fo_loop
                rts
                ; endpart
init_logo_text: ; >PART

* a0= logo ptr list
* a1= logo sequence list
* a2= logo info block

                lea     text_buffer,a4
                moveq   #0,d1
                move.w  #(80*32*10)/8-1,d0
ilt2_loop:      move.l  d1,(a4)+
                move.l  d1,(a4)+
                dbra    d0,ilt2_loop

                movea.l 4(a2),a3
                lea     text_buffer,a4
                moveq   #8-1,d0
ilt_loop:       bsr     do_line
                lea     14(a3),a3
                lea     32*80(a4),a4
                dbra    d0,ilt_loop
                rts
                ; endpart
init_astro: ; >PART

* a0= logo ptr list
* a1= logo sequence list
* a2= logo info block

                move.l  a0,d3
                movea.l 8(a2),a3
                movea.l screen2,a4
                movea.l screen1,a0
                moveq   #0,d1
                moveq   #0,d2
                move.w  #32000/8-1,d0
copy_astro:     move.w  (a3)+,d1
                move.l  d2,(a4)+
                move.l  d2,(a0)+
                move.l  d1,(a4)+
                move.l  d1,(a0)+
                dbra    d0,copy_astro

                movea.l d3,a0
                rts
                ; endpart
fade_in_astro: ; >PART

* a0= logo ptr list
* a1= logo sequence list
* a2= logo info block

                lea     astro_fades+2,a3
                moveq   #8-1,d0
astro_in:       bsr     wvbl
                move.w  (a3),d1
                swap    d1
                move.w  (a3),d1
                addq.l  #4,a3
                lea     current_pal(pc),a4
                clr.l   (a4)+
                clr.l   (a4)+
                clr.l   (a4)+
                clr.l   (a4)+
                move.l  d1,(a4)+
                move.l  d1,(a4)+
                move.l  d1,(a4)+
                move.l  d1,(a4)+
                dbra    d0,astro_in
                rts
                ; endpart
fade_out_astro: ; >PART

* a0= logo ptr list
* a1= logo sequence list
* a2= logo info block

                lea     astro_fades+16*2,a3
                moveq   #8-1,d0
astro_out:      bsr     wvbl
                move.w  -(a3),d1
                swap    d1
                move.w  (a3),d1
                subq.l  #2,a3
                lea     current_pal(pc),a4
                clr.l   (a4)+
                clr.l   (a4)+
                clr.l   (a4)+
                clr.l   (a4)+
                move.l  d1,(a4)+
                move.l  d1,(a4)+
                move.l  d1,(a4)+
                move.l  d1,(a4)+
                dbra    d0,astro_out
                rts
                ; endpart
show_subs: ; >PART

* a0= logo ptr list
* a1= logo sequence list
* a2= logo info block

** Copy logo to back screen

                lea     text_buffer,a4
                moveq   #8-1,d2
st5_loop:       movea.l screen2,a3
                lea     84*160(a3),a3
                moveq   #32-1,d0
st_loop:
.offset set 0
                rept 20
                move.l  (a4)+,.offset(a3)
.offset set .offset+8
                endr
                lea     160(a3),a3
                dbra    d0,st_loop

** Switch logo to Physic

                bsr     screen_switch

** Wait for "FADE IN"

                bsr     timer

** "FADE IN"

                lea     text2_fades+15*3*2,a3
                bsr     wvbl
                move.l  (a3),2+current_pal
                move.l  (a3)+,18+current_pal
                move.w  (a3),6+current_pal
                move.w  (a3),22+current_pal
                move.w  #$0002,16+current_pal

** "FADE OUT"

                lea     text2_fades+16*3*2,a3
                moveq   #16-1,d0
st3_loop:       bsr     wvbl
                move.w  -(a3),6+current_pal
                move.w  (a3),22+current_pal
                move.l  -(a3),2+current_pal
                move.l  (a3),18+current_pal
                dbra    d0,st3_loop
                move.l  #$00020002,18+current_pal
                move.w  #$0002,22+current_pal

** Clear previous logo on back screen

                movea.l screen2,a3
                lea     84*160(a3),a3
                moveq   #0,d1
                moveq   #32-1,d0
st4_loop:
.offset set 0
                rept 20
                move.l  d1,.offset(a3)
.offset set .offset+8
                endr
                lea     160(a3),a3
                dbra    d0,st4_loop

** Text loop

                dbra    d2,st5_loop
                rts
                ; endpart
                ; >PART
                ; BASE dc.w,logo_ptrs

logo_seq: dc.w bat_ptr-logo_ptrs
                dc.w rapido_ptr-logo_ptrs
                dc.w scavy_ptr-logo_ptrs
                dc.w zanac_ptr-logo_ptrs
                dc.w arcade_ptr-logo_ptrs
                dc.w mysteria_ptr-logo_ptrs
                dc.w odessa_ptr-logo_ptrs
                dc.w stash_ptr-logo_ptrs
                dc.w wingleader_ptr-logo_ptrs
                dc.w chrome_ptr-logo_ptrs
                dc.w djmash_ptr-logo_ptrs
                dc.w mandrome_ptr-logo_ptrs
                dc.w -1

                ; BASE dc.w,OFF

                ; BASE dc.w,logo_routs

logo_seq2: dc.w init_logo-logo_routs
                dc.w timer-logo_routs;       3 plane fade in

                dc.w fade_in_logo-logo_routs
                dc.w init_logo_text-logo_routs
                dc.w timer-logo_routs;       3 plane fade out

                dc.w fade_out_logo-logo_routs
                dc.w init_astro-logo_routs
                dc.w timer-logo_routs;       astro fade in

                dc.w fade_in_astro-logo_routs
                dc.w timer-logo_routs

                dc.w show_subs-logo_routs

                dc.w timer-logo_routs
                dc.w fade_out_astro-logo_routs

                dc.w -1

                ; BASE dc.w,OFF

current_pal:    ds.w 16

                ; endpart


timer: ; >PART

                movem.l d0-d4,-(sp)
_timer:         move.b  mod_player+$aff0+$001c*0+2,d0
                move.b  mod_player+$aff0+$001c*1+2,d1
                move.b  mod_player+$aff0+$001c*2+2,d2
                move.b  mod_player+$aff0+$001c*3+2,d3
                and.b   #$0f,d0
                and.b   #$0f,d1
                and.b   #$0f,d2
                and.b   #$0f,d3
                moveq   #8,d4
                cmp.b   d4,d0
                beq.s   _no_timer
                cmp.b   d4,d1
                beq.s   _no_timer
                cmp.b   d4,d2
                beq.s   _no_timer
                cmp.b   d4,d3
                beq.s   _no_timer
                bsr     wvbl
                bra.s   _timer
_no_timer:
                movem.l (sp)+,d0-d4

                rts


                ; endpart
do_line: ; >PART

                movem.l d0-d6/a0-a4,-(sp)
                movea.l a3,a0
                lea     font1,a1
                lea     font1_info,a2
                lea     center_buffer,a3
                move.l  a4,-(sp)

                moveq   #0,d5           ;x
                moveq   #0,d6           ;y

next_char:      moveq   #0,d0
                move.b  (a0)+,d0        ;get char
                beq.s   text_done
                cmp.b   #32,d0
                beq.s   do_space
                cmp.b   #90,d0
                bgt.s   next_char
                sub.b   #33,d0
                move.b  font_cnv_tab(pc,d0.w),d0
                add.w   d0,d0
                add.w   d0,d0           ;*2
                move.w  d0,d1
                lsl.w   #6,d1
                lea     0(a1,d1.w),a4   ;char ptr
                move.w  0(a2,d0.w),d1   ;x size
                move.w  2(a2,d0.w),d0   ;y add
space_done:     move.l  a4,(a3)+
                move.w  d1,(a3)+
                move.w  d0,(a3)+
                add.w   d1,d5
                addq.w  #1,d5
                bra.s   next_char

font_cnv_tab:   dc.b 30,33,33,33,33,31,33,33,33,33,33,33,33
                dc.b 32,33,33,26,27,28,29,33,33,33,33,16,33
                dc.b 33,33,33,33,33,33,0,1,2,3,4,5,6,7,8,9
                dc.b 10,11,12,13,14,15,33,17,18,19,20,21,22
                dc.b 23,24,25
                even

do_space:       lea     space_char,a4
                moveq   #8,d1
                moveq   #0,d0
                bra.s   space_done

text_done:      move.l  #-1,(a3)+

                move.w  #320,d0
                sub.w   d5,d0
                lsr.w   #1,d0
                move.w  d0,d5

                lea     center_buffer,a0
                movea.l (sp)+,a3

char_loop2:     movea.l (a0)+,a4
                move.w  (a0)+,d1
                move.w  (a0)+,d0
                bsr.s   draw_char
                add.w   d1,d5
                addq.w  #1,d5
                tst.l   (a0)
                bpl.s   char_loop2

                movem.l (sp)+,d0-d6/a0-a4
                rts


draw_char:

* a3 screen adr
* a4 char
* d0 y add
* d1 x size
* d5 x pos
* d6 y pos

* a0/a1/a2/d1/d5/d6 no destroy ! a5/a6/d7 for tracker

                move.l  a0,-(sp)

                move.w  d5,d3
                and.w   #$fff0,d3
                lsr.w   #2,d3
                lea     0(a3,d3.w),a0

                move.w  d5,d0
                and.w   #$000f,d0

                moveq   #32-1,d4
char_loop:      move.w  (a4),d2
                move.w  d2,d3
                lsr.w   d0,d2
                or.w    d2,(a0)
                swap    d3
                move.w  4(a4),d3
                move.w  d3,d2
                lsr.l   d0,d3
                or.w    d3,4(a0)
                swap    d2
                clr.w   d2
                lsr.l   d0,d2
                or.w    d2,8(a0)

                move.w  2(a4),d2
                move.w  d2,d3
                lsr.w   d0,d2
                or.w    d2,2(a0)
                swap    d3
                move.w  6(a4),d3
                move.w  d3,d2
                lsr.l   d0,d3
                or.w    d3,6(a0)
                swap    d2
                clr.w   d2
                lsr.l   d0,d2
                or.w    d2,10(a0)

                addq.l  #8,a4
                lea     80(a0),a0
                dbra    d4,char_loop

                movea.l (sp)+,a0
                rts

                ; endpart

depack: ; >PART
* a3 - source
* a4 - dest

; Dekomprimierung von CRACK ART Bildern (CA?)
; Copyright ½ Detlef R”ttger 04.03.1990

                movem.l d0-d6/a0-a4,-(sp)

                lea     4+32(a3),a0
                movea.l a4,a1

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

                move.l  a5_add(pc),d0   ; Offset
                subq.w  #1,d0           ; Durchlaeufe
                bmi.s   endmain
cmain:          clr.w   d1
                move.b  (a0)+,d1        ; Erstes Byte holen
                cmp.b   d7_add(pc),d1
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
                cmp.b   d7_add(pc),d1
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
                bra.s   cmain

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

a5_add:         dc.l 0
d7_add:         dc.w 0

                ; endpart
decrypt_mod: ; >PART
                lea     module,a0
                move.l  #emod-module-1,d2
                move.b  (a0)+,d0
mod_loop:       move.b  (a0),d1
                sub.b   d1,d0
                move.b  d0,(a0)+
                subq.l  #1,d2
                bne.s   mod_loop
                rts
                ; endpart

                data
                ; PART 'Graphics'

logo_ptrs:
bat_ptr:        dc.l bat_logo,bat_text,cancer_back
rapido_ptr:     dc.l rapido_logo,rapido_text,gemini_back
scavy_ptr:      dc.l scavy_logo,scavy_text,cancer_back
zanac_ptr:      dc.l zanac_logo,zanac_text,leo_back
arcade_ptr:     dc.l arcade_logo,arcade_text,taurus_back
mysteria_ptr:   dc.l mysteria_logo,mysteria_text,pisces_back
odessa_ptr:     dc.l odessa_logo,odessa_text,aquarius_back
stash_ptr:      dc.l stash_logo,stash_text,aries_back
wingleader_ptr: dc.l wingleader_logo,wingleader_text,aquarius_back
chrome_ptr:     dc.l chrome_logo,chrome_text,gemini_back
djmash_ptr:     dc.l djmash_logo,djmash_text,aries_back
mandrome_ptr:   dc.l mandrome_logo,mandrome_text,taurus_back
                dc.l -1,-1,-1

                ; DXSET 14,0

bat_text: dc.b 'CAP'
dcb.b 11,0
                dc.b 'CURIOUS'
                dcb.b 7,0
                dc.b 'HECTIC'
                dcb.b 8,0
                dc.b 'SOCIAL'
                dcb.b 8,0
                dc.b 'EXCENTRIC'
                dcb.b 5,0
                dc.b 'HAIRY'
                dcb.b 9,0
                dc.b 'SHARON'
                dcb.b 8,0
                dc.b 'STONE'
                dcb.b 9,0

rapido_text: dc.b 'BIPLANE'
dcb.b 7,0
                dc.b 'BRAIN'
                dcb.b 9,0
                dc.b 'CHAOS'
                dcb.b 9,0
                dc.b 'DIMENSION'
                dcb.b 5,0
                dc.b 'MULS'
                dcb.b 10,0
                dc.b 'NO PRECALC'
                dcb.b 4,0
                dc.b 'REANIMATION'
                dcb.b 3,0
                dc.b 'PERIOD'
                dcb.b 8,0

scavy_text: dc.b 'BARDIC'
dcb.b 8,0
                dc.b 'MONOTASKING'
                dcb.b 3,0
                dc.b 'FOLEY'
                dcb.b 9,0
                dc.b 'THAI'
                dcb.b 10,0
                dc.b 'BUZZ'
                dcb.b 10,0
                dc.b 'VERRECH!'
                dcb.b 6,0
                dc.b 'COCA COLA'
                dcb.b 5,0
                dc.b 'YM 2149'
                dcb.b 7,0

zanac_text: dc.b 'ORIGIN'
dcb.b 8,0
                dc.b 'GREEN'
                dcb.b 9,0
                dc.b 'ZODIAC'
                dcb.b 8,0
                dc.b 'DACHSTEIN'
                dcb.b 5,0
                dc.b 'RAIN'
                dcb.b 10,0
                dc.b 'DEPLOY'
                dcb.b 8,0
                dc.b 'RUSH'
                dcb.b 10,0
                dc.b 'HEINEKEN'
                dcb.b 6,0

arcade_text: dc.b 'ADVENTUROUS'
dcb.b 3,0
                dc.b 'INTERACTIVE'
                dcb.b 3,0
                dc.b 'JOYSTICK'
                dcb.b 6,0
                dc.b 'NONDEVIATING'
                dcb.b 2,0
                dc.b 'FERRETS'
                dcb.b 7,0
                dc.b 'BABI KETJAP'
                dcb.b 3,0
                dc.b 'WALLSTREET'
                dcb.b 4,0
                dc.b 'ARCHMASTER'
                dcb.b 4,0

chrome_text: dc.b '133 BPM'
dcb.b 7,0
                dc.b 'CULT'
                dcb.b 10,0
                dc.b 'FRONT 242'
                dcb.b 5,0
                dc.b 'JAPANIMATION'
                dcb.b 2,0
                dc.b 'MODEM'
                dcb.b 9,0
                dc.b 'DTP'
                dcb.b 11,0
                dc.b 'REDIAL'
                dcb.b 8,0
                dc.b 'SPAZIBA'
                dcb.b 7,0

djmash_text: dc.b 'ANTIPASTI'
dcb.b 5,0
                dc.b 'ITALO'
                dcb.b 9,0
                dc.b 'GAMBLING'
                dcb.b 6,0
                dc.b 'CIGAR'
                dcb.b 9,0
                dc.b 'FAN.DOS'
                dcb.b 7,0
                dc.b 'JUANITO'
                dcb.b 7,0
                dc.b 'HOUSE'
                dcb.b 9,0
                dc.b 'PIZZA'
                dcb.b 9,0

mandrome_text: dc.b 'SEVEN UP'
dcb.b 6,0
                dc.b 'PERFECTION'
                dcb.b 4,0
                dc.b 'AD & D'
                dcb.b 8,0
                dc.b 'BEASTIE BOY'
                dcb.b 3,0
                dc.b 'BERSERK'
                dcb.b 7,0
                dc.b 'BUTT PRINT'
                dcb.b 4,0
                dc.b 'COUCHETTE'
                dcb.b 5,0
                dc.b 'PERCEPTION'
                dcb.b 4,0

mysteria_text: dc.b 'UNGUIDED'
dcb.b 6,0
                dc.b 'HAPPY'
                dcb.b 9,0
                dc.b 'SYMPHONIC'
                dcb.b 5,0
                dc.b 'ILLUSIVE'
                dcb.b 6,0
                dc.b 'CRAP'
                dcb.b 10,0
                dc.b 'SHADOW'
                dcb.b 8,0
                dc.b 'RIGHTEOUS'
                dcb.b 5,0
                dc.b 'NO CARRIER'
                dcb.b 4,0

odessa_text: dc.b 'PURPLE'
dcb.b 8,0
                dc.b 'NURSE'
                dcb.b 9,0
                dc.b 'C'
                dcb.b 13,0
                dc.b 'MINERALS'
                dcb.b 6,0
                dc.b 'SWEET'
                dcb.b 9,0
                dc.b 'MOTHERGOOSE'
                dcb.b 3,0
                dc.b 'SLEEP'
                dcb.b 9,0
                dc.b 'SHASLIK'
                dcb.b 7,0

stash_text: dc.b 'BILATERAL'
dcb.b 5,0
                dc.b 'PROFILATION'
                dcb.b 3,0
                dc.b 'PHILIOSOPHIC'
                dcb.b 2,0
                dc.b 'CONTEXT'
                dcb.b 7,0
                dc.b 'MILITANT'
                dcb.b 6,0
                dc.b 'SENTIENT'
                dcb.b 6,0
                dc.b 'PROVERBIAL'
                dcb.b 4,0
                dc.b 'VINDICTIVE'
                dcb.b 4,0

wingleader_text: dc.b 'AUTOEXEC'
dcb.b 6,0
                dc.b 'GFA'
                dcb.b 11,0
                dc.b 'FRENCH FRIES'
                dcb.b 2,0
                dc.b '102'
                dcb.b 11,0
                dc.b 'MACHINE'
                dcb.b 7,0
                dc.b 'SMILE'
                dcb.b 9,0
                dc.b 'CUDDLY'
                dcb.b 8,0
                dc.b 'MANKIND'
                dcb.b 7,0

text_pal:       dc.w $0000,$0111,$0222,$0333,$0555,$0777,$0200,$0300
                dc.w $0400,$0510,$0721,$0001,$0002,$0070,$0070,$0070

text2_pal:      dc.w $0333,$0444,$0666
astro_color:    dc.w $0002

icon_pal:       dc.w $0000,$0212,$0434,$0646,$0002,$0003,$0204,$0000
                ds.w 8

text1: incbin "BINARY/TST3SUMA.CA1"
                even
text2: incbin "BINARY/TST3SUMB.CA1"
                even
text3: incbin "BINARY/TST3SUMC.CA1"
                even
text4: incbin "BINARY/QED_1F.CA1"
                even
text5: incbin "BINARY/QED_2F.CA1"
                even
text6: incbin "BINARY/QED_3F2.CA1"
                even
text7: incbin "BINARY/QED_4F.CA1"
                even
text8: incbin "BINARY/QED_5F.CA1"
                even
text9: incbin "BINARY/QED_6F.CA1"
                even
text10: incbin "BINARY/QED_7F.CA1"
                even
text11: incbin "BINARY/QED_8F.CA1"
                even
text12: incbin "BINARY/QED_9F.CA1"
                even
text13: incbin "BINARY/QED_10F.CA1"
                even

arcade_logo: incbin "BINARY/ARCADE.CA1"
                even
bat_logo: incbin "BINARY/BAT.CA1"
                even
chrome_logo: incbin "BINARY/CHROME.CA1"
                even
djmash_logo: incbin "BINARY/DJ_MASH.CA1"
                even
mandrome_logo: incbin "BINARY/MANDROME.CA1"
                even
mysteria_logo: incbin "BINARY/MYSTERIA.CA1"
                even
odessa_logo: incbin "BINARY/ODESSA.CA1"
                even
rapido_logo: incbin "BINARY/RAPIDO.CA1"
                even
scavy_logo: incbin "BINARY/SCAVY.CA1"
                even
stash_logo: incbin "BINARY/STASH.CA1"
                even
wingleader_logo: incbin "BINARY/WINGLEAD.CA1"
                even
zanac_logo: incbin "BINARY/ZANAC.CA1"
                even

aries_back: incbin "BINARY/ARIES.BIN"
                even
taurus_back: incbin "BINARY/TAURUS.BIN"
                even
gemini_back: incbin "BINARY/GEMINI.BIN"
                even
cancer_back: incbin "BINARY/CANCER.BIN"
                even
leo_back: incbin "BINARY/LEO.BIN"
                even
aquarius_back: incbin "BINARY/AQUARIUS.BIN"
                even
pisces_back: incbin "BINARY/PISCES.BIN"
                even

synergy_logo: incbin "BINARY/SYNERGY.PI1",11074
                even

font1_info: incbin "BINARY/HART_FNT.INF"
                even
                dc.w 8,0
font1: incbin "BINARY/HART_FNT.BIN"
                even
space_char:     ds.w 32*4
                ; endpart
                ; >PART 'Module'

mod_player: incbin "BINARY/PROPLAY.BIN"
                even
module: incbin "BINARY/CLONE.BIN"
emod:           even
                ; endpart

                bss
                ds.b 50000
                ; >PART 'variables'
                ds.b 1024
stack2:         ds.l 1
                ds.b 1024
stack:          ds.l 1

start_bss:

screen_flag:    ds.w 1
vbl_flag:       ds.w 1
black:          ds.w 16
                if system
store_screen:   ds.w 3+16
store_mfp:      ds.w 5+7*2
                endif
                ; endpart
                ; >PART 'Graphics'

start_up_pal:   ds.w 16
fade_out_fades: ds.w 16*16

text_fades:     ds.w 16*16
icon_fades:     ds.w 16*16
astro_fades:    ds.w 16

logo_fades:     ds.w 16*16
synergy_fades:  ds.w 16*16

text2_fades:    ds.w 3*16

center_buffer:  ds.l 2*14
text_buffer:    ds.b 32*80*12*2

                ; endpart
                ; >PART 'screens'
no_pal:         ds.w 16
screen1:        ds.l 1
screen2:        ds.l 1
rscreen1:       ds.b screen_size+256
rscreen2:       ds.b screen_size+256

                ; endpart
end_bss:
                end
