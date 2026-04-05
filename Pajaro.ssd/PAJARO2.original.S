********************************************************************************
********************************************************************************
*****                                                                      *****
*****                         Pajaro�                                      *****
*****                                                                      *****
*****                                                                      *****
*****    Features:                                                         *****
*****                                                                      *****
*****                                                                      *****
*****                                                                      *****
*****                                                                      *****
*****                                                                      *****
*****                                                                      *****
*****    Coding:   Thomas van der Heijden                                  *****
*****    Concept:  Eric Zomer                                              *****
*****    Design:   Eric Zomer                                              *****
*****    Graphics: Eric Zomer                                              *****
*****    Music:    Joris de Man                                            *****
*****                                                                      *****
*****    Copyright 1993  by  Synergy Software Development                  *****
*****                                                                      *****
********************************************************************************
********************************************************************************

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; Assembler Statements

debug_mode        equ 0
system            equ 1

                  path 'D:\PAJARO.SSD\'

                  ifeq system
                  default 2
                  output 'D:\PAJARO.SYN'
                  else
                  default 1
                  output 'D:\PAJARO.PRG'
                  endc

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; Shell Program

                  >PART 'base'
screen_size       equ 200*320

                  ifne system
                    bsr.s   go_super
                    bsr     clear_bss
                    lea     stack,sp
                    lea     ustack,a0
                    move    a0,usp
                    bsr.s   save_regs
                    bsr     clear_regs
                    bsr     flush_keyboard
                    bsr     main
exit2:              bsr     clear_regs
                    bsr     rest_regs
                    bsr     flush_keyboard
                    bra.s   go_user

                  opt O-

go_super:           clr.l   -(sp)
                    move.w  #32,-(sp)
                    trap    #1
                    addq.l  #6,sp
                    move.l  d0,user_stack+2
                    rts

go_user:            move    #$2300,sr
user_stack:         pea     0
                    move.w  #32,-(sp)
                    trap    #1
                    addq.l  #6,sp
                    clr.w   -(sp)
                    trap    #1

                  opt O+

save_regs:          lea     old_regs,a0
                    lea     $fffffa00.w,a1
                    move.l  $ffff8200.w,(a0)+
                    move.b  $ffff820a.w,(a0)+
                    move.b  $ffff8260.w,(a0)+
                    movem.l $ffff8240.w,d0-d7
                    movem.l d0-d7,(a0)
                    lea     32(a0),a0

                    movep.w $0007(a1),d0
                    movep.l $0013(a1),d1
                    movep.l $001b(a1),d2
                    move.w  d0,(a0)+
                    move.l  d1,(a0)+
                    move.l  d2,(a0)+
                    move.l  $00000060.w,(a0)+
                    move.l  $00000068.w,(a0)+
                    move.l  $00000070.w,(a0)+
                    move.l  $00000080.w,(a0)+
                    move.l  $00000110.w,(a0)+
                    move.l  $00000114.w,(a0)+
                    move.l  $00000118.w,(a0)+
                    move.l  $00000120.w,(a0)+
                    move.l  $00000134.w,(a0)+
                    rts

rest_regs:          lea     old_regs,a0
                    lea     $fffffa00.w,a1
                    stop    #$2300
                    move.l  (a0)+,$ffff8200.w
                    move.b  (a0)+,$ffff820a.w
                    move.b  (a0)+,$ffff8260.w
                    stop    #$2300
                    movem.l (a0)+,d0-d7
                    movem.l d0-d7,$ffff8240.w

                    move    #$2700,sr
                    move.w  (a0)+,d0
                    move.l  (a0)+,d1
                    move.l  (a0)+,d2
                    movep.w d0,$0007(a1)
                    movep.l d1,$0013(a1)
                    movep.l d2,$001b(a1)
                    move.l  (a0)+,$00000060.w
                    move.l  (a0)+,$00000068.w
                    move.l  (a0)+,$00000070.w
                    move.l  (a0)+,$00000080.w
                    move.l  (a0)+,$00000110.w
                    move.l  (a0)+,$00000114.w
                    move.l  (a0)+,$00000118.w
                    move.l  (a0)+,$00000120.w
                    move.l  (a0)+,$00000134.w
                    rts

clear_regs:         lea     $fffffa00.w,a0
                    lea     rte_rout(pc),a1
                    moveq   #0,d0

                    movep.w d0,$0007(a0)
                    movep.l d0,$0013(a0)
                    movep.l d0,$001b(a0)
                    move.b  #$40,$0017(a0)
                    move.l  a1,$00000060.w
                    move.l  a1,$00000068.w
                    move.l  a1,$00000070.w
                    move.l  a1,$00000080.w
                    move.l  a1,$00000110.w
                    move.l  a1,$00000114.w
                    move.l  a1,$00000118.w
                    move.l  a1,$00000120.w
                    move.l  a1,$00000134.w

                    rts
rte_rout:           rte

                  else

                    move.l  (sp),return_adr
                    lea     stack,sp
                    lea     ustack,a0
                    move    a0,usp
                    bsr.s   clear_bss
                    bsr.s   flush_keyboard
                    bsr.s   main
exit2:              move    #$2700,sr
                    movea.l return_adr(pc),a0
                    jmp     (a0)

return_adr:       ds.l 1
                  endc

clear_bss:          lea     start_bss,a0
                    move.l  #end_bss-start_bss-1,d0
                    move.w  d0,d1
                    lsr.l   #4,d0
                    subq.w  #1,d0
                    moveq   #0,d2
cbss:               move.l  d2,(a0)+
                    move.l  d2,(a0)+
                    move.l  d2,(a0)+
                    move.l  d2,(a0)+
                    dbra    d0,cbss
                    and.w   #$000f,d1
                    subq.w  #1,d1
cbss2:              move.b  d2,(a0)+
                    dbra    d1,cbss2
                    rts

flush_keyboard:     btst    #0,$fffffc00.w
                    beq.s   no_flush
                    move.b  $fffffc02.w,d0
                    bra.s   flush_keyboard
no_flush:           rts

                  endpart

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; Main Program

main:               bsr     init_all
                    bsr     fade_out
                    bsr     init_fader
                    bsr     init_screens
                    bsr     init_mfp
                    bsr     wvbl
                    bsr     run_intro
                    bsr     init_mainmenu

mainmenu_loop:      bsr     wvbl
                    bsr     erase_mouse
                    movea.l coords_ptr,a0
                    bsr     check_coords
                    movea.l screen1,a0
                    clr.l   32000-4(a0)
                    clr.l   32000-8(a0)
                    bsr     draw_mouse
                    cmpi.b  #98,current_key
                    bne.s   no_time
                    move.w  #$0003,$ffff8240.w
no_time:            bra.s   mainmenu_loop

exit:             >PART
                    st      sound_fader
                    lea     start_up_pal,a0
                    lea     current_pal,a1
                    move.l  (a1)+,(a0)+
                    move.l  (a1),(a0)+
                    lea     current_pal,a1
                    move.l  (a1)+,(a0)+
                    move.l  (a1),(a0)+
                    lea     fade_block,a0
                    lea     exit_block(pc),a1
                    lea     exit_block2(pc),a2
                    move.l  a1,(a0)+
                    move.l  a2,(a0)+
wf1:                tst.l   4(a1)
                    bne.s   wf1
ws1:                tst.b   sound_fader
                    bne.s   ws1
                    move.l  #xxx_vbl,$00000070.w
                    bsr     wvbl
                    move    #$2700,sr
                    bsr     exit_keychip
                    jsr     replayer+8
                    bra     exit2

xxx_vbl:            clr.b   $ffff8260.w
                    addq.w  #1,vbl_ctr
                    rte

exit_block:       dc.l start_up_pal
                  dc.l zero_pal
                  dc.l current_pal
                  dc.w 0
                  dc.w 4-1

exit_block2:      dc.l start_up_pal+8
                  dc.l zero_pal
                  dc.l current_pal2
                  dc.w 0
                  dc.w 4-1

                  endpart
fade_out:         >PART
                    movem.l $ffff8240.w,d0-d7
                    movem.l d0-d7,start_up_pal

                    lea     start_up_pal,a0
                    move.l  #$07770777,d0
                    moveq   #8-1,d1
fo_loop1:           and.l   d0,(a0)+
                    dbra    d1,fo_loop1

                    move.l  #start_up_block,fade_block
                    moveq   #16-1,d0
fo_loop2:           move.l  d0,-(sp)
                    bsr     do_fade
                    move.l  (sp)+,d0
                    stop    #$2300
                    movem.l current_pal,d1-a0
                    movem.l d1-a0,$ffff8240.w
                    dbra    d0,fo_loop2
                    stop    #$2300
                    rts

