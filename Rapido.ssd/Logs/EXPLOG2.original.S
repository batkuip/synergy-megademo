
                >PART 'constants'

d_fac           EQU 8
period          EQU 2048
no_points       EQU 400
gr              EQU 8192/2
gr2             EQU gr*2
exp_o           EQU (gr+gr2)*4
fac             EQU 5
gr_col          EQU gr/fac
gr_col_o        EQU gr_col*4
x_m             EQU 160
y_m             EQU 100
no_frames       EQU 75

                ENDPART
                PART 'constants'
                PATH 'D:\RAPIDO.SSD\LOGS\BINARY\'
system          EQU 1

                IFNE system
                DEFAULT 1
                OUTPUT 'D:\LOGS.PRG'
                ELSE
                DEFAULT 2
                OUTPUT 'D:\LOGS.SYN'
                ENDC

                ENDPART
                >PART 'base'

                IFNE system
                  bsr.s go_super
                  bsr   clear_bss
                  lea   stack,sp
                  lea   ustack,a0
                  move  a0,usp
                  bsr.s save_regs
                  bsr   clear_regs
                  bsr   flush_keyboard
                  jsr   main
exit2:            bsr   clear_regs
                  bsr   rest_regs
                  bsr   flush_keyboard
                  bra.s go_user

                OPT O-

go_super:         clr.l -(sp)
                  move.w #32,-(sp)
                  trap  #1
                  addq.l #6,sp
                  move.l d0,user_stack+2
                  move  usp,a0
                  move.l a0,ousp
                  rts

go_user:          move  #$2300,sr
                  movea.l ousp,a0
                  move  a0,usp
user_stack:       pea   0
                  move.w #32,-(sp)
                  trap  #1
                  addq.l #6,sp
                  clr.w -(sp)
                  trap  #1

ousp:           DS.L 1
                OPT O+

save_regs:        lea   old_regs,a0
                  lea   $fffffa00.w,a1
                  move.l $ffff8200.w,(a0)+
                  move.b $ffff820a.w,(a0)+
                  move.b $ffff8260.w,(a0)+
                  movem.l $ffff8240.w,d0-d7
                  movem.l d0-d7,(a0)
                  lea   32(a0),a0

                  movep.w $07(a1),d0
                  movep.l $13(a1),d1
                  movep.l $1b(a1),d2
                  move.w d0,(a0)+
                  move.l d1,(a0)+
                  move.l d2,(a0)+
                  move.l $60.w,(a0)+
                  move.l $68.w,(a0)+
                  move.l $70.w,(a0)+
                  move.l $80.w,(a0)+
                  move.l $0110.w,(a0)+
                  move.l $0114.w,(a0)+
                  move.l $0118.w,(a0)+
                  move.l $0120.w,(a0)+
                  move.l $0134.w,(a0)+
                  rts

rest_regs:        lea   old_regs,a0
                  lea   $fffffa00.w,a1
                  stop  #$2300
                  move.l (a0)+,$ffff8200.w
                  move.b (a0)+,$ffff820a.w
                  move.b (a0)+,$ffff8260.w
                  stop  #$2300
                  movem.l (a0)+,d0-d7
                  movem.l d0-d7,$ffff8240.w

                  move  #$2700,sr
                  move.w (a0)+,d0
                  move.l (a0)+,d1
                  move.l (a0)+,d2
                  movep.w d0,$07(a1)
                  movep.l d1,$13(a1)
                  movep.l d2,$1b(a1)
                  move.l (a0)+,$60.w
                  move.l (a0)+,$68.w
                  move.l (a0)+,$70.w
                  move.l (a0)+,$80.w
                  move.l (a0)+,$0110.w
                  move.l (a0)+,$0114.w
                  move.l (a0)+,$0118.w
                  move.l (a0)+,$0120.w
                  move.l (a0)+,$0134.w
                  rts

clear_regs:       lea   $fffffa00.w,a0
                  lea   rte_rout(pc),a1
                  moveq #0,d0

                  movep.w d0,$07(a0)
                  movep.l d0,$13(a0)
                  movep.l d0,$1b(a0)
                  move.b #$40,$17(a0)
                  move.l a1,$60.w
                  move.l a1,$68.w
                  move.l a1,$70.w
                  move.l a1,$80.w
                  move.l a1,$0110.w
                  move.l a1,$0114.w
                  move.l a1,$0118.w
                  move.l a1,$0120.w
                  move.l a1,$0134.w

                  rts
rte_rout:         rte

                ELSE

                  move.l (sp),return_adr

                  lea   stack,sp
                  lea   ustack,a0
                  move  a0,usp
                  bsr.s clear_bss
                  bsr.s flush_keyboard
                  jsr   main
exit2:            move  #$2700,sr
                  movea.l return_adr(pc),a0
                  jmp   (a0)

return_adr:     DS.L 1
                ENDC

clear_bss:        lea   start_bss,a0
                  move.l #end_bss-start_bss-1,d0
                  move.w d0,d1
                  lsr.l #4,d0
                  subq.w #1,d0
                  moveq #0,d2
cbss:             move.l d2,(a0)+
                  move.l d2,(a0)+
                  move.l d2,(a0)+
                  move.l d2,(a0)+
                  dbra  d0,cbss
                  and.w #$0f,d1
                  subq.w #1,d1
cbss2:            move.b d2,(a0)+
                  dbra  d1,cbss2
                  rts

flush_keyboard:   btst  #0,$fffffc00.w
                  beq.s no_flush
                  move.b $fffffc02.w,d0
                  bra.s flush_keyboard
no_flush:         rts

                ENDPART

                >PART 'tekstje'

                DC.B "Hello Hackers Of The World.."
                DC.B "This was coded by RAPIDO of SYNERGY "
                DC.B " The idea is about 2 years old and the code about "
                DC.B " 1 and 1/2 years."
                DC.B " The idea came from BAT and STASH when their math teacher "
                DC.B " told them that in the early days multiplications "
                DC.B " of large number where done with logaritm tables("
                DC.B " Well actually they used rulers..)."
                DC.B " When BAT and STASH entered S.H.Q. they said to me "
                DC.B " Can you do logaritms on the ST? "
                DC.B " I quickly did some accuraty calculations "
                DC.B " and was amazed by the results..."
                DC.B " 14 bits x 14 bits multiplications and 28 bits divisions "
                DC.B " with an error margin of less then 0.00001 "
                DC.B " and not such a big a table."
                DC.B " (Well for my standards anyway)"
                DC.B " The only problem was negative and zero logaritms."
                DC.B " Well, I solved that puzzle after some hard work "
                DC.B " and came up with a multiplication or division in one "
                DC.B " move.l 0(ax,dy.l),dz , thus no cases involved."
                DC.B " Then I thought of a way to exploit this power."
                DC.B " And yes, ofcourse, 3D rotations !!!!"
                DC.B " With (Yes yes, you guessed it already.. ) "
                DC.B " REAL PERSPECTIVE (divisions are easy with the power(^) of LOG(x) too !!"
                DC.B " ,(I mean: you end up with x again !))                    "
                DC.B " Well I know a DSP can do it faster for sure "
                DC.B " but I also know a 60030 is really suited for this "
                DC.B "code (Without the DSP it should be the faster method!)"
                DC.B "                                                      "
                DC.B " This is it for now.... "
                DC.B " Maybe I'll be back (on the FALCON that is!!!) "
                DC.B " Screw you all.... RAP RAP RAP RAPIIIIIIDOOOOHH ! "

                EVEN

                ENDPART

                PATH 'D:\RAPIDO.SSD\LOGS\BINARY\'

