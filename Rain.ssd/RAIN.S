;------------------------------------------------------------------------------;
;                 Copyright 1993 by Odyssey Creative Design                    ;
;              Creation/Last update : dec 2 1992 - aug 3 1993                  ;
;------------------------------------------------------------------------------;
;     Screen Name : SYMBIOSIS (The harmony between human and computer)         ;
;           Group : Odyssey                                                    ;
;     Description : Guestscreen for Synergy Mega Demo                          ;
;   Configuration : Atari ST/STE or equivalent, 1 Mb (or more) memory          ;
;                   8 MHz (no cache), ST Low-res (320*200*16 colors)           ;
;       Assembler : TurboAss V1.7.6 / Motorola 68000                           ;
;------------------------------------------------------------------------------;
;          Design : Digital Coolness, Vulture                                  ;
;            Code : Vulture                                                    ;
;        Graphics : Digital Coolness                                           ;
;      3D objects : Vulture                                                    ;
;      Soundtrack : Scavenger (Synergy)                                        ;
;------------------------------------------------------------------------------;

                  PATH 'D:\RAIN\'
                  DEFAULT 1
;                  OPT X-,D-,L+,F+,P-,O+,W-

                  TEXT
SYSTEM            EQU 1

                  >PART 'Initialize'
INIT_SYS:
                  move.l  (SP),RETURN_ADDRESS ;save return address
                  move.l  SP,OLDSP        ;save stack pointer
                  lea     STACK,SP        ;point to new stack

                  IFNE SYSTEM
                  pea     0.w
                  move.w  #$20,-(SP)      ;supervisor mode
                  trap    #1
                  addq.l  #6,SP
                  move.l  D0,OLDSSP
                  ENDC

                  bsr     CLEAR_BSS       ;includes cls

                  move.l  #VBL0,$70.w     ;clean vbl
                  move    #$2300,SR
                  IFNE SYSTEM
                  clr.l   $FFFFFA06.w     ;disable MFP interrupts
                  bclr    #3,$FFFFFA17.w  ;End of Interrupt Mode = auto
                  ENDC

                  move.l  #DUMMY_EXCP,D0
                  move.l  D0,$14.w
                  move.l  D0,$20.w
                  move.l  D0,$60.w
                  move.l  D0,$64.w
                  move.l  D0,$68.w
                  move.l  D0,$78.w
                  move.l  D0,$7C.w

FLUSH:            btst    #0,$FFFFFC00.w
                  beq.s   NO_FLUSH
                  move.b  $FFFFFC02.w,D0
                  bra.s   FLUSH
NO_FLUSH:
                  bsr     VSYNC0
                  IFNE SYSTEM
                  clr.b   $FFFF8260.w     ;LOW res
                  move.b  #2,$FFFF820A.w  ;50 Hz
                  ENDC

                  bsr     FIRST_FADE

                  movem.l EMPTY(PC),D0-D7
                  movem.l D0-D7,$FFFF8240.w
                  move.b  #1,USER_TIMERB_LINES
                  move.l  #USER_TIMERB,USER_TIMERB_ADDR

                  bsr     INIT_BASES
                  bsr     INIT_BUFFERS

                  move.l  #KEYBUF,KEYBUF_ADDR
                  move.l  #KEYBOARD,$0118.w
                  move.l  #VBL,$70.w      ;install main VBL
                  move.l  #DUMMY_EXCP,$68.w ;HBL is a dummy now
                  bset    #0,$FFFFFA13.w  ;TIMER B mask = off
                  bset    #0,$FFFFFA07.w  ;enable TIMER B
                  bset    #6,$FFFFFA09.w
                  bset    #6,$FFFFFA15.w

                  ENDPART
                  >PART 'Sequence handler'
SEQUENCE:
                  move.w  SEQ(PC),D0
                  lsl.w   #2,D0           ;*4
                  lea     SEQTAB(PC,D0.w),A0
                  movea.l (A0),A0
                  sf      SEQ_STAT
                  sf      SPACE_SW
                  jsr     (A0)            ;call subroutine
                  addq.b  #1,SEQ+1
                  bra.s   SEQUENCE
SEQ:              DS.W 1
SEQ_STAT:         DS.W 1
SEQ_COUNTER:      DS.W 1
                  ENDPART

;Music [ on], rain [ on], credits picture [off]
; DC.L SEQ7,SEQ6,SEQ4,SEQ2,SEQ8,SEQ3,SEQ5,SEQ9
;Music [off], rain [ on], credits picture [off]
; DC.L SEQ6,SEQ4,SEQ2,SEQ8,SEQ3,SEQ5,SEQ9
;Music [ on], rain [off], credits picture [ on]
; DC.L SEQ10,SEQ7,SEQ6,SEQ4,SEQ8,SEQ3,SEQ5,SEQ9
;Music [off], rain [off], credits picture [ on]
; DC.L SEQ10,SEQ6,SEQ4,SEQ8,SEQ3,SEQ5,SEQ9

SEQTAB:           DC.L SEQ7,SEQ6,SEQ4,SEQ2,SEQ8,SEQ3,SEQ5,SEQ9

SEQ2:             >PART 'Rain interlude'

                  bsr     CALC_TEXT
                  bsr     FILL_RAIN_BUF
                  bsr     PSHIFT_RAIN
                  bsr     CALC_RAINXY
                  bsr     CLS
                  bsr     VSYNC
                  move.b  #1,USER_TIMERB_LINES
                  move.l  #USER_TIMERB,USER_TIMERB_ADDR

                  lea     PALETTE17(PC),A0 ;white to blue
                  move.b  #4,D0
                  bsr     FADE_OUT
                  bsr     FADE_WAIT
                  lea     PALETTE1(PC),A0
                  move.b  #8,D0
                  bsr     FADE_IN

                  move.b  #150,TEXT_ALLDELAY

SEQ2LP1:          bsr     VSYNC
                  bsr     RAIN
                  bsr     TEXT_FADE

                  tst.b   TEXT_ALLDELAY
                  bne.s   SEQ2LP1B
                  bsr     DRAW_TEXT
                  bra.s   SEQ2LP1C

SEQ2LP1B:         subq.b  #1,TEXT_ALLDELAY
SEQ2LP1C:
                  tst.b   SEQ_STAT        ;end of sequence 2?
                  beq.s   SEQ2LP1

                  lea     PALETTE1(PC),A0
                  move.b  #8,D0
                  bsr     FADE_OUT

                  move.w  #6*8,D0
SEQ2LP2:          move.w  D0,-(SP)        ;a little delay
                  bsr     VSYNC
                  bsr     RAIN
                  move.w  (SP)+,D0
                  dbra    D0,SEQ2LP2

                  bsr     CLS

                  rts
                  ENDPART
SEQ3:             >PART '3D objects'

                  addi.l  #8*160,LOGBASE1
                  addi.l  #8*160,LOGBASE2

                  bsr     OBJ_3D_INIT
                  bsr     TEXT_3D_INIT

                  bsr     VSYNC
                  move.w  #$0777,GROUNDCOL_3D
                  move.l  #TIMER_B_3D,USER_TIMERB_ADDR
                  move.b  #99,USER_TIMERB_LINES

                  movem.l PALETTE9(PC),D0-D7
                  movem.l D0-D7,PALETTE

                  move.w  #$0777,D1
                  moveq   #6-1,D0
GROUND_FADEIN:    move.w  D1,GROUNDCOL_3D
                  movem.w D0-D1,-(SP)
                  REPT 3
                  bsr     VSYNC
                  ENDR
                  movem.w (SP)+,D0-D1
                  sub.w   #$0111,D1
                  dbra    D0,GROUND_FADEIN
                  move.w  #$01,GROUNDCOL_3D

SEQ3LP:           bsr     VSYNC
                  bsr     TEXT_3D
                  bsr     OBJ_3D
                  tst.b   OBJ3D_EXIT_FLAG
                  beq.s   SEQ3LP

                  bsr     TEXT_3D_RESTORE

                  move.b  #1,USER_TIMERB_LINES
                  move.l  #USER_TIMERB,USER_TIMERB_ADDR
                  bsr     VSYNC

                  lea     PALETTE19(PC),A0 ;white to black
                  move.b  #3,D0
                  bsr     FADE_OUT
                  bsr     FADE_WAIT

                  movem.l EMPTY(PC),D0-D7
                  movem.l D0-D7,PALETTE

                  subi.l  #8*160,LOGBASE1 ;for clipping the balls
                  subi.l  #8*160,LOGBASE2

                  REPT 3
                  bsr     VSYNC
                  ENDR

                  rts
                  ENDPART
SEQ4:             >PART '3D Flight + title'

                  bsr     CLS
                  bsr     INIT_FLY
                  sf      FLY_DONE

                  bsr     VSYNC
                  move.l  #TIMER_B_FLY,USER_TIMERB_ADDR
                  move.b  #40,USER_TIMERB_LINES

                  lea     PALETTE10(PC),A0
                  move.b  #4,D0
                  bsr     FADE_IN

SEQ4LP1:          bsr     VSYNC
                  bsr     FLY
                  tst.b   FLY_DONE
                  beq.s   SEQ4LP1

                  move.b  #1,USER_TIMERB_LINES
                  move.l  #USER_TIMERB,USER_TIMERB_ADDR
                  lea     PALETTE12(PC),A0
                  move.b  #4,D0
                  bsr     FADE_IN

                  bsr     ODYSSEY_LOGO

                  move.w  #150,D0
SEQ4LP2:          move.w  D0,-(SP)
                  bsr     VSYNC
                  move.w  (SP)+,D0
                  dbra    D0,SEQ4LP2

                  lea     PALETTE12(PC),A0
                  move.b  #4,D0
                  bsr     FADE_OUT
                  bsr     FADE_WAIT
                  bsr     CLS

                  rts
                  ENDPART
SEQ5:             >PART 'Greetings / Credits'

                  move.b  #1,USER_TIMERB_LINES
                  move.l  #USER_TIMERB,USER_TIMERB_ADDR
                  movem.l EMPTY(PC),D0-D7
                  movem.l D0-D7,PALETTE
                  bsr     VSYNC
                  bsr     INIT_CREDITS
                  sf      CREDITS_DONE

SEQ5LP1:          bsr     VSYNC
                  bsr     CREDITS

                  tst.b   CREDITS_DONE
                  beq.s   SEQ5LP1

                  rts
                  ENDPART
SEQ6:             >PART 'Intro'

                  movem.l EMPTY(PC),D0-D7
                  movem.l D0-D7,PALETTE

                  move.w  #175,D0
                  bsr     DELAY

                  lea     RAIN_PIC+141*160,A0
                  move.l  #(99-14/2)*160,D0
                  move.w  #(15*160)/4-1,D1
                  move.w  #2,D2
                  bsr     INTRO_FADELINE

                  lea     RAIN_PIC+156*160,A0
                  move.l  #(99-14/2)*160,D0
                  move.w  #(11*160)/4-1,D1
                  move.w  #48,D2
                  bsr     INTRO_FADELINE

                  lea     RAIN_PIC+167*160,A0
                  move.l  #(99-14/2)*160,D0
                  move.w  #(13*160)/4-1,D1
                  move.w  #35,D2
                  bsr     INTRO_FADELINE

                  move.w  #40,D0
                  bsr     DELAY

                  rts
                  ENDPART
SEQ7:             >PART 'Music'

                  lea     SCAVY_SONG,A0
                  jsr     SCAVY_REPLAYER  ;init music
                  st      MUSIC_SW

                  rts
                  ENDPART
SEQ8:             >PART 'Symbiosis logo'

                  bsr     VSYNC
                  move.b  #1,USER_TIMERB_LINES
                  move.l  #USER_TIMERB,USER_TIMERB_ADDR

                  movem.l FILLED(PC),D0-D7
                  movem.l D0-D7,PALETTE

                  lea     SYMBIOSIS_PIC,A0
                  movea.l LOGBASE1(PC),A1
                  movea.l LOGBASE2(PC),A2
                  lea     4*160(A1),A1
                  lea     4*160(A2),A2

                  move.w  #(196*160)/(11*4)-1,D0
SEQ8_COPYLOGO:    movem.l (A0)+,D1-D7/A3-A6
                  movem.l D1-D7/A3-A6,(A1)
                  movem.l D1-D7/A3-A6,(A2)
                  lea     11*4(A1),A1
                  lea     11*4(A2),A2
                  dbra    D0,SEQ8_COPYLOGO

                  bsr     VSYNC
                  bsr     VSYNC

                  lea     PALETTE16(PC),A0
                  move.b  #3,D0
                  bsr     FADE_IN

                  move.w  #150,D0
                  bsr     DELAY

                  lea     PALETTE16(PC),A0
                  move.b  #3,D0
                  bsr     FADE_OUT
                  bsr     FADE_WAIT
                  bsr     CLS

                  lea     PALETTE17(PC),A0
                  move.b  #3,D0
                  bsr     FADE_OUT
                  bsr     FADE_WAIT

                  move.w  #50,D0
                  bsr     DELAY

                  rts
                  ENDPART
SEQ9:             >PART 'Exit'

                  bra     EXIT

                  ENDPART
SEQ10:            >PART 'Credits picture'

                  movem.l EMPTY(PC),D0-D7
                  movem.l D0-D7,PALETTE

                  lea     CRED_PIC+34,A0
                  movea.l LOGBASE1(PC),A1
                  movea.l LOGBASE2(PC),A2

                  move.w  #32000/4-1,D0
SEQ10_COPY:       move.l  (A0),(A1)+
                  move.l  (A0)+,(A2)+
                  dbra    D0,SEQ10_COPY

                  bsr     VSYNC
                  movem.l CRED_PIC+2,D0-D7
                  movem.l D0-D7,PALETTE

                  move.w  #175,D0
                  bsr     DELAY

                  bsr     CLS

                  rts
                  ENDPART

SEQL:             >PART 'Loop'
                  st      SEQ+1
                  rts
                  ENDPART

* Sequence 2 - Rain

                  >PART 'Raindrops/dots'
RAIN:
                  tst.b   SCR_SWAP
                  bne.s   SWAP_BUFFERS2

                  move.l  BUFBASE1(PC),BUFBASE
                  move.l  BUFBASE2(PC),OLDBUFBASE
                  bra.s   SWAP_BUFFERSX
SWAP_BUFFERS2:
                  move.l  BUFBASE2(PC),BUFBASE
                  move.l  BUFBASE1(PC),OLDBUFBASE
SWAP_BUFFERSX:

RAINDROPS         EQU 55
RAINDOTS          EQU 55

                  movea.l BUFBASE(PC),A3
RAIN1:            cmpi.b  #-1,(A3)        ;* ERASE RAIN-DROP
                  beq.s   RAIN2
                  movea.l (A3)+,A1
                  movea.l (A3)+,A2

                  moveq   #6-1,D1
RAIN_ERASE:       sf      (A1)            ;clear plane 0
                  sf      (A2)
                  sf      2(A1)           ;clear plane 1
                  sf      2(A2)
                  lea     160(A1),A1
                  lea     160(A2),A2
                  dbra    D1,RAIN_ERASE
                  sf      (A1)            ;clear plane 0
                  sf      (A2)
                  sf      2(A1)           ;clear plane 1
                  sf      2(A2)

                  bra.s   RAIN1

RAIN2:            addq.l  #8,A3
RAIN2B:           cmpi.b  #-1,(A3)        ;* ERASE RAIN-DOT
                  beq.s   RAIN3
                  movea.l (A3)+,A1
                  movea.l (A3)+,A2

                  sf      2(A1)           ;clear plane 1
                  sf      2(A2)

                  bra.s   RAIN2B
RAIN3:

* DRAW RAIN-DROP
                  movea.l BUFBASE(PC),A3
                  lea     RAIN_XY,A5
                  move.w  #RAINDROPS-1,D3

RAIN_DROP:        movea.l (A5),A4
                  cmpi.b  #-$80,(A4)      ;end of table?
                  bne.s   RAIN_DROP2
                  move.l  4(A5),(A5)
                  movea.l (A5),A4

RAIN_DROP2:       addq.l  #8,(A5)
                  addq.l  #8,A5

                  move.l  (A4),D0         ;d0=x
                  move.l  4(A4),D1        ;d1=y
                  move.w  D3,D4
                  lsl.w   #3,D4           ;*8
                  add.w   D4,D0

                  cmp.w   #311,D0         ;<0?
                  blt     RAIN_DROP3
                  cmp.w   #311*2,D0       ;>311?
                  bgt.s   RAIN_DROP3

                  sub.w   #311,D0

                  lea     RAIN_SPRITES,A0
                  movea.l LOGBASE,A1
                  lea     -3*160(A1),A1
                  mulu    #160,D1
                  adda.l  D1,A1
                  movea.l A1,A2
                  lsl.w   #6,D0           ;*64
                  adda.l  D0,A0

                  adda.l  (A0)+,A1        ;screen index1
                  adda.l  (A0)+,A2        ;screen index2
                  move.l  A1,(A3)+        ;save coordinates
                  move.l  A2,(A3)+

                  moveq   #6-1,D1         ;7 lines
RAIN_DROP_DRAW:   move.b  (A0)+,D0
                  move.b  (A0)+,D2
                  and.b   D0,(A1)         ;mask plane 0
                  and.b   D2,(A2)
                  and.b   D0,2(A1)        ;mask plane 1
                  and.b   D2,2(A2)

                  move.b  (A0)+,D0        ;sprite plane 0
                  or.b    D0,(A1)
                  move.b  (A0)+,D0
                  or.b    D0,(A2)
                  move.b  (A0)+,D0        ;sprite plane 1
                  or.b    D0,2(A1)
                  move.b  (A0)+,D0
                  or.b    D0,2(A2)

                  lea     160(A1),A1
                  lea     160(A2),A2
                  dbra    D1,RAIN_DROP_DRAW

                  move.b  (A0)+,D0        ;mask plane 0
                  move.b  (A0)+,D2
                  and.b   D0,(A1)
                  and.b   D2,(A2)
                  and.b   D0,2(A1)        ;mask plane 1
                  and.b   D2,2(A2)

                  move.b  (A0)+,D0        ;sprite plane 0
                  or.b    D0,(A1)
                  move.b  (A0)+,D0
                  or.b    D0,(A2)
                  move.b  (A0)+,D0        ;sprite plane 1
                  or.b    D0,2(A1)
                  move.b  (A0),D0
                  or.b    D0,2(A2)
RAIN_DROP3:
                  dbra    D3,RAIN_DROP
                  st      (A3)
                  addq.l  #8,A3

* DRAW RAIN-DOT
                  move.w  #RAINDOTS-1,D3

RAIN_DOT:         movea.l (A5),A4
                  cmpi.b  #-$80,(A4)      ;end of table?
                  bne.s   RAIN_DOT2
                  move.l  4(A5),(A5)
                  movea.l (A5),A4

RAIN_DOT2:        addq.l  #8,(A5)
                  addq.l  #8,A5

                  move.l  (A4),D0         ;d0=x
                  move.l  4(A4),D1        ;d1=y
                  move.w  D3,D4
                  lsl.w   #3,D4           ;*8
                  add.w   D4,D0

                  cmp.w   #311,D0         ;<0?
                  blt.s   RAIN_DOT3
                  cmp.w   #311*2,D0       ;>311?
                  bgt.s   RAIN_DOT3

                  sub.w   #311,D0

                  lea     RAIN_SPRITES,A0
                  movea.l LOGBASE,A1
                  lea     -3*160(A1),A1
                  mulu    #160,D1
                  adda.l  D1,A1
                  movea.l A1,A2
                  lsl.w   #6,D0           ;*64
                  adda.l  D0,A0

                  adda.l  (A0)+,A1        ;screen index1
                  adda.l  (A0)+,A2        ;screen index2
                  move.l  A1,(A3)+        ;save coordinates
                  move.l  A2,(A3)+
                  addq.l  #2,A0

RAIN_DOT_DRAW:    move.b  (A0),D0         ;sprite plane 1
                  or.b    D0,2(A1)
                  move.b  1(A0),D0
                  or.b    D0,2(A2)
RAIN_DOT3:
                  dbra    D3,RAIN_DOT
                  st      (A3)

                  rts
                  ENDPART
                  >PART 'Prepare rain_buf'
FILL_RAIN_BUF:
                  move.l  #RAIN_XY,RAIN_XY

                  lea     RAIN_SPRITES,A0
                  moveq   #0,D0
                  moveq   #20-1,D1        ;20 times
FILL_RAIN_LOOP:   moveq   #8-1,D2
FILL_RAIN_LP2:    move.l  D0,(A0)
                  move.l  D0,4(A0)
                  addq.l  #1,4(A0)
                  lea     64(A0),A0
                  dbra    D2,FILL_RAIN_LP2
                  moveq   #8-1,D2
FILL_RAIN_LP3:    move.l  D0,(A0)
                  addq.l  #1,(A0)
                  move.l  D0,4(A0)
                  addq.l  #8,4(A0)
                  lea     64(A0),A0
                  dbra    D2,FILL_RAIN_LP3
                  addq.l  #8,D0
                  dbra    D1,FILL_RAIN_LOOP

                  move.l  #TEXT_NUMBER1,TEXT_NUMBER

                  rts
                  ENDPART
                  >PART 'Preshift rain'
PSHIFT_RAIN:
                  lea     RAIN_PIC(PC),A0
                  lea     RAIN_SPRITES+8,A1

                  moveq   #8-1,D1         ;preshift 8 times
PS_RAIN_LOOP:
;copy shifted sprite
                  moveq   #7-1,D0         ;7 lines
PS_RAIN_COPY:
ADDIT             SET 0
                  REPT 40
                  move.w  (A0),D2
                  or.w    2(A0),D2
                  not.w   D2
                  move.w  D2,ADDIT(A1)
                  move.l  (A0),ADDIT+2(A1) ;sprite
ADDIT             SET ADDIT+64*8
                  ENDR
                  lea     160(A0),A0
                  addq.l  #6,A1
                  dbra    D0,PS_RAIN_COPY

                  lea     -7*160(A0),A0
                  lea     64-7*6(A1),A1
;shift sprite
                  moveq   #7-1,D0         ;7 lines
PS_RAIN_SHIFT:
                  lsr.w   (A0)
                  lsr.w   2(A0)
                  lea     160(A0),A0
                  dbra    D0,PS_RAIN_SHIFT
                  lea     -7*160(A0),A0
                  dbra    D1,PS_RAIN_LOOP

                  rts
                  ENDPART
                  >PART 'Calc raindrop coordinates'
CALC_RAINXY:
;calculate random Y-offsets for raindrops
                  lea     RANDOMI(PC),A1
                  lea     RANDOM8,A0      ;y-offsets for raindrops
                  moveq   #80-1,D0
                  moveq   #22,D1          ;init
CALC_RND1:        move.w  (A1)+,D2
                  tst.w   D2
                  bne.s   CALC_RND1B
                  lea     RANDOMI(PC),A1
                  move.w  (A1)+,D2
CALC_RND1B:       eor.w   D2,D1
                  add.w   #124,D1
                  sub.w   D0,D1
                  and.w   #$7F,D1         ;mod 64
                  move.w  D1,D2
                  lsl.w   #3,D2           ;*8
                  move.w  D2,(A0)+
                  dbra    D0,CALC_RND1

*CALC DROP-PATH
                  lea     RAIN_DROP_XY,A0

                  moveq   #2-1,D3
CALC_RAINXY_LP0:  move.l  #331,D0
                  moveq   #0,D1
                  move.w  #(212/8)-1,D2
CALC_RAINXY_LP1:  move.l  D0,(A0)+
                  move.l  D1,(A0)+
                  subq.l  #7,D0
                  addq.l  #8,D1
                  dbra    D2,CALC_RAINXY_LP1

                  move.l  #321,D0
                  moveq   #0,D1
                  move.w  #(212/7)-1,D2
CALC_RAINXY_LP2:  move.l  D0,(A0)+
                  move.l  D1,(A0)+
                  subq.l  #6,D0
                  addq.l  #7,D1
                  dbra    D2,CALC_RAINXY_LP2

                  move.l  #311,D0
                  moveq   #0,D1
                  move.w  #(212/6)-1,D2
CALC_RAINXY_LP3:  move.l  D0,(A0)+
                  move.l  D1,(A0)+
                  subq.l  #5,D0
                  addq.l  #6,D1
                  dbra    D2,CALC_RAINXY_LP3

                  dbra    D3,CALC_RAINXY_LP0
                  move.b  #-$80,(A0)

* CALC DOT-PATH
                  lea     RAIN_DOT_XY,A0

                  moveq   #4-1,D3
CALC_RAINXY_LP4:  move.l  #331,D0
                  moveq   #0,D1
                  move.w  #(212/5)-1,D2
CALC_RAINXY_LP5:  move.l  D0,(A0)+
                  move.l  D1,(A0)+
                  subq.l  #4,D0
                  addq.l  #5,D1
                  dbra    D2,CALC_RAINXY_LP5

                  move.l  #321,D0
                  moveq   #0,D1
                  move.w  #(212/4)-1,D2
CALC_RAINXY_LP6:  move.l  D0,(A0)+
                  move.l  D1,(A0)+
                  subq.l  #3,D0
                  addq.l  #4,D1
                  dbra    D2,CALC_RAINXY_LP6

                  move.l  #311,D0
                  moveq   #0,D1
                  move.w  #(212/3)-1,D2
CALC_RAINXY_LP7:  move.l  D0,(A0)+
                  move.l  D1,(A0)+
                  subq.l  #2,D0
                  addq.l  #3,D1
                  dbra    D2,CALC_RAINXY_LP7

                  dbra    D3,CALC_RAINXY_LP4

                  move.b  #-$80,(A0)

                  lea     RAIN_DROP_XY,A0
                  lea     RAIN_XY,A1
                  moveq   #RAINDROPS-1,D0
                  moveq   #0,D1
                  lea     RANDOM8,A2
