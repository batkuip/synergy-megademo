
                PART 'Constants'
start_mainmenu:

system          EQU 1
screen_size     EQU 290*160
current_key     EQU $00000024
menu_info       EQU $00000210
menu_info2      EQU $00000214
max_mem         EQU $00000216
menu_size       EQU $0000021a
menu_saved      EQU $00000220

                PATH 'D:\MAINMENU.SSD\'

                IFEQ system
                OUTPUT 'C:\MAINMENU.SYN'
                DEFAULT 2
                ELSE
                OUTPUT 'C:\MAINMENU.PRG'
                DEFAULT 1
                ENDC

                ENDPART

base:           >PART
                IFNE system
                bsr.s   go_super
                move.l  #$00010000,menu_info.w
                move.w  #5,menu_info2.w
                move    #$2700,sr
                lea     stack,sp
                bsr.s   save_regs
                bsr     clear_regs
                bsr     flush_keyboard
                bsr     main
                bsr     clear_regs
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
                ELSE

                move.l  (sp),return_adr
                lea     stack,sp
                lea     stack2,a0
                move    a0,usp
                tst.b   menu_saved.w
                bne.s   no_clear
                bsr.s   clear_bss
no_clear:       bsr.s   flush_keyboard
                bsr     main
                move    #$2700,sr

                movea.l return_adr(pc),a0
                jmp     (a0)

return_adr:     DS.L 1
                ENDC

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
                ENDPART
                >PART 'raster space'
raster_space:   DS.B 2000
                ENDPART
                >PART 'raster defs'
rast_loc        EQU raster_space
                ENDPART

main:
                IFNE system
                bsr     check
                move.l  menu_info.w,cubeor
                move.w  menu_info2.w,cur_speed
                bsr     control_in
                bsr     init_all
                bsr     control_out
                bsr     init_mfp2
                ELSE
                move.l  menu_info.w,cubeor
                move.w  menu_info2.w,cur_speed
                tst.b   menu_saved.w
                beq.s   normal_menu
                bsr     init_all2
                bra.s   saved_menu
normal_menu:    bsr     control_in
                bsr     init_all
                bsr     control_out
                bsr     meg_menu
saved_menu:     bsr     init_mfp2
                ENDC

                bsr.s   slide_in
                bsr     init_first
                bsr     screen_switch
                move.l  #vbl_rout,$00000070.w
                bsr     flush_keyboard
main_loop:      bsr     do_texture
no_time:        cmpi.b  #57,current_key.w
                bne.s   main_loop

                st      fade_dir_flag
ww:             tst.w   color_ctr
                bne.s   ww

                bsr     slide_logo

                IFNE system
                bsr     check
                move    #$2700,sr
                bsr     exit_rasters
                bsr     exit_keychip
                ELSE
                move    #$2700,sr
                ENDC

                move.l  cubeor,d0
                and.w   #3,d0
                move.l  d0,menu_info.w
                move.w  cur_speed,menu_info2.w
                rts

slide_in:       >PART
                move.w  #70,d1
                bsr     set_logo
                move.l  screen1,d0
                move.l  screen2,screen1
                move.l  d0,screen2
                move.w  #69,d1
                bsr     set_logo
                move.l  screen1,d0
                move.l  screen2,screen1
                move.l  d0,screen2

                bsr     wvbl
                move.l  #second_vbl,$00000070.w
                move.l  screen2,d0
                lsr.w   #8,d0
                move.l  d0,$ffff8200.w

                move.w  #71,line_ctr
loopxx:         subq.w  #1,line_ctr
                move.w  line_ctr(pc),d0
                move.w  d0,d1
                subq.w  #2,d1
                bsr     logo
                cmpi.w  #2,line_ctr
                bne.s   loopxx

                bsr     fix_logo
fix_logo:       bsr     wvbl
                bsr.s   cls1
                moveq   #0,d1
                bsr     set_logo
                bsr     screen_switch
                rts

cls1:           movea.l screen1,a0
                moveq   #0,d1
                move.w  #screen_size/8-1,d0
cls2:           move.l  d1,(a0)+
                move.l  d1,(a0)+
                dbra    d0,cls2
                rts

                ENDPART
slide_logo:     >PART
                bsr     wvbl
                movea.l screen1,a0
                movea.l screen2,a1
                lea     69*160(a0),a0
                lea     69*160(a1),a1
                moveq   #0,d1
                move.w  #((290-69)*160)/8-1,d0
cls:            move.l  d1,(a0)+
                move.l  d1,(a0)+
                move.l  d1,(a1)+
                move.l  d1,(a1)+
                dbra    d0,cls

                move.l  #second_vbl,$00000070.w
                clr.w   line_ctr

                moveq   #0,d0
                moveq   #1,d1
                bsr.s   logo
                bsr     wvbl

loop:           move.w  line_ctr(pc),d0
                move.w  d0,d1
                addq.w  #2,d1
                bsr.s   logo
                bsr     fade_mus
                addq.w  #1,line_ctr
                cmpi.w  #67,line_ctr
                bne.s   loop

                move.w  line_ctr(pc),d0
                addq.w  #2,d0
                move.w  #40,d1
                bsr.s   logo

                move.l  #third_vbl,$00000070.w
                bsr     wvbl

real_exit:      rts

fade_mus:       movem.l d0-a6,-(sp)
                subq.w  #1,mus_delay
                bpl.s   mus_ok
                move.w  #5,mus_delay
                subq.w  #1,mus_volume
                bmi.s   mus_ok
                move.w  mus_volume,d0
                jsr     replayer+12
mus_ok:         movem.l (sp)+,d0-a6
                rts

mus_delay:      DC.W 0
mus_volume:     DC.W 15

logo:           bsr     wvbl
                bsr.s   clr_logo
                bsr     set_logo
                bsr     screen_switch
                rts

clr_logo:       move.l  d1,-(sp)
                lsl.w   #5,d0
                move.w  d0,d1
                add.w   d1,d1
                add.w   d1,d1
                add.w   d1,d0
                movea.l screen1,a0
                lea     0(a0,d0.w),a0
                movem.l clear(pc),d0-d7/a1-a6

.offset         SET 0
                REPT 69
                movem.l d0-d7/a1-a6,.offset(a0)
                movem.l d0-d7/a1-a6,.offset+14*4(a0)
                movem.l d0-d7/a1-a4,.offset+14*4*2(a0)
.offset         SET .offset+160
                ENDR
                move.l  (sp)+,d1
                rts

set_logo:       lsl.w   #5,d1
                move.w  d1,d0
                add.w   d0,d0
                add.w   d0,d0
                add.w   d0,d1
                movea.l screen1,a0
                lea     0(a0,d1.w),a0
                lea     synergy,a1

.offset         SET 0
                REPT 69
                movem.l (a1)+,d0-d7/a2-a6
                movem.l d0-d7/a2-a6,.offset(a0)
                movem.l (a1)+,d0-d7/a2-a6
                movem.l d0-d7/a2-a6,.offset+13*4(a0)
                movem.l (a1)+,d0-d7/a2-a6
                movem.l d0-d7/a2-a6,.offset+13*4*2(a0)
                move.l  (a1)+,.offset+13*4*3(a0)
.offset         SET .offset+160
                ENDR
                rts

line_ctr:       DS.W 1
clear:          DS.L 14

                ENDPART

control_in:     >PART
                move.l  $ffff8200.w,d0
                lsl.w   #8,d0
                and.l   #$00ffff00,d0
                move.l  d0,control_screen

                lea     control_data,a0
                lea     synpal_fades,a1
                moveq   #16,d7
                bsr     precalc_fades

                moveq   #0,d0
                bsr.s   control_fader
                bsr     install_hbl
                bsr     control_wvbl

                movea.l control_screen(pc),a0
                lea     123*160(a0),a0
                lea     control_data+32,a1
                move.w  #13*160/8-1,d0
control_l1:     move.l  (a1)+,(a0)+
                move.l  (a1)+,(a0)+
                dbra    d0,control_l1

                moveq   #1,d0
control_l2:     bsr     control_wvbl
                bsr.s   control_fader
                addq.w  #1,d0
                cmp.w   #16,d0
                bne.s   control_l2
                rts
                ENDPART
control_out:    >PART

                moveq   #15,d0
control_l3:     bsr     control_wvbl
                bsr.s   control_fader
                subq.w  #1,d0
                cmp.w   #-1,d0
                bne.s   control_l3
                bsr     control_wvbl

                movea.l control_screen(pc),a0
                lea     123*160(a0),a0
                move.w  #13*160/8-1,d0
                moveq   #0,d1
control_l4:     move.l  d1,(a0)+
                move.l  d1,(a0)+
                dbra    d0,control_l4

                bsr.s   remove_hbl
                bsr     control_wvbl
                rts
                ENDPART
control_routs:  >PART

control_fader:  move.l  d0,-(sp)
                lea     synpal_fades,a0
                lsl.w   #5,d0
                lea     0(a0,d0.w),a0
                movem.l (a0)+,d0-d7
                movem.l d0-d7,control_pal
                move.l  (sp)+,d0
                rts


install_hbl:    move.l  #control_vbl,$00000070.w
                bset    #0,$fffffa07.w
                bset    #0,$fffffa13.w
                rts

remove_hbl:     move.l  #third_vbl,$00000070.w
                bclr    #0,$fffffa07.w
                bclr    #0,$fffffa13.w
                rts

control_vbl:    clr.b   $fffffa1b.w
                move.b  #120,$fffffa21.w
                move.b  #8,$fffffa1b.w
                move.l  #control_hbl,$00000120.w
                movem.l d0-d7,-(sp)
                movem.l synergy_pal,d0-d7
                movem.l d0-d7,$ffff8240.w
                movem.l (sp)+,d0-d7
                addq.w  #1,vbl_flag
                rte

control_hbl:    movem.l d0-d7,-(sp)
                movem.l control_pal(pc),d0-d7
                movem.l d0-d7,$ffff8240.w
                movem.l (sp)+,d0-d7
                clr.b   $fffffa1b.w
                rte

control_wvbl:   move.w  vbl_flag(pc),d7
control_wwvbl:  cmp.w   vbl_flag(pc),d7
                beq.s   control_wwvbl
                rts

control_screen: DS.L 1
control_pal:    DS.W 16
                ENDPART

check:          >PART
                IFNE system

                lea     $00278000,a0
                moveq   #0,d0
                move.w  #(32000/8)-1,d1
ch2:            move.l  d0,(a0)+
                move.l  d0,(a0)+
                dbra    d1,ch2

                lea     synergy,a0
                lea     $00278000+40*160,a1
                move.w  #(69*160/8)-1,d0
ch:             move.l  (a0)+,(a1)+
                move.l  (a0)+,(a1)+
                dbra    d0,ch

                stop    #$2300
                move.l  #$00270080,$ffff8200.w
                clr.b   $ffff8260.w
                stop    #$2300
                movem.l synergy_pal,d0-d7
                movem.l d0-d7,$ffff8240.w

                rts

dummy_rte:      rte
                ENDC
                ENDPART

meg_menu:       >PART
                IFEQ system
                cmpi.l  #$00200000,max_mem.w
                blt.s   no_meg_menu
                st      menu_saved.w
                lea     start_mainmenu(pc),a0
                lea     $00100000,a1
                move.l  #(end_mainmenu-start_mainmenu+8)/8,d0
                move.l  d0,menu_size.w
copy_m1:        move.l  (a0)+,(a1)+
                move.l  (a0)+,(a1)+
                subq.l  #1,d0
                bne.s   copy_m1
no_meg_menu:    rts
                ELSE
                rts
                ENDC
                ENDPART

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Init routines

init_all:       >PART
                bsr     init_screens
                bsr     init_rasters
                bsr     init_fader
                lea     song,a0
                jsr     replayer
                bsr     init_shadow
                bsr     init_texture
                bsr     pre_bits
                bsr     init_screens2
                bsr     init_keychip
                rts

                IFEQ system
init_all2:      jsr     replayer+8
                bsr     init_keychip
                rts
                ENDC

                ENDPART
init_first:     >PART 'init first pic'
                lea     letab,a2
                lea     x_scr_p,a0
                lea     cubeor,a1
                move.w  (a1)+,d1
                move.w  (a1)+,d2
                neg.w   d2
                and.w   #3,d2
                lea     conv_pal_t,a3
                add.w   d1,d1
                adda.w  d1,a3
                move.w  (a3),d1
                move.w  d1,d3
                lsl.w   #5,d3
                move.w  6(a2,d3.w),d3
                add.w   d3,d3
                add.w   d3,d3
                lea     pals,a2
                adda.w  d3,a2
                move.l  a2,cube_pal_ptr
                move.l  a2,cube_pal_ptr2
                lsl.w   #4,d1
                add.w   d2,d2
                add.w   d2,d2
                add.w   d1,d2
                movem.l 0(a0,d2.w),a0
                move.w  #0,d0
                bsr     text_x
                bsr     draw_xshadow
                rts
                ENDPART

init_screens:   >PART
                move.l  #raw_screen+255,d0
                move.l  #raw_screen2+255,d1
                clr.b   d0
                clr.b   d1
                move.l  d0,screen1
                move.l  d1,screen2
                move.l  d0,qscreen1
                addi.l  #screen_add,qscreen1
                rts
                ENDPART
init_screens2:  >PART
                movea.l screen1,a0
                movea.l screen2,a1
                lea     69*160(a0),a0
                lea     69*160(a1),a1
                lea     synergy,a2
                move.w  #69*160/4-1,d0
copy_back:      move.l  (a2)+,(a0)
                move.l  (a0)+,(a1)+
                dbra    d0,copy_back

                rts
                ENDPART
init_mfp:       >PART
                move    #$2700,sr
                ori.b   #%00000001,$fffffa07.w
                ori.b   #%00100001,$fffffa13.w
                move.l  #vbl_rout,$00000070.w
                move.l  #trap0_rout,$00000080.w
                move.l  #timera_rout,$00000134.w
                move    #$2300,sr
                rts
                ENDPART