frame1:         IBYTES 'OBJ1.BIN'
frame2:         IBYTES 'OBJ2.BIN'
frame3:         IBYTES 'OBJ3.BIN'
frame4:         IBYTES 'OBJ5.BIN'
sin_cos_tab:    IBYTES 'SINCOS.TAB'
logexp:         IBYTES 'LOGEXP.TAB'

htext_tab:      IBYTES 'TEKST.BIN'
                DC.B -1
                EVEN

dessert_p:      IBYTES 'DESSERT.PI1'

                EVEN
tinyfont:       IBYTES 'TINYFONT.BIN'

                EVEN

main:             bsr   init_screen
                  bsr   init_mfp_0
                  bsr   set_dessert
                  lea   dessert_p+2,a1
                  bsr   calc_fade
                  bsr   dessert_up
                  move.w #200-1,d4
wait2:            bsr   wait_vbl
                  dbra  d4,wait2
                  bsr   dessert_down
                  bsr   clear_screens

                  lea   new_pal,a1
                  bsr   calc_fade
                  bsr   init_mfp_1

                  bsr   init_tabs

a1_s:             bsr   fade_down
                  clr.w no_way
                  bsr   clear_screen
                  bsr   c_obj3_anim
                  bsr   clear_pars
                  clr.w no_anim
                  move.w #330,z_co
                  move.w #-50,add_x
                  move.w #31,add_y
                  move.w #9,add_z
                  move.w #1,no_way
                  bsr   fade_up

wait_obj3:        cmpi.b #97,$fffffc02.w
                  beq   end
                  cmpi.b #57,$fffffc02.w
                  bne.s wait_obj3

                  bsr   fade_down
                  clr.w no_way
                  bsr   clear_screen
                  bsr   c_obj1_anim
                  bsr   clear_pars
                  clr.w no_anim
                  move.w #240,z_co
                  move.w #1,add_z
                  move.w #1,no_way
                  bsr   fade_up

wait_obj1:        cmpi.b #97,$fffffc02.w
                  beq   end
                  cmpi.b #57,$fffffc02.w
                  bne.s wait_obj1

                  bsr   fade_down
                  clr.w no_way
                  bsr   clear_screen
                  bsr   c_obj4_anim
                  clr.w no_anim
                  bsr   clear_pars
                  move.w #290,z_co
                  move.w #8192/2,rot_x
                  move.w #40,add_y
                  move.w #1,no_way
                  bsr   fade_up

wait_obj4:        cmpi.b #97,$fffffc02.w
                  beq   end
                  cmpi.b #57,$fffffc02.w
                  bne.s wait_obj4

                  bsr   fade_down
                  clr.w no_way
                  bsr   clear_screen
                  bsr   c_obj2_anim
                  clr.w no_anim
                  bsr   clear_pars
                  move.w #260,z_co
                  move.w #20,add_x
                  move.w #1,no_way
                  bsr   fade_up

wait_obj2:        cmpi.b #97,$fffffc02.w
                  beq   end
                  cmpi.b #57,$fffffc02.w
                  bne.s wait_obj2
                  bra   a1_s

end:              bsr   fade_down
                  bsr   kill_scr
                  rts


swap_screens:   >PART
                  move.l screen1,d0
                  move.l screen2,screen1
                  move.l d0,screen2
                  lsr.w #8,d0
                  move.l d0,$ffff8200.w
                  rts
                ENDPART
init_screen:    >PART

                  move.l #raw_screen1+256,d0
                  move.l #raw_screen2+256,d1
                  clr.b d0
                  clr.b d1
                  move.l d0,screen1
                  move.l d1,screen2
                  lsr.w #8,d1
                  stop  #$2300
                  move.l d1,$ffff8200.w
                  move.b #2,$ffff820a.w
                  clr.b $ffff8260.w
                  stop  #$2300
                  lea   $ffff8240.w,a0
                  moveq #0,d1
                  move.w #16-1,d0
pal_cl:           move.w d1,(a0)+
                  dbra  d0,pal_cl
                  rts
                ENDPART
clear_screen:   >PART
                  movea.l screen1,a0
                  movea.l screen2,a1
                  move.w #195*40-1,d0
                  moveq #0,d1
clear_screen_l:   move.l d1,(a0)+
                  move.l d1,(a1)+
                  dbra  d0,clear_screen_l
                  move.w #5*40-1,d0
clear_screen_l2:  addq.l #4,a0
                  move.l d1,(a0)+
                  addq.l #4,a1
                  move.l d1,(a1)+
                  dbra  d0,clear_screen_l2
                  rts
                ENDPART
clear_screens:  >PART
                  movea.l screen1,a0
                  movea.l screen2,a1
                  move.w #8000-1,d0
                  moveq #0,d1
looop:            move.l d1,(a0)+
                  move.l d1,(a1)+
                  dbra  d0,looop
                  rts
                ENDPART
set_dessert:    >PART
                  lea   dessert_p+34,a0
                  movea.l screen1,a1
                  movea.l screen2,a2
                  move.w #8000-1,d0
looop2:           move.l (a0)+,d1
                  move.l d1,(a1)+
                  move.l d1,(a2)+
                  dbra  d0,looop2
                  rts
                ENDPART
init_mfp_0:     >PART
                  move  #$2700,sr
                  move.l #vbl_rout2,$70.w
                  move.l #trap0_rout,$80.w
                  move  #$2300,sr
                  rts
                ENDPART
init_mfp_1:     >PART
                  move  #$2700,sr
                  ori.b #1,$fffffa07.w
                  ori.b #1,$fffffa13.w
                  bclr  #3,$fffffa17.w
                  clr.b $fffffa1b.w
                  move.l #vbl_rout,$70.w
                  move.l #trap0_rout,$80.w
                  move.l #a_error,$0c.w
                  move  #$2300,sr
                  rts
                ENDPART