start_up_block:   dc.l start_up_pal
                  dc.l zero_pal
                  dc.l current_pal
                  dc.w 0
                  dc.w 16-1

                  endpart

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; Interrupt routines

vbl_rout:         >PART
                    movem.l d0-a6,-(sp)
                    move.b  #1,$ffff8260.w
                    bsr     request_mouse
                    bsr     do_fade
                    bsr     do_fade2
                    move.l  current_pal,$ffff8240.w
                    move.l  current_pal+4,$ffff8244.w
                    tst.b   timer1_active
                    beq.s   no_timer1
                    clr.b   $fffffa1b.w
                    move.b  #44,$fffffa21.w
                    move.b  #8,$fffffa1b.w
                    move.l  #timer1,$00000120.w
no_timer1:          tst.b   music_active
                    beq.s   no_music
                    tst.b   sound_fader
                    beq.s   sound_ok
                    subq.b  #1,sound_delay
                    bpl.s   sound_ok
                    move.b  #6,sound_delay
                    subq.w  #1,volume
                    bpl.s   sound_ok2
                    sf      sound_fader
                    clr.w   volume
sound_ok2:          move.w  volume,d0
                    jsr     replayer+12
sound_ok:           jsr     replayer+4
no_music:           addq.w  #1,vbl_ctr
                    addq.l  #1,ex_timer
                    movem.l (sp)+,d0-a6
                    cmpi.b  #68,current_key
fix_f10:            bne.s   no_f10
                    move.b  #$60,fix_f10
                    move.l  #exit,2(sp)
no_f10:             rte

music_active:     ds.b 1
timer1_active:    ds.b 1
sound_fader:      ds.b 1
sound_delay:      ds.b 1
volume:           dc.w 15
                  endpart
keyboard_rout:    >PART
                  opt O-

                    movem.l d0-d1/a0,-(sp)
key_int:            lea     $fffffc04.w,a0
                    bsr     check_key
                    subq.l  #4,a0
                    bsr     check_key
                    btst    #4,$fffffa01.w
                    beq     key_int
                    movem.l (sp)+,d0-d1/a0
                    rte

check_key:          move.b  (a0),d0
                    bpl     no_key_int
                    btst    #0,d0
                    beq     go_acia2
                    cmpa.w  #$fc00,a0
                    beq     go_acia1
                    move.b  2(a0),d1
                    bra     go_acia2
go_acia1:           jmp     dummy_int
dummy_int:          move.b  2(a0),d1
                    cmp.b   #$f7,d1
                    beq     set_mouse_int
                    move.b  d1,current_key
go_acia2:           and.b   #$20,d0
                    beq     no_key_int
                    move.b  2(a0),d1
no_key_int:         rts

set_mouse_int:      move.l  #mouse_int1,go_acia1+2
                    bra     go_acia2

mouse_int1:         move.l  #mouse_int2,go_acia1+2
                    move.b  2(a0),mouse_buttons
                    bra     go_acia2

mouse_int2:         move.l  #mouse_int3,go_acia1+2
                    move.b  2(a0),mouse_x
                    bra     go_acia2

mouse_int3:         move.l  #mouse_int4,go_acia1+2
                    move.b  2(a0),mouse_x+1
                    bra     go_acia2

mouse_int4:         move.l  #mouse_int5,go_acia1+2
                    move.b  2(a0),mouse_y
                    bra     go_acia2

mouse_int5:         move.l  #dummy_int,go_acia1+2
                    move.b  2(a0),mouse_y+1
                    move.b  mouse_buttons,rmouse_buttons
                    move.w  mouse_x,rmouse_x
                    move.w  mouse_y,rmouse_y
                    bra     go_acia2

                  opt O+
                  endpart
trap0_rout:       >PART
                    rtr
                  endpart
timer1:           >PART
                    move.l  current_pal2,$ffff8240.w
                    move.l  current_pal2+4,$ffff8244.w
                    clr.b   $fffffa1b.w
                    rte
                  endpart

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; VBL routines

do_fade:          >PART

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

                    movea.l fade_block,a6
do_fader:           tst.l   4(a6)
                    beq     no_fader

                    movem.l (a6),a0-a2

                    move.w  12(a6),d7
                    move.w  14(a6),d6
col_loop:           move.w  (a0)+,d0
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
                    move.l  4(a6),(a6)
                    clr.w   12(a6)
                    clr.l   4(a6)
no_fader:           rts

do_fade2:           movea.l fade_block+4,a6
                    bra     do_fader

                  endpart
request_mouse:    >PART
                    btst    #1,$fffffc00.w
                    beq.s   no_mouse_request
                    move.b  #13,$fffffc02.w
no_mouse_request:
                    rts
                  endpart

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; Init routines

init_screens:     >PART
                    move.l  #raw_screen1+256,d0
                    move.l  #raw_screen2+256,d1
                    clr.b   d0
                    clr.b   d1
                    move.l  d0,screen1
                    move.l  d1,screen2
                    lsr.w   #8,d0
                    stop    #$2300
                    move.l  d0,$ffff8200.w
                    stop    #$2300
                    movem.l zero_pal,d0-d7
                    movem.l d0-d7,$ffff8240.w
                    rts
                  endpart
init_mfp:         >PART
                    bsr     flush_keyboard
                    move    #$2700,sr
                    bset    #6,$fffffa09.w
                    bset    #6,$fffffa15.w
                    move.l  #vbl_rout,$00000070.w
                    move.l  #trap0_rout,$00000080.w
                    move.l  #keyboard_rout,$00000118.w
                    move    #$2300,sr
                    rts
                  endpart

init_all:         >PART
                    bsr.s   init_xy_tab
                    bsr.s   init_speed_tab
                    bsr.s   init_mouse
                    bsr     init_keychip
                    lea     song,a0
                    jsr     replayer
                    st      music_active
                    rts
                  endpart
init_xy_tab:      >PART
                    lea     xconv_table,a0
                    moveq   #0,d0
                    moveq   #0,d1
                    moveq   #40-1,d2
ix_2:               moveq   #16-1,d3
ix_1:               move.w  d0,(a0)+
                    move.w  d1,(a0)+
                    addq.w  #1,d1
                    dbra    d3,ix_1
                    addq.w  #4,d0
                    moveq   #0,d1
                    dbra    d2,ix_2

                    lea     yconv_table,a0
                    moveq   #0,d1
                    move.w  #200-1,d0
iy_1:               move.w  d1,(a0)+
                    add.w   #160,d1
                    dbra    d0,iy_1

                    rts
                  endpart
init_speed_tab:   >PART
                    lea     speed_table,a0
ist_1:              moveq   #0,d0
                    move.w  (a0),d0
                    divu    #$00a4,d0
                    move.w  d0,(a0)+
                    tst.w   (a0)
                    bpl.s   ist_1
                    rts
                  endpart
init_mouse:       >PART
                    lea     raw_mouse(pc),a0
                    lea     raw_mouse_mask(pc),a1
                    lea     new_mouse,a2

                    move.w  #10-1,d0
im1_loop:           move.w  (a1)+,(a2)+
                    clr.w   (a2)+
                    move.w  (a0),(a2)+
                    move.w  (a0)+,(a2)+
                    clr.l   (a2)+
                    clr.l   (a2)+
                    dbra    d0,im1_loop

                    move.w  #15-1,d1
                    lea     new_mouse,a0
im4_loop:           move.w  #10-1,d0
im2_loop:           move.l  (a0)+,(a2)+
                    move.l  (a0)+,(a2)+
                    move.l  (a0)+,(a2)+
                    move.l  (a0)+,(a2)+
                    dbra    d0,im2_loop

                    move.w  #10-1,d0
im3_loop:           roxr.w  (a0)
                    roxr.w  8(a0)
                    roxr.w  4(a0)
                    roxr.w  12(a0)
                    roxr.w  6(a0)
                    roxr.w  14(a0)
                    lea     16(a0),a0
                    dbra    d0,im3_loop
                    lea     -16*10(a0),a0
                    dbra    d1,im4_loop

                    lea     new_mouse,a0
                    move.w  #10*16-1,d1
im5_loop:           not.w   (a0)
                    move.w  (a0),2(a0)
                    not.w   8(a0)
                    move.w  8(a0),10(a0)
                    lea     16(a0),a0
                    dbra    d1,im5_loop

                    rts
                  endpart
init_keychip:     >PART
                    move.b  #3,$fffffc00.w
                    move.b  #$96,$fffffc00.w
                    move.b  #3,$fffffc04.w
                    move.b  #$95,$fffffc04.w

                    lea     initkey_tab(pc),a0
                    move.w  #einitkey_tab-initkey_tab-1,d0