init_mfp2:      >PART
                stop    #$2300
                move    #$2700,sr
                ori.b   #%00000001,$fffffa07.w
                ori.b   #%00100001,$fffffa13.w
                ori.b   #%01000000,$fffffa09.w
                ori.b   #%01000000,$fffffa15.w
                move.l  #third_vbl,$00000070.w
                move.l  #trap0_rout,$00000080.w
                move.l  #keyboard_rout,$00000118.w
                move.l  #rtee,$00000120.w
                move.l  #timera_rout,$00000134.w
                move    #$2300,sr
                rts
rtee:           rte
                ENDPART

init_keychip:   >PART
                move.b  #3,$fffffc00.w
                move.b  #$96,$fffffc00.w
                move.b  #3,$fffffc04.w
                move.b  #$95,$fffffc04.w

                lea     initkey_tab(pc),a0
                moveq   #einitkey_tab-initkey_tab-1,d0
wait_send:      btst    #1,$fffffc00.w
                beq.s   wait_send
                move.w  #$0950,d7
wk2:            bsr.s   wk
                dbra    d7,wk2
                move.b  (a0)+,$fffffc02.w
                dbra    d0,wait_send
wk:             rts

initkey_tab:    DC.B $12
einitkey_tab:
exitkey_tab:    DC.B 8
eexitkey_tab:

                ENDPART
exit_keychip:   >PART
                lea     exitkey_tab(pc),a0
                moveq   #eexitkey_tab-exitkey_tab-1,d0
                bra.s   wait_send
                ENDPART

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Interrupts

vbl_rout:       >PART
                clr.b   $fffffa19.w
                move.b  #$0065-2,$fffffa1f.w
                move.b  #4,$fffffa19.w
                bset    #5,$fffffa07.w

                clr.b   $ffff8260.w

                clr.b   $fffffa1b.w
                move.b  #60,$fffffa21.w
                move.b  #8,$fffffa1b.w
                move.l  #rast_loc,$00000120.w

                movem.l d0-a6,-(sp)

                bsr     do_fader
                jsr     replayer+4

                addq.w  #1,vbl_flag

                movem.l (sp)+,d0-a6
                rte

second_vbl:     clr.b   $fffffa19.w
                move.b  #$0065-2,$fffffa1f.w
                move.b  #4,$fffffa19.w
                bset    #5,$fffffa07.w
                clr.b   $ffff8260.w
third_vbl:      movem.l d0-a6,-(sp)
                movem.l synergy_pal,d0-d7
                movem.l d0-d7,$ffff8240.w
                jsr     replayer+4
                addq.w  #1,vbl_flag
                movem.l (sp)+,d0-a6
                rte

vbl_flag:       DS.W 1
                ENDPART
trap0_rout:     >PART
                rtr
                ENDPART
timera_rout:    >PART
                andi.b  #%11011111,$fffffa07.w
                andi.b  #%10001111,$fffffa15.w
                move    #$2100,sr
                stop    #$2100
                move    #$2700,sr
                DS.W 81,$00004e71
                movem.l d0/a0,-(sp)
                lea     $ffff820a.w,a0
                moveq   #0,d0
                move.b  #0,(a0)
                DS.W 15,$00004e71
                move.b  #2,(a0)
                movem.l (sp)+,d0/a0
                ori.b   #%01110000,$fffffa15.w
                rte
                ENDPART
keyboard_rout:  >PART

                move.b  $fffffc02.w,current_key.w
                rte

                ENDPART

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Rasters

init_rasters:   >PART
                IFNE system
                bsr.s   save_rasters
                ENDC
                bsr.s   code_rasters
                rts
                ENDPART
exit_rasters:   >PART
                IFNE system
                bsr.s   rest_rasters
                rts
                ENDC
                ENDPART

save_rasters:   >PART
                IFNE system
                lea     rast_loc,a0
                lea     save_space,a1
rest_it:        move.w  #2000/4-1,d0
save_loop:      move.l  (a0)+,(a1)+
                dbra    d0,save_loop
                rts
                ENDC
                ENDPART
rest_rasters:   >PART
                IFNE system
                lea     save_space,a0
                lea     rast_loc,a1
                bra.s   rest_it
                ENDC
                ENDPART
code_rasters:   >PART

; rout0: col + delay
; rout1: col
; rout2: pal switch + delay
; rout3: pal switch
; rout4: border kill + delay
; rout5: border kill
; rout6: col + end

                lea     rast_table,a0
                lea     rast_loc(pc),a1
                lea     rast_table,a2
rast_loop:      move.w  (a0)+,d0
                move.w  rast_jmp(pc,d0.w),d0
                jmp     rast_jmp(pc,d0.w)

                BASE DC.W,rast_jmp
rast_jmp:       DC.W rast_code0 ;       col + 2xfa21 + next
                DC.W rast_code1 ;       col + next
                DC.W rast_code2 ;       pal + 2xfa21 + next
                DC.W rast_code3 ;       pal + next
                DC.W rast_code4 ;       kil + 2xfa21 + next
                DC.W rast_code5 ;       kil + next
                DC.W rast_code6 ;       col + fin

                DC.W rast_code7 ;       col + shade + 2xfa21 + next
                DC.W rast_code8 ;       col + shade + next
                DC.W rast_code9 ;       ill
                DC.W rast_code9 ;       ill
                DC.W rast_code10 ;      ill
                DC.W rast_code11 ;      ill
                DC.W rast_code9 ;       ill

                BASE DC.W,OFF

rast_code0:     movem.w (a0)+,d0-d2
                bsr     set_color
rast_code0_1:   move.l  #$4238fa1b,(a1)+ ;     clr.b   $fffffa1b.w
                move.w  #$11fc,(a1)+    ;      move.b  #imm,$fffffa21.w
                move.w  d1,(a1)+
                move.w  #$fa21,(a1)+
                move.l  #$11fc0008,(a1)+ ;     move.b  #8,$fffffa1b.w
                move.w  #$fa1b,(a1)+
                move.w  #$11fc,(a1)+    ;      move.b  #imm,$fffffa21.w
                move.w  d2,(a1)+
                move.w  #$fa21,(a1)+
                bsr     set_hbl
                bra.s   rast_loop

rast_code1:     move.w  (a0)+,d0
                bsr     set_color
                bsr     set_hbl
                bra.s   rast_loop

rast_code2:     movem.w (a0)+,d0-d2
                bsr     rast_palswitch
                bra.s   rast_code0_1

rast_code3:     move.w  (a0)+,d0
                bsr     rast_palswitch
                bsr     set_hbl
                bra.s   rast_loop

rast_code4:     movem.w (a0)+,d0-d4
                bsr     rast_killer
                bra.s   rast_code0_1

rast_code5:     movem.w (a0)+,d0/d3-d4
                bsr     rast_killer
                bsr.s   set_hbl
                bra     rast_loop

rast_code6:     move.w  (a0)+,d0
                bsr.s   set_color
                move.l  #-1,(a2)+
                move.l  #$4238fa1b,(a1)+
                move.w  #$4e73,(a1)+
                rts

rast_code7:     movem.w (a0)+,d0-d2
                bsr.s   set_color
                sub.w   #$0111,d0
                bsr.s   set_color2
                bra     rast_code0_1

rast_code8:     move.w  (a0)+,d0
                bsr.s   set_color
                sub.w   #$0111,d0
                bsr.s   set_color2
                bsr.s   set_hbl
                bra     rast_loop

rast_code9:     illegal

rast_code10:    movem.w (a0)+,d0-d4
                bsr     rast_killer2
                bra     rast_code0_1

rast_code11:    movem.w (a0)+,d0/d3-d4
                bsr     rast_killer2
                bsr.s   set_hbl
                bra     rast_loop

set_color:      move.w  #$31fc,(a1)+
                move.l  a1,(a2)+
                move.w  d0,(a1)+
                move.w  #$8240,(a1)+
                rts

set_color2:     move.w  #$31fc,(a1)+
                move.l  a1,(a2)+
                move.w  d0,(a1)+
                move.w  #$8240+22,(a1)+
                rts

set_hbl:        move.l  a1,d0
                addq.l  #8,d0
                move.w  #$31fc,(a1)+
                move.w  d0,(a1)+
                move.w  #$0122,(a1)+
                move.w  #$4e73,(a1)+
                rts

rast_palswitch: lea     cube_pal+2,a3
                move.w  #$8240,d3
                move.w  #$21fc,(a1)+
                move.l  a1,palswitch_ptr
                move.w  d0,(a1)+
                move.w  (a3)+,(a1)+
                move.w  d3,(a1)+
                moveq   #7-1,d4
rast_pal1:      addq.w  #4,d3
                move.w  #$21fc,(a1)+
                move.l  (a3)+,(a1)+
                move.w  d3,(a1)+
                dbra    d4,rast_pal1
                rts

rast_killer:    bsr.s   set_color
                move.w  d4,kill_offset+2
                lea     kill_code1(pc),a3
                move.w  #(kill_code2-kill_code1)/2-1,d0
rk_loop1:       move.w  (a3)+,(a1)+
                dbra    d0,rk_loop1
                move.w  d3,d0
                bsr.s   set_color
                move.w  #(kill_code4-kill_code2)/2-1,d0
rk_loop2:       move.w  (a3)+,(a1)+
                dbra    d0,rk_loop2
                rts

rast_killer2:   bsr     set_color
                sub.w   #$0111,d0
                bsr.s   set_color2
                move.w  d4,kill_offset+2
                lea     kill_code1(pc),a3
                move.w  #(kill_code2-kill_code1)/2-1,d0
rk2_loop1:      move.w  (a3)+,(a1)+
                dbra    d0,rk2_loop1
                move.w  d3,d0
                bsr     set_color
                move.w  #(kill_code3-kill_code2)/2-1,d6
rk2_loop2:      move.w  (a3)+,(a1)+
                dbra    d6,rk2_loop2
                sub.w   #$0111,d0
                bsr     set_color2
                move.w  #(kill_code4-kill_code3)/2-1,d0
rk2_loop3:      move.w  (a3)+,(a1)+
                dbra    d0,rk2_loop3
                rts

kill_code1:     move    #$2700,sr
                bclr    #4,$fffffa15.w  ; disable timer D
                clr.b   $fffffa1b.w
kill_offset:    move.b  #3,$fffffa21.w
                move.b  #8,$fffffa1b.w
                move.l  d0,-(sp)
                move.b  $fffffa21.w,d0
wl2:            cmp.b   $fffffa21.w,d0
                beq.s   wl2

kill_code2:     DS.W 3,$00004e71
                clr.b   $ffff820a.w
                DS.W 10,$00004e71
                move.b  #2,$ffff820a.w

kill_code3:     move.l  (sp)+,d0
                bset    #4,$fffffa15.w
kill_code4:
                ENDPART

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Faders

init_fader:     >PART
                lea     rast_table,a0
                lea     rast_fades,a1
                moveq   #0,d0
fade_rast1:     tst.l   (a0)
                bmi.s   fade_rast2
                movea.l (a0)+,a2
                move.w  (a2),(a1)+
                addq.w  #1,d0
                bra.s   fade_rast1

fade_rast2:     move.w  d0,numb_rasters

                lea     rast_fades,a0
                lea     rast_fades2,a1
                move.w  numb_rasters,d7
                bsr     precalc_fades

                lea     pals,a5
                lea     pal_fades,a6
                moveq   #12-1,d6
pal_fades_loop: movea.l (a5)+,a0
                movea.l (a6)+,a1
                movea.l palswitch_ptr,a2
                move.w  (a2),(a0)
                moveq   #16,d7
                bsr     precalc_fades
                dbra    d6,pal_fades_loop
                rts
                ENDPART
do_fader:       >PART
;                tst.b   fade_dir_flag
;                bne.s   no_fade_synergy
;                move.w  color_ctr(pc),d0
;                bsr     fade_synergy
no_fade_synergy:movem.l synergy_pal,d0-d7
                movem.l d0-d7,$ffff8240.w

                move.w  color_ctr(pc),d0
                bsr.s   fade_rasters

                movea.l cube_pal_ptr2,a0
                adda.l  #-pals+pal_fades,a0
                movea.l (a0),a0
                move.w  color_ctr(pc),d0
                bsr.s   fade_cube

                tst.b   fade_dir_flag
                bne.s   do_color_down

                cmpi.w  #15,color_ctr
                beq.s   no_do_pal
                addq.w  #1,color_ctr
no_do_pal:      rts

do_color_down:  tst.w   color_ctr
                beq.s   no_do_pal
                subq.w  #1,color_ctr
                rts

color_ctr:      DS.W 1
fade_dir_flag:  DS.W 1
                ENDPART

fade_synergy:   >PART
;;in: d0=fade gradient
;
;                lea     synpal_fades,a0
;                lsl.w   #5,d0
;                lea     0(a0,d0.w),a0
;                movem.l (a0)+,d0-d7
;                movem.l d0-d7,synergy_pal
;                rts
                ENDPART
fade_rasters:   >PART
;in: d0=fade gradient

                lea     rast_fades2,a0
                lea     rast_table,a1
                mulu    numb_rasters,d0
                add.w   d0,d0
                lea     0(a0,d0.w),a0
                move.w  numb_rasters,d0
                subq.w  #1,d0
xx:             movea.l (a1)+,a2
                move.w  (a0)+,(a2)
                dbra    d0,xx
                rts
                ENDPART
fade_cube:      >PART
;in: d0=fade gradient
;    a0=pal ptr

                movea.l palswitch_ptr,a1
                lsl.w   #5,d0
                lea     0(a0,d0.w),a0
                move.l  (a0)+,(a1)
                move.l  (a0)+,8(a1)
                move.l  (a0)+,16(a1)
                move.l  (a0)+,24(a1)
                move.l  (a0)+,32(a1)
                move.l  (a0)+,40(a1)
                move.l  (a0)+,48(a1)
                move.l  (a0)+,56(a1)
                rts
                ENDPART