vbl_rout:       >PART

                  movem.l d0-a6,-(sp)

                  bsr   fader

                  clr.b $fffffa1b.w
                  move.b #194,$fffffa21.w
                  move.l #pal_switch,$0120.w
                  move.b #8,$fffffa1b.w

                  tst.w no_way
                  beq.s s
                  bsr   do_points

s:                bsr   tiny_scroller

                  bsr   swap_screens
                  addq.w #1,vbl_count
                  movem.l (sp)+,d0-a6
                  rte
                ENDPART
vbl_rout2:      >PART
                  addq.w #1,vbl_count
                  rte
                ENDPART
pal_switch:     >PART
                  clr.b $fffffa1b.w

                  move.w #$0100,$ffff8242.w
                  move.w #$0301,$ffff8244.w
                  move.w #$0503,$ffff8246.w

                  move.w #$0100,$ffff824a.w
                  move.w #$0301,$ffff824c.w
                  move.w #$0503,$ffff824e.w

                  move.w #$0100,$ffff8252.w
                  move.w #$0301,$ffff8254.w
                  move.w #$0503,$ffff8256.w
                  rte

                ENDPART
wait_vbl:       >PART
                  move.w vbl_count(pc),d0
wait_vbl_l:       cmp.w vbl_count(pc),d0
                  beq.s wait_vbl_l
                  rts
                ENDPART
trap0_rout:     >PART
                  move.w #$2300,(sp)
                  rte
                ENDPART

dessert_up:     >PART
                  lea   fade_tab,a1
                  move.w #16-1,d7
dessert_up_l:     bsr   wait_vbl
                  movem.l (a1)+,d0-d6/a0
                  movem.l d0-d6/a0,$ffff8240.w
                  dbra  d7,dessert_up_l
                  rts
                ENDPART
dessert_down:   >PART
                  lea   fade_tab+16*32,a1
                  move.w #16-1,d7
dessert_down_l:   bsr   wait_vbl
                  lea   -32(a1),a1
                  movem.l (a1),d0-d6/a0
                  movem.l d0-d6/a0,$ffff8240.w
                  dbra  d7,dessert_down_l
                  rts
                ENDPART
kill_scr:       >PART
                  bsr   init_mfp_0
                  lea   $ffff8240.w,a0
                  moveq #0,d1
                  move.w #16-1,d0
pal_cl2:          move.w d1,(a0)+
                  dbra  d0,pal_cl2
                  bsr   clear_screens
                  rts
                ENDPART

c_obj1_anim:    >PART 'calc object 1 animation'
                  move.w #no_frames-1,d0 ;
                  move.w #(8192/no_frames),d4
                  move.w #0,d5
                  move.w #(period-1)*4,d6
                  lea   sin_cos_tab,a5
                  lea   frames,a1
c_obj1_anim_l:    move.w #no_points-1,d1
                  lea   frame1,a0       ;frame pointer
                  lea   work,a2         ;work pointer
c_obj1_anim_l2:   move.l (a0)+,(a2)+
                  move.w (a0)+,d2
                  asl.w #4,d2
                  add.w d5,d2
                  and.w d6,d2
                  move.w 0(a5,d2.w),d2
                  muls  #100*8,d2
                  swap  d2
                  move.w d2,(a2)+
                  dbra  d1,c_obj1_anim_l2
                  add.w d4,d5
                  lea   work,a0
                  move.w #no_points-1,d1
                  bsr   conv_frame
                  lea   4*9(a1),a1      ;space matrix
                  dbra  d0,c_obj1_anim_l
                  rts
                ENDPART
c_obj2_anim:    >PART 'calc object 2 animation'
                  move.w #no_frames-1,d0 ;
                  move.w #600,d3
                  move.w d3,d5
                  lsr.w #1,d5
                  move.w #600/no_frames,d4
                  move.w d5,d6
                  lea   frames,a1
c_obj2_anim_l:    move.w #no_points-1,d1
                  lea   frame2,a0       ;frame pointer
                  lea   work,a2         ;work pointer
c_obj2_anim_l2:   move.l (a0)+,(a2)+
                  move.w (a0)+,d2
                  add.w d6,d2
                  cmp.w d3,d2
                  blt.s obj2_c2
                  sub.w d3,d2
obj2_c2:          sub.w d5,d2
                  move.w d2,(a2)+
                  dbra  d1,c_obj2_anim_l2
                  add.w d4,d6
                  lea   work,a0
                  move.w #no_points-1,d1
                  bsr   conv_frame
                  lea   4*9(a1),a1      ;space matrix
                  dbra  d0,c_obj2_anim_l
                  rts
                ENDPART
c_obj3_anim:    >PART 'calc object 3 animation'
                  move.w #no_frames-1,d0 ;
                  move.l #(8192*65536)/no_frames,d3
                  moveq #0,d5
                  move.w #(period-1)*4,d7
                  lea   sin_cos_tab,a5
                  lea   frames,a1
c_obj3_anim_l:    move.w #no_points-1,d1
                  lea   frame3,a0       ;frame pointer
                  lea   work,a2         ;work pointer
c_obj3_anim_l2:   move.l d5,d2          ;
                  swap  d2              ;
                  and.w d7,d2           ;
                  move.w 0(a5,d2.w),d2  ;
                  asr.w #7,d2           ;
                  add.w (a0)+,d2        ;
                  move.w d2,(a2)+       ;
                  move.l (a0)+,(a2)+    ;
                  dbra  d1,c_obj3_anim_l2
                  add.l d3,d5           ;
                  lea   work,a0
                  move.w #no_points-1,d1
                  bsr   conv_frame
                  lea   4*9(a1),a1      ;space matrix
                  dbra  d0,c_obj3_anim_l
                  rts
                ENDPART
c_obj4_anim:    >PART 'calc object 4 animation'
                  move.w #no_frames-1,d0 ;
                  move.l #(8192*65536)/no_frames,d3
                  move.l #(8192*2*65536)/no_frames,d4
                  moveq #0,d5
                  moveq #0,d6
                  move.w #(period-1)*4,d7
                  lea   sin_cos_tab,a5
                  lea   frames,a1
c_obj4_anim_l:    move.w #no_points-1,d1
                  lea   frame4,a0       ;frame pointer
                  lea   work,a2         ;work pointer