wait_send:          btst    #1,$fffffc00.w
                    beq.s   wait_send
                    move.w  #$0950,d7
wk2:                bsr.s   wk
                    dbra    d7,wk2
                    move.b  (a0)+,$fffffc02.w
                    dbra    d0,wait_send
wk:                 rts

                  endpart
init_fader:       >PART

                    move.l  #fade_ptr1,fade_block
                    move.l  #fade_ptr2,fade_block+4
                    move.l  #zero_pal,fade_ptr1+0
                    move.l  #zero_pal,fade_ptr2+0
                    move.l  #current_pal,fade_ptr1+8
                    move.l  #current_pal2,fade_ptr2+8
                    move.w  #4-1,fade_ptr1+14
                    move.w  #4-1,fade_ptr2+14

                    rts

                  endpart
init_mainmenu:    >PART
                    move.l  #mainmenu_coords,coords_ptr
                    bsr.s   draw_mouse
                    move.l  current_pal,current_pal2
                    move.l  current_pal+4,current_pal2+4
                    move.l  #temp_buffer+2,fade_ptr2+0
                    bset    #0,$fffffa07.w
                    bset    #0,$fffffa13.w
                    st      timer1_active
                    rts
                  endpart

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; Exit routines

exit_keychip:     >PART
                    lea     exitkey_tab(pc),a0
                    moveq   #eexitkey_tab-exitkey_tab-1,d0
                    bra     wait_send
                  endpart

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; Mouse routines

draw_mouse:       >PART

                    movea.l screen1,a0
                    lea     new_mouse,a1
                    lea     xconv_table,a2
                    lea     yconv_table,a3

                    move.w  rmouse_x,d0
                    move.w  rmouse_y,d1
                    add.w   d1,d1
                    adda.w  0(a3,d1.w),a0
                    add.w   d0,d0
                    add.w   d0,d0
                    adda.w  0(a2,d0.w),a0
                    move.w  2(a2,d0.w),d0

                    mulu    #10*16,d0
                    lea     0(a1,d0.l),a1
                    movea.l mouse_save_ptr1(pc),a2
                    move.l  a0,(a2)+
                    move.w  #10-1,d6
                    cmpi.w  #200-10,rmouse_y
                    blt.s   no_clip_y
                    move.w  #199,d6
                    sub.w   rmouse_y,d6
no_clip_y:          cmpi.w  #640-16,rmouse_x
                    bgt.s   clip_mouse

                    clr.w   (a2)+

dm1_loop:           move.l  (a0),(a2)+
                    movem.l (a1)+,d0-d3
                    and.l   d0,(a0)
                    or.l    d1,(a0)+
                    move.l  (a0),(a2)+
                    and.l   d2,(a0)
                    or.l    d3,(a0)+
                    lea     160-8(a0),a0
                    dbra    d6,dm1_loop
                    rts

clip_mouse:         move.w  #-1,(a2)+
dm2_loop:           move.l  (a0),(a2)+
                    movem.l (a1)+,d0-d3
                    and.l   d0,(a0)
                    or.l    d1,(a0)
                    lea     160(a0),a0
                    dbra    d6,dm2_loop
                    rts

                  endpart
erase_mouse:      >PART

                    movea.l mouse_save_ptr1(pc),a1
                    tst.l   (a1)
                    beq.s   no_era_mouse
                    movea.l (a1)+,a0
                    move.w  #10-1,d4
                    tst.w   (a1)+
                    bne.s   do_clip_erase
em1_loop:           move.l  (a1)+,(a0)+
                    move.l  (a1)+,(a0)
                    lea     160-4(a0),a0
                    dbra    d4,em1_loop
no_era_mouse:       rts

do_clip_erase:      move.l  (a1)+,(a0)
                    lea     160(a0),a0
                    dbra    d4,do_clip_erase
                    rts

                  endpart
draw_coords:      >PART
                    movea.l screen1,a0
                    addq.l  #4,a0

                    moveq   #0,d0
                    move.w  rmouse_x,d0
                    divu    #10,d0
                    swap    d0
                    bsr.s   draw_charx
                    subq.l  #3,a0
                    clr.w   d0
                    swap    d0
                    divu    #10,d0
                    swap    d0
                    bsr.s   draw_charx
                    subq.l  #1,a0
                    swap    d0
                    bsr.s   draw_charx
                    lea     12(a0),a0

                    moveq   #0,d0
                    move.w  rmouse_y,d0
                    divu    #10,d0
                    swap    d0
                    bsr.s   draw_charx
                    subq.l  #3,a0
                    clr.w   d0
                    swap    d0
                    divu    #10,d0
                    swap    d0
                    bsr.s   draw_charx
                    subq.l  #1,a0
                    swap    d0
                    bsr.s   draw_charx
                    rts

draw_charx:         lea     font,a1
                    move.w  d0,d7
                    add.b   #"0",d7
                    and.w   #$00ff,d7
                    lsl.w   #3,d7
                    lea     0(a1,d7.w),a1
.offset           set 0
                  rept 8
                    move.b  (a1)+,d7
                    not.b   d7
                    and.b   d7,.offset(a0)
                    and.b   d7,.offset+2(a0)
                    not.b   d7

                    move.b  #0,.offset(a0)  ;*******************
                    move.b  #0,.offset+2(a0) ;********************

                    or.b    d7,.offset(a0)
.offset           set .offset+160
                  endr
                    rts
                  endpart

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; Menu routines

check_coords:     >PART
                    move.b  rmouse_buttons,d0
                    btst    #0,d0
                    bne.s   check_backup
                    btst    #2,d0
                    beq.s   no_coords

                    move.w  rmouse_x,d0
                    move.w  rmouse_y,d1
next_coord:         tst.w   (a0)
                    bmi.s   no_coords
                    movem.l (a0)+,d2-d3/a1
                    cmp.w   d2,d1
                    blt.s   next_coord
                    cmp.w   d3,d1
                    bgt.s   next_coord
                    swap    d2
                    swap    d3
                    cmp.w   d2,d0
                    blt.s   next_coord
                    cmp.w   d3,d0
                    bgt.s   next_coord
                    jmp     (a1)
no_coords:          move.w  #-1,d0
                    rts

check_backup:       cmpi.l  #mainmenu_coords,coords_ptr
                    beq.s   no_coords       ;no backup
                    tst.b   sm_active
                    bne.s   no_coords
                    lea     mainmenu,a0
                    bsr.s   do_switch
                    move.l  #mainmenu_coords,coords_ptr
                    rts

                  endpart
do_switch:        >PART
                    move.l  a0,-(sp)
                    bsr     draw_mouse
                    movea.l (sp)+,a0
wbm1:               tst.l   fade_ptr2+4
                    bne.s   wbm1
                    move.l  #zero_pal2,fade_ptr2+4
                    bsr     init_pic
wbm2:               tst.l   fade_ptr2+4
                    bne.s   wbm2
                    bsr     erase_mouse
                    lea     temp_buffer+34,a0
                    movea.l screen1,a1
                    move.w  #32000/8-1,d0
bm_loop:            move.l  (a0)+,(a1)+
                    move.l  (a0)+,(a1)+
                    dbra    d0,bm_loop
                    move.l  #temp_buffer+2,fade_ptr2+4
                    rts
                  endpart
fade_out_all:     >PART
                    move.l  #zero_pal2,fade_ptr1+4
                    move.l  #zero_pal2,fade_ptr2+4
                    rts
                  endpart
return_mainmenu:  >PART
                    lea     mainmenu,a0
                    bsr.s   return_menu
                    move.l  #mainmenu_coords,coords_ptr
                    rts
                  endpart
return_namemenu:  >PART
                    lea     namemenu,a0
                    bsr.s   return_menu
                    move.l  #namemenu_coords,coords_ptr
                    rts
                  endpart
return_menu:      >PART
                    bsr     wait_fade1
                    bsr     wait_fade2
                    bsr.s   fade_out_all

                    bsr     init_pic

                    bsr     wait_fade1
                    bsr     wait_fade2
                    lea     temp_buffer+34,a0
                    movea.l screen1,a1
                    move.w  #(32000/8)-1,d0
rmm_loop:           move.l  (a0)+,(a1)+
                    move.l  (a0)+,(a1)+
                    dbra    d0,rmm_loop
                    move.l  #temp_buffer+2,fade_ptr1+4
                    move.l  #temp_buffer+2,fade_ptr2+4
                    st      timer1_active
                    rts
                  endpart

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; Text routines