FILL_RAINXY:      move.l  A0,(A1)         ;fill drop-pointer buffer
                  move.l  A0,4(A1)
                  add.l   D1,(A1)
                  addq.l  #8,A1
                  move.w  (A2)+,D1
                  dbra    D0,FILL_RAINXY

                  lea     RAIN_DOT_XY,A0
                  moveq   #RAINDOTS-1,D0
                  moveq   #0,D1
                  lea     RANDOM8,A2
FILL_RAINXY2:     move.l  A0,(A1)         ;fill dot-pointer buffer
                  move.l  A0,4(A1)
                  add.l   D1,(A1)
                  addq.l  #8,A1
                  move.w  (A2)+,D1
                  dbra    D0,FILL_RAINXY2

                  movea.l BUFBASE1(PC),A0
                  movea.l BUFBASE2(PC),A1
                  move.l  #-1,(A0)
                  move.l  #-1,(A1)
                  move.l  #-1,4(A0)
                  move.l  #-1,4(A1)
                  move.l  #-1,8(A0)
                  move.l  #-1,8(A1)
                  move.l  #-1,12(A0)
                  move.l  #-1,12(A1)

                  rts
                  ENDPART

                  >PART 'Handle and draw text'
DRAW_TEXT:
                  move.w  TEXT_SEQ,D0
                  lea     TEXT_SEQTAB(PC),A0
                  movea.l 0(A0,D0.w),A0
                  jsr     (A0)            ;call subroutine

                  tst.b   TEXT_DRAW_SW    ;drawing enabled?
                  beq     TEXT_DRAWX      ;no
                  tst.b   TEXT_DRAW_ONOFF ;drawing enabled?
                  beq     TEXT_DRAWX      ;no

                  lea     RAIN_GBUF,A0
                  adda.l  TEXT_OFFSET,A0
                  movea.l LOGBASE,A1
                  movea.l TEXT_YADDR,A2
                  adda.l  (A2),A1

                  moveq   #9-1,D0
TEXT_DRAW2:       REPT 16
                  move.l  (A0)+,D1
                  or.l    D1,(A1)+
                  move.l  (A0)+,D1
                  or.l    D1,(A1)+
                  ENDR
                  lea     8*4(A1),A1
                  dbra    D0,TEXT_DRAW2
TEXT_DRAWX:
                  rts
TEXT_SEQTAB:      DC.L TEXT_FADE_IN,TEXT_FADE_WAIT,TEXT_DELAY,TEXT_FADE_OUT,TEXT_FADE_WAIT,TEXT_ERASE,TEXT_NEXT

                  ENDPART
                  >PART 'Pre-draw text'
CALC_TEXT:
                  lea     TEXT1(PC),A2
                  move.l  TEXT_NUMBER1(PC),TEXT_NUMBER
                  move.l  #TEXT1_YTAB,TEXT_YADDR
                  lea     RAIN_PIC+7*160(PC),A0
                  lea     RAIN_GBUF,A1
                  lea     FNT_16X8_TAB(PC),A4

CALC_TEXT_LP1:    move.b  (A2)+,D0
                  bne.s   CALC_TEXT_LP1B
                  tst.b   (A2)            ;end of all text? (DC.B 0,0)
                  beq.s   CALC_TEXT_XIT
                  bra.s   CALC_TEXT_LP1X

CALC_TEXT_LP1B:   lea     FNT_16X8_CHAR(PC),A3
CALC_TEXT_LP2:    cmp.b   (A3)+,D0
                  bne.s   CALC_TEXT_LP2
                  move.l  A3,D0
                  sub.l   #FNT_16X8_CHAR+1,D0

                  lsl.w   #2,D0           ;*4
                  move.l  A0,D2           ;store A0
                  adda.l  0(A4,D0.w),A0

                  moveq   #9-1,D3
CALC_TEXT_LP3:    move.l  (A0),(A1)
                  move.l  4(A0),4(A1)
                  lea     160(A0),A0
                  lea     128(A1),A1
                  dbra    D3,CALC_TEXT_LP3

                  lea     -128*9+8(A1),A1
                  movea.l D2,A0           ;restore A0

                  bra.s   CALC_TEXT_LP1
CALC_TEXT_LP1X:   lea     -8*16+9*128(A1),A1
                  bra.s   CALC_TEXT_LP1
CALC_TEXT_XIT:
                  clr.l   TEXT_OFFSET
                  sf      TEXT_CLR_CNT
                  clr.l   TEXT_FADE_ADDR
                  clr.w   TEXT_SEQ
                  st      TEXT_DRAW_SW
                  st      TEXT_DRAW_ONOFF

                  rts
                  ENDPART
                  >PART 'Fade text'
TEXT_FADE:
                  tst.l   TEXT_FADE_ADDR
                  beq.s   TEXT_FADEX

                  eori.b  #1,TEXT_FADE_DELAY
                  beq.s   TEXT_FADEX

                  movea.l TEXT_FADE_ADDR,A0
                  movem.l (A0),D0-D3
                  movem.l D0-D3,PALETTE+8
                  addi.l  #8*2,TEXT_FADE_ADDR
                  move.l  TEXT_FADE_END,D0
                  cmp.l   TEXT_FADE_ADDR,D0
                  bgt.s   TEXT_FADEX
                  clr.l   TEXT_FADE_ADDR
TEXT_FADEX:
                  movem.l EMPTY(PC),D0-A6
                  rts
                  ENDPART
;Text sequence routines
                  >PART 'Erase text'
TEXT_ERASE:
                  movea.l LOGBASE,A1
                  movea.l TEXT_YADDR,A2
                  adda.l  (A2),A1

                  moveq   #9-1,D0
TEXT_ERASE2:      REPT 32
                  clr.l   (A1)+
                  ENDR
                  lea     8*4(A1),A1
                  dbra    D0,TEXT_ERASE2

                  subq.b  #1,TEXT_CLR_CNT
                  bne.s   TEXT_ERASEX

                  addq.w  #4,TEXT_SEQ     ;next sequence
                  addi.l  #128*9,TEXT_OFFSET
                  addq.l  #4,TEXT_YADDR

TEXT_ERASE3:      move.l  TEXT_NUMBER,D1
                  cmpi.l  #12*128*9,TEXT_OFFSET
                  blt.s   TEXT_ERASEX     ;!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
                  st      SEQ_STAT
                  sf      TEXT_DRAW_ONOFF

TEXT_ERASEX:      sf      TEXT_DRAW_SW    ;disable textdrawing

                  rts
                  ENDPART
                  >PART 'Fade in text'
TEXT_FADE_IN:
                  sf      TEXT_FADE_DELAY
                  move.l  #TEXTFADE_IN,TEXT_FADE_ADDR
                  move.l  #TEXTFADE_IN+15*8*2,TEXT_FADE_END
                  addq.w  #4,TEXT_SEQ     ;next sequence

                  rts
                  ENDPART
                  >PART 'Fade out text'
TEXT_FADE_OUT:
                  sf      TEXT_FADE_DELAY
                  move.l  #TEXTFADE_OUT,TEXT_FADE_ADDR
                  move.l  #TEXTFADE_OUT+14*8*2,TEXT_FADE_END
                  addq.w  #4,TEXT_SEQ     ;next sequence

                  rts
                  ENDPART
                  >PART 'Wait untill fading has ended'
TEXT_FADE_WAIT:
                  tst.l   TEXT_FADE_ADDR  ;wait untill fading has stopped
                  bne.s   TEXT_FADE_WAITX
                  addq.w  #4,TEXT_SEQ     ;next sequence
                  move.b  #2,TEXT_CLR_CNT
TEXT_FADE_WAITX:
                  rts
                  ENDPART
                  >PART 'Delay text'
TEXT_DELAY:
                  subq.b  #1,TEXT_CNT
                  bne.s   TEXT_DELAYX
                  move.b  TEXT_CNT+1(PC),TEXT_CNT
                  addq.w  #4,TEXT_SEQ     ;next sequence
TEXT_DELAYX:
                  rts
                  ENDPART
                  >PART 'Next text'
TEXT_NEXT:
                  clr.w   TEXT_SEQ
                  st      TEXT_DRAW_SW    ;enable textdrawing

                  rts
                  ENDPART

* Sequence 3 - 3D objects

                  >PART 'Swap buffers'
OBJ_3D:
* Swap buffers
                  move.l  COORDBUF_ADDR_3D,D0
                  move.l  COORDBUF_OADDR_3D,COORDBUF_ADDR_3D
                  move.l  D0,COORDBUF_OADDR_3D

                  ENDPART
                  >PART 'Handle script'

                  movea.l SCRIPT3D_ADDR,A1

                  sf      SCRIPT3D_NEXTVBL
                  lea     SCRIPT3D_ROUT,A0
OBJ_3D_SCRIPT_LP: move.w  (A1)+,D0
                  movea.l 0(A0,D0.w),A2
                  jsr     (A2)
                  tst.b   SCRIPT3D_NEXTVBL
                  beq.s   OBJ_3D_SCRIPT_LP
                  move.l  A1,SCRIPT3D_ADDR

                  ENDPART
                  >PART 'Handle paths'
* handle x-path
                  movea.l SCRIPT3D_PATHX,A0
                  cmpa.l  #0,A0
                  beq.s   OBJ_3D_PATHX_X
                  cmpi.b  #$7F,(A0)       ;end?
                  bne.s   OBJ_3D_PATHX2

                  cmpi.b  #$80,1(A0)      ;stop?
                  beq.s   OBJ_3D_PATHX1
                  move.l  SCRIPT3D_PATHXST,SCRIPT3D_PATHX
                  movea.l SCRIPT3D_PATHX,A0
                  bra.s   OBJ_3D_PATHX2
OBJ_3D_PATHX1:    clr.l   SCRIPT3D_PATHX
                  bra.s   OBJ_3D_PATHX_X
OBJ_3D_PATHX2:
                  move.w  (A0)+,D0
                  add.w   D0,XOFFSET
                  move.l  A0,SCRIPT3D_PATHX
OBJ_3D_PATHX_X:
* handle y-path
                  movea.l SCRIPT3D_PATHY,A0
                  cmpa.l  #0,A0
                  beq.s   OBJ_3D_PATHY_X
                  cmpi.b  #$7F,(A0)       ;end?
                  bne.s   OBJ_3D_PATHY2

                  cmpi.b  #$80,1(A0)      ;stop?
                  beq.s   OBJ_3D_PATHY1
                  move.l  SCRIPT3D_PATHYST,SCRIPT3D_PATHY
                  movea.l SCRIPT3D_PATHY,A0
                  bra.s   OBJ_3D_PATHY2
OBJ_3D_PATHY1:    clr.l   SCRIPT3D_PATHY
                  bra.s   OBJ_3D_PATHY_X
OBJ_3D_PATHY2:
                  move.w  (A0)+,D0
                  add.w   D0,YOFFSET
                  move.l  A0,SCRIPT3D_PATHY
OBJ_3D_PATHY_X:
* handle z-path
                  movea.l SCRIPT3D_PATHZ,A0
                  cmpa.l  #0,A0
                  beq.s   OBJ_3D_PATHZ_X
                  cmpi.b  #$7F,(A0)       ;end?
                  bne.s   OBJ_3D_PATHZ2

                  cmpi.b  #$80,1(A0)      ;stop?
                  beq.s   OBJ_3D_PATHZ1
                  move.l  SCRIPT3D_PATHZST,SCRIPT3D_PATHZ
                  movea.l SCRIPT3D_PATHZ,A0
                  bra.s   OBJ_3D_PATHZ2
OBJ_3D_PATHZ1:    clr.l   SCRIPT3D_PATHZ
                  bra.s   OBJ_3D_PATHZ_X
OBJ_3D_PATHZ2:
                  move.w  (A0)+,D0
                  add.w   D0,ZOFFSET
                  move.l  A0,SCRIPT3D_PATHZ
OBJ_3D_PATHZ_X:
                  ENDPART
                  >PART 'Clear old object'

                  movea.l COORDBUF_ADDR_3D,A2

OBJ_3D_LP2:       move.l  (A2)+,D0        ;clear old balls
                  beq.s   OBJ_3D_LP2B
                  movea.l D0,A3
                  tst.w   (A2)+           ;bit 0-7 or bit 8-15
                  beq.s   OBJ_3D_CLR8

ADDIT             SET 0
                  REPT 8
                  clr.l   ADDIT(A3)
ADDIT             SET ADDIT+160
                  ENDR

                  bra.s   OBJ_3D_LP2

OBJ_3D_CLR8:
ADDIT             SET 0
                  REPT 8
                  clr.l   ADDIT(A3)
                  clr.l   ADDIT+8(A3)
ADDIT             SET ADDIT+160
                  ENDR

                  bra.s   OBJ_3D_LP2
OBJ_3D_LP2B:
                  ENDPART
                  >PART 'Calculate rotate multiplies'

                  lea     COSTAB,A4
                  lea     SINTAB,A5
                  move.w  XROTDEG(PC),D0
                  move.w  YROTDEG(PC),D1
                  move.w  ZROTDEG(PC),D2

                  move.w  0(A4,D2.w),-(SP) ;rotate z
                  move.w  0(A5,D2.w),-(SP)
                  move.w  0(A4,D1.w),-(SP) ;rotate y
                  move.w  0(A5,D1.w),-(SP)
                  move.w  0(A4,D0.w),-(SP) ;rotate x
                  move.w  0(A5,D0.w),-(SP)

                  ENDPART
                  >PART 'Prepare for loop'

                  movea.l OBJ3D_ADDR(PC),A0
                  movea.l COORDBUF_ADDR_3D,A2
                  movea.l LOGBASE,A3
                  lea     -8*160(A3),A3
                  lea     MULU_160_TAB,A5
                  lea     BALL8SHIFTS,A6
                  movem.l EMPTY(PC),D0-D5 ;clear registers

                  ENDPART
                  >PART 'Get coordinates'
OBJ_3D_BALL_LOOP:
*GET COORDINATES
                  cmpi.b  #$7F,(A0)
                  beq     OBJ_3D_LP2X
                  move.w  (A0)+,D0        ;x3
                  move.w  (A0)+,D1        ;y3
                  move.w  (A0)+,D2        ;z3

                  ENDPART
                  >PART 'Rotate object'
* rotate x
                  tst.w   XROTDEG         ;rotate?
                  beq.s   DONT_ROTX

                  move.w  (SP),D7         ;sin
                  move.w  2(SP),D6        ;cos
;y
                  move.w  D1,D5           ;a=y
                  move.w  D2,D3           ;b=z
                  muls    D6,D5           ;a=y*cos(a)
                  muls    D7,D3           ;b=z*sin(a)
                  add.w   D5,D3           ;y.=a+b = y*cos(a)+z*sin(a)
;z
                  move.w  D2,D4           ;a=z
                  move.w  D1,D5           ;b=y
                  muls    D6,D4           ;a=z*cos(a)
                  muls    D7,D5           ;b=y*sin(a)
                  sub.w   D5,D4           ;z.=a-b = z*cos(a)-y*sin(a)

                  asr.w   #7,D3
                  asr.w   #7,D4
                  move.w  D3,D1           ;y
                  move.w  D4,D2           ;z
DONT_ROTX:
* rotate y
                  tst.w   YROTDEG         ;rotate?
                  beq.s   DONT_ROTY

                  move.w  4(SP),D7        ;sin
                  move.w  6(SP),D6        ;cos
;x
                  move.w  D0,D3           ;a=x
                  move.w  D2,D5           ;b=z
                  muls    D6,D3           ;a=x*cos(a)
                  muls    D7,D5           ;b=z*sin(a)
                  sub.w   D5,D3           ;x.=a-b = x*cos(a)-z*sin(a)
;z
                  move.w  D2,D4           ;a=z
                  move.w  D0,D5           ;b=x
                  muls    D6,D4           ;a=z*cos(a)
                  muls    D7,D5           ;b=x*sin(a)
                  add.w   D5,D4           ;z.=z+b = z*cos(a)+x*sin(a)

                  asr.w   #7,D3
                  asr.w   #7,D4
                  move.w  D3,D0           ;x
                  move.w  D4,D2           ;z
DONT_ROTY:
* rotate z
                  tst.w   ZROTDEG         ;rotate?
                  beq.s   DONT_ROTZ

                  move.w  8(SP),D7        ;sin
                  move.w  10(SP),D6       ;cos
;x
                  move.w  D0,D5           ;a=x
                  move.w  D1,D3           ;b=y
                  muls    D6,D5           ;a=x*cos(a)
                  muls    D7,D3           ;b=y*sin(a)
                  add.w   D5,D3           ;x.=a+b = x*cos(a)+y*sin(a)
;y
                  move.w  D1,D4           ;a=y
                  move.w  D0,D5           ;b=x
                  muls    D6,D4           ;a=y*cos(a)
                  muls    D7,D5           ;b=x*sin(a)
                  sub.w   D4,D5           ;y.=a-b = y*cos(a)-x*sin(a)

                  asr.w   #7,D3
                  asr.w   #7,D5
                  move.w  D3,D0           ;x
                  move.w  D5,D1           ;y

DONT_ROTZ:
                  ENDPART
                  >PART 'Optimize object'
* mirror object
                  tst.b   MIRROR3D+1      ;mirror?
                  beq.s   MIRROR_OBJ3DX

                  movem.w D0-D2,-(SP)
                  negx.w  D0
                  negx.w  D1
                  negx.w  D2
                  bsr.s   DRAW_3DOBJECT
                  movem.w (SP)+,D0-D2

MIRROR_OBJ3DX:    bsr.s   DRAW_3DOBJECT
                  bra     OBJ_3D_BALL_LOOP

OBJ_3D_LP2X:      clr.l   (A2)

                  cmpi.b  #$80,1(A0)      ;next frame? (animation only)
                  bne.s   OBJ_3D_NO_NEXTF
                  addq.l  #2,A0
                  move.l  A0,OBJ3D_ADDR
                  lea     12(SP),SP
                  rts

OBJ_3D_NO_NEXTF:  move.l  OBJ3D_ADDRST(PC),OBJ3D_ADDR
OBJ_3D_NO_NF_X:
                  lea     12(SP),SP

                  rts
                  ENDPART
                  >PART 'Draw object'
DRAW_3DOBJECT:
* move object
                  add.w   XOFFSET(PC),D0
                  add.w   YOFFSET(PC),D1
                  add.w   ZOFFSET(PC),D2
* convert 3D to 2D
;x
                  muls    #ZV,D0          ;x2=x*zv
                  divs    D2,D0           ;x2=x*zv/z
;y
                  muls    #ZV,D1          ;y2=y*zv
                  divs    D2,D1           ;y2=y*zv/z

* centre coordinates
                  add.w   #159-12,D0      ;centre x
                  add.w   #99-4+8,D1      ;centre y

* clip within screen
                  tst.w   D0              ;xmin
                  blt.s   OBJ3D_DRAWX
                  tst.w   D1              ;ymin
                  blt.s   OBJ3D_DRAWX
                  cmp.w   #319-8,D0       ;xmax
                  bgt.s   OBJ3D_DRAWX
                  cmp.w   #199+8,D1       ;ymax
                  bgt.s   OBJ3D_DRAWX

                  and.l   #$FFFF,D0       ;clean up D0

                  move.w  D0,D3           ;save x
                  lsr.w   #1,D0
                  and.b   #$F8,D0         ;x-screen offset

                  add.w   D1,D1           ;*2
                  add.w   0(A5,D1.w),D0   ;mulu 160
                  lea     0(A3,D0.l),A1
                  move.l  A1,(A2)+        ;save address

                  sf      D2              ;ball size (offset)

                  btst    #3,D3           ;bit 0-7 or 8-15?
                  bne.s   OBJ3D_DRAW_8

                  move.w  #-1,(A2)+       ;bit 0-7

                  and.w   #$07,D3         ;mod 8
                  lsl.b   #5,D3           ;*16
                  add.w   D3,D2
                  lea     0(A6,D2.w),A4

                  move.l  (A4)+,D4
                  or.l    D4,(A1)
ADDIT             SET 160
                  REPT 8-2
                  move.l  (A4)+,D4
                  or.l    D4,ADDIT(A1)
ADDIT             SET ADDIT+160
                  ENDR
                  move.l  (A4),D4
                  or.l    D4,ADDIT(A1)

OBJ3D_DRAWX:      rts

OBJ3D_DRAW_8:     clr.w   (A2)+           ;bit 8-15

                  and.w   #$07,D3         ;mod 8
                  lsl.b   #5,D3           ;*16
                  add.w   D3,D2
                  lea     0(A6,D2.w),A4

ADDIT             SET 0
                  REPT 8-1
                  move.b  (A4)+,D3
                  or.b    D3,ADDIT+1(A1)
                  move.b  (A4)+,D3
                  or.b    D3,ADDIT+8(A1)
                  move.b  (A4)+,D3
                  or.b    D3,ADDIT+3(A1)
                  move.b  (A4)+,D3
                  or.b    D3,ADDIT+10(A1)
ADDIT             SET ADDIT+160
                  ENDR
                  move.b  (A4)+,D3
                  or.b    D3,ADDIT+1(A1)
                  move.b  (A4)+,D3
                  or.b    D3,ADDIT+8(A1)
                  move.b  (A4)+,D3
                  or.b    D3,ADDIT+3(A1)
                  move.b  (A4),D3
                  or.b    D3,ADDIT+10(A1)

                  rts
                  ENDPART
                  >PART 'PC-relative variables'

XOFFSET:          DS.W 1
YOFFSET:          DS.W 1
ZOFFSET:          DS.W 1
XROTDEG:          DS.W 1
YROTDEG:          DS.W 1
ZROTDEG:          DS.W 1
MIRROR3D:         DS.W 1
OBJ3D_ADDR:       DS.L 1
OBJ3D_ADDRST:     DS.L 1
OBJ3D_EXIT_FLAG:  DS.W 1

                  ENDPART
                  >PART 'Init'
OBJ_3D_INIT:
ZV                EQU -250        ;z-vanish point

                  clr.l   XOFFSET         ;+yoffset
                  clr.l   ZOFFSET         ;+xrotdeg
                  clr.l   YROTDEG         ;+zrotdeg

;* preshift balls
                  lea     RAIN_PIC+41*160(PC),A0
                  lea     BALL8SHIFTS,A1

                  move.w  #256-1,D3       ;256 sizes
CALC3D_SHIFT_SZ:  moveq   #8-1,D0         ;8 shifts
CALC3D_SHIFT:     moveq   #8-1,D1         ;copy 8 lines
CALC3D_COPY:      move.l  (A0),(A1)+
                  lea     160(A0),A0
                  dbra    D1,CALC3D_COPY
                  lea     -8*160(A0),A0

                  moveq   #8-1,D1         ;shift 8 lines
CALC3D_SHIFT2:    move.w  (A0),D2
                  lsr.w   #1,D2
                  move.w  D2,(A0)
                  move.w  2(A0),D2
                  lsr.w   #1,D2
                  move.w  D2,2(A0)
                  lea     160(A0),A0
                  dbra    D1,CALC3D_SHIFT2

                  lea     -8*160(A0),A0
                  dbra    D0,CALC3D_SHIFT

                  cmpa.l  #RAIN_PIC+41*160+12*8,A0 ;ball 13?
                  blt.s   CALC3D_SHIFT2X
                  lea     RAIN_PIC+41*160+12*8(PC),A0

                  moveq   #8-1,D1         ;unshift 8 lines
CALC3D_UNSHIFT:   move.b  1(A0),(A0)
                  sf      1(A0)
                  move.b  3(A0),2(A0)
                  sf      3(A0)
                  lea     160(A0),A0
                  dbra    D1,CALC3D_UNSHIFT
                  lea     -8*160-8(A0),A0

CALC3D_SHIFT2X:   addq.l  #8,A0
CALC3D_SHIFT2X2:  dbra    D3,CALC3D_SHIFT_SZ

                  lea     COORDBUF_3D1,A0
                  lea     COORDBUF_3D2,A1
                  clr.l   (A0)
                  clr.l   (A1)
                  move.l  #COORDBUF_3D1,COORDBUF_ADDR_3D
                  move.l  #COORDBUF_3D2,COORDBUF_OADDR_3D
                  move.l  #SCRIPT_3D,SCRIPT3D_ADDR
                  clr.l   SCRIPT3D_PATHX
                  clr.l   SCRIPT3D_PATHY
                  clr.l   SCRIPT3D_PATHZ
                  sf      OBJ3D_EXIT_FLAG

                  bsr     CLS

                  rts
                  ENDPART
;3D commands
                  >PART 'Select object'
R3D_OBJECT:
                  move.l  (A1),OBJ3D_ADDRST
                  move.l  (A1)+,OBJ3D_ADDR
                  st      TEXT3D_FLAG     ;3D-text synchronisation flag

                  rts
                  ENDPART
                  >PART 'Set x/y/z'
;set x
R3D_SETX:         move.w  (A1)+,XOFFSET
                  rts
;set y
R3D_SETY:         move.w  (A1)+,YOFFSET
                  rts
;set z
R3D_SETZ:         move.w  (A1)+,ZOFFSET
                  rts
                  ENDPART
                  >PART 'Move x/y/z'
;move x
R3D_MOVEX:        move.w  (A1)+,D0
                  add.w   D0,XOFFSET
                  rts
;move y
R3D_MOVEY:        move.w  (A1)+,D0
                  add.w   D0,YOFFSET
                  rts