precalc_fades:  >PART
;in:
;   a0=new palette ptr
;   a1=destination grades
;   d7=numb of colors

                movem.l d6/a5-a6,-(sp)
                lea     rgb_tables(pc),a2
                move.w  d7,d6
                add.w   d6,d6
                subq.w  #1,d7

precalc_rast_2: move.w  (a0)+,d0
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
                suba.l  a5,a5
                lea     2(a1),a6
                moveq   #16-1,d5
precalc_rast_1: lea     0(a3,d0.l),a3
                lea     0(a4,d1.l),a4
                lea     0(a5,d2.l),a5
                move.l  a3,d3
                swap    d3
                add.w   d3,d3
                move.w  0(a2,d3.w),d4
                move.l  a4,d3
                swap    d3
                add.w   d3,d3
                or.w    32(a2,d3.w),d4
                move.l  a5,d3
                swap    d3
                add.w   d3,d3
                or.w    64(a2,d3.w),d4
                move.w  d4,(a1)
                adda.w  d6,a1
                dbra    d5,precalc_rast_1
                movea.l a6,a1
                dbra    d7,precalc_rast_2
                movem.l (sp)+,d6/a5-a6
                rts

rgb_tables:     DC.W 0*256,8*256,1*256,9*256,2*256,10*256,3*256,11*256,4*256,12*256,5*256,13*256,6*256,14*256,7*256,15*256
                DC.W 0*16,8*16,1*16,9*16,2*16,10*16,3*16,11*16,4*16,12*16,5*16,13*16,6*16,14*16,7*16,15*16
                DC.W 0,8,1,9,2,10,3,11,4,12,5,13,6,14,7,15

                ENDPART

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Texture mapping

screen_add      EQU 50*160

                >PART 'scaler constants'

r_step          EQU 5
no_frames       EQU 90          ;-> Degrees
max_x_sc        EQU 144
min_x_sc        EQU 70
nor_x_sc        EQU 120
max_y_sc        EQU max_x_sc
min_y_sc        EQU min_x_sc
nor_y_sc        EQU nor_x_sc
max_x_sc_a      EQU (max_x_sc/8)*4
nor_x_sc_a      EQU (nor_x_sc/8)*4

                ENDPART

init_texture:   >PART
                bsr     init_scale
                bsr     init_cube
                rts
                ENDPART
do_texture:     >PART
                bsr     read_keyboard
                bsr.s   check_speed
                bsr.s   rotate
                rts
                ENDPART
check_speed:    >PART

                move.w  d0,d1
                sub.w   #59,d1
                bmi.s   check_speed_1
                cmp.w   #9,d1
                ble.s   check_speed_2
check_speed_1:  rts
check_speed_2:  add.w   d1,d1
                lea     speed_tab,a1
                move.w  0(a1,d1.w),cur_speed
                rts
                ENDPART
rotate:         >PART 'rotate animation'

                cmp.w   #72,d0          ;down
                beq     down
                cmp.w   #80,d0          ;up
                beq.s   up
                cmp.w   #75,d0          ;left
                beq     left
                cmp.w   #77,d0          ;right
                beq     right
                rts

                ENDPART

up:             >PART 'animate up'

                bsr     up_cube
                lea     x_scr_p,a1
                neg.w   d5
                and.w   #3,d5
                neg.w   d7
                and.w   #3,d7

                add.w   d5,d5
                add.w   d5,d5
                lsl.w   #4,d4
                add.w   d5,d4
                add.w   d7,d7
                add.w   d7,d7
                lsl.w   #4,d6
                add.w   d7,d6
                movea.l 0(a1,d4.w),a2
                movea.l 0(a1,d6.w),a3
                move.w  cur_speed,d0
                moveq   #0,d6
                move.w  #90,d6
                divu    d0,d6
                subq.w  #1,d6
up_l:           bsr     clear_scr1
                movea.l a2,a0
                bsr     text_x
                bsr     draw_xshadow
                add.w   #-90,d0
                movea.l a3,a0
                bsr     text_x
                bsr     screen_switch
                bsr     wvbl
                add.w   cur_speed,d0
                add.w   #90,d0
                dbra    d6,up_l
                rts
                ENDPART
down:           >PART 'animate down'
                bsr     down_cube
                neg.w   d5
                and.w   #3,d5
                neg.w   d7
                and.w   #3,d7
                lea     x_scr_p,a1
                add.w   d5,d5
                add.w   d5,d5
                lsl.w   #4,d4
                add.w   d5,d4
                add.w   d7,d7
                add.w   d7,d7
                lsl.w   #4,d6
                add.w   d7,d6
                movea.l 0(a1,d4.w),a2
                movea.l 0(a1,d6.w),a3

                move.w  cur_speed,d0
                moveq   #0,d6
                move.w  #90,d6
                divu    d0,d6
                neg.w   d0
                subq.w  #1,d6
down_l:         bsr     clear_scr1
                movea.l a2,a0
                bsr     text_x
                add.w   #90,d0
                bsr     draw_xshadow
                movea.l a3,a0
                bsr     text_x
                bsr     screen_switch
                bsr     wvbl
                sub.w   cur_speed,d0
                sub.w   #90,d0
                dbra    d6,down_l
                rts
                ENDPART
right:          >PART 'animate right'
                bsr     right_cube
                neg.w   d5
                and.w   #3,d5
                neg.w   d7
                and.w   #3,d7
                add.w   d4,d4
                add.w   d4,d4
                add.w   d6,d6
                add.w   d6,d6
                lea     y_scr_p,a1
                movea.l 0(a1,d4.w),a2
                movea.l 0(a1,d6.w),a3
                move.w  cur_speed,d0
                moveq   #0,d6
                move.w  #90,d6
                divu    d0,d6
                subq.w  #1,d6
right_l:        bsr     clear_scr1
                move.w  d5,d1
                movea.l a2,a0
                bsr     text_y
                bsr     draw_yshadow
                move.w  d7,d1
                add.w   #-90,d0
                movea.l a3,a0
                bsr     text_y
                bsr     screen_switch
                bsr     wvbl
                add.w   cur_speed,d0
                add.w   #90,d0
                dbra    d6,right_l

                rts
                ENDPART
left:           >PART 'animate left'
                bsr     left_cube
                neg.w   d5
                and.w   #3,d5
                neg.w   d7
                and.w   #3,d7
                add.w   d4,d4
                add.w   d4,d4
                add.w   d6,d6
                add.w   d6,d6
                moveq   #0,d1
                lea     y_scr_p,a1
                movea.l 0(a1,d4.w),a2
                movea.l 0(a1,d6.w),a3
                move.w  cur_speed,d0
                moveq   #0,d6
                move.w  #90,d6
                divu    d0,d6
                neg.w   d0
                subq.w  #1,d6
left_l:         bsr     clear_scr1
                move.w  d5,d1
                movea.l a2,a0
                bsr     text_y
                add.w   #90,d0
                bsr     draw_yshadow
                move.w  d7,d1
                movea.l a3,a0
                bsr     text_y
                bsr     screen_switch
                bsr     wvbl
                sub.w   cur_speed,d0
                sub.w   #90,d0
                dbra    d6,left_l
                rts
                ENDPART

up_cube:        >PART 'cube up'
                lea     letab,a0
                lea     cubeor,a1
                move.w  (a1),d4
                move.w  2(a1),d5
                move.w  d4,d0
                lsl.w   #5,d0
                move.w  d5,d1
                addq.w  #2,d1
                and.w   #3,d1
                move.w  d1,d2
                lsl.w   #3,d1
                add.w   d1,d0
                adda.w  d0,a0
                move.l  (a0)+,d6
                move.w  (a0)+,d4
                move.w  (a0)+,d7
                add.w   d7,d7
                add.w   d7,d7
                lea     pals,a0
                adda.w  d7,a0
                move.l  a0,cube_pal_ptr
                addq.w  #2,d2
                add.w   d2,d6
                and.w   #3,d6
                move.l  d6,(a1)
                move.w  d6,d7
                swap    d6
                rts

                ENDPART
down_cube:      >PART 'cube down'
                lea     letab,a0
                lea     cubeor,a1
                move.w  0(a1),d4
                move.w  2(a1),d5
                move.w  d4,d0
                lsl.w   #5,d0
                move.w  d5,d1
                and.w   #3,d1
                move.w  d1,d2
                lsl.w   #3,d1
                add.w   d1,d0
                adda.w  d0,a0
                move.l  (a0)+,d6
                move.w  (a0)+,d4
                move.w  (a0)+,d7
                add.w   d7,d7
                add.w   d7,d7
                lea     pals,a0
                adda.w  d7,a0
                move.l  a0,cube_pal_ptr
                add.w   d2,d6
                and.w   #3,d6
                move.l  d6,(a1)
                move.w  d6,d7
                swap    d6
                rts

                ENDPART
right_cube:     >PART 'cube right'
                lea     letab,a0
                lea     cubeor,a1
                move.w  (a1),d4
                move.w  2(a1),d5
                move.w  d4,d0
                lsl.w   #5,d0
                move.w  d5,d1
                addq.w  #1,d1
                and.w   #3,d1
                move.w  d1,d2
                lsl.w   #3,d1
                add.w   d1,d0
                adda.w  d0,a0
                move.l  (a0)+,d6
                move.w  (a0)+,d4
                move.w  (a0)+,d7
                add.w   d7,d7
                add.w   d7,d7
                lea     pals,a0
                adda.w  d7,a0
                move.l  a0,cube_pal_ptr
                addq.w  #3,d2
                add.w   d2,d6
                and.w   #3,d6
                move.l  d6,(a1)
                move.w  d6,d7
                swap    d6
                rts
                ENDPART
left_cube:      >PART 'cube left'
                lea     letab,a0
                lea     cubeor,a1
                move.w  (a1),d4
                move.w  2(a1),d5
                move.w  d4,d0
                lsl.w   #5,d0
                move.w  d5,d1
                addq.w  #3,d1
                and.w   #3,d1
                move.w  d1,d2
                lsl.w   #3,d1
                add.w   d1,d0
                adda.w  d0,a0
                move.l  (a0)+,d6
                move.w  (a0)+,d4
                move.w  (a0)+,d7
                add.w   d7,d7
                add.w   d7,d7
                lea     pals,a0
                adda.w  d7,a0
                move.l  a0,cube_pal_ptr
                addq.w  #1,d2
                add.w   d2,d6
                and.w   #3,d6
                move.l  d6,(a1)
                move.w  d6,d7
                swap    d6
                rts
                ENDPART

init_cube:      >PART 'init cube parameters'
                lea     cube_dat,a0
                moveq   #6-1,d0
                moveq   #0,d1
                moveq   #0,d2
init_cube_l:    move.w  d1,(a0)+
                move.w  d2,(a0)+
                addq.w  #4,d1
                dbra    d0,init_cube_l
                rts
                ENDPART
copy_c_buf:     >PART 'copy cube buffer'
                lea     cube_dat,a0
                lea     cube_dat_buf,a1
                move.l  (a1)+,(a0)+
                move.l  (a1)+,(a0)+
                move.l  (a1)+,(a0)+
                move.l  (a1)+,(a0)+
                move.l  (a1)+,(a0)+
                move.l  (a1)+,(a0)+
                rts
                ENDPART
read_keyboard:  >PART 'read keyboard'

                move.b  current_key.w,d0
                ext.w   d0
                rts

                ENDPART
init_scale:     >PART 'init scale routines'
                bsr     create_f_tab
                bsr     init_y_scale
                bsr     init_x_scale
                bsr.s   init_pics
                rts
                ENDPART
init_pics:      >PART 'init pictures'
                lea     x_scr_p,a2

                lea     pic12+34,a0
                lea     pic1_y,a1
                move.w  #nor_x_sc,d0
                move.w  d0,d1
                bsr     convert_byte
                bsr     convert_pic_x

                lea     pic12+34+80,a0
                lea     pic2_y,a1
                move.w  #nor_x_sc,d0
                move.w  d0,d1
                bsr     convert_byte
                bsr     convert_pic_x

                lea     pic34+34,a0
                lea     pic3_y,a1
                move.w  #nor_x_sc,d0
                move.w  d0,d1
                bsr     convert_byte
                bsr.s   convert_pic_x

                lea     pic34+34+80,a0
                lea     pic4_y,a1
                move.w  #nor_x_sc,d0
                move.w  d0,d1
                bsr     convert_byte
                bsr.s   convert_pic_x

                lea     pic56+34,a0
                lea     pic5_y,a1
                move.w  #nor_x_sc,d0
                move.w  d0,d1
                bsr     convert_byte
                bsr.s   convert_pic_x

                lea     pic78+34,a0
                lea     pic7_y,a1
                move.w  #nor_x_sc,d0
                move.w  d0,d1
                bsr     convert_byte
                bsr.s   convert_pic_x

                lea     pic56+34+80,a0
                lea     pic6_y,a1
                move.w  #nor_x_sc,d0
                move.w  d0,d1
                bsr     convert_byte
                bsr.s   convert_pic_x

                lea     pic78+34+80,a0
                lea     pic8_y,a1
                move.w  #nor_x_sc,d0
                move.w  d0,d1
                bsr     convert_byte
                bsr.s   convert_pic_x

                rts
                ENDPART
convert_pic_x:  >PART 'convert all x degrees pic'

                move.w  #max_x_sc,d2
                movea.l a1,a0
                lea     x_buf1,a1
                moveq   #4-1,d7
c_pic_x_l:      move.w  d7,-(sp)
                lea     x_buf2,a3
                bsr.s   scale_byte
                movea.l (a2)+,a4
                bsr     byte_pix
                bsr     rot_byte
                exg     a0,a1
                move.w  (sp)+,d7
                dbra    d7,c_pic_x_l
                bsr     rot_byte
                movea.l a0,a1
                bsr     convert_y_pic
                rts
                ENDPART