do_text:          >PART
                    move.l  a0,text_adr
                    bsr     clr_text_buffer
                    bsr     init_text_buffer
                    bsr     wait_fade1
                    bsr     wait_fade2

                    bsr     cls
                    lea     text_buffer,a0
                    bsr     draw_text
                    bsr     draw_mouse

                    sf      timer1_active
                    move.l  #text_pal,fade_ptr1+4

d2t_loop:           bsr     wvbl
                    bsr     switch_screens
                    bsr     erase_mouse
d2t_loop3:          bsr     text_handler
                    bsr     draw_text
                    bsr     draw_mouse
                    bsr     check_search

                    cmpi.b  #98,current_key
                    bne.s   no_time2
                    move.w  #$0003,$ffff8240.w
no_time2:           btst    #0,rmouse_buttons
                    beq.s   d2t_loop

                    bsr     wait_fade1
                    bsr     wait_fade2

                    rts

d2t_loop2:          bsr     wvbl
                    bsr     switch_screens
                    bsr     erase_mouse
                    bsr     text_handler
                    bsr     draw_text2
                    bsr     search_menu
                    bsr     draw_mouse

                    cmpi.b  #98,current_key
                    bne.s   no_time22
                    move.w  #$0003,$ffff8240.w
no_time22:          btst    #0,rmouse_buttons
                    beq.s   d2t_loop2
                    tst.l   fade_ptr1+4
                    bne.s   d2t_loop2
                    move.l  #text_pal,fade_ptr1+4
                    bsr     erase_mouse
                    bsr     switch_screens
                    bsr     erase_mouse
                    bsr     clear_search
                    bsr     draw_mouse
                    bsr     switch_screens
                    bsr     draw_mouse
                    bra     d2t_loop

                  endpart

init_text_buffer: >PART
                    move.l  a1,d0

                    lea     text_buffer,a1
                    lea     font,a2
                    lea     search_list,a5
                    moveq   #0,d6
                    moveq   #0,d7

                    tst.l   d0
                    bne.s   do_name

next_char:          moveq   #0,d0
                    move.b  (a0)+,d0
                    beq.s   end_text
                    cmp.b   #10,d0
                    beq.s   do_lf
                    cmp.b   #13,d0
                    beq.s   do_cr
                    cmp.b   #"~",d0
                    beq.s   do_kop
                    bsr     draw_char
                    addq.l  #1,d6
                    bra.s   next_char

do_lf:              addq.l  #8,d7
                    bra.s   next_char

do_cr:              moveq   #0,d6
                    bra.s   next_char

do_kop:             add.l   #4,d7
                    move.l  d7,(a5)+
                    tst.b   editorial_active
                    bne.s   next_char
                    move.b  (a0)+,d0
                    sub.b   #"a",d0
                    bsr     draw_kop
                    moveq   #0,d6
                    add.l   #21,d7
                    addq.l  #2,a0
                    bra.s   next_char

do_name:            movea.l d0,a3
                    bsr     draw_name
                    move.l  #27,d7
                    bra.s   next_char

end_text:           cmpi.l  #200,d7
                    bge.s   text_length_ok
                    move.l  #200,d7
text_length_ok:     sub.l   #200,d7
                    move.l  d7,text_length
                    clr.l   text_offset
                    clr.l   text_speed
                    move.l  #speed_table,speed_ptr
                    clr.w   text_direction
                    rts

                  endpart
clr_text_buffer:  >PART
                    movem.l d0-d1/a0,-(sp)
                    lea     text_buffer,a0
                    moveq   #0,d1
                    move.w  #300000/16-1,d0
clr_loop:           move.l  d1,(a0)+
                    move.l  d1,(a0)+
                    move.l  d1,(a0)+
                    move.l  d1,(a0)+
                    dbra    d0,clr_loop
                    movem.l (sp)+,d0-d1/a0
                    rts
                  endpart
text_handler:     >PART
                    cmpi.w  #199,rmouse_y
                    beq     move_text_down
                    cmpi.b  #80,current_key
                    beq     move_text_down
                    cmpi.w  #0,rmouse_y
                    beq     move_text_up
                    cmpi.b  #72,current_key
                    beq     move_text_up

                    cmpi.w  #1,text_direction
                    beq     slow_down_down
                    cmpi.w  #2,text_direction
                    beq     slow_down_up

move_done:          lea     text_buffer,a0
                    move.l  text_offset,d0
                    add.l   text_speed,d0

                    cmp.l   text_length,d0
                    ble.s   to_ok1
                    clr.w   text_direction
                    clr.l   text_speed
                    move.l  #speed_table,speed_ptr
                    move.l  text_length,d0
                    bra.s   to_ok2

to_ok1:             tst.l   d0
                    bpl.s   to_ok2
                    clr.w   text_direction
                    clr.l   text_speed
                    move.l  #speed_table,speed_ptr
                    moveq   #0,d0

to_ok2:             move.l  d0,text_offset
                    mulu    #80,d0
                    lea     0(a0,d0.l),a0
                    rts

text_still:         clr.l   text_speed
                    clr.w   text_direction
                    bra.s   move_done

move_text_down:     cmpi.w  #1,text_direction
                    beq.s   move_text_more_down
                    cmpi.w  #2,text_direction
                    beq     move_text_less_up
                    lea     speed_table,a0
                    moveq   #0,d0
                    move.w  (a0)+,d0
                    move.l  d0,text_speed
                    move.l  a0,speed_ptr
                    move.w  #1,text_direction
                    bra     move_done

move_text_up:       cmpi.w  #1,text_direction
                    beq.s   move_text_less_down
                    cmpi.w  #2,text_direction
                    beq.s   move_text_more_up
                    lea     speed_table,a0
                    moveq   #0,d0
                    move.w  (a0)+,d0
                    neg.l   d0
                    move.l  d0,text_speed
                    move.l  a0,speed_ptr
                    move.w  #2,text_direction
                    bra     move_done

move_text_more_down:
                    movea.l speed_ptr,a0
                    cmpi.w  #-1,(a0)
                    beq.s   no_mtmd
                    moveq   #0,d0
                    move.w  (a0)+,d0
                    move.l  d0,text_speed
                    move.l  a0,speed_ptr
no_mtmd:            bra     move_done

move_text_less_down:
                    movea.l speed_ptr,a0
                    cmpa.l  #speed_table,a0
                    beq.s   no_mtld
                    moveq   #0,d0
                    move.w  -(a0),d0
                    move.l  d0,text_speed
                    move.l  a0,speed_ptr
                    bra     move_done
no_mtld:            move.w  #2,text_direction
                    bra     move_done

move_text_more_up:
                    movea.l speed_ptr,a0
                    cmpi.w  #-1,(a0)
                    beq.s   no_mtmu
                    moveq   #0,d0
                    move.w  (a0)+,d0
                    neg.l   d0
                    move.l  d0,text_speed
                    move.l  a0,speed_ptr
no_mtmu:            bra     move_done

move_text_less_up:
                    movea.l speed_ptr,a0
                    cmpa.l  #speed_table,a0
                    beq.s   no_mtlu
                    moveq   #0,d0
                    move.w  -(a0),d0
                    neg.l   d0
                    move.l  d0,text_speed
                    move.l  a0,speed_ptr
                    bra     move_done
no_mtlu:            move.w  #1,text_direction
                    bra     move_done

slow_down_down:     movea.l speed_ptr,a0
                    cmpa.l  #speed_table,a0
                    beq     text_still
                    moveq   #0,d0
                    move.w  -(a0),d0
                    move.l  d0,text_speed
                    move.l  a0,speed_ptr
                    bra     move_done

slow_down_up:       movea.l speed_ptr,a0
                    cmpa.l  #speed_table,a0
                    beq     text_still
                    moveq   #0,d0
                    move.w  -(a0),d0
                    neg.l   d0
                    move.l  d0,text_speed
                    move.l  a0,speed_ptr
                    bra     move_done

                  endpart

check_search:     >PART
                    tst.b   info_active
                    bne.s   no_search
                    tst.b   is_active
                    bne.s   go_is
                    btst    #2,rmouse_buttons
                    beq.s   no_search
                    tst.l   fade_ptr1+4
                    bne.s   no_search
                    move.l  #search_pal,fade_ptr1+4
                    st      is_active
no_search:          rts

go_is:              tst.l   fade_ptr1+4
;                    bne     no_search
                    sf      is_active
                    move.l  #d2t_loop2,(sp)
                    rts
                  endpart
search_menu:      >PART
                    bsr     draw_search

                    st      sm_active
                    lea     search_coords(pc),a0
                    tst.b   editorial_active
                    beq.s   gos
                    lea     search_coords2(pc),a0
gos:                bsr     check_coords
                    sf      sm_active
                    tst.w   d0
                    bmi.s   no_seek
                    cmp.w   #6,d0
                    beq.s   tit_check