;move z
R3D_MOVEZ:        move.w  (A1)+,D0
                  add.w   D0,ZOFFSET
                  rts
                  ENDPART
                  >PART 'Set x/y/z rotation'
;set x rotation
R3D_SETROTX:      move.w  (A1)+,XROTDEG
                  rts
;set y rotation
R3D_SETROTY:      move.w  (A1)+,YROTDEG
                  rts
;set z rotation
R3D_SETROTZ:      move.w  (A1)+,ZROTDEG
                  rts
                  ENDPART
                  >PART 'Add x/y/z rotation'
;add x rotation
R3D_ROTX:         move.w  (A1)+,D0
                  add.w   D0,XROTDEG
                  cmpi.w  #40*360,XROTDEG
                  blt.s   R3D_ROTXX
                  subi.w  #40*360-2,XROTDEG
R3D_ROTXX:        tst.w   XROTDEG
                  bge.s   R3D_ROTXX2
                  addi.w  #40*360-2,XROTDEG
R3D_ROTXX2:
                  rts
;add y rotation
R3D_ROTY:         move.w  (A1)+,D0
                  add.w   D0,YROTDEG
                  cmpi.w  #40*360,YROTDEG
                  blt.s   R3D_ROTYX
                  subi.w  #40*360-2,YROTDEG
R3D_ROTYX:        tst.w   YROTDEG
                  bge.s   R3D_ROTYX2
                  addi.w  #40*360-2,YROTDEG
R3D_ROTYX2:
                  rts
;add z rotation
R3D_ROTZ:         move.w  (A1)+,D0
                  add.w   D0,ZROTDEG
                  cmpi.w  #40*360,ZROTDEG
                  blt.s   R3D_ROTZX
                  subi.w  #40*360-2,ZROTDEG
R3D_ROTZX:        tst.w   ZROTDEG
                  bge.s   R3D_ROTZX2
                  addi.w  #40*360-2,ZROTDEG
R3D_ROTZX2:
                  rts
                  ENDPART
                  >PART 'Set ball color'
R3D_COLOR:
                  move.l  (A1)+,PALETTE+2
                  move.w  (A1)+,PALETTE+6

                  rts
                  ENDPART
                  >PART 'Loop start/end'
;loop start
R3D_REPEAT:       move.w  (A1)+,SCRIPT3D_REPEAT
                  move.l  A1,SCRIPT3D_LPADDR

                  rts
;loop end
R3D_ENDREP:       subq.w  #1,SCRIPT3D_REPEAT
                  bgt.s   R3D_ENDREPX
                  bra.s   R3D_ENDREPX2
R3D_ENDREPX:      movea.l SCRIPT3D_LPADDR,A1
R3D_ENDREPX2:     st      SCRIPT3D_NEXTVBL

                  rts
                  ENDPART
                  >PART 'Start/Restart position'
R3D_START:
                  move.l  A1,SCRIPT3D_START
                  rts
R3D_RESTART:
                  move.l  SCRIPT3D_START,SCRIPT3D_ADDR
                  movea.l SCRIPT3D_START,A1

                  rts
                  ENDPART
                  >PART 'Synchronize'
R3D_SYNC:
                  st      SCRIPT3D_NEXTVBL

                  rts
                  ENDPART
                  >PART 'Select x/y/z-path'
;select x-path
R3D_PATHX:        move.l  (A1),SCRIPT3D_PATHX
                  move.l  (A1)+,SCRIPT3D_PATHXST

                  rts
;select y-path
R3D_PATHY:        move.l  (A1),SCRIPT3D_PATHY
                  move.l  (A1)+,SCRIPT3D_PATHYST

                  rts
;select z-path
R3D_PATHZ:        move.l  (A1),SCRIPT3D_PATHZ
                  move.l  (A1)+,SCRIPT3D_PATHZST

                  rts
                  ENDPART
                  >PART 'Ignore x/y/z-path'
;ignore x-path
R3D_PATHXOFF:     clr.l   SCRIPT3D_PATHX
                  rts
;ignore y-path
R3D_PATHYOFF:     clr.l   SCRIPT3D_PATHY
                  rts
;ignore z-path
R3D_PATHZOFF:     clr.l   SCRIPT3D_PATHZ
                  rts
                  ENDPART
                  >PART 'Mirror x,y,z-axis'
R3D_MIRROR_ON:
                  st      MIRROR3D+1
                  rts

R3D_MIRROR_OFF:   sf      MIRROR3D+1
                  rts
                  ENDPART
                  >PART '3D Timers'
;timer B 1
TIMER_B_3D:       sf      $FFFFFA1B.w
                  move.l  #TIMER_B2,$0120.w
                  move.b  #100,$FFFFFA21.w
                  move.b  #8,$FFFFFA1B.w

                  move.b  $FFFFFA21.w,WAIT_LINE+3
WAIT_LINE:        cmpi.b  #0,$FFFFFA21.w
                  beq.s   WAIT_LINE
                  move.w  GROUNDCOL_3D,$FFFF8240.w

                  rte
                  ENDPART
;Text
                  >PART '3D-screen text'
TEXT_3D:
                  tst.b   TEXT3D_FLAG
                  beq     TEXT_3D_X

TEXT_3D_GO:       tst.b   TEXT3D_DELAYSW
                  beq.s   TEXT_3D_A

TEXT_3D_SW:       subq.w  #1,TEXT3D_DELAY
                  tst.w   TEXT3D_DELAY
                  bgt     TEXT_3D_X
                  sf      TEXT3D_DELAYSW
                  clr.w   TEXT3D_DELAY
                  andi.b  #$FC,TEXT3D_X+1
                  addq.l  #2,TEXT3D_ADDR
                  rts

TEXT_3D_A:        tst.w   TEXT3D_DELAY    ;delay?
                  beq.s   TEXT_3D_B
                  btst    #0,TEXT3D_X+1
                  bne.s   TEXT_3D_B
                  st      TEXT3D_DELAYSW
                  bra     TEXT_3D_X
TEXT_3D_B:
                  movea.l TEXT3D_ADDR,A0
                  move.b  (A0),D0
                  bne.s   TEXT_3D_CODE    ;end?

                  move.l  #TEXT3D,TEXT3D_ADDR
                  sf      TEXT3D_X+1

                  bra.s   TEXT_3D_GO

;special codes:
TEXT_3D_CODE:     cmp.b   #'',D0         ;new line?
                  bne.s   TEXT_3D_CODE2
                  sf      TEXT3D_X+1
                  addq.l  #1,TEXT3D_ADDR
                  bra     TEXT_3D

TEXT_3D_CODE2:    cmp.b   #'	',D0         ;delay?
                  bne.s   TEXT_3D_CODE3
                  move.b  1(A0),D0
                  ext.w   D0
                  move.w  D0,TEXT3D_DELAY
                  bra     TEXT_3D

TEXT_3D_CODE3:    cmp.b   #'
',D0         ;wait for next 3d object?
                  bne.s   TEXT_3D_CODE4
                  sf      TEXT3D_FLAG
                  addq.l  #1,TEXT3D_ADDR
                  bra     TEXT_3D_X

TEXT_3D_CODE4:    cmp.b   #'',D0         ;exit 3D part?
                  bne.s   TEXT_3D_FIND
                  st      OBJ3D_EXIT_FLAG
                  bra     TEXT_3D_X

;find character in table
TEXT_3D_FIND:     lea     FNT_8X8_CHAR(PC),A1
TEXT_3D_FIND_LP:  cmp.b   (A1)+,D0
                  bne.s   TEXT_3D_FIND_LP
                  suba.l  #FNT_8X8_CHAR+1,A1
                  move.w  A1,D0
                  lsl.w   #2,D0           ;*4
                  lea     FNT_8X8_TAB(PC),A2
                  movea.l 0(A2,D0.w),A2

                  movea.l LOGBASE,A3
                  adda.l  #4,A3

                  move.w  TEXT3D_X,D0
                  btst    #0,D0
                  beq.s   TEXT_3D_1

                  addq.l  #1,TEXT3D_ADDR

TEXT_3D_1:        addq.b  #1,TEXT3D_X+1
                  btst    #1,D0
                  beq.s   TEXT_3D_2
                  addq.l  #1,A3
TEXT_3D_2:        and.b   #$FC,D0
                  add.w   D0,D0           ;*2
                  ext.l   D0
                  adda.l  D0,A3
                  lea     190*160(A3),A3

ADDIT             SET 0
                  REPT 8
                  move.b  ADDIT(A2),ADDIT(A3)
                  move.b  ADDIT+2(A2),ADDIT+2(A3)
ADDIT             SET ADDIT+160
                  ENDR

TEXT_3D_X:
                  rts
                  ENDPART
                  >PART 'Init text'
TEXT_3D_INIT:
                  lea     FNT_8X8_TAB(PC),A0
                  move.l  #FNT_8X8_TAB_B,D0
                  sub.l   A0,D0
                  lsr.w   #2,D0           ;/4
                  subq.w  #1,D0
                  move.l  #RAIN_PIC+25*160,D1

TEXT_3D_OFFS:     add.l   D1,(A0)+
                  dbra    D0,TEXT_3D_OFFS

                  lea     FNT_8X8_TAB_B(PC),A0
                  move.l  #FNT_8X8_CHAR,D0
                  sub.l   A0,D0
                  lsr.w   #2,D0           ;/4
                  subq.w  #1,D0
                  move.l  #RAIN_PIC+33*160,D1

TEXT_3D_OFFS2:    add.l   D1,(A0)+
                  dbra    D0,TEXT_3D_OFFS2

                  move.l  #TEXT3D,TEXT3D_ADDR
                  clr.w   TEXT3D_X
                  sf      TEXT3D_DELAY

                  rts
                  ENDPART
                  >PART 'Restore text'
TEXT_3D_RESTORE:
                  lea     FNT_8X8_TAB(PC),A0
                  move.l  #FNT_8X8_TAB_B,D0
                  sub.l   A0,D0
                  lsr.w   #2,D0           ;/4
                  subq.w  #1,D0
                  move.l  #RAIN_PIC+25*160,D1

TEXT_3D_OFFSR:    sub.l   D1,(A0)+
                  dbra    D0,TEXT_3D_OFFSR

                  lea     FNT_8X8_TAB_B(PC),A0
                  move.l  #FNT_8X8_CHAR,D0
                  sub.l   A0,D0
                  lsr.w   #2,D0           ;/4
                  subq.w  #1,D0
                  move.l  #RAIN_PIC+33*160,D1

TEXT_3D_OFFSR2:   sub.l   D1,(A0)+
                  dbra    D0,TEXT_3D_OFFSR2

                  rts
                  ENDPART

* Sequence 4 - 3D flight + title

                  >PART 'Erase old rocks'
FLY:
* Swap buffers
                  move.l  COORDBUF_ADDR_3D,D0
                  move.l  COORDBUF_OADDR_3D,COORDBUF_ADDR_3D
                  move.l  D0,COORDBUF_OADDR_3D

                  movea.l COORDBUF_ADDR_3D,A0
CLEAR_ROCKS_LP:   move.l  (A0)+,D1
                  beq     CLEAR_ROCKS_X
                  movea.l D1,A1

ADDIT             SET 0
                  REPT 13
                  clr.l   ADDIT(A1)
                  clr.w   ADDIT+4(A1)
                  clr.l   ADDIT+8(A1)
                  clr.w   ADDIT+12(A1)
ADDIT             SET ADDIT+160
                  ENDR
                  bra     CLEAR_ROCKS_LP
CLEAR_ROCKS_X:
                  ENDPART
                  >PART 'Erase old dots'

CLEAR_DOTS_LP:    move.l  (A0)+,D1
                  beq.s   CLEAR_DOTS_X
                  movea.l D1,A1
                  clr.w   (A1)
                  bra.s   CLEAR_DOTS_LP
CLEAR_DOTS_X:
                  ENDPART
                  >PART 'Draw rocks'

                  lea     ROCK_COORD,A0
                  movea.l LOGBASE,A1
                  movea.l COORDBUF_ADDR_3D,A2
                  lea     MULU_160_TAB,A3
                  lea     ROCK16SHIFTS,A4
                  move.w  ROCK_SPEED,D7

FLY_DRAW_ROCKS:
                  move.l  #$F000,D6

                  moveq   #ROCKS-1,D3
FLY_GET_COORD:    move.w  (A0)+,D0        ;x
                  addq.l  #2,A0

                  move.w  #ROCK_Y,D1      ;y

                  sub.w   D7,(A0)         ;z, rock_speed
                  move.w  (A0)+,D2        ;z
                  cmp.w   #40,D2
                  bgt.s   FLY_GET_COORD_OK

                  add.w   #850,D2         ;z=most far away
                  move.w  D2,-2(A0)

                  add.w   #21,D0
                  eori.w  #$0A57,D0
                  and.w   #$01FF,D0       ;mod 512
                  sub.w   #512/2,D0
                  move.w  D0,-6(A0)
FLY_GET_COORD_OK:

* convert 3D to 2D
;x
                  muls    #ROCK_ZV,D0     ;x2=x*zv
                  divs    D2,D0           ;x2=x*zv/z
;y
                  muls    #ROCK_ZV,D1     ;y2=y*zv
                  divs    D2,D1           ;y2=y*zv/z

* centre coordinates
                  add.w   #159-8,D0       ;centre x
                  add.w   #99-11,D1       ;centre y

* clip within screen
                  cmp.w   ROCK_XMIN,D0    ;xmin
                  blt     ROCK_DRAWX
                  cmp.w   ROCK_XMAX,D0    ;xmax
                  bgt     ROCK_DRAWX
                  cmp.w   ROCK_YMAX,D1    ;ymax
                  bgt     ROCK_DRAWX

                  add.w   D1,D1           ;*2
                  move.w  0(A3,D1.w),D1   ;mulu 160, d1=offset
                  move.w  D0,D4           ;save x
                  lsr.w   #1,D0
                  and.b   #$F8,D0
                  add.w   D0,D1           ;d1=offset (x&y)
                  lea     0(A1,D1.w),A6   ;a6=screen address
                  move.l  A6,(A2)+        ;store screen address

                  and.l   #$0F,D4
                  lsl.w   #8,D4           ;*256 (select preshift)

                  cmp.w   #1000,D2
                  bls.s   ROCK_SIZE_OK
                  move.w  #1000,D2
ROCK_SIZE_OK:
                  sub.w   #100,D2
                  lsl.w   #6,D2           ;rock size
                  and.l   D6,D2           ;#$F000
                  add.l   D2,D4
                  lea     0(A4,D4.l),A5   ;a5=sprite address
;draw sprite

ADDIT             SET 0
                  REPT 13         ;14
                  move.w  (A5)+,D4        ;mask
                  and.w   D4,ADDIT(A6)
                  and.w   D4,ADDIT+2(A6)
                  and.w   D4,ADDIT+4(A6)
                  move.l  (A5)+,D4        ;sprite
                  or.l    D4,ADDIT(A6)
                  move.w  (A5)+,D4
                  or.w    D4,ADDIT+4(A6)

                  move.w  (A5)+,D4        ;mask
                  and.w   D4,ADDIT+8(A6)
                  and.w   D4,ADDIT+10(A6)
                  and.w   D4,ADDIT+12(A6)
                  move.l  (A5)+,D4        ;sprite
                  or.l    D4,ADDIT+8(A6)
                  move.w  (A5)+,D4
                  or.w    D4,ADDIT+12(A6)

ADDIT             SET ADDIT+160
                  ENDR

ROCK_DRAWX:       dbra    D3,FLY_GET_COORD
FLY_X:            clr.l   (A2)+           ;mark end

                  ENDPART
                  >PART 'Draw dots'
FLY_DRAW_DOTS:
                  move.w  #$8000,D6
                  moveq   #DOTS-1,D3
FLY_GET_COORD2:   move.w  (A0)+,D0        ;x

                  move.w  (A0)+,D1        ;y
                  sub.w   #ROCK_Y,D1

                  sub.w   D7,(A0)         ;z, rock_speed
                  move.w  (A0)+,D2        ;z
                  cmp.w   #200,D2
                  bge.s   FLY_GET_COORD_OK2B

                  add.w   #2048,D2        ;z=most far away
                  and.w   #$3F,D4
                  add.w   D4,D2
                  move.w  D2,-2(A0)
                  cmp.w   #256,D0
                  blt.s   FLY_GET_COORD_OK2
                  sub.w   #512,D0
FLY_GET_COORD_OK2:move.w  D0,-6(A0)
FLY_GET_COORD_OK2B:

* convert 3D to 2D
;x
                  muls    #ROCK_ZV,D0     ;x2=x*zv
                  divs    D2,D0           ;x2=x*zv/z
;y
                  muls    #ROCK_ZV,D1     ;y2=y*zv
                  divs    D2,D1           ;y2=y*zv/z

* centre coordinates
                  add.w   #159,D0         ;centre x
                  add.w   #99-8,D1        ;centre y

* clip within screen
                  cmp.w   ROCK_XMIN,D0    ;xmin
                  blt.s   ROCK_DRAWX2
                  cmp.w   ROCK_YMIN,D1    ;ymin
                  blt.s   ROCK_DRAWX2
                  cmp.w   ROCK_XMAX,D0    ;xmax
                  bgt.s   ROCK_DRAWX2

                  add.w   D1,D1           ;*2
                  move.w  0(A3,D1.w),D1   ;mulu 160, d1=offset
                  move.w  D0,D4           ;save x
                  lsr.w   #1,D0
                  and.b   #$F8,D0
                  add.w   D0,D1           ;d1=offset (x&y)
                  lea     0(A1,D1.w),A6   ;a6=screen address
                  move.l  A6,(A2)+        ;store screen address

                  move.w  D6,D5           ;#$8000
                  and.w   #$0F,D4
                  lsr.w   D4,D5
;draw dot
                  or.w    D5,(A6)

ROCK_DRAWX2:      dbra    D3,FLY_GET_COORD2
                  clr.l   (A2)+           ;mark end

                  ENDPART
                  >PART 'End up'

                  movea.l ROCK_SPEED_ADDR,A0
                  cmpi.w  #$7F7F,(A0)
                  bne.s   FLY_X2
                  st      FLY_DONE
FLY_X2:
                  move.w  (A0),ROCK_SPEED
                  addq.l  #2,ROCK_SPEED_ADDR

                  rts
                  ENDPART

                  >PART 'Odyssey Logo'
ODYSSEY_LOGO:
                  bsr     CLS
                  movem.l EMPTY(PC),D0-D7
                  movem.l D0-D7,PALETTE

                  lea     RAIN_PIC+63*160(PC),A0
                  movea.l LOGBASE,A1
                  lea     39*160(A1),A1

                  move.w  #(78*160)/(12*4)-1,D0
ODYSSEY_COPY:     movem.l (A0)+,D1-D7/A2-A6 ;12*4
                  movem.l D1-D7/A2-A6,(A1)
                  lea     12*4(A1),A1
                  dbra    D0,ODYSSEY_COPY

                  movea.l LOGBASE,A0
                  movea.l OLDLOGBASE,A1
                  move.w  #(200*160)/(12*4)-1,D0
ODYSSEY_COPYSCR:  movem.l (A0)+,D1-D7/A2-A6 ;12*4
                  movem.l D1-D7/A2-A6,(A1)
                  lea     12*4(A1),A1
                  dbra    D0,ODYSSEY_COPYSCR

                  rts
                  ENDPART

                  >PART 'Init'
INIT_FLY:
ROCKS             EQU 19          ;number of rocks
ROCK_ZV           EQU -300
ROCK_Y            EQU -40
DOTS              EQU 80

                  lea     ROCK16SHIFTS,A1
                  lea     RAIN_PIC+49*160(PC),A5

                  move.w  #16-1,D3        ;16 sizes
CALCFLY_SHIFT_SZ:
;copy sprite into shift-buffer
                  movea.l A5,A0
                  lea     ROCK16SHIFTBUF,A2

                  moveq   #16-1,D1        ;copy 16 lines
INIT_FLY_LP1:     move.l  (A0),(A2)+
                  move.l  4(A0),(A2)+
                  clr.l   (A2)+
                  clr.l   (A2)+
                  lea     160(A0),A0
                  dbra    D1,INIT_FLY_LP1

                  lea     ROCK16SHIFTBUF,A0

                  moveq   #16-1,D0        ;16 shifts
CALCFLY_SHIFT:    moveq   #16-1,D1        ;copy 16 lines
CALCFLY_COPY:     move.w  (A0),D4         ;mask
                  or.w    2(A0),D4
                  or.w    4(A0),D4
                  not.w   D4
                  move.w  D4,(A1)+
                  move.l  (A0)+,(A1)+     ;sprite
                  move.w  (A0)+,(A1)+
                  addq.l  #2,A0
                  move.w  (A0),D4         ;mask
                  or.w    2(A0),D4
                  or.w    4(A0),D4
                  not.w   D4
                  move.w  D4,(A1)+
                  move.l  (A0)+,(A1)+     ;sprite
                  move.w  (A0)+,(A1)+
                  addq.l  #2,A0
                  dbra    D1,CALCFLY_COPY

                  lea     -16*16(A0),A0

                  moveq   #16-1,D1        ;shift 16 lines
CALCFLY_SHIFT2:
                  lsr.w   (A0)
                  roxr.w  8(A0)
                  lsr.w   2(A0)
                  roxr.w  10(A0)
                  lsr.w   4(A0)
                  roxr.w  12(A0)

                  lea     16(A0),A0
                  dbra    D1,CALCFLY_SHIFT2

                  lea     -16*16(A0),A0
                  dbra    D0,CALCFLY_SHIFT

                  addq.l  #8,A5
CALCFLY_SHIFT2X:  dbra    D3,CALCFLY_SHIFT_SZ

                  ENDPART
                  >PART 'Fill coordinate buffer'
;Fill rock-coordinate buffer with random data

                  lea     RANDOMI(PC),A0
                  lea     ROCK_COORD,A1

                  move.w  #$6BB6,D1
                  moveq   #ROCKS-1,D0
                  move.w  #1024,D3        ;z=most far away
FILL_ROCKCOORD:
                  move.w  (A0)+,D2        ;x
                  bne.s   FILL_ROCKCOORDB
                  lea     RANDOMI(PC),A0
                  bra.s   FILL_ROCKCOORD
FILL_ROCKCOORDB:
                  eor.w   D2,D1
                  add.w   D2,D1
                  eori.w  #$B64B,D1
                  move.w  D1,D2
                  and.w   #$FF,D2         ;mod 256
                  sub.w   #256/2,D2
                  move.w  D2,(A1)+

                  clr.w   (A1)+

                  sub.w   #40,D3          ;z
                  move.w  D3,D2
                  move.w  D2,(A1)+

                  dbra    D0,FILL_ROCKCOORD

                  moveq   #DOTS-1,D0
                  move.w  #4096,D3        ;z=most far away
FILL_DOTCOORD2:
                  move.w  (A0)+,D2        ;x
                  bne.s   FILL_DOTCOORD2B
                  lea     RANDOMI(PC),A0
                  bra.s   FILL_DOTCOORD2
FILL_DOTCOORD2B:
                  eor.w   D2,D1
                  add.w   D2,D1
                  eori.w  #$B64B,D1
                  ror.w   D2,D1
                  move.w  D1,D2
                  and.w   #$01FF,D2       ;mod 512
                  sub.w   #512/2,D2
                  move.w  D2,(A1)+

                  eori.w  #$B64B,D1
                  ror.w   D2,D1
                  eor.w   D2,D1
                  add.w   D2,D1
                  move.w  D1,D2
                  and.w   #$7F,D2         ;mod 128
                  sub.w   #30,D2
                  move.w  D2,(A1)+        ;y

                  sub.w   #241,D3         ;z
                  move.w  D3,D2
                  and.w   #$0FFF,D2       ;mod 4096
                  move.w  D2,(A1)+

                  dbra    D0,FILL_DOTCOORD2

                  ENDPART
                  >PART 'Init variables/buffers'
;init coordinate buffers
                  lea     COORDBUF_3D1,A0
                  lea     COORDBUF_3D2,A1
                  clr.l   (A0)
                  clr.l   (A1)
                  move.l  A0,COORDBUF_ADDR_3D
                  move.l  A1,COORDBUF_OADDR_3D

                  move.l  #ROCK_SPEED_TAB,ROCK_SPEED_ADDR
                  movea.l ROCK_SPEED_ADDR,A0
                  move.w  (A0),ROCK_SPEED
                  addq.l  #2,ROCK_SPEED_ADDR

;192*120
                  clr.w   ROCK_XMIN
                  clr.w   ROCK_YMIN
                  move.w  #319-16,ROCK_XMAX
                  move.w  #199-16,ROCK_YMAX

                  movem.l EMPTY(PC),D0-A6

                  rts
                  ENDPART
                  >PART 'Fly timers'
;timer B 2
TIMER_B_FLY:      move.w  #$0777,$FFFF8242.w
                  sf      $FFFFFA1B.w
                  move.l  #TIMER_B_FLY2,$0120.w
                  move.b  #8,$FFFFFA21.w
                  move.b  #8,$FFFFFA1B.w
                  rte

TIMER_B_FLY2:     move.w  #$0666,$FFFF8242.w
                  move.l  #TIMER_B_FLY3,$0120.w
                  rte

TIMER_B_FLY3:     move.w  #$0555,$FFFF8242.w
                  move.l  #TIMER_B_FLY4,$0120.w
                  rte

TIMER_B_FLY4:     move.w  #$0444,$FFFF8242.w
                  move.l  #TIMER_B_FLY5,$0120.w
                  rte

TIMER_B_FLY5:     move.w  #$0333,$FFFF8242.w
                  move.l  #TIMER_B_FLY6,$0120.w
                  rte