c_obj4_anim_l2:   move.l d5,d2          ;
                  swap  d2              ;
                  and.w d7,d2           ;
                  move.w 0(a5,d2.w),d2  ;
                  asr.w #7,d2           ;
                  add.w (a0)+,d2        ;
                  move.w d2,(a2)+       ;
                  move.l d6,d2          ;
                  swap  d2              ;
                  and.w d7,d2           ;
                  move.w 0(a5,d2.w),d2  ;
                  asr.w #8,d2           ;
                  add.w (a0)+,d2        ;
                  move.w d2,(a2)+       ;
                  move.w (a0)+,(a2)+    ;
                  dbra  d1,c_obj4_anim_l2
                  add.l d3,d5           ;
                  add.l d4,d6           ;
                  lea   work,a0
                  move.w #no_points-1,d1
                  bsr   conv_frame
                  lea   4*9(a1),a1      ;space matrix
                  dbra  d0,c_obj4_anim_l
                  rts
                ENDPART

init_tabs:      >PART 'init tables'
                  bsr   s_create_exp
                  bsr   create_code
                  bsr   c_log_col
                  bsr   cr_x_tab
                  bsr   cr_y_tab
                  lea   code_b1,a0
                  lea   code_b2,a1
                  move.w #$4e75,(a0)
                  move.w #$4e75,(a1)
                  move.l a0,code_p1
                  move.l a1,code_p2
                  clr.w frame_c
                  lea   frames+no_points*12,a0
                  move.l a0,cur_matrix
                  rts
                ENDPART
s_create_exp:   >PART 'create super exponent tab'
                  lea   super_exp,a0    ;
                  moveq #0,d1           ;
                  move.w #gr-1,d0       ;1 dummy zero
create_dum_e1:    move.l d1,(a0)+       ;store exp(-oo) -> min*min/pos
                  dbra  d0,create_dum_e1 ;

                  lea   exp,a1          ;
                  move.w #gr2-1,d0      ;1 positive tab
create_pos_e1:    move.l (a1)+,(a0)+    ;store exp(x) -> min*min case
                  dbra  d0,create_pos_e1 ;

                  moveq #0,d1           ;
                  move.w #gr-1,d0       ;1 dummy zero
create_dum_e2:    move.l d1,(a0)+       ;store exp(-oo) ->min*plus/plus
                  dbra  d0,create_dum_e2 ;

                  lea   exp,a1          ;
                  move.w #gr2-1,d0      ;1 negative tab
create_neg_e:     move.l (a1)+,d1       ;
                  neg.l d1              ;
                  move.l d1,(a0)+       ;store -exp(x) -> min*plus case
                  dbra  d0,create_neg_e ;

                  moveq #0,d1           ;
                  move.w #gr-1,d0       ;1 dummy zero
create_dum_e3:    move.l d1,(a0)+       ;store exp(-oo) ->plus*plus/plus
                  dbra  d0,create_dum_e3 ;

                  lea   exp,a1          ;
                  move.w #gr2-1,d0      ;1 positive tab
create_pos_e2:    move.l (a1)+,(a0)+    ;store exp(x) -> plus*plus case
                  dbra  d0,create_pos_e2 ;

                  move.w #gr*2-1,d0     ;3 zero tabs + 4 dummy tabs (5 tabs)
                  moveq #0,d1           ;
create_zero_e:    move.l d1,(a0)+       ;
                  move.l d1,(a0)+       ;store exp(-oo)
                  move.l d1,(a0)+       ;
                  move.l d1,(a0)+       ;
                  move.l d1,(a0)+       ;
                  dbra  d0,create_zero_e ;zero*min,dummy,zero*plus,dummmy
                  move.l d1,(a0)+       ;+1 zero for 0*0 case
                  rts

                ENDPART
s_convert_log:  >PART 'convert to super log'

;x=d0.w
;returns log(x) in d0.l

;Whereas + -> (0) - (1/2)
;        - -> (-1)- (-1/2)
;        0 -> (2)
;                                       ;multiplied by exp_o

                  lea   log,a6          ;pointer to log table
                  tst.w d0              ;
                  beq.s s_convert_l2    ;if zero
                  bmi.s s_convert_l3    ;if minus
                  add.w d0,d0           ;index log table
                  move.w 0(a6,d0.w),d0  ;fetch log(x)
                  ext.l d0              ;
                  rts                   ;
s_convert_l2:     move.l #exp_o*2,d0    ;+zero offset
                  rts                   ;
s_convert_l3:     neg.w d0
                  add.w d0,d0           ;index log table
                  move.w 0(a6,d0.w),d0  ;fetch log(x)
                  ext.l d0              ;
                  add.l #-exp_o,d0      ;+minus offset
                  rts                   ;

                ENDPART
cr_x_tab:       >PART 'create x screen table'
                  lea   screen_tab,a0   ;
                  move.w #4096-(x_m*d_fac)-1,d0 ;
                  move.w #$43e9,d1      ;lea off(a1),a1 -> dummy code
cr_x_tab_l1:      move.w d1,(a0)+       ;
                  addq.l #6,a0          ;
                  dbra  d0,cr_x_tab_l1  ;clip left

                  moveq #(x_m/8)-1,d0   ;
                  moveq #0,d2           ;
cr_x_tab_l2:      bsr.s cr_x_tab_1      ;
                  addq.w #1,d2          ;
                  bsr.s cr_x_tab_1      ;
                  addq.w #7,d2          ;
                  dbra  d0,cr_x_tab_l2  ;create eor.b dx,off(a0)
                  bra.s cr_x_tab_l3_s   ;

cr_x_tab_1:       moveq #8-1,d3         ;
                  move.w #$b128,d4      ;eor.b d0,0(a0)
cr_x_tab_1_l:     moveq #d_fac-1,d5     ;
cr_x_tab_1_l2:    move.w d4,(a0)+       ;
                  move.w d2,(a0)+       ;
                  addq.l #4,a0          ;
                  dbra  d5,cr_x_tab_1_l2 ;
                  add.w #$0200,d4       ;
                  dbra  d3,cr_x_tab_1_l ;
                  rts

cr_x_tab_l3_s:    move.w #4096-(x_m*d_fac)-1,d0 ;clip right
                  move.w #$43e9,d1      ;
cr_x_tab_l3:      move.w d1,(a0)+       ;
                  addq.l #6,a0          ;
                  dbra  d0,cr_x_tab_l3  ;clip left
                  rts

                ENDPART
cr_y_tab:       >PART 'create y screen table'
                  lea   screen_tab+6,a0 ;
                  move.w #4096-(y_m*d_fac)-1,d0 ;
                  move.w #-160,d1       ;
cr_y_tab_l1:      move.w d1,(a0)+       ;
                  addq.l #6,a0          ;
                  dbra  d0,cr_y_tab_l1  ;clip up
                  move.w #y_m*2-1,d0    ;
                  moveq #0,d1           ;