fetch_list:         add.w   d0,d0
                    add.w   d0,d0
                    lea     search_list,a0
                    move.l  0(a0,d0.w),d0
                    move.l  d0,text_offset
                    clr.w   text_direction
                    clr.l   text_speed
no_seek:            rts

tit_check:          tst.b   editorial_active
                    bne.s   fetch_list
                    tst.w   d1
                    beq.s   check_for_odd1
                    cmpi.l  #odessa_text,text_adr
                    beq.s   fetch_list
                    rts

check_for_odd1:     cmpi.l  #odessa_text,text_adr
                    bne.s   fetch_list
                    rts

                  endpart

draw_char:        >PART
                    lsl.w   #3,d0
                    lea     0(a2,d0.w),a3

                    move.w  d7,d1
                    mulu    #80,d1
                    add.l   d6,d1
                    lea     0(a1,d1.l),a4

                    move.b  (a3)+,(a4)
                    move.b  (a3)+,80*1(a4)
                    move.b  (a3)+,80*2(a4)
                    move.b  (a3)+,80*3(a4)
                    move.b  (a3)+,80*4(a4)
                    move.b  (a3)+,80*5(a4)
                    move.b  (a3)+,80*6(a4)
                    move.b  (a3)+,80*7(a4)
                    rts
                  endpart
draw_name:        >PART
                    movea.l a1,a4
                    move.w  #(27*160)/8-1,d0
dn_l:               move.w  (a3),(a4)+
                    move.w  4(a3),(a4)+
                    addq.l  #8,a3
                    dbra    d0,dn_l
                    rts
                  endpart
draw_kop:         >PART
                    lea     koppen+34,a3
                    cmp.b   #9,d0
                    blt.s   use_koppen1
                    lea     koppen2+34,a3
                    sub.b   #9,d0
use_koppen1:        and.w   #$00ff,d0
                    mulu    #21*160,d0
                    lea     0(a3,d0.l),a3
                    move.l  d7,d1
                    mulu    #80,d1
                    lea     0(a1,d1.l),a4
                    move.w  #(21*160)/8-1,d0
dk_loop:            move.w  (a3),(a4)+
                    move.w  4(a3),(a4)+
                    addq.l  #8,a3
                    dbra    d0,dk_loop
                    rts
                  endpart
draw_text:        >PART
                    movea.l screen1,a1
                    move.w  #200-1,d0
dt_loop:            movea.l d0,a2

                    movem.l (a0)+,d0-d7/a3-a6
                    move.l  d0,2(a1)
                    move.l  d1,8*1+2(a1)
                    move.l  d2,8*2+2(a1)
                    move.l  d3,8*3+2(a1)
                    move.l  d4,8*4+2(a1)
                    move.l  d5,8*5+2(a1)
                    move.l  d6,8*6+2(a1)
                    move.l  d7,8*7+2(a1)
                    move.l  a3,8*8+2(a1)
                    move.l  a4,8*9+2(a1)
                    move.l  a5,8*10+2(a1)
                    move.l  a6,8*11+2(a1)
                    movem.l (a0)+,d0-d7
                    move.l  d0,8*12+2(a1)
                    move.l  d1,8*13+2(a1)
                    move.l  d2,8*14+2(a1)
                    move.l  d3,8*15+2(a1)
                    move.l  d4,8*16+2(a1)
                    move.l  d5,8*17+2(a1)
                    move.l  d6,8*18+2(a1)
                    move.l  d7,8*19+2(a1)
                    lea     160(a1),a1
                    move.l  a2,d0
                    dbra    d0,dt_loop
                    rts
                  endpart
draw_text2:       >PART
                    movea.l screen1,a1
                    move.w  #68-1,d0
dt_loop2:           movea.l d0,a2
                    movem.l (a0)+,d0-d7/a3-a6
                    move.l  d0,2(a1)
                    move.l  d1,8*1+2(a1)
                    move.l  d2,8*2+2(a1)
                    move.l  d3,8*3+2(a1)
                    move.l  d4,8*4+2(a1)
                    move.l  d5,8*5+2(a1)
                    move.l  d6,8*6+2(a1)
                    move.l  d7,8*7+2(a1)
                    move.l  a3,8*8+2(a1)
                    move.l  a4,8*9+2(a1)
                    move.l  a5,8*10+2(a1)
                    move.l  a6,8*11+2(a1)
                    movem.l (a0)+,d0-d7
                    move.l  d0,8*12+2(a1)
                    move.l  d1,8*13+2(a1)
                    move.l  d2,8*14+2(a1)
                    move.l  d3,8*15+2(a1)
                    move.l  d4,8*16+2(a1)
                    move.l  d5,8*17+2(a1)
                    move.l  d6,8*18+2(a1)
                    move.l  d7,8*19+2(a1)
                    lea     160(a1),a1
                    move.l  a2,d0
                    dbra    d0,dt_loop2

                    move.w  #63-1,d0
dt_loop3:           movea.l d0,a2
                    movem.l (a0)+,d0-d6
                    move.l  d0,2(a1)
                    move.l  d1,8*1+2(a1)
                    move.l  d2,8*2+2(a1)
                    move.l  d3,8*3+2(a1)
                    move.l  d4,8*4+2(a1)
                    move.l  d5,8*5+2(a1)
                    move.l  d6,8*6+2(a1)
                    lea     6*4(a0),a0
                    movem.l (a0)+,d0-d6
                    move.l  d0,8*13+2(a1)
                    move.l  d1,8*14+2(a1)
                    move.l  d2,8*15+2(a1)
                    move.l  d3,8*16+2(a1)
                    move.l  d4,8*17+2(a1)
                    move.l  d5,8*18+2(a1)
                    move.l  d6,8*19+2(a1)
                    lea     160(a1),a1
                    move.l  a2,d0
                    dbra    d0,dt_loop3

                    move.w  #69-1,d0
dt_loop4:           movea.l d0,a2
                    movem.l (a0)+,d0-d7/a3-a6
                    move.l  d0,2(a1)
                    move.l  d1,8*1+2(a1)
                    move.l  d2,8*2+2(a1)
                    move.l  d3,8*3+2(a1)
                    move.l  d4,8*4+2(a1)
                    move.l  d5,8*5+2(a1)
                    move.l  d6,8*6+2(a1)
                    move.l  d7,8*7+2(a1)
                    move.l  a3,8*8+2(a1)
                    move.l  a4,8*9+2(a1)
                    move.l  a5,8*10+2(a1)
                    move.l  a6,8*11+2(a1)
                    movem.l (a0)+,d0-d7
                    move.l  d0,8*12+2(a1)
                    move.l  d1,8*13+2(a1)
                    move.l  d2,8*14+2(a1)
                    move.l  d3,8*15+2(a1)
                    move.l  d4,8*16+2(a1)
                    move.l  d5,8*17+2(a1)
                    move.l  d6,8*18+2(a1)
                    move.l  d7,8*19+2(a1)
                    lea     160(a1),a1
                    move.l  a2,d0
                    dbra    d0,dt_loop4

                    rts
                  endpart
draw_search:      >PART
                    tst.b   editorial_active
                    bne     draw_search2
                    lea     jump_to+34,a0
                    movea.l screen1,a1
                    movea.l screen2,a2
                    lea     14*4+68*160(a1),a1
                    lea     14*4+68*160(a2),a2

.offset           set 0
                  rept 63
                    movem.l .offset(a0),d0-d7/a3-a6
                    movem.l d0-d7/a3-a6,.offset(a1)
                    movem.l d0-d7/a3-a6,.offset(a2)
                    move.l  .offset+12*4(a0),.offset+12*4(a1)
                    move.l  .offset+12*4(a0),.offset+12*4(a2)
.offset           set .offset+40*4
                  endr

                    rts

draw_search2:       lea     jump_to+34+63*160,a0
                    movea.l screen1,a1
                    movea.l screen2,a2
                    lea     14*4+68*160(a1),a1
                    lea     14*4+68*160(a2),a2

.offset           set 0
                  rept 63
                    movem.l .offset(a0),d0-d7/a3-a6
                    movem.l d0-d7/a3-a6,.offset(a1)
                    movem.l d0-d7/a3-a6,.offset(a2)
.offset           set .offset+40*4
                  endr

                    rts


                  endpart

clear_search:     >PART
                    movea.l screen1,a0
                    movea.l screen2,a1
                    lea     14*4+68*160(a0),a0
                    lea     14*4+68*160(a1),a1

                    moveq   #0,d0
                    moveq   #0,d1
                    moveq   #0,d2
                    moveq   #0,d3
                    moveq   #0,d4
                    moveq   #0,d5
                    moveq   #0,d6
                    moveq   #0,d7
                    suba.l  a2,a2
                    suba.l  a3,a3
                    suba.l  a4,a4
                    suba.l  a5,a5
                    suba.l  a6,a6