TIMER_B_FLY6:     move.w  #$0222,$FFFF8242.w
                  move.l  #TIMER_B_FLY7,$0120.w
                  rte

TIMER_B_FLY7:     move.w  #$0111,$FFFF8242.w
                  sf      $FFFFFA1B.w
                  move.l  #TIMER_B_FLY_GRND,$0120.w
                  move.b  #6,$FFFFFA21.w
                  move.b  #8,$FFFFFA1B.w
                  rte

TIMER_B_FLY_GRND: move.w  PALETTE+2,$FFFF8242.w
                  sf      $FFFFFA1B.w
                  move.l  #TIMER_B2,$0120.w
                  move.b  #99,$FFFFFA21.w
                  move.b  #8,$FFFFFA1B.w

                  rte

                  ENDPART

* Sequence 5 - Greetings / Credits

                  >PART 'Handle sequence'
CREDITS:
                  move.w  CREDITS_TEXT_SEQ,D0
                  lea     CREDITS_SEQTAB(PC),A0
                  movea.l 0(A0,D0.w),A0
                  jsr     (A0)            ;call subroutine

                  rts
CREDITS_SEQTAB:   DC.L CRD_READ,CRD_FADEIN,CRD_DRAW,CRD_FADEOUT,CRD_LOOP

                  ENDPART
;Credits sequence routines
                  >PART 'Read text'
CRD_READ:
                  move.w  #350,CREDITS_COUNTER

                  movea.l CREDITS_TEXT_ADDR,A0
                  lea     FONT16SZ_PIC,A2
                  lea     CREDITS_TEXT_BUF,A3
                  lea     FNT_16SZ_TAB(PC),A4
                  move.w  #-1,D7          ;counter

CRD_READ_LP:      move.b  (A0)+,D0        ;read character

                  cmp.b   #13,D0          ;end of line?
                  beq     CRD_READ_EXIT

                  tst.b   D0
                  bne.s   CRD_FIND_CHAR
                  lea     TEXT_CREDITS(PC),A0
                  bra     CRD_READ_EXIT

CRD_FIND_CHAR:    lea     FNT_16SZ_CHAR(PC),A1
CRD_FIND_CHAR_LP: cmp.b   (A1)+,D0
                  bne.s   CRD_FIND_CHAR_LP
                  suba.l  #FNT_16SZ_CHAR+1,A1
                  move.w  A1,D0
                  lsl.w   #2,D0           ;*4
                  lea     0(A4,D0.w),A1
                  movea.l (A1),A1
                  adda.l  A2,A1           ;A1=char address

;preshift characters, A5=char address, A3=destination address

                  moveq   #6-1,D0         ;6 sizes
CRD_CHAR_SIZE:    moveq   #16-1,D1        ;16 shifts

                  lea     CREDITS_SHIFT_BUF,A5 ;copy char into shift buffer
ADDIT             SET 0
                  REPT 16
                  move.l  ADDIT(A1),(A5)+
                  move.w  ADDIT+4(A1),(A5)+
                  clr.l   (A5)+
                  clr.w   (A5)+
ADDIT             SET ADDIT+160
                  ENDR
                  lea     -16*12(A5),A5
CRD_CHAR_SHIFT:
                  REPT 16*2       ;copy
                  move.w  (A5),D2         ;mask
                  or.w    2(A5),D2
                  or.w    4(A5),D2
                  not.w   D2
                  move.w  D2,(A3)+
                  move.l  (A5)+,(A3)+     ;sprite
                  move.w  (A5)+,(A3)+
                  ENDR
                  lea     -16*2*6(A5),A5

                  REPT 16         ;shift
                  move.w  (A5),D2         ;plane 1
                  move.w  6(A5),D3
                  lsr.w   #1,D2
                  roxr.w  #1,D3
                  move.w  D2,(A5)
                  move.w  D3,6(A5)

                  move.w  2(A5),D2        ;plane 2
                  move.w  8(A5),D3
                  lsr.w   #1,D2
                  roxr.w  #1,D3
                  move.w  D2,2(A5)
                  move.w  D3,8(A5)

                  move.w  4(A5),D2        ;plane 3
                  move.w  10(A5),D3
                  lsr.w   #1,D2
                  roxr.w  #1,D3
                  move.w  D2,4(A5)
                  move.w  D3,10(A5)

                  lea     12(A5),A5
                  ENDR
                  lea     -16*12(A5),A5

                  dbra    D1,CRD_CHAR_SHIFT
                  lea     32*160(A1),A1
                  dbra    D0,CRD_CHAR_SIZE

                  addq.w  #1,D7
                  bra     CRD_READ_LP

CRD_READ_EXIT:    addq.b  #4,CREDITS_TEXT_SEQ+1 ;next sequence
                  clr.l   (A3)            ;mark end
                  move.l  A0,CREDITS_TEXT_ADDR ;update text address
                  move.w  D7,CREDITS_CHARS

                  ENDPART
                  >PART 'Read textlines'
* Read textlines
                  movea.l CREDITS_TXTLN_ADR,A0
                  lea     CREDITS_TXTLN_BUF,A5
                  clr.w   D7              ;X

CRD_READ_TXTLN_LP:move.b  (A0)+,D0
                  beq     CRD_READ_TXTLN_X

                  cmp.b   #13,D0
                  beq     CRD_READ_TXTLN_X

                  cmp.b   #-1,D0
                  bne.s   CRD_TXTLN_FIND

                  st      CREDITS_DONE
                  bra     CRD_READ_TXTLN_X

;find character in table
CRD_TXTLN_FIND:   lea     FNT_8X8_CHAR(PC),A1
CRD_TXTLN_FIND_LP:cmp.b   (A1)+,D0
                  bne.s   CRD_TXTLN_FIND_LP
                  suba.l  #FNT_8X8_CHAR+1,A1
                  move.w  A1,D0
                  lsl.w   #2,D0           ;*4
                  lea     FNT_8X8_TAB(PC),A2
                  movea.l 0(A2,D0.w),A2

                  movea.l A5,A3

                  btst    #0,D7
                  beq.s   CRD_TXTLN_2
                  addq.l  #1,A3
CRD_TXTLN_2:

ADDIT             SET 0
                  REPT 8
                  move.b  ADDIT(A2),D5
;                  or.b    ADDIT+2(A2),D5
                  not.b   D5
                  move.b  D5,ADDIT(A3)
                  move.b  D5,ADDIT+2(A3)
                  move.b  ADDIT(A2),ADDIT+4(A3)
                  move.b  ADDIT+2(A2),ADDIT+6(A3)
ADDIT             SET ADDIT+160
                  ENDR

                  btst    #0,D7
                  beq.s   CRD_TXTLN_3
                  addq.w  #8,A5
CRD_TXTLN_3:
                  addq.b  #1,D7
                  bra     CRD_READ_TXTLN_LP

CRD_READ_TXTLN_X:
                  lea     160*7(A5),A5
                  cmp.b   #13,D0
                  beq     CRD_READ_TXTLN_LP

                  move.l  A0,CREDITS_TXTLN_ADR

                  rts
                  ENDPART
                  >PART 'Fade in'
CRD_FADEIN:
                  sf      CREDITS_FADESW
                  lea     PALETTE14(PC),A0
                  move.b  #3,D0
                  bsr     FADE_IN
                  addq.w  #4,CREDITS_TEXT_SEQ

                  rts
                  ENDPART
                  >PART 'Fade out'
CRD_FADEOUT:
                  tst.b   CREDITS_FADESW
                  bne.s   CRD_FADEOUT_2
                  lea     PALETTE14(PC),A0
                  move.b  #3,D0
                  bsr     FADE_OUT
                  st      CREDITS_FADESW
CRD_FADEOUT_2:
                  tst.b   FADEMODE+1
                  beq.s   CRD_FADEOUT_X

                  move.w  #2,CREDITS_COUNTER
                  bsr.s   CRD_DRAW
                  rts
CRD_FADEOUT_X:
                  addq.w  #4,CREDITS_TEXT_SEQ
                  movem.l EMPTY(PC),D0-D7
                  movem.l D0-D7,PALETTE

                  rts
                  ENDPART

                  >PART 'Clear old text'
CRD_DRAW:
* Swap buffers
                  move.l  COORDBUF_ADDR_3D,D0
                  move.l  COORDBUF_OADDR_3D,COORDBUF_ADDR_3D
                  move.l  D0,COORDBUF_OADDR_3D
                  lea     HEAD1_PIC+34,A2

                  movea.l COORDBUF_ADDR_3D,A0

CRD_ERASE_LP:     move.l  (A0)+,D0
                  beq     CRD_ERASEX
                  movea.l D0,A1
                  movea.l A1,A3
                  suba.l  LOGBASE,A3
                  adda.l  A2,A3

ADDIT             SET 0
                  REPT 16
                  move.l  ADDIT(A3),ADDIT(A1)
                  move.l  ADDIT+4(A3),ADDIT+4(A1)
                  move.l  ADDIT+8(A3),ADDIT+8(A1)
                  move.l  ADDIT+12(A3),ADDIT+12(A1)
ADDIT             SET ADDIT+160
                  ENDR
                  bra     CRD_ERASE_LP
CRD_ERASEX:
                  ENDPART
                  >PART 'Clear old textlines'

                  lea     HEAD1_PIC+34,A0
                  movea.l LOGBASE,A1
                  adda.l  CREDITS_TXTLN_OY,A0
                  adda.l  CREDITS_TXTLN_OY,A1
                  lea     -4*160(A0),A0
                  lea     -4*160(A1),A1

                  move.w  #((5*8)*160/(12*4))-1,D0
CRD_CLR_TXTLN:    movem.l (A0)+,D1-D7/A2-A6 ;12*4
                  movem.l D1-D7/A2-A6,(A1)
                  lea     12*4(A1),A1
                  dbra    D0,CRD_CLR_TXTLN

                  ENDPART
                  >PART 'Prepare'
CRED_PREPARE:
                  movea.l CRED_ZTAB_ADDR,A0
                  move.w  (A0),D0
                  cmp.w   #$7F7F,D0
                  bne.s   CRED_PREPARE_OK

                  move.l  #CRD_ZTAB,CRED_ZTAB_ADDR
                  bra.s   CRED_PREPARE
CRED_PREPARE_OK:  addq.l  #2,CRED_ZTAB_ADDR
                  add.w   D0,CRED_ZOFFS

                  move.w  #100,D0
                  bsr     CRD_ROTZ
                  move.w  #120,D0
                  bsr     CRD_ROTY

                  move.w  CREDITS_CHARS,D7
                  lsl.w   #3,D7           ;*8
                  move.w  D7,CRED_X

                  move.w  #2,CRED_Y
                  move.w  #12,CRED_Z

                  lea     CREDITS_TEXT_BUF,A0
                  movea.l LOGBASE,A1
                  lea     MULU_160_TAB,A3
                  movea.l COORDBUF_ADDR_3D,A6

                  lea     COSTAB,A4
                  lea     SINTAB,A5
                  move.w  CRED_ROTY,D4
                  move.w  CRED_ROTZ,D5

;calc rotate multiplies
                  move.w  0(A4,D5.w),-(SP) ;rotate z
                  move.w  0(A5,D5.w),-(SP)
                  move.w  0(A4,D4.w),-(SP) ;rotate y
                  move.w  0(A5,D4.w),-(SP)

                  ENDPART
                  >PART 'Calc coordinates'

                  move.w  CREDITS_CHARS,D7
CRD_DRAW_LP:
                  move.w  D7,SAVED7       ;save counter
                  move.w  CRED_X,D0       ;x
                  move.w  CRED_Y,D1       ;y
                  move.w  CRED_Z,D2       ;z
* rotate y
                  move.w  (SP),D7         ;sin
                  move.w  2(SP),D6        ;cos
;x
                  move.w  D0,D3           ;a=x
                  move.w  D2,D5           ;b=z
                  muls    D6,D3           ;a=x*cos(a)
                  muls    D7,D5           ;b=z*sin(a)
                  sub.w   D5,D3           ;x.=a-b = x*cos(a)-z*sin(a)
;z
                  move.w  D2,D4           ;a=z
                  move.w  D0,D5           ;b=x
                  muls    D6,D4           ;a=z*cos(a)
                  muls    D7,D5           ;b=x*sin(a)
                  add.w   D5,D4           ;z.=z+b = z*cos(a)+x*sin(a)

                  asr.w   #6,D3
                  asr.w   #6,D4
                  move.w  D3,D0           ;x
                  move.w  D4,D2           ;z
* rotate z
                  move.w  4(SP),D7        ;sin
                  move.w  6(SP),D6        ;cos
;x
                  move.w  D0,D5           ;a=x
                  move.w  D1,D3           ;b=y
                  muls    D6,D5           ;a=x*cos(a)
                  muls    D7,D3           ;b=y*sin(a)
                  add.w   D5,D3           ;x.=a+b = x*cos(a)+y*sin(a)
;y
                  move.w  D1,D4           ;a=y
                  move.w  D0,D5           ;b=x
                  muls    D6,D4           ;a=y*cos(a)
                  muls    D7,D5           ;b=x*sin(a)
                  sub.w   D4,D5           ;y.=a-b = y*cos(a)-x*sin(a)

                  asr.w   #6,D3
                  asr.w   #6,D5
                  move.w  D3,D0           ;x
                  move.w  D5,D1           ;y

                  asr.w   #1,D0
                  asr.w   #1,D1
                  asr.w   #1,D2
                  add.w   CRED_XOFFS,D0
                  add.w   CRED_YOFFS,D1
                  add.w   CRED_ZOFFS,D2

                  ENDPART
                  >PART 'Draw text'
* convert 3D to 2D
;x
                  muls    #CRED_ZV,D0     ;x2=x*zv
                  divs    D2,D0           ;x2=x*zv/z
;y
                  muls    #CRED_ZV,D1     ;y2=y*zv
                  divs    D2,D1           ;y2=y*zv/z

* centre coordinates
                  add.w   #159-8,D0       ;centre x
                  add.w   #99-8,D1        ;centre y

* clip within screen
                  tst.w   D0              ;xmin
                  blt     CRD_DRAW_NEXT
                  tst.w   D1              ;ymin
                  blt     CRD_DRAW_NEXT
                  cmp.w   #319-16,D0      ;xmax
                  bgt     CRD_DRAW_NEXT
                  cmp.w   #199+4,D1       ;ymax
                  bgt     CRD_DRAW_NEXT

                  add.w   D1,D1           ;*2
                  move.w  0(A3,D1.w),D1   ;mulu #160,d1
                  move.w  D0,D5           ;save x
                  lsr.w   #1,D0
                  and.w   #$FFF8,D0
                  add.w   D0,D1
                  lea     0(A1,D1.w),A4   ;A4=screen address
                  move.l  A4,(A6)+        ;save address

                  and.l   #$0F,D5         ;select shift
                  lsl.w   #8,D5           ;*256

                  sub.w   #200,D2         ;select size
                  cmp.w   #700,D2
                  ble.s   CREDITS_SIZE_OK
                  move.w  #700,D2
CREDITS_SIZE_OK:  lsl.w   #6,D2
                  and.l   #$F000,D2
                  add.l   D2,D5
                  lea     0(A0,D5.l),A5   ;A5=character address
;draw character
ADDIT             SET 0
                  REPT 16
                  move.w  (A5)+,D3        ;mask
;                  and.w   D3,ADDIT(A4)
                  and.w   D3,ADDIT+2(A4)
                  and.w   D3,ADDIT+4(A4)
                  and.w   D3,ADDIT+6(A4)
                  move.l  (A5)+,D3        ;sprite
                  or.l    D3,ADDIT(A4)
                  move.w  (A5)+,D3
                  or.w    D3,ADDIT+4(A4)

                  move.w  (A5)+,D3        ;mask
;                  and.w   D3,ADDIT+8(A4)
                  and.w   D3,ADDIT+10(A4)
                  and.w   D3,ADDIT+12(A4)
                  and.w   D3,ADDIT+14(A4)
                  move.l  (A5)+,D3        ;sprite
                  or.l    D3,ADDIT+8(A4)
                  move.w  (A5)+,D3
                  or.w    D3,ADDIT+12(A4)

ADDIT             SET ADDIT+160
                  ENDR

CRD_DRAW_NEXT:
                  lea     256*16*6(A0),A0 ;next character
                  subi.w  #8,CRED_X
                  subi.w  #10,CRED_Z

                  move.w  SAVED7,D7       ;restore counter
                  dbra    D7,CRD_DRAW_LP
CRD_DRAW_X:       clr.l   (A6)            ;mark end

                  lea     12(SP),SP

                  ENDPART
                  >PART 'Draw textlines'

                  movea.l LOGBASE,A1

CRD_DRAW_TXT1:
                  movea.l CREDITS_TLN_Y_ADR,A0
                  cmpi.w  #$7F7F,(A0)
                  bne.s   CRD_DRAW_TXT2
                  move.l  #CRD_TXTLN_YTAB,CREDITS_TLN_Y_ADR
                  bra.s   CRD_DRAW_TXT1

CRD_DRAW_TXT2:    move.w  (A0),D0
                  mulu    #160,D0
                  ext.l   D0
                  move.l  D0,CREDITS_TXTLN_OY
                  adda.l  D0,A1
                  addq.l  #2,CREDITS_TLN_Y_ADR
                  lea     CREDITS_TXTLN_BUF,A0
                  movea.l A1,A2
                  lea     200*160(A2),A2

                  moveq   #3-1,D2
CRD_DRAW_TXTLNS:  move.w  #8*160/8-1,D0
CRD_DRAW_TXTLN:   move.l  (A0)+,D1
                  and.w   D1,2(A1)
                  and.l   D1,4(A1)
                  move.l  (A0)+,D1
                  or.w    D1,4(A1)
                  addq.l  #8,A1
                  cmpa.l  A2,A1
                  beq.s   CRD_DRAW_XIT
                  dbra    D0,CRD_DRAW_TXTLN
                  cmpa.l  A2,A1
                  beq.s   CRD_DRAW_XIT
                  dbeq    D2,CRD_DRAW_TXTLNS

CRD_DRAW_XIT:
                  ENDPART
                  >PART 'End up'

                  subq.w  #1,CREDITS_COUNTER
                  bne.s   CREDITS_EXIT
                  addq.b  #4,CREDITS_TEXT_SEQ+1
CREDITS_EXIT:
                  rts
                  ENDPART

                  >PART 'Loop'
CRD_LOOP:
                  sf      CREDITS_TEXT_SEQ+1

                  rts
                  ENDPART
;Etc
                  >PART 'Init'
INIT_CREDITS:
CRED_ZV           EQU -200

                  bsr     TEXT_3D_INIT    ;init textlines

                  move.l  #TEXT_CREDITS,CREDITS_TEXT_ADDR
                  clr.w   CREDITS_TEXT_SEQ
                  clr.w   CRED_XOFFS
                  clr.w   CRED_YOFFS
                  move.w  #350,CRED_ZOFFS
                  clr.w   CRED_ROTX
                  clr.w   CRED_ROTY
                  clr.w   CRED_ROTZ
                  move.l  #TEXT_CREDITS_LN,CREDITS_TXTLN_ADR
                  move.l  #4,CREDITS_TXTLN_Y
                  move.l  #4*160,CREDITS_TXTLN_OY
                  move.l  #CRD_TXTLN_YTAB,CREDITS_TLN_Y_ADR

                  lea     COORDBUF_3D1,A0
                  lea     COORDBUF_3D2,A1
                  clr.l   (A0)
                  clr.l   (A1)
                  move.l  #COORDBUF_3D1,COORDBUF_ADDR_3D
                  move.l  #COORDBUF_3D2,COORDBUF_OADDR_3D
                  move.l  #CRD_ZTAB,CRED_ZTAB_ADDR

                  bsr     CLS

                  lea     HEAD1_PIC+34,A0
                  movea.l LOGBASE1(PC),A1
                  movea.l LOGBASE2(PC),A2
                  move.w  #32000/(10*4)-1,D0
CREDITS_COPY_PIC: movem.l (A0)+,D1-D7/A3-A5
                  movem.l D1-D7/A3-A5,(A1)
                  movem.l D1-D7/A3-A5,(A2)
                  lea     10*4(A1),A1
                  lea     10*4(A2),A2
                  dbra    D0,CREDITS_COPY_PIC

;clear textlines buffer
                  lea     CREDITS_TXTLN_BUF,A5
                  move.w  #4*8*160/4-1,D0
CLR_TEXTLN_BUF:   clr.l   (A0)+
                  dbra    D0,CLR_TEXTLN_BUF

                  rts
                  ENDPART
                  >PART 'Rotate x'
CRD_ROTX:
                  move.w  CRED_ROTX,D1
                  add.w   D0,D1
                  cmp.w   #360*40,D1
                  blt.s   CRD_ROTXOK
                  sub.w   #360*40,D1
CRD_ROTXOK:       move.w  D1,CRED_ROTX

                  rts
                  ENDPART
                  >PART 'Rotate y'
CRD_ROTY:
                  move.w  CRED_ROTY,D1
                  add.w   D0,D1
                  cmp.w   #360*40,D1
                  blt.s   CRD_ROTYOK
                  sub.w   #360*40,D1
CRD_ROTYOK:       move.w  D1,CRED_ROTY

                  rts
                  ENDPART
                  >PART 'Rotate z'
CRD_ROTZ:
                  move.w  CRED_ROTZ,D1
                  add.w   D0,D1
                  cmp.w   #360*40,D1
                  blt.s   CRD_ROTZOK
                  sub.w   #360*40,D1
CRD_ROTZOK:       move.w  D1,CRED_ROTZ

                  rts
                  ENDPART

* Sequence 6 - Intro fadeline

                  >PART 'Intro fadeline'
INTRO_FADELINE:                           ;a0=source addr, d0=dest offs, d1=len
                  move.l  D0,-(SP)
                  move.w  D2,D0
                  bsr     DELAY
                  move.l  (SP)+,D0

                  movea.l LOGBASE1(PC),A1
                  movea.l LOGBASE2(PC),A2
                  adda.l  D0,A1
                  adda.l  D0,A2

                  movem.l D1/A0-A2,-(SP)
                  bsr     CLS
                  movem.l D1-D7/A2,PALETTE
                  movem.l (SP)+,D1/A0-A2
                  bsr     VSYNC

INTRO_COPY:       move.l  (A0),(A1)+
                  move.l  (A0)+,(A2)+
                  dbra    D1,INTRO_COPY

                  lea     PALETTE13+64(PC),A5

                  move.w  #48-1,D0
INTRO_LP1:        movem.l (A5),D1-D7/A1   ;cycle palette
                  movem.l D1-D7,PALETTE+2
                  move.w  A1,PALETTE+30

                  move.w  D0,-(SP)
                  bsr     VSYNC
                  bsr     VSYNC
                  bsr     VSYNC
                  move.w  (SP)+,D0

                  cmpa.l  #PALETTE13,A5
                  bgt.s   INTRO_LPB
                  lea     PALETTE13+96(PC),A5
INTRO_LPB:        subq.l  #2,A5
                  dbra    D0,INTRO_LP1

                  rts
                  ENDPART

* Secret routine

                  >PART 'Secret routine'
SECRET_ROUTINE:
                  addq.l  #4,SP           ;correct stack (instead of RTS)

                  sf      SECRET_CODE+6

                  sf      FADEMODE+1
                  bsr     CLS
                  bsr     VSYNC
                  move.b  #1,USER_TIMERB_LINES
                  move.l  #USER_TIMERB,USER_TIMERB_ADDR

                  movem.l EMPTY(PC),D0-D7
                  movem.l D0-D7,PALETTE
                  bsr     VSYNC

                  lea     PALETTE18(PC),A0
                  move.b  #4,D0
                  bsr.s   FADE_IN

                  lea     HEAD2_PIC+34+40+33*160,A0
                  movea.l LOGBASE1(PC),A1
                  movea.l LOGBASE2(PC),A2
                  lea     56+55*160(A1),A1
                  lea     56+55*160(A2),A2

                  moveq   #90-1,D0
SECRET_COPY:      movem.l (A0),D1-D7/A3-A6 ;11*4
                  movem.l D1-D7/A3-A6,(A1)
                  movem.l D1-D7/A3-A6,(A2)
                  move.l  11*4(A0),11*4(A1)
                  move.l  11*4(A0),11*4(A2)
                  lea     160(A0),A0
                  lea     160(A1),A1
                  lea     160(A2),A2
                  dbra    D0,SECRET_COPY

SECRET_LOOP:      bsr     VSYNC
                  bra.s   SECRET_LOOP

                  ENDPART

* General management routines

                  >PART 'Fade in' ;A0=address, D0=speed
FADE_IN:
                  move.b  D0,FADESPEED
                  move.b  D0,FADESPEED+1

                  lea     6*32(A0),A0
                  move.l  A0,FADEADR
                  move.b  #8-1,FADELEN+1  ;8 times
                  move.b  #1,FADEMODE+1   ;fade in

                  rts
                  ENDPART
                  >PART 'Fade out' ;A0=address, D0=speed
FADE_OUT:
;fade out first, and show buffer in reverse order
                  move.b  D0,FADESPEED
                  move.b  D0,FADESPEED+1

                  move.l  A0,FADEADR
                  move.b  #8-1,FADELEN+1  ;8 times
                  move.b  #2,FADEMODE+1   ;fade out

                  rts
                  ENDPART
                  >PART 'Wait fade'
FADE_WAIT:
                  bsr     VSYNC
                  tst.b   FADEMODE+1
                  bne.s   FADE_WAIT

                  rts
                  ENDPART

                  >PART 'Wait n vbls'
DELAY:
                  move.w  D0,-(SP)
                  bsr     VSYNC
                  move.w  (SP)+,D0
                  dbra    D0,DELAY

                  rts
                  ENDPART
                  >PART 'Wait n vbls (clean)'