scale_byte:     >PART 'scale x byte'

*a0 source
*a3 dest

                movem.l d0-d2/a0-a3,-(sp)

                subq.w  #1,d1
;                subq.w  #1,d2
;                move.w  d2,d3

x_s_y_l:        lea     xsc,a2
;                move.w  d3,d2
x_s_x_l:        REPT max_x_sc
                move.w  (a2)+,d0
                move.b  0(a0,d0.w),(a3)+
;                dbra    d2,x_s_x_l
                ENDR
                adda.w  #nor_x_sc_a*2,a0
                dbra    d1,x_s_y_l
                movem.l (sp)+,d0-d2/a0-a3
                rts
                ENDPART
byte_pix:       >PART 'byte to picure'

*a3 source byte format
*a4 destination pixel format

                movem.l d0-d2/a0-a3,-(sp)
                lsr.w   #3,d2
                subq.w  #1,d2
                subq.w  #1,d1

byte_pix_y_l:   move.w  d2,d3
                lea     (a4),a5

byte_pix_x_l:
                REPT 8
                move.b  (a3)+,d0        ;8
                lsl.b   #4,d0           ;14
                add.b   d0,d0           ;4
                addx.w  d7,d7           ;4
                add.b   d0,d0           ;4
                addx.w  d6,d6           ;4
                add.b   d0,d0           ;4
                addx.w  d5,d5           ;4
                add.b   d0,d0           ;4
                addx.w  d4,d4           ;4
                ENDR
                move.b  d4,(a5)
                move.b  d5,max_x_sc_a/4(a5)
                move.b  d6,(max_x_sc_a/4)*2(a5)
                move.b  d7,(max_x_sc_a/4)*3(a5)
                addq.l  #1,a5
                dbra    d3,byte_pix_x_l
                lea     max_x_sc_a(a4),a4
                dbra    d1,byte_pix_y_l
                movem.l (sp)+,d0-d2/a0-a3
                rts

                ENDPART
text_y:         >PART 'texture y frame'

;a0 pointer to picture
;d0 frame no
;d1 degrees (0 1 2 3) * 90 degrees


                movem.l d0-a6,-(sp)
                and.w   #3,d1
                add.w   d1,d1
                add.w   d1,d1
                tst.w   d0
                bmi.s   text_y_min
                ext.l   d0
                divu    #no_frames*4,d0
                swap    d0
text_y_1:       cmp.w   #no_frames,d0
                bge.s   text_y_2
                lea     y_scal_r,a1
                movea.l 0(a1,d1.w),a1
                jsr     (a1)
                bra.s   text_y_3
text_y_2:       cmp.w   #no_frames*3,d0
                ble.s   text_y_3
                sub.w   #no_frames*4,d0
                neg.w   d0
                lea     y_scal_l,a1
                movea.l 0(a1,d1.w),a1
                jsr     (a1)
text_y_3:       movem.l (sp)+,d0-a6
                rts
text_y_min:     neg.w   d0
                ext.l   d0
                divu    #no_frames*4,d0
                swap    d0
                sub.w   #no_frames*4,d0
                neg.w   d0
                bra.s   text_y_1
                ENDPART
text_y_r0:      >PART 'texture y frame left 0'

;a0 pointer to picture
;d0 frame number

                movea.l a0,a4           ;copy pointer
                lea     frame_nr,a5     ;
                movea.l qscreen1,a6     ;pointer to screen
                add.w   d0,d0           ;index frame number
                add.w   d0,d0           ;
                movea.l 0(a5,d0.w),a5   ;
                move.w  (a5)+,d4        ;number of v-lines
                move.w  (a5)+,d5        ;start x coord
                add.w   d5,d5           ;
                add.w   d5,d5           ;index
                lea     y_pix_tab+160*4,a3 ;
                adda.w  d5,a3           ;
                bra.s   text_y_r0_l2    ;
text_y_r0_l:    move.w  (a5)+,d7        ;fetch lenght in pixels
                movea.l a4,a1           ;copy pointer to picture
                adda.w  (a5)+,a1        ;+scale version
                move.w  d7,d5           ;copy
                sub.w   #min_y_sc,d5    ;
                add.w   d5,d5           ;
                add.w   d5,d5           ;
                lea     y_rout_dat_1,a0 ;
                movea.l 0(a0,d5.w),a0   ;
                move.w  #2*100,d6       ;
                sub.w   d7,d6           ;
                lsr.w   #1,d6           ;calc y coord v-line
                bsr     draw_v_line     ;
                addq.l  #4,a3           ;next x
text_y_r0_l2:   dbra    d4,text_y_r0_l  ;
                rts
                ENDPART
text_y_l0:      >PART 'texture y frame right 0 '

;a0 pointer to picture
;d0 frame number

                movea.l a0,a4           ;copy pointer
                lea     frame_nr,a5     ;
                movea.l qscreen1,a6     ;pointer to screen
                add.w   d0,d0           ;index frame number
                add.w   d0,d0           ;
                movea.l 0(a5,d0.w),a5   ;
                move.w  (a5)+,d4        ;number of v-lines
                move.w  (a5)+,d5        ;start x coord
                neg.w   d5              ;
                add.w   d5,d5           ;
                add.w   d5,d5           ;index
                lea     y_pix_tab+159*4,a3 ;
                adda.w  d5,a3           ;
                bra.s   text_y_l0_l2    ;
text_y_l0_l:    move.w  (a5)+,d7        ;fetch lenght in pixels
                movea.l a4,a1           ;copy pointer to picture
                move.w  #nor_y_sc-1,d5  ;
                sub.w   (a5)+,d5        ;
                adda.w  d5,a1           ;
                move.w  d7,d5           ;copy
                sub.w   #min_y_sc,d5    ;
                add.w   d5,d5           ;
                add.w   d5,d5           ;
                lea     y_rout_dat_1,a0 ;
                movea.l 0(a0,d5.w),a0   ;
                move.w  #2*100,d6       ;
                sub.w   d7,d6           ;
                lsr.w   #1,d6           ;calc y coord v-line
                bsr     draw_v_line     ;
                subq.l  #4,a3           ;next x
text_y_l0_l2:   dbra    d4,text_y_l0_l  ;
                rts
                ENDPART
text_y_r1:      >PART 'texture y frame left 90'

;a0 pointer to picture
;d0 frame number
                movea.l a0,a4           ;copy pointer
                lea     frame_nr,a5     ;
                movea.l qscreen1,a6     ;pointer to screen
                add.w   d0,d0           ;index frame number
                add.w   d0,d0           ;
                movea.l 0(a5,d0.w),a5   ;
                move.w  (a5)+,d4        ;number of v-lines
                move.w  (a5)+,d5        ;start x coord
                add.w   d5,d5           ;
                add.w   d5,d5           ;index
                lea     y_pix_tab+159*4,a3 ;
                suba.w  d5,a3           ;
                bra.s   text_y_r1_l2    ;

text_y_r1_l:    move.w  (a5)+,d7        ;fetch lenght in pixels
                move.w  #nor_y_sc,d0    ;
                mulu    (a5)+,d0        ;+scale version
                lea     0(a4,d0.w),a1   ;copy pointer to picture
                move.w  d7,d5           ;copy
                sub.w   #min_y_sc,d5    ;
                add.w   d5,d5           ;
                add.w   d5,d5           ;
                lea     y_rout_dat_3,a0 ;
                movea.l 0(a0,d5.w),a0   ;
                move.w  #2*100,d6       ;
                sub.w   d7,d6           ;
                lsr.w   #1,d6           ;calc y coord v-line
                bsr     draw_v_line     ;
                subq.l  #4,a3           ;next x
text_y_r1_l2:   dbra    d4,text_y_r1_l  ;
                rts
                ENDPART
text_y_l1:      >PART 'texture y frame right 90'

;a0 pointer to picture
;d0 frame number

                movea.l a0,a4           ;copy pointer
                lea     frame_nr,a5     ;
                movea.l qscreen1,a6     ;pointer to screen
                add.w   d0,d0           ;index frame number
                add.w   d0,d0           ;
                movea.l 0(a5,d0.w),a5   ;
                move.w  (a5)+,d4        ;number of v-lines
                move.w  (a5)+,d5        ;start x coord
                neg.w   d5              ;
                add.w   d5,d5           ;
                add.w   d5,d5           ;index
                lea     y_pix_tab+160*4,a3 ;
                suba.w  d5,a3           ;
                bra.s   text_y_l1_l2    ;
text_y_l1_l:    move.w  (a5)+,d7        ;fetch lenght in pixels
                move.w  #nor_y_sc-1,d5  ;
                sub.w   (a5)+,d5        ;
                mulu    #nor_y_sc,d5    ;
                lea     0(a4,d5.w),a1   ;copy pointer to picture
                move.w  d7,d5           ;copy
                sub.w   #min_y_sc,d5    ;
                add.w   d5,d5           ;
                add.w   d5,d5           ;
                lea     y_rout_dat_3,a0 ;
                movea.l 0(a0,d5.w),a0   ;
                move.w  #2*100,d6       ;
                sub.w   d7,d6           ;
                lsr.w   #1,d6           ;calc y coord v-line
                bsr     draw_v_line     ;
                addq.l  #4,a3           ;next x
text_y_l1_l2:   dbra    d4,text_y_l1_l  ;
                rts
                ENDPART
text_y_r2:      >PART 'texture y frame left 180'

;a0 pointer to picture
;d0 frame number

                movea.l a0,a4           ;copy pointer
                lea     frame_nr,a5     ;
                movea.l qscreen1,a6     ;pointer to screen
                add.w   d0,d0           ;index frame number
                add.w   d0,d0           ;
                movea.l 0(a5,d0.w),a5   ;
                move.w  (a5)+,d4        ;number of v-lines
                move.w  (a5)+,d5        ;start x coord
                add.w   d5,d5           ;
                add.w   d5,d5           ;index
                lea     y_pix_tab+159*4,a3 ;
                suba.w  d5,a3           ;
                bra.s   text_y_r2_l2    ;

text_y_r2_l:    move.w  (a5)+,d7        ;fetch lenght in pixels
                lea     nor_y_sc*(nor_y_sc-1)(a4),a1 ;copy pointer to picture
                adda.w  (a5)+,a1        ;+scale version
                move.w  d7,d5           ;copy
                sub.w   #min_y_sc,d5    ;
                add.w   d5,d5           ;
                add.w   d5,d5           ;
                lea     y_rout_dat_2,a0 ;
                movea.l 0(a0,d5.w),a0   ;
                move.w  #2*100,d6       ;
                sub.w   d7,d6           ;
                lsr.w   #1,d6           ;calc y coord v-line
                bsr     draw_v_line     ;
                subq.l  #4,a3           ;next x
text_y_r2_l2:   dbra    d4,text_y_r2_l  ;
                rts
                ENDPART
text_y_l2:      >PART 'texture y frame right 180'

;a0 pointer to picture
;d0 frame number

                movea.l a0,a4           ;copy pointer
                lea     frame_nr,a5     ;
                movea.l qscreen1,a6     ;pointer to screen
                add.w   d0,d0           ;index frame number
                add.w   d0,d0           ;
                movea.l 0(a5,d0.w),a5   ;
                move.w  (a5)+,d4        ;number of v-lines
                move.w  (a5)+,d5        ;start x coord
                neg.w   d5              ;
                add.w   d5,d5           ;
                add.w   d5,d5           ;index
                lea     y_pix_tab+160*4,a3 ;
                suba.w  d5,a3           ;
                bra.s   text_y_l2_l2    ;
text_y_l2_l:    move.w  (a5)+,d7        ;fetch lenght in pixels
                lea     nor_y_sc*(nor_y_sc-1)(a4),a1 ;copy pointer to picture
                move.w  #nor_y_sc-1,d5  ;
                sub.w   (a5)+,d5        ;
                adda.w  d5,a1           ;
                move.w  d7,d5           ;copy
                sub.w   #min_y_sc,d5    ;
                add.w   d5,d5           ;
                add.w   d5,d5           ;
                lea     y_rout_dat_2,a0 ;
                movea.l 0(a0,d5.w),a0   ;
                move.w  #2*100,d6       ;
                sub.w   d7,d6           ;
                lsr.w   #1,d6           ;calc y coord v-line
                bsr     draw_v_line     ;
                addq.l  #4,a3           ;next x
text_y_l2_l2:   dbra    d4,text_y_l2_l  ;
                rts
                ENDPART
text_y_r3:      >PART 'texture y frame left 270'

;a0 pointer to picture
;d0 frame number

                adda.w  #nor_y_sc-1,a0  ;
                movea.l a0,a4           ;copy pointer
                lea     frame_nr,a5     ;
                movea.l qscreen1,a6     ;pointer to screen
                add.w   d0,d0           ;index frame number
                add.w   d0,d0           ;
                movea.l 0(a5,d0.w),a5   ;
                move.w  (a5)+,d4        ;number of v-lines
                move.w  (a5)+,d5        ;start x coord
                add.w   d5,d5           ;
                add.w   d5,d5           ;index
                lea     y_pix_tab+160*4,a3 ;
                adda.w  d5,a3           ;
                bra.s   text_y_r3_l2    ;

text_y_r3_l:    move.w  (a5)+,d7        ;fetch lenght in pixels
                move.w  #nor_y_sc,d0    ;
                mulu    (a5)+,d0        ;+scale version
                lea     0(a4,d0.w),a1   ;copy pointer to picture
                move.w  d7,d5           ;copy
                sub.w   #min_y_sc,d5    ;
                add.w   d5,d5           ;
                add.w   d5,d5           ;
                lea     y_rout_dat_4,a0 ;
                movea.l 0(a0,d5.w),a0   ;
                move.w  #2*100,d6       ;
                sub.w   d7,d6           ;
                lsr.w   #1,d6           ;calc y coord v-line
                bsr.s   draw_v_line     ;
                addq.l  #4,a3           ;next x