.offset           set 0
                  rept 63
                    movem.l d0-d7/a2-a6,.offset(a0)
                    movem.l d0-d7/a2-a6,.offset(a1)
.offset           set .offset+40*4
                  endr
                    rts
                  endpart

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; Intro routines

run_intro:        >PART

                    lea     intro_list(pc),a6
intro_loop:         movea.l 4(a6),a0
                    tst.w   (a0)
                    beq.s   pic_ok
                    bsr.s   init_pic
pic_ok:
                    move.l  (a6),d0
                    bsr.s   wait_music

                    move.l  #zero_pal2,fade_ptr1+4
wri1:               tst.l   fade_ptr1+4
                    bne.s   wri1

                    lea     temp_buffer+34,a1
                    movea.l screen1,a2
                    move.w  #(32000/8)-1,d0
ri1:                move.l  (a1)+,(a2)+
                    move.l  (a1)+,(a2)+
                    dbra    d0,ri1

                    move.l  temp_buffer+2,temp_palette
                    move.l  temp_buffer+6,temp_palette+4

                    move.l  #temp_palette,fade_ptr1+4 ;fadein
wri2:               tst.l   fade_ptr1+4
                    bne.s   wri2

                    addq.l  #8,a6           ;next one
                    tst.w   (a6)
                    bpl.s   intro_loop
                    rts
                  endpart
init_pic:         >PART
                    movea.l a0,a2
                    lea     temp_buffer,a1
                    move.w  #32034/8-1,d0
ip1:                move.l  (a2)+,(a1)+
                    move.l  (a2)+,(a1)+
                    dbra    d0,ip1
                    move.w  (a2)+,(a1)+
                    clr.w   (a0)
                    rts
                  endpart
wait_music:       >PART
                    cmp.l   ex_timer,d0
                    bne.s   wait_music
                    rts

ex_timer:         ds.l 1
                  endpart
intro_list:       >PART
                  ifeq debug_mode
                  dc.l $0000015d
                  dc.l pajjigs
                  dc.l $000002e3
                  dc.l pajtitle
                  dc.l $00000463
                  dc.l credits
                  dc.l $000005dd
                  dc.l mainmenu
                  dc.w -1
                  else
                  dc.l $00000010
                  dc.l mainmenu
                  dc.w -1
                  endc
                  endpart

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; Buttons

button_editorial: >PART
                    bsr     wait_fade1
                    bsr     wait_fade2
                    bsr     fade_out_all

                    lea     editorial_text(pc),a0
                    suba.l  a1,a1
                    st      editorial_active
                    bsr     do_text
                    sf      editorial_active
                    bra     return_mainmenu
                  endpart
button_members:   >PART
                    lea     namemenu,a0
                    bsr     do_switch
                    move.l  #namemenu_coords,coords_ptr
                    rts
                  endpart
button_info:      >PART
                    bsr     wait_fade1
                    bsr     wait_fade2
                    bsr     fade_out_all

                    lea     info_text(pc),a0
                    suba.l  a1,a1
                    st      info_active
                    bsr     do_text
                    sf      info_active
                    bra     return_mainmenu
                  endpart
button_exit:      >PART
                    addq.l  #4,sp
                    bra     exit
                  endpart
button_arcade:    >PART
                    bsr     wait_fade1
                    bsr     wait_fade2
                    bsr     fade_out_all

                    lea     arcade_text(pc),a0
                    lea     pjnames+34,a1
                    bsr     do_text
                    bra     return_namemenu
                    rts
                  endpart
button_bat:       >PART
                    bsr     wait_fade1
                    bsr     wait_fade2
                    bsr     fade_out_all

                    lea     bat_text(pc),a0
                    lea     pjnames+34+27*160*1,a1
                    bsr     do_text
                    bra     return_namemenu
                    rts
                  endpart
button_chrome:    >PART
                    bsr     wait_fade1
                    bsr     wait_fade2
                    bsr     fade_out_all

                    lea     chrome_text,a0
                    lea     pjnames+34+27*160*2,a1
                    bsr     do_text
                    bra     return_namemenu
                    rts
                  endpart
button_djmash:    >PART
                    bsr     wait_fade1
                    bsr     wait_fade2
                    bsr     fade_out_all

                    lea     djmash_text,a0
                    lea     pjnames+34+27*160*3,a1
                    bsr     do_text
                    bra     return_namemenu
                    rts
                  endpart
button_mandrome:  >PART
                    bsr     wait_fade1
                    bsr     wait_fade2
                    bsr     fade_out_all

                    lea     mandrome_text,a0
                    lea     pjnames+34+27*160*4,a1
                    bsr     do_text
                    bra     return_namemenu
                    rts
                  endpart
button_mysteria:  >PART
                    bsr     wait_fade1
                    bsr     wait_fade2
                    bsr     fade_out_all

                    lea     mysteria_text,a0
                    lea     pjnames+34+27*160*5,a1
                    bsr     do_text
                    bra     return_namemenu
                    rts
                  endpart
button_odessa:    >PART
                    bsr     wait_fade1
                    bsr     wait_fade2
                    bsr     fade_out_all

                    lea     odessa_text,a0
                    lea     pjnames2+34,a1
                    bsr     do_text
                    bra     return_namemenu
                    rts
                  endpart
button_rapido:    >PART
                    bsr     wait_fade1
                    bsr     wait_fade2
                    bsr     fade_out_all

                    lea     rapido_text,a0
                    lea     pjnames2+34+27*160*1,a1
                    bsr     do_text
                    bra     return_namemenu
                    rts
                  endpart
button_scavenger: >PART
                    bsr     wait_fade1
                    bsr     wait_fade2
                    bsr     fade_out_all

                    lea     scavenger_text,a0
                    lea     pjnames2+34+27*160*2,a1
                    bsr     do_text
                    bra     return_namemenu
                    rts
                  endpart
button_stash:     >PART
                    bsr     wait_fade1
                    bsr     wait_fade2
                    bsr     fade_out_all

                    lea     stash_text,a0
                    lea     pjnames2+34+27*160*3,a1
                    bsr     do_text
                    bra     return_namemenu
                    rts
                  endpart
button_wingleader:>PART
                    bsr     wait_fade1
                    bsr     wait_fade2
                    bsr     fade_out_all

                    lea     wingleader_text,a0
                    lea     pjnames2+34+27*160*4,a1
                    bsr     do_text
                    bra     return_namemenu
                    rts
                  endpart
button_zanac:     >PART
                    bsr     wait_fade1
                    bsr     wait_fade2
                    bsr     fade_out_all

                    lea     zanac_text,a0
                    lea     pjnames2+34+27*160*5,a1
                    bsr     do_text
                    bra     return_namemenu
                    rts
                  endpart

button_personalia:>PART
                    moveq   #0,d0
                    rts
                  endpart
button_demos:     >PART
                    moveq   #1,d0
                    rts
                  endpart
button_games:     >PART
                    moveq   #2,d0
                    rts
                  endpart
button_art:       >PART
                    moveq   #3,d0
                    rts
                  endpart
button_techno:    >PART
                    moveq   #4,d0
                    rts
                  endpart
button_food:      >PART
                    moveq   #5,d0
                    rts
                  endpart
button_girls:     >PART
                    moveq   #6,d0
                    moveq   #0,d1
                    rts
                  endpart
button_boys:      >PART
                    moveq   #6,d0
                    moveq   #1,d1
                    rts
                  endpart
button_psycho:    >PART
                    moveq   #7,d0
                    rts
                  endpart
button_sex:       >PART
                    moveq   #8,d0
                    rts
                  endpart
button_clothes:   >PART
                    moveq   #9,d0
                    rts
                  endpart
button_drugs:     >PART
                    moveq   #10,d0
                    rts
                  endpart
button_events:    >PART
                    moveq   #11,d0
                    rts
                  endpart
button_feelings:  >PART
                    moveq   #12,d0
                    rts
                  endpart
button_greetings: >PART
                    moveq   #13,d0
                    rts
                  endpart

button_aries      equ button_personalia
button_taurus     equ button_demos
button_gemini     equ button_games
button_cancer     equ button_art
button_leo        equ button_techno
button_virgo      equ button_food
button_libra      equ button_girls
button_scorpio    equ button_psycho
button_sagittarius equ button_sex
button_capricorn  equ button_clothes
button_aquarius   equ button_drugs
button_pisces     equ button_events

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; Universal Routines