DELAY0:
                  bsr     VSYNC0
                  dbra    D0,DELAY0

                  rts
                  ENDPART

                  >PART 'Vertical Blank Interrupt'
VBL:
                  sf      $FFFFFA1B.w
                  move.l  #TIMER_B1,$0120.w
                  move.b  #1,$FFFFFA21.w
                  move.b  #8,$FFFFFA1B.w

                  movem.l D0-A6,-(SP)     ;save regs
                  tst.b   MUSIC_SW        ;music on?
                  beq.s   VBL1            ;no

                  jsr     SCAVY_REPLAYER+4 ;play music

VBL1:             cmpi.b  #1,FADEMODE+1   ;fade in?
                  bne.s   VBL2

                  subq.b  #1,FADESPEED
                  bgt.s   VBL4
                  move.b  FADESPEED+1,FADESPEED
                  movea.l FADEADR,A0
                  movem.l (A0),D0-D7
                  movem.l D0-D7,PALETTE
                  subi.l  #32,FADEADR
                  subq.b  #1,FADELEN+1
                  bne.s   VBL4
                  sf      FADEMODE+1

VBL2:             cmpi.b  #2,FADEMODE+1   ;fade out?
                  bne.s   VBL4

                  subq.b  #1,FADESPEED
                  bgt.s   VBL4
                  move.b  FADESPEED+1,FADESPEED
                  movea.l FADEADR,A0
                  movem.l (A0),D0-D7
                  movem.l D0-D7,PALETTE
                  addi.l  #32,FADEADR
                  subq.b  #1,FADELEN+1
                  bne.s   VBL4
                  sf      FADEMODE+1

VBL4:             movem.l EMPTY,D0-D7
                  movem.l D0-D7,$FFFF8240.w

                  movem.l (SP)+,D0-A6     ;restore regs
VBL0:             st      VS

                  rte
                  ENDPART
                  >PART 'Movie look (upper)'
TIMER_B1:
                  move.w  PALETTE,$FFFF8240.w

                  sf      $FFFFFA1B.w
                  move.l  USER_TIMERB_ADDR,$0120.w
                  move.b  USER_TIMERB_LINES,$FFFFFA21.w
                  move.b  #8,$FFFFFA1B.w

                  move.l  A0,-(SP)
                  lea     $FFFF8242.w,A0
                  move.w  PALETTE+2,(A0)+
                  move.l  PALETTE+4,(A0)+
                  move.l  PALETTE+8,(A0)+
                  move.l  PALETTE+12,(A0)+
                  move.l  PALETTE+16,(A0)+
                  move.l  PALETTE+20,(A0)+
                  move.l  PALETTE+24,(A0)+
                  move.l  PALETTE+28,(A0)+
                  movea.l (SP)+,A0

                  rte
                  ENDPART
                  >PART 'Movie look (lower)'
TIMER_B2:
                  sf      $FFFF8240.w
                  sf      $FFFFFA1B.w

                  rte
                  ENDPART
                  >PART 'Normal timer B'
USER_TIMERB:
                  sf      $FFFFFA1B.w
                  move.l  #TIMER_B2,$0120.w
                  move.b  #198,$FFFFFA21.w
                  move.b  #8,$FFFFFA1B.w

                  rte
                  ENDPART

                  >PART 'Vertical Blank synchronisation'
;also includes the next two parts
VSYNC:
                  eori.b  #1,SCR_SWAP
                  beq.s   SWAP_SCREENS2

                  move.l  LOGBASE1(PC),LOGBASE
                  move.l  LOGBASE2(PC),OLDLOGBASE
                  move.l  LOGBASE2(PC),D0
                  lsr.w   #8,D0
                  move.l  D0,$FFFF8200.w
                  bra.s   SWAP_SCREENSX
SWAP_SCREENS2:
                  move.l  LOGBASE2(PC),LOGBASE
                  move.l  LOGBASE1(PC),OLDLOGBASE
                  move.l  LOGBASE1(PC),D0
                  lsr.w   #8,D0
                  move.l  D0,$FFFF8200.w
SWAP_SCREENSX:
                  ENDPART
                  >PART 'Handle keypress'
KEY:
                  move.l  A0,-(SP)
                  move.l  A1,-(SP)
                  move.b  CURRENT_KEY,D0
;repeative keys:
KEY1:
                  cmp.b   #$62,D0         ;HELP
                  bne.s   KEY2
                  st      $FFFF8240.w
                  bra     KEYX

KEY2:             cmp.b   #57|$80,D0      ;ESC
                  beq     EXIT

                  cmp.b   OLD_KEY,D0
                  beq.s   KEYX
                  move.b  D0,OLD_KEY

;non-repeative keys:
                  btst    #7,D0
                  beq.s   KEY3

                  movea.l KEYBUF_ADDR,A0
                  move.b  D0,(A0)         ;key into keybuffer

                  lea     KEYBUF,A0       ;code ok?
                  lea     SECRET_CODE+6(PC),A1
                  move.l  (A0),D0
                  cmp.l   (A1),D0
                  bne.s   CODE_WRONG
                  move.w  4(A0),D0
                  cmp.w   4(A1),D0
                  bne.s   CODE_WRONG

CODE_OK:          bra     SECRET_ROUTINE

CODE_WRONG:       addq.l  #1,KEYBUF_ADDR
                  cmpi.l  #KEYBUF+6,KEYBUF_ADDR
                  blt.s   KEY3
                  move.l  #KEYBUF,KEYBUF_ADDR

KEY3:             cmp.b   #$39,D0         ;SPACE
                  bne.s   KEY4
                  st      SPACE_SW
                  bra.s   KEYX

KEY4:             cmp.b   #$1C,D0         ;return
                  bne.s   KEY5
                  move.l  #KEYBUF,KEYBUF_ADDR

KEY5:             cmp.b   #17,D0          ;W (first letter of secret code)
                  bne.s   KEYX
                  move.l  #KEYBUF,KEYBUF_ADDR

KEYX:
                  movea.l (SP)+,A1
                  movea.l (SP)+,A0

                  ENDPART
                  >PART 'Wait untill next vbl'
VSYNC0:
                  sf      VS
VSYNC2:           tst.b   VS
                  beq.s   VSYNC2

                  rts
                  ENDPART
                  >PART 'Swap screens'
SWAP_SCREENS:
                  eori.b  #1,SCR_SWAP
                  beq.s   SWAP_SCREENSB

                  move.l  LOGBASE1(PC),LOGBASE
                  move.l  LOGBASE2(PC),OLDLOGBASE
                  move.l  LOGBASE2(PC),D0
                  lsr.w   #8,D0
                  move.l  D0,$FFFF8200.w
                  bra.s   SWAP_SCREENSE
SWAP_SCREENSB:
                  move.l  LOGBASE2(PC),LOGBASE
                  move.l  LOGBASE1(PC),OLDLOGBASE
                  move.l  LOGBASE1(PC),D0
                  lsr.w   #8,D0
                  move.l  D0,$FFFF8200.w
SWAP_SCREENSE:
                  rts
                  ENDPART

                  >PART 'RTS'
DUMMY_SUBR:       rts
                  ENDPART
                  >PART 'RTE'
DUMMY_EXCP:       rte
                  ENDPART

                  >PART 'Show wabbit and exit'
EXIT:
                  sf      FADEMODE+1
                  bsr.s   SWAP_SCREENS
                  bsr.s   VSYNC0
                  move.b  #1,USER_TIMERB_LINES
                  move.l  #USER_TIMERB,USER_TIMERB_ADDR
;                  sf      MUSIC_SW
                  andi.b  #%100000,$FFFFFA07.w
                  andi.b  #%10000,$FFFFFA09.w
                  ori.b   #1,$FFFFFA07.w
;                  move.b  #$01,$FFFFFA07.w
;                  sf      $FFFFFA09.w
                  move.l  #$08000000,$FFFF8800.w
                  move.l  #$09000000,$FFFF8800.w
                  move.l  #$0A000000,$FFFF8800.w

                  bsr     CLS
                  movem.l EMPTY(PC),D0-D7
                  movem.l D0-D7,PALETTE

                  move.w  #25,D1
WABBIT_DELAY:     bsr     SWAP_SCREENS
                  bsr     VSYNC0
                  dbra    D1,WABBIT_DELAY

                  lea     PALETTE18(PC),A0
                  move.b  #4,D0
                  bsr     FADE_IN

                  lea     WABBIT_PIC,A0
                  movea.l LOGBASE1(PC),A1
                  movea.l LOGBASE2(PC),A2
                  move.w  #32000/(11*4)-1,D0
COPY_WABBIT:      movem.l (A0)+,D1-D7/A3-A6 ;11*4
                  movem.l D1-D7/A3-A6,(A1)
                  movem.l D1-D7/A3-A6,(A2)
                  lea     11*4(A1),A1
                  lea     11*4(A2),A2
                  dbra    D0,COPY_WABBIT

                  move.w  #50*7,D1
WABBIT_DELAY2:    bsr     SWAP_SCREENS
                  bsr     VSYNC0
                  dbra    D1,WABBIT_DELAY2

                  lea     PALETTE18(PC),A0
                  move.b  #4,D0
                  bsr     FADE_OUT

FADE_WAIT2:       bsr     VSYNC0
                  bsr.s   FADE_MUS
                  tst.b   FADEMODE+1
                  bne.s   FADE_WAIT2

                  bsr.s   CLS

                  move.w  #40,D1
WABBIT_DELAY3:    bsr     SWAP_SCREENS
                  bsr     VSYNC0
                  dbra    D1,WABBIT_DELAY3

                  bsr     VSYNC0
                  move    #$2700,SR
                  movem.l EMPTY(PC),D0-D7
                  movem.l D0-D7,$FFFF8240.w
                  clr.l   $FFFFFA06.w
                  move.l  #DUMMY_EXCP,$70.w
                  move.b  #2,$FFFF820A.w
                  movea.l OLDSP,SP

                  movea.l RETURN_ADDRESS,A0
                  jmp     (A0)            ;end

FADE_MUS:         subq.w  #1,DELAY_MUS
                  bpl.s   MUS_OK
                  move.w  #7,DELAY_MUS
                  subq.w  #1,VOLUME
                  bmi.s   MUS_OK
                  move.w  VOLUME(PC),D0
                  jsr     SCAVY_REPLAYER+12
MUS_OK:           rts

DELAY_MUS:        DS.W 1
VOLUME:           DC.W 15

                  ENDPART
                  >PART 'Clear screen'
CLS:
                  movem.l EMPTY(PC),D1-D7/A2-A4 ;10*4
                  movea.l LOGBASE1(PC),A0
                  movea.l LOGBASE2(PC),A1
                  move.w  #(260*160)/40-1,D0
CLS2:             movem.l D1-D7/A2-A4,(A0)
                  movem.l D1-D7/A2-A4,(A1)
                  lea     40(A0),A0
                  lea     40(A1),A1
                  dbra    D0,CLS2

                  rts
                  ENDPART
                  >PART 'All colors to $002'
BLUE_BACK:
                  lea     PALETTE,A0
                  moveq   #16-1,D0
BLUE_BACK_LP:     move.w  #$02,(A0)+
                  dbra    D0,BLUE_BACK_LP

                  rts
                  ENDPART
                  >PART 'Clear buffers etc'
CLEAR_BSS:
                  movem.l EMPTY(PC),D1-D7/A1-A5 ;12*4
                  lea     BSS_START,A0
                  move.w  #(BSS_END-BSS_START)/(12*4),D0 ;with a little overflow
CLEAR_BSS_LP:     movem.l D1-D7/A1-A5,(A0)
                  lea     12*4(A0),A0
                  dbra    D0,CLEAR_BSS_LP

                  rts

EMPTY:            DS.L 16

                  ENDPART
                  >PART 'Init bases'
INIT_BASES:
                  sf      LOGBASE1+3
                  sf      LOGBASE2+3
                  st      SCREEN1BUF
                  st      SCREEN2BUF
                  st      SCREEN1BUF+8
                  st      SCREEN2BUF+8
                  move.l  LOGBASE1(PC),LOGBASE
                  move.l  LOGBASE2(PC),OLDLOGBASE

                  rts
                  ENDPART
                  >PART 'Init buffers'
INIT_BUFFERS:
;* precalc 160 multiplies
                  lea     MULU_160_TAB,A0
                  moveq   #0,D1
                  move.w  #216-1,D2
MULU160:          move.w  D1,(A0)+
                  add.w   #160,D1
                  dbra    D2,MULU160

                  rts

                  ENDPART
FIRST_FADE:       >PART
                  movem.l $FFFF8240.w,D0-D7
                  movem.l D0-D7,START_UP_PAL

                  lea     START_UP_PAL(PC),A0
                  move.l  #$07770777,D0
                  moveq   #8-1,D1
FO_LOOP1:         and.l   D0,(A0)+
                  dbra    D1,FO_LOOP1

                  moveq   #16-1,D0
FO_LOOP2:         move.l  D0,-(SP)
                  bsr.s   DO_FADE
                  move.l  (SP)+,D0
                  stop    #$2300
                  movem.l CURRENT_PAL(PC),D1-A0
                  movem.l D1-A0,$FFFF8240.w
                  dbra    D0,FO_LOOP2
                  stop    #$2300
                  rts

DO_FADE:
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

                  movem.l D0-A6,-(SP)
                  movea.l FADE_BLOCK(PC),A6
                  tst.l   4(A6)
                  beq     NO_FADER

                  movem.l (A6),A0-A2

                  move.w  12(A6),D7
                  move.w  14(A6),D6

COL_LOOP:         move.w  (A0)+,D0
                  move.w  (A1)+,D1
                  move.w  D0,D2
                  move.w  D1,D3
                  move.w  #$0777,D4
                  and.w   D4,D0
                  and.w   D4,D1
                  not.w   D4
                  and.w   D4,D2
                  and.w   D4,D3
                  add.w   D0,D0
                  add.w   D1,D1
                  lsr.w   #3,D2
                  lsr.w   #3,D3
                  or.w    D2,D0
                  or.w    D3,D1

                  move.w  D0,D2           ;copy dest color
                  move.w  D1,D3           ;copy source color
                  lsr.w   #8,D2           ;get R dest value
                  lsr.w   #8,D3           ;get R source value
                  sub.w   D2,D3           ;R source - R dest
                  muls    D7,D3           ;$00-$f0 ;signed => two way fade
                  moveq   #0,D5           ;
                  move.b  D3,D5           ;copy new col
                  lsl.w   #4,D5           ;shift in R position
                  add.w   D0,D5           ;add R dest value

                  move.w  D0,D2           ;copy dest color
                  move.w  D1,D3           ;copy source color
                  lsr.w   #4,D2           ;get G dest value
                  lsr.w   #4,D3           ;get G source value
                  moveq   #$0F,D4         ;mask for G value
                  and.w   D4,D2           ;mask out R dest value
                  and.w   D4,D3           ;mask out R source value
                  sub.w   D2,D3           ;G source - G dest
                  muls    D7,D3           ;0-$f0
                  move.b  D3,D5           ;G position
                  add.b   D0,D5           ;add G dest value

                  and.w   D4,D0           ;mask out B dest value
                  and.w   D4,D1           ;mask out B source value
                  sub.w   D0,D1           ;B source - B dest
                  muls    D7,D1           ;0-$f0
                  lsr.w   #4,D1           ;chop off floating point
                  add.w   D0,D1           ;add B dest value

                  and.w   D4,D1           ;only B dest value
                  not.w   D4              ;invert mask
                  and.w   D4,D5           ;chop off old B dest value
                  or.w    D1,D5           ;insert new B dest value

                  move.w  D5,D4           ;copy new color
                  and.w   #$0EEE,D5       ;chop off lower bits each value
                  eor.b   D5,D4           ;generate only lower bits
                  lsr.w   #1,D5           ;shift RGB into correct place
                  lsl.w   #3,D4           ;shift STE bits into 4th bit place
                  or.w    D4,D5           ;mix them
                  move.w  D5,(A2)+        ;into color register
                  dbra    D6,COL_LOOP

                  addq.w  #1,12(A6)
                  cmpi.w  #16+1,12(A6)
                  bne.s   NO_FADER
                  move.w  #1,12(A6)
                  clr.l   4(A6)
NO_FADER:         movem.l (SP)+,D0-A6
                  rts

FADE_BLOCK:       DC.L START_UP_BLOCK

START_UP_BLOCK:   DC.L START_UP_PAL
                  DC.L EMPTY
                  DC.L CURRENT_PAL
                  DC.W 0
                  DC.W 16-1

START_UP_PAL:     DS.W 16
CURRENT_PAL:      DS.W 16

                  ENDPART

KEYBOARD:         >PART
                  move.b  $FFFFFC02.w,CURRENT_KEY
                  rte
CURRENT_KEY:      DS.W 1
                  ENDPART

                  DATA
* General data
                  >PART 'Palettes'

PALETTE8:         DC.W $00,$0112,$0223,$0334,$0445,$0556,$0667 ;intro logo
                  DC.W $0777,$00,$0666,$0555,$0344,$0233,$0121,$11,$00

PALETTE9:         DC.W $02,$0121,$0232,$0343,$0200,$0200,$0200,$0200 ;3D
                  DC.W $0500,$0500,$0500,$0500,$0500,$0500,$0500,$0500

PALETTE11:        DC.W $02,$01,$0112,$0223,$0334,$0445,$0556,$0667 ;credits
                  DC.W $0777,$0100,$0200,$0300,$0400,$0500,$0600,$0700

PALETTE13:        REPT 2
                  DC.W 0,$01,$11,$0111,$0112,$0222,$0223,$0333,$0334 ;intro
                  DC.W $0444,$0445,$0555,$0556,$0666,$0667,$0777
                  DC.W $0777,$0667,$0666,$0556,$0555,$0445,$0444,$0334,$0333
                  DC.W $0223,$0222,$0112,$0111,$11,$01,0
                  DS.W 16
                  ENDR

PALETTE15:        DC.W $00,$0111,$0222,$0333,$0444,$0555,$0666,$0777
                  DC.W $03,$14,$25,$36,$0147,$0300,$0422,$0643

TEXTFADE_IN:      DS.W 8,$0112
                  DS.W 8,$0222
                  DS.W 8,$0333
                  DS.W 8,$0444
                  DS.W 8,$0555
                  DS.W 8,$0666
                  DS.W 8,$0777
                  DC.W $0667,$0777,$0777,$0777,$0777,$0777,$0777,$0777
                  DC.W $0556,$0667,$0777,$0777,$0777,$0777,$0777,$0777
                  DC.W $0445,$0556,$0667,$0777,$0777,$0777,$0777,$0777
                  DC.W $0334,$0445,$0556,$0667,$0777,$0777,$0777,$0777
                  DC.W $0223,$0334,$0445,$0556,$0667,$0777,$0777,$0777
                  DC.W $0112,$0223,$0334,$0445,$0556,$0667,$0777,$0777
                  DC.W $01,$0112,$0223,$0334,$0445,$0556,$0667,$0777

TEXTFADE_OUT:     DC.W $01,$0112,$0223,$0334,$0445,$0556,$0667,$0777
                  DC.W $02,$02,$0112,$0223,$0334,$0445,$0556,$0666
                  DC.W $02,$02,$02,$0112,$0334,$0334,$0445,$0555
                  DC.W $02,$02,$02,$02,$0223,$0223,$0334,$0444
                  DC.W $02,$02,$02,$02,$0112,$0112,$0223,$0333
                  DC.W $02,$02,$02,$02,$02,$02,$0112,$0222
                  DC.W $02,$02,$02,$02,$02,$02,$02,$0112
                  DC.W $02,$02,$02,$02,$02,$02,$02,$02
                  REPT 6
                  DC.W $02,$02,$02,$02,$02,$02,$02,$02
                  ENDR

TITLE_FADETAB:    DC.W $00,$01,$01,$01,$01,$01 ;intro logo
                  DC.W $0111,$00,$0111,$00,$00,$00,$00,$00
                  DC.W $00,$01,$01,$01,$01,$0112
                  DC.W $0222,$00,$0111,$00,$00,$00,$00,$00
                  DC.W $00,$01,$01,$01,$0112,$0223
                  DC.W $0333,$00,$0222,$0111,$00,$00,$00,$00
                  DC.W $00,$01,$01,$0112,$0223,$0334
                  DC.W $0444,$00,$0333,$0222,$11,$00,$00,$00
                  DC.W $00,$01,$0112,$0223,$0334,$0445
                  DC.W $0555,$00,$0444,$0333,$0122,$11,$00,$00
                  DC.W $01,$0112,$0223,$0334,$0445,$0556
                  DC.W $0666,$00,$0555,$0444,$0233,$0122,$10,$00
                  DC.W $0112,$0223,$0334,$0445,$0556,$0667
                  DC.W $0777,$00,$0666,$0555,$0344,$0233,$0121,$11
                  DC.W -1

                  ENDPART
                  >PART 'Fade tables'

PALETTE1:         DC.W $02,$0113,$0226,$0337,$02,$02,$02,$02 ;* rain
                  DS.W 8,$02
                  DC.W $02,$02,$0115,$0226,$02,$02,$02,$02
                  DS.W 8,$02
                  DC.W $02,$02,$04,$0115,$02,$02,$02,$02
                  DS.W 8,$02
                  DC.W $02,$02,$03,$04,$02,$02,$02,$02
                  DS.W 9*8,$02

PALETTE10:        DC.W $00,$0777,$0666,$0555,$0444,$0333,$0222,$0111 ;fly
                  DC.W $0210,$0320,$0431,$0542,$0653,$0764,$02,$03
                  DC.W $00,$0666,$0555,$0444,$0333,$0222,$0111,$00
                  DC.W $0100,$0210,$0320,$0431,$0542,$0653,$01,$02
                  DC.W $00,$0555,$0444,$0333,$0222,$0111,$00,$00
                  DC.W $00,$0100,$0210,$0320,$0431,$0542,$00,$01
                  DC.W $00,$0444,$0333,$0222,$0111,$00,$00,$00
                  DC.W $00,$00,$0100,$0210,$0320,$0431,$00,$00
                  DC.W $00,$0333,$0222,$0111,$00,$00,$00,$00
                  DC.W $00,$00,$00,$0100,$0210,$0320,$00,$00
                  DC.W $00,$0222,$0111,$00,$00,$00,$00,$00
                  DC.W $00,$00,$00,$00,$0100,$0210,$00,$00
                  DC.W $00,$0111,$00,$00,$00,$00,$00,$00
                  DC.W $00,$00,$00,$00,$00,$0100,$00,$00

PALETTE12:        DC.W $00,$0112,$0223,$0334,$0445,$0556,$0667 ;Odyssey logo
                  DC.W $0777,$00,$0666,$0555,$0344,$0233,$0121,$11,$0747
                  DC.W $0111,$0223,$0334,$0445,$0556,$0667,$0777
                  DC.W $0777,$0111,$0777,$0666,$0455,$0344,$0232,$0122,$0757
                  DC.W $0222,$0334,$0445,$0556,$0667,$0777,$0777
                  DC.W $0777,$0222,$0777,$0777,$0566,$0455,$0343,$0233,$0767
                  DC.W $0333,$0445,$0556,$0667,$0777,$0777,$0777
                  DC.W $0777,$0333,$0777,$0777,$0677,$0566,$0454,$0344,$0777
                  DC.W $0444,$0556,$0667,$0777,$0777,$0777,$0777
                  DC.W $0777,$0444,$0777,$0777,$0777,$0677,$0565,$0455,$0777
                  DC.W $0555,$0667,$0777,$0777,$0777,$0777,$0777
                  DC.W $0777,$0555,$0777,$0777,$0777,$0777,$0676,$0566,$0777
                  DC.W $0666,$0777,$0777,$0777,$0777,$0777,$0777
                  DC.W $0777,$0666,$0777,$0777,$0777,$0777,$0777,$0677,$0777

PALETTE14:        DC.W $00,$0112,$0223,$0334,$0445,$0556,$0667,$0766 ;credits
                  DC.W $0411,$0532,$0753,$0542,$0521,$0310,$0200,$0100
                  DC.W $00,$01,$0112,$0223,$0334,$0445,$0556,$0655
                  DC.W $0300,$0421,$0642,$0431,$0410,$0200,$0100,$00
                  DC.W $00,$00,$01,$0112,$0223,$0334,$0445,$0544
                  DC.W $0200,$0310,$0531,$0320,$0300,$0100,$00,$00
                  DC.W $00,$00,$00,$01,$0112,$0223,$0334,$0433
                  DC.W $0100,$0200,$0420,$0210,$0200,$00,$00,$00
                  DC.W $00,$00,$00,$00,$01,$0112,$0223,$0322
                  DC.W $00,$0100,$0310,$0100,$0100,$00,$00,$00
                  DC.W $00,$00,$00,$00,$00,$01,$0112,$0211
                  DC.W $00,$00,$0200,$00,$00,$00,$00,$00
                  DC.W $00,$00,$00,$00,$00,$00,$01,$0100
                  DC.W $00,$00,$0100,$00,$00,$00,$00,$00