text_y_r3_l2:   dbra    d4,text_y_r3_l  ;
                rts
                ENDPART
text_y_l3:      >PART 'texture y frame right 270'

;a0 pointer to picture
;d0 frame number

                adda.w  #nor_y_sc-1,a0  ;
                movea.l a0,a4           ;copy pointer
                lea     frame_nr,a5     ;
                movea.l qscreen1,a6     ;pointer to screen
                add.w   d0,d0           ;index frame number
                add.w   d0,d0           ;
                movea.l 0(a5,d0.w),a5   ;
                move.w  (a5)+,d4        ;number of v-lines
                move.w  (a5)+,d5        ;start x coord
                neg.w   d5              ;
                add.w   d5,d5           ;
                add.w   d5,d5           ;index
                lea     y_pix_tab+159*4,a3 ;
                adda.w  d5,a3           ;
                bra.s   text_y_l3_l2    ;
text_y_l3_l:    move.w  (a5)+,d7        ;fetch lenght in pixels
                move.w  #nor_y_sc-1,d5  ;
                sub.w   (a5)+,d5        ;
                mulu    #nor_y_sc,d5    ;
                lea     0(a4,d5.w),a1   ;copy pointer to picture
                move.w  d7,d5           ;copy
                sub.w   #min_y_sc,d5    ;
                add.w   d5,d5           ;
                add.w   d5,d5           ;
                lea     y_rout_dat_4,a0 ;
                movea.l 0(a0,d5.w),a0   ;
                move.w  #2*100,d6       ;
                sub.w   d7,d6           ;
                lsr.w   #1,d6           ;calc y coord v-line
                bsr.s   draw_v_line     ;
                subq.l  #4,a3           ;next x
text_y_l3_l2:   dbra    d4,text_y_l3_l  ;
                rts
                ENDPART

draw_v_line:    >PART 'draw a vertical pixel line'

;a0 pointer to scale tab
;a1 pointer to picture
;a3 pointer to pixel tab
;a6 pointer to screen
;d6 start y-line
;d7 lenght in pixels

                move.l  a4,-(sp)        ;
                move.l  (a3),d1         ;fetch screen offset + pixel data
                lea     0(a6,d1.w),a2   ;calc screen offset
                move.l  d1,d0           ;
                swap    d1              ;
                move.w  d1,d0           ;copy bit to both high low word
                add.w   d7,d6           ;correct
                lsl.w   #5,d6
                move.w  d6,d1
                add.w   d1,d1
                add.w   d1,d1
                add.w   d1,d6
                adda.w  d6,a2           ;start y-line
                sub.w   #max_y_sc,d7    ;total lenght of routine
                neg.w   d7              ;
                lsl.w   #7,d7           ;*128 to index routine
                moveq   #0,d1           ;clear jump offset
                adda.w  (a0)+,a1        ;first pixel
                move.b  (a1),d1         ;
                add.w   d1,d7           ;
                lea     y_sc_code-128,a4 ;
                jsr     0(a4,d7.w)      ;jump to routine
                movea.l (sp)+,a4        ;
                rts
                ENDPART
cr_y_block:     >PART 'create y scale block'
                lea     y_sc_dat_1,a1
                lea     y_rout_dat_1,a2
                lea     y_sc_dat_2,a3
                lea     y_rout_dat_2,a4
                move.w  #nor_y_sc,d3
                move.w  #min_y_sc,d4
                move.w  #max_y_sc-min_y_sc,d5
cr_y_block_l:   move.w  d4,d6
                lsr.w   #1,d6
                bcc.s   cr_y_block_l2
                move.l  #error,(a2)+
                move.l  #error,(a4)+
                bra.s   cr_y_block_l3
cr_y_block_l2:  move.l  a1,(a2)+        ;store pointer to table
                move.l  a3,(a4)+
                lea     scale_coord,a0
                move.w  d3,d0
                move.w  d4,d1
                bsr     scale_func
                lea     scale_coord,a0
                move.w  d4,d0
                bsr.s   m_sc_y_tab
cr_y_block_l3:  addq.w  #1,d4
                dbra    d5,cr_y_block_l
                rts
                ENDPART
m_sc_y_tab:     >PART 'make y scale offset tab'

;a0 pointer to source points
;a1 pointer to destination points
;d0 number of coords

                moveq   #0,d1
                bra.s   m_sc_y_tab_le
m_sc_y_tab_l:   move.w  (a0)+,d2
                sub.w   d2,d1
                neg.w   d1
                mulu    #nor_y_sc,d1
                move.w  d1,(a1)+
                neg.w   d1
                move.w  d1,(a3)+
                move.w  d2,d1
m_sc_y_tab_le:  dbra    d0,m_sc_y_tab_l
                clr.w   (a1)+
                rts

                ENDPART
cr2_y_block:    >PART 'create y2 scale block'
                lea     y_sc_dat_3,a1
                lea     y_rout_dat_3,a2
                lea     y_sc_dat_4,a3
                lea     y_rout_dat_4,a4
                move.w  #nor_y_sc,d3
                move.w  #min_y_sc,d4
                move.w  #max_y_sc-min_y_sc,d5
cr2_y_block_l:  move.w  d4,d6
                lsr.w   #1,d6
                bcc.s   cr2_y_block_l2
                move.l  #error,(a2)+
                move.l  #error,(a4)+
                bra.s   cr2_y_block_l3
cr2_y_block_l2: move.l  a1,(a2)+        ;store pointer to table
                move.l  a3,(a4)+
                lea     scale_coord,a0
                move.w  d3,d0
                move.w  d4,d1
                bsr     scale_func
                lea     scale_coord,a0
                move.w  d4,d0
                bsr.s   m2_sc_y_tab
cr2_y_block_l3: addq.w  #1,d4
                dbra    d5,cr2_y_block_l
                rts
                ENDPART
m2_sc_y_tab:    >PART 'make y2 scale offset tab'

;a0 pointer to source points
;a1 pointer to destination points
;d0 number of coords

                moveq   #0,d1
                bra.s   m2_sc_y_tab_le
m2_sc_y_tab_l:  move.w  (a0)+,d2
                sub.w   d2,d1
                neg.w   d1
                move.w  d1,(a1)+
                neg.w   d1
                move.w  d1,(a3)+
                move.w  d2,d1
m2_sc_y_tab_le: dbra    d0,m2_sc_y_tab_l
                clr.w   (a1)+
                rts

                ENDPART
init_y_scale:   >PART 'init y scale routines'
                bsr.s   code_y_block
                bsr     cr_y_pix_tab
                bsr     cr_y_block
                bsr     cr2_y_block
                rts
                ENDPART
code_y_block:   >PART 'precode y scale block'

                lea     y_sc_code,a4
                move.w  #max_y_sc-1,d3
                move.w  #-max_y_sc*160,d0
code_y_blockl1: lea     scale_y_s(pc),a0
                lea     y_sc_siz,a2
                movea.l a4,a1
                moveq   #8-1,d4
code_y_blockl2: movea.l (a2)+,a3
                jsr     (a3)
                dbra    d4,code_y_blockl2
                add.w   #160,d0
                lea     128(a4),a4
                dbra    d3,code_y_blockl1
                move.w  #64-1,d0
                move.w  #$4e75,d1
code_y_rts_l:   move.w  d1,(a4)+
                dbra    d0,code_y_rts_l
                rts
                ENDPART
scale_y_r:      >PART 'scale y pixel routs'

scale_y_s:

scale_y_5:      or.w    d0,0(a2)
scale_y_4:      or.w    d0,4(a2)
                adda.w  (a0)+,a1
                move.b  (a1),d1
                jmp     scale_y_m(pc,d1.w)

scale_y_7:      or.w    d0,0(a2)
scale_y_6:      or.l    d0,2(a2)
                adda.w  (a0)+,a1
                move.b  (a1),d1
                jmp     scale_y_m(pc,d1.w)

scale_y_9:      or.w    d0,0(a2)
scale_y_8:      or.w    d0,6(a2)
                adda.w  (a0)+,a1
                move.b  (a1),d1
                jmp     scale_y_m(pc,d1.w)

scale_y_10:     or.w    d0,6(a2)
scale_y_2:      or.w    d0,2(a2)
                adda.w  (a0)+,a1
                move.b  (a1),d1
                jmp     scale_y_m(pc,d1.w)

scale_y_11:     or.w    d0,6(a2)
scale_y_3:      or.l    d0,0(a2)
                adda.w  (a0)+,a1
                move.b  (a1),d1
                jmp     scale_y_m(pc,d1.w)

scale_y_13:     or.l    d0,4(a2)
scale_y_1:      or.w    d0,0(a2)
scale_y_0:      adda.w  (a0)+,a1
                move.b  (a1),d1
                jmp     scale_y_m(pc,d1.w)

scale_y_14:     or.w    d0,2(a2)
                or.l    d0,4(a2)
                adda.w  (a0)+,a1
                move.b  (a1),d1
                jmp     scale_y_m(pc,d1.w)

scale_y_15:     or.l    d0,0(a2)
scale_y_12:     or.l    d0,4(a2)
                adda.w  (a0)+,a1
                move.b  (a1),d1
                jmp     scale_y_m(pc,d1.w)
scale_y_e:
scale_y_m       EQU scale_y_s

                ENDPART
dif_code_r:     >PART 'different precode routines'

;d0 offset
;a0 source
;a1 destination

word0:          move.l  (a0)+,(a1)+
                move.l  (a0)+,(a1)+
                rts

word1:          move.w  (a0)+,(a1)+
                move.w  (a0)+,d1
                add.w   d0,d1
                move.w  d1,(a1)+
                move.l  (a0)+,(a1)+
                move.l  (a0)+,(a1)+
                rts

word2:          move.w  (a0)+,(a1)+
                move.w  (a0)+,d1
                add.w   d0,d1
                move.w  d1,(a1)+
                move.w  (a0)+,(a1)+
                move.w  (a0)+,d1
                add.w   d0,d1
                move.w  d1,(a1)+
                move.l  (a0)+,(a1)+
                move.l  (a0)+,(a1)+
                rts

                ENDPART
cr_y_pix_tab:   >PART 'create y pixel tabel'
                lea     y_pix_tab,a0
                moveq   #0,d3
                moveq   #20-1,d0
cr_y_pix_w_l:   moveq   #16-1,d1
                move.w  #$8000,d2
cr_y_pix_p_l:   move.w  d2,(a0)+
                move.w  d3,(a0)+
                lsr.w   #1,d2
                dbra    d1,cr_y_pix_p_l
                addq.w  #8,d3
                dbra    d0,cr_y_pix_w_l
                rts
                ENDPART

clear_scr1:     >PART 'clear screen'
                movem.l d0-a3,-(sp)
                movea.l qscreen1,a3
                lea     40+20*160(a3),a3
                moveq   #0,d0
                moveq   #0,d1
                moveq   #0,d2
                moveq   #0,d3
                moveq   #0,d4
                moveq   #0,d5
                moveq   #0,d6
                moveq   #0,d7
                movea.l d0,a0
                movea.l d0,a1

                movem.l d0-a1,(a3)
                movem.l d0-a1,40(a3)
.offset         SET 160
                REPT 199
                movem.l d0-a1,.offset(a3)
                movem.l d0-a1,.offset+40(a3)
.offset         SET .offset+160
                ENDR

                movem.l (sp)+,d0-a3
                rts
                ENDPART

convert_pic:    >PART 'convert pix'

;a0 source pic
;a1 destination pic
;d0 number of words
;d1 number of lines
;d2 line add

                subq.w  #1,d0           ;-1 dbf
                subq.w  #1,d1           ;-1
conver_l_1:     moveq   #4-1,d4         ;number of planes
conver_l_2:     movea.l a0,a2           ;copy pointer to source
                move.w  d0,d3           ;copy number of words
conver_l_3:     move.w  (a2),(a1)+      ;
                addq.l  #8,a2           ;
                dbra    d3,conver_l_3   ;copy words
                addq.l  #2,a0           ;
                dbra    d4,conver_l_2   ;next plane
                lea     -8(a0,d2.w),a0  ;
                dbra    d1,conver_l_1   ;next line
                rts
                ENDPART
convert_byte:   >PART 'convert to byte format'

;a0 source picture
;a1 destination picture
;d0 size in pixels x
;d1 size in pixels y

                movem.l a0-a3,-(sp)     ;
                movem.w d0-d1,-(sp)     ;
                lea     y_pix_off,a3    ;
                lsr.w   #3,d0           ;
                subq.w  #1,d0           ;-1 for dbf
                subq.w  #1,d1           ;
convert_f2_l1:  move.w  d0,d4           ;
                moveq   #0,d2           ;init start x
convert_f2_l2:  bsr.s   copy_pixel      ;
                addq.w  #1,d2           ;next x
                dbra    d4,convert_f2_l2 ;
                lea     160(a0),a0      ;next line
                dbra    d1,convert_f2_l1 ;
                movem.w (sp)+,d0-d1     ;
                movem.l (sp)+,a0-a3     ;
                rts

copy_pixel:     movem.w d0/d2-d5,-(sp)  ;
                move.w  d2,d3
                and.w   #1,d2
                add.w   d3,d3
                add.w   d3,d3
                and.w   #255-7,d3
                add.w   d3,d2
                lea     0(a0,d2.w),a2
                movep.l 0(a2),d6        ;
                move.w  d6,d5           ;
                move.w  d5,-(sp)        ;
                move.b  (sp)+,d5        ;
                move.l  d6,d4           ;
                swap    d4              ;
                move.w  d4,d3           ;
                move.w  d3,-(sp)        ;
                move.b  (sp)+,d3        ;
                REPT 8          ;
                moveq   #0,d0           ;
                add.b   d6,d6           ;
                addx.b  d0,d0           ;
                add.b   d5,d5           ;
                addx.b  d0,d0           ;
                add.b   d4,d4           ;
                addx.b  d0,d0           ;
                add.b   d3,d3           ;
                addx.b  d0,d0           ;
                move.b  d0,(a1)+        ;
                ENDR
                movem.w (sp)+,d0/d2-d5  ;
                rts

                ENDPART