cr_y_tab_l2:      move.w #d_fac-1,d2    ;
cr_y_tab_l2_1:    move.w d1,(a0)+       ;
                  addq.l #6,a0          ;
                  dbra  d2,cr_y_tab_l2_1 ;
                  add.w #160,d1         ;next line
                  dbra  d0,cr_y_tab_l2  ;

                  move.w #4096-(y_m*d_fac)-1,d0 ;
                  move.w #-160,d1       ;
cr_y_tab_l3:      move.w d1,(a0)+       ;
                  addq.l #6,a0          ;
                  dbra  d0,cr_y_tab_l3  ;clip down
                  rts

                ENDPART

fader:          >PART 'fader'
                  move.w fade_c,d0
                  tst.w fade_flag
                  beq.s fader_2
                  cmp.w #15,d0
                  blt.s fader_1
                  move.w #14,d0
fader_1:          addq.w #1,d0
                  bra.s fader_4
fader_2:          tst.w d0
                  bgt.s fader_3
                  move.w #1,d0
fader_3:          subq.w #1,d0
fader_4:          move.w d0,fade_c
                  lsl.w #5,d0
                  lea   fade_tab,a0
                  adda.w d0,a0
                  movem.l (a0),d0-d7
                  movem.l d0-d7,$ffff8240.w
                  rts
                ENDPART
fade_up:        >PART 'fade up'
                  move.w #1,fade_flag
                  rts
                ENDPART
fade_down:      >PART 'fade down'
                  clr.w fade_flag
                  move.w #16-1,d7
fade_down_l:      bsr   wait_vbl
                  dbra  d7,fade_down_l
                  rts
                ENDPART
clear_pars:     >PART 'clear rotation parameters'
                  clr.w rot_x
                  clr.w rot_y
                  clr.w rot_z
                  clr.w add_x
                  clr.w add_y
                  clr.w add_z
                  lea   frames+no_points*12,a0
                  move.l a0,cur_matrix
                  clr.w frame_c
                  lea   code_b1,a0
                  lea   code_b2,a1
                  move.w #$4e75,(a0)
                  move.w #$4e75,(a1)
                  rts
                ENDPART
do_anim:        >PART 'do animations'
                  move.w add_x,d0
                  add.w d0,rot_x
                  move.w add_y,d0
                  add.w d0,rot_y
                  move.w add_z,d0
                  add.w d0,rot_z
                  rts
                ENDPART
do_points:      >PART 'do points'
                  bsr.s draw_points
                  bsr   make_matrix
                  bsr.s calc_points
                  bsr.s draw_points
                  bsr   next_fr
                  bsr   do_anim
                  bsr   swap_p
                  bsr   scan_keys
                  rts
                ENDPART
calc_points:    >PART 'calc points'
                  movea.l cur_matrix,a0
                  pea   calc_points_e
                  move  #$0300,sr
                  move.l sp,t_stack
                  lea   log_col+gr_col_o,sp
                  move.w z_co(pc),d0
                  add.w d0,d0
                  add.w d0,d0
                  adda.w d0,sp
                  lea   screen_tab+32768,a4
                  movea.l code_p1,a6
                  movem.l (a0),d0-d7/a5
                  jmp   calc_code
calc_points_e:    move.w #$4e75,(a6)+
                  rts
                ENDPART
draw_points:    >PART 'draw points'
                  moveq #1,d7
                  moveq #2,d6
                  moveq #4,d5
                  moveq #8,d4
                  moveq #16,d3
                  moveq #32,d2
                  moveq #64,d1
                  moveq #128,d0
                  movea.l screen1,a0
                  movea.l code_p1,a2
                  jmp   (a2)
                  rts
                ENDPART
create_code:    >PART 'create rotate/calc code'
                  move.w #no_points-1,d1
                  lea   calc_code,a1
                  move.w #(no_points-1)*-12,d3
create_code_l1:   lea   s_rot_cal(pc),a0
                  move.w #rot_cal_l-4,d0
                  move.l (a0)+,(a1)+
                  move.w (a0)+,d2
                  add.w d3,d2
                  move.w d2,(a1)+
create_code_l2:   move.w (a0)+,(a1)+
                  dbra  d0,create_code_l2
                  add.w #12,d3
                  dbra  d1,create_code_l1
                  move.l (a0)+,(a1)+
                  move.l (a0)+,(a1)+
                  rts
                ENDPART