PALETTE16:        DC.W $0101,$0111,$0222,$0333,$0444,$0555,$0200,$0310 ;symb.
                  DC.W $0420,$0531,$10,$21,$12,$0224,$0335,$00
                  DC.W $0212,$0222,$0333,$0444,$0555,$0666,$0311,$0421
                  DC.W $0531,$0642,$0121,$0132,$0123,$0335,$0446,$0111
                  DC.W $0323,$0333,$0444,$0555,$0666,$0777,$0422,$0532
                  DC.W $0642,$0753,$0232,$0243,$0234,$0446,$0557,$0222
                  DC.W $0434,$0444,$0555,$0666,$0777,$0777,$0533,$0643
                  DC.W $0753,$0764,$0343,$0354,$0345,$0557,$0667,$0333
                  DC.W $0545,$0555,$0666,$0777,$0777,$0777,$0644,$0754
                  DC.W $0764,$0775,$0454,$0465,$0456,$0667,$0777,$0444
                  DC.W $0656,$0666,$0777,$0777,$0777,$0777,$0755,$0765
                  DC.W $0775,$0776,$0565,$0576,$0567,$0777,$0777,$0555
                  DC.W $0767,$0777,$0777,$0777,$0777,$0777,$0766,$0776
                  DC.W $0776,$0777,$0676,$0677,$0677,$0777,$0777,$0666

PALETTE17:        DS.W 16,$0666   ;white to blue
                  DS.W 16,$0555
                  DS.W 16,$0444
                  DS.W 16,$0333
                  DS.W 16,$0222
                  DS.W 16,$0112
                  DS.W 16,$02

PALETTE18:        DC.W $00,$0111,$0222,$0333,$0444,$0555,$0666,$0777 ;wabbit
                  DC.W $03,$14,$25,$36,$0147,$0300,$0522,$0643
                  DC.W $00,$00,$0111,$0222,$0333,$0444,$0555,$0666
                  DC.W $02,$03,$14,$25,$36,$0200,$0411,$0532
                  DC.W $00,$00,$00,$0111,$0222,$0333,$0444,$0555
                  DC.W $01,$02,$03,$14,$25,$0100,$0300,$0421
                  DC.W $00,$00,$00,$00,$0111,$0222,$0333,$0444
                  DC.W $00,$01,$02,$03,$14,$00,$0200,$0310
                  DC.W $00,$00,$00,$00,$00,$0111,$0222,$0333
                  DC.W $00,$00,$01,$02,$03,$00,$0100,$0200
                  DC.W $00,$00,$00,$00,$00,$00,$0111,$0222
                  DC.W $00,$00,$00,$01,$02,$00,$00,$0100
                  DC.W $00,$00,$00,$00,$00,$00,$00,$0111
                  DC.W $00,$00,$00,$00,$01,$00,$00,$00

PALETTE19:        DS.W 16,$0777   ;white to black
                  DS.W 16,$0666
                  DS.W 16,$0555
                  DS.W 16,$0444
                  DS.W 16,$0333
                  DS.W 16,$0222
                  DS.W 16,$0111

                  ENDPART
                  >PART 'Tables'

RANDOMI:          DC.W $C7,$01B8,$02A4,$033F,$35,$03B1,$034F,$0286,$1111
                  DC.W $7A,$8F82,$1302,$12,$0666,$5A12,$FF02,$3333,0

FILLED:           DS.L 16,-1

FNT_16X8_TAB:     DC.L 0,8,16,24,32,40,48,56,64,72,80,88,96,104,112,120,128,136
                  DC.L 144,152
                  DC.L 9*160+0,9*160+8,9*160+16,9*160+24,9*160+32,9*160+40
                  DC.L 9*160+48,9*160+56,9*160+64,9*160+72,9*160+80,9*160+88
                  DC.L 9*160+96,9*160+104,9*160+112,9*160+120,9*160+128
                  DC.L 9*160+136,9*160+144,9*160+152
FNT_16X8_CHAR:    DC.B 'ABCDEFGHIJKLMNOPQRSTUVWXYZ-+`!?()=:.@/, '
                  EVEN

FNT_8X8_TAB:      DC.L 0,1,8,9,16,17,24,25,32,33,40,41,48,49,56,57,64,65
                  DC.L 72,73,80,81,88,89,96,97,104,105,112,113,120,121
                  DC.L 128,129,136,137,144,145,152,153
FNT_8X8_TAB_B:    DC.L 0,1,8,9,16,17,24,25,32,33,40,41,48,49,56,57,64,65
                  DC.L 72,73,80,81,88,89,96,97,104,105,112,113,120,121
                  DC.L 128,129,136,137,144,145,152,153

FNT_8X8_CHAR:     DC.B 'ABCDEFGHIJKLMNOPQRSTUVWXYZ.,:;^()-"!?*@~'
                  DC.B 'abcdefghijklmnopqrstuvwxyz0123456789 '
                  EVEN

FNT_16SZ_TAB:     DC.L 0,8,16,24,32,40,48,56,64,72,80,88,96,104,112,120,128,136
                  DC.L 144,152,16*160,16*160+8,16*160+16,16*16+24
                  DC.L 16*160+32,16*160+40,16*160+48
                  DC.L 16*160+56,16*160+64,16*160+72,16*160+80,16*160+88
                  DC.L 16*160+96

FNT_16SZ_CHAR:    DC.B 'ABCDEFGHIJKLMNOPQRSTUVWXYZ?!.,:^ '
                  EVEN

BLUETAB:          DS.W 16,$02

ROCK_SPEED_TAB:
ADDIT             SET 500
                  REPT 180
                  DC.W ADDIT/10
ADDIT             SET ADDIT-1
                  ENDR
                  REPT 275
                  DC.W ADDIT/10
                  ENDR
                  REPT 320
                  DC.W ADDIT/10
ADDIT             SET ADDIT-1
                  ENDR
                  DC.W $7F7F

CRD_ZTAB:
ADDIT             SET 10
                  REPT 10*2
                  DC.W ADDIT
                  DC.W ADDIT
ADDIT             SET ADDIT-1
                  ENDR
                  REPT 10*2
                  DC.W ADDIT
                  DC.W ADDIT
ADDIT             SET ADDIT+1
                  ENDR
                  DC.W $7F7F

                  ENDPART
                  >PART 'Text'

TEXT_NUMBER1:     DC.L 12*9*128
TEXT1:            DC.B '    ODYSSEY     ',0
                  DC.B '   PRESENTS:    ',0
                  DC.B '      AN        ',0
                  DC.B '    ODYSSEY     ',0
                  DC.B 'CREATIVE DESIGN ',0
                  DC.B '   PRODUCTION   ',0
                  DC.B 'CODE AND DESIGN ',0
                  DC.B '    VULTURE     ',0
                  DC.B ' GRAPHIC DESIGN ',0
                  DC.B 'DIGITAL COOLNESS',0
                  DC.B '   SOUNDTRACK   ',0
                  DC.B '   SCAVENGER    ',0
                  DC.B 0
                  EVEN

TEXT1_YTAB:       DC.L 96*160+2*8
                  DC.L 96*160+2*8
                  DC.L 96*160+2*8
                  DC.L 88*160+2*8
                  DC.L 96*160+2*8
                  DC.L 104*160+2*8
                  DC.L 92*160+2*8
                  DC.L 100*160+2*8
                  DC.L 92*160+2*8
                  DC.L 100*160+2*8
                  DC.L 92*160+2*8
                  DC.L 100*160+2*8

;text in reverse!
TEXT_CREDITS:     DC.B 'YGRENYS',13 ;SYNERGY
                  DC.B 'YRTNES',13 ;SENTRY
                  DC.B 'STNAIG',13 ;GIANTS
                  DC.B 'WERC SOT',13 ;TOS-CREW
                  DC.B 'YACRA',13 ;ARCAY
                  DC.B 'ENILTOH',13 ;HOTLINE
                  DC.B '.M.A',13  ;A.M. (Animal Mine)
                  DC.B '.A.B.D',13 ;D.B.A.
                  DC.B 'TSER EHT',0 ;THE REST
                  EVEN

TEXT_CREDITS_LN:  DC.B '      Synergy Software Development      ',13
                  DC.B ' Thanks for your moral support, you guys',13
                  DC.B '   are some of the nicest in the scene  ',13
                  DC.B 0
                  DC.B '     Great party you guys organized!    ',13
                  DC.B '  Hi to Dull, Eagle, Toon and the rest  ',13
                  DC.B '   Hope to see you soon! (wanna bet?)   ',13
                  DC.B 0
                  DC.B '    We had a nice time at your party    ',13
                  DC.B ' Hi to Goof, Havoc, Corsair and others  ',13
                  DC.B '        Good luck with your demo!       ',13
                  DC.B 0
                  DC.B '    Hi Mr.Ni! still got your keyboard   ',13
                  DC.B '     isolated with that ST magazine?    ',13
                  DC.B '    Also hi to Insh-Allah, see you...   ',13
                  DC.B 0
                  DC.B ' Hi Arcay, do you remember us from the  ',13 ; ed.
                  DC.B 'Giants-TSE party? We liked your GIF-pics',13
                  DC.B '  Too bad we didn^t copy all 50 disks!  ',13
                  DC.B 0
                  DC.B ' Hi Sledge, enjoyed your company at the ',13
                  DC.B '              party in Breda            ',13
                  DC.B '                                        ',13
                  DC.B 0
                  DC.B '           Hi MC and Penguin            ',13
                  DC.B ' Sorry, we^ve got no more words than... ',13
                  DC.B '           nice meeting you!            ',13
                  DC.B 0
                  DC.B ' Yo Slimer, OTM and Bonus! Hope you guys',13
                  DC.B '   are still alive after reading the    ',13 ; ed.
                  DC.B '  article for Mag. 9 by D.C. and Havoc! ',13
                  DC.B 0
                  DC.B '  LowLife, ZX, Zigi, the Respectables,  ',13 ; ed.
                  DC.B 'all others on the Sentry party in Breda ',13
                  DC.B '   and everybody we forgot (ofcourse!)  ',13
                  DC.B 0

                  DC.B -1

                  EVEN
SECRET_CODE:      DC.B 'WABBIT'
                  DC.B 17|$80,30|$80,48|$80,48|$80,23|$80,20|$80
                  EVEN
                  ENDPART
                  >PART 'Preset variables'

BUFBASE:          DC.L SCREEN1BUF
OLDBUFBASE:       DC.L SCREEN2BUF
BUFBASE1:         DC.L SCREEN1BUF
BUFBASE2:         DC.L SCREEN2BUF
LOGBASE1:         DC.L SCREEN1+256
LOGBASE2:         DC.L SCREEN2+256

TEXT_CNT:         DC.B 60,60

                  ENDPART
                  >PART 'Disk Data'

                  EVEN

RAIN_PIC:         IBYTES 'RAIN.PI1',28800,34 ;180*160
HEAD1_PIC:        IBYTES 'HEAD.PI1',32034
HEAD2_PIC:        IBYTES 'HEAD2.PI1',32034
FONT16SZ_PIC:     IBYTES 'FONT16SZ.PI1',32000,34
SYMBIOSIS_PIC:    IBYTES 'SYMBLOGO.PI1',32000,34
WABBIT_PIC:       IBYTES 'WABBIT.PI1',32000,34
CRED_PIC:         IBYTES 'CRED.PI1',32034

CRD_TXTLN_YTAB:   IBYTES 'CRED_Y.TAB'
                  DC.W $7F7F
SINTAB:           IBYTES 'SIN.TAB'
COSTAB:           IBYTES 'SIN.TAB',10800,3600
                  IBYTES 'SIN.TAB',3600

SCAVY_SONG:       IBYTES 'E:\ODYSSEY.SNG'
                  EVEN
SCAVY_REPLAYER:   IBYTES 'E:\CM2_PLAY.BIN'
                  EVEN

                  ENDPART
* 3D script
                  >PART '3D script'

* Here are the 3D script commands, more info & examples below

C3D_OBJECT        EQU 0*4         ;+address (L) - Select object
C3D_SETX          EQU 1*4         ;+value   (W) - Set x position
C3D_SETY          EQU 2*4         ;+value   (W) - Set y position
C3D_SETZ          EQU 3*4         ;+value   (W) - Set z position
C3D_MOVEX         EQU 4*4         ;+value   (W) - Relative x position change
C3D_MOVEY         EQU 5*4         ;+value   (W) - Relative x position change
C3D_MOVEZ         EQU 6*4         ;+value   (W) - Relative y position change
C3D_SETROTX       EQU 7*4         ;+value   (W) - Set x rotation angle (x40)
C3D_SETROTY       EQU 8*4         ;+value   (W) - Set y rotation angle (x40)
C3D_SETROTZ       EQU 9*4         ;+value   (W) - Set z rotation angle (x40)
C3D_ROTX          EQU 10*4        ;+value   (W) - Relative x angle change (x40)
C3D_ROTY          EQU 11*4        ;+value   (W) - Relative y angle change (x40)
C3D_ROTZ          EQU 12*4        ;+value   (W) - Relative z angle change (x40)
C3D_COLOR         EQU 13*4        ;+value   (W) - Select palette (x16)
C3D_REPEAT        EQU 14*4        ;+value   (W) - Mark loop start (loop x times)
C3D_ENDREP        EQU 15*4        ;             - Mark loop end
C3D_START         EQU 16*4        ;             - Mark script start
C3D_RESTART       EQU 17*4        ;             - Restart script
C3D_SYNC          EQU 18*4        ;             - Screen synchronisation
C3D_PATHX         EQU 19*4        ;+address (L) - Select x path table
C3D_PATHY         EQU 20*4        ;+address (L) - Select y path table
C3D_PATHZ         EQU 21*4        ;+address (L) - Select z path table
C3D_PATHX_OFF     EQU 22*4        ;             - Ignore x path table
C3D_PATHY_OFF     EQU 23*4        ;             - Ignore y path table
C3D_PATHZ_OFF     EQU 24*4        ;             - Ignore z path table
C3D_MIRROR_ON     EQU 25*4        ;             - Mirror x,y,z on
C3D_MIRROR_OFF    EQU 26*4        ;             - Mirror x,y,z off

* Script example:      dc.w  C3D_SETX,-100   ;set x position to -100
*                      dc.w  C3D_PATHX       ;select x path
*                      dc.l  PATH            ;path address
*
* Object example: OBJ: dc.w  0,0,0
*                      dc.w  100,50,-75
*                      dc.w  80,80,80
*                      dc.w  $7F7F
*
* Path example:  PATH: dc.w  1,2,3,4,5,6,7,8,-8,-7,-6,-5,-4,-3,-2,-1,0
*                      dc.w  $7F7F
*
* Notes : - If you want to use animated objects, then mark each frames' end
*           with $7F80 and the last frame with $7F7F, the frames will be
*           shown in a loop now.
*         - When you end a path with $7F80 it will be turned off.
*         - When using a loop you shouldn't use the synchronisation command
*           (C3D_SYNC) because the C3D_ENDREP command has it built in already.
*         - Paths are relative, which means that the values found in the path-
*           table will be added to the x, y or z coordinates. When using a
*           negative value it will ofcourse be subtracted.
*         - Don't forget that a path only contains x, y or z values at the time.

SCRIPT3D_ROUT:    DC.L R3D_OBJECT,R3D_SETX,R3D_SETY,R3D_SETZ
                  DC.L R3D_MOVEX,R3D_MOVEY,R3D_MOVEZ
                  DC.L R3D_SETROTX,R3D_SETROTY,R3D_SETROTZ
                  DC.L R3D_ROTX,R3D_ROTY,R3D_ROTZ,R3D_COLOR
                  DC.L R3D_REPEAT,R3D_ENDREP,R3D_START,R3D_RESTART
                  DC.L R3D_SYNC,R3D_PATHX,R3D_PATHY,R3D_PATHZ
                  DC.L R3D_PATHXOFF,R3D_PATHYOFF,R3D_PATHZOFF
                  DC.L R3D_MIRROR_ON,R3D_MIRROR_OFF

                  ENDPART
                  >PART '* Start'
SCRIPT_3D:
                  DC.W C3D_START

                  ENDPART
                  >PART 'Triangle'

                  DC.W C3D_COLOR,$0111,$0222,$0333
                  DC.W C3D_OBJECT ;select object
                  DC.L OBJ3D_TRIANGLE

                  DC.W C3D_SETROTX,0
                  DC.W C3D_SETROTY,0
                  DC.W C3D_SETROTZ,0
                  DC.W C3D_SETX,0
                  DC.W C3D_SETY,-200
                  DC.W C3D_SETZ,500

                  DC.W C3D_PATHX
                  DC.L PATH3D_TRIANGLEX

                  DC.W C3D_REPEAT,110
                  DC.W C3D_MOVEY,2
                  DC.W C3D_ENDREP

                  DC.W C3D_REPEAT,300
                  DC.W C3D_ROTX,64
                  DC.W C3D_ROTY,82
                  DC.W C3D_ROTZ,100
                  DC.W C3D_ENDREP

                  DC.W C3D_REPEAT,200
                  DC.W C3D_ROTX,64
                  DC.W C3D_ROTY,82
                  DC.W C3D_ROTZ,100
                  DC.W C3D_MOVEY,2
                  DC.W C3D_ENDREP

                  DC.W C3D_PATHX_OFF

                  ENDPART
                  >PART 'Carpet'

                  DC.W C3D_COLOR,$0124,$0234,$0345
                  DC.W C3D_OBJECT ;select object
                  DC.L OBJ3D_CARPET

                  DC.W C3D_SETROTX,0
                  DC.W C3D_SETROTY,0
                  DC.W C3D_SETROTZ,0
                  DC.W C3D_SETX,0
                  DC.W C3D_SETY,380
                  DC.W C3D_SETZ,700

                  DC.W C3D_PATHX
                  DC.L PATH3D_TRIANGLEX

                  DC.W C3D_REPEAT,170
                  DC.W C3D_ROTX,64
                  DC.W C3D_ROTY,82
                  DC.W C3D_ROTZ,100
                  DC.W C3D_MOVEY,-2
                  DC.W C3D_ENDREP

                  DC.W C3D_REPEAT,250
                  DC.W C3D_ROTX,64
                  DC.W C3D_ROTY,82
                  DC.W C3D_ROTZ,100
                  DC.W C3D_ENDREP

                  DC.W C3D_REPEAT,250
                  DC.W C3D_ROTX,64
                  DC.W C3D_ROTY,82
                  DC.W C3D_ROTZ,100
                  DC.W C3D_MOVEY,-2
                  DC.W C3D_ENDREP

                  DC.W C3D_PATHX_OFF

                  ENDPART
                  >PART 'Cube 1'

                  DC.W C3D_COLOR,$0121,$0232,$0343
                  DC.W C3D_OBJECT ;select object
                  DC.L OBJ3D_CUBE1

                  DC.W C3D_MIRROR_ON

                  DC.W C3D_SETROTX,0
                  DC.W C3D_SETROTY,0
                  DC.W C3D_SETROTZ,0
                  DC.W C3D_SETX,0
                  DC.W C3D_SETY,-400
                  DC.W C3D_SETZ,700

                  DC.W C3D_PATHX
                  DC.L PATH3D_TRIANGLEX

                  DC.W C3D_REPEAT,200
                  DC.W C3D_ROTX,64
                  DC.W C3D_ROTY,82
                  DC.W C3D_ROTZ,100
                  DC.W C3D_MOVEY,2
                  DC.W C3D_ENDREP

                  DC.W C3D_REPEAT,350
                  DC.W C3D_ROTX,64
                  DC.W C3D_ROTY,82
                  DC.W C3D_ROTZ,100
                  DC.W C3D_ENDREP

                  DC.W C3D_REPEAT,230
                  DC.W C3D_ROTX,64
                  DC.W C3D_ROTY,82
                  DC.W C3D_ROTZ,100
                  DC.W C3D_MOVEY,2
                  DC.W C3D_ENDREP

                  DC.W C3D_PATHX_OFF
                  DC.W C3D_MIRROR_OFF

                  ENDPART
                  >PART 'Shuttle'

                  DC.W C3D_COLOR,$10,$10,$10
                  DC.W C3D_OBJECT ;select object
                  DC.L OBJ3D_SHUTTLE

                  DC.W C3D_PATHY  ;bump
                  DC.L PATH3D_SHUTTLE

                  DC.W C3D_SETROTX,0
                  DC.W C3D_SETROTY,0
                  DC.W C3D_SETROTZ,0
                  DC.W C3D_SETX,0
                  DC.W C3D_SETY,100
                  DC.W C3D_SETZ,18400
;fade in
                  DC.W C3D_SYNC
                  DC.W C3D_COLOR,$10,$10,$10
                  DC.W C3D_SYNC,C3D_SYNC,C3D_SYNC,C3D_SYNC
                  DC.W C3D_COLOR,$10,$10,$0121
                  DC.W C3D_SYNC,C3D_SYNC,C3D_SYNC,C3D_SYNC
                  DC.W C3D_COLOR,$10,$0121,$0232
                  DC.W C3D_SYNC,C3D_SYNC,C3D_SYNC,C3D_SYNC
                  DC.W C3D_COLOR,$0121,$0232,$0343
                  DC.W C3D_SYNC,C3D_SYNC,C3D_SYNC,C3D_SYNC

;far->close,right

                  DC.W C3D_REPEAT,146/2
                  DC.W C3D_MOVEX,-1
                  DC.W C3D_MOVEZ,-122
                  DC.W C3D_ROTX,160
                  DC.W C3D_ROTZ,124

                  DC.W C3D_SYNC

                  DC.W C3D_MOVEX,-2
                  DC.W C3D_MOVEZ,-122
                  DC.W C3D_ROTX,160
                  DC.W C3D_ROTZ,124
                  DC.W C3D_ENDREP
;rotate
                  DC.W C3D_REPEAT,4*25
                  DC.W C3D_ROTX,-80
                  DC.W C3D_ROTZ,20
                  DC.W C3D_ENDREP
;right->left
                  DC.W C3D_REPEAT,2*25
                  DC.W C3D_MOVEX,6
                  DC.W C3D_ROTX,40
                  DC.W C3D_ROTZ,160
                  DC.W C3D_ENDREP
;rotate
                  DC.W C3D_REPEAT,4*25
                  DC.W C3D_ROTX,-80
                  DC.W C3D_ROTZ,20
                  DC.W C3D_ENDREP
;close,left->far,middle
                  DC.W C3D_REPEAT,50
                  DC.W C3D_MOVEX,-1
                  DC.W C3D_MOVEZ,200
                  DC.W C3D_ROTX,160
                  DC.W C3D_ROTZ,124
                  DC.W C3D_ENDREP
;middle->left
                  DC.W C3D_REPEAT,50
                  DC.W C3D_MOVEX,25
                  DC.W C3D_MOVEZ,-200
                  DC.W C3D_ROTX,160
                  DC.W C3D_ROTZ,124
                  DC.W C3D_ENDREP

                  DC.W C3D_REPEAT,25
                  DC.W C3D_ENDREP

                  DC.W C3D_PATHY  ;bump
                  DC.L PATH3D_SHUTTLE2

;very close->close
                  DC.W C3D_SETX,0
                  DC.W C3D_SETY,-100
                  DC.W C3D_SETZ,200

                  DC.W C3D_REPEAT,50
                  DC.W C3D_MOVEZ,10
                  DC.W C3D_ENDREP
;rotate
                  DC.W C3D_REPEAT,16*25
                  DC.W C3D_ROTZ,144
                  DC.W C3D_ROTX,152
                  DC.W C3D_ENDREP
;close->far
                  DC.W C3D_REPEAT,200
                  DC.W C3D_MOVEZ,100
                  DC.W C3D_ROTZ,144
                  DC.W C3D_ROTX,152
                  DC.W C3D_ENDREP
;left
                  DC.W C3D_COLOR,$0121,$0232,$0343
                  DC.W C3D_SYNC,C3D_SYNC,C3D_SYNC,C3D_SYNC
                  DC.W C3D_COLOR,$10,$0121,$0232
                  DC.W C3D_SYNC,C3D_SYNC,C3D_SYNC,C3D_SYNC
                  DC.W C3D_COLOR,$10,$10,$0121
                  DC.W C3D_SYNC,C3D_SYNC,C3D_SYNC,C3D_SYNC
                  DC.W C3D_COLOR,$10,$10,$10
                  DC.W C3D_SYNC,C3D_SYNC,C3D_SYNC,C3D_SYNC

                  DC.W C3D_PATHY_OFF
                  ENDPART
                  >PART 'Wing'

                  DC.W C3D_COLOR,$0113,$0224,$0335
                  DC.W C3D_OBJECT ;select object
                  DC.L OBJ3D_WING

                  DC.W C3D_MIRROR_ON

                  DC.W C3D_SETROTX,0
                  DC.W C3D_SETROTY,0
                  DC.W C3D_SETROTZ,0
                  DC.W C3D_SETX,0
                  DC.W C3D_SETY,75
                  DC.W C3D_SETZ,4000

                  DC.W C3D_PATHY  ;bump
                  DC.L PATH3D_WING

                  DC.W C3D_REPEAT,240
                  DC.W C3D_MOVEZ,-15
                  DC.W C3D_ROTX,84
                  DC.W C3D_ROTZ,120
                  DC.W C3D_ENDREP

                  DC.W C3D_REPEAT,500
                  DC.W C3D_ROTX,84
                  DC.W C3D_ROTZ,120
                  DC.W C3D_ENDREP

                  DC.W C3D_REPEAT,240
                  DC.W C3D_MOVEZ,15
                  DC.W C3D_ROTX,84
                  DC.W C3D_ROTZ,120
                  DC.W C3D_ENDREP

                  DC.W C3D_REPEAT,100
                  DC.W C3D_MOVEZ,200
                  DC.W C3D_ENDREP

                  DC.W C3D_MIRROR_OFF
                  DC.W C3D_PATHY_OFF

                  ENDPART
                  >PART 'Ship'

                  DC.W C3D_COLOR,$03,$15,$27
                  DC.W C3D_OBJECT
                  DC.L OBJ3D_SHIP

                  DC.W C3D_SETX,0
                  DC.W C3D_SETY,3000
                  DC.W C3D_SETZ,18600
                  DC.W C3D_SETROTX,0
                  DC.W C3D_SETROTY,180*40
                  DC.W C3D_SETROTZ,180*40