convert_y_pic:  >PART 'convert to y byte format'

*d0 size x pixels
*d1 size y pixels
*a0 source
*a1 destination
                movem.l a0-a3,-(sp)     ;
                movem.w d0-d1,-(sp)     ;
                lea     y_pix_off,a3    ;
                moveq   #0,d0           ;
                subq.w  #1,d1           ;
c_y_pic_l:      REPT nor_x_sc   ;
                move.b  (a0)+,d0        ;
                move.b  0(a3,d0.w),(a1)+ ;
                ENDR
                dbra    d1,c_y_pic_l    ;
                movem.w (sp)+,d0-d1     ;
                movem.l (sp)+,a0-a3     ;
                rts
                ENDPART
rot_byte:       >PART 'rotate byte'

*d0 number of x
*d1 '       ' y

*a0 source
*a1 destination

                movem.l d0-d2/a0-a2,-(sp)
                move.w  d0,d2
                subq.w  #1,d2
                subq.w  #1,d1
                lea     0(a1,d0.w),a1

rot_y_copy:     move.w  d2,d3
                lea     -1(a1),a1
                movea.l a1,a2

rot_x_copy:     REPT nor_x_sc
                move.b  (a0)+,(a2)
                adda.w  d0,a2
                ENDR
                dbra    d1,rot_y_copy
                movem.l (sp)+,d0-d2/a0-a2
                rts

                ENDPART
text_x:         >PART 'texture x frame'

;d0 in frame no
                movem.l d0-a6,-(sp)
                tst.w   d0
                bmi.s   text_x_min
                ext.l   d0
                divu    #no_frames*4,d0
                swap    d0
text_x_1:       cmp.w   #no_frames,d0
                bge.s   text_x_2
                bsr.s   text_x_up
                bra.s   text_x_3
text_x_2:       cmp.w   #no_frames*3,d0
                ble.s   text_x_3
                sub.w   #no_frames*4,d0
                neg.w   d0
                bsr     text_x_down
text_x_3:       movem.l (sp)+,d0-a6
                rts
text_x_min:     neg.w   d0
                ext.l   d0
                divu    #no_frames*4,d0
                swap    d0
                sub.w   #no_frames*4,d0
                neg.w   d0
                bra.s   text_x_1

                ENDPART
text_x_up:      >PART 'texture x frame up'

;d0 frame number
;a0 pointer to picture

                movea.l a0,a3           ;copy
                movea.l qscreen1,a2     ;pointer to screen
                lea     x_pix_off+160*4,a4 ;
                lea     rout_dat,a5     ;fetch pointer to specified routines
                lea     frame_nr,a6     ;pointer to frame pointers
                add.w   d0,d0           ;index
                add.w   d0,d0           ;
                movea.l 0(a6,d0.w),a6   ;fetch frame pointer
                move.w  (a6)+,d7        ;fetch number of h-lines
                move.w  (a6)+,d0        ;start screen
                add.w   #100-1,d0       ;
                lsl.w   #5,d0
                move.w  d0,d1
                add.w   d1,d1
                add.w   d1,d1
                add.w   d1,d0
                adda.w  d0,a2           ;start on screen
                bra.s   d_x_fr_up_le    ;jump in loop
d_x_fr_up_l:    movea.l a2,a1           ;           ;copy screen address
                move.w  (a6)+,d0        ;fetch
                move.w  d0,d1           ;copy
                lsr.w   #1,d0           ;
                add.w   d0,d0           ;index
                add.w   d0,d0           ;
                neg.w   d0              ;-> 160-x
                move.l  0(a4,d0.w),d0   ;
                adda.w  d0,a1           ;add to screen
                swap    d0              ;
                sub.w   #min_x_sc,d1    ;
                lsl.l   #6,d1           ;*64 to index jump table
                add.w   d0,d1           ;+ index shift
                lea     rout_dat,a5     ;fetch pointer to specified routines
                movea.l 0(a5,d1.w),a5   ;stack specified routine
                move.w  #max_x_sc/2,d0  ;line index of source picture
                mulu    (a6)+,d0        ;*specified line index
                lea     0(a3,d0.w),a0   ;point to specified line
                moveq   #0,d1           ;clear word
                jsr     (a5)            ;jump to specified routine
                addq.l  #2,a1
                moveq   #0,d1           ;clear word
                jsr     (a5)            ;jump to specified routine
                addq.l  #2,a1
                moveq   #0,d1           ;clear word
                jsr     (a5)            ;jump to specified routine
                addq.l  #2,a1
                moveq   #0,d1           ;clear word
                jsr     (a5)            ;jump to specified routine
d_x_fr_up_le:   lea     160(a2),a2      ;next screen line
                dbra    d7,d_x_fr_up_l  ;next line
text_x_up_e:    rts

                ENDPART
text_x_down:    >PART 'texture x frame down'

;d0 frame number
;a0 pointer to picture

                movea.l a0,a3           ;copy
                movea.l qscreen1,a2     ;pointer to screen
                lea     x_pix_off+160*4,a4 ;
                lea     rout_dat,a5     ;fetch pointer to specified routines
                lea     frame_nr,a6     ;pointer to frame pointers
                add.w   d0,d0           ;index
                add.w   d0,d0           ;
                movea.l 0(a6,d0.w),a6   ;fetch frame pointer
                move.w  (a6)+,d7        ;fetch number of h-lines
                move.w  (a6)+,d0        ;start screen
                neg.w   d0              ;
                add.w   #100,d0         ;
                lsl.w   #5,d0
                move.w  d0,d1
                add.w   d1,d1
                add.w   d1,d1
                add.w   d1,d0
                adda.w  d0,a2           ;start on screen
                bra.s   d_x_fr_down_le  ;jump in loop
d_x_fr_down_l:  movea.l a2,a1           ;           ;copy screen address
                move.w  (a6)+,d0        ;fetch
                move.w  d0,d1           ;copy
                lsr.w   #1,d0           ;
                add.w   d0,d0           ;index
                add.w   d0,d0           ;
                neg.w   d0              ;-> 160-x
                move.l  0(a4,d0.w),d0   ;
                adda.w  d0,a1           ;add to screen
                swap    d0              ;
                sub.w   #min_x_sc,d1    ;
                lsl.l   #6,d1           ;*64 to index jump table
                add.w   d0,d1           ;+ index shift
                lea     rout_dat,a5     ;fetch pointer to specified routines
                movea.l 0(a5,d1.w),a5   ;fetch specified routine
                move.w  #nor_x_sc-1,d0  ;
                sub.w   (a6)+,d0        ;*specified line index
                muls    #max_x_sc/2,d0  ;
                lea     0(a3,d0.w),a0   ;point to specified line
                moveq   #0,d1           ;clear word
                jsr     (a5)            ;jump to specified routine
                addq.l  #2,a1
                moveq   #0,d1           ;clear word
                jsr     (a5)            ;jump to specified routine
                addq.l  #2,a1
                moveq   #0,d1           ;clear word
                jsr     (a5)            ;jump to specified routine
                addq.l  #2,a1
                moveq   #0,d1           ;clear word
                jsr     (a5)            ;jump to specified routine
d_x_fr_down_le: lea     -160(a2),a2     ;next screen line
                dbra    d7,d_x_fr_down_l ;next line
text_down_e:    rts

                ENDPART

init_x_scale:   >PART 'inits x-scale code'

                bsr.s   x_sc_block
                bsr     create_x_pix
                bsr     create_f_tab
                rts

                ENDPART
x_sc_block:     >PART 'precode x-scale block'

                lea     rout_dat,a2
                lea     dest_c,a1
                move.w  #max_x_sc,d0
                move.w  #min_x_sc,d1
                move.w  d0,d2
                move.w  d2,d7
                move.w  d1,d4
                subq.w  #1,d2
                sub.w   d1,d7
                lsr.w   #4,d2
                addq.w  #1,d2
                move.w  d0,d5
                move.w  d1,d6
                moveq   #1,d3

x_sc_block_l:   lea     scale_coord,a0
                move.w  d5,d0
                move.w  d4,d1
                lsr.w   #1,d1
                bcc.s   x_sc_next       ;if even jump
                moveq   #16-1,d0        ;number of shifts
                lea     error(pc),a3    ;
no_sc_rout_l:   move.l  a3,(a2)+        ;store routine pointer to error
                dbra    d0,no_sc_rout_l ;
                bra.s   x_sc_bl_s_le    ;next
x_sc_next:                              ;move.w  #164-8,d4
                move.w  d4,d1
                bsr.s   scale_func

                move.w  d6,-(sp)
                moveq   #16-1,d6


x_sc_bl_s_l:    move.l  a1,(a2)+
                dbra    d6,x_sc_bl_s_l

                move.w  d4,d0
                move.w  d0,d1
                lsr.w   #1,d1
                and.w   #15,d1
                sub.w   #16,d1
                neg.w   d1
                lea     scale_coord,a0
                bsr.s   create_x_c

                move.w  (sp)+,d6
x_sc_bl_s_le:   addq.w  #1,d4
                dbra    d7,x_sc_block_l
                rts

                ENDPART
scale_func:     >PART 'scale function'

;a0 pointer to destination scaled coordinates
;d0 source size
;d1 destination size

                movem.l d0-d7,-(sp)
                move.w  d1,d2
                lsl.w   #1,d1
                moveq   #1,d3
                bra.s   scale_func_l_2
scale_func_l:   move.w  d3,d4
                muls    d0,d4
                divu    d1,d4
                move.w  d4,(a0)+
                addq.w  #2,d3
scale_func_l_2: dbra    d2,scale_func_l
                movem.l (sp)+,d0-d7
                rts

                ENDPART
xscale_func:    >PART 'x scale function'

                sub.w   d0,d1
                neg.w   d1
                bsr.s   scale_func
                rts

                ENDPART
create_x_pix:   >PART 'create xpixel offset'

                lea     x_pix_off,a0

                move.w  #20-1,d0        ;no of words
                moveq   #0,d3           ;screen offset
create_x_pixl1: move.w  #16-1,d1        ;no of pix a word
                moveq   #0,d2
create_x_pixl2: move.w  d2,(a0)+        ;store plane offset
                move.w  d3,(a0)+        ;store pix offset
                addq.w  #4,d2           ;next pix offset
                dbra    d1,create_x_pixl2 ;
                addq.w  #8,d3           ;next offset
                dbra    d0,create_x_pixl1 ;
                rts

                ENDPART
create_f_tab:   >PART 'create frame tab'
                lea     frames,a0       ;
                lea     frame_nr,a1     ;
                move.w  #no_frames-1,d7 ;
create_f_tabl:  move.l  a0,(a1)+        ;
                move.w  (a0)+,d0        ;number of points a frame
                add.w   d0,d0           ;
                add.w   d0,d0           ;
                lea     2(a0,d0.w),a0   ;point to next frame
                dbra    d7,create_f_tabl ;
                rts
                ENDPART
error:          >PART 'error routine'

                illegal
                rts
                ENDPART
create_x_c:     >PART 'create scale code'

;a0 pointer to pixels to be set
;a1 pointer to destination code
;d0 number of pixels
;d1 number of shifts right

                movem.l d0-d7/a2,-(sp)  ;
                lea     scale_c,a6      ;pointer to different codes
                move.l  26(a6),(a1)+    ;code clr -(sp) addq.l #2,sp
                lea     lookup_16,a2    ;pointer to 16 bit table
                moveq   #0,d4           ;
                subq.w  #1,d0           ;
                moveq   #0,d7           ;init offset

make_sc_w_l:    move.w  (a0)+,d5        ;fetch pixel
                move.w  d5,d6           ;
                and.w   #15,d6          ;
                lsr.w   #4,d5           ;calc 16 pix offset
                move.w  d5,(a2)+        ;store 16 pix offset
                move.w  d6,(a2)+        ;
                dbra    d0,make_sc_w_l  ;

                move.w  d0,(a2)+        ;end of table
                move.w  d0,(a2)+        ;

                move.w  d5,d2           ;d2 now hold total number of words

                lea     lookup_16,a2    ;pointer to look up table
                lea     lookup_s,a3     ;

                moveq   #-1,d4          ;
                moveq   #-1,d6          ;init word
                move.w  (a2)+,d3        ;
                sub.w   d3,d6           ;
                move.w  d6,(a3)+        ;
                move.w  d3,d6           ;
                bra.s   look_up_l_21    ;

look_up_l_2:    move.w  (a2)+,d6        ;
look_up_l_21:   move.w  (a2)+,d5        ;fetch next point
                bmi.s   look_up_l_e     ;
                cmp.w   d6,d3           ;
                beq.s   look_up_l_22    ;if positive jump
                sub.w   #15,d4          ;
                beq.s   look_up_l_2_m   ;
                neg.w   d4              ;
                move.w  d4,(a3)+        ;
look_up_l_2_m:  sub.w   d6,d3           ;
                move.w  d3,(a3)+        ;store negative indicater of new offset
                move.w  d6,d3           ;

                move.w  d5,(a3)+        ;
                move.w  d5,d4           ;
                bra.s   look_up_l_2     ;

look_up_l_22:   sub.w   d5,d4           ;
                neg.w   d4              ;
                subq.w  #1,d4           ;
                move.w  d4,(a3)+        ;difference between word column pixels
                move.w  d5,d4           ;next pixel
                bra.s   look_up_l_2     ;

look_up_l_e:    sub.w   #15,d4          ;
                neg.w   d4              ;
                beq.s   look_up_l_e_2   ;
                move.w  d4,(a3)+        ;
look_up_l_e_2:  move.w  #-1,(a3)+       ;last pixel mark
                move.w  #-1,(a3)+       ;

                lea     lookup_s,a0     ;
                move.w  (a0)+,d0        ;fetch start offset