wvbl:             >PART
                    move.w  vbl_ctr,d0
wvbl_l:             cmp.w   vbl_ctr,d0
                    beq.s   wvbl_l
                    rts
                  endpart
cls:              >PART
                    movea.l screen1,a0
                    movea.l screen2,a1
                    moveq   #0,d1
                    move.w  #32000/8-1,d0
cls_loop:           move.l  d1,(a0)+
                    move.l  d1,(a0)+
                    move.l  d1,(a1)+
                    move.l  d1,(a1)+
                    dbra    d0,cls_loop
                    rts
                  endpart
switch_screens:   >PART
                    move.l  screen2,d0
                    move.l  screen1,screen2
                    move.l  d0,screen1
                    lsr.w   #8,d0
                    move.l  d0,$ffff8200.w

                    move.l  mouse_save_ptr1(pc),d0
                    move.l  mouse_save_ptr2(pc),mouse_save_ptr1
                    move.l  d0,mouse_save_ptr2
                    rts
                  endpart
wait_fade1:       >PART
                    tst.l   fade_ptr1+4
                    bne.s   wait_fade1
                    rts
                  endpart
wait_fade2:       >PART
                    tst.l   fade_ptr2+4
                    bne.s   wait_fade2
                    rts
                  endpart

                  ds.b 1024
ustack:           ds.l 1
                  ds.b 1024
stack:            ds.l 1

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; Data Segment

                  data
                  >PART 'keyboard'
initkey_tab:      dc.b $09,$02,$7f,$00,$c7
                  dc.b $10
start_coos:       dc.b $0e,0,$01,$96,$00,$90
einitkey_tab:
exitkey_tab:      dc.b 8
eexitkey_tab:
                  even

                  endpart
                  >PART 'mouse'
mouse_save_ptr1:  dc.l mouse_save_buffer1
mouse_save_ptr2:  dc.l mouse_save_buffer2

raw_mouse:        dc.w %0000000000000000
                  dc.w %0110000000000000
                  dc.w %0011110000000000
                  dc.w %0001111110000000
                  dc.w %0000111111110000
                  dc.w %0000011111111110
                  dc.w %0000001111111000
                  dc.w %0000000110001110
                  dc.w %0000000000000011
                  dc.w %0000000000000000

raw_mouse_mask:   dc.w %1110000000000000
                  dc.w %1111110000000000
                  dc.w %0111111110000000
                  dc.w %0011111111110000
                  dc.w %0001111111111110
                  dc.w %0000111111111111
                  dc.w %0000011111111110
                  dc.w %0000001111111111
                  dc.w %0000000110001111
                  dc.w %0000000000000011


                  endpart
                  >PART 'coords'

mainmenu_coords:
                  dc.w 92,46,156,78         ;x1,y1,x2,y2
                  dc.l button_editorial

                  dc.w 92,86,156,118
                  dc.l button_members

                  dc.w 92,126,156,158
                  dc.l button_info

                  dc.w 92,166,156,198
                  dc.l button_exit

                  dc.w -1

namemenu_coords:
                  dc.w 53,55+56,78,67+56
                  dc.l button_zanac

                  dc.w 53,57,78,13+56
                  dc.l button_bat

                  dc.w 53,37+56,78,49+56
                  dc.l button_scavenger

                  dc.w 53,73+56,78,85+56
                  dc.l button_odessa

                  dc.w 53,19+56,78,31+56
                  dc.l button_rapido

                  dc.w 343,57,369,13+56
                  dc.l button_arcade

                  dc.w 343,73+56,369,85+56
                  dc.l button_stash

                  dc.w 53,91+56,78,103+56
                  dc.l button_chrome

                  dc.w 343,37+56,369,49+56
                  dc.l button_mandrome

                  dc.w 343,91+56,369,103+56
                  dc.l button_wingleader

                  dc.w 343,55+56,369,67+56
                  dc.l button_mysteria

                  dc.w 343,19+56,369,31+56
                  dc.l button_djmash

                  dc.w -1

search_coords:
                  dc.w 233,72,266,88
                  dc.l button_personalia

                  dc.w 272,72,304,88
                  dc.l button_demos

                  dc.w 311,72,344,88
                  dc.l button_games

                  dc.w 350,72,382,88
                  dc.l button_art

                  dc.w 389,72,420,88
                  dc.l button_techno

                  dc.w 233,91,266,107
                  dc.l button_food

                  dc.w 272,91,304,107
                  dc.l button_girls

                  dc.w 311,91,344,107
                  dc.l button_boys

                  dc.w 350,91,382,107
                  dc.l button_psycho

                  dc.w 389,91,420,107
                  dc.l button_sex

                  dc.w 233,110,266,126
                  dc.l button_clothes

                  dc.w 272,110,304,126
                  dc.l button_drugs

                  dc.w 311,110,344,126
                  dc.l button_events

                  dc.w 350,110,382,126
                  dc.l button_feelings

                  dc.w 389,110,420,126
                  dc.l button_greetings

                  dc.w -1

search_coords2:
                  dc.w 233,72,266,88
                  dc.l button_aries

                  dc.w 272,72,304,88
                  dc.l button_taurus

                  dc.w 311,72,344,88
                  dc.l button_gemini

                  dc.w 350,72,382,88
                  dc.l button_cancer

                  dc.w 233,91,266,107
                  dc.l button_leo

                  dc.w 272,91,304,107
                  dc.l button_virgo

                  dc.w 311,91,344,107
                  dc.l button_libra

                  dc.w 350,91,382,107
                  dc.l button_scorpio

                  dc.w 233,110,266,126
                  dc.l button_sagittarius

                  dc.w 272,110,304,126
                  dc.l button_capricorn

                  dc.w 311,110,344,126
                  dc.l button_aquarius

                  dc.w 350,110,382,126
                  dc.l button_pisces

                  dc.w -1

                  endpart
                  PART 'texts'

                  path 'D:\PAJARO.SSD\TEXTS.SSD\'

editorial_text:   ibytes 'EDTORIAL.TXT'
                  dc.b 0
info_text:        ibytes 'INFO.TXT'
                  dc.b 0

bat_text:         ibytes 'BAT.TXT'
                  dc.b 0

                  path 'FINISHED.TXT\'
arcade_text:      ibytes 'ARCADE.TXT'
                  dc.b 0
chrome_text:      ibytes 'CHROME.TXT'
                  dc.b 0
djmash_text:      ibytes 'DJMASH.TXT'
                  dc.b 0
mandrome_text:    ibytes 'MANDROME.TXT'
                  dc.b 0
mysteria_text:    ibytes 'MYSTERIA.TXT'
                  dc.b 0
odessa_text:      ibytes 'ODESSA.TXT'
                  dc.b 0
rapido_text:      ibytes 'RAPIDO.TXT'
                  dc.b 0
scavenger_text:   ibytes 'SCAVY.TXT'
                  dc.b 0
stash_text:       ibytes 'STASH.TXT'
                  dc.b 0
wingleader_text:  ibytes 'WINGLEADER.TXT'
                  dc.b 0
zanac_text:       ibytes 'ZANAC.TXT'
                  dc.b 0
                  even
                  endpart
                  >PART 'font'
                  path 'D:\PAJARO.SSD\TABLES.SSD\'
font:             ds.b 32*8
                  ibytes 'MEDFONT.BIN'
                  ds.b 8
                  dc.b %00010000
                  dc.b %00010000
                  dc.b %00010000
                  dc.b %00010000
                  dc.b %00010000
                  dc.b %00010000
                  dc.b %00010000
                  dc.b %00010000
                  ds.b 130*8
                  dc.b %00000000
                  dc.b %11111110
                  dc.b %00000000
                  dc.b %00000000
                  dc.b %00000000
                  dc.b %00000000
                  dc.b %00000000
                  dc.b %00000000
                  even
                  endpart
                  >PART 'tables'
                  path 'D:\PAJARO.SSD\TABLES.SSD\'

speed_table:      ibytes 'TOKIO.TAB'
                  dc.w -1
                  even
                  endpart
                  >PART 'files music'

                  path 'E:\SCAVENGE.MUS\SONGS.CM2\'
song:             ibytes 'AVENGER.SNG'
                  even
                  path 'D:\PAJARO.SSD\MUSIC.SSD\'
replayer:         ibytes 'CM2_PLAY.BIN'
                  even

                  endpart
                  >PART 'screens'

zero_pal2:        dc.w $0001,$0001,$0001,$0001
text_pal:         dc.w $0001,$0777,$0777,$0777
search_pal:       dc.w $0001,$0002,$0002,$0777

                  path 'D:\PAJARO.SSD\PICTURES.SSD\'