;far->middle
                  DC.W C3D_REPEAT,57*2
                  DC.W C3D_MOVEZ,-65
                  DC.W C3D_ROTZ,280
                  DC.W C3D_ENDREP
;middle->close & fall
                  DC.W C3D_PATHY
                  DC.L PATH3D_SHIP

                  DC.W C3D_REPEAT,98*2
                  DC.W C3D_MOVEZ,-65
                  DC.W C3D_ROTZ,160
                  DC.W C3D_ENDREP
;close left->close middle
                  DC.W C3D_PATHY_OFF
                  DC.W C3D_SETX,-600
                  DC.W C3D_SETY,-120
                  DC.W C3D_SETZ,300
                  DC.W C3D_SETROTX,0
                  DC.W C3D_SETROTY,0
                  DC.W C3D_SETROTZ,180*40

                  DC.W C3D_REPEAT,70
                  DC.W C3D_MOVEX,8
                  DC.W C3D_MOVEZ,5
                  DC.W C3D_ENDREP

                  DC.W C3D_PATHX
                  DC.L PATH3D_SHIPX

                  DC.W C3D_REPEAT,400
                  DC.W C3D_ROTX,60
                  DC.W C3D_ROTZ,-170
                  DC.W C3D_ENDREP

                  DC.W C3D_PATHZ
                  DC.L PATH3D_FLYUP

                  DC.W C3D_REPEAT,20
                  DC.W C3D_ROTX,60
                  DC.W C3D_ROTZ,-170
                  DC.W C3D_ENDREP

                  DC.W C3D_REPEAT,30
                  DC.W C3D_ROTX,60
                  DC.W C3D_ROTZ,-170
                  DC.W C3D_ENDREP

                  DC.W C3D_PATHY
                  DC.L PATH3D_SHIP_B

                  DC.W C3D_REPEAT,150
                  DC.W C3D_ROTX,60
                  DC.W C3D_ROTZ,-170
                  DC.W C3D_ENDREP

                  DC.W C3D_PATHZ_OFF
                  DC.W C3D_PATHY_OFF

                  ENDPART
                  >PART 'Ball'

                  DC.W C3D_COLOR,$22,$33,$44
                  DC.W C3D_OBJECT ;select object
                  DC.L OBJ3D_BALL

                  DC.W C3D_PATHY
                  DC.L PATH3D_SHUTTLE ;bump
                  DC.W C3D_PATHZ
                  DC.L PATH3D_BALLZ ;bump

                  DC.W C3D_SETROTX,0
                  DC.W C3D_SETROTY,0
                  DC.W C3D_SETROTZ,0
                  DC.W C3D_SETX,0
                  DC.W C3D_SETY,150
                  DC.W C3D_SETZ,4800

                  DC.W C3D_REPEAT,200
                  DC.W C3D_ROTX,80
                  DC.W C3D_ROTY,90
                  DC.W C3D_MOVEZ,-20
                  DC.W C3D_ENDREP

                  DC.W C3D_PATHX
                  DC.L PATH3D_BALLX

                  DC.W C3D_REPEAT,516
                  DC.W C3D_ROTX,80
                  DC.W C3D_ROTY,90
                  DC.W C3D_ENDREP

                  DC.W C3D_REPEAT,100
                  DC.W C3D_ROTX,80
                  DC.W C3D_ROTY,90
                  DC.W C3D_MOVEZ,150
                  DC.W C3D_ENDREP

                  DC.W C3D_PATHX_OFF
                  DC.W C3D_PATHY_OFF
                  DC.W C3D_PATHZ_OFF

                  ENDPART
                  >PART 'Surreal'

                  DC.W C3D_OBJECT ;select object
                  DC.L OBJ3D_SURREAL
                  DC.W C3D_COLOR,$0765,$0775,$0775

                  DC.W C3D_MIRROR_ON

                  DC.W C3D_SETROTX,0
                  DC.W C3D_SETROTY,0
                  DC.W C3D_SETROTZ,0
                  DC.W C3D_SETX,0
                  DC.W C3D_SETY,-50
                  DC.W C3D_SETZ,500

                  DC.W C3D_PATHX
                  DC.L PATH3D_SURREALX
                  DC.W C3D_PATHY
                  DC.L PATH3D_SURREALY
                  DC.W C3D_PATHZ
                  DC.L PATH3D_SURREALZ

                  DC.W C3D_REPEAT,25
                  DC.W C3D_ROTX,600
                  DC.W C3D_ROTY,120
                  DC.W C3D_MOVEZ,-10
                  DC.W C3D_ENDREP

                  DC.W C3D_COLOR,$0654,$0764,$0774

                  DC.W C3D_REPEAT,25
                  DC.W C3D_ROTX,500
                  DC.W C3D_ROTY,120
                  DC.W C3D_ENDREP

                  DC.W C3D_COLOR,$0543,$0653,$0763

                  DC.W C3D_REPEAT,25
                  DC.W C3D_ROTX,400
                  DC.W C3D_ROTY,120
                  DC.W C3D_ENDREP

                  DC.W C3D_COLOR,$0432,$0542,$0652

                  DC.W C3D_REPEAT,25
                  DC.W C3D_ROTX,300
                  DC.W C3D_ROTY,120
                  DC.W C3D_ENDREP

                  DC.W C3D_COLOR,$0321,$0431,$0541

                  DC.W C3D_REPEAT,25
                  DC.W C3D_ROTX,250
                  DC.W C3D_ROTY,120
                  DC.W C3D_ENDREP

                  DC.W C3D_REPEAT,800
                  DC.W C3D_ROTX,200
                  DC.W C3D_ROTY,120
                  DC.W C3D_ENDREP

                  DC.W C3D_REPEAT,100
                  DC.W C3D_ROTX,200
                  DC.W C3D_ROTY,120
                  DC.W C3D_MOVEY,-4
                  DC.W C3D_ENDREP

                  DC.W C3D_MIRROR_OFF
                  DC.W C3D_PATHX_OFF
                  DC.W C3D_PATHY_OFF
                  DC.W C3D_PATHZ_OFF

                  ENDPART
                  >PART 'Wheel'

                  DC.W C3D_COLOR,$0211,$0322,$0533
                  DC.W C3D_OBJECT ;select object
                  DC.L OBJ3D_WHEEL

                  DC.W C3D_MIRROR_ON
                  DC.W C3D_PATHY
                  DC.L PATH3D_WHEELY

                  DC.W C3D_SETROTX,0
                  DC.W C3D_SETROTY,0
                  DC.W C3D_SETROTZ,0
                  DC.W C3D_SETX,0
                  DC.W C3D_SETY,5
                  DC.W C3D_SETZ,5300

                  DC.W C3D_REPEAT,98
                  DC.W C3D_ROTX,140
                  DC.W C3D_ROTY,120
                  DC.W C3D_MOVEZ,-50
                  DC.W C3D_ENDREP

                  DC.W C3D_REPEAT,100
                  DC.W C3D_ROTX,140
                  DC.W C3D_ROTY,120
                  DC.W C3D_MOVEZ,1
                  DC.W C3D_ENDREP

                  DC.W C3D_REPEAT,400
                  DC.W C3D_ROTX,140
                  DC.W C3D_ROTY,120
                  DC.W C3D_ENDREP

                  DC.W C3D_REPEAT,4
                  DC.W C3D_ROTX,140
                  DC.W C3D_ROTY,120
                  DC.W C3D_MOVEY,-5
                  DC.W C3D_ENDREP
                  DC.W C3D_COLOR,$0211,$0322,$0533
                  DC.W C3D_REPEAT,4
                  DC.W C3D_ROTX,140
                  DC.W C3D_ROTY,120
                  DC.W C3D_MOVEY,-5
                  DC.W C3D_ENDREP
                  DC.W C3D_COLOR,$0101,$0211,$0422
                  DC.W C3D_REPEAT,4
                  DC.W C3D_ROTX,140
                  DC.W C3D_ROTY,120
                  DC.W C3D_MOVEY,-5
                  DC.W C3D_ENDREP
                  DC.W C3D_COLOR,$01,$0101,$0312
                  DC.W C3D_REPEAT,4
                  DC.W C3D_ROTX,140
                  DC.W C3D_ROTY,120
                  DC.W C3D_MOVEY,-5
                  DC.W C3D_ENDREP
                  DC.W C3D_COLOR,$01,$01,$0201
                  DC.W C3D_REPEAT,4
                  DC.W C3D_ROTX,140
                  DC.W C3D_ROTY,120
                  DC.W C3D_MOVEY,-5
                  DC.W C3D_ENDREP
                  DC.W C3D_COLOR,$01,$01,$0101
                  DC.W C3D_REPEAT,4
                  DC.W C3D_ROTX,140
                  DC.W C3D_ROTY,120
                  DC.W C3D_MOVEY,-5
                  DC.W C3D_ENDREP
                  DC.W C3D_COLOR,$01,$01,$01
                  DC.W C3D_REPEAT,40
                  DC.W C3D_ROTX,140
                  DC.W C3D_ROTY,120
                  DC.W C3D_MOVEY,-5
                  DC.W C3D_ENDREP

                  DC.W C3D_MIRROR_OFF
                  DC.W C3D_PATHY_OFF

                  ENDPART
                  >PART 'Oval'

                  DC.W C3D_OBJECT ;select object
                  DC.L OBJ3D_OVAL
                  DC.W C3D_COLOR,$0777,$0777,$0777

                  DC.W C3D_MIRROR_ON
                  DC.W C3D_PATHY
                  DC.L PATH3D_OVALY
                  DC.W C3D_PATHX
                  DC.L PATH3D_OVALX
                  DC.W C3D_PATHZ
                  DC.L PATH3D_OVALZ

                  DC.W C3D_SETROTX,0
                  DC.W C3D_SETROTY,0
                  DC.W C3D_SETROTZ,0
                  DC.W C3D_SETX,-30
                  DC.W C3D_SETY,65
                  DC.W C3D_SETZ,860

                  DC.W C3D_REPEAT,4
                  DC.W C3D_ROTX,140
                  DC.W C3D_ROTY,120
                  DC.W C3D_ENDREP
                  DC.W C3D_COLOR,$0676,$0677,$0677
                  DC.W C3D_REPEAT,4
                  DC.W C3D_ROTX,140
                  DC.W C3D_ROTY,120
                  DC.W C3D_ENDREP
                  DC.W C3D_COLOR,$0575,$0577,$0577
                  DC.W C3D_REPEAT,4
                  DC.W C3D_ROTX,140
                  DC.W C3D_ROTY,120
                  DC.W C3D_ENDREP
                  DC.W C3D_COLOR,$0464,$0476,$0477
                  DC.W C3D_REPEAT,4
                  DC.W C3D_ROTX,140
                  DC.W C3D_ROTY,120
                  DC.W C3D_ENDREP
                  DC.W C3D_COLOR,$0353,$0365,$0376
                  DC.W C3D_REPEAT,4
                  DC.W C3D_ROTX,140
                  DC.W C3D_ROTY,120
                  DC.W C3D_ENDREP
                  DC.W C3D_COLOR,$0242,$0254,$0265
                  DC.W C3D_REPEAT,4
                  DC.W C3D_ROTX,140
                  DC.W C3D_ROTY,120
                  DC.W C3D_ENDREP
                  DC.W C3D_COLOR,$0131,$0143,$0154
                  DC.W C3D_REPEAT,4
                  DC.W C3D_ROTX,140
                  DC.W C3D_ROTY,120
                  DC.W C3D_ENDREP
                  DC.W C3D_COLOR,$20,$32,$43

                  DC.W C3D_REPEAT,400
                  DC.W C3D_ROTX,140
                  DC.W C3D_ROTY,120
                  DC.W C3D_ENDREP

                  DC.W C3D_REPEAT,200
                  DC.W C3D_ROTX,140
                  DC.W C3D_ROTY,120
                  DC.W C3D_MOVEZ,50
                  DC.W C3D_ENDREP

                  DC.W C3D_REPEAT,4
                  DC.W C3D_ROTX,140
                  DC.W C3D_ROTY,120
                  DC.W C3D_ENDREP
                  DC.W C3D_COLOR,$11,$21,$32
                  DC.W C3D_REPEAT,4
                  DC.W C3D_ROTX,140
                  DC.W C3D_ROTY,120
                  DC.W C3D_ENDREP
                  DC.W C3D_COLOR,$01,$11,$21
                  DC.W C3D_REPEAT,4
                  DC.W C3D_ROTX,140
                  DC.W C3D_ROTY,120
                  DC.W C3D_ENDREP
                  DC.W C3D_COLOR,$01,$01,$11
                  DC.W C3D_REPEAT,4
                  DC.W C3D_ROTX,140
                  DC.W C3D_ROTY,120
                  DC.W C3D_ENDREP
                  DC.W C3D_COLOR,$01,$01,$01
                  DC.W C3D_REPEAT,4
                  DC.W C3D_ROTX,140
                  DC.W C3D_ROTY,120
                  DC.W C3D_ENDREP

                  DC.W C3D_SETX,300
                  DC.W C3D_SETY,0
                  DC.W C3D_SETZ,0
                  DC.W C3D_SYNC
                  DC.W C3D_SYNC

                  DC.W C3D_PATHX_OFF
                  DC.W C3D_PATHY_OFF
                  DC.W C3D_PATHZ_OFF
                  DC.W C3D_MIRROR_OFF

                  ENDPART
                  >PART 'Walk 1'

                  DC.W C3D_COLOR,$0200,$0300,$0400
                  DC.W C3D_OBJECT ;select object
                  DC.L OBJ3D_WALK

                  DC.W C3D_PATHY
                  DC.L PATH3D_WALK

                  DC.W C3D_SETROTX,0
                  DC.W C3D_SETROTY,35*40
                  DC.W C3D_SETROTZ,0
                  DC.W C3D_SETX,-400
                  DC.W C3D_SETY,0
                  DC.W C3D_SETZ,2800

                  DC.W C3D_REPEAT,135
                  DC.W C3D_MOVEX,9
                  DC.W C3D_MOVEZ,-18
                  DC.W C3D_ENDREP

                  DC.W C3D_PATHY_OFF

                  ENDPART
                  >PART 'Walk 2'

                  DC.W C3D_COLOR,$0200,$0300,$0400
                  DC.W C3D_OBJECT ;select object
                  DC.L OBJ3D_WALK

                  DC.W C3D_PATHY
                  DC.L PATH3D_WALK

                  DC.W C3D_SETROTX,0
                  DC.W C3D_SETROTY,180*40
                  DC.W C3D_SETROTZ,0
                  DC.W C3D_SETX,400
                  DC.W C3D_SETY,0
                  DC.W C3D_SETZ,400

                  DC.W C3D_REPEAT,80
                  DC.W C3D_MOVEX,-12
                  DC.W C3D_ENDREP

                  DC.W C3D_PATHY_OFF

                  ENDPART
                  >PART 'Walk 3'

                  DC.W C3D_COLOR,$0200,$0300,$0400
                  DC.W C3D_OBJECT ;select object
                  DC.L OBJ3D_WALK

                  DC.W C3D_PATHY
                  DC.L PATH3D_WALK

                  DC.W C3D_SETROTX,0
                  DC.W C3D_SETROTY,0
                  DC.W C3D_SETROTZ,0
                  DC.W C3D_SETX,-400
                  DC.W C3D_SETY,0
                  DC.W C3D_SETZ,400

                  DC.W C3D_REPEAT,80
                  DC.W C3D_MOVEX,12
                  DC.W C3D_ENDREP

                  DC.W C3D_PATHY_OFF

                  ENDPART
                  >PART 'Arrow 1'

                  DC.W C3D_COLOR,$22,$33,$44
                  DC.W C3D_OBJECT ;select object
                  DC.L OBJ3D_ARROW

                  DC.W C3D_SETROTX,0
                  DC.W C3D_SETROTY,0
                  DC.W C3D_SETROTZ,0
                  DC.W C3D_SETX,-500
                  DC.W C3D_SETY,30
                  DC.W C3D_SETZ,800

                  DC.W C3D_REPEAT,100
                  DC.W C3D_MOVEX,24
                  DC.W C3D_ROTX,320
                  DC.W C3D_ENDREP

                  ENDPART
                  >PART 'Walk 2'

                  DC.W C3D_COLOR,$0200,$0300,$0400
                  DC.W C3D_OBJECT ;select object
                  DC.L OBJ3D_WALK

                  DC.W C3D_PATHY
                  DC.L PATH3D_WALK

                  DC.W C3D_SETROTX,0
                  DC.W C3D_SETROTY,180*40
                  DC.W C3D_SETROTZ,0
                  DC.W C3D_SETX,400
                  DC.W C3D_SETY,0
                  DC.W C3D_SETZ,400

                  DC.W C3D_REPEAT,80
                  DC.W C3D_MOVEX,-12
                  DC.W C3D_ENDREP

                  DC.W C3D_PATHY_OFF

                  ENDPART
                  >PART 'Arrow 2'

                  DC.W C3D_COLOR,$22,$33,$44
                  DC.W C3D_OBJECT ;select object
                  DC.L OBJ3D_ARROW

                  DC.W C3D_SETROTX,0
                  DC.W C3D_SETROTY,180*40
                  DC.W C3D_SETROTZ,0
                  DC.W C3D_SETX,500
                  DC.W C3D_SETY,30
                  DC.W C3D_SETZ,800

                  DC.W C3D_REPEAT,8
                  DC.W C3D_MOVEX,-24
                  DC.W C3D_ROTX,-320
                  DC.W C3D_ENDREP

                  DC.W C3D_REPEAT,20
                  DC.W C3D_ROTZ,-50
                  DC.W C3D_ENDREP

                  DC.W C3D_REPEAT,30
                  DC.W C3D_MOVEX,-34
                  DC.W C3D_ROTX,-320
                  DC.W C3D_ENDREP

                  DC.W C3D_REPEAT,20
                  DC.W C3D_MOVEX,-54
                  DC.W C3D_ROTX,-320
                  DC.W C3D_ENDREP

                  ENDPART
                  >PART 'Dummy'

                  DC.W C3D_OBJECT
                  DC.L OBJ3D_DUMMY

                  DC.W C3D_SETX,1000
                  DC.W C3D_SETY,1000
                  DC.W C3D_SETZ,0
                  DC.W C3D_SYNC
                  DC.W C3D_SYNC

                  ENDPART
                  >PART '* End'
;loop
                  DC.W C3D_RESTART

                  ENDPART
* 3D objects
                  >PART 'Triangle'
OBJ3D_TRIANGLE:
                  DC.W -100,0,-100
                  DC.W -50,0,0
                  DC.W 0,0,100
                  DC.W 50,0,0
                  DC.W 100,0,-100
                  DC.W 0,0,-100

                  DC.W $7F7F

PATH3D_TRIANGLEX: DC.W -10,-10,-9,-9,-8,-8,-7,-7,-6,-6,-5,-5,-4,-4,-3,-3
                  DC.W -2,-2,-1,-1,0,0
                  DC.W 1,1,2,2,3,3,4,4,5,5,6,6,7,7,8,8,9,9,10,10
                  DC.W 10,10,9,9,8,8,7,7,6,6,5,5,4,4,3,3,2,2,1,1,0,0
                  DC.W -1,-1,-2,-2,-3,-3,-4,-4,-5,-5,-6,-6,-7,-7,-8,-8
                  DC.W -9,-9,-10,-10
                  DC.W $7F7F

                  ENDPART
                  >PART 'Carpet'
OBJ3D_CARPET:
                  DC.W -100,0,100
                  DC.W -50,0,100
                  DC.W 0,0,100
                  DC.W 50,0,100
                  DC.W 100,0,100

                  DC.W -100,0,50
                  DC.W -50,0,50
                  DC.W 50,0,50
                  DC.W 100,0,50

                  DC.W -100,0,0
                  DC.W -50,0,0
                  DC.W 50,0,0
                  DC.W 100,0,0

                  DC.W -100,0,-50
                  DC.W -50,0,-50
                  DC.W 50,0,-50
                  DC.W 100,0,-50

                  DC.W -100,0,-100
                  DC.W -50,0,-100
                  DC.W 0,0,-100
                  DC.W 50,0,-100
                  DC.W 100,0,-100

                  DC.W $7F7F

                  ENDPART
                  >PART 'Cube 1'
OBJ3D_CUBE1:
                  DC.W -100,-100,-100
                  DC.W -50,-100,-100
                  DC.W 0,-100,-100
                  DC.W 50,-100,-100
                  DC.W 100,-100,-100

                  DC.W 100,-100,-50
                  DC.W 100,-100,0
                  DC.W 100,-100,50

                  DC.W -100,-100,100
                  DC.W -50,-100,100
                  DC.W 0,-100,100
                  DC.W 50,-100,100
                  DC.W 100,-100,100

                  DC.W -100,-100,-50
                  DC.W -100,-100,0
                  DC.W -100,-100,50

                  DC.W -100,-50,-100
                  DC.W -100,0,-100
                  DC.W -100,50,-100

                  DC.W 100,-50,-100
                  DC.W 100,0,-100
                  DC.W 100,50,-100

                  DC.W $7F7F

                  ENDPART
                  >PART 'Surreal'

OBJ3D_SURREAL:    DC.W 0,0,0
                  DC.W 10,0,0
                  DC.W 20,0,0
                  DC.W 30,0,0
                  DC.W 40,0,0
                  DC.W 50,0,0

                  DC.W 0,10,0
                  DC.W 0,20,0
                  DC.W 0,30,0
                  DC.W 0,40,0
                  DC.W 0,50,0

                  DC.W 0,0,10
                  DC.W 0,0,20
                  DC.W 0,0,30
                  DC.W 0,0,40
                  DC.W 0,0,50

                  DC.W 10,5,50
                  DC.W 20,10,50
                  DC.W 30,15,50
                  DC.W 40,20,50
                  DC.W 50,25,50

                  DC.W 10,50,5
                  DC.W 20,50,10
                  DC.W 30,50,15
                  DC.W 40,50,20
                  DC.W 50,50,25

                  DC.W 50,5,10
                  DC.W 50,10,20
                  DC.W 50,15,30
                  DC.W 50,20,40
                  DC.W 50,25,50

                  DC.W 50,10,5
                  DC.W 50,20,10
                  DC.W 50,30,15
                  DC.W 50,40,20
                  DC.W 50,50,25

                  DC.W $7F7F

PATH3D_SURREALX:  DC.W -10,-9,-8,-7,-6,-5,-4,-3,-2,-1,0
                  DC.W 1,2,3,4,5,6,7,8,9,10,9,8,7,6,5,4,3,2,1,0
                  DC.W -1,-2,-3,-4,-5,-6,-7,-8,-9
                  DC.W $7F7F

PATH3D_SURREALY:
                  DC.W 0,1,2,3,4,5,6,7,8,9,10,9,8,7,6,5,4,3,2,1,0
                  DC.W -1,-2,-3,-4,-5,-6,-7,-8,-9
                  DC.W -10,-9,-8,-7,-6,-5,-4,-3,-2,-1
                  DC.W $7F7F

PATH3D_SURREALZ:  DC.W 0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20
                  DS.W 80
                  REPT 25
                  DC.W 100,100,100,0,-100,-100,-100,0
                  ENDR
                  DC.W -20,-19,-18,-17,-16,-15,-14,-13,-12,-11,-10
                  DC.W -9,-8,-7,-6,-5,-4,-3,-2,-1
                  DC.W $7F7F

                  ENDPART
                  >PART 'Shuttle'
OBJ3D_SHUTTLE:
;*Shuttle
;2
                  DC.W -200,2,0
                  DC.W -150,2,150
                  DC.W 0,2,200
                  DC.W 150,2,150
                  DC.W 200,2,0
                  DC.W 150,2,-150
                  DC.W 0,2,-200
                  DC.W -150,2,-150
;1.5
                  DC.W -150,3,0
                  DC.W -113,3,113
                  DC.W 0,3,150
                  DC.W 113,3,113
                  DC.W 150,3,0
                  DC.W 113,3,-113
                  DC.W 0,3,-150
                  DC.W -113,3,-113
;1
                  DC.W -100,5,0
                  DC.W -75,5,75
                  DC.W 0,5,100
                  DC.W 75,5,75
                  DC.W 100,5,0
                  DC.W 75,5,-75
                  DC.W 0,5,-100
                  DC.W -75,5,-75
;3/4
                  DC.W -75,10,0
                  DC.W -56,10,56
                  DC.W 0,10,75
                  DC.W 56,10,56
                  DC.W 75,10,0
                  DC.W 56,10,-56
                  DC.W 0,10,-75
                  DC.W -56,10,-56
;1/2
                  DC.W -50,20,0
                  DC.W -38,20,38
                  DC.W 0,20,50
                  DC.W 38,20,38
                  DC.W 50,20,0
                  DC.W 38,20,-38
                  DC.W 0,20,-50
                  DC.W -38,20,-38
;1/4
                  DC.W -25,40,0
                  DC.W -19,40,19
                  DC.W 0,40,25
                  DC.W 19,40,19
                  DC.W 25,40,0
                  DC.W 19,40,-19
                  DC.W 0,40,-25
                  DC.W -19,40,-19
;2:1/4
                  DC.W -19,-30,19
                  DC.W 19,-30,19
                  DC.W 19,-30,-19
                  DC.W -19,-30,-19
;2:1/2
                  DC.W -50,-10,0
;                  DC.W -38,-10,38
                  DC.W 0,-10,50
;                  DC.W 38,-10,38
                  DC.W 50,-10,0
;                  DC.W 38,-10,-38
                  DC.W 0,-10,-50