rot_calc:       >PART 'rotate/calc point code'
s_rot_cal:        movem.l -12(a0),a1-a3 ;40 ;get log(x),log(y),log(z)
                  move.l 0(a1,d0.l),d0  ;18 z'=m31*x+m32*y+m33*z
                  add.l 0(a2,d1.l),d0   ;20
                  add.l 0(a3,d2.l),d0   ;20
                  swap  d0              ;4
                  add.w d0,d0           ;4
                  add.w d0,d0           ;4
                  move.l 0(sp,d0.w),d0  ;18 find log(z') and color
                  suba.w d0,a1          ;8  if -z,index=1 (z-clipping)->uneven
                  suba.w d0,a2          ;8  divide x,y,z by z'
                  suba.w d0,a3          ;8
wrong:            move.w 2(a1,d3.l),d1  ;14 x'=m11*x/z'+m12*y/z'+m13*z/z'
                  add.w 2(a2,d4.l),d1   ;16
                  add.w 2(a3,d5.l),d1   ;16
                  move.l 0(a4,d1.w),d1  ;18
                  swap  d0              ;4
                  add.w d0,d1           ;4
                  move.w 2(a1,d6.l),d0  ;14 y'=m21*x/z'+m22*y/z'+,23*z/z'
                  add.w 2(a2,d7.l),d0   ;16
                  add.w 2(a3,a5.l),d0   ;16
                  add.w 6(a4,d0.w),d1   ;16
                  move.l d1,(a6)+       ;12
                  movem.l (a0),d0-d1    ;28 restore matrix elements
;                                       ;358 clocks
e_rot_cal:        movea.l t_stack(pc),sp ;
                  trap  #0              ;
                  rts
                ENDPART
c_log_col:      >PART 'create log/col tab'
                  lea   log_col,a1      ;
                  move.w #gr_col-1,d0   ;
                  moveq #1,d1           ;uneven offset -> address error
c_log_col_l1:     move.l d1,(a1)+       ;
                  dbra  d0,c_log_col_l1 ;
                  move.w #gr_col-1,d0   ;
                  lea   log,a0          ;
                  move.w #gr_col/4,d2   ;
c_log_col_l2:     move.w d0,d1          ;
                  ext.l d1              ;
                  divs  d2,d1           ;calc col
                  add.w d1,d1           ;plane offset
                  move.w d1,(a1)+       ;store
                  move.w (a0),(a1)+     ;store log(x)
                  lea   fac*2(a0),a0    ;skip gradient
                  dbra  d0,c_log_col_l2 ;
                  rts
                ENDPART
conv_frame:     >PART 'convert frame'

;a0 pointer to frame
;a1 pointer to destination
;d1 number of points

                  movem.l d0/d7,-(sp)
                  move.l #super_exp+exp_o*2+gr*4,d7
conv_frame_l:     move.w (a0)+,d0
                  bsr   s_convert_log
                  add.l d7,d0
                  move.l d0,(a1)+
                  move.w (a0)+,d0
                  bsr   s_convert_log
                  add.l d7,d0
                  move.l d0,(a1)+
                  move.w (a0)+,d0
                  bsr   s_convert_log
                  add.l d7,d0
                  move.l d0,(a1)+
                  dbra  d1,conv_frame_l
                  movem.l (sp)+,d0/d7
                  rts

                ENDPART
make_matrix:    >PART 'create rotation matrix'

*a6 pointer to parameter block

                  lea   matrix(pc),a0   ;pointer to RECORD(Matrix)
                  lea   sin_cos_tab,a1  ;pointer to third period of sinus
                  move.w rot_z(pc),d0   ;init angles
                  move.w rot_y(pc),d1   ;
                  move.w rot_x(pc),d2   ;
                  move.w #(period-1)*4,d7 ;
                  and.w d7,d0           ;
                  and.w d7,d1           ;
                  and.w d7,d2           ;
                  bsr.s rot_matrix      ;create matrix
                  movea.l cur_matrix,a5 ;
                  lea   4*3(a5),a1
                  moveq #6-1,d7         ;

matrix_conv_l:    move.w (a0)+,d0       ;
                  bpl.s matrix_conv_l_12 ;
                  neg.w d0              ;
                  lsr.w #2,d0           ;
                  neg.w d0              ;
                  bra.s matrix_conv_l_13 ;
matrix_conv_l_12: lsr.w #2,d0           ;
matrix_conv_l_13: bsr   s_convert_log   ;
                  move.l d0,(a1)+       ;
                  dbra  d7,matrix_conv_l ;

                  movea.l a5,a1         ;
                  move.w #3-1,d7        ;
matrix_conv_l2:   move.w (a0)+,d0       ;
                  bpl.s matrix_conv_l_22 ;
                  neg.w d0              ;
                  lsr.w #2,d0           ;
                  neg.w d0              ;
                  bra.s matrix_conv_l_23 ;
matrix_conv_l_22: lsr.w #2,d0           ;
matrix_conv_l_23: bsr   s_convert_log   ;
                  move.l d0,(a1)+       ;
                  dbra  d7,matrix_conv_l2 ;

                  rts

                ENDPART
rot_matrix:     >PART 'fast matrix'

*Calc rotation matrix using no muls.
*a0 points to struc M->{1..9}.w
*a1 points to sinus/cosinus tabel
*d0 angle z
*d1 angle y
*d2 angle x
*Returns (1..9).w matrix elements in struc M->{}.


                  move.w d0,d3          ;4  copy a
                  move.w d0,d4          ;4  '     '
                  add.w d2,d3           ;4  a+c
                  sub.w d2,d4           ;4  a-c
                  and.w d7,d3           ;4
                  and.w d7,d4           ;4
                  move.l 0(a1,d3.w),d5  ;18 sin in high,cosinus in low word
                  move.l 0(a1,d4.w),d6  ;18 '                             '
                  add.w d5,d6           ;4  cos(a+b)+cos(a-b)
                  move.w d6,8(a0)       ;8  store
                  swap  d5              ;4
                  swap  d6              ;4
                  add.w d5,d6           ;4  sin(a+b)+cos(a-b)
                  move.w d6,2(a0)       ;8  store
                  move.w 0(a1,d2.w),d5  ;14 sin(c)
                  add.w d5,d5           ;4  *2
                  neg.w d5              ;4  -
                  move.w d5,14(a0)      ;8  store
                  move.w d1,d3          ;4  copy b
                  move.w d1,d4          ;$  copy b
                  add.w d2,d3           ;4  b+c
                  sub.w d2,d4           ;4  b-c
                  and.w d7,d3           ;4
                  and.w d7,d4           ;4
                  move.l 0(a1,d3.w),d5  ;18 sin in high,cosinus in low word
                  move.l 0(a1,d4.w),d6  ;18 '                             '
                  add.w d5,d6           ;4  cos(b+c)+cos(b-c)
                  move.w d6,16(a0)      ;4  store
                  swap  d5              ;4
                  swap  d6              ;4
                  add.w d5,d6           ;4  sin(b+c)+sin(b-c)
                  move.w d6,12(a0)      ;12 store
                  move.w d0,d3          ;4  copy a
                  add.w d1,d0           ;4  a+b
                  sub.w d1,d3           ;4  a-b
                  move.w d2,d4          ;4  copy c
                  move.w d2,d1          ;4  '    '
                  neg.w d1              ;4  -c
                  move.w d1,d5          ;4  copy -c
                  add.w d0,d1           ;4  a+b-c
                  add.w d0,d2           ;4  a+b+c
                  add.w d3,d4           ;4  a-b+c
                  add.w d3,d5           ;4  a-b-c
                  and.w d7,d0           ;4
                  and.w d7,d1           ;4
                  and.w d7,d2           ;4
                  and.w d7,d3           ;4
                  and.w d7,d4           ;4
                  and.w d7,d5           ;4
                  move.l 0(a1,d0.w),d0  ;18
                  move.l 0(a1,d1.w),d1  ;18
                  move.l 0(a1,d2.w),d2  ;18
                  move.l 0(a1,d3.w),d3  ;18
                  move.l 0(a1,d4.w),d4  ;18
                  move.l 0(a1,d5.w),d5  ;18
                  swap  d0              ;4
                  swap  d3              ;4
                  sub.w d2,d1           ;4
                  sub.w d5,d4           ;4
                  asr.w #1,d1           ;8
                  asr.w #1,d4           ;8
                  sub.w d0,d1           ;4  A
                  sub.w d3,d4           ;4  B
                  move.w d1,d6          ;4  copy
                  add.w d4,d6           ;4  A+B
                  move.w d6,6(a0)       ;8  store
                  sub.w d4,d1           ;4  A-B
                  move.w d1,4(a0)       ;12 store
                  swap  d0              ;4
                  swap  d3              ;4
                  swap  d1              ;4
                  swap  d2              ;4
                  swap  d4              ;4
                  swap  d5              ;4
                  sub.w d2,d1           ;4
                  sub.w d5,d4           ;4
                  asr.w #1,d1           ;8
                  asr.w #1,d4           ;8
                  add.w d3,d4           ;4  D
                  add.w d0,d1           ;4  C
                  move.w d1,d6          ;4  copy
                  add.w d4,d6           ;4  C+D
                  move.w d6,(a0)        ;8 store
                  sub.w d1,d4           ;4  C-D
                  move.w d4,10(a0)      ;12 store
                  rts                   ;16

****************************************;a total of 528

                ENDPART
swap_p:         >PART 'swap pointers'
                  move.l code_p1,d0
                  move.l code_p2,code_p1
                  move.l d0,code_p2
                  rts
                ENDPART
next_fr:        >PART 'next frame'
                  tst.w no_anim
                  bne.s next_fr_e
                  lea   cur_matrix,a0
                  move.w frame_c,d0
                  cmp.w #no_frames-1,d0
                  blt.s next_frame_2
                  clr.w frame_c
                  lea   frames+no_points*12,a1
                  move.l a1,(a0)
                  rts
next_frame_2:     addq.w #1,d0
                  move.w d0,frame_c
                  addi.l #no_points*12+9*4,(a0)
next_fr_e:        rts

                ENDPART
a_error:        >PART 'address error'
                  lea   8(sp),sp
                  addi.l #e_rot_cal-wrong-6,2(sp)
                  rte
                ENDPART
calc_fade:      >PART 'precalc fade'
                  lea   fade_tab,a0
;                  lea   new_pal,a1
                  moveq #16-1,d0
calc_fade_l:      move.w d0,-(sp)
                  moveq #16-1,d1
                  movea.l a0,a2
                  moveq #0,d2
                  move.w (a1)+,d2
                  moveq #15,d7
                  move.l d2,d4
                  and.w d7,d4
                  lsr.w #4,d2
                  move.l d2,d3
                  and.w d7,d3
                  lsr.w #4,d2
                  and.w d7,d2
                  swap  d2
                  swap  d3
                  swap  d4
                  lsr.l #4,d2
                  lsr.l #4,d3
                  lsr.l #4,d4
                  moveq #0,d5
                  moveq #0,d6
                  moveq #0,d7
calc_fade_l2:     add.l d2,d5
                  add.l d3,d6
                  add.l d4,d7
                  swap  d5
                  swap  d6
                  swap  d7
                  move.w d5,d0
                  lsl.w #4,d0
                  or.w  d6,d0
                  lsl.w #4,d0
                  or.w  d7,d0
                  move.w d0,(a2)
                  lea   16*2(a2),a2
                  swap  d5
                  swap  d6
                  swap  d7
                  dbra  d1,calc_fade_l2
                  move.w (sp)+,d0
                  addq.l #2,a0
                  dbra  d0,calc_fade_l
                  rts
                ENDPART
scan_keys:      >PART 'scan f1-f10'
                  move.b $fffffc02.w,d0
                  ext.w d0
                  cmp.w old_key,d0
                  bne.s scan_key2
                  move.w #1,no_old
                  bra.s scan_key3
scan_key2:        clr.w no_old
scan_key3:        move.w d0,old_key
                  sub.w #59,d0
                  bmi.s scan_keys_end
                  cmp.w #9,d0
                  bgt.s scan_keys_end
                  add.w d0,d0
                  add.w d0,d0
                  lea   scan_tab,a0
                  adda.w d0,a0
                  movea.l (a0),a0
                  jsr   (a0)
scan_keys_end:    rts

                ENDPART
tiny_scroller:  >PART
                  subi.w #1,h_buf_count ; width of character
                  bpl.s scroller2
                  movea.l htext_ptr,a0
                  moveq #0,d0
                  move.b (a0)+,d0
                  bpl.s scroller1
                  lea   htext_tab,a0
                  move.b (a0)+,d0
scroller1:        move.l a0,htext_ptr
                  moveq #0,d1
                  move.b d0,d1
                  mulu  #20,d0
                  lea   tinyfont,a0
                  adda.w d0,a0
                  lea   tprop_table,a1
                  add.w d1,d1
                  adda.w d1,a1
                  move.w (a1),h_buf_count

                  lea   tiny_h_buf,a1   ; put new char in shift buffer
                  movem.w (a0)+,d0-d7/a2-a3
                  move.w d0,(a1)
                  move.w d1,4(a1)
                  move.w d2,8(a1)
                  move.w d3,12(a1)
                  move.w d4,16(a1)
                  move.w d5,20(a1)
                  move.w d6,24(a1)
                  move.w d7,28(a1)
                  move.w a2,32(a1)
                  move.w a3,36(a1)

scroller2:        lea   tiny_h_buf,a1
                REPT 5
                  move.l (a1),d0
                  move.l 4(a1),d1
                  rol.l #1,d0
                  rol.l #1,d1
                  move.l d0,(a1)+
                  move.l d1,(a1)+
                ENDR

                  move.w z_buf_count,d0 ; reset double buffer pointers
                  subq.w #1,d0
                  bpl.s syrinx
                  move.w #16*20-1,d0

                  lea   h_list,a0       ; swap buffer pointers
swap_off        SET 0
                REPT 16
                  move.l swap_off+4(a0),swap_off(a0)
swap_off        SET swap_off+8
                ENDR

syrinx:           move.w d0,z_buf_count

                  movea.l list_ptr,a0
                  move.l (a0),d1
                  bpl.s priests
                  lea   h_list,a0
                  move.l (a0),d1
priests:          addq.l #4,(a0)
                  addq.l #8,a0
                  move.l a0,list_ptr
                  lea   tiny_h_buf,a1
                  movea.l d1,a0
                  subq.l #4,a0

y               SET 0
z               SET 2           ; right side of shift buffer
                REPT 5
                  move.w z(a1),y(a0)
                  move.w z(a1),y+20*4(a0)
                  move.w z+4(a1),y+2(a0)
                  move.w z+4(a1),y+20*4+2(a0)
y               SET y+2*20*4    ; 20 columns double buffer 2 planes
z               SET z+8         ; next line of shift buffer
                ENDR
                  movea.l d1,a1

                  movea.l screen1,a0
                  lea   195*160(a0),a0
                  lea   10*160(a0),a2
z               SET 0
scl2scr:        REPT 5
                  movem.l (a1)+,d0-d7/a3-a6
                  move.l d0,z(a0)
                  move.l d1,z+8(a0)
                  move.l d2,z+8*2(a0)
                  move.l d3,z+8*3(a0)
                  move.l d4,z+8*4(a0)
                  move.l d5,z+8*5(a0)
                  move.l d6,z+8*6(a0)
                  move.l d7,z+8*7(a0)
                  move.l a3,z+8*8(a0)
                  move.l a4,z+8*9(a0)
                  move.l a5,z+8*10(a0)
                  move.l a6,z+8*11(a0)
                  movem.l (a1)+,d0-d7
                  move.l d0,z+8*12(a0)
                  move.l d1,z+8*13(a0)
                  move.l d2,z+8*14(a0)
                  move.l d3,z+8*15(a0)
                  move.l d4,z+8*16(a0)
                  move.l d5,z+8*17(a0)
                  move.l d6,z+8*18(a0)
                  move.l d7,z+8*19(a0)
                  lea   20*4(a1),a1     ; skip 20 columns of 2 planes
z               SET z+160
                ENDR
                  rts
                ENDPART
                >PART 'different scan cases'

f1:               addq.w #1,add_x
                  rts
f2:               subq.w #1,add_x
                  rts
f3:               addq.w #1,add_y
                  rts
f4:               subq.w #1,add_y
                  rts
f5:               addq.w #1,add_z
                  rts
f6:               subq.w #1,add_z
                  rts
f7:               clr.w add_x
                  clr.w add_y
                  clr.w add_z
                  rts
f8:               tst.w no_old
                  bne.s f8_1
                  eori.w #1,no_anim
f8_1:             rts
f9:               move.w z_co,d0
                  cmp.w #600,d0
                  bgt.s f9_1
                  addq.w #1,d0
                  move.w d0,z_co
f9_1:             rts
f10:              move.w z_co,d0
                  tst.w d0
                  blt.s f10_1
                  subq.w #1,d0
                  move.w d0,z_co
f10_1:            rts


                ENDPART


                DATA

                >PART 'shit'

t_stack:        DC.L 0

                ENDPART
                >PART 'scroller'

tprop_table:    DS.W 8,4
                DC.W 3
                DS.W 3,4
                DC.W 5,5
                DS.W 5,4
                DC.W 5,4,5,5,4,4,5,4,3
                DS.W 8,4
                DC.W 2,2,3
                DC.W 4,3,3
                DC.W 4,4
                DC.W 4,2,5


list_ptr:       DC.L h_list

h_list:         DC.L h_buf16,h_buf16
                DC.L h_buf15,h_buf15
                DC.L h_buf14,h_buf14
                DC.L h_buf13,h_buf13
                DC.L h_buf12,h_buf12
                DC.L h_buf11,h_buf11
                DC.L h_buf10,h_buf10
                DC.L h_buf9,h_buf9
                DC.L h_buf8,h_buf8
                DC.L h_buf7,h_buf7
                DC.L h_buf6,h_buf6
                DC.L h_buf5,h_buf5
                DC.L h_buf4,h_buf4
                DC.L h_buf3,h_buf3
                DC.L h_buf2,h_buf2
                DC.L h_buf1,h_buf1
                DC.L -1

htext_ptr:      DC.L htext_tab



                ENDPART
                >PART 'screen'


col1            EQU $0212
col2            EQU $0323
col3            EQU $0545
col4            EQU $0767



new_pal:        DC.W 0
                DC.W col1
                DC.W col2
                DC.W col2
                REPT 4
                DC.W col3
                ENDR
                REPT 8
                DC.W col4
                ENDR


                ENDPART
                >PART 'scan tab'
scan_tab:
                DC.L f1
                DC.L f2
                DC.L f3
                DC.L f4
                DC.L f5
                DC.L f6
                DC.L f7
                DC.L f8
                DC.L f9
                DC.L f10

                ENDPART

                >PART 'exp/log data'


log             EQU logexp
exp             EQU logexp+gr2
rot_cal_l       EQU (e_rot_cal-s_rot_cal)/2

                ENDPART

                BSS
                >PART 'init'
old_regs:       DS.L 100

                DS.B 1024*2
stack:          DS.L 1
                DS.B 1024*2
ustack:         DS.L 1
                DS.B 1024

                ENDPART
start_bss:      >PART 'shit'

vbl_count:      DS.W 1

                ENDPART
                >PART 'animation pars'

matrix:         DS.W 9
rot_x:          DS.W 1
rot_y:          DS.W 1
rot_z:          DS.W 1
add_x:          DS.W 1
add_y:          DS.W 1
add_z:          DS.W 1
z_co:           DS.W 1
no_anim:        DS.W 1
no_old:         DS.W 1
old_key:        DS.W 1
cur_matrix:     DS.L 1
frame_c:        DS.W 1
no_way:         DS.W 1

                ENDPART
                >PART 'coordinate tables'

log_frame:      DS.L 3*no_points
log_matrix:     DS.L 9          ;space for matrix
code_b1:        DS.W no_points*2+1
code_b2:        DS.W no_points*2+1
code_p1:        DS.L 1
code_p2:        DS.L 1

                ENDPART
                >PART 'screen'

screen1:        DS.L 1
screen2:        DS.L 1

                DS.B 160        ;space
raw_screen1:    DS.B 32000+256
                DS.B 160        ;space
raw_screen2:    DS.B 32000+256

                ENDPART
                >PART 'exponent/log tables'

super_exp:      DS.L (gr2+gr)*6+gr+1
calc_code:      DS.W rot_cal_l*no_points+4
log_col:        DS.L gr_col*2
screen_tab:     DS.W 32768

                ENDPART
                >PART 'scroller'
h_buf_count:    DS.W 1
z_buf_count:    DS.W 1
tiny_h_buf:     DS.W 2*6*2

h_buf1:         DS.W 2*27*5*2
h_buf2:         DS.W 2*27*5*2
h_buf3:         DS.W 2*27*5*2
h_buf4:         DS.W 2*27*5*2
h_buf5:         DS.W 2*27*5*2
h_buf6:         DS.W 2*27*5*2
h_buf7:         DS.W 2*27*5*2
h_buf8:         DS.W 2*27*5*2
h_buf9:         DS.W 2*27*5*2
h_buf10:        DS.W 2*27*5*2
h_buf11:        DS.W 2*27*5*2
h_buf12:        DS.W 2*27*5*2
h_buf13:        DS.W 2*27*5*2
h_buf14:        DS.W 2*27*5*2
h_buf15:        DS.W 2*27*5*2
h_buf16:        DS.W 2*27*5*2
                ENDPART
                >PART 'work space'

work:           DS.W 3*no_points

                ENDPART
                >PART 'animation frames'

frames:         DS.L no_frames*(3*no_points+9)

                ENDPART
                >PART 'fade tabs'

fade_tab:       DS.W 16*16
fade_c:         DS.W 1
fade_flag:      DS.W 1

                ENDPART
end_bss:
                END