c_scale_w_l:    tst.w   (a0)            ;if next point is negative
                bmi     c_scalex_e      ;exit

                addq.w  #1,d0           ;+1
                beq.s   c_scale_w_l2    ;if zero,jump

                neg.w   d0              ;-
                add.w   d0,d0           ;*2 to index
                move.w  34(a6),(a1)+    ;code lea off(a0),a0
                move.w  d0,(a1)+        ;

c_scale_w_l2:   movea.l a0,a2           ;copy current pointer
                moveq   #-1,d0          ;
                moveq   #0,d3           ;
                moveq   #0,d4           ;

c_scale_z_l:    addq.w  #1,d0           ;another pixel next eachother
                move.w  (a2)+,d2        ;
                beq.s   c_scale_z_l     ;until no more
                bmi.s   c_scale_z_le    ;
                add.w   d2,d3           ;
                move.w  d0,d4           ;copy last bit removed
                bra.s   c_scale_z_l     ;

c_scale_z_le:   sub.w   #16,d3          ;d4 holds number of shifts
                neg.w   d3              ;d3 holds number of pixels
                move.w  d1,d6           ;old=new and 15
                and.w   #15,d6          ;
                move.w  d6,d1           ;copy old to new
                add.w   d3,d1           ;new=old + no of pixels
                neg.w   d4              ;-no of shifts
                add.w   #16,d4          ;+16
                sub.w   d6,d4           ;x=16-a-old
                cmp.w   #16,d4          ;if not 16
                bne.s   c_no_fast       ;jump

                cmp.w   #16,d3          ;if not all pixels
                bne.s   c_no_fast       ;

                move.w  30(a6),(a1)+    ;code move.w (a0)+,off(a1)
                move.w  d7,(a1)+        ;
                addq.w  #8,d7           ;next offset
                lea     32(a0),a0       ;skip pixels
                move.w  (a0)+,d0        ;
                bra.s   c_scale_w_l     ;

c_no_fast:      move.l  4(a6),(a1)+     ;code moveq #0,d0 and move.w (a0)+,d0
c_pix_remove:   move.w  (a0)+,d0        ;
                bsr     c_lslw          ;code lsl.w #n,d0
                moveq   #0,d5           ;
c_pix_rem_l:    addq.w  #1,d5           ;
                move.w  (a0)+,d0        ;
                beq.s   c_pix_rem_l     ;repeat until not zero
                bmi.s   c_pix_rem_e     ;if end
                bsr.s   c_ls_l          ;code lsl.l #n,d0
                bsr     c_lslw          ;code lsl.w #n,d0
                moveq   #0,d5           ;
                bra.s   c_pix_rem_l     ;

c_pix_rem_e:    move.w  d4,d5           ;scroll x times left of right
                cmp.w   #16,d5          ;if not 16 shifts,jump
                beq.s   c_pix_rem_e_1   ;
c_pix_rem_e_0:  bsr.s   c_ls_l          ;code ls*.l #n,d0
                move.w  8(a6),(a1)+     ;code swap d0
c_pix_rem_e_1:  cmp.w   #16,d1          ;if new=>16
                bge.s   c_pix_rem_3     ;
                tst.w   d6              ;if old is 0
                bne.s   c_pix_rem_2     ;
                move.w  10(a6),(a1)+    ;code move.w d0,d1
                bra     c_scale_w_l     ;next word
c_pix_rem_2:    move.w  12(a6),(a1)+    ;code or.w d0,d1
                bra     c_scale_w_l     ;
c_pix_rem_3:    move.w  12(a6),(a1)+    ;code or.w d0,d1
                bsr.s   code_scr        ;code screen word
                cmp.w   #16,d1          ;
                ble     c_scale_w_l     ;
                move.w  8(a6),(a1)+     ;code swap d0
                move.w  10(a6),(a1)+    ;code move.w d0,d1
                bra     c_scale_w_l     ;

code_scr:       move.w  14(a6),(a1)+    ;code move.w d1,off(a1)
                move.w  d7,(a1)+        ;
                addq.w  #8,d7           ;
                rts                     ;

c_ls_l:         tst.w   d5              ;
                beq     c_lslw_e        ;if zero -> end
                bgt.s   c_ls_l_2        ;if positive -> jump
                neg.w   d5              ;
                cmp.w   #8,d5           ;if greater then eight
                blt.s   c_ls_l_1        ;
                beq.s   c_ls_l_5        ;if same jump

                move.w  8(a6),(a1)+     ;code swap d0
                sub.w   #16,d5          ;turn shift around
                neg.w   d5              ;
                bra.s   c_ls_l_3        ;code lsl.l #n,d0

c_ls_l_1:       lsl.w   #8,d5           ;shift to right pixels
                add.w   d5,d5           ;
                or.w    22(a6),d5       ;code ror.l #n,d0
                move.w  d5,(a1)+        ;
                rts

c_ls_l_2:       cmp.w   #8,d5           ;if lower then eight
                blt.s   c_ls_l_3        ;
                beq.s   c_ls_l_4        ;
                move.w  8(a6),(a1)+     ;code swap d0
                sub.w   #16,d5          ;turn shift around
                neg.w   d5              ;
                bra.s   c_ls_l_1        ;
c_ls_l_3:       lsl.w   #8,d5           ;shift to right pixels
                add.w   d5,d5           ;
                or.w    0(a6),d5        ;code rol.l #n,d0
                move.w  d5,(a1)+        ;
                rts                     ;
c_ls_l_4:       move.w  #0,d5           ;code rol.l #8,d0
                bra.s   c_ls_l_3        ;

c_ls_l_5:       moveq   #0,d5           ;
                bra.s   c_ls_l_1        ;

c_lslw:         move.w  d0,d5           ;copy
                tst.w   d5              ;
                beq.s   c_lslw_e        ;if zero -> end
                cmp.w   #8,d5           ;if lower then eight
                blt.s   c_lslw_2        ;jump
                sub.w   #8,d5           ;else
                move.l  18(a6),(a1)+    ;code move.b d0,-(sp) , move.w (sp)+,d0
                tst.w   d5              ;
                beq.s   c_lslw_e        ;

c_lslw_2:       cmp.w   #2,d5           ;is greater then two
                bgt.s   c_lslw_3        ;jump
                move.w  24(a6),(a1)+    ;code add.w d0,d0
                subq.w  #1,d5           ;still one remaining?
                beq.s   c_lslw_e        ;no
                move.w  24(a6),(a1)+    ;
                rts                     ;
c_lslw_3:       lsl.w   #8,d5           ;
                add.w   d5,d5           ;
                or.w    2(a6),d5        ;code lsl.w #n,d0
                move.w  d5,(a1)+        ;
c_lslw_e:       rts

c_scalex_e:     and.w   #15,d1          ;still a word left?
                beq.s   c_scalex_e2     ;no
                bsr     code_scr        ;code last word
c_scalex_e2:    move.w  28(a6),(a1)+    ;
                move.w  #$4e75,(a1)+    ;code rts
                movem.l (sp)+,d0-d7/a2  ;
                rts

                ENDPART

init_shadow:    >PART 'init shadow table'

                lea     xshadow,a0
                lea     x_sh_p,a1
                moveq   #90-1,d7
x_sh_l_1:       move.l  a0,(a1)+

x_sh_l_2:       move.w  (a0)+,d0
                bmi.s   x_sh_l_3
                lsl.w   #5,d0
                move.w  d0,d1
                add.w   d1,d1
                add.w   d1,d1
                add.w   d1,d0
                move.w  d0,-2(a0)
                move.w  (a0)+,d1
                lsl.w   #2,d1
                adda.w  d1,a0
                bra.s   x_sh_l_2
x_sh_l_3:       dbra    d7,x_sh_l_1

                lea     yshadow,a0
                lea     y_sh_p,a1
                moveq   #90-1,d7
y_sh_l_1:       move.l  a0,(a1)+

y_sh_l_2:       move.w  (a0)+,d0
                bmi.s   y_sh_l_3
                lsl.w   #5,d0
                move.w  d0,d1
                add.w   d1,d1
                add.w   d1,d1
                add.w   d1,d0
                move.w  d0,-2(a0)
                move.w  (a0)+,d1
                lsl.w   #2,d1
                adda.w  d1,a0
                bra.s   y_sh_l_2
y_sh_l_3:       dbra    d7,y_sh_l_1
                rts

                ENDPART
draw_hlines:    >PART 'draw hlines'

*a0 pointer to h-line tab
*a1 pointer to screen(corrected)

                lea     bits_l,a5       ;
                lea     bits_r,a6       ;
                moveq   #-1,d4          ;
                move.l  #$0000ffff,d5   ;

next_h:         move.w  (a0)+,d0        ;fetch y-lines
                bmi.s   end_hl
                move.w  (a0)+,d1        ;number of coords
                bra.s   h_coord_l_e     ;

h_coord_l:      move.w  (a0)+,d2        ;fetch x1
                move.w  (a0)+,d3        ;fetch x2

                lea     0(a1,d0.w),a2   ;calc screen offset

                add.w   d2,d2           ;
                add.w   d2,d2           ;
                add.w   d3,d3           ;
                add.w   d3,d3           ;
                move.l  0(a5,d2.w),d2   ;
                move.l  0(a6,d3.w),d3   ;
                adda.w  d2,a2           ;
                sub.w   d2,d3           ;
                lsr.w   #3,d3           ;
                bne.s   draw_w_l_2      ;
                swap    d2              ;
                swap    d3              ;
                and.w   d2,d3           ;
                bra.s   draw_w_l_e_2    ;

draw_w_l_2:     swap    d2              ;

                or.w    d2,(a2)+        ;
                or.w    d2,(a2)+        ;
                addq.l  #2,a2           ;
                or.w    d2,(a2)+        ;

                subq.w  #1,d3           ;
                bra.s   draw_w_l_e      ;
draw_w_l:       move.l  d4,(a2)+        ;
                move.l  d5,(a2)+        ;
draw_w_l_e:     dbra    d3,draw_w_l     ;
                swap    d3
draw_w_l_e_2:
                or.w    d3,(a2)+        ;
                or.w    d3,(a2)+        ;
                addq.l  #2,a2           ;
                or.w    d3,(a2)+        ;

h_coord_l_e:    dbra    d1,h_coord_l    ;
                bra.s   next_h

end_hl:         rts

                ENDPART
pre_bits:       >PART 'create bit tables'

                lea     bits_l,a0
                lea     bits_r,a1
                move.w  #20-1,d0
                moveq   #0,d4
word_l:         moveq   #16-1,d1
                move.w  #$ffff,d2
                move.l  #$ffff8000,d3
bit_l:          move.w  d2,(a0)+
                move.w  d4,(a0)+
                move.w  d3,(a1)+
                move.w  d4,(a1)+
                lsr.w   #1,d2
                lsr.l   #1,d3
                dbra    d1,bit_l
                addq.w  #8,d4
                dbra    d0,word_l
                rts
                ENDPART
draw_xshadow:   >PART 'draw xshadow'

                movem.l d0-a6,-(sp)
                movea.l qscreen1,a1
                lea     50*160(a1),a1
                lea     x_sh_p,a0
                divs    #90,d0
                swap    d0
                add.w   d0,d0
                add.w   d0,d0
                movea.l 0(a0,d0.w),a0
                bsr     draw_hlines
                movem.l (sp)+,d0-a6
                rts

                ENDPART
draw_yshadow:   >PART 'draw yshadaow'

                movem.l d0-a6,-(sp)
                movea.l qscreen1,a1
                lea     49*160(a1),a1
                lea     y_sh_p,a0
                divs    #90,d0
                swap    d0
                add.w   d0,d0
                add.w   d0,d0
                movea.l 0(a0,d0.w),a0
                bsr     draw_hlines
                movem.l (sp)+,d0-a6
                rts

                ENDPART


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; General

wvbl:           >PART
                move.w  d0,-(sp)
                move.l  cube_pal_ptr,cube_pal_ptr2
                move.w  vbl_flag(pc),d0
wwvbl:          cmp.w   vbl_flag(pc),d0
                beq.s   wwvbl
                move.w  (sp)+,d0
                rts
                ENDPART
screen_switch:  >PART
                move.l  d0,-(sp)
                move.l  screen1,d0
                move.l  screen2,screen1
                move.l  d0,screen2
                move.l  screen1,qscreen1
                addi.l  #screen_add,qscreen1
                lsr.w   #8,d0
                move.l  d0,$ffff8200.w
                move.l  (sp)+,d0
                rts
                ENDPART


                DATA

                >PART 'speed tab'

speed_tab:      DC.W 1
                DC.W 2
                DC.W 3
                DC.W 5
                DC.W 6
                DC.W 9
                DC.W 10
                DC.W 15
                DC.W 30
                DC.W 45

                ENDPART
                >PART 'le cube tab'

letab:
;1
                DC.W 6,0
                DC.W 0,0

                DC.W 1,0
                DC.W 0,1

                DC.W 7,0
                DC.W 0,2

                DC.W 3,0
                DC.W 0,3

;2
                DC.W 4,3
                DC.W 1,5

                DC.W 2,0
                DC.W 1,9

                DC.W 5,1
                DC.W 1,8

                DC.W 0,0
                DC.W 1,1
;3
                DC.W 6,2
                DC.W 2,4

                DC.W 3,0
                DC.W 2,10

                DC.W 7,2
                DC.W 2,11

                DC.W 1,0
                DC.W 2,9
;4
                DC.W 4,1
                DC.W 3,6

                DC.W 0,0
                DC.W 3,3

                DC.W 5,3
                DC.W 3,7

                DC.W 2,0
                DC.W 3,10
;5
                DC.W 2,2
                DC.W 6,4

                DC.W 1,1
                DC.W 4,5

                DC.W 0,0
                DC.W 6,0

                DC.W 3,3
                DC.W 4,6