;                  DC.W -38,-10,-38

                  DC.W 0,-45,0

                  DC.W $7F7F

PATH3D_SHUTTLE:
;Y - Bumb
                  DC.W 0,-1,-2,-3,-4,-5,-6,-7,-8,-9,-10,-11,-12,-13,-14,-15
                  DC.W -16,-17,-18,-19,-20,-21,-22,-23,-24,-25,-26,-27,-28
                  DC.W 28,27,26
                  DC.W 25,24,23,22,21,20,19,18,17,16,15,14,13,12,11,10,9,8
                  DC.W 7,6,5,4,3,2,1
                  DC.W $7F7F

PATH3D_SHUTTLE2:
;Y - Bumb
                  DC.W 0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20
                  DC.W 21,22,23,24,25,26,27,28
                  DC.W -28,-27,-26,-25,-24,-23,-22,-21,-20,-19,-18,-17,-16
                  DC.W -15,-14,-13,-12,-11,-10,-9,-8,-7,-6,-5,-4,-3,-2,-2,-1
                  DC.W $7F7F

PATH3D_SHUTTLE2Z:
;Z - Move
                  DC.W -1,-1,-1,-2,-2,-2,-3,-3,-3,-4,-4,-4,-5,-5,-5,-6,-6,-6
                  DC.W -7,-7,-7,-8,-8,-8,-9,-9,-9,-10,-10,-10,-11,-11,-11
                  DC.W -12,-12,-13,-13,-14,-14,-15,-15,-16,-16
                  DS.W 40,-16
                  DC.W -15,-15,-15,-14,-14,-14,-13,-13,-13,-12,-12,-12
                  DC.W -11,-11,-11,-10,-10,-10,-9,-9,-9,-8,-8,-8,-7,-7,-7
                  DC.W -6,-6,-6,-5,-5,-5,-4,-4,-4,-3,-3,-3,-2,-2,-2,-1,-1,-1
                  DC.W $7F80      ;stop
PATH3D_SHUTTLE2Z2:
;Z - Move
                  DC.W 1,1,1,2,2,2,3,3,3,4,4,4,5,5,5,6,6,6
                  DC.W 7,7,7,8,8,8,9,9,9,10,10,10,11,11,11
                  DC.W 12,12,12,13,13,13,14,14,14,15,15,15
                  DC.W 16,16,16,17,17,17,18,18,18,19,19,19
                  DC.W 20,20,20,21,21,21,22,22,22,23,23,23
                  DS.W 40,24
                  DC.W 22,22,22,21,21,21,20,20,20,19,19,19,18,18,18
                  DC.W 17,17,17,16,16,16,15,15,15,14,14,14,13,13,13
                  DC.W 12,12,12,11,11,11,10,10,10,9,9,9,8,8,8,7,7,7
                  DC.W 6,6,6,5,5,5,4,4,4,3,3,3,2,2,2,1,1,1

                  DC.W $7F80      ;stop

PATH3D_SHUTTLE2Y:
;Y - Move
                  DC.W -1,-1,-1,-2,-2,-2,-3,-3,-3,-4,-4,-4,-5,-5,-5
                  DC.W -6,-6,-6,-5,-5,-5,-4,-4,-4,-3,-3,-3,-2,-2,-2,-1,-1,-1
                  DC.W $7F80      ;stop

                  ENDPART
                  >PART 'Wing'
OBJ3D_WING:
                  DC.W 0,0,0
                  DC.W 1,10,0
                  DC.W 2,20,0
                  DC.W 3,30,0
                  DC.W 4,40,0
                  DC.W 6,50,0
                  DC.W 8,60,0
                  DC.W 12,70,0
                  DC.W 16,80,0
                  DC.W 24,90,0
                  DC.W 32,100,0
                  DC.W 48,110,0

                  DC.W 1,0,10
                  DC.W 2,0,20
                  DC.W 3,0,30
                  DC.W 4,0,40
                  DC.W 6,0,50
                  DC.W 8,0,60
                  DC.W 12,0,70
                  DC.W 16,0,80
                  DC.W 24,0,90
                  DC.W 32,0,100
                  DC.W 48,0,110
                  DC.W 64,0,120

                  DC.W 1,10,10
                  DC.W 2,20,20
                  DC.W 3,30,30
                  DC.W 4,40,40
                  DC.W 6,50,50
                  DC.W 8,60,60
                  DC.W 12,70,70
                  DC.W 16,80,80
                  DC.W 24,90,90
                  DC.W 32,100,100
                  DC.W 48,110,110

                  DC.W $7F7F

PATH3D_WING:      DC.W -1,-1,-2,-2,-3,-3,-4,-4,-5,-5,-6,-6,-7,-7,-8,-8
                  DC.W -9,-9,-10,-10,-11,-11,-12,-12,-13,-13,-14,-14
                  DC.W -15,-15,15,15
                  DC.W 14,14,13,13,12,12,11,11,10,10,9,9,8,8,7,7,6,6,5,5
                  DC.W 4,4,3,3,2,2,1,1,0,0
                  DC.W $7F7F
                  ENDPART
                  >PART 'Ship'
OBJ3D_SHIP:
;* Ship
;left wing
                  DC.W 0,0,-75
                  DC.W 20,0,-75
                  DC.W 40,0,-75
                  DC.W 60,0,-75
                  DC.W 80,0,-75

                  DC.W 92,0,-75
                  DC.W 84,0,-50
                  DC.W 76,0,-25
                  DC.W 68,0,0
                  DC.W 60,0,25
                  DC.W 52,0,50
                  DC.W 44,0,75
                  DC.W 36,0,100

;right wing
                  DC.W -20,0,-75
                  DC.W -40,0,-75
                  DC.W -60,0,-75
                  DC.W -80,0,-75

                  DC.W -92,0,-75
                  DC.W -84,0,-50
                  DC.W -76,0,-25
                  DC.W -68,0,0
                  DC.W -60,0,25
                  DC.W -52,0,50
                  DC.W -44,0,75
                  DC.W -36,0,100
;nose
                  DC.W -5,0,175
                  DC.W -15,0,165
                  DC.W -25,0,145
                  DC.W -35,0,125

                  DC.W 5,0,175
                  DC.W 15,0,165
                  DC.W 25,0,145
                  DC.W 35,0,125

                  DC.W 0,0,175
                  DC.W 0,15,150
                  DC.W 0,25,125
                  DC.W 0,30,100
;window
                  DC.W -10,27,75
                  DC.W -20,21,87
                  DC.W -30,12,100

                  DC.W 10,27,75
                  DC.W 20,21,87
                  DC.W 30,12,100
;back
                  DC.W 0,30,75
                  DC.W 0,30,50
                  DC.W 0,30,25
;tail
                  DC.W 0,30,0
                  DC.W 0,35,-25
                  DC.W 0,45,-50
                  DC.W 0,60,-75
                  DC.W 0,80,-100
                  DC.W 0,60,-100
                  DC.W 0,40,-100
;outlet
;                  DC.W -20,40,-100
                  DC.W -40,40,-95
                  DC.W -60,35,-89
                  DC.W -80,20,-82

;                  DC.W 20,40,-100
                  DC.W 40,40,-95
                  DC.W 60,35,-89
                  DC.W 80,20,-82
                  DC.W $7F7F

PATH3D_SHIP:
;Y - Fall down
ADDIT             SET -1
                  REPT 200
                  DC.W ADDIT,ADDIT,ADDIT,ADDIT
ADDIT             SET ADDIT-1
                  ENDR
                  DC.W $7F7F

PATH3D_SHIP_B:
;Y - Fly up
ADDIT             SET 1
                  REPT 99
                  DC.W ADDIT
ADDIT             SET ADDIT+1
                  ENDR
                  REPT 50
                  DC.W ADDIT
                  ENDR
                  DC.W $7F7F

PATH3D_FLYUP:
;Y -
                  DC.W 1,2,3,4,5,6,7,8,9,10,12,14,16,18,20
                  DC.W 25,30,35,40,45,50,55,60,65,70,75,80,85,90,95,100,105
                  DC.W 110,115,120,125
                  DS.W 1000,130
                  DC.W $7F7F

PATH3D_SHIPX:
;X - Move left/right

                  DC.W -10,-10
                  DC.W -9,-9,-8,-8,-7,-7,-6,-6,-5,-5,-4,-4,-3,-3,-2,-2,-1,-1
                  DC.W 0,0
                  DC.W 1,1,2,2,3,3,4,4,5,5,6,6,7,7,8,8,9,9,10,10
                  DC.W 9,9,8,8,7,7,6,6,5,5,4,4,3,3,2,2,1,1,0,0
                  DC.W -1,-1,-2,-2,-3,-3,-4,-4,-5,-5,-6,-6,-7,-7,-8,-8,-9,-9
                  DC.W $7F7F

                  ENDPART
                  >PART 'Ball'
OBJ3D_BALL:       IBYTES 'BALL.3DO'

PATH3D_BALLZ:
;Z - Bumb
                  DC.W -10,-10,-11,-11,-12,-12,-13,-13,-14,-14
                  DC.W -15,-15,-16,-16,-17,-17,-18,-18,-19,-19
                  DC.W 19,19,18,18,17,17,16,16,15,15,14,14,13,13
                  DC.W 12,12,11,11,10,10,9,9,8,8,7,7,6,6,5,5,4,4,3,3,2,2
                  DC.W 1,1
                  DC.W 0,0,-1,-1,-2,-2,-3,-3,-4,-4,-5,-5,-6,-6,-7,-7
                  DC.W -8,-8,-9,-9
;                  DC.W -8,-8,-9,-9,-10,-10,-11,-11,-12,-12,-13,-13,-14,-14
                  DC.W $7F7F

PATH3D_BALLX:
;X - Bumb
                  DC.W 0,-1,-2,-3,-4,-5,-6,-7,-8,-9,-10,-11,-12,-13,-14,-15
                  DC.W -16,-17,-18,-19
                  DC.W 19,18,17,16,15,14,13,12,11,10,9,8
                  DC.W 7,6,5,4,3,2,1

                  DC.W 0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15
                  DC.W 16,17,18,19
                  DC.W -19,-18,-17,-16,-15,-14,-13,-12
                  DC.W -11,-10,-9,-8,-7,-6,-5,-4,-3,-2,-1

                  DC.W 0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15
                  DC.W 16,17,18,19
                  DC.W -19,-18,-17,-16,-15,-14,-13,-12
                  DC.W -11,-10,-9,-8,-7,-6,-5,-4,-3,-2,-1

                  DC.W 0,-1,-2,-3,-4,-5,-6,-7,-8,-9,-10,-11,-12,-13,-14,-15
                  DC.W -16,-17,-18,-19
                  DC.W 19,18,17,16,15,14,13,12,11,10,9,8
                  DC.W 7,6,5,4,3,2,1

                  DC.W $7F7F

                  ENDPART
                  >PART 'Walk'
OBJ3D_WALK:       IBYTES 'WALK.3DA'

PATH3D_WALK:
*Y-run
                  DC.W 11,10,9,8,7,6,5,4,3,2,1
                  DC.W 0,-1,-2,-3,-4,-5,-6,-7,-8,-9,-10,-11
                  DC.W $7F7F
                  ENDPART
                  >PART 'Wheel'
OBJ3D_WHEEL:
                  DC.W 0,0,0
                  DC.W 50,0,0
                  DC.W 100,0,0
                  DC.W 150,0,0

                  DC.W -150,50,0
                  DC.W -100,50,0
                  DC.W -50,50,0
                  DC.W 0,50,0
                  DC.W 50,50,0
                  DC.W 100,50,0
                  DC.W 150,50,0

                  DC.W -100,100,0
                  DC.W -50,100,0
                  DC.W 0,100,0
                  DC.W 50,100,0
                  DC.W 100,100,0

                  DC.W -50,150,0
                  DC.W 0,150,0
                  DC.W 50,150,0

;2
                  DC.W 0,0,25
                  DC.W 0,0,50
                  DC.W 0,0,75
                  DC.W 0,0,100
                  DC.W 0,0,125

                  DC.W -50,0,125
                  DC.W -37,37,125
                  DC.W 0,50,125
                  DC.W 37,37,125
                  DC.W 50,0,125
                  DC.W 37,-37,125
                  DC.W 0,-50,125
                  DC.W -37,-37,125

                  DC.W 25,0,0
                  DC.W 0,25,0
                  DC.W 0,0,25

                  DC.W $7F7F

PATH3D_WHEELY:
                  DC.W 0,0,-1,-1,-2,-2,-3,-3,-4,-4,-5,-5,-6,-6,-7,-7,-8,-8,-9,-9
                  DC.W -10,-10,-11,-11,-12,-12
                  DC.W 12,12,11,11,10,10,9,9,8,8,7,7,6,6,5,5,4,4,3,3,2,2,1,1
                  DC.W $7F7F

                  ENDPART
                  >PART 'Oval'
OBJ3D_OVAL:
                  DC.W -100,0,25
                  DC.W -75,75,25
                  DC.W 0,100,25
                  DC.W 75,75,25
                  DC.W 100,0,25
                  DC.W 75,-75,25
                  DC.W 0,-100,25
                  DC.W -75,-75,25

                  DC.W -75,0,75
                  DC.W -55,55,75
                  DC.W 0,75,75
                  DC.W 55,55,75
                  DC.W 75,0,75
                  DC.W 55,-55,75
                  DC.W 0,-75,75
                  DC.W -55,-55,75

                  DC.W -50,0,100
                  DC.W -38,38,100
                  DC.W 0,50,100
                  DC.W 38,38,100
                  DC.W 50,0,100
                  DC.W 38,-38,100
                  DC.W 0,-50,100
                  DC.W -38,-38,100

                  DC.W -25,0,112
                  DC.W -18,18,112
                  DC.W 0,25,112
                  DC.W 18,18,112
                  DC.W 25,0,112
                  DC.W 18,-18,112
                  DC.W 0,-25,112
                  DC.W -18,-18,112
;
                  DC.W 0,0,118
                  DC.W 0,0,138
                  DC.W 0,0,158
                  DC.W 0,0,178

                  DC.W $7F7F

PATH3D_OVALY:
                  DC.W 0,0,-1,-1,-2,-2,-3,-3,-4,-4,-5,-5,-6,-6,-7,-7,-8,-8
                  DC.W -9,-9,-10,-10,-11,-11,-12,-12,-13,-13
                  DC.W 13,13,12,12,11,11,10,10,9,9,8,8,7,7,6,6,5,5,4,4,3,3
                  DC.W 2,2,1,1
                  DC.W $7F7F

PATH3D_OVALX:     DC.W 13,13,12,12,11,11,10,10,9,9,8,8,7,7,6,6,5,5
                  DC.W 4,4,3,3,2,2,1,1
                  DC.W 0,0,-1,-1,-2,-2,-3,-3,-4,-4,-5,-5,-6,-6,-7,-7,-8,-8
                  DC.W -9,-9,-10,-10,-11,-11,-12,-12,-13,-13
                  DC.W -12,-12,-11,-11,-10,-10,-9,-9,-8,-8,-7,-7,-6,-6
                  DC.W -5,-5,-4,-4,-3,-3,-2,-2,-1,-1,0,0
                  DC.W 1,1,2,2,3,3,4,4,5,5,6,6,7,7,8,8,9,9,10,10,11,11
                  DC.W 12,12
                  DC.W $7F7F

PATH3D_OVALZ:     DC.W -1,-2,-3,-4,-5,-6,-7,-8,-9,-10,-11,-12,-13,-14,-15,-16
                  DC.W -17,-18,-19,-20
                  DC.W -19,-18,-17,-16,-15,-14,-13,-12,-11,-10,-9,-8,-7,-6,-5
                  DC.W -4,-3,-2,-1,0
                  DC.W 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20
                  DC.W 19,18,17,16,15,14,13,12,11,10,9,8,7,6,5,4,3,2,1,0
                  DC.W $7F7F

                  ENDPART
                  >PART 'Arrow'
OBJ3D_ARROW:
                  DC.W -100,0,0
                  DC.W -75,0,0
                  DC.W -50,0,0
                  DC.W -25,0,0
                  DC.W 0,0,0
                  DC.W 25,0,0
                  DC.W 50,0,0
                  DC.W 75,0,0
                  DC.W 100,0,0

                  DC.W -75,10,0
                  DC.W -100,30,0
                  DC.W -75,-10,0
                  DC.W -100,-30,0
                  DC.W -55,10,0
                  DC.W -80,30,0
                  DC.W -55,-10,0
                  DC.W -80,-30,0

                  DC.W 90,5,0
                  DC.W 80,20,0
                  DC.W 90,-5,0
                  DC.W 80,-20,0

                  DC.W $7F7F
                  ENDPART
                  >PART 'Dummy'
OBJ3D_DUMMY:
                  DC.W $7F7F

                  ENDPART
* 3D text
                  >PART 'Text'

;'
'=sync, '	'+val(.b)=delay, ''=exit
;                      '........................................'
TEXT3D:           DC.B '	9'
                  DC.B '  We^d like to have your attention for	9'
                  DC.B 'this beautiful triangle, which consists	9'
                  DC.B '       of a huge amount of balls.      	9'
                  DC.B '                                 
'
                  DC.B ' This object contains even more balls, 	9'
                  DC.B '             not suprising...         	9'
                  DC.B '  Let^s get serious, all objects rotate	9'
                  DC.B 'around x,y or z-axis, or any combination	9'
                  DC.B '                                        
'
                  DC.B '      How do you like this original     	9'
                  DC.B 'and completely NOT stereotype object?	9'
                  DC.B ' Ofcourse the limits of our imagination	9'
                  DC.B '         haven^t been reached...       	9'
                  DC.B '      We^re just generally nuts...
'
                  DC.B '   Now lets add a little more depth...	9'
                  DC.B '       We^re pretty satisfied with    	9'
                  DC.B '        the perspective, though...	9'
                  DC.B 'As you can see we can also apply gravity	9'
                  DC.B '     but as this is a surreal world,    	9'
                  DC.B '   no problem messing around with it...	9'
                  DC.B '                                        
'
                  DC.B ' Now it^s time for some surreal objects	9'
                  DC.B '   This object is some sort of copy of 	9'
                  DC.B '   Vulture^s mind, nice impression, eh?	9'
                  DC.B '       It^s cortex is screwed up,      	9'
                  DC.B '  let^s try to untangle it a little...	9'
                  DC.B '                                      
'
                  DC.B '         Now that should do it!	N'
                  DC.B '                               
'
                  DC.B '   Here we^ve got a very weird ball,	9'
                  DC.B '      it bounces onto a couple of   	9'
                  DC.B '            invisible walls...   	9'
                  DC.B '                              
'
                  DC.B ' This object wasn^t that hard to design	9'
                  DC.B '   after all, even though it consists  	9' ; ed.
                  DC.B '           of bended phases...       	9'
                  DC.B 'I hope you don^t find it too spastic...	9'
                  DC.B '                                       
'
                  DC.B '   By the way, except the ball, and a  	9' ; ed.
                  DC.B ' later on following object, I designed	9'
                  DC.B 'all objects by typing in the coordinates	9' ; ed.
                  DC.B ' in my assembler (you know, DC.W ...)    	9'
                  DC.B '                                     
'
                  DC.B ' I hope you understand that it is hard	9'
                  DC.B 'to design original objects and show them	9'
                  DC.B '          in an original way...         	9'
                  DC.B '                                        
'
                  DC.B 'It^s time for the last and humorous part	9'
                  DC.B '                                        



'
                  DC.B 0
                  EVEN

                  ENDPART

                  BSS
                  >PART 'New stack space'
                  DS.L 1024
STACK:            DS.L 132
                  ENDPART
                  >PART 'Variables'

OLDSP:            DS.L 1
OLDSSP:           DS.L 1
RETURN_ADDRESS:   DS.L 1

BSS_START:                                ;stuff before here won't be cleared

LOGBASE:          DS.L 1
OLDLOGBASE:       DS.L 1
VS:               DS.W 1
SCR_SWAP:         DS.W 1
SPACE_SW:         DS.B 1
SCANLINE:         DS.B 1
USER_TIMERB_ADDR: DS.L 1
USER_TIMERB_LINES:DS.W 1

FADEMODE:         DS.W 1
FADELEN:          DS.W 1
FADESPEED:        DS.W 1
FADEADR:          DS.L 1

OLD_KEY:          DS.W 1
KEYBUF_ADDR:      DS.L 1

TEXT_FADE_DELAY:  DS.B 1
TEXT_DRAW_SW:     DS.B 1
TEXT_DRAW_ONOFF:  DS.B 1
TEXT_ALLDELAY:    DS.B 1
TEXT_CLR_CNT:     DS.B 1
                  EVEN
TEXT_FADE_ADDR:   DS.L 1
TEXT_FADE_END:    DS.L 1
TEXT_OFFSET:      DS.L 1
TEXT_SEQ:         DS.W 1
TEXT_YADDR:       DS.L 1
TEXT_NUMBER:      DS.L 1

MUSIC_SW:         DS.B 1
                  EVEN

GROUNDCOL_3D:     DS.W 1

COORDBUF_ADDR_3D: DS.L 1
COORDBUF_OADDR_3D:DS.L 1
SCRIPT3D_ADDR:    DS.L 1
SCRIPT3D_NEXTVBL: DS.W 1
SCRIPT3D_REPEAT:  DS.W 1
SCRIPT3D_LPADDR:  DS.L 1
SCRIPT3D_PATHX:   DS.L 1
SCRIPT3D_PATHXST: DS.L 1
SCRIPT3D_PATHY:   DS.L 1
SCRIPT3D_PATHYST: DS.L 1
SCRIPT3D_PATHZ:   DS.L 1
SCRIPT3D_PATHZST: DS.L 1
SCRIPT3D_START:   DS.L 1

TEXT3D_ADDR:      DS.L 1
TEXT3D_X:         DS.W 1
TEXT3D_DELAY:     DS.W 1
TEXT3D_DELAYSW:   DS.W 1
TEXT3D_FLAG:      DS.W 1

ROCK_SPEED_ADDR:  DS.L 1
ROCK_SPEED:       DS.W 1
ROCK_XMIN:        DS.W 1
ROCK_YMIN:        DS.W 1
ROCK_XMAX:        DS.W 1
ROCK_YMAX:        DS.W 1
FLY_DONE:         DS.W 1

CREDITS_TEXT_ADDR:DS.L 1
CREDITS_TXTLN_ADR:DS.L 1
CREDITS_TXTLN_Y:  DS.L 1
CREDITS_TXTLN_OY: DS.L 1
CREDITS_TLN_Y_ADR:DS.L 1
CREDITS_TEXT_SEQ: DS.W 1
CREDITS_CHARS:    DS.W 1
CREDITS_COUNTER:  DS.W 1
CREDITS_FADESW:   DS.W 1
CREDITS_DONE:     DS.W 1
CRED_X:           DS.W 1
CRED_Y:           DS.W 1
CRED_Z:           DS.W 1
CRED_XOFFS:       DS.W 1
CRED_YOFFS:       DS.W 1
CRED_ZOFFS:       DS.W 1
CRED_ROTX:        DS.W 1
CRED_ROTY:        DS.W 1
CRED_ROTZ:        DS.W 1
CRED_ZTAB_ADDR:   DS.L 1

SAVED7:           DS.L 1
                  ENDPART
                  >PART 'Buffers'
                  EVEN

                  DS.B 512        ;for sure
SCREEN1:          DS.B 260*160
                  DS.B 16*160+256 ;for unclipped sprites
                  DS.B 512        ;for sure
SCREEN2:          DS.B 260*160
                  DS.B 16*160+256 ;for unclipped sprites
                  DS.B 512

FADEBUF:          DS.W 16*11
PALETTE:          DS.W 16+2
PALETTE_SAVE:     DS.W 16
MULU_160_TAB:     DS.W 216
KEYBUF:           DS.B 6

GENERAL_BUFFER:   DS.L 64000
                  DS.L 32000
BSS_END:          DS.L 16

* Sequence 2

SCREEN1BUF        EQU GENERAL_BUFFER ;4096
SCREEN2BUF        EQU GENERAL_BUFFER+4096 ;4096
RAIN_DROP_XY      EQU GENERAL_BUFFER+8192 ;2048*4
RAIN_DOT_XY       EQU GENERAL_BUFFER+12288 ;2048*4
RAIN_XY           EQU GENERAL_BUFFER+16384 ;512*4
RANDOM8           EQU GENERAL_BUFFER+18432 ;80*2
RAIN_SPRITES      EQU GENERAL_BUFFER+18592 ;64*320+8*160+256, raindrop preshifts
RAIN_GBUF         EQU GENERAL_BUFFER+40608 ;n

* Sequence 3/4/5

COORDBUF_3D1      EQU GENERAL_BUFFER ;1024
COORDBUF_3D2      EQU GENERAL_BUFFER+1024 ;1024
BALL8SHIFTS       EQU GENERAL_BUFFER+1024*2 ;65536 (256 sizes)

* Sequence 4

ROCK16SHIFTS      EQU GENERAL_BUFFER+1024*2+432 ;131072 (16 sizes+masks)
ROCK16SHIFTBUF    EQU GENERAL_BUFFER+133552 ;256
ROCK_COORD        EQU GENERAL_BUFFER+133808 ;1024 (x,y,z)

* Sequence 5

CREDITS_SHIFT_BUF EQU GENERAL_BUFFER+1024*2 ;256
CREDITS_TXTLN_BUF EQU GENERAL_BUFFER+1024*2+256 ;
CREDITS_TEXT_BUF  EQU GENERAL_BUFFER+2304+6400 ;8chrs*256bytes*16shifts*6sizes

                  ENDPART
END_BSS:
                  END