mainmenu:         ibytes 'MAINMENU.PI2'
namemenu:         ibytes 'NAMEMENU.PI2'
koppen:           ibytes 'KOPPEN.PI2'
koppen2:          ibytes 'KOPPEN2.PI2'
pjnames:          ibytes 'PJNAMES.PI2'
pjnames2:         ibytes 'PJNAMES2.PI2'
jump_to:          ibytes 'JUMP_TO.PI2'

text_buffer:

pajjigs:          ibytes 'PAJJIGS.PI2'
pajtitle:         ibytes 'PAJTITLE.PI2'
credits:          ibytes 'CREDITS.PI2'

text_buffer2:
                  endpart

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; Bss Segment

                  bss
start_bss:
                  >PART 'temp'
                  ds.b (410000)-(text_buffer2-text_buffer)

temp_buffer:      ds.b 33000
                  endpart
                  >PART 'base'

                  ifne system
old_regs:         ds.l 1
                  ds.b 2
                  ds.w 16
                  ds.w 1
                  ds.l 2
                  ds.l 9
                  endc

                  endpart
                  >PART 'music'
note_count:       ds.w 1                    ;voordeler voor noot-snelheid (ALTIJD beginnen met 1)
pos_now:          ds.w 1                    ;huidige POSITION
pat_now:          ds.w 1                    ;huidige PATTERN
pat_tab:          ds.l 120                  ;tabel met pointers naar patterns
pat_base:         ds.l 1                    ;pointer naar BEGIN huidige pattern
pat_lin:          ds.w 1                    ;pattern regel
pat_ptr:          ds.l 1                    ;pointer naar huidige plaats in patter(=pat_base+14*
env_0:            ds.b 10                   ;10 lege bytes als valse envelope
sam_tab:          ds.l 32                   ;pointers naar samples (laatste 16 zijn loze pointers)
sam_tot:          ds.l 1                    ;totale lengte samples

psgfreq           equ 0                     ;frequentie die uiteindelijk in PSG moet
g_freq            equ 2                     ;globale (noot-) frequentie (waarom long? -upper word gaat naar PSG, lower word is achter de komma)
p_freq            equ 4                     ;huidige frequentie zonder tremolo(bij TIE belangrijk)
tie_stp           equ 6                     ;stap van tie
trem_offs         equ 8                     ;offset in tremolo tabel
vibr_speed        equ 10                    ;snelheid van tremolo
vibr_depth        equ 12                    ;diepte van tremolo
psgvol            equ 14                    ;volume dat uiteindelijk in PSG moet
g_vol             equ 15                    ;globaal volume
env_ptr           equ 16                    ;pointer naar envelope tabel
env_offs          equ 20                    ;offset in die tabel
env_att           equ 22                    ;offset einde attack
env_sus           equ 24                    ;offset einde sustain
env_rel           equ 26                    ;offset einde release
pit_ptr           equ 28                    ;pointer naar pitch envelope tabel
pit_offs          equ 32                    ;offset in pitch envelope tabel
pit_att           equ 34                    ;offset einde pitch attack
pit_sus           equ 36                    ;offset einde pitch sustain
pit_rel           equ 38                    ;offset einde pitch release
pit_mode          equ 40                    ;<>0 : pitch staat aan
noise_freq        equ 42                    ;frequentie ruis voor PSG
sound_mode        equ 44                    ;masker voor reg #7
h_env_type        equ 45                    ;type hardware envelope
h_env_freq        equ 46                    ;frequentie hardware envelope
interval1         equ 48                    ;interval #1 in aantal noten
interval2         equ 50                    ;interval #2 in aantal noten
int_freq1         equ 52                    ;interval #1 in relatieve frequency
int_freq2         equ 54                    ;interval #2 in relatieve frequency
int_now           equ 56                    ;welke interval zijn we? (0=normaal, 1=interval #1, 2=interval #2)
instr_no          equ 57                    ;nummer huidige instrument (om te vergelijken)
silent            equ 58                    ;als byte<>0 moeten we stil zijn

specials          equ 60
nois_ctrl         equ 64
tone_ctrl         equ 68
wave_ctrl         equ 72
db_flag           equ 76
da_flag           equ 77
nois_flag         equ 78
tone_flag         equ 79
wave_flag         equ 80
cur_note          equ 81

bdata:            ds.w 1                    ;frequentie die uiteindelijk in PSG moet
                  ds.w 1                    ;globale (noot-) frequentie (waarom long? -upper word gaat naar PSG, lower word is achter de komma)
                  ds.w 1                    ;huidige frequentie zonder tremolo(bij TIE belangrijk)
                  ds.w 1                    ;stap van tie
                  ds.w 1                    ;offset in tremolo tabel
                  ds.w 1                    ;snelheid van tremolo
                  ds.w 1                    ;diepte van tremolo
                  ds.b 1                    ;volume dat uiteindelijk in PSG moet
                  ds.b 1                    ;globaal volume
                  ds.l 1                    ;pointer naar envelope tabel
                  ds.w 1                    ;offset in die tabel
                  ds.w 1                    ;offset einde attack
                  ds.w 1                    ;offset einde sustain
                  ds.w 1                    ;offset einde release
                  ds.l 1                    ;pointer naar pitch envelope tabel
                  ds.w 1                    ;offset in pitch envelope tabel
                  ds.w 1                    ;offset einde pitch attack
                  ds.w 1                    ;offset einde pitch sustain
                  ds.w 1                    ;offset einde pitch release
                  ds.b 1                    ;<>0 : pitch staat aan
                  even
                  ds.w 1                    ;frequentie ruis voor PSG
                  ds.b 1                    ;masker voor reg #7
                  ds.b 1                    ;type hardware envelope
                  ds.w 1                    ;frequentie hardware envelope
                  ds.w 1                    ;interval #1 in aantal noten
                  ds.w 1                    ;interval #2 in aantal noten
                  ds.w 1                    ;interval #1 in relatieve frequency
                  ds.w 1                    ;interval #2 in relatieve frequency
                  ds.b 1                    ;welke interval zijn we? (0=normaal, 1=interval #1, 2=interval #2)
                  ds.b 1
                  ds.b 1
                  even

                  ds.l 1
                  ds.l 1
                  ds.l 1
                  ds.l 1
                  ds.b 1
                  ds.b 1
                  ds.b 1
                  ds.b 1
                  ds.b 1
                  ds.b 1
                  even

v_s_s_len         equ *-bdata               ;lengte hele tabel om zo in 1 keer voice status structure voor channel C te definieren

cdata:            ds.b v_s_s_len            ;zelfde tabel als boven voor kanaal C
adata:            ds.b v_s_s_len            ;en nog een keer voor kanaal A

                  endpart
                  >PART 'params'

coords_ptr:       ds.l 1
text_length:      ds.l 1
text_offset:      ds.l 1
text_speed:       ds.l 1
speed_ptr:        ds.l 1
text_direction:   ds.w 1
sm_active:        ds.b 1
is_active:        ds.b 1
editorial_active: ds.b 1
info_active:      ds.b 1
                  even

search_list:      ds.l 15
text_adr:         ds.l 1

vbl_ctr:          ds.w 1
screen1:          ds.l 1
screen2:          ds.l 1

                  endpart
                  >PART 'palette'

zero_pal:         ds.w 16
current_pal:      ds.w 16
current_pal2:     ds.w 4
temp_palette:     ds.w 4
start_up_pal:     ds.w 16

fade_block:       ds.l 2

fade_ptr1:        ds.l 1                    ;offset 0  = source pal
                  ds.l 1                    ;offset 4  = dest pal
                  ds.l 1                    ;offset 8  = fading pal
                  ds.w 1                    ;offset 12 = fade gradient
                  ds.w 1                    ;offset 14 = fade cols

fade_ptr2:        ds.l 4

                  endpart
                  >PART 'keyboard'

current_key:      ds.b 1
mouse_buttons:    ds.b 1
rmouse_buttons:   ds.b 1
                  even
mouse_x:          ds.w 1
mouse_y:          ds.w 1
rmouse_x:         ds.w 1
rmouse_y:         ds.w 1

                  endpart
                  >PART 'mouse'

new_mouse:        ds.b 10*16*16

mouse_save_buffer1:ds.b 8*10+6
mouse_save_buffer2:ds.b 8*10+6

                  endpart
                  >PART 'x & y tables'
xconv_table:      ds.l 640
yconv_table:      ds.w 200
                  endpart
                  >PART 'font'
;font:             ds.b 256*8
                  endpart
                  >PART 'screens'

raw_screen1:      ds.b screen_size+256
raw_screen2:      ds.b screen_size+256

end_bss:
                  endpart

                  end