;6
                DC.W 0,0
                DC.W 7,2

                DC.W 1,3
                DC.W 5,8

                DC.W 2,2
                DC.W 7,11

                DC.W 3,1
                DC.W 5,7

;7
                DC.W 2,2
                DC.W 6,4

                DC.W 1,1
                DC.W 4,5

                DC.W 0,0
                DC.W 6,0

                DC.W 3,3
                DC.W 4,6
;8
                DC.W 0,0
                DC.W 7,2

                DC.W 1,3
                DC.W 5,8

                DC.W 2,2
                DC.W 7,11

                DC.W 3,1
                DC.W 5,7


                ENDPART
                >PART 'different pals'

pal_fades:      DC.L cube_fades0
                DC.L cube_fades1
                DC.L cube_fades2
                DC.L cube_fades3
                DC.L cube_fades4
                DC.L cube_fades5
                DC.L cube_fades6
                DC.L cube_fades7
                DC.L cube_fades8
                DC.L cube_fades9
                DC.L cube_fades10
                DC.L cube_fades11

pals:           DC.L pal0
                DC.L pal1
                DC.L pal2
                DC.L pal3
                DC.L pal4
                DC.L pal5
                DC.L pal6
                DC.L pal7
                DC.L pal8
                DC.L pal9
                DC.L pal10
                DC.L pal11

* Crapman/Symbiosis
pal0:           DC.W 0,1,2,$0015,$0103,$0004,$0760,$0237,$0204,$0220,$0126,$0007,$0440,$0347,$0330,$0550

* Crapman/Pajaro
pal1:           DC.W 0,1,2,$0401,$0103,$0502,$0760,$0613,$0204,$0220,$0724,7,$0440,$0735,$0330,$0550
* Crapman/ChipMon
pal2:           DC.W 0,1,2,$0300,$0103,$0510,$0760,$0732,$0204,$0220,$0743,$0007,$0440,$0621,$0330,$0550
* Crapman/Credits
pal3:           DC.W 0,1,2,$0410,$0103,$0520,$0760,$0742,$0204,$0220,$0631,7,$0440,$0753,$0330,$0550

* 3D/Symbiosis
pal4:           DC.W 0,1,2,$0015,$0103,$0004,$0400,$0237,$0204,$0500,$0126,$0707,$0600,$0347,$0300,$0700
* Symbiosis/Pajaro
pal5:           DC.W 0,1,2,$0401,$0103,$0502,$0015,$0613,$0204,$0004,$0724,$0707,$0126,$0735,$0237,$0347
* Symbiosis/Credits
pal6:           DC.W 0,1,2,$0410,$0103,$0520,$0015,$0742,$0204,$0004,$0631,$0707,$0126,$0753,$0237,$0347

* ChipMon/Credits
pal7:           DC.W 0,1,2,$0410,$0103,$0520,$0300,$0742,$0204,$0501,$0631,$0707,$0743,$0753,$0621,$0732
* ChipMon/Pajaro
pal8:           DC.W 0,1,2,$0401,$0103,$0502,$0300,$0613,$0204,$0510,$0724,$0707,$0743,$0735,$0621,$0732
* 3D/Pajaro
pal9:           DC.W 0,1,2,$0401,$0103,$0502,$0400,$0613,$0204,$0500,$0724,$0707,$0600,$0735,$0300,$0700
* 3D/Credits
pal10:          DC.W 0,1,2,$0410,$0103,$0520,$0400,$0742,$0204,$0500,$0631,$0707,$0600,$0753,$0300,$0700
* 3D/ChipMon
pal11:          DC.W 0,1,2,$0300,$0103,$0520,$0400,$0732,$0204,$0500,$0743,$0707,$0600,$0621,$0300,$0700

                ENDPART
                PART 'palette'
new_pal:        DC.W 0
                DS.W 15,$00000777

synergy_pal:    IBYTES 'SYNERGY.PI1',32,2
                ENDPART
                >PART 'graphics'

synergy:        IBYTES 'SYNERGY.PI1',11040,34
cube_pal:       IBYTES 'FACE_1N2.PI1',32,2
control_data:   IBYTES 'CONTROL.PI1',2112,2

                ENDPART
                >PART 'rasters'
rast_table:     IBYTES 'RASTCOL3.BIN'
                ENDPART
                >PART 'convert pal tab'

conv_pal_t:     DC.W 0
                DC.W 1
                DC.W 2
                DC.W 3
                DC.W 6
                DC.W 7
                DC.W 6
                DC.W 7

                ENDPART

scale_c:        >PART 'scale x code'
                rol.l   #8,d0           ;(0)scroll to specified pixel(s)
                lsl.w   #8,d0           ;(2)clear specified pixel(s)
                moveq   #0,d0           ;(4)clear high word
                move.w  (a0)+,d0        ;(6)fetch data
                swap    d0              ;(8)swap data to high/low word
                move.w  d0,d1           ;(10)copy data to buffer
                or.w    d0,d1           ;(12)or data with buffer
                move.w  d1,0(a1)        ;(14)copy data to screen
                move.b  d0,(sp)+        ;(18)fast 8 bit scroll
                move.w  -(sp),d0        ;(20)'               '
                ror.l   #8,d0           ;(22)scroll to specified pixel(s)
                add.w   d0,d0           ;(24)fast scroll
                clr.l   -(sp)           ;(26)clear stack
                addq.l  #2,sp           ;(28)stack adjust
                move.w  (a0)+,0(a1)     ;(30)fast copy
                lea     0(a0),a0        ;(34)next word
                ENDPART
y_sc_siz:       >PART 'yscale pixel size'

                DC.L word2      ;
                DC.L word2      ;
                DC.L word2      ;
                DC.L word2      ;
                DC.L word2      ;
                DC.L word2      ;
                DC.L word2      ;
                DC.L word2      ;

                ENDPART
y_pix_off:      >PART 'yscale pixel jump offset'

scale_y_mid     EQU scale_y_s+128

                DC.B scale_y_0-scale_y_mid
                DC.B scale_y_1-scale_y_mid
                DC.B scale_y_2-scale_y_mid
                DC.B scale_y_3-scale_y_mid
                DC.B scale_y_4-scale_y_mid
                DC.B scale_y_5-scale_y_mid
                DC.B scale_y_6-scale_y_mid
                DC.B scale_y_7-scale_y_mid
                DC.B scale_y_8-scale_y_mid
                DC.B scale_y_9-scale_y_mid
                DC.B scale_y_10-scale_y_mid
                DC.B scale_y_11-scale_y_mid
                DC.B scale_y_12-scale_y_mid
                DC.B scale_y_13-scale_y_mid
                DC.B scale_y_14-scale_y_mid
                DC.B scale_y_15-scale_y_mid

                ENDPART
y_scal_p:       >PART 'scale y pointers'

y_scal_l:       DC.L text_y_l0
                DC.L text_y_r1
                DC.L text_y_r2
                DC.L text_y_l3

y_scal_r:       DC.L text_y_r0
                DC.L text_y_l1
                DC.L text_y_l2
                DC.L text_y_r3

                ENDPART
cube_p:         >PART 'cube pointers'

y_scr_p:        DC.L pic1_y
                DC.L pic2_y
                DC.L pic3_y
                DC.L pic4_y
                DC.L pic5_y
                DC.L pic7_y
                DC.L pic6_y
                DC.L pic8_y

x_scr_p:        DC.L pic1_x_0
                DC.L pic1_x_1
                DC.L pic1_x_2
                DC.L pic1_x_3
                DC.L pic2_x_0
                DC.L pic2_x_1
                DC.L pic2_x_2
                DC.L pic2_x_3
                DC.L pic3_x_0
                DC.L pic3_x_1
                DC.L pic3_x_2
                DC.L pic3_x_3
                DC.L pic4_x_0
                DC.L pic4_x_1
                DC.L pic4_x_2
                DC.L pic4_x_3
                DC.L pic5_x_0
                DC.L pic5_x_1
                DC.L pic5_x_2
                DC.L pic5_x_3
                DC.L pic7_x_0
                DC.L pic7_x_1
                DC.L pic7_x_2
                DC.L pic7_x_3
                DC.L pic6_x_0
                DC.L pic6_x_1
                DC.L pic6_x_2
                DC.L pic6_x_3
                DC.L pic8_x_0
                DC.L pic8_x_1
                DC.L pic8_x_2
                DC.L pic8_x_3

                ENDPART
                PART 'included files'

frames:         IBYTES 'TEXTURE2.TAB'
xsc:            IBYTES 'SCX2.TAB'
xshadow:        IBYTES 'XSHADOW.TAB'
yshadow:        IBYTES 'YSHADOW.TAB'

pic12:          IBYTES 'FACE_1N2.PI1'
pic34:          IBYTES 'FACE_3N4.PI1'
pic56:          IBYTES 'FACE_5N6.PI1'
pic78:          IBYTES 'FACE_7N8.PI1'

                >PART 'palette'
song:           IBYTES 'MEGALEIF.SNG'
                EVEN
replayer:       IBYTES 'CM2_PLAY.BIN'
                EVEN

                ENDPART

                BSS

                >PART 'initialisation'
                DS.B 1024
stack:          DS.L 1
                DS.B 1024
stack2:         DS.L 1
start_bss:
                IFNE system
store_screen:   DS.W 2+1+16
store_mfp:      DS.W 5+8*2
ste_regs:       DS.W 2*2+2
                ENDC

                ENDPART
                >PART 'rasters'
palswitch_ptr:  DS.L 1
numb_rasters:   DS.W 1
cube_pal_ptr:   DS.L 1
cube_pal_ptr2:  DS.L 1

rast_fades:     DS.W 200
rast_fades2:    DS.W 16*200

synpal_fades:   DS.W 16*16
cube_fades0:    DS.W 16*16
cube_fades1:    DS.W 16*16
cube_fades2:    DS.W 16*16
cube_fades3:    DS.W 16*16
cube_fades4:    DS.W 16*16
cube_fades5:    DS.W 16*16
cube_fades6:    DS.W 16*16
cube_fades7:    DS.W 16*16
cube_fades8:    DS.W 16*16
cube_fades9:    DS.W 16*16
cube_fades10:   DS.W 16*16
cube_fades11:   DS.W 16*16

save_space:     DS.B 2000
                ENDPART

                >PART 'bits tables'

bits_l:         DS.L 320
bits_r:         DS.L 320

                ENDPART
                >PART 'shadow pointers'

x_sh_p:         DS.L 90
y_sh_p:         DS.L 90
cubeor:         DS.L 1
cur_speed:      DS.W 1

                ENDPART
                >PART 'xscale lookup'

lookup_16:      DS.B 1000
lookup_s:       DS.B 1000
scale_coord:    DS.B 1000

                ENDPART
                >PART 'x scale block'

rout_dat:       DS.L 16*(max_x_sc-min_x_sc+1)

dest_c:         DS.B 30000

                ENDPART
                >PART 'draw x scale'

x_pix_off:      DS.L 320
frame_nr:       DS.L no_frames

                ENDPART
                >PART 'different pictures'

x_size          EQU (max_x_sc/16)*8*nor_x_sc
y_size          EQU nor_y_sc*nor_y_sc


pic1_y:         DS.B y_size
pic2_y:         DS.B y_size
pic3_y:         DS.B y_size
pic4_y:         DS.B y_size
pic5_y:         DS.B y_size
pic6_y:         DS.B y_size
pic7_y:         DS.B y_size
pic8_y:         DS.B y_size

pic1_x_0:       DS.B x_size
pic2_x_0:       DS.B x_size
pic3_x_0:       DS.B x_size
pic4_x_0:       DS.B x_size
pic5_x_0:       DS.B x_size
pic6_x_0:       DS.B x_size
pic7_x_0:       DS.B x_size
pic8_x_0:       DS.B x_size

pic1_x_1:       DS.B x_size
pic2_x_1:       DS.B x_size
pic3_x_1:       DS.B x_size
pic4_x_1:       DS.B x_size
pic5_x_1:       DS.B x_size
pic6_x_1:       DS.B x_size
pic7_x_1:       DS.B x_size
pic8_x_1:       DS.B x_size

pic1_x_2:       DS.B x_size
pic2_x_2:       DS.B x_size
pic3_x_2:       DS.B x_size
pic4_x_2:       DS.B x_size
pic5_x_2:       DS.B x_size
pic6_x_2:       DS.B x_size
pic7_x_2:       DS.B x_size
pic8_x_2:       DS.B x_size

pic1_x_3:       DS.B x_size
pic2_x_3:       DS.B x_size
pic3_x_3:       DS.B x_size
pic4_x_3:       DS.B x_size
pic5_x_3:       DS.B x_size
pic6_x_3:       DS.B x_size
pic7_x_3:       DS.B x_size
pic8_x_3:       DS.B x_size

x_buf1:         DS.B y_size
x_buf2:         DS.B nor_x_sc*max_x_sc

                ENDPART
                >PART 'y scale'

y_pix_tab:      DS.L 320
y_sc_code:      DS.B 128*(max_y_sc+1)

                ENDPART
                >PART 'y scale block'

y_rout_len      EQU (max_y_sc-min_y_sc+1)

y_rout_dat_1:   DS.L y_rout_len
y_rout_dat_2:   DS.L y_rout_len
y_rout_dat_3:   DS.L y_rout_len
y_rout_dat_4:   DS.L y_rout_len

y_sc_dat_1:     DS.B 15000
y_sc_dat_2:     DS.B 15000
y_sc_dat_3:     DS.B 15000
y_sc_dat_4:     DS.B 15000

                ENDPART
                >PART 'cube data'

cube_dat:       DS.W 6*2
cube_dat_buf:   DS.W 6*2

                ENDPART
                >PART 'screens'
no_pal:         DS.W 16

screen1:        DS.L 1
screen2:        DS.L 1
qscreen1:       DS.L 1

raw_screen:     DS.B screen_size+255
raw_screen2:    DS.B screen_size+255
                ENDPART
end_bss:
end_mainmenu:
                END
