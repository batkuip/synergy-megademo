
**********************************************************
**                                                      **
**      Crapman                                         **
**      A game for real heroes...                       **
**                                                      **
**      Who knows where the road may lead us,           **
**      only a fool would say.                          **
**      who knows if we'll meet along the way.          **
**      -- (Alan Parsons project, La Sagrada familia)   **
**                                                      **
**********************************************************

              path 'D:\CRAPMAN\'

showp         equ 0
gvar          equ 0
showxy        equ 0
bonusxy       equ 0
showc         equ 0                     ;1=cheat on, 0=cheat off
nlives        equ 2

              opt O+

              PART 'constants'
system        equ 0

              ifne system
              default 1
              output 'D:\CRAPMAN.PRG'
              else
              default 2
              output 'D:\CRAPMAN.SYN'
              endc

              endpart
              >PART 'base'

              ifne system
                bsr.s   go_super
                bsr     clear_bss
                lea     stack,sp
                lea     ustack,a0
                move    a0,usp
                bsr.s   save_regs
                bsr     clear_regs
                bsr     flush_keyboard
                jsr     main
                bsr     clear_regs
                bsr     rest_regs
                bsr     flush_keyboard
                bra.s   go_user

              opt O-

go_super:       clr.l   -(sp)
                move.w  #32,-(sp)
                trap    #1
                addq.l  #6,sp
                move.l  d0,user_stack+2
                move    usp,a0
                move.l  a0,o_usp
                rts

o_usp:        ds.l 1

go_user:        move    #$2300,sr
                movea.l o_usp,a0
                move    a0,usp
user_stack:     pea     0
                move.w  #32,-(sp)
                trap    #1
                addq.l  #6,sp
                clr.w   -(sp)
                trap    #1

              opt O+

save_regs:      lea     old_regs,a0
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

rest_regs:      lea     old_regs,a0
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

clear_regs:     lea     $fffffa00.w,a0
                lea     rte_rout(pc),a1
                moveq   #0,d0

                movep.w d0,$0007(a0)
                movep.l d0,$0013(a0)
                movep.l d0,$001b(a0)
                move.b  #$40,$0017(a0)
                move.l  a1,$00000060.w
                move.l  a1,$00000068.w
                move.l  a1,$00000070.w
                move.l  a1,$00000110.w
                move.l  a1,$00000114.w
                move.l  a1,$00000118.w
                move.l  a1,$00000120.w
                move.l  a1,$00000134.w
                move.l  #trap0_rout,$00000080.w
                rts
trap0_rout:     rtr

              else

                move.l  (sp),return_adr

                lea     stack,sp
                lea     ustack,a0
                move    a0,usp
                bsr.s   clear_bss
                bsr.s   flush_keyboard
                jsr     main
exit2:          move    #$2700,sr
                movea.l return_adr(pc),a0
                jmp     (a0)

return_adr:   ds.l 1
              endc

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

flush_keyboard: btst    #0,$fffffc00.w
                beq.s   no_flush
                move.b  $fffffc02.w,d0
                bra.s   flush_keyboard
no_flush:       rts

rte_rout:       rte
              endpart

main:
              ifne system
                moveq   #-1,d0
                move.l  d0,-(sp)
                move.l  d0,-(sp)
                move.l  d0,-(sp)
                move.w  #16,-(sp)
                trap    #14
                lea     14(sp),sp
                movea.l d0,a0
                move.l  (a0),keyboardtabelptr ;voor alle keyboards
                clr.b   $00000300.w
              else
                move.l  $00000222.w,keyboardtabelptr ;voor alle keyboards
              endc

                move.b  $ffff8209.w,random1+3 ;extra randommerigheid
                bsr     fade_away
                move    #$2700,sr

                lea     muisuit,a0      ; muisuit, IKBD stoppen
                moveq   #1,d0
                jsr     sendikbd

                move.l  #screenpos,d0   ; schermen staan in bss
                clr.b   d0
                move.l  d0,screen
                move.l  d0,screenx
                lsr.w   #8,d0
                stop    #$2300
                move.l  d0,$ffff8200.w
                clr.b   $ffff8260.w

                lea     $ffff8240.w,a1
                moveq   #7,d0
paletl:         clr.l   (a1)+
                dbra    d0,paletl

                lea     $fffffa00.w,a0
                move.b  #2,$ffff820a.w  ; 50 hz
                move.l  #keyboard,$00000118.w
                move.l  #rte,$00000120.w
                move.l  #rte,$00000070.w

                move.b  #1,$0007(a0)
                move.b  #1,$0013(a0)
                move.b  #%01000000,$0009(a0)
                move.b  #%01000000,$0015(a0)
                bclr    #3,$0017(a0)

                bsr     loaddat
                jsr     init

                lea     keyaan,a0       ; Joyevent reporting
                moveq   #0,d0
                jsr     sendikbd

                move.l  #vbl,$00000070.w
                move    #$2300,sr


loop:
                tst.w   vblflag
                beq.s   loop
                clr.w   vblflag

                bsr     scroller        ;>=attractmode
                bsr     begin           ;==beginmode
                bsr     introfade       ;==intropicture
                bsr     intropiccie     ;==intropicture
                bsr     alienerase
                bsr     deletepuntje
                bsr     start           ;==drawmode
                bsr     options         ;>=attractmode,<drawmode
                bsr     attract         ;==attractmode
                jsr     kaart           ;==mapmode
                jsr     end_sequence    ;==endmode
                bsr     movieplay       ;==moviemode
                bsr     moviet          ;==movietitle
                bsr     printscore      ;>=mapmode
                bsr     bonus           ;<>pausemode
                bsr     checkcollision  ;==playmode
                bsr     gotcha          ;==playmode
                bsr     movegsts        ;==playmode
                bsr     movecm          ;==playmode
                bsr     movebonus       ;==playmode
                bsr     printbonus      ;==playmode
                bsr     printcm         ;==playmode
                jsr     printgst        ;==playmode
                jsr     nextrandom
                bsr     gameover        ;==gameovermode+playmode , moet voor nextlevel
                bsr     nextlevel       ;==betweenlevels ,  moet voor checknext
                bsr     extra           ;==playmode
                bsr     bonuslevel      ;==playmode
                bsr     checknext       ;==playmode
                bsr     highscore       ;==hiscoremode
                bsr     stct            ;==stopthiscrazything
                bsr     join            ;==playmode
                bsr     pause           ;==playmode + pausemode
                bsr     bonuscollision  ;==playmode
                bsr     language        ;==languageselect
                bsr     muselect        ;==musicsfxslect
                bsr     musonoff
                bsr     inputsel
                jsr     instructies     ;==instructiemode
                bsr     stopit1         ;==stopit
                bsr     backtomainmenu  ;==btmm
                bsr     checkie         ;musiek

                tst.w   cheatmode
                beq.s   noshow

                cmpi.b  #$38,key
                bne.s   .lkj
                moveq   #0,d0
                move.l  #1000000,d1
                bsr     addscore
                moveq   #1,d0
                move.l  #1000000,d1
                bsr     addscore
.lkj:
                cmpi.b  #$70,key
                bne.s   noshow
cheatie:                                ;move.w  #$0444,$ffff8240.w
                move.w  #0,aantalpuntjes
                move.w  #8,movietimer
noshow:

                moveq   #0,d0
loop1:          tst.w   vblflag
                beq.s   loop1
                clr.w   vblflag
                dbra    d0,loop1

                lea     screen,a0
                move.b  2(a0),$ffff8203.w
                move.b  1(a0),$ffff8201.w
                move.l  screen,zscrn_on
                movea.l screen,a0
                cmpa.l  screenx,a0
                bne.s   x1
                addi.l  #32000,screen
                bra.s   x2
x1:             subi.l  #32000,screen
x2:
                move.w  newx,realx
                move.l  bonus_col_ptr,sequence_bonus+4 ;vanwege flikkering *B*

                tst.w   exitflag
                bne.s   x_exit
                cmpi.b  #1,key          ; ESC is exit, alleen als attmode
                bne     loop
                move.w  #btmm,gamestate
                move.w  #8,btmmteller
                bra     loop

x_exit:         moveq   #7,d0
                lea     $ffff8240.w,a0  ; alle kleuren zwart
clrcol:         clr.l   (a0)+
                dbra    d0,clrcol

                ori     #$0700,sr

                moveq   #cm2_shutdown,d0
                jsr     sound_handler

                lea     muisaan,a0
                moveq   #0,d0
                jsr     sendikbd
                rts

fade_away:    >PART ''
                movem.l $ffff8240.w,d0-d7
                movem.l d0-d7,start_up_pal
                lea     start_up_pal,a0
                bsr     transformcolors0
                lea     bsscolors,a0
                moveq   #8-1,d7
col:            stop    #$2300
                movem.l (a0)+,d0-d6/a1
                movem.l d0-d6/a1,$ffff8240.w
                dbra    d7,col
                stop    #$2300
                lea     bsscolors,a0
                move.w  #8*16-1,d0
colxc:          clr.w   (a0)+
                dbra    d0,colxc
                rts

start_up_pal: ds.w 16

              endpart
              >PART 'Musiek sjaggie'
checkie:        tst.b   startmusinactive
                bne.s   sjaggie
                moveq   #cm2_check_fade_out,d0
                jsr     sound_handler
                tst.w   d0
                bne     sjaggie
                move.w  new_song,d1
                moveq   #cm2_play_song,d0
                jsr     sound_handler
                st      startmusinactive
sjaggie:        rts

startmusinactive:dc.w -1
new_song:     dc.w 6

              endpart
              >PART 'Keyboard emulation'
key_emulate:    lea     keyboardblock,a0
                moveq   #0,d0
                move.b  $0048(a0),d1    ;up
                and.b   #%00000001,d1
                or.b    d1,d0
                move.b  $0050(a0),d1    ;down
                and.b   #%00000010,d1
                or.b    d1,d0
                move.b  $004b(a0),d1    ;left
                and.b   #%00000100,d1
                or.b    d1,d0
                move.b  $004d(a0),d1    ;right
                and.b   #%00001000,d1
                or.b    d1,d0
                move.b  space(a0),d1    ;fire
                and.b   #%10000000,d1
                or.b    d1,d0
                move.b  d0,joykey

;                cmpi.w  #playmode,gamestate
;                beq     yes_repeat2
;                cmp.b   old_joykey,d0
;                bne     yes_repeat
;                subq.w  #1,joykeydelay
;                bmi.s   yes_repeat
;                clr.b   joykey
                rts
yes_repeat:     move.w  #4,joykeydelay
                move.b  d0,old_joykey
yes_repeat2:    move.b  d0,joykey
                rts

old_joykey:   ds.w 1
joykeydelay:  ds.w 1
              endpart
              >PART 'Screenscroller'
scroller:       cmpi.w  #attractmode,gamestate
                bge.s   scroller1
                rts

scroller1:      clr.w   whosup
                clr.w   split
                move.w  player1y,d0
                move.w  player2y,d1
                addq.w  #4+4,d0         ;+4 vanwege rand, +4 vanwege lengte
                addq.w  #4+4,d1
                cmp.w   d0,d1           ; d0 moet <= d1 zijn
                bge.s   noswap
                exg     d0,d1
                move.w  #1,whosup

noswap:         move.w  d1,d2
                sub.w   d0,d2           ; d2 is nou het verschil tussen p1 en p2
                cmp.w   #playerdistlim,d2 ; Verschil te groot?
                bgt.s   separate        ; Dan screensplit
                lsr.w   #1,d2           ; d2/2
                sub.w   d2,d1           ; trek verschil van hoogste af
                sub.w   #playerdistlim,d1
                bpl.s   noboundary1     ; Schuift onderkant speelveld van scherm af?
                moveq   #0,d1           ; Ja, bijstellen

noboundary1:    move.w  templimiet,d2
                sub.w   #2*playerdistlim,d2
                cmp.w   d1,d2
                bge.s   noboundary2     ; Schuift bovenkant speelveld van scherm?
                move.w  d2,d1           ; Bijstellen.

noboundary2:    ext.l   d1
                lea     scherm1,a1
                lsl.w   #5,d1
                adda.w  d1,a1
                add.l   d1,d1
                add.l   d1,d1
                adda.l  d1,a1
                move.l  a1,bgp1
                lea     160*100(a1),a1
                move.l  a1,bgp2
                bra.s   buildscreen

separate:       move.w  #1,split
                sub.w   #playerylim,d0
                bpl.s   sep1
                moveq   #0,d0

sep1:           move.w  templimiet,d2
                sub.w   #playerdistlim,d2
                sub.w   #playerylim,d1
                cmp.w   d1,d2
                bge.s   sep2
                move.w  d2,d1

sep2:           tst.w   d0              ; Is afstand < playerdistlim
                bne.s   sep3
                cmp.w   #playerdistlim,d1
                bge.s   sep3
                move.w  #playerdistlim,d1
                clr.w   split
sep3:           cmp.w   d1,d2
                bne.s   sep4
                move.w  d1,d2
                sub.w   d0,d2
                cmp.w   #playerdistlim,d2
                bgt.s   sep4            ; bge
                move.w  d1,d0
                sub.w   #playerdistlim,d0
                clr.w   split

sep4:           ext.l   d0              ;mulu   #160,d0
                ext.l   d1
                lea     scherm1,a1
                movea.l a1,a0
                lsl.w   #5,d0
                adda.w  d0,a0
                add.l   d0,d0
                add.l   d0,d0
                adda.l  d0,a0
                move.l  a0,bgp1
                lsl.w   #5,d1
                adda.w  d1,a1
                add.l   d1,d1
                add.l   d1,d1
                adda.l  d1,a1
                move.l  a1,bgp2

buildscreen:    movea.l bgp1(pc),a0
                movea.l screen,a1
                moveq   #32,d0
fl0:
ofs           set 0
              rept 10
                movem.l (a0)+,d1-d7/a2-a6
                movem.l d1-d7/a2-a6,ofs(a1)
ofs           set ofs+12*4
              endr
                lea     12*4*10(a1),a1
                dbra    d0,fl0

                moveq   #4,d0
fl1:
              rept 8
                move.l  (a0)+,(a1)+
              endr
                dbra    d0,fl1

                move.w  #(100*5)-1,d1
                movea.l bgp2(pc),a0
fl2:
              rept 8
                move.l  (a0)+,(a1)+
              endr
                dbra    d1,fl2

                tst.w   split
                beq.s   fl3
                movea.l screen,a0
                lea     99*160(a0),a0
                moveq   #0,d1
                moveq   #9,d0
fl4:            move.l  d1,(a0)+
                move.l  d1,(a0)+
                move.l  d1,(a0)+
                move.l  d1,(a0)+
                move.l  d1,(a0)+
                move.l  d1,(a0)+
                move.l  d1,(a0)+
                move.l  d1,(a0)+
                dbra    d0,fl4
fl3:
                rts

playerylim    equ 50
playerdistlim equ 100

bgp1:         dc.l scherm1
bgp2:         dc.l scherm1+200*160
              endpart
              >PART 'Text output'
aantalchars   equ 41
bspatie       equ 40
charlen       equ 80
;       a0=begin string
;       a1=pos op scherm
;       d0=lengte
;       schermlengte:   equ     20
pos           set 0
printtabel:                             ; bss?
              rept aantalchars*2
              dc.w pos
pos           set pos+charlen
              endr

sprint:         movea.l screen,a2       ; Scherm in a2
                adda.l  a1,a2           ; pos erbij optellen
                lea     printtabel(pc),a1
spri0:          movea.l a2,a3
                lea     bignumx,a4
                moveq   #0,d1
                move.b  (a0)+,d1
                bmi     spri1a
                lsl.w   #1,d1
                adda.w  0(a1,d1.w),a4

                move.l  (a4)+,d1
                and.l   d1,(a3)+
                and.l   d1,(a3)
                lea     156(a3),a3
              rept 9
                move.l  (a4)+,d1
                move.l  (a4)+,d2
                move.l  (a3),d3
                and.l   d1,d3
                or.w    d2,d3
                move.l  d3,(a3)+
                and.l   d1,(a3)
                or.l    d2,(a3)
                lea     156(a3),a3
              endr
                move.l  (a4)+,d1
                and.l   d1,(a3)+
                and.l   d1,(a3)

spri1a:         addq.l  #8,a2
                dbra    d0,spri0
                rts

dprint:         movea.l screen,a2       ; Scherm in a2
                adda.l  a1,a2           ; pos erbij optellen
                lea     printtabel(pc),a1
dpri0:          movea.l a2,a3
                lea     bignumx,a4
                moveq   #0,d1
                move.b  (a0)+,d1
                bmi     dpri1a
                lsl.w   #1,d1
                adda.w  0(a1,d1.w),a4

                move.l  (a4)+,d1
                and.l   d1,(a3)+
                and.l   d1,(a3)
                lea     156(a3),a3
              rept 9
                move.l  (a4)+,d1        ; mask
                move.l  (a4)+,d2
                eor.l   d2,d1
                and.l   d1,(a3)+
                and.l   d1,(a3)
                lea     156(a3),a3
              endr
                move.l  (a4)+,d1
                and.l   d1,(a3)+
                and.l   d1,(a3)

dpri1a:         addq.l  #8,a2
                dbra    d0,dpri0
                rts

sprint1:
                movea.l screen,a2       ; Scherm in a2
                adda.l  a1,a2           ; pos erbij optellen
                lea     printtabel(pc),a1
spri01:         movea.l a2,a3
                lea     bignumx,a4
                moveq   #0,d1
                move.b  (a0)+,d1
                bmi     spri1a1
                lsl.w   #1,d1
                adda.w  0(a1,d1.w),a4

                move.l  (a4)+,d1
                and.l   d1,(a3)+
                and.l   d1,(a3)
                lea     156(a3),a3
              rept 9
                move.l  (a4)+,d1
                move.l  (a4)+,d2
                and.l   d1,(a3)
                or.l    d2,(a3)+
                and.l   d1,(a3)
                or.l    d2,(a3)
                lea     156(a3),a3
              endr
                move.l  (a4)+,d1
                and.l   d1,(a3)+
                and.l   d1,(a3)
spri1a1:
                addq.l  #8,a2
spri21:         dbra    d0,spri01
                rts

dprint1:
                movea.l screen,a2       ; Scherm in a2
                adda.l  a1,a2           ; pos erbij optellen
                lea     printtabel(pc),a1
dpri01:         movea.l a2,a3
                lea     bignumx,a4
                moveq   #0,d1
                move.b  (a0)+,d1
                bmi     dpri1a1
                lsl.w   #1,d1
                adda.w  0(a1,d1.w),a4

                move.l  (a4)+,d1
                and.l   d1,(a3)+
                and.l   d1,(a3)
                lea     156(a3),a3
              rept 9
                move.l  (a4)+,d1
                move.l  (a4)+,d2
                eor.l   d2,d1
                and.l   d1,(a3)+
                and.l   d1,(a3)
                lea     156(a3),a3
              endr
                move.l  (a4)+,d1
                and.l   d1,(a3)+
                and.l   d1,(a3)
dpri1a1:
                addq.l  #8,a2
                dbra    d0,dpri01
                rts

opteltabel:
              dc.w 72,64,56,48,40,32,24,16,8,0
print:          move.w  d0,d1
                and.w   #$fffe,d1
                movea.l screen,a2
                adda.l  a1,a2           ; offset erbij optellen
                lea     printtabel(pc),a1
                adda.w  opteltabel(pc,d1.w),a2 ; bijstellen voor schermpos
                btst    #0,d0           ; d0=even/oneven?
                bne     spri0

                movea.l a2,a3
                lea     bignumxbss,a4
                moveq   #0,d1
                move.b  (a0)+,d1
                bpl.s   .nospc
                moveq   #bspatie,d1
.nospc:         lsl.w   #2,d1
                move.w  d1,d5
                adda.w  0(a1,d1.w),a4

                move.l  (a4)+,d1
                and.l   d1,(a3)+
                and.l   d1,(a3)
                lea     156(a3),a3
              rept 9
                move.l  (a4)+,d1
                move.l  (a4)+,d2
                move.l  (a3),d3
                and.l   d1,d3
                or.w    d2,d3
                move.l  d3,(a3)+
                and.l   d1,(a3)
                or.l    d2,(a3)
                lea     156(a3),a3
              endr
                move.l  (a4)+,d1
                and.l   d1,(a3)+
                and.l   d1,(a3)

                addq.l  #8,a2
                tst.w   d0
                beq     pri6x

pri3:           movea.l a2,a3
                lea     bignumxbss,a4
                lea     charlen(a4),a5
                moveq   #0,d1
                move.b  (a0)+,d1
                bmi     pri3sp
                adda.w  0(a1,d5.w),a5
                lsl.w   #2,d1
                move.w  d1,d5
                adda.w  0(a1,d1.w),a4

                move.l  (a4)+,d1
                and.l   (a5)+,d1
                and.l   d1,(a3)+
                and.l   d1,(a3)
                lea     156(a3),a3
              rept 9
                move.l  (a4)+,d1
                and.l   (a5)+,d1
                move.l  (a4)+,d2
                or.l    (a5)+,d2
                move.l  (a3),d3
                and.l   d1,d3
                or.w    d2,d3
                move.l  d3,(a3)+
                and.l   d1,(a3)
                or.l    d2,(a3)
                lea     156(a3),a3
              endr
                move.l  (a4)+,d1
                and.l   (a5)+,d1
                and.l   d1,(a3)+
                and.l   d1,(a3)

                addq.l  #8,a2
                subq.w  #1,d0
                bne     pri3

pri6x:          movea.l a2,a3
                lea     bignumxbss+charlen,a5
                adda.w  0(a1,d5.w),a5

                move.l  (a5)+,d1
                and.l   d1,(a3)+
                and.l   d1,(a3)
                lea     156(a3),a3
              rept 9
                move.l  (a5)+,d1
                move.l  (a5)+,d2
                move.l  (a3),d3
                and.l   d1,d3
                or.w    d2,d3
                move.l  d3,(a3)+
                and.l   d1,(a3)
                or.l    d2,(a3)
                lea     156(a3),a3
              endr
                move.l  (a5),d1
                and.l   d1,(a3)+
                and.l   d1,(a3)

                rts

pri3sp:         subq.w  #1,d0
                beq     pri6x
                move.b  (a0)+,d1
                bpl.s   a_nospc
                moveq   #bspatie,d1
a_nospc:        lsl.w   #2,d1
                adda.w  0(a1,d1.w),a4
                adda.w  0(a1,d5.w),a5
                move.w  d1,d5

                move.l  (a5)+,d1
                and.l   d1,(a3)+
                and.l   d1,(a3)+
                move.l  (a4)+,d1
                and.l   d1,(a3)+
                and.l   d1,(a3)
                lea     148(a3),a3
              rept 9
                move.l  (a5)+,d1
                move.l  (a5)+,d2
                move.l  (a3),d3
                and.l   d1,d3
                or.w    d2,d3
                move.l  d3,(a3)+
                and.l   d1,(a3)
                or.l    d2,(a3)+

                move.l  (a4)+,d1
                move.l  (a4)+,d2
                move.l  (a3),d3
                and.l   d1,d3
                or.w    d2,d3
                move.l  d3,(a3)+
                and.l   d1,(a3)
                or.l    d2,(a3)

                lea     148(a3),a3
              endr
                move.l  (a5)+,d1
                and.l   d1,(a3)+
                and.l   d1,(a3)+
                move.l  (a4)+,d1
                and.l   d1,(a3)+
                and.l   d1,(a3)

                lea     16(a2),a2
                subq.w  #1,d0
                bne     pri3
                bra     pri6x


printpreshift:
                lea     bignumx,a0
                lea     bignumxbss,a1
                moveq   #aantalchars-1,d0
pps0:           moveq   #10,d5
pps1:           move.w  (a0)+,d1
                move.w  (a0)+,d2
                lsr.w   #8,d1
                or.w    #$ff00,d1
                lsl.w   #8,d2
                or.w    #$00ff,d2
                move.w  d2,charlen(a1)
                move.w  d1,(a1)+
                move.w  d2,charlen(a1)
                move.w  d1,(a1)+
                cmp.w   #10,d5
                beq.s   .not
                tst.w   d5
                beq.s   .not
                move.w  (a0)+,d1
                move.w  (a0)+,d2
                lsr.w   #8,d1
                and.w   #$00ff,d1
                lsl.w   #8,d2
                and.w   #$ff00,d2
                move.w  d2,charlen(a1)
                move.w  d1,(a1)+
                move.w  d2,charlen(a1)
                move.w  d1,(a1)+
.not:
                dbra    d5,pps1
                lea     charlen(a1),a1
                dbra    d0,pps0
                rts
              endpart
              >PART 'Check collision'
gotcha:         cmpi.w  #playmode,gamestate
                beq.s   gotcha0
                rts
gotcha0:
                moveq   #12,d1
                moveq   #24,d2
                clr.l   caught1         ;1 & 2 worden gecleard
                moveq   #1,d7
                lea     collisiontable(pc),a0
                lea     ghostdata,a1
                moveq   #aantalghosts-1,d0
gotcha1:
                move.w  player1y(pc),d4
                sub.w   gypos(a1),d4
                add.w   d1,d4           ; 12 optellen
                cmp.w   d2,d4           ; vergl met 24
                bhi.s   gotcha3
                lsl.w   #1,d4
                move.w  player1x(pc),d5
                sub.w   gxpos(a1),d5
                bpl.s   gotcha2
                neg.w   d5
gotcha2:
                cmp.w   0(a0,d4.w),d5
                bgt.s   gotcha3
                or.w    d7,caught1

gotcha3:
                move.w  player2y(pc),d4
                sub.w   gypos(a1),d4
                add.w   d1,d4
                cmp.w   d2,d4
                bhi.s   gotcha_el
                lsl.w   #1,d4
                move.w  player2x(pc),d5
                sub.w   gxpos(a1),d5
                bpl.s   gotcha4
                neg.w   d5
gotcha4:
                cmp.w   0(a0,d4.w),d5
                bgt.s   gotcha_el
                or.w    d7,caught2
gotcha_el:
                lsl.w   #1,d7
                lea     ngvar(a1),a1
                dbra    d0,gotcha1
                rts

collisiontable:                         ; begint bij -12 loopt tot +12
              dc.w 11,12,12,13
              dc.w 13,13,13,13,13,13,13,13
              dc.w 13
              dc.w 13,13,13,13,12,12,11,11
              dc.w 10,9,8,7

              endpart
              >PART 'Score updating & printing' ;**B**

addscore:       movem.l d0-d1/d4-a0,-(sp)
                lea     player1x,a0
                tst.w   d0
                beq.s   as0
                lea     player2x,a0

as0:            tst.w   plays(a0)
                beq.s   scorer
                move.w  double(a0),d7   ; dubbele score?
                lsl.l   d7,d1

                add.l   d1,scorel(a0)   ; tel bij longword op
                moveq   #16,d7
                moveq   #4,d6

as1:            move.l  score(pc,d7.w),d0
                cmp.l   d0,d1
                blt.s   as3
                sub.l   d0,d1

                move.l  d7,d5
                move.l  d6,d4
as2:            addq.b  #1,scores(a0,d4.w)
                cmpi.b  #10,scores(a0,d4.w)
                bne.s   as1
                move.b  #0,scores(a0,d4.w)
                subq.w  #2,d5
                subq.w  #1,d4
                bpl.s   as2
                bra.s   as1

as3:            addq.w  #1,d6
                subq.w  #4,d7
                bpl.s   as1
scorer:
                movem.l (sp)+,d0-d1/d4-a0
                rts

score:        dc.l 1,10,100,1000,10000

checkscoreposleft:
                tst.w   plays(a2)       ; doet niet mee?
                beq.s   scpl0
                tst.w   stat(a2)        ; status <> 0?
                bne.s   scpl0
                move.w  templimiet,d1
                sub.w   #43,d1
                sub.w   ypos(a2),d1
                bpl.s   scpl0
                move.w  d0,d2
                lsl.w   #4,d2           ; d2*4
                add.w   #55,d2
                sub.w   xpos(a2),d2
                bmi.s   scpl0
                moveq   #-1,d1
                rts
scpl0:          moveq   #0,d1
                rts

checkscoreposright:
                tst.w   plays(a2)       ; doet niet mee?
                beq.s   scpr0
                tst.w   stat(a2)        ; status <> 0?
                bne.s   scpr0
                move.w  templimiet,d1
                sub.w   #43,d1
                sub.w   ypos(a2),d1
                bpl.s   scpr0
                move.w  d0,d1
                move.w  #292-32,d2
                lsl.w   #4,d1           ; d1*4
                sub.w   d1,d2
                sub.w   xpos(a2),d2
                bpl.s   scpr0
                moveq   #-1,d1
                rts
scpr0:          moveq   #0,d1
                rts

printscore:     cmpi.w  #mapmode,gamestate
                bge.s   .go
                rts
.go:            lea     score1,a0
                lea     160*188.w,a1
                tst.w   split
                beq.s   .nosplit
                clr.w   scaft0
                tst.w   whosup
                bne.s   .nosplit
                lea     160*87.w,a1
.nosplit:
                moveq   #8,d0
                tst.b   (a0)
                bne.s   ps1
                addq.l  #1,a0
                addq.l  #8,a1
                moveq   #7,d0
ps0:            tst.b   (a0)
                bne.s   ps1
                addq.l  #1,a0
                subq.w  #1,d0
                bne.s   ps0
ps1:
                cmpi.w  #playmode,gamestate
                beq.s   ps10
                clr.w   scaft0
                bra.s   ps1b
ps10:
                tst.w   split
                beq.s   a_nosplit
                tst.w   whosup
                bne.s   a_nosplit
                clr.w   scaft0
                bra.s   ps1b
a_nosplit:
                lea     player1x,a2
                bsr     checkscoreposleft
                bne.s   ps1a

                lea     player2x,a2
                bsr     checkscoreposleft
                beq.s   ps1b

ps1a:           move.w  #25,scaft0
ps1b:
                tst.w   scaft0
                beq.s   ps1c
                bsr     dprint
                subq.w  #1,scaft0
                bra.s   ps1d
ps1c:           bsr     sprint
ps1d:
                lea     score2,a0
                lea     160*188+80.w,a1
                tst.w   split
                beq.s   b_nosplit
                tst.w   whosup
                beq.s   b_nosplit
                lea     160*87+80.w,a1
b_nosplit:
                moveq   #8,d0

ps2:            tst.b   (a0)
                bne.s   ps3
                addq.l  #1,a0
                addq.l  #8,a1
                subq.w  #1,d0
                bne.s   ps2
ps3:
                cmpi.w  #playmode,gamestate
                beq.s   ps30
                clr.w   scaft1
                bra.s   ps3b
ps30:
                tst.w   split
                beq.s   c_nosplit
                tst.w   whosup
                beq.s   c_nosplit
                clr.w   scaft1
                bra.s   ps3b
c_nosplit:
                lea     player1x,a2
                bsr     checkscoreposright
                bne.s   ps3a

                lea     player2x,a2
                bsr     checkscoreposright
                beq.s   ps3b

ps3a:           move.w  #25,scaft1
ps3b:
                tst.w   scaft1
                beq.s   ps3c
                bsr     dprint1
                subq.w  #1,scaft1
                bra.s   ps3d
ps3c:           bsr     sprint1
ps3d:


; Levens/continue's

                cmpi.w  #attractmode,gamestate
                bge.s   go
                rts
go:             lea     livesg,a3
                move.w  player1lives,d7
                tst.w   player1plays
                bne.s   .nocont
                cmpi.w  #playmode,gamestate ; cont's alleen in playmode
                bne     li0
                tst.w   player1block    ; teller...
                bne     li0
                lea     contg,a3
                move.w  player1cont,d7
.nocont:
                tst.w   d7
                beq     li0
                cmp.w   #7,d7
                blt.s   la
                moveq   #6,d7
la:             movea.l screen,a2
                tst.w   split
                beq.s   d_nosplit
                tst.w   whosup
                beq.s   d_nosplit
                lea     160*101(a2),a2  ; levens op onderste deel
d_nosplit:
                movea.l a2,a0
                lea     2*108(a3),a1
                moveq   #8,d0
lb:             move.l  (a1)+,d1
                move.l  (a1)+,d2
                move.l  (a1)+,d3
                and.l   d1,(a0)
                or.l    d2,(a0)+
                and.l   d1,(a0)
                or.l    d3,(a0)
                lea     156(a0),a0
                dbra    d0,lb
                subq.w  #1,d7
                addq.l  #8,a2

lc:             cmp.w   #2,d7
                blt.s   le
                movea.l a2,a0
                movea.l a3,a1
                moveq   #8,d0
ld:             move.l  (a1)+,d1
                move.l  (a1)+,d2
                move.l  (a1)+,d3
                and.l   d1,(a0)
                or.l    d2,(a0)+
                and.l   d1,(a0)
                or.l    d3,(a0)
                lea     156(a0),a0
                dbra    d0,ld
                subq.w  #2,d7
                addq.l  #8,a2
                bra.s   lc
le:
                cmp.w   #1,d7
                bne.s   li0
                movea.l a2,a0
                lea     108(a3),a1
                moveq   #8,d0
lf:             move.l  (a1)+,d1
                move.l  (a1)+,d2
                move.l  (a1)+,d3
                and.l   d1,(a0)
                or.l    d2,(a0)+
                and.l   d1,(a0)
                or.l    d3,(a0)
                lea     156(a0),a0
                dbra    d0,lf
li0:
                lea     livesg,a3
                move.w  player2lives,d7
                tst.w   player2plays
                bne.s   nocont
                cmpi.w  #playmode,gamestate
                bne     li20
                lea     contg,a3
                move.w  player2cont,d7
                tst.w   player2block
                bne     li20
nocont:
                tst.w   d7
                beq     li20

                cmp.w   #7,d7
                blt.s   l2a
                moveq   #6,d7
l2a:            movea.l screen,a2
                lea     160-16(a2),a2
                move.w  d7,d6
                subq.w  #1,d6
                and.w   #$00fe,d6
                lsl.w   #2,d6
                suba.w  d6,a2
                tst.w   split
                beq.s   e_nosplit
                tst.w   whosup
                bne.s   e_nosplit
                lea     160*101(a2),a2
e_nosplit:
                movea.l a2,a0
                lea     4*108(a3),a1
                btst    #0,d7
                bne.s   .goon
                lea     3*108(a3),a1
                subq.w  #1,d7
.goon:
                subq.w  #1,d7
                moveq   #8,d0
l2b:            move.l  (a1)+,d1
                move.l  (a1)+,d2
                move.l  (a1)+,d3
                and.l   d1,(a0)
                or.l    d2,(a0)+
                and.l   d1,(a0)
                or.l    d3,(a0)
                lea     156(a0),a0
                dbra    d0,l2b
                addq.l  #8,a2

l2c:            movea.l a2,a0
                lea     3*108(a3),a1
                tst.w   d7
                beq.s   li20
                subq.w  #2,d7
                moveq   #8,d0
l2d:            move.l  (a1)+,d1
                move.l  (a1)+,d2
                move.l  (a1)+,d3
                and.l   d1,(a0)
                or.l    d2,(a0)+
                and.l   d1,(a0)
                or.l    d3,(a0)
                lea     156(a0),a0
                dbra    d0,l2d
                addq.l  #8,a2
                bra.s   l2c

li20:           rts
scaft0:       ds.w 1                    ;bss
scaft1:       ds.w 1                    ;bss

              endpart
              >PART 'Attract'           ;**BZ:Heavily updated-Don't delete!**

; aanpassingen -> veel(!) text veranderd.
;              -> introductie van cap&crapman toegevoegd.
;              -> by ghost introductie wordt gstat gecleared. (soms oogjes)

tijd1         equ 80                    ;120
tijd2         equ 50                    ;90
tijd3         equ 15                    ;25
logolengte    equ 31

attract:        cmpi.w  #attractmode,gamestate
                beq.s   att1
                clr.w   attmode
                move.w  #-2,logoteller
                rts
att1:           bsr     buildlogo
                move.w  attmode(pc),d0
                movea.l .tabel(pc,d0.w),a0
                jmp     (a0)

*             All possible jumps in attract mode:
.tabel:       dc.l ati                  ;  0 put logo on screen
              dc.l ati1                 ;  4 waitloop
              dc.l atpro                ;  8 text: programming
              dc.l atgfx                ; 12 text: graphics
              dc.l atmu                 ; 16 text: music
              dc.l atori                ; 20 text: original concept
              dc.l atwi                 ; 24 text: weird ideas
              dc.l athi                 ; 28 text: highscores
              dc.l atwho                ; 32 introduce c(r)apman and ghosts
              dc.l atgrt                ; 36 text: greetings
              dc.l atati                ; 40 init attract play
              dc.l atat                 ; 44 attract play
              dc.l atate                ; 48 end attract play
              dc.l atld                 ; 52 text: level design
              dc.l atdes                ; 56 text: design
              dc.l atmld                ; 60 text: more levels
              dc.l atin                 ; 64 text: inspiration
              dc.l atmmld               ; 68 text: and some levels by
              dc.l atadc                ; 72 text: additional coding
              dc.l atadd                ; 76 text: additional design
              dc.l atfnt                ; 80 text: fonts by
              dc.l atmuspl              ; 84 text: music player
              dc.l atinsp2              ; 88 text: inspiratie2
              dc.l atinsp3              ; 92 text: inspiratie3

              dc.b 'Winona''s yummy'
              even

attptr:       dc.l attlist
attteller:    dc.w 0
attmode:      dc.w 0

protaal:      dc.l proned
              dc.w 8
              dc.l proeng
              dc.w 10
              dc.l profra
              dc.w 12
              dc.l produi
              dc.w 13
              dc.l projiv
              dc.w 10

gfxtaal:      dc.l gfxned
              dc.w 7
              dc.l gfxeng
              dc.w 7
              dc.l gfxfra
              dc.w 12
              dc.l gfxdui
              dc.w 5
              dc.l gfxjiv
              dc.w 8

mustaal:      dc.l musicned
              dc.w 5
              dc.l musiceng
              dc.w 4
              dc.l musicfra
              dc.w 10
              dc.l musicdui
              dc.w 4
              dc.l musicjiv
              dc.w 11

witaal:       dc.l wined
              dc.w 13
              dc.l wieng
              dc.w 13
              dc.l wifra
              dc.w 14
              dc.l widui
              dc.w 16
              dc.l wijiv
              dc.w 12

oritaal:      dc.l orined
              dc.w 10
              dc.l orieng
              dc.w 10
              dc.l orifra
              dc.w 14
              dc.l oridui
              dc.w 11
              dc.l orijiv
              dc.w 11

hitaal:       dc.l hined
              dc.w 7
              dc.l hieng
              dc.w 16
              dc.l hifra
              dc.w 15
              dc.l hidui
              dc.w 9
              dc.l hijiv
              dc.w 7

grttaal:      dc.l grtned
              dc.w 10
              dc.l grteng
              dc.w 11
              dc.l grtfra
              dc.w 12
              dc.l grtdui
              dc.w 9
              dc.l grtjiv
              dc.w 1

pftstaal:     dc.l pftsned
              dc.w 17
              dc.l pftseng
              dc.w 18
              dc.l pftsfra
              dc.w 17
              dc.l pftsdui
              dc.w 18
              dc.l pftsjiv
              dc.w 10

ldtaal:       dc.l ldned
              dc.w 11
              dc.l ldeng
              dc.w 10
              dc.l ldfra
              dc.w 16
              dc.l lddui
              dc.w 11
              dc.l ldjiv
              dc.w 16

mldtaal:      dc.l mldned
              dc.w 15
              dc.l mldeng
              dc.w 16
              dc.l mldfra
              dc.w 13
              dc.l mlddui
              dc.w 10
              dc.l mldjiv
              dc.w 10

mmldtaal:     dc.l mmldned
              dc.w 13
              dc.l mmldeng
              dc.w 17
              dc.l mmldfra
              dc.w 17
              dc.l mmlddui
              dc.w 13
              dc.l mmldjiv
              dc.w 15

destaal:      dc.l desned
              dc.w 6
              dc.l deseng
              dc.w 5
              dc.l desfra
              dc.w 9
              dc.l desdui
              dc.w 6
              dc.l desjiv
              dc.w 11

intaal:       dc.l inned
              dc.w 9
              dc.l ineng
              dc.w 10
              dc.l ineng
              dc.w 10
              dc.l ineng
              dc.w 10
              dc.l injiv
              dc.w 10

adctaal:      dc.l adcned
              dc.w 15
              dc.l adceng
              dc.w 16
              dc.l adceng               *
              dc.w 16
              dc.l adcdui
              dc.w 15
              dc.l adcjiv
              dc.w 15

fnttaal:      dc.l fntned
              dc.w 4
              dc.l fnteng
              dc.w 7
              dc.l fnteng               *
              dc.w 7
              dc.l fntdui
              dc.w 12
              dc.l fntjiv
              dc.w 14

addtaal:      dc.l addned
              dc.w 18
              dc.l addeng
              dc.w 16
              dc.l addeng               *
              dc.w 16
              dc.l adddui
              dc.w 19
              dc.l addjiv
              dc.w 13

muspltaal:    dc.l musplned
              dc.w 13
              dc.l muspleng
              dc.w 11
              dc.l muspleng             *
              dc.w 11
              dc.l muspldui
              dc.w 12
              dc.l muspljiv
              dc.w 9


*                  PROGRAMMA
proned:       dc.b 25,27,24,16,27,10,22,22,10
*                  PROGRAMME PAR
profra:       dc.b 25,27,24,16,27,10,22,22,14,-1,25,10,27
*                  PROGRAMMING
proeng:       dc.b 25,27,24,16,27,10,22,22,18,23,16
*                  PROGRAMMIERUNG
produi:       dc.b 25,27,24,16,27,10,22,22,18,14,27,30,23,16
*                  COOL CODING
projiv:       dc.b 12,24,24,21,-1,12,24,13,18,23,16

*                  GRAPHICS
gfxned:       dc.b 16,27,10,25,17,18,12,28
*                  GRAFIK
gfxdui:       dc.b 16,27,10,15,18,20
*                  GRAPHIQUE PAR
gfxfra:       dc.b 16,27,10,25,17,18,26,30,14,-1,25,10,27
*                  GRAPHICS
gfxeng:       dc.b 16,27,10,25,17,18,12,28
*                  TIGHT GFX
gfxjiv:       dc.b 29,18,16,17,29,-1,16,15,33

*                  MUZIEK
musicned:     dc.b 22,30,35,18,14,20
*                  MUSIK
musicdui:     dc.b 22,30,28,18,20
*                  MUSIQUE PAR
musicfra:     dc.b 22,30,28,18,26,30,14,-1,25,10,27
*                  MUSIC
musiceng:     dc.b 22,30,28,18,12
*                  GROOVY TUNES
musicjiv:     dc.b 16,27,24,24,31,34,-1,29,30,23,14,28

*                  PROJET ORIGINAL
orifra:       dc.b 25,27,24,19,14,29,-1,24,27,18,16,18,23,10,21
*                  SPIELKONZEPT
oridui:       dc.b 28,25,18,14,21,20,24,23,35,14,25,29
*                  SMART PEOPLE
orijiv:       dc.b 28,22,10,27,29,-1,25,14,24,25,21,14
*                  SPELCONCEPT
orined:       dc.b 28,25,14,21,12,24,23,12,14,25,29
*                  GAMECONCEPT
orieng:       dc.b 16,10,22,14,12,24,23,12,14,25,29

*                  VREEMDE IDEEEN
wined:        dc.b 31,27,14,14,22,13,14,-1,18,13,14,14,14,23
*                  IDEEES ETRANGES
wifra:        dc.b 18,13,14,14,14,28,-1,14,29,27,10,23,16,14,28
*                  VERRUECKTE IDEEEN
widui:        dc.b 31,14,27,27,30,14,12,20,29,14,-1,18,13,14,14,14,23
*                  WEIRD IDEAS BY
wieng:        dc.b 32,14,18,27,13,-1,18,13,14,10,28,-1,11,34
*                  DEEP THOUGHTS
wijiv:        dc.b 13,14,14,25,-1,29,17,24,30,16,17,29,28

*                  GROETEN AAN
grtned:       dc.b 16,27,24,14,29,14,23,-1,10,10,23
*                  SALUTATIONS A
grtfra:       dc.b 28,10,21,30,29,10,29,18,24,23,28,-1,10
*                  GRUESSE AN
grtdui:       dc.b 16,27,30,14,28,28,14,-1,10,23
*                  GREETINGS TO
grteng:       dc.b 16,27,14,14,29,18,23,16,28,-1,29,24
*                  YO
grtjiv:       dc.b 34,24

*                  VUUR OM TE STARTEN
pftsned:      dc.b 31,30,30,27,-1,24,22,-1,29,14,-1,28,29,10,27,29,14,23
*                  FEU POUR COMMENCER
pftsfra:      dc.b 15,14,30,-1,25,24,30,27,-1,12,24,22,22,14,23,12,14,27
*                  FEUERKNOPF DRUECKEN
pftsdui:      dc.b 15,14,30,14,27,20,23,24,25,15,-1,13,27,30,14,12,20,14,23
*                  PRESS FIRE TO START
pftseng:      dc.b 25,27,14,28,28,-1,15,18,27,14,-1,29,24,-1,28,29,10,27,29
*                  INSERT COIN
pftsjiv:      dc.b 18,23,28,14,27,29,-1,12,24,18,23

*                  DE TOP 5
hined:        dc.b 13,14,-1,29,24,25,-1,5
*                  HIGHSCORES
hidui:        dc.b 17,18,16,17,28,12,24,27,14,28
*                  MEILLEURS SCORES
hifra:        dc.b 22,14,18,21,21,14,30,27,28,-1,28,12,24,27,14,28
*                  THE BEST CRAPPERS
hieng:        dc.b 29,17,14,-1,11,14,28,29,-1,12,27,10,25,25,14,27,28
*                  BEAT DIS
hijiv:        dc.b 11,14,10,29,-1,13,18,28

*                  LEVEL
ldned:        dc.b 21,14,31,14,21
*                  ONTWERP
desned:       dc.b 24,23,29,32,14,27,25
*                  LEVEL
lddui:        dc.b 21,14,31,14,21
*                  ENTWURF
desdui:       dc.b 14,23,29,32,30,27,15
*                  PLANS DES NIVEAUX
ldfra:        dc.b 25,21,10,23,28,-1,13,14,28,-1,23,18,31,14,10,30,33
*                  PROJET PAR
desfra:       dc.b 25,27,24,19,14,29,-1,25,10,27
*                  LEVEL
ldjiv:        dc.b 21,14,31,14,21
*                  CONSTRUCTION
desjiv:       dc.b 12,24,23,28,29,27,30,12,29,18,24,23
*                  LEVEL
ldeng:        dc.b 21,14,31,14,21
*                  DESIGN
deseng:       dc.b 13,14,28,18,16,23

*                  MEER LEVELS DOOR
mldned:       dc.b 22,14,14,27,-1,21,14,31,14,21,28,-1,13,24,24,27
*                  MORE LEVEL DESIGN
mldeng:       dc.b 22,24,27,14,-1,21,14,31,14,21,-1,13,14,28,18,16,23
*                  MEHR LEVELS
mlddui:       dc.b 22,14,17,27,-1,21,14,31,14,21,28
*                  PLUS DES PLANS
mldfra:       dc.b 25,21,30,28,-1,13,14,28,-1,25,21,10,23,28
*                  MORE LEVELS
mldjiv:       dc.b 22,24,27,14,-1,21,14,31,14,21,28

*                  EN ENKELE DOOR
mmldned:      dc.b 14,23,-1,14,23,20,14,21,14,-1,13,24,24,27
*                  AND SOME LEVELS BY
mmldeng:      dc.b 10,23,13,-1,28,24,22,14,-1,21,14,31,14,21,28,-1,11,34
*                  UND EINIGE VON
mmlddui:      dc.b 30,23,13,-1,14,18,23,18,16,14,-1,31,24,23
*                  ET ENCORE PLUS PAR
mmldfra:      dc.b 14,29,-1,14,23,12,24,27,14,-1,25,21,30,28,-1,25,10,27
*                  AND EVEN MORE BY
mmldjiv:      dc.b 10,23,13,-1,14,31,14,23,-1,22,24,27,14,-1,11,34

*                  INSPIRATION (voor eng,fra,dui)
ineng:        dc.b 18,23,28,25,18,27,10,29,18,24,23
*                  INSPIRATIE
inned:        dc.b 18,23,28,25,18,27,10,29,18,14
*                  MENTAL WAVE
injiv:        dc.b 22,14,23,29,10,21,-1,32,10,31,14

*                  ADDITIONELE CODE
adcned:       dc.b 10,13,13,18,29,18,24,23,14,21,14,-1,12,24,13,14
*                  ADDITIONAL CODING
adceng:       dc.b 10,13,13,18,29,18,24,23,10,21,-1,12,24,13,18,23,16
*                  ZUSETZLICHE CODE
adcdui:       dc.b 35,30,28,14,29,35,21,18,12,17,14,-1,12,24,13,14
*                  LAST MINUTE RUSH
adcjiv:       dc.b 21,10,28,29,-1,22,18,23,30,29,14,-1,27,30,28,17

*                  FONTS
fntned:       dc.b 15,24,23,29,28
*                  CHARSETS
fnteng:       dc.b 12,17,10,27,28,14,29,28
*                  ZEICHENSAETZE
fntdui:       dc.b 35,14,18,12,17,14,23,28,10,14,29,35,14
*                  CHARS PIXELLING
fntjiv:       dc.b 12,17,10,27,28,-1,25,18,33,14,21,21,18,23,16

*                  ADDITIONEEL ONTWERP
addned:       dc.b 10,13,13,18,29,18,24,23,14,14,21,-1,24,23,29,32,14,27,25
*                  ADDITIONAL DESIGN
addeng:       dc.b 10,13,13,18,29,18,24,23,10,21,-1,13,14,28,18,16,23
*                  ZUSETZLICHES ENTWURF
adddui:       dc.b 35,30,28,14,29,35,21,18,12,17,14,28,-1,14,23,29,32,30,27,15
*                  NEW APPROACHES
addjiv:       dc.b 23,14,32,-1,10,25,25,27,24,10,12,17,14,28

*                  MUZIEK ROUTINE
musplned:     dc.b 22,30,35,18,14,20,-1,27,24,30,29,18,23,14
*                  MUSIC PLAYER
muspleng:     dc.b 22,30,28,18,12,-1,25,21,10,34,14,27
*                  MUSIK ROUTINE
muspldui:     dc.b 22,30,28,18,20,-1,27,24,30,29,18,23,14
*                  MUSIC ROUT
muspljiv:     dc.b 22,30,28,18,12,-1,27,24,30,29

*                  TJEERD BRUISMA
thb:          dc.b 29,19,14,14,27,13,-1,11,27,30,18,23,28,22,10
*                  ERIC ZOMER
eaz:          dc.b 14,27,18,12,-1,35,24,22,14,27
*                  JORIS DE MAN
jdm:          dc.b 19,24,27,18,28,-1,13,14,-1,22,10,23
*                  ALEX CROUZEN
alc:          dc.b 10,21,14,33,-1,12,27,24,30,35,14,23
*                  ESTHER
edh:          dc.b 14,28,29,17,14,27
*                  FIONA
fs:           dc.b 15,18,24,23,10
*                  ARNOUD KINDERMAN
ak:           dc.b 10,27,23,24,30,13,-1,20,18,23,13,14,27,22,10,23
*                  MARTIN JANSSEN
mj:           dc.b 22,10,27,29,18,23,-1,19,10,23,28,28,14,23
*                  ERIK WINKELS
ew:           dc.b 14,27,18,20,-1,32,18,23,20,14,21,28
*                  THOMAS VD HEIJDEN
tvdh:         dc.b 29,17,24,22,10,28,-1,31,13,-1,17,14,18,19,13,14,23
*                  SUNSCREEM
sun:          dc.b 28,30,23,28,12,27,14,14,22
*                  THE SHAMEN
ts:           dc.b 29,17,14,-1,28,17,10,22,14,23
*                  ALL SYNERGY MEMBERS
aasm:         dc.b 10,21,21,-1,28,34,23,14,27,16,34,-1,22,14,22,11,14,27,28
*                  RUSH
rush:         dc.b 27,30,28,17
*                  LED ZEPPELIN
ledzep:       dc.b 21,14,13,-1,35,14,25,25,14,21,18,23
*                  MARILLION
maril:        dc.b 22,10,27,18,21,21,18,24,23
*                  YES
jonand:       dc.b 34,14,28

*                  ATARI GAMES
atari:        dc.b 10,29,10,27,18,-1,16,10,22,14,28
*                  CRAPMAN
crapmann:     dc.b 12,27,10,25,22,10,23
*                  CAPMAN
capman:       dc.b 12,10,25,22,10,23
*                  ZANY
zany:         dc.b 35,10,23,34
*                  MYSTY
mysty:        dc.b 22,34,28,29,34
*                  FIONA
fiona:        dc.b 15,18,24,23,10
*                  BATTY
batty:        dc.b 11,10,29,29,34
*                  SCAVY
scavy:        dc.b 28,12,10,31,34

numbers:      dc.b 1,2,3,4,5
numbersend:
ati:            move.w  #-1,logodir
                lea     logodist(pc),a0
                move.w  #8*160,d0
                moveq   #logolengte-1,d1
.loop:          move.w  d0,(a0)+
                dbra    d1,.loop
                bsr     getrandom
                and.w   #%0000000000001100,d1
                move.w  d1,logosoort
                move.w  #-2,logoteller
                move.l  #bl2tr,bl2trptr
                bra     incattptr

ati1:           move.l  #hiscores,attm6ptr0
                move.l  #numbers,attm6ptr1
                subq.w  #1,attteller
                beq     incattptr
                rts

**********************************************************************************
* All textpointers and -sizes for the lower 2 textlines
**********************************************************************************
stdptr:       ds.l 1

inps:         dc.l sun
              dc.w 8
              dc.l ts
              dc.w 9,-1
orips:        dc.l atari
              dc.w 10,-1
ldps:         dc.l thb
              dc.w 14
              dc.l ak
              dc.w 15,-1
desps:        dc.l thb
              dc.w 14                   ; let op (-1)
gfxps:        dc.l eaz
              dc.w 9,-1
props:        dc.l thb
              dc.w 14,-1
musps:        dc.l jdm
              dc.w 11,-1
wips:         dc.l alc
              dc.w 11
              dc.l aasm
              dc.w 18,-1
mldps:        dc.l mj
              dc.w 13
              dc.l ew
              dc.w 11,-1
mmldps:       dc.l eaz
              dc.w 9
              dc.l jdm
              dc.w 11,-1
adcps:        dc.l tvdh
              dc.w 16
              dc.l eaz
              dc.w 9,-1
addps:        dc.l jdm
              dc.w 11,-1
fntps:        dc.l thb
              dc.w 14,-1
musplps:      dc.l tvdh
              dc.w 16,-1
insp2ps:      dc.l ledzep
              dc.w 11
              dc.l rush
              dc.w 3,-1
insp3ps:      dc.l jonand
              dc.w 2
              dc.l maril
              dc.w 8,-1

**********************************************************************************
* Textdata collector and jump to hard text rout
**********************************************************************************
atin:           lea     intaal(pc),a1
                move.l  #inps,d0
                bra     atstd
atori:          lea     oritaal(pc),a1
                move.l  #orips,d0
                bra     atstd
atld:           lea     ldtaal(pc),a1
                move.l  #ldps,d0
                bra     atstd
atwi:           lea     witaal(pc),a1
                move.l  #wips,d0
                bra     atstd
atdes:          lea     destaal(pc),a1
                move.l  #desps,d0
                bra     atstd
atmu:           lea     mustaal(pc),a1
                move.l  #musps,d0
                bra     atstd
atpro:          lea     protaal(pc),a1
                move.l  #props,d0
                bra     atstd
atgfx:          lea     gfxtaal(pc),a1
                move.l  #gfxps,d0
                bra     atstd
atmld:          lea     mldtaal(pc),a1
                move.l  #mldps,d0
                bra     atstd
atmmld:         lea     mmldtaal(pc),a1
                move.l  #mmldps,d0
                bra.s   atstd
atadc:          lea     adctaal(pc),a1
                move.l  #adcps,d0
                bra.s   atstd
atadd:          lea     addtaal(pc),a1
                move.l  #addps,d0
                bra.s   atstd
atmuspl:        lea     muspltaal(pc),a1
                move.l  #musplps,d0
                bra.s   atstd
atfnt:          lea     fnttaal(pc),a1
                move.l  #fntps,d0
                bra.s   atstd
atinsp2:        lea     intaal(pc),a1
                move.l  #insp2ps,d0
                bra.s   atstd
atinsp3:        lea     intaal(pc),a1
                move.l  #insp3ps,d0
                bra.s   atstd

**********************************************************************************
* General text route
**********************************************************************************
atstd:          move.l  d0,stdptr
                subq.w  #1,attteller
                beq     incattptr
                move.w  taalkeuze(pc),d0
                add.w   d0,d0
                adda.w  d0,a1
                add.w   d0,d0
                adda.w  d0,a1
                movea.l (a1)+,a0
                move.w  (a1),d0
                lea     160*100.w,a1
                bsr     print

                cmpi.w  #tijd2,attteller
                bhi.s   a_not
                movea.l stdptr(pc),a2
                movea.l (a2)+,a0
                move.w  (a2)+,d0
                move.l  a2,stdptr
                lea     160*133.w,a1
                bsr     print

                movea.l stdptr(pc),a2
                tst.w   (a2)
                bmi.s   a_not
                movea.l (a2)+,a0
                move.w  (a2)+,d0
                move.l  a2,stdptr
                lea     160*145.w,a1
                bsr     print
a_not:          rts

**********************************************************************************
* Show highscores
**********************************************************************************
athi:           subq.w  #1,attteller
                beq.s   athi_next

athi_more:          lea     hitaal(pc),a1
                move.w  taalkeuze(pc),d0
                add.w   d0,d0
                adda.w  d0,a1
                add.w   d0,d0
                adda.w  d0,a1
                movea.l (a1)+,a0
                move.w  (a1),d0
                lea     160*100.w,a1
                bsr     print

                cmpi.w  #tijd2,attteller
                bhi.s   athi_rt

                movea.l attm6ptr0,a6
                lea     1(a6),a0        ; score
                moveq   #8,d0
                lea     160*145.w,a1

athi_back:          tst.b   (a0)
                bne.s   athi_yep

                subq.w  #1,d0
                addq.l  #1,a0
                bra.s   athi_back

athi_yep:           bsr     print

                lea     10(a6),a0       ; namen
                moveq   #9,d0
                lea     160*157.w,a1

a_loop:         tst.b   (a0)
                bpl.s   athi_tja
                tst.w   d0
                beq.s   athi_tja
                subq.w  #1,d0
                addq.l  #1,a0
                bra.s   a_loop

athi_tja:           bsr     print

                movea.l attm6ptr1,a0
                lea     160*133.w,a1
                moveq   #0,d0
                bsr     print

athi_rt:            rts

athi_next:          clr.w   at7tel
                addi.l  #hitot,attm6ptr0
                movea.l attm6ptr1,a0
                addq.w  #1,a0
                cmpa.l  #numbersend,a0

                beq     incattptr
                move.l  a0,attm6ptr1
                move.w  #tijd1,attteller
                bra     athi_more

**********************************************************************************
* Introduce players
**********************************************************************************
atwho:          subq.w  #1,attteller
                beq     atwho_nextone
atwho_ok:
                cmpi.w  #0,at7tel
                beq     show_crap
                cmpi.w  #2,at7tel
                beq     show_cap

                lea     ghostdata,a0
                move.w  #148,gxpos(a0)
                move.w  #170,gypos(a0)
                clr.w   gdir(a0)
                addq.w  #1,gfase(a0)
                cmpi.w  #5,gfase(a0)
                bne.s   f_not
                clr.w   gfase(a0)
f_not:          lea     ghostcols(pc),a1
                move.w  at7tel,d0
                move.w  hussel(pc,d0.w),d0
                move.w  0(a1,d0.w),gcolor(a0)
                move.w  atwho_tabeld(pc,d0.w),gdir(a0)
                move.w  #1,gplays(a0)
                clr.w   gblue(a0)
                clr.w   gstat(a0)
                movea.l abgp,a6
                bsr     printghosts
                move.l  a6,abgp

gogo:           move.w  at7tel,d1
                move.w  atwho_tabell(pc,d1.w),d0
                add.w   d1,d1
                movea.l a_tabel(pc,d1.w),a0
                lea     133*160.w,a1
                bsr     print
                rts

atwho_tabeld:      dc.w 0,2,1,3,4
a_tabel:      dc.l crapmann,capman,mysty,zany,scavy,batty,fiona
atwho_tabell:      dc.w 6,5,4,3,4,4,4
hussel:       dc.w 0,2,4,0,2,8,6

show_crap:      lea     player1x,a0
                lea     crapbss,a2
                move.w  #148,xpos(a0)
                move.w  #170,ypos(a0)
                move.w  #1,dir(a0)
                bsr     mid2
                movea.l abgp,a6
                bsr     printitnow
                move.l  a6,abgp
                bra     gogo

show_cap:       lea     player1x,a0
                lea     capbss,a2
                move.w  #148,xpos(a0)
                move.w  #170,ypos(a0)
                clr.w   dir(a0)
                bsr     mid2
                movea.l abgp,a6
                bsr     printitnow
                move.l  a6,abgp
                bra     gogo

atwho_nextone:       addq.w  #2,at7tel
                cmpi.w  #14,at7tel
                beq     incattptr
                move.w  #tijd1,attteller
                bra     atwho_ok


atgrt:          subq.w  #1,attteller
                beq     incattptr
                lea     grttaal(pc),a1
                move.w  taalkeuze(pc),d0
                add.w   d0,d0
                adda.w  d0,a1
                add.w   d0,d0
                adda.w  d0,a1
                movea.l (a1)+,a0
                move.w  (a1),d0
                lea     160*100.w,a1
                bsr     print
                cmpi.w  #tijd2,attteller
                bhi.s   g_not
                lea     edh(pc),a0
                lea     160*133.w,a1
                moveq   #5,d0
                bsr     print
                lea     fs(pc),a0
                lea     160*145.w,a1
                moveq   #4,d0
                bsr     print
g_not:          rts

atati:          bsr     initghosts
                bsr     initcm
                clr.w   dombo
                move.w  #-70*18,dombo1
                bra     incattptr

atat:           lea     player1x(pc),a0
                lea     player2x(pc),a4
                movea.l curlevelptrptr,a3
                addq.l  #2,a3
                moveq   #0,d4
                bsr     playermove

                movea.l abgp,a6
                lea     player1x(pc),a0
                lea     crapbss,a2
                bsr     animatecm
                bsr     printatt
                move.l  a6,abgp
                bsr     movegsts1
                bsr     printgst0
                bsr     gotcha0
                clr.w   caught2
                bsr     chkcol
                bsr     blink
                tst.w   aantalpuntjes
                beq     incattptr
                cmpi.w  #8,player1stat  ; dood?
                blt.s   .notend1
                bra     incattptr
.notend1:       rts

blink:          tst.w   logoteller
                bpl.s   a_rt
                move.w  dombo,d0
                addq.w  #1,d0
                and.w   #%0000000000011111,d0
                move.w  d0,dombo
                btst    #4,d0
                beq.s   a_rt
                lea     pftstaal(pc),a1
                move.w  taalkeuze,d0
                lsl.w   #1,d0
                adda.w  d0,a1
                lsl.w   #1,d0
                adda.w  d0,a1
                movea.l (a1)+,a0
                move.w  (a1),d0
                lea     160*110.w,a1
                bsr     print
a_rt:           tst.w   dombo
                bne.s   .rt1
                addi.w  #18,dombo1
                cmpi.w  #6*18,dombo1
                bne.s   .rt1
                clr.w   logodir
                clr.w   dombo1
.rt1:           rts

atate:          subq.w  #1,attteller
                bne.s   blink
                move.w  #stopthiscrazything,gamestate
                clr.w   attmode
                rts

incattptr:      movea.l attptr,a0
                tst.w   (a0)
                bpl.s   .nores
                lea     attlist(pc),a0
.nores:         move.w  (a0)+,attmode
                move.w  (a0)+,attteller
                move.w  (a0)+,newx
                move.l  a0,attptr
                rts

**********************************************************************************
* Main Attract Mode Sequence table
**********************************************************************************
attlist:      dc.w 4,tijd1,20           ; mode, teller, newx
              dc.w 56,tijd1,32          ; design
              dc.w 4,tijd3,20
              dc.w 8,tijd1,16           ; prog by
              dc.w 4,tijd3,20
              dc.w 12,tijd1,24          ; gfx by
              dc.w 4,tijd3,20
              dc.w 16,tijd1,28          ; mus by

              dc.w 4,tijd3,20           ;*
              dc.w 84,tijd1,16          ;* music player

              dc.w 4,tijd3,20
              dc.w 52,tijd1,32          ; level design

              dc.w 4,tijd3,20           ;*
              dc.w 60,tijd1,32          ;* more levels
              dc.w 4,tijd3,20           ;*
              dc.w 68,tijd1,32          ;* and some levels
              dc.w 4,tijd3,20           ;*
              dc.w 72,tijd1,24          ;* additional coding
              dc.w 4,tijd3,20           ;*
              dc.w 76,tijd1,28          ;* additional design
              dc.w 4,tijd3,20           ;*
              dc.w 80,tijd1,16          ;* fonts

              dc.w 4,tijd3,20
              dc.w 24,tijd1,24          ; weird ideas by
              dc.w 4,tijd3,20
              dc.w 20,tijd1,28          ; original gameconcept
              dc.w 4,tijd3,20

              dc.w 40,tijd1,60          ; Init attract
              dc.w 44,tijd2,60          ; Attract play
              dc.w 48,tijd2,60          ; Attract play einde
              dc.w 4,tijd3,20

atthi:        dc.w 4,tijd1,20           ; tijdsverdichting
              dc.w 28,tijd1,36          ; high score
              dc.w 4,tijd3,20
              dc.w 32,tijd1,24          ; spelers
              dc.w 4,tijd3,20

              dc.w 40,tijd1,60          ; Init attract
              dc.w 44,tijd2,60          ; Attract play
              dc.w 48,tijd2,60          ; Attract play einde

              dc.w 4,tijd1,20
              dc.w 36,tijd1,32          ; Greetings to
              dc.w 4,tijd3,20
              dc.w 64,tijd1,24          ; inspiration
              dc.w 4,tijd3,20
              dc.w 88,tijd1,24          ; inspiration2
              dc.w 4,tijd3,20
              dc.w 92,tijd1,32          ; inspiration3
              dc.w 4,tijd3,20

              dc.w 40,tijd1,60          ; Init attract
              dc.w 44,tijd2,60          ; Attract play
              dc.w 48,tijd2,60          ; Attract play einde

              dc.w -1

**********************************************************************************
* The 3 logo pop routs
**********************************************************************************
buildlogo:      move.w  logosoort,d0
                movea.l b_tabel(pc,d0.w),a0
                jmp     (a0)

b_tabel:      dc.l bl0,bl0,bl1,bl2

bl0:            lea     logo,a0
                movea.l screen,a1
                lea     160*50+8*2(a1),a1
                move.w  logoteller,d0
                bmi     bl0_nolob
                move.w  d0,d1
                and.w   #$fffe,d1
                lsl.w   #4,d1
                suba.w  d1,a1
                lsl.w   #2,d1
                suba.w  d1,a1
b_loop:         bsr     blbl
                lea     8*4(a1),a1
                dbra    d0,b_loop
bl0_nolob:         move.w  logoteller,d0
                tst.w   logodir
                bmi.s   .telop
                tst.w   d0
                bmi.s   d_not
                subq.w  #2,d0
                bra.s   d_not
.telop:         cmp.w   #logolengte-1,d0
                beq.s   d_not
                addq.w  #2,d0
d_not:          move.w  d0,logoteller
                rts

bl1:            tst.w   logoteller
                bmi.s   .noloa
                lea     logo,a0
                movea.l screen,a1
                lea     logodist,a2
                lea     199*160(a1),a3
                lea     160*35+8*2(a1),a1
                adda.w  (a2)+,a1
                moveq   #logolengte-1,d0
.loopa:         bsr     blbl
                lea     8*4(a1),a1
                adda.w  (a2)+,a1
                cmpa.l  a1,a3
                blt.s   .noloa
                dbra    d0,.loopa
.noloa:         move.w  logoteller,d0
                lea     logodist,a0
                tst.w   logodir
                bpl.s   .exita
                cmp.w   #logolengte-1,d0
                beq.s   .noadda
                addq.w  #1,d0
.noadda:        move.w  d0,logoteller
                bmi.s   .rta
.loop0a:        tst.w   (a0)
                beq.s   .nexta
                subi.w  #160,(a0)
.nexta:         addq.l  #2,a0
                dbra    d0,.loop0a
.rta:           rts

.exita:         tst.w   d0
                bmi.s   .rta
                moveq   #logolengte-1,d0
.loop1a:        addi.w  #160,(a0)+
                dbra    d0,.loop1a
                subq.w  #1,logoteller
                rts

bl2:            move.w  logoteller,d0
                tst.w   logodir
                bmi.s   .aac
                tst.w   d0
                bmi.s   bl2_exitc
                subq.w  #2,d0
                bra.s   .bbc
.aac:           cmp.w   #logolengte,d0
                beq.s   .bbc
                addq.w  #1,d0
.bbc:           move.w  d0,logoteller
                bmi.s   bl2_exitc
                lea     logo,a0
                movea.l screen,a1
                lea     160*7+8*2(a1),a1
                movea.l bl2trptr,a2
                lea     185*160(a1),a3
                tst.w   (a2)
                bpl.s   .yesc
                tst.w   logodir
                bmi.s   .upc
                addq.l  #4,a2

.upc:           subq.l  #2,a2           ; als aan einde
.yesc:          adda.w  bl2tra-bl2tr(a2),a1
                cmpa.l  a1,a3
                blt.s   .nolo0c
                moveq   #(logolengte-1)/2,d0
.loop0c:        bsr     blbl
                lea     8*4(a1),a1
                dbra    d0,.loop0c
.nolo0c:        adda.w  (a2)+,a1
                cmpa.l  a1,a3
                blt.s   .nolo1c
                moveq   #((logolengte-1)/2)-1,d0
.loop1c:        bsr     blbl
                lea     8*4(a1),a1
                dbra    d0,.loop1c
.nolo1c:        move.l  a2,bl2trptr
bl2_exitc:         rts

blbl:         rept 5
                movem.l (a1)+,d2-d7
                move.l  (a0)+,d1        ; d1=mask
                and.l   d1,d2
                and.l   d1,d3
                or.l    (a0)+,d2
                or.l    (a0)+,d3
                move.l  (a0)+,d1
                and.l   d1,d4
                and.l   d1,d5
                or.l    (a0)+,d4
                or.l    (a0)+,d5
                move.l  (a0)+,d1
                and.l   d1,d6
                and.l   d1,d7
                or.l    (a0)+,d6
                or.l    (a0)+,d7
                movem.l d2-d7,-4*6(a1)
              endr
                move.l  (a0)+,d1
                move.l  (a1),d2
                and.l   d1,d2
                or.l    (a0)+,d2
                move.l  d2,(a1)+
                move.l  (a1),d2
                and.l   d1,d2
                or.l    (a0)+,d2
                move.l  d2,(a1)+
                rts

logodist:     ds.w logolengte           ;bss
at7tel:       ds.w 1                    ;bss
logosoort:    ds.w 1                    ;bss

bl2trptr:     ds.l 1                    ;bss

bl2tr:        dc.w 28*160,27*160,25*160,22*160,18*160,13*160,7*160
              dc.w 6*160,11*160,15*160,18*160,20*160,21*160
              dc.w 20*160,18*160,15*160,11*160,6*160,0*160
              dc.w 5*160,9*160,12*160,14*160,15*160
              dc.w 15*160,14*160,12*160,9*160,5*160
              dc.w 4*160,7*160,9*160,10*160
              dc.w 9*160,7*160,4*160,0*160
              dc.w 3*160,5*160,6*160
              dc.w 6*160,5*160,3*160
              dc.w 2*160,3*160
              dc.w 2*160,0*160
              dc.w -1
              dc.w 1*160,3*160,6*160,10*160,15*160,21*160,28*160
              dc.w 36*160,45*160,55*160,66*160,78*160,91*160,105*160
              dc.w 120*160,136*160

bl2tra:       dc.w 0*160,1*160,3*160,6*160,10*160,15*160,21*160
              dc.w 28*160,28*160,28*160,28*160,28*160,28*160
              dc.w 28*160,28*160,28*160,28*160,28*160,28*160
              dc.w 23*160,19*160,16*160,14*160,13*160
              dc.w 13*160,14*160,16*160,19*160,23*160
              dc.w 28*160,28*160,28*160,28*160
              dc.w 28*160,28*160,28*160,28*160
              dc.w 25*160,23*160,22*160
              dc.w 22*160,23*160,25*160
              dc.w 28*160,28*160
              dc.w 28*160,28*160
              dc.w -1
              dc.w 29*160,31*160,34*160,38*160,43*160,49*160,56*160
              dc.w 64*160,73*160,83*160,94*160,106*160,119*160,133*160
              dc.w 158*160,174*160

              endpart
              >PART 'Select start options' ; **ZM*

; aanpassingen -> text veranderd.

options:        cmpi.w  #drawmode,gamestate
                blt.s   options_yes
                rts

options_yes:    cmpi.w  #attractmode,gamestate
                bge.s   options_yeah
                rts

options_yeah:   addq.l  #1,random1
                cmpi.w  #attractmode,gamestate
                bne.s   select

                lea     joy0,a0
                move.w  player1input,d0
                move.b  0(a0,d0.w),d1
                btst    #7,d1
                beq.s   opt2
                move.w  d0,selector     ; Player 1 gets to do all options
                clr.w   who_selects     ; Who really selects
                bra     set_select
opt2:           move.w  player2input,d0
                move.b  0(a0,d0.w),d1
                btst    #7,d1
                beq.s   optr
                move.w  d0,selector     ; Player 2 does all options selecting
                move.w  #1,who_selects
set_select:     move.w  #selectmode,gamestate
                move.w  #8,newx
                move.w  #1,lock
optr:           rts

select:         lea     opttaal,a6
                move.w  taalkeuze,d0
                add.w   d0,d0
                add.w   d0,d0
                movea.l 0(a6,d0.w),a6   ; Zet selectie text op scherm
                movea.l (a6)+,a0
                lea     160*87.w,a1
                move.w  (a6)+,d0
                bsr     print
                movea.l (a6)+,a0
                lea     160*102.w,a1
                move.w  (a6)+,d0
                bsr     print

                tst.w   lock
                beq.s   optest
                lea     joy0,a0
                adda.w  selector,a0
                btst    #7,(a0)
                bne.s   optr
                clr.w   lock

optest:         lea     joy0,a0
                tst.w   slower
                beq.s   optest_delay
                subq.w  #1,slower
                rts

optest_delay:   lea     choice,a1       ; Test joystick
                adda.w  selector,a0
                btst    #1,(a0)         ; joystick down?
                beq.s   optest_nod
                cmpi.w  #1,(a1)
                beq.s   optest_not
                addq.w  #1,(a1)
                move.w  #2,slower
                bra.s   optest_not

optest_nod:     btst    #0,(a0)         ; Joy up?
                beq.s   optest_not
                tst.w   (a1)
                beq.s   optest_not
                subq.w  #1,(a1)
                move.w  #2,slower

optest_not:     btst    #7,(a0)         ; Fire?
                beq.s   optest_rt
                tst.w   (a1)
                beq.s   start1
                cmpi.w  #1,(a1)
                beq.s   start2
optest_rt:      rts

start2:         lea     player1x(pc),a0 ; init player1
                move.w  #2,cont(a0)     ; 2 continue's
                bsr     addplayer
                lea     player2x(pc),a0 ; en 2
                move.w  #2,cont(a0)
                bsr     addplayer
                bra.s   startit

start1:         lea     player1x(pc),a0
                move.w  #2,cont(a0)
                move.w  #3,player2cont  ; 3 continue's, want doet nog niet mee
                tst.w   who_selects     ; wie speelt?
                beq.s   start1a
                lea     player2x(pc),a0
                move.w  #2,cont(a0)
                move.w  #3,player1cont
start1a:        bsr.s   addplayer

startit:        move.l  #atthi,attptr   ; Voor de attractmode
                move.w  #drawmode,gamestate
                move.w  #1,curlevel
                move.l  #level,curlevelptr
                move.l  level,curlevelptrptr
                clr.w   player1block    ; voor de zekerheid
                clr.w   player2block
                bsr     getrandom
                and.w   #15,d1
                move.w  d1,newbonusrandom ;(movebnus.s)
                clr.w   newbonusoffset

                move.w  muslevels,d0
                cmp.w   new_song,d0
                beq     no_7
                move.w  d0,new_song
                moveq   #4,d1
                moveq   #cm2_fade_out_song,d0
                jsr     sound_handler
                sf      startmusinactive
no_7:
                rts

addplayer:      move.w  #1,plays(a0)    ; speelt
                move.w  #nlives,lives(a0) ; levens
                move.l  #extravalues,exptr(a0) ; extra
                clr.l   scorel(a0)      ; longword score op 0
                clr.l   scores(a0)
                clr.l   scores+4(a0)
                clr.b   scores+8(a0)    ;clearscore
                rts

opttaal:      dc.l optned
              dc.l opteng
              dc.l optfra
              dc.l optdui
              dc.l optjiv

optned:       dc.l optned0
              dc.w 7
              dc.l optned1
              dc.w 8

optfra:       dc.l optfra0
              dc.w 7
              dc.l optfra1
              dc.w 8

opteng:       dc.l opteng0
              dc.w 12
              dc.l opteng1
              dc.w 12

optdui:       dc.l optdui0
              dc.w 8
              dc.l optdui1
              dc.w 8

optjiv:       dc.l optjiv0
              dc.w 5
              dc.l optjiv1
              dc.w 15

*                  1 SPELER
optned0:      dc.b 1,-1,28,25,14,21,14,27
*                  2 SPELERS
optned1:      dc.b 2,-1,28,25,14,21,14,27,28
*                  1 PLAYER GAME
opteng0:      dc.b 1,-1,25,21,10,34,14,27,-1,16,10,22,14
*                  2 PLAYER GAME
opteng1:      dc.b 2,-1,25,21,10,34,14,27,-1,16,10,22,14
*                  1 SPIELER
optdui0:      dc.b 1,-1,28,25,18,14,21,14,27
*                  2 SPIELER
optdui1:      dc.b 2,-1,28,25,18,14,21,14,27
*                  1 DUDE
optjiv0:      dc.b 1,-1,13,30,13,14
*                  2 DUDES TOGETHER
optjiv1:      dc.b 2,-2,13,30,13,14,28,-1,29,24,16,14,29,17,14,27
*                  1 JOUEUR
optfra0:      dc.b 1,-1,19,24,30,14,30,27
*                  2 JOUEURS
optfra1:      dc.b 2,-1,19,24,30,14,30,27,28
              even

choice:       dc.w 0                    ; De 'vorige' gekozen speeloptie.
;                                         0=1 player game
;                                         1=2 player game
selector:     dc.w 0                    ; Wie mag de opties selecteren? (BSS)
who_selects:  dc.w 0
opctr0:       dc.w 0
opctr1:       dc.w 0
opctr2:       dc.w 0
opctr3:       dc.w 0
slower:       dc.w 0
lock:         dc.w 0

              endpart
              >PART 'Start the game'    ; **BZ**

; aanpassingen -> text veranderd
;              -> double speed & score worden behouden tot volgende movie.

aantalblokjes equ 89

start:          cmpi.w  #drawmode,gamestate
                beq.s   starta
                clr.w   startctr
                rts

starta:         lea     startctr,a6
                addq.w  #1,(a6)
                cmpi.w  #1,(a6)
                bne.s   startb

                move.w  #32*7,newint    ;schermkleuren uit
                bsr     prepareleveltext
                rts

startb:         cmpi.w  #9,(a6)
                bne.s   startb1
                bsr     initlevel

startb1:        cmpi.w  #10,(a6)
                bge.s   startc
                rts

startc:         cmpi.w  #15,(a6)
                bge.s   startd
                move.w  #12,newx
                clr.w   player1y
                clr.w   player2y
                lea     starttaal(pc),a1
                move.w  taalkeuze(pc),d0
                add.w   d0,d0
                adda.w  d0,a1
                add.w   d0,d0
                adda.w  d0,a1
                movea.l (a1)+,a0
                move.w  (a1),d0
                lea     160*100.w,a1
                add.w   leveltextl,d0
                bsr     print
                bsr     buildbackground
                bsr     buildbackground
                bsr     buildbackground
                bsr     buildbackground
                rts

startd:         cmpi.w  #31,(a6)
                bge.s   starte

                lea     starttaal,a1
                move.w  taalkeuze,d0
                add.w   d0,d0
                adda.w  d0,a1
                add.w   d0,d0
                adda.w  d0,a1
                movea.l (a1)+,a0
                move.w  (a1),d0
                lea     160*100.w,a1
                add.w   leveltextl,d0
                bsr     print

                bsr     buildforeground
                bsr     buildforeground
                bsr     buildforeground
                rts

starte:         cmpi.w  #41,(a6)
                bge.s   startf
                bsr     buildforeground
                bsr.s   initcm

                lea     starttaal(pc),a1
                move.w  taalkeuze(pc),d0
                add.w   d0,d0
                adda.w  d0,a1
                add.w   d0,d0
                adda.w  d0,a1
                movea.l (a1)+,a0
                move.w  (a1),d0
                lea     160*100.w,a1
                add.w   leveltextl,d0
                bsr     print
                clr.w   newint
                rts

startf:         move.w  #playmode,gamestate
                move.w  #4,newx
                bsr     initghosts
; Level inits!
                tst.w   random1+2       ; Als random toevallig 0 is geworden
                bne.s   sf1
                move.w  #$1234,random1+2
sf1:            rts

initcm:         movea.l curlevelptrptr,a0 ;plays, lives, exptr in addplayer
                clr.l   caught1
                lea     player1x,a1
                lea     player2x,a2

                move.l  ldplayer1xy(a0),xpos(a1) ; ypos gaat mee vanwege .l
                move.w  ldplayer1xy+4(a0),dir(a1)
                move.w  #2,fase0(a1)    ; mondje half open
                clr.w   fase1(a1)       ; fase1=0
                clr.w   aftel(a1)
                clr.w   stat(a1)        ; status is 0
;                clr.w   double(a1)      ; geen dubbele score
;                clr.w   speed(a1)       ; geen extra speed
                tst.w   plays(a1)       ; alleen 1 als speler speelt
                beq.s   icma
                clr.w   block(a1)       ; evt. teller op 0

icma:           move.l  ldplayer2xy(a0),xpos(a2)
                move.w  ldplayer2xy+4(a0),dir(a2)
                move.w  #2,fase0(a2)
                clr.w   fase1(a2)
                clr.w   aftel(a2)
                clr.w   stat(a2)
;                clr.w   double(a2)
;                clr.w   speed(a2)
                tst.w   plays(a2)
                beq.s   icmb
                clr.w   block(a2)

icmb:           tst.w   plays(a1)       ; speelt 1?
                bne.s   icm0
                move.w  ypos(a2),ypos(a1) ; nee, dan ypos gelijk

icm0:           tst.w   plays(a2)       ; speelt 2?
                bne.s   icm1
                move.w  ypos(a1),ypos(a2) ; nee, dan ypos gelijk
icm1:           rts

numtaal:      dc.l numned,numeng,numfra,numdui,numjiv
starttaal:    dc.l startned
              dc.w 4
              dc.l starteng
              dc.w 5
              dc.l startfra
              dc.w 6
              dc.l startdui             ; Z: Duits had nog geen eigen entry,
              dc.w 6                    ; en daarom stond 't niveau altijd op 0.
              dc.l startjiv             ; is nu OK.
              dc.w 5

*                  NIVO
startned:     dc.b 23,18,31,24,-1
numned:       ds.b 3
*                  LEVEL
starteng:     dc.b 21,14,31,14,21,-1
numeng:       ds.b 3
*                  NIVEAU
startfra:     dc.b 23,18,31,14,10,30,-1
numfra:       ds.b 3
*                  NIVEAU
startdui:     dc.b 23,18,31,14,10,30,-1
numdui:       ds.b 3
*                  STAGE
startjiv:     dc.b 28,29,10,16,14,-1
numjiv:       ds.b 3
              even

initlevel:      movea.l curlevelptrptr,a0
                move.l  a0,levelptr
                clr.w   aantalpuntjes   ; Aantal op te eten dots op 0
                move.w  #-1,bonusx      ; geen bonus
                move.l  #scherm1,bblockscrptr
                addi.l  #levelbegin,levelptr
                move.l  #scherm1,levelscrptr
                move.l  #dirlayout,layoutptr
                move.l  #puntjeslayout,playoutptr
                move.w  (a0),d0
                move.w  d0,levelctr
                lsl.w   #3,d0           ; d0 * 8
                move.w  d0,templimiet
                movea.l curlevelptr,a0
                lea     bblock,a1
                adda.w  46(a0),a1       ; initialiseer achtergrond patroon
                move.l  a1,bblockptr
                clr.w   bonusmode
                cmpi.w  #1,40(a0)       ; bonuslevel?
                bne.s   il0
                move.w  #10000,aantalpuntjes ; geen gelazer
                move.w  #1,bonusmode    ; bonuslevel
                move.w  #21*64-1,bonusafteltijd
il0:            movea.l 42(a0),a0       ; zet levelkleur
                bsr     transformcolors0
                rts

prepareleveltext:
                move.w  curlevel,d0
                cmp.w   #1000,d0        ; level >= 1000?
                blt.s   plt0
                move.w  #999,d0         ; maxlevel = 999
plt0:           move.w  d0,d1
                lea     numtaal,a2
                move.w  taalkeuze,d2
                add.w   d2,d2
                add.w   d2,d2
                movea.l 0(a2,d2.w),a2
                movea.l a2,a3
                clr.b   (a2)
                clr.b   1(a2)
                clr.b   2(a2)
lvl100:         cmp.w   #100,d0
                blt.s   lvl10a
                addq.b  #1,(a2)
                sub.w   #100,d0
                bra.s   lvl100
lvl10a:         addq.l  #1,a2
lvl10:          cmp.w   #10,d0
                blt.s   lvl1a
                addq.b  #1,(a2)
                sub.w   #10,d0
                bra.s   lvl10
lvl1a:          addq.l  #1,a2
lvl1:           cmp.w   #1,d0
                blt.s   lvlr
                addq.b  #1,(a2)
                subq.w  #1,d0
                bra.s   lvl1
lvlr:           cmp.w   #100,d1
                blt.s   lvls0
                move.w  #3,leveltextl
                rts
lvls0:          cmp.w   #10,d1
                blt.s   lvls1
                move.w  #2,leveltextl
                move.b  1(a3),(a3)
                move.b  2(a3),1(a3)
                rts
lvls1:          move.w  #1,leveltextl
                move.b  2(a3),(a3)
                rts

buildbackground:
                movea.l bblockscrptr,a0
                cmpa.l  #scherm1+160*16,a0
                beq.s   bbgr
                movea.l a0,a2
                movea.l bblockptr,a1
                move.l  (a1)+,d0
                move.l  (a1)+,d1
                move.l  a1,bblockptr
                moveq   #24,d7
bbg0:           moveq   #18,d6
bbg1:           move.l  d0,(a2)+
                move.l  d1,(a2)+
                dbra    d6,bbg1
                move.l  d0,(a2)
                andi.l  #$ff00ff00,(a2)+
                move.l  d1,(a2)
                andi.l  #$ff00ff00,(a2)+
                lea     160*15(a2),a2
                dbra    d7,bbg0
                lea     160(a0),a0
                move.l  a0,bblockscrptr
bbgr:           rts

buildpreshift:  lea     buildbss,a0
                lea     buildmsk,a1
                move.w  #(aantalblokjes*8)-1,d0
bps0:           move.b  (a1)+,d1
                move.b  d1,(a0)+
                move.b  d1,(a0)+
                move.b  d1,(a0)+
                move.b  d1,(a0)+
                dbra    d0,bps0
bfgr:           rts

levelscrptr:  ds.l 1                    ;bss    ;scherm1
levelctr:     ds.w 1                    ;bss    ;27
layoutptr:    ds.l 1                    ;bss
playoutptr:   ds.l 1                    ;bss

buildforeground:
                move.w  levelctr,d0
                beq.s   bfgr
                subq.w  #1,d0
                move.w  d0,levelctr
                movea.l levelptr,a0
                movea.l levelscrptr,a1
                movea.l playoutptr,a5
                movea.l layoutptr,a4
                movea.l a1,a6
                moveq   #1,d7
                moveq   #38,d0
bfg0:           moveq   #0,d1
                move.b  (a0)+,d1
                cmp.w   #64,d1          ; richting?
                blt.s   bfga
                move.b  #0,(a4)+
                move.b  #0,(a5)+
                sub.b   #60,d1
                bra.s   bfgc
bfga:
                move.b  d1,(a4)+
                cmp.b   #16,d1
                blt.s   bfgb
                cmp.b   #32,d1
                blt.s   bfgb0
                cmp.b   #48,d1
                blt.s   bfgb1
                moveq   #3,d1           ; spatie langzaam
                clr.b   (a5)+
                bra.s   bfgc
bfgb1:          moveq   #2,d1           ; powerpil
                addq.w  #1,aantalpuntjes
                move.b  d1,(a5)+
                bra.s   bfgc
bfgb0:          moveq   #1,d1           ; spatie
                move.b  #0,(a5)+
                bra.s   bfgc
bfgb:           moveq   #0,d1           ; puntje
                addq.w  #1,aantalpuntjes
                move.b  #1,(a5)+
bfgc:
                lsl.w   #5,d1
                lea     buildblk,a2
                adda.w  d1,a2
                lea     buildbss,a3
                adda.w  d1,a3

pos           set 0
              rept 8
                move.l  (a3)+,d1

                movep.l pos(a1),d3
                and.l   d1,d3
                or.l    (a2)+,d3
                movep.l d3,pos(a1)

pos           set pos+160
              endr

                adda.w  d7,a1
                cmp.w   #1,d7
                bne.s   bfg1
                moveq   #7,d7
                bra.s   bfg2
bfg1:           moveq   #1,d7
bfg2:           dbra    d0,bfg0
                lea     160*8(a6),a6
                move.l  a4,layoutptr
                move.l  a5,playoutptr
                move.l  a6,levelscrptr
                move.l  a0,levelptr
                rts

              endpart
              >PART 'Weghalen als klaar'
checknumber:                            ; Test programma, verwijderen als klaar

;a1=pos op scherm
;d0=value (word)
                movem.l d0-a6,-(sp)
                clr.l   l10000
                clr.w   l1
cn10000:
                cmp.w   #9999,d0
                bls.s   cn1000
                addq.b  #1,l10000
                sub.w   #10000,d0
                bra.s   cn10000
cn1000:
                cmp.w   #999,d0
                bls.s   cn100
                addq.b  #1,l1000
                sub.w   #1000,d0
                bra.s   cn1000
cn100:
                cmp.w   #99,d0
                bls.s   cn10
                addq.b  #1,l100
                sub.w   #100,d0
                bra.s   cn100
cn10:
                cmp.w   #9,d0
                bls.s   cn1
                addq.b  #1,l10
                sub.w   #10,d0
                bra.s   cn10
cn1:
                tst.w   d0
                beq.s   cn0
                addq.b  #1,l1
                subq.w  #1,d0
                bra.s   cn1
cn0:
                lea     l10000,a0
                moveq   #4,d0
cnl:            tst.b   (a0)
                bne.s   cnp
                addq.l  #1,a0
                subq.w  #1,d0
                bne.s   cnl
cnp:            bsr     print
                movem.l (sp)+,d0-a6
                rts


l10000:       dc.b 0
l1000:        dc.b 0
l100:         dc.b 0
l10:          dc.b 0
l1:           dc.b 0
              dc.b 0

              endpart
              >PART 'Zet crapman op scherm' **b**

; aanpassingen -> teken routine veranderd. (sneller)
;              -> y spiegel routine toegevoegd. (scheelt een hele hoop kbytes)

print0        equ 360
print1        equ 5760
printcm:
                cmpi.w  #playmode,gamestate
                beq.s   printcm0
                rts
printcm0:
                movea.l abgp,a6
                lea     player1x,a0
                lea     crapbss,a2
                bsr.s   printit
                lea     player2x,a0
                lea     capbss,a2
                bsr.s   printit
                move.l  a6,abgp
rzoveel:        rts
printit:
                tst.w   plays(a0)       ; Leeftie nog?
                beq.s   rzoveel         ; nee
printatt:                               ; speciaal voor attmode
                cmpi.w  #8,stat(a0)     ; status = terug naar home?
                beq.s   rzoveel         ; yep
                tst.w   aftel(a0)       ; Onkwetsbaar?
                beq.s   printitnow
                subq.w  #1,aftel(a0)    ; Verlaag de teller
                btst    #0,aftel+1(a0)  ; knipperen?
                bne.s   rzoveel

printitnow:
                lea     scherm1,a1
                moveq   #0,d0
                move.w  ypos(a0),d0
                lsl.l   #5,d0
                adda.l  d0,a1
                lsl.l   #2,d0
                adda.l  d0,a1           ; xpos*160
                move.w  xpos(a0),d0
                move.w  d0,d1
                and.w   #$fff0,d0
                lsr.w   #1,d0
                adda.w  d0,a1
                and.w   #$000f,d1
                mulu    #print0,d1
                move.w  dir(a0),d0      ; Direction
                mulu    #4*print1,d0
                move.w  fase0(a0),d2    ; Fase
                and.w   #$000f,d2
                mulu    #print1,d2
                adda.l  d2,a2
                adda.w  d1,a2
                adda.l  d0,a2

                cmpi.w  #3,dir(a0)
                beq     spiegel_y
                suba.l  a3,a3
draw_cm:
              rept 15
                movem.l (a1),d4-d7
                movem.l d4-d7,-(a6)
                move.l  (a2)+,d0
                and.l   d0,d4
                and.l   d0,d5
                or.l    (a2)+,d4
                or.l    (a2)+,d5
                move.l  (a2)+,d0
                and.l   d0,d6
                and.l   d0,d7
                or.l    (a2)+,d6
                or.l    (a2)+,d7
                movem.l d4-d7,(a1)
                lea     160(a1),a1
                suba.l  a3,a2
              endr

                move.w  #4,-(a6)        ; lengte van object (0,4,8 enz)
                move.w  #14,-(a6)       ; hoogte van object
                move.l  a1,-(a6)        ; screenadres
                rts


spiegel_y:      suba.l  #4*print1,a2
                lea     6*4*14(a2),a2
                movea.l #6*4*2,a3
                bra     draw_cm

              endpart
              >PART 'Beweeg Crappie'    ; ****maybehigh zit hier!
movecm:
                cmpi.w  #playmode,gamestate
                beq.s   mcm0
                rts

mcm0:           lea     player1x(pc),a0
                lea     player2x(pc),a4
                movea.l curlevelptrptr,a3
                addq.l  #2,a3
                moveq   #0,d4
                bsr.s   moveit
mcm1:           exg     a0,a4
                addq.l  #6,a3           ; rts zit al in moveit
                moveq   #1,d4
moveit:
                tst.w   plays(a0)       ;plays?
                bne.s   cml
gameoverspecial:                        ;wordt ook aangeroepen door gameover!
                movea.l curlevelptr,a2
                move.w  34(a2),d7       ; snelheid
                add.w   speed(a4),d7    ; evt extra snelheid
                cmp.w   #6,d7
                blt.s   sync0
                moveq   #6,d7
sync0:          move.w  ypos(a0),d0     ; ypos
                cmp.w   ypos(a4),d0     ; vergelijk met de andere
                beq.s   nosync
                blt.s   sync1
                subq.w  #1,ypos(a0)     ; omhoog
                bra.s   sync2
sync1:          addq.w  #1,ypos(a0)     ; omlaag
sync2:          dbra    d7,sync0
nosync:         rts
cml:
                bsr.s   animatecm
                bsr.s   playermove
                rts
animatecm:                              ; Zorg dat CM 'hapt'
                tst.w   stat(a0)        ; status
                bne.s   mide1           ; niet 0, niet happen
                cmpi.w  #300,block(a0)
                blt.s   mid2
                move.w  #300,block(a0)
                cmpi.w  #2,fase0(a0)
                bne.s   mid2
                rts

mid2:           move.w  fase0(a0),d0
                move.w  fase1(a0),d1
                bne.s   mid0
mid1:           moveq   #0,d1
                cmp.w   #3,d0
                beq.s   mid0
                addq.w  #1,d0
                bra.s   mide
mid0:           moveq   #1,d1
                tst.w   d0
                beq.s   mid1
                subq.w  #1,d0
mide:           move.w  d0,fase0(a0)
                move.w  d1,fase1(a0)
mide1:          rts

playermove:
                move.w  stat(a0),d0
                movea.l .playertab(pc,d0.w),a6
                jmp     (a6)
.playertab:
              dc.l dothemove,kindly_die,.btb,.playerwait,maybehigh
.playerwait:
                tst.w   block(a0)
                beq.s   .normal
                subq.w  #1,block(a0)
                rts
.normal:
                clr.w   stat(a0)        ; status normaal
                rts

.btb:           movea.l curlevelptr,a2
                move.w  34(a2),d7
backtobase:
                move.w  ypos(a0),d0     ; current y pos
                cmp.w   2(a3),d0        ; vergelijk start pos
                beq.s   btb1
                blt.s   btb0
                subq.w  #1,ypos(a0)     ; omhoog
                bra.s   btbe
btb0:           addq.w  #1,ypos(a0)     ; of omlaag
btbe:           dbra    d7,backtobase   ; voor snelheid
                rts
btb1:           move.w  (a3),xpos(a0)   ; x moet ook op startpos
                move.w  2(a3),ypos(a0)  ; y voor de zekerheid ook
                move.w  4(a3),dir(a0)   ; en richting
                move.w  #12,stat(a0)    ; Status op even wachten
                move.w  #24,block(a0)   ; wachttijd
                move.w  #onkwetsbaartijd,aftel(a0)
                subq.w  #1,lives(a0)    ; 1 leven minder...
btbr:           rts

kindly_die:                             ; CM draait rond alstie doodgaat
                btst    #0,block+1(a0)
                beq.s   kd0
                move.w  fase1(a0),d7    ; 8(a0) wordt misbruikt als teller
                addq.w  #2,d7
                and.w   #7,d7
                move.w  d7,fase1(a0)
                move.w  poses(pc,d7.w),dir(a0) ;dir
kd0:
                subq.w  #1,block(a0)    ; 14 wordt ook misbruikt als teller
                bne.s   kd1
                move.w  #8,stat(a0)     ; status bijstellen
                clr.w   fase1(a0)
                clr.w   speed(a0)       ; geen extra speed
                clr.w   double(a0)      ; geen dubbele score
                tst.w   lives(a0)       ; levens
                bne.s   kd1             ; er zijn nog
                move.w  #16,stat(a0)    ; checkhigh
                move.w  #continuetijd,block(a0) ;aftellen voor continue
kd1:            rts
poses:        dc.w 0,3,1,2

maybehigh:
                move.l  a0,-(sp)
                clr.w   plays(a0)       ; dag
                tst.w   cheatmode
                bne.s   mhr
                move.w  #128,d0
                cmpa.l  #player1x,a0
                beq.s   mh1
                addq.w  #1,d0           ;129
mh1:            lea     scores(a0),a0
                lea     hcheck,a1
                move.b  d0,(a1)+
                moveq   #8,d0
mh0:            move.b  (a0)+,(a1)+
                dbra    d0,mh0
                bsr     checkhighscore
mhr:            movea.l (sp)+,a0
                rts

matt:           bsr     getrandom
                and.w   #1,d1
                addq.w  #1,d1
                move.w  d1,d6
                cmpi.w  #2,dir(a0)
                blt.s   plmo1
                lsl.w   #2,d6
                bra.s   plmo1
; Waar moet CM heen?
dothemove:
                movea.l curlevelptr,a2
                move.w  34(a2),d7       ; Snelheid
                add.w   speed(a0),d7    ; evt. extra speed
                cmp.w   #6,d7           ; begrens de snelheid
                blt.s   plmo0
                moveq   #6,d7           ; 7 is max
plmo0:
                cmpi.w  #attractmode,gamestate
                beq.s   matt
                move.w  input(a0),d6
                lea     joy0,a1
                move.b  0(a1,d6.w),d6
plmo1:          and.w   #15,d6
                move.w  dir(a0),d0      ; direction
                bne.s   joyt1           ; 0=left
                bclr    #2,d6           ; clear dir-bitje (want is niet interessant)
                bra.s   playermove1
joyt1:          cmp.w   #1,d0           ; 1=right
                bne.s   joyt2
                bclr    #3,d6
                bra.s   playermove1
joyt2:          cmp.w   #2,d0           ; 2=up
                bne.s   joyt3
                bclr    #0,d6
                bra.s   playermove1
joyt3:          bclr    #1,d6           ; 3=down

playermove1:
                move.w  xpos(a0),d0
                move.w  ypos(a0),d5
                lsr.w   #3,d0
                lsr.w   #3,d5
                move.w  d0,d2
                move.w  d5,d3
                addq.w  #1,d0           ; Vanwege de muren
                addq.w  #1,d5           ; Idem
                mulu    #veldlengte,d5  ; ypos*veldlengte(39)
                add.w   d0,d5
                lea     puntjeslayout,a1
                tst.b   0(a1,d5.w)
                beq.s   geenpuntje
                tst.w   d4
                bne.s   delx
                move.w  d2,del1
                move.w  d3,del1+2
                bra.s   dely
delx:           move.w  d2,del2
                move.w  d3,del2+2
dely:
                cmpi.b  #1,0(a1,d5.w)   ; 1=normaal puntje (2=pp)
                beq.s   dely1
                move.w  d4,d0
                moveq   #0,d1
                movea.l curlevelptr,a2
                move.w  36(a2),d1       ; puntscore
                lsl.w   #2,d1           ; 4 keer score voor powerpil
                bsr     addscore        ; (+1 keer de normale score = 5 keer)
                bsr     turnblue
dely1:
                clr.b   0(a1,d5.w)
                subq.w  #1,aantalpuntjes
                move.w  d4,d0
                moveq   #0,d1
                movea.l curlevelptr,a2
                move.w  36(a2),d1       ; puntscore
                bsr     addscore
geenpuntje:

                move.w  xpos(a0),d0     ; playerx
                subq.w  #4,d0
                and.w   #7,d0
                bne     justmovealong
                move.w  ypos(a0),d0     ; playery
                subq.w  #4,d0
                and.w   #7,d0
                bne     justmovealong

boundary:                               ; Happie zit op een 8 bij 8 grens. What next?
                move.w  d5,d1
                lea     dirlayout,a1
                move.b  0(a1,d1.w),d2   ; d2 bevat mogelijke richtingen (hopelijk)
                and.w   #$000f,d2
                move.w  dir(a0),d5      ; d5 bevat 'vorige' richting

                tst.w   d6              ; welke richting staat de joystick
                beq.s   cb1             ; 0, meteen doorgaan
; 0 is als joystick niet wordt gebruikt
; of als speler joystick in curdir houdt
                btst    #0,d6           ; omhoog?
                beq.s   joyt4
                moveq   #2,d0
                bra.s   checkblocked
joyt4:          btst    #1,d6           ; omlaag?
                beq.s   joyt5
                moveq   #3,d0
                bra.s   checkblocked
joyt5:          btst    #2,d6           ; links?
                beq.s   joyt6
                moveq   #0,d0
                bra.s   checkblocked
joyt6:          moveq   #1,d0           ; rechts

checkblocked:
                move.w  d0,dir(a0)      ; playerdir
                lsl.w   #4,d0           ; *16
                add.w   d2,d0
                lea     dirtab,a1
                tst.b   0(a1,d0.w)
                bne.s   cb1
                move.w  d5,dir(a0)      ; vorige playerdir terugzetten
cb1:
                addq.w  #1,block(a0)    ; block status
                move.w  dir(a0),d0
                lsl.w   #4,d0
                add.w   d2,d0
                lea     dirtab,a1
                tst.b   0(a1,d0.w)
                beq.s   realmove
                clr.w   block(a0)       ; block status opheffen
                bra.s   realmove

justmovealong:
                tst.w   d6
                beq.s   realmove
                move.w  dir(a0),d5      ; playerdir in d5
                btst    #0,d6           ; omhoog?
                beq.s   joyt7
                cmp.w   #3,d5           ; Gaat hij omlaag?
                bne.s   realmove        ; nee? dan mag je dus niet omhoog
                moveq   #2,d0           ; omhoog!
                bra.s   jmae
joyt7:          btst    #1,d6
                beq.s   joyt8
                cmp.w   #2,d5
                bne.s   realmove
                moveq   #3,d0
                bra.s   jmae
joyt8:          btst    #2,d6
                beq.s   joyt9
                cmp.w   #1,d5
                bne.s   realmove
                moveq   #0,d0
                bra.s   jmae
joyt9:          tst.w   d5
                bne.s   realmove
                moveq   #1,d0
jmae:           move.w  d0,4(a0)        ; Joepie

maxxpos       equ 296
realmove:
                tst.w   block(a0)       ; Blocked?
                bne.s   rme
                move.w  dir(a0),d0
                bne.s   rm1
                subq.w  #1,xpos(a0)
                bpl.s   rme
                addi.w  #maxxpos,xpos(a0)
                bra.s   rme
rm1:            cmp.w   #1,d0
                bne.s   rm2
                addq.w  #1,xpos(a0)
                cmpi.w  #maxxpos+1,xpos(a0)
                blt.s   rme
                subi.w  #maxxpos,xpos(a0)
                bra.s   rme
rm2:            cmp.w   #2,d0
                bne.s   rm3
                subq.w  #1,ypos(a0)
                bra.s   rme
rm3:            addq.w  #1,ypos(a0)

rme:            dbra    d7,plmo0
                rts
dirtab:
              dc.b 0,0,0,0,1,1,1,1,0,0,0,0,1,1,1,1
              dc.b 0,0,0,0,0,0,0,0,1,1,1,1,1,1,1,1
              dc.b 0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1
              dc.b 0,0,1,1,0,0,1,1,0,0,1,1,0,0,1,1

              endpart
              >PART 'Gooi rotzooi weg'

erasetabel:   dc.l erase2,erase3,erase4,erase5,erase6,erase7

alienerase:     movea.l abgp,a1         ; pointer naar bg opslag
aler1:          cmpa.l  #alienbackground,a1
                bne.s   aler0
                move.l  a1,abgp
                rts
aler0:
                movea.l (a1)+,a0        ; screenpointer
                move.w  (a1)+,d7        ; hoogte
                move.w  (a1)+,d1        ; lengte

                movea.l erasetabel(pc,d1.w),a6
                jmp     (a6)

erase2:         lea     -160(a0),a0
                move.l  (a1)+,4(a0)
                move.l  (a1)+,(a0)
                dbra    d7,erase2
                bra.s   aler1

erase3:         lea     -160(a0),a0
                movem.l (a1)+,d0-d3
                movem.l d0-d3,(a0)
                dbra    d7,erase3
                bra.s   aler1

erase4:         lea     -160(a0),a0
                movem.l (a1)+,d0-d5
                movem.l d0-d5,(a0)
                dbra    d7,erase4
                bra.s   aler1

erase5:         lea     -160(a0),a0
                movem.l (a1)+,d0-d6/a2
                movem.l d0-d6/a2,(a0)
                dbra    d7,erase5
                bra.s   aler1

erase6:         lea     -160(a0),a0
                movem.l (a1)+,d0-d6/a2-a4
                movem.l d0-d6/a2-a4,(a0)
                dbra    d7,erase6
                bra.s   aler1

erase7:         lea     -160(a0),a0
                movem.l (a1)+,d0-d6/a2-a6
                movem.l d0-d6/a2-a6,(a0)
                dbra    d7,erase7
                bra     aler1

abgp:         dc.l alienbackground

              endpart
              >PART 'Verwijder opgegeten puntjes'
;       Verwijder puntjes die worden opgegeten.

deletepuntje:
                lea     del1,a0
                lea     bblockbss,a2
                movea.l curlevelptr,a3
                adda.w  46(a3),a2
                bsr.s   dp1
                lea     del2,a0         ; rts zit al in routine

dp1:            move.w  (a0),d0
                bmi.s   dpe
                move.w  #-1,(a0)+
                moveq   #0,d1
                move.w  (a0),d1
                btst    #0,d0           ; d0 oneven of even?
                bne.s   dp3
                btst    #0,d1
                bne.s   dp2
                lea     96(a2),a0       ; d0 & d1 even
                bra.s   dpput
dp2:            lea     64(a2),a0       ; d0 even, d1 oneven
                bra.s   dpput
dp3:            btst    #0,d1
                bne.s   dp4
                lea     32(a2),a0       ; d0 oneven, d1 even
                bra.s   dpput
dp4:            lea     (a2),a0         ; d0 & d1 oneven

dpput:          lea     scherm1+8*160,a1
                lsl.l   #8,d1
                adda.l  d1,a1
                lsl.l   #2,d1
                adda.l  d1,a1
;mulu  #160*8,d1
                bclr    #0,d0
                beq.s   dpp0
                addq.w  #7,a1
dpp0:           addq.w  #1,a1
                lsl.w   #2,d0
                adda.w  d0,a1
                moveq   #7,d7
dpp1:           move.b  (a0)+,(a1)
                move.b  (a0)+,2(a1)
                move.b  (a0)+,4(a1)
                move.b  (a0)+,6(a1)
                lea     160(a1),a1
                dbra    d7,dpp1
dpe:            rts

del1:         dc.w -1,0
del2:         dc.w -1,0

              endpart
              >PART 'Beweeg bonus cijfers & letters' ;**B**

; aanpassingen -> reverse IT

maxbonus      equ 22
bonusvars     equ 10

bonus:          cmpi.w  #pausemode,gamestate
                bne.s   bonusw
                rts

bonusw:         movea.l abgp,a5
                lea     bonusblok,a6
                moveq   #maxbonus-1,d7
bonus0:         movea.l d7,a2
                tst.l   (a6)
                bne.s   bonus1
bret:           adda.w  #bonusvars,a6
                move.l  a2,d7
                dbra    d7,bonus0
                move.l  a5,abgp
                rts

bonus1:         movea.l (a6),a1
.ll:            move.w  (a1)+,d0
                cmp.w   #127,d0
                bne.s   bonus2
                clr.l   (a6)
                bra.s   bret

bonus2:         moveq   #0,d1
                move.w  (a1)+,d1
                move.l  a1,(a6)
                add.w   4(a6),d0        ; Tel beginpos op
                add.w   6(a6),d1        ; d0=x, d1=y
                bpl.s   b2a             ; y<0?
                moveq   #0,d1           ; y=0
b2a:            lea     scherm1,a0
                lsl.l   #5,d1
                adda.l  d1,a0
                lsl.l   #2,d1
                adda.l  d1,a0           ; a0=d1*160 + a0
                move.w  d0,d1
                bmi     tr1             ; linker limiet
                cmp.w   #302,d0         ; rechter limiet
                bge     tr3
                and.w   #$7ff0,d0
                lsr.w   #1,d0
                adda.w  d0,a0
                moveq   #0,d0
                move.w  8(a6),d0
;mulu  #bonushoogte*bonuslengte*16,d0
                lsl.l   #7,d0
                lea     smlbss,a1
                adda.l  d0,a1
                lsl.l   #2,d0
                adda.l  d0,a1
                lsl.l   #2,d0
                adda.l  d0,a1

                and.w   #$000f,d1
                mulu    #bonushoogte*bonuslengte,d1

                adda.w  d1,a1

              rept 7
                move.l  (a1)+,d1        ;masks
                move.l  (a1)+,d2
                movem.l (a0),d4-d7
                movem.l d4-d7,-(a5)

                and.l   d1,d4
                and.l   d1,d5
                and.l   d2,d6
                and.l   d2,d7
                or.l    (a1)+,d4
                or.l    (a1)+,d5
                or.l    (a1)+,d6
                or.l    (a1)+,d7
                movem.l d4-d7,(a0)
                lea     160(a0),a0
              endr

                move.w  #4,-(a5)
                move.w  #6,-(a5)
                move.l  a0,-(a5)
                bra     bret

tr1:
                cmp.w   #-1-10,d0
                bls     bret

                moveq   #0,d0
                move.w  8(a6),d0
                lsl.w   #7,d0
                lea     smlbss,a1
                adda.l  d0,a1
                lsl.l   #2,d0
                adda.l  d0,a1
                lsl.l   #2,d0
                adda.l  d0,a1
                and.w   #$000f,d1
                mulu    #bonushoogte*bonuslengte,d1

                adda.w  d1,a1
                moveq   #6,d0
tr2:
                move.l  (a1)+,d1        ;masks
                move.l  (a1)+,d2
                move.l  (a0),d5
                move.l  4(a0),d6
                move.l  d5,-(a5)
                move.l  d6,-(a5)

                addq.l  #8,a1
                and.l   d2,d5
                or.l    (a1)+,d5
                move.l  d5,(a0)+
                and.l   d2,d6
                or.l    (a1)+,d6
                move.l  d6,(a0)

                lea     156(a0),a0
                dbra    d0,tr2

                move.w  #0,-(a5)
                move.w  #6,-(a5)
                move.l  a0,-(a5)
                bra     bret

tr3:
                cmp.w   #311,d0
                bgt     bret
                cmp.w   #304,d0
                blt.s   trspecial

                move.l  #$ff00ff00,d5
                and.w   #$7ff0,d0
                lsr.w   #1,d0           ; d0=d0/2
                adda.w  d0,a0           ; a0=a0+d0
                moveq   #0,d0
                move.w  8(a6),d0
                lsl.w   #7,d0
                lea     smlbss,a1
                adda.l  d0,a1
                lsl.l   #2,d0
                adda.l  d0,a1
                lsl.l   #2,d0
                adda.l  d0,a1
                and.w   #$000f,d1
                mulu    #bonushoogte*bonuslengte,d1

                adda.w  d1,a1
                moveq   #6,d0
tr4:
                move.l  (a1)+,d1        ;masks
                move.l  (a1)+,d2
                move.l  (a0),d3
                move.l  4(a0),d4
                move.l  d3,-(a5)
                move.l  d4,-(a5)

                and.l   d1,d3
                or.l    (a1)+,d3
                and.l   d5,d3
                move.l  d3,(a0)+
                and.l   d1,d4
                or.l    (a1)+,d4
                and.l   d5,d4
                move.l  d4,(a0)
                addq.l  #8,a1

                lea     156(a0),a0
                dbra    d0,tr4

                move.w  #0,-(a5)
                move.w  #6,-(a5)
                move.l  a0,-(a5)
                bra     bret

trspecial:                              ; voor 301-304...
                and.w   #$7ff0,d0
                lsr.w   #1,d0
                adda.w  d0,a0
                moveq   #0,d0
                move.w  8(a6),d0
                lsl.w   #7,d0
                lea     smlbss,a1
                adda.l  d0,a1
                lsl.l   #2,d0
                adda.l  d0,a1
                lsl.l   #2,d0
                adda.l  d0,a1

                and.w   #$000f,d1
                mulu    #bonushoogte*bonuslengte,d1

                adda.w  d1,a1

              rept 7
                move.l  (a1)+,d1        ;masks
                move.l  (a1)+,d2
                movem.l (a0),d4-d7
                movem.l d4-d7,-(a5)

                and.l   d1,d4
                and.l   d1,d5
                and.l   d2,d6
                and.l   d2,d7
                or.l    (a1)+,d4
                or.l    (a1)+,d5
                or.l    (a1)+,d6
                move.l  #$ff00ff00,d0
                and.l   d0,d6
                or.l    (a1)+,d7
                and.l   d0,d7
                movem.l d4-d7,(a0)
                lea     160(a0),a0
              endr

                move.w  #4,-(a5)
                move.w  #6,-(a5)
                move.l  a0,-(a5)
                bra     bret

createbonusscore:                       ; in d0 moet speler staan
                lea     player1x,a3
                tst.w   d0
                beq.s   cbsa
                lea     player2x,a3
cbsa:           move.l  (a2)+,d1
                bclr    #0,d1
                beq     cbs0
                move.l  d1,d2
                and.w   #%0000000000001100,d2 ;0,4,8,12
                movea.l cbsjump(pc,d2.w),a1
                jmp     (a1)

cbsjump:      dc.l cbsj0,cbsj1,cbsj2,cbsj3

cbsj0:          tst.w   whosit
                beq.s   it_ok0
                tst.w   d0
                beq.s   check_it0
                cmpi.w  #2,whosit
                beq.s   reverse_it
                bra.s   it_ok0
check_it0:      cmpi.w  #1,whosit
                beq.s   reverse_it
                bra.s   it_ok0

reverse_it:     move.w  d0,d2
                lea     ghostdata,a1
                bra.s   it_yes1

it_ok0:         move.w  d0,whosit
                addq.w  #1,whosit

it_rev0:        moveq   #1,d2
                lea     ghostdata,a1
                cmpa.l  #player1x,a3    ;it
                beq.s   it_yes
                moveq   #0,d2
                tst.w   player1plays    ; Leeft andere speler nog
                beq.s   it_yes2
                lea     player1x,a3     ; Ja? 'IT' komt bij hem
                bra.s   it_yes1
it_yes:           tst.w   player2plays
                beq.s   it_yes2
                lea     player2x,a3
                bra.s   it_yes1
it_yes2:          lea     s2000,a2
it_yes1:          move.w  d2,ggetwho(a1)
                move.w  d2,ggetwho+ngvar(a1)
                move.w  d2,ggetwho+ngvar*2(a1)
                move.w  d2,ggetwho+ngvar*3(a1)
                move.w  d2,ggetwho+ngvar*4(a1)
                bra.s   cbsj4

cbsj1:          addq.w  #1,double(a3)
                bra.s   cbsj4

cbsj2:          addq.w  #1,speed(a3)
                bra.s   cbsj4

cbsj3:          addq.w  #1,lives(a3)

cbsj4:          and.w   #$fff0,d1       ;mask uit infobits

cbs0:           bsr     addscore

cbs1:           lea     bonusblok,a1    ; Is er nog plek?
                moveq   #maxbonus-1,d1
cbs2:           tst.l   (a1)
                bne.s   cbs3
                move.l  (a2)+,(a1)      ; path
                move.w  (a3),4(a1)      ; playerx
                move.w  2(a3),6(a1)     ; playery
                move.w  (a2)+,8(a1)     ; teken
                tst.w   d0
                beq.s   cbs2a
                addi.w  #37,8(a1)       ; Voor speler 2
cbs2a:          cmpi.w  #-1,(a2)        ; laatste?
                beq.s   cbs4
cbs3:           adda.w  #bonusvars,a1
                dbra    d1,cbs2
cbs4:           rts

s2000:                                  ;dc.l   2000
              dc.l bpr
              dc.w 2
              dc.l bps
              dc.w 0
              dc.l bpt
              dc.w 0
              dc.l bpu
              dc.w 0
              dc.w -1

              endpart
              >PART 'Bestuur spookjes'  ;**B**

; aanpassingen -> 'clr.w whosit' toegevoegd -> voor reverse IT

aantalghosts  equ 5
ghoogte       equ 15
gbytes        equ 12
aantaleyes    equ 6
ehoogte       equ 5
ebytes        equ 24

ghostpreshift:  lea     ghostbdy,a0
                lea     ghostbdybss,a1
                moveq   #-1,d7
                moveq   #aantalghosts-1,d1
gploop0:
                moveq   #ghoogte-1,d0
gploop1:
                move.w  (a0)+,d2
                move.w  d2,(a1)+
                move.w  d2,(a1)+
                move.l  d7,(a1)+
                not.w   d2
                move.w  d2,(a1)+
                clr.w   (a1)+
                dbra    d0,gploop1
                lea     gbytes*ghoogte*15(a1),a1
                dbra    d1,gploop0

                lea     ghosteye,a0
                lea     ghosteyebss,a1
                moveq   #aantaleyes-1,d0
gploop2:
                moveq   #ehoogte-1,d1
gploop3:
                move.w  (a0)+,d2
                move.w  (a0)+,d3
                move.w  (a0)+,d4
                move.w  (a0)+,d5
                move.w  d2,d6
                or.w    d3,d6
                or.w    d4,d6
                or.w    d5,d6
                not.w   d6
                move.w  d6,(a1)+
                move.w  d6,(a1)+
                move.l  d7,(a1)+
                move.w  d2,(a1)+
                move.w  d3,(a1)+
                move.w  d4,(a1)+
                move.w  d5,(a1)+
                clr.l   (a1)+
                clr.l   (a1)+
                dbra    d1,gploop3
                lea     ebytes*ehoogte*15(a1),a1
                dbra    d0,gploop2

                lea     ghostbdybss,a0
                moveq   #aantalghosts-1,d0
gpl0:           moveq   #ghoogte-1,d1
gpl1:           movea.l a0,a1
                moveq   #14,d2          ;preshifts-1
gpl2:           move.w  (a1),d3
                move.w  4(a1),d4
                move.l  8(a1),d5
                lea     (ghoogte*gbytes)(a1),a1
                swap    d3
                move.w  d4,d3
                ror.l   #1,d3
                move.w  d3,d4
                swap    d3
                ror.l   #1,d5
                move.w  d3,(a1)
                move.w  d3,2(a1)
                move.w  d4,4(a1)
                move.w  d4,6(a1)
                move.l  d5,8(a1)
                dbra    d2,gpl2
                lea     gbytes(a0),a0
                dbra    d1,gpl1
                lea     (15*ghoogte*gbytes)(a0),a0
                dbra    d0,gpl0


                lea     ghosteyebss,a0
                moveq   #aantaleyes-1,d0
gpl3:           moveq   #ehoogte-1,d1
gpl4:           movea.l a0,a1
                moveq   #14,d2          ;preshifts-1
gpl5:           move.w  (a1),d3
                move.w  4(a1),d4
                movea.l a1,a2
                lea     (ehoogte*ebytes)(a2),a2
                swap    d3
                move.w  d4,d3
                ror.l   #1,d3
                move.w  d3,d4
                swap    d3
                move.w  d3,(a2)
                move.w  d3,2(a2)
                move.w  d4,4(a2)
                move.w  d4,6(a2)

offset        set 8
              rept 4
                move.w  offset(a1),d3
                swap    d3
                move.w  offset+8(a1),d3
                ror.l   #1,d3
                move.w  d3,offset+8(a2)
                swap    d3
                move.w  d3,offset(a2)
offset        set offset+2
              endr

                lea     (ehoogte*ebytes)(a1),a1
                dbra    d2,gpl5
                lea     ebytes(a0),a0
                dbra    d1,gpl4
                lea     (15*ehoogte*ebytes)(a0),a0
                dbra    d0,gpl3

                rts

initghosts:
                bsr     getrandom
                movea.l curlevelptrptr,a0

                moveq   #aantalghosts-2,d0
                moveq   #0,d7
                movea.l curlevelptr,a0
                movea.l (a0)+,a1
                lea     ldgvar(a1),a1
                lea     ghostcols,a2
                lea     ghostdata,a3
                lea     zoekpattern,a4
                and.w   #%0000000000000111,d1 ; random (0..7)
                adda.w  d1,a4
                moveq   #0,d1           ; d1 is bitteller
initgloop:
                move.w  (a1)+,(a3)+     ; x
                move.w  (a1)+,(a3)+     ; y
                move.w  (a1)+,(a3)+     ; dir
                move.w  d7,(a3)+        ; fase
                addq.w  #1,d7
                move.w  (a2)+,(a3)+     ; kleur
                tst.w   bonusmode
                bne.s   igl0
                move.w  #1,(a3)+        ; plays (aan)
                bra.s   igl1
igl0:           clr.w   (a3)+           ; plays (uit)
igl1:
                clr.w   (a3)+           ; status ( 0 - in hok
;4 - playing
;8 - oogjes)
                move.w  (a0)+,(a3)+     ; afteller
                move.w  (a0)+,(a3)+     ; speed
                clr.w   (a3)+           ; blauwe aftel tijd
                move.w  (a0)+,(a3)+     ; kans
                clr.w   (a3)+           ; afteller2
                btst    d1,(a4)
                beq.s   igl2
                move.w  #1,(a3)+        ; player 2 (Capman)
                bra.s   igl3
igl2:           clr.w   (a3)+           ; player1 (Crapman)
igl3:           move.w  (a1)+,(a3)+     ; xcoordinaat van spookhokje
                move.w  (a1)+,(a3)+     ; ycoordinaat van spookhokje
                move.w  (a1)+,(a3)+     ; richting voor spookhokje
                addq.w  #1,d1           ; verhoog bitteller
                dbra    d0,initgloop

; Laatste spookje alleen als 2 spelers spelen

                move.w  (a1)+,(a3)+     ;x
                move.w  (a1)+,(a3)+     ;y
                move.w  (a1)+,(a3)+     ;dir
                move.w  d7,(a3)+        ;fase
                move.w  (a2)+,(a3)+     ;kleur
                clr.w   (a3)+           ;plays
                tst.w   player1plays
                beq.s   just4
                tst.w   player2plays
                beq.s   just4
                tst.w   bonusmode
                bne.s   just4
                move.w  #1,-2(a3)       ;plays
just4:
                clr.w   (a3)+           ;status
                move.w  (a0)+,(a3)+     ;afteller
                move.w  (a0)+,(a3)+     ;speed
                clr.w   (a3)+           ;blauw
                move.w  (a0)+,(a3)+     ;kans
                clr.w   (a3)+           ;afteller2
                btst    d1,(a4)
                beq.s   igl4
                move.w  #1,(a3)+        ;player 2 (Capman)
                bra.s   igl5
igl4:           clr.w   (a3)+           ;player1 (Crapman)
igl5:           move.w  (a1)+,(a3)+     ;xhok
                move.w  (a1)+,(a3)+     ;yhok
                move.w  (a1),(a3)       ;hokdir

                clr.w   whosit          ;laatste persoon die It heeft gepakt.
;                                        0=niemand,1=player1,2=player2
                rts

zoekpattern:  dc.b %00000011            ;p1
              dc.b %00010011            ;p2
              dc.b %00001001            ;p1
              dc.b %00011010            ;p2
              dc.b %00011100            ;p2
              dc.b %00001100            ;p1
              dc.b %00010110            ;p2
              dc.b %00000101            ;p1
              even                      ;(ja, ik begrijp ook wel dat 8 bytes nooit oneven kunnen worden)

ghostcols:    dc.w %0000000000000010,%0000000000000011,%0000000000000100,%0000000000000101,%0000000000001101

ngvar         equ 32

gxpos         equ 0
gypos         equ 2
gdir          equ 4
gfase         equ 6
gcolor        equ 8
gplays        equ 10
gstat         equ 12
gaftel        equ 14
gspeed        equ 16
gblue         equ 18
gkans         equ 20
gaftel2       equ 22
ggetwho       equ 24
ghokx         equ 26
ghoky         equ 28
ghokd         equ 30

              endpart
              >PART 'Check of spookje word gehapt'

checkcollision: cmpi.w  #playmode,gamestate
                beq.s   chkcol
                rts

chkcol:         lea     ghostdata,a0
                moveq   #aantalghosts-1,d7
                lea     player1x,a1
                tst.w   stat(a1)
                bne.s   chkcol0e
                move.w  caught1,d1
chkcol0:        moveq   #0,d0           ; speler1
                bsr.s   check1
                lsr.w   #1,d1
                lea     ngvar(a0),a0
                dbra    d7,chkcol0
chkcol0e:
                lea     ghostdata,a0
                moveq   #aantalghosts-1,d7
                lea     player2x(pc),a1
                tst.w   stat(a1)
                bne.s   chkcol1e
                move.w  caught2,d1
chkcol1:        moveq   #1,d0           ; speler2
                bsr.s   check1
                lsr.w   #1,d1
                lea     ngvar(a0),a0
                dbra    d7,chkcol1
chkcol1e:       rts

check1:         cmpi.w  #attractmode,gamestate ; Voor de attract
                beq.s   .att
                tst.w   plays(a1)       ; plays
                beq.s   check1e
.att:           btst    #0,d1           ; Collision?
                beq.s   check1e
                tst.w   gblue(a0)       ; Blauw?
                beq.s   nietfijn

fijn:           clr.w   gblue(a0)       ; Blauwtijd = 0
                move.w  #8,gstat(a0)    ; Status = oogjes
                bsr.s   ghostbonus      ; bonus (200, 400, etc)
                rts

nietfijn:       tst.w   aftel(a1)       ; onkwetsbaartijd nog aan?
                bne.s   check1e
                tst.w   gplays(a0)      ; plays?
                beq.s   check1e
                cmpi.w  #8,gstat(a0)    ; oogjes?
                beq.s   check1e
                move.w  #1,fase0(a1)    ; mondje goed
                clr.w   fase1(a1)       ; teller
                move.w  #50,block(a1)   ; nog 'n teller
                move.w  #4,stat(a1)     ; status
check1e:        rts

ghostbonus:     move.w  d1,-(sp)
                move.l  a1,-(sp)
                move.w  ghostvalue(pc),d5
                lea     ghostscore(pc,d5.w),a2
                bsr     createbonusscore
                addi.w  #30,ghostvalue
                movea.l (sp)+,a1
                move.w  (sp)+,d1
                rts

ghostscore:   dc.l 200                  ; score 0
              dc.l bp2                  ; path
              dc.w 0                    ; teken
              dc.l bp1                  ; path
              dc.w 0                    ; teken
              dc.l bp0                  ; path
              dc.w 2                    ; teken
              dc.l bpx
              dc.w 0
              dc.w -1                   ; eind

              dc.l 400                  ; 24
              dc.l bp2
              dc.w 0
              dc.l bp1
              dc.w 0
              dc.l bp0
              dc.w 4
              dc.l bpx
              dc.w 0
              dc.w -1

              dc.l 800                  ; 48
              dc.l bp2
              dc.w 0
              dc.l bp1
              dc.w 0
              dc.l bp0
              dc.w 8
              dc.l bpx
              dc.w 0
              dc.w -1

              dc.l 1600
              dc.l bp6
              dc.w 0
              dc.l bp5
              dc.w 0
              dc.l bp4
              dc.w 6
              dc.l bp3
              dc.w 1
              dc.w -1

              dc.l 3200
              dc.l bp6
              dc.w 0
              dc.l bp5
              dc.w 0
              dc.l bp4
              dc.w 2
              dc.l bp3
              dc.w 3
              dc.w -1

              endpart
              >PART 'Beweeg spookjes'

movegsts:       cmpi.w  #playmode,gamestate
                beq.s   movegsts1
                rts

movegsts1:      lea     ghostdata,a0
                moveq   #aantalghosts-1,d7
mgst0:          addq.w  #1,gfase(a0)    ; fase
                cmpi.w  #5,gfase(a0)
                bne.s   mgst2
                clr.w   gfase(a0)
mgst2:
                move.w  gspeed(a0),d6   ; speed
                tst.w   gblue(a0)       ; blauw?
                beq.s   mgst1a
                subq.w  #1,gblue(a0)    ; verlaag blauwteller
                tst.w   d6
                beq.s   mgst1a
                subq.w  #1,d6           ; blauwen gaan langzamer

mgst1a:         cmpi.w  #8,gstat(a0)
                bne.s   mgst1
                addq.w  #4,d6           ; Oogjes gaan sneller
mgst1:
                tst.w   gplays(a0)      ; plays?
                beq     gstcontx

                move.w  gxpos(a0),d0
                move.w  gypos(a0),d4
                lsr.w   #3,d0
                lsr.w   #3,d4
                addq.w  #1,d0           ; vanwege de muren
                addq.w  #1,d4           ; idem
                mulu    #veldlengte,d4  ; ypos*veldlengte(39)
                add.w   d0,d4           ; d4 is block
                lea     dirlayout,a1
                move.b  0(a1,d4.w),d0
                and.w   #63,d0
                cmp.w   #48,d0
                blt.s   mgst3
                tst.w   d6
                beq.s   mgst3
                cmpi.w  #8,gstat(a0)    ; oogjes gaan normaal door poortje
                beq.s   mgst3
                subq.w  #1,d6           ; langzaam in poortje
mgst3:
                moveq   #0,d3
                move.w  gxpos(a0),d0    ; xdir
                subq.w  #4,d0
                and.w   #7,d0
                bne.s   nosplit
                move.w  gypos(a0),d0    ; playery
                subq.w  #4,d0
                and.w   #7,d0
                bne.s   nosplit
                moveq   #-1,d3          ; op 8*8 grens?(0=nee,-1=ja)
nosplit:
                move.w  gstat(a0),d5    ; status
                movea.l gstjump(pc,d5.w),a6
                jmp     (a6)
gstjump:
              dc.l gststatus0,gststatus4,gststatus8
gststatus0:
                tst.w   gaftel(a0)
                beq.s   gstt0
                subq.w  #1,gaftel(a0)
gstt0:
                tst.w   d3
                beq     gstcont         ; niet op 8*8 grens

                lea     dirlayout,a1
                move.b  0(a1,d4.w),d0
                and.w   #15,d0
                tst.w   gaftel(a0)      ; afteller=0?
                bne.s   gstt2
                cmp.w   #13,d0          ; uitgang?
                bne.s   gstt1
                clr.w   gdir(a0)        ; dir-omhoog
                move.w  #4,gstat(a0)    ; status
                move.w  #24,gaftel(a0)  ; afteller
                bra     gstcont
gstt1:          cmp.w   #14,d0
                bne.s   gstt2
                move.w  #1,gdir(a0)     ; dir-omlaag
                move.w  #4,gstat(a0)    ; status
                move.w  #24,gaftel(a0)  ; afteller
                bra     gstcont
gstt2:
                cmp.w   #4,d0           ; rechtermuur?
                bne.s   gstat2
                move.w  #2,gdir(a0)     ; dir-links
                bra     gstcont
gstat2:
                cmp.w   #8,d0           ; linkermuur?
                bne     gstcont
                move.w  #3,gdir(a0)     ; dir-rechts
                bra     gstcont

gststatus4:
                tst.w   gaftel(a0)      ; afteller
                beq.s   gstat4
                subq.w  #1,gaftel(a0)
                bne     gstcont
                and.w   #1,d1
                addq.w  #2,d1
                move.w  d1,gdir(a0)     ; Uit het hok? Random richting
                bra     gstcont
gstat4:
;Het echte bewegen van de spookjes. Random of echt zoekend.

                bsr     getrandom
                and.w   #15,d1
                cmp.w   gkans(a0),d1    ; random of...
                blt.s   gstat4a
                bsr     randomdir
                bra     gstcont
gstat4a:
                bsr     searchthem
                bra     gstcont
gststatus8:
                tst.w   gaftel(a0)      ; afteller
                beq.s   gstat8
                subq.w  #1,gaftel(a0)
                bne     gstcont
                bsr     getrandom
                and.w   #1,d1
                addq.w  #2,d1
                move.w  d1,gdir(a0)
                bra.s   gstcont
gstat8:
                tst.w   gaftel2(a0)     ; afteller2
                beq.s   gstat8a
                subq.w  #1,gaftel2(a0)
                bne.s   gstcont
                clr.w   gstat(a0)       ; status
                move.w  #100,gaftel(a0) ; afteller (moet bij level)
                bsr     getrandom
                and.w   #1,d1
                addq.w  #2,d1
                move.w  d1,gdir(a0)
                bra.s   gstcont
gstat8a:
                move.w  ghokx(a0),d5
                cmp.w   gxpos(a0),d5
                bne.s   gstat8b
                move.w  ghoky(a0),d5
                cmp.w   gypos(a0),d5
                bne.s   gstat8b
                move.w  ghokd(a0),gdir(a0) ; dir
                move.w  #24,gaftel2(a0) ; afteller2
                bra.s   gstcont
gstat8b:
                bsr     getrandom
                and.w   #15,d1
                cmp.w   #15,d1
                bne.s   gstat8c         ;Bij precies 15 - random
                bsr     randomdir
                bra.s   gstcont
gstat8c:
                move.w  ghokx(a0),d2
                move.w  ghoky(a0),d5
                bsr     searchdir
gstcont:
                cmpi.w  #3,gdir(a0)     ; rechts?
                bne.s   gstcont1
                addq.w  #1,gxpos(a0)
                cmpi.w  #maxxpos+1,gxpos(a0)
                blt.s   gstcontx
                subi.w  #maxxpos,gxpos(a0)
                bra.s   gstcontx
gstcont1:
                cmpi.w  #2,gdir(a0)     ; links?
                bne.s   gstcont2
                subq.w  #1,gxpos(a0)
                bpl.s   gstcontx
                addi.w  #maxxpos,gxpos(a0)
                bra.s   gstcontx
gstcont2:
                tst.w   gdir(a0)        ; omhoog?
                bne.s   gstcont3
                subq.w  #2,gypos(a0)
gstcont3:
                addq.w  #1,gypos(a0)    ; omlaag!
gstcontx:
                dbra    d6,mgst1        ; vanwege snelheid
                lea     ngvar(a0),a0
                dbra    d7,mgst0
                rts

turnblue:                               ;Als spookjes blauw worden...
                clr.w   ghostvalue      ; score is 200, 400, 800, 1600, 3200
                move.l  a0,-(sp)
                move.l  d0,-(sp)
                move.l  d1,-(sp)
                move.l  d7,-(sp)
                movea.l curlevelptr,a0
                move.w  haptijd(a0),d0
                lea     ghostdata,a0
                moveq   #aantalghosts-1,d7
tb0:            cmpi.w  #8,gstat(a0)    ; status
                beq.s   tbe             ; oogjes? niet blauw
                move.w  d0,gblue(a0)    ; afteller
                tst.w   gstat(a0)       ; status=0
                beq.s   tbe             ; of
                tst.w   gaftel(a0)      ; afteller<>0
                bne.s   tbe             ; dan geen richtingsverandering
                move.w  gxpos(a0),d1
                subq.w  #4,d1
                and.w   #7,d1
                bne.s   tb1
                move.w  gypos(a0),d1
                subq.w  #4,d1
                and.w   #7,d1
                beq.s   tbe
tb1:            eori.w  #1,gdir(a0)     ; invert
tbe:            lea     ngvar(a0),a0
                dbra    d7,tb0
                move.l  (sp)+,d7
                move.l  (sp)+,d1
                move.l  (sp)+,d0
                movea.l (sp)+,a0
                rts

searchdir:
                tst.w   d3
                bne.s   searchdir1
                rts

searchdir1:
                sub.w   gxpos(a0),d2
                bmi.s   sea0
                move.w  #%0000000000001000,d2
                bra.s   sea1
sea0:           move.w  #%0000000000000100,d2
sea1:           sub.w   gypos(a0),d5
                bmi.s   sea2
                or.w    #%0000000000000010,d2
                bra.s   sea3
sea2:           or.w    #%0000000000000001,d2
sea3:           lea     dirlayout,a1
                move.b  0(a1,d4.w),d0
                and.w   #15,d0
                move.w  gdir(a0),d5
                eori.w  #1,d5
                bclr    d5,d2
                and.w   d0,d2
                tst.w   d2
                bne.s   sea4
                bra.s   randomdir       ; heeft rts
sea4:
                bsr     getrandom
                btst    #0,d1
                beq.s   sea5
                btst    #0,d2
                beq.s   sea4a
                clr.w   gdir(a0)        ; up
                bra.s   seaend
sea4a:          btst    #1,d2
                beq.s   sea4b
                move.w  #1,gdir(a0)     ; down
                bra.s   seaend
sea4b:          btst    #2,d2
                beq.s   sea4c
                move.w  #2,gdir(a0)     ; left
                bra.s   seaend
sea4c:          move.w  #3,gdir(a0)     ; right
                bra.s   seaend

sea5:           btst    #3,d2
                beq.s   sea5a
                move.w  #3,gdir(a0)     ; right
                bra.s   seaend
sea5a:          btst    #2,d2
                beq.s   sea5b
                move.w  #2,gdir(a0)     ; left
                bra.s   seaend
sea5b:          btst    #1,d2
                beq.s   sea5c
                move.w  #1,gdir(a0)     ; down
                bra.s   seaend
sea5c:          clr.w   gdir(a0)        ; up
seaend:         rts

randomdir:
                tst.w   d3
                bne.s   randomdir1
                rts
randomdir1:
                bsr     getrandom
                lea     dirlayout,a1
                move.b  0(a1,d4.w),d0
                and.w   #15,d0

                move.w  gdir(a0),d2     ; dir
                lsl.w   #3,d2           ; d2*8
                lea     ctabel,a2
                adda.w  d2,a2
                moveq   #0,d2

                cmp.b   0(a2,d2.w),d0
                beq.s   cjump
                addq.w  #1,d2
                cmp.b   0(a2,d2.w),d0
                beq.s   cjump
                addq.w  #1,d2
                cmp.b   0(a2,d2.w),d0
                beq.s   cjump
                addq.w  #1,d2
                cmp.b   0(a2,d2.w),d0
                beq.s   cjump
                addq.w  #1,d2
                cmp.b   0(a2,d2.w),d0
                beq.s   cjump
                addq.w  #1,d2
                cmp.b   0(a2,d2.w),d0
                beq.s   cjump
                addq.w  #1,d2

cjump:
                lsl.w   #2,d2           ; d2*4
                movea.w d2,a2
                move.w  gdir(a0),d2
                lsl.w   #5,d2
                add.w   a2,d2
                movea.l jtabel(pc,d2.w),a2
                jmp     (a2)

ctabel:       dc.b 3,6,10,7,11,14,0,0   ; up
              dc.b 3,5,9,7,11,13,0,0    ; down
              dc.b 9,10,12,11,13,14,0,0 ; left
              dc.b 5,6,12,7,13,14,0,0   ; right

jtabel:       dc.l gu,gl,gr,gul,gur,glr,gulr,0
              dc.l gd,gl,gr,gdl,gdr,glr,gdlr,0
              dc.l gu,gd,gl,gud,gul,gdl,gudl,0
              dc.l gu,gd,gr,gud,gur,gdr,gudr,0

specialnewdir:
                move.w  d2,d1
newdir:
                move.w  d1,gdir(a0)
                lea     vorigerichting1,a2
                lea     vorigerichting,a1
                move.b  0(a1,d4.w),0(a2,d4.w)
                move.b  d1,0(a1,d4.w)
                rts

gu:             moveq   #0,d1           ;up
                bra.s   newdir
gd:             moveq   #1,d1           ;down
                bra.s   newdir
gl:             moveq   #2,d1           ;left
                bra.s   newdir
gr:             moveq   #3,d1           ;right
                bra.s   newdir
gud:            and.w   #1,d1           ; up or down
                bra.s   newdir
gul:            and.w   #2,d1           ; up or left
                bra.s   newdir
gur:            and.w   #1,d1           ; up or right
                beq.s   newdir
                moveq   #3,d1
                bra.s   newdir
gdl:            and.w   #1,d1           ; down or left
                addq.w  #1,d1
                bra.s   newdir
gdr:            and.w   #2,d1           ; down or right
                addq.w  #1,d1
                bra.s   newdir
glr:            and.w   #1,d1           ; left or right
                addq.w  #2,d1
                bra.s   newdir

gudl:           moveq   #0,d2           ; up, down or left
                cmp.w   #43690,d1
                bhi.s   specialnewdir
                moveq   #1,d2
                cmp.w   #21845,d1
                bls.s   specialnewdir
                moveq   #2,d1
                bra.s   newdir
gudr:           moveq   #0,d2           ; up, down or right
                cmp.w   #43690,d1
                bhi.s   specialnewdir
                moveq   #1,d2
                cmp.w   #21845,d1
                bls.s   specialnewdir
                moveq   #3,d1
                bra     newdir
gulr:           moveq   #0,d2           ; up, left or right
                cmp.w   #43690,d1
                bhi     specialnewdir
                moveq   #2,d2
                cmp.w   #21845,d1
                bls     specialnewdir
                moveq   #3,d1
                bra     newdir
gdlr:           moveq   #1,d2           ; down, left or right
                cmp.w   #43690,d1
                bhi     specialnewdir
                moveq   #2,d2
                cmp.w   #21845,d1
                bls     specialnewdir
                moveq   #3,d1
                bra     newdir

searchthem:                             ; de zoekmethode
                tst.w   d3
                bne.s   searchthem1
                rts
searchthem1:
                lea     dirlayout,a1
                move.b  0(a1,d4.w),d2
                and.w   #15,d2

                move.w  gdir(a0),d0     ; dir
                lsl.w   #3,d0           ; d0*8
                lea     ctabel,a2
                adda.w  d0,a2
                moveq   #0,d0

                cmp.b   0(a2,d0.w),d2
                beq.s   sjump
                addq.w  #1,d0
                cmp.b   0(a2,d0.w),d2
                beq.s   sjump
                addq.w  #1,d0
                cmp.b   0(a2,d0.w),d2
                beq.s   sjump
                addq.w  #1,d0
                cmp.b   0(a2,d0.w),d2
                beq.s   sjump
                addq.w  #1,d0
                cmp.b   0(a2,d0.w),d2
                beq.s   sjump
                addq.w  #1,d0
                cmp.b   0(a2,d0.w),d2
                beq.s   sjump
                addq.w  #1,d0

sjump:
                move.w  ggetwho(a0),d5
                beq.s   st0
st1:            move.w  player2y,d2
                move.w  player2x,d5
                tst.w   player2plays    ; Leeft player 2?
                bne.s   st2
                move.w  player1y,d2
                move.w  player1x,d5
                bra.s   st2
st0:            move.w  player1y,d2
                move.w  player1x,d5
                tst.w   player1plays    ; Leeft player1?
                bne.s   st2
                move.w  player2y,d2
                move.w  player2x,d5
st2:
; d2 bevat spelerx, d5 bevat spelery

                cmp.w   gypos(a0),d2    ; vergelijk ypos
                beq.s   verg1
                blt.s   verg0
                moveq   #-1,d2          ; d2= 0 -> spelery=ghosty
                bra.s   verg2           ; d2=-1 -> speler onder spookje
verg0:          moveq   #1,d2           ; d2= 1 -> speler boven spookje
                bra.s   verg2
verg1:          moveq   #0,d2
verg2:
                cmp.w   gxpos(a0),d5    ; vergelijk xpos
                beq.s   verg4
                blt.s   verg3
                moveq   #-1,d5          ; d5= 0 -> spelerx=ghostx
                bra.s   verg5           ; d5=-1 -> speler rechts van spookje
verg3:          moveq   #1,d5           ; d5= 1 -> speler links van spookje
                bra.s   verg5
verg4:          moveq   #0,d5
verg5:          tst.w   gblue(a0)       ; spookje is blauw?
                beq.s   verg6
                neg.l   d2              ; zo ja, inverteer de voorkeursrichting
                neg.l   d5
verg6:

                lsl.w   #2,d0           ; d0*4
                movea.w d0,a2
                move.w  gdir(a0),d0
                lsl.w   #5,d0
                add.w   a2,d0
                movea.l stabel(pc,d0.w),a2
                jmp     (a2)

stabel:       dc.l gu,gl,gr,sgul,sgur,sglr,sgulr,0
              dc.l gd,gl,gr,sgdl,sgdr,sglr,sgdlr,0
              dc.l gu,gd,gl,sgud,sgul,sgdl,sgudl,0
              dc.l gu,gd,gr,sgud,sgur,sgdr,sgudr,0

sgulr:                                  ; zoek up, left or right
                tst.w   d2
                bmi.s   sgulr0
                bne.s   sgulr1
                tst.w   d5
                bmi.s   sgulr2
                moveq   #2,d1           ; d2= 0, d5= 1 -> left
                bra     newdir1
sgulr2:         moveq   #3,d1           ; d2= 0, d5=-1 -> right
                bra     newdir1
sgulr0:         tst.w   d5
                beq     glr             ; d2=-1, d5= 0 -> left or right
                bmi.s   sgulr3
                moveq   #2,d1           ; d2=-1, d5= 1 -> left
                bra     newdir1
sgulr3:         moveq   #3,d1           ; d2=-1, d5=-1 -> right
                bra     newdir1
sgulr1:         tst.w   d5
                bmi     gur             ; d2= 1, d5=-1 -> up or right
                bne     gul             ; d2= 1, d5= 1 -> up or left
                moveq   #0,d1           ; d2= 1, d5= 0 -> up
                bra     newdir1

sgdlr:                                  ; zoek up, left or right
                tst.w   d2
                bmi.s   sgdlr0
                bne.s   sgdlr1
                tst.w   d5
                bmi.s   sgdlr2
                moveq   #2,d1           ; d2= 0, d5= 1 -> left
                bra.s   newdir1
sgdlr2:         moveq   #3,d1           ; d2= 0, d5=-1 -> right
                bra.s   newdir1
sgdlr0:         tst.w   d5
                bmi     gdr             ; d2=-1, d5=-1 -> down or right
                bne     gdl             ; d2=-1, d5= 1 -> down or left
                moveq   #1,d1           ; d2=-1, d5= 0 -> down
                bra.s   newdir1
sgdlr1:         tst.w   d5
                beq     glr             ; d2= 1, d5= 0 -> left or right
                bmi.s   sgdlr3
                moveq   #2,d1           ; d2= 1, d5= 1 -> left
                bra.s   newdir1
sgdlr3:         moveq   #3,d1           ; d2= 1, d5=-1 -> right
                bra.s   newdir1


sgul:                                   ; zoek up or left
                tst.w   d2
                bmi.s   sgul0
                bne.s   sgul1
                tst.w   d5
                bmi.s   sgulup
                moveq   #2,d1           ; d2=0, d5=1  -> left
                bra.s   newdir1
sgulup:         moveq   #0,d1           ; d2=0, d5=-1 -> up
                bra.s   newdir1
sgul0:          tst.w   d5
                bmi     gul             ; d2=-1, d5=-1 -> maakt niet uit
                moveq   #2,d1           ; d2=-1, d5>=0 -> left
                bra.s   newdir1
sgul1:          tst.w   d5
                bne     gul             ; d2=1, d5=1  -> maakt niet uit
                moveq   #0,d1           ; d2=1, d5<=0 -> up
                bra.s   newdir1

sgdl:                                   ; zoek down or left
                tst.w   d2
                bmi.s   sgdl0
                bne.s   sgdl1
                tst.w   d5
                bmi.s   sgdldo
                moveq   #2,d1           ; d2=0, d5=1  -> left
                bra.s   newdir1
sgdldo:         moveq   #1,d1           ; d2=0, d5=-1 -> down
                bra.s   newdir1
sgdl0:          tst.w   d5
                bne     gdl             ; d2=-1, d5=1  -> maakt niet uit
                moveq   #1,d1           ; d2=-1, d5<=0 -> down
                bra.s   newdir1
sgdl1:          tst.w   d5
                bmi     gdl             ; d2=1, d5=-1 -> maakt niet uit
                moveq   #2,d1           ; d2=1, d5<=0 -> left
                bra.s   newdir1

sglr:                                   ; zoek left or right
                tst.w   d5
                beq     glr             ; xpos gelijk, maakt niet uit.
                bmi.s   sglr0
                moveq   #2,d1           ; d5=1  -> left
                bra.s   newdir1
sglr0:          moveq   #3,d1           ; d5=-1 -> right

newdir1:
                move.w  d1,gdir(a0)
                lea     vorigerichting1,a2
                lea     vorigerichting,a1
                move.b  0(a1,d4.w),0(a2,d4.w)
                move.b  d1,0(a1,d4.w)
                rts

sgur:                                   ; zoek up or right
                tst.w   d2
                bmi.s   sgur0
                bne.s   sgur1
                tst.w   d5
                bmi.s   sgur2
                moveq   #0,d1           ; d2=0, d5=1  -> up
                bra.s   newdir1
sgur2:          moveq   #3,d1           ; d2=0, d5=-1 -> right
                bra.s   newdir1
sgur0:          tst.w   d5
                bne     gur             ; d2=-1, d5=1  -> maakt niet uit
                moveq   #3,d1           ; d2=-1, d5<=0 -> right
                bra.s   newdir1
sgur1:          tst.w   d5
                bmi     gur             ; d2=1, d5=-1 -> maakt niet uit
                moveq   #0,d1           ; d2=1, d5<=0 -> up
                bra.s   newdir1

sgdr:                                   ; zoek down or right
                tst.w   d2
                bmi.s   sgdr0
                bne.s   sgdr1
                tst.w   d5
                bmi.s   sgdrri
                moveq   #1,d1           ; d2=0, d5=1  -> down
                bra.s   newdir1
sgdrri:         moveq   #3,d1           ; d2=0, d5=-1 -> right
                bra.s   newdir1
sgdr0:          tst.w   d5
                bmi     gdr             ; d2=-1, d5=-1 -> maakt niet uit
                moveq   #1,d1           ; d2=-1, d5>=0 -> down
                bra.s   newdir1
sgdr1:          tst.w   d5
                bne     gdr             ; d2=1, d5=1  -> maakt niet uit
                moveq   #3,d1           ; d2=1, d5<=0 -> right
                bra.s   newdir1

sgud:                                   ; zoek up or down
                tst.w   d2
                beq     gud
                bmi.s   sgud0
                moveq   #0,d1           ; d2=1  -> up
                bra.s   newdir1
sgud0:          moveq   #1,d1           ; d2=-1 -> down
                bra.s   newdir1

sgudl:                                  ; zoek up, down or left
                tst.w   d2
                bmi.s   sgudl0
                bne.s   sgudl1
                tst.w   d5
                bmi.s   sgudx           ; d2= 0, d5=-1 -> up or down
                moveq   #2,d1           ; d2= 0, d5= 1 -> left
                bra     newdir1
sgudl0:         cmp.w   #1,d5
                beq     gdl             ; d2=-1, d5= 1 -> left or down
                moveq   #1,d1           ; d2=-1, d5<=0 -> down
                bra     newdir1
sgudl1:         cmp.w   #1,d5
                beq     gul             ; d2= 1, d5= 1 -> up or left
                moveq   #0,d1           ; d2= 1, d5<=0 -> up
                bra     newdir1

sgudr:                                  ; zoek up, down or right
                tst.w   d2
                bmi.s   sgudr0
                bne.s   sgudr1
                tst.w   d5
                bpl.s   sgudx           ; d2= 0, d5= 1 -> up or down
                moveq   #3,d1           ; d2= 0, d5=-1 -> right
                bra     newdir1
sgudr0:         tst.w   d5
                bmi     gdr             ; d2=-1, d5=-1 -> down or right
                moveq   #1,d1           ; d2=-1, d5>=0 -> down
                bra     newdir1
sgudr1:         tst.w   d5
                bmi     gur             ; d2= 1, d5= 1 -> up or right
                moveq   #0,d1           ; d2= 1, d5<=0 -> up
                bra     newdir1

sgudx:          lea     vorigerichting,a1
                tst.b   0(a1,d4.w)
                bne.s   sgudr4
                moveq   #1,d1           ; vorige richting was up -> down
                bra     newdir1
sgudr4:         cmpi.b  #1,0(a1,d4.w)
                bne     sgud            ; random
                moveq   #0,d1
                bra     newdir1

              endpart
              >PART 'Tijd voor volgend level?'

checknext:      cmpi.w  #playmode,gamestate
                bne.s   nlr
                tst.w   aantalpuntjes
                bne.s   nlr
                move.w  #betweenlevels,gamestate
                move.w  #60,uitloop
                clr.w   split

                lea     player1x,a0
                move.w  stat(a0),d0
                cmp.w   #4,d0
                beq.s   cnb
                cmp.w   #8,d0
                bne.s   cna
cnb:            tst.w   lives(a0)
                beq.s   cnba
                subq.w  #1,lives(a0)
                bra.s   cna
cnba:           bsr     maybehigh

cna:            lea     player2x,a0
                move.w  stat(a0),d0
                cmp.w   #4,d0
                beq.s   cnc
                cmp.w   #8,d0
                bne.s   nlr
cnc:            tst.w   lives(a0)
                beq.s   cnca
                subq.w  #1,lives(a0)
nlr:            rts
cnca:           bra     maybehigh       ; heeft 'n rts

              endpart
              >PART 'Maak volgend level' ;**B**

; aanpassingen -> end scherm check.
;              -> bij movies geen specials meer.

nextlevel:      cmpi.w  #betweenlevels,gamestate
                beq.s   nl1
                rts

nl1:            tst.w   uitloop
                beq.s   nla
                cmpi.w  #30,uitloop
                blt.s   nlx
                move.w  #-1,bonusx      ; bonus weg
                lea     player1x,a0
                lea     player2x,a1
                move.w  #2,fase0(a0)    ; mondje
                move.w  #2,fase0(a1)
                clr.w   aftel(a0)       ; onkwetsbaar tijd op 0
                clr.w   aftel(a1)
                bsr     printcm0
                bsr     printgst0
nlx:            subq.w  #1,uitloop
                rts

nla:            clr.w   player1stat     ; status op 0
                clr.w   player2stat
                bsr     getrandom
                and.w   #15,d1
                move.w  d1,newbonusrandom ;(movebnus.s)
                clr.w   newbonusoffset

playitagainsam: movea.l curlevelptr,a0

                cmpi.l  #moviemagic,(a0)
                bne.s   nl_next
                lea     llengtem(a0),a0
                bra.s   nld

nl_next:        cmpi.l  #mapmagic,(a0)
                bne.s   nlc
                lea     llengtemap(a0),a0
                bra.s   nld

nlc:            tst.l   llengte(a0)
                bmi.s   nlb             ; negatief? Geen nieuw level
                lea     llengte(a0),a0

nld:            move.l  a0,curlevelptr
                move.l  (a0),curlevelptrptr

                cmpi.l  #moviemagic,(a0) ; tussenfilmpje?
                beq.s   nlm

                cmpi.l  #mapmagic,(a0)  ; kaart?
                beq     nlmap

                cmpi.l  #endmagic,(a0)
                beq.s   donna

nlb:            move.w  #drawmode,gamestate
                addq.w  #1,curlevel     ; Moet dit hier?

                movem.l d0-a6,-(sp)
                lea     muslevels,a1
                move.w  curlevel,d0
                add.w   d0,d0
                move.w  -2(a1,d0.w),d0
                cmp.w   new_song,d0
                beq.s   nos
                move.w  d0,new_song
                sf      startmusinactive
                moveq   #4,d1
                moveq   #cm2_fade_out_song,d0
                bsr     sound_handler
nos:            movem.l (sp)+,d0-a6
                rts

donna:          move.w  #endmode,gamestate
                move.w  #7*32,newint
                clr.w   newx
                move.w  #8,end_timer
                rts

nlm:            move.w  #movietitle,gamestate ; Was title
                move.w  #7*32,newint    ; Kleuren uit
                move.w  #leestijd+6,movietimer ; zolang staat de tekst
                clr.w   double+player1x
                clr.w   speed+player1x
                clr.w   double+player2x
                clr.w   speed+player2x
                rts

nlmap:          move.w  #mapmode,gamestate
                move.w  #7*32,newint    ; Kleuren uit
                rts


              endpart
              >PART 'Gameover message'  ; **Z**

; aanpassingen -> text veranderd

gotime        equ 120
gameover:       cmpi.w  #gameovermode,gamestate
                beq.s   go_yep
                move.w  #gotime,gameovertimer
                cmpi.w  #playmode,gamestate
                bne.s   go_arg
                tst.w   player1plays
                bne.s   go_arg
                tst.w   player2plays
                bne.s   go_arg
                move.w  #gameovermode,gamestate
go_arg:         rts

go_yep:         cmpi.w  #11,new_song
                beq.s   no_11
                moveq   #4,d1
                moveq   #cm2_fade_out_song,d0
                jsr     sound_handler
                move.w  #11,new_song
                sf      startmusinactive
no_11:
                lea     player1x,a0
                lea     player2x,a4
                bsr     gameoverspecial
                exg     a0,a4
                bsr     gameoverspecial

                subq.w  #1,gameovertimer
                bmi     goend
                cmpi.w  #gotime-40,gameovertimer
                blt.s   godisplay
                lea     gameovercolors(pc),a0
                lea     colgameover,a1
                move.l  (a0)+,(a1)+
                move.l  (a0)+,(a1)+
                move.l  (a0)+,(a1)+
                move.l  (a0)+,(a1)+
                move.w  (a0)+,(a1)+

                move.w  #40,newx
                rts
godisplay:
                lea     gameovertaal,a1
                move.w  taalkeuze,d0
                add.w   d0,d0
                adda.w  d0,a1
                add.w   d0,d0
                adda.w  d0,a1
                movea.l (a1)+,a0
                move.w  (a1),d0
                lea     160*100.w,a1
                bsr     print
                cmpi.w  #9,gameovertimer
                blt.s   gofade
                rts
gofade:         moveq   #8,d0
                lea     colgameover,a0
gfl:            move.w  (a0),d1
                move.w  d1,d2
                and.w   #$0700,d1
                beq.s   gf0
                sub.w   #$0100,d1
gf0:            move.w  d2,d3
                and.w   #$0070,d2
                beq.s   gf1
                sub.w   #$0010,d2
gf1:            or.w    d2,d1
                and.w   #$0001,d3
                beq.s   gf2
                subq.w  #1,d3
gf2:            or.w    d3,d1
                move.w  d1,(a0)+
                dbra    d0,gfl
                rts
goend:          move.w  #hiscoremode,gamestate
                move.w  #-1,bonusx      ; ;* is deze nodig?
                rts
gameovercolors:dc.w $0730,$0740,$0750,$0760,$0770,$0760,$0750,$0740,$0730
gameovertaal: dc.l goned
              dc.w 9
              dc.l goeng
              dc.w 8
              dc.l gofra
              dc.w 7
              dc.l godui
              dc.w 8
              dc.l gojiv
              dc.w 18

*                  EINDE SPEL
goned:        dc.b 14,18,23,13,14,-1,28,25,14,21
*                  GAME OVER
goeng:        dc.b 16,10,22,14,-1,24,31,14,27
*                  JEU FINI
gofra:        dc.b 19,14,30,-1,15,18,23,18
*                  SPIELENDE
godui:        dc.b 28,25,18,14,21,14,23,13,14
*                  HASTA LA VISTA BABY
gojiv:        dc.b 17,10,28,29,10,-1,21,10,-1,31,18,28,29,10,-1,11,10,11,34
              even

              endpart
              >PART 'Check voor bonus player'

extra:          cmpi.w  #playmode,gamestate
                beq.s   extra0
                rts

extra0:         lea     player1x,a2
                bsr.s   extra1
                lea     player2x,a2
extra1:         tst.w   plays(a2)       ; speelt speler?
                beq.s   extra2
                movea.l exptr(a2),a0
                move.l  (a0)+,d0
                move.l  scorel(a2),d1
                cmp.l   d0,d1
                blt.s   extra2
                addq.w  #1,lives(a2)    ; extra leven
                move.l  a0,exptr(a2)    ; Verhoog pointer
extra2:         rts

extravalues:  dc.l 10000
              dc.l 20000
              dc.l 50000
              dc.l 100000
              dc.l 200000
              dc.l 500000

              endpart
              >PART 'Wil de andere speler meedoen?'
join:           cmpi.w  #playmode,gamestate
                beq.s   join0
                rts

join0:          lea     player1x,a0
                bsr.s   jointest
                lea     player2x,a0     ; rts zit in routine

jointest:       tst.w   plays(a0)       ; speelt speler al?
                bne.s   jtr             ; ja? rts
                tst.w   cont(a0)        ; Zijn er nog credits?
                beq.s   jtr             ; nee? rts
                tst.w   block(a0)       ; 14(a0) is weer 's een verborgen teller
                beq.s   jt0
                subq.w  #1,block(a0)
                rts

jt0:            lea     joy0,a1
                move.w  input(a0),d6
                btst    #7,0(a1,d6.w)   ; Vuurknop?
                beq.s   jtr             ; nee, rts
                bsr     addplayer
                move.w  #8,stat(a0)     ; Zoek startpos
                move.w  #1,fase0(a0)    ; mondje goed
                addq.w  #1,lives(a0)    ; Is nodig vanwege status
                move.w  #1,ghostdata+4*ngvar+gplays ; start 5e spookje
jtr:            rts

              endpart
              >PART 'Pause'             ; **Z**

; aanpassingen -> text veranderd

pause:          cmpi.w  #pausemode,gamestate
                beq.s   pause0
                clr.w   pauseteller
                clr.w   pausestat
                clr.w   aantalgoed      ;cheat
                cmpi.w  #playmode,gamestate
                bne.s   pausee
                moveq   #0,d0
                move.b  key,d0          ; Neem scancode
                bmi.s   pausee          ; Negatief = return
                movea.l keyboardtabelptr,a0
                move.b  0(a0,d0.w),d0   ; Haal toets uit tabel
                cmp.b   #'p',d0         ; Is het een P?
                bne.s   pausee
                move.w  #pausemode,gamestate ; Ok, pauze
pausee:         rts

cheatword:    dc.b 'arnoud'
              even
aantalgoed:   dc.w 0

pause0:         bsr     getkey
                tst.b   d7
                bmi.s   pause0_ex
                movea.l keyboardtabelptr,a0
                move.b  0(a0,d7.w),d7

                move.w  aantalgoed,d0
                cmp.b   cheatword(pc,d0.w),d7
                bne.s   pnot
                addq.w  #1,aantalgoed
                cmpi.w  #6,aantalgoed
                bne.s   pause0_ex
                move.w  #1,cheatmode
pnot:           clr.w   aantalgoed
pause0_ex:

                move.w  #44,newx        ; Pause colors
                move.w  pausestat,d0
                movea.l ptabel(pc,d0.w),a0
                jmp     (a0)

ptabel:       dc.l pause1,pause2,pause3,pause4

pause1:         move.w  #32*4,newint    ; kleuren half uit
                move.w  #4,pausestat
                move.w  #75,pauseteller
                rts

pause2:         lea     pausetaal,a1
                move.w  taalkeuze,d0
                add.w   d0,d0
                adda.w  d0,a1
                add.w   d0,d0
                adda.w  d0,a1
                movea.l (a1)+,a0
                move.w  (a1),d0
                lea     101*160.w,a1
                bsr     print
                subq.w  #1,pauseteller
                bpl.s   prt
                move.w  #8,pausestat
                move.w  #-2,pauseblink
prt:            rts

pause3:         lea     pausetaal,a1    ; pauze
                move.w  taalkeuze,d0
                add.w   d0,d0
                adda.w  d0,a1
                add.w   d0,d0
                adda.w  d0,a1
                movea.l (a1)+,a0
                move.w  (a1),d0
                lea     101*160.w,a1
                bsr     print

                move.w  pauseblink,d0
                addq.w  #1,d0
                and.w   #%0000000011111111,d0
                move.w  d0,pauseblink
                lsr.w   #6,d0
                bne.s   p3a

                lea     pausetaal1,a1
                move.w  taalkeuze,d0
                add.w   d0,d0
                adda.w  d0,a1
                add.w   d0,d0
                adda.w  d0,a1
                movea.l (a1)+,a0        ; fire to continue
                move.w  (a1),d0
                bra.s   p3b
p3a:
                cmp.w   #%0000000000000010,d0
                bne.s   p3c
                lea     pausetaal2(pc),a1
                move.w  taalkeuze,d0
                add.w   d0,d0
                adda.w  d0,a1
                add.w   d0,d0
                adda.w  d0,a1
                movea.l (a1)+,a0        ; ESC to quit
                move.w  (a1),d0
p3b:            lea     121*160.w,a1
                bsr     print
p3c:
                lea     joy0,a1
                tst.w   player1plays    ; Test speler 1 joy
                beq.s   pause3a
                move.w  player1input,d0
                btst    #7,0(a1,d0.w)
                bne.s   pause3b
pause3a:
                tst.w   player2plays    ; En speler 2
                beq.s   pauser
                move.w  player2input,d0
                btst    #7,0(a1,d0.w)
                beq.s   pauser
pause3b:
                move.w  #12,pausestat
                move.w  #10,pauseteller
                clr.w   newint
pausef:         rts
pause4:         subq.w  #1,pauseteller
                bpl.s   pausef
                move.w  #playmode,gamestate
                move.w  #4,newx
                rts
pauser:         cmpi.b  #1,key          ; ESC?
                bne.s   pauser0
                lea     player1x,a0     ; players worden hier ook gecleard
                tst.w   plays(a0)
                beq.s   pauser1
                clr.w   lives(a0)       ; anders knipperen levens
                bsr     maybehigh
pauser1:
                lea     player2x,a0
                tst.w   plays(a0)
                beq.s   pauser2
                clr.w   lives(a0)
                bsr     maybehigh
pauser2:
                move.w  #hiscoremode,gamestate
                clr.b   key             ; anders blijft ESC staan
pauser0:
                rts

pausetaal:    dc.l pauzetext            ;Nederlands
              dc.w 9
              dc.l pausetext            ;Engels
              dc.w 4
              dc.l pausetext            ;Frans
              dc.w 4
              dc.l pausetext            ;Duits
              dc.w 4
              dc.l relaxtext            ;Jive
              dc.w 4

pausetaal1:   dc.l pauzetext1
              dc.w 15
              dc.l pausetext1
              dc.w 15
              dc.l pausetext1f
              dc.w 17
              dc.l pausetext1d
              dc.w 19
              dc.l relaxtext1
              dc.w 8

pausetaal2:   dc.l pauzetext2
              dc.w 13
              dc.l pausetext2
              dc.w 10
              dc.l pausetext2f
              dc.w 15
              dc.l pausetext2d
              dc.w 14
              dc.l relaxtext2
              dc.w 3

pauseblink:   ds.w 1                    ;bss


*                  GEPAUZEERD
pauzetext:    dc.b 16,14,25,10,30,35,14,14,27,13
*                  VUUR IS DOORGAAN
pauzetext1:   dc.b 31,30,30,27,-1,18,28,-1,13,24,24,27,16,10,10,23
*                  ESC IS STOPPEN
pauzetext2:   dc.b 14,28,12,-1,18,28,-1,28,29,24,25,25,14,23
*                  PAUSE
pausetext:    dc.b 25,10,30,28,14
*                  FIRE TO CONTINUE
pausetext1:   dc.b 15,18,27,14,-1,29,24,-1,12,24,23,29,18,23,30,14
*                  ESC TO QUIT
pausetext2:   dc.b 14,28,12,-1,29,24,-1,26,30,18,29
*                  RELAX
relaxtext:    dc.b 27,14,21,10,33
*                  CHILL OUT
relaxtext1:   dc.b 12,17,18,21,21,-1,24,30,29
*                  YEAH
relaxtext2:   dc.b 34,14,10,17
*                  FEU POUR COMMENCER
pausetext1f:  dc.b 15,14,30,-1,25,24,30,27,-1,12,24,23,29,18,23,30,14,27
*                  ESC POUR QUITTER
pausetext2f:  dc.b 14,28,12,-1,25,24,30,27,-1,26,30,18,29,29,14,27
*                  FEUER ZUM FORTFAHREN
pausetext1d:  dc.b 15,14,30,14,27,-1,35,30,22,-1,15,24,27,29,15,10,17,27,14,23
*                  ESC ZUM BEENDEN
pausetext2d:  dc.b 14,28,12,-1,35,30,22,-1,11,14,14,23,13,14,23
              even

              endpart
              >PART 'Beweeg de bonus'   ; **ZB**

; aanpassingen -> text veranderd
;              -> geen IT in 1 player mode
;              -> geen specials in bonus mode
;              -> nog iets maar dat ben ik al weer vergeten.

movebonus:      cmpi.w  #playmode,gamestate
                beq.s   mbonus1
                rts

mbonus1:        move.w  bonusx,d0
                bmi     newbonus
                subq.w  #1,bonustijd
                bpl.s   mbonus1a
                move.w  #-1,bonusx      ; tijd verlopen
                rts

mbonus1a:       move.w  d0,d2
                move.w  bonusy,d1
                move.w  d1,d3
                subq.w  #4,d2
                and.w   #7,d2
                bne     mbonus2
                subq.w  #4,d3
                and.w   #7,d3
                bne.s   mbonus2

; Bonus is op een 8*8 vlak. En nu?

                lsr.w   #3,d0           ;x/8
                lsr.w   #3,d1           ;y/8
                addq.w  #1,d0           ;x+1
                addq.w  #1,d1           ;y+1
                mulu    #veldlengte,d1  ;y*lengte
                add.w   d0,d1
                lea     dirlayout,a0
                move.b  0(a0,d1.w),d0   ; d0 bevat mogelijke richtingen
                and.w   #15,d0

                move.w  bonusdir,d2
                lsl.w   #3,d2           ; *8
                lea     ctabel,a2       ; (MOVEGSTS.S)
                adda.w  d2,a2
                moveq   #0,d2

                cmp.b   0(a2,d2.w),d0
                beq.s   bjump
                addq.w  #1,d2
                cmp.b   0(a2,d2.w),d0
                beq.s   bjump
                addq.w  #1,d2
                cmp.b   0(a2,d2.w),d0
                beq.s   bjump
                addq.w  #1,d2
                cmp.b   0(a2,d2.w),d0
                beq.s   bjump
                addq.w  #1,d2
                cmp.b   0(a2,d2.w),d0
                beq.s   bjump
                addq.w  #1,d2
                cmp.b   0(a2,d2.w),d0
                beq.s   bjump
                addq.w  #1,d2

bjump:          add.w   d2,d2
                add.w   d2,d2
                move.w  bonusdir,d1
                move.w  d1,d3           ; d3 is prevdir
                lsl.w   #5,d1
                add.w   d2,d1
                movea.l bonusdirtab(pc,d1.w),a2
                bsr     getrandom       ; d1=random
                jmp     (a2)

mbonus2:        move.w  bonusdir,d2     ; beweeg bonus
                add.w   d2,d2
                add.w   d2,d2
                movea.l bonustabel(pc,d2.w),a6
                jmp     (a6)

bonustabel:   dc.l bonusup
              dc.l bonusdown
              dc.l bonusleft
              dc.l bonusright

bonusup:        subq.w  #1,bonusy
                bra.s   bonusloop

bonusdown:      addq.w  #1,bonusy
                bra.s   bonusloop

bonusleft:      subq.w  #1,bonusx
                bpl.s   bonusloop
                addi.w  #maxxpos,bonusx
                bra.s   bonusloop

bonusright:     addq.w  #1,bonusx
                cmpi.w  #maxxpos+1,bonusx
                blt.s   bonusloop
                subi.w  #maxxpos,bonusx
bonusloop:      rts

bonusdirtab:  dc.l bu,bl,br,bul,bur,blr,bulr,0
              dc.l bd,bl,br,bdl,bdr,blr,bdlr,0
              dc.l bu,bd,bl,bud,bul,bdl,budl,0
              dc.l bu,bd,br,bud,bur,bdr,budr,0

mcont0:         move.w  d2,d1
mcont:          move.w  d1,bonusdir
                bra     mbonus2
bu:             moveq   #0,d1
                bra.s   mcont
bd:             moveq   #1,d1
                bra.s   mcont
bl:             moveq   #2,d1
                bra.s   mcont
br:             moveq   #3,d1
                bra.s   mcont
bud:            and.w   #1,d1           ; up or down
                bra.s   mcont
bul:            and.w   #3,d1           ; up or left
                beq.s   bul0
                eori.w  #%0000000000000010,d3 ; left wordt up, up wordt left
bul0:           move.w  d3,d1
                bra.s   mcont
bur:            and.w   #3,d1           ; up or right
                beq.s   bur0
                eori.w  #%0000000000000011,d3 ; up wordt right en vv
bur0:           move.w  d3,d1
                bra.s   mcont
bdl:            and.w   #3,d1           ; down or left
                beq.s   bdl0
                eori.w  #%0000000000000011,d3 ; down wordt left en vv
bdl0:           move.w  d3,d1
                bra.s   mcont
bdr:            and.w   #3,d1           ; down or right
                beq.s   bdr0
                eori.w  #%0000000000000010,d3 ; verwissel down <> right
bdr0:           move.w  d3,d1
                bra.s   mcont
blr:            and.w   #1,d1           ;left/right
                addq.w  #2,d1
                bra.s   mcont
budl:           moveq   #0,d2           ;up/down/left
                cmp.w   #43690,d1
                bhi.s   mcont0
                moveq   #1,d2
                cmp.w   #21845,d1
                bls.s   mcont0
                moveq   #2,d1
                bra.s   mcont
budr:           moveq   #0,d2           ;up/down/right
                cmp.w   #43690,d1
                bhi     mcont0
                moveq   #1,d2
                cmp.w   #21845,d1
                bls     mcont0
                moveq   #3,d1
                bra     mcont
bulr:           moveq   #0,d2           ;up/left/right
                cmp.w   #43690,d1
                bhi     mcont0
                moveq   #2,d2
                cmp.w   #21845,d1
                bls     mcont0
                moveq   #3,d1
                bra     mcont
bdlr:           moveq   #1,d2           ;down/left/right
                cmp.w   #43690,d1
                bhi     mcont0
                moveq   #2,d2
                cmp.w   #21845,d1
                bls     mcont0
                moveq   #3,d1
                bra     mcont

newbonusrandom:ds.w 1                   ; let op nextlevel en begin
newbonusoffset:ds.w 1

newbonus:       movea.l curlevelptrptr,a0
                tst.w   bonusmode       ; bonuslevel?
                bne.s   newb0a
                move.w  newbonusoffset,d0
                cmp.w   #8,d0           ; geen bonussen meer dit level
                bne.s   newb0
newbr:          rts

newb0:          move.w  ldbonustijd(a0,d0.w),d0 ; haal tijd
                bmi.s   newbr           ; -1 geen bonus
                add.w   newbonusrandom,d0 ; randomtijd erbij
                cmp.w   aantalpuntjes,d0 ; al tijd?
                blt.s   newbr           ; d0>aantalpuntjes? dan wegwezen

newb0a:         addq.w  #2,newbonusoffset
                move.w  #600,bonustijd  ; ongeveer 12 sec.

                moveq   #0,d1           ; speler 1
                moveq   #0,d2           ; speler 2
                move.w  templimiet,d0   ; hoogte van speelveld
                lsr.w   #1,d0           ; /2
                cmp.w   player1y,d0
                blt.s   newbonder1
                or.w    #%0000000000001100,d1 ; boven
                bra.s   newba

newbonder1:     or.w    #%0000000000000011,d1 ; onder

newba:          cmpi.w  #155,player1x   ; links/rechts?
                blt.s   newblinks1
                or.w    #%0000000000000101,d1
                bra.s   newbb

newblinks1:     or.w    #%0000000000001010,d1

newbb:          cmp.w   player2y,d0
                blt.s   newbonder2
                or.w    #%0000000000001100,d2 ; boven
                bra.s   newbc

newbonder2:     or.w    #%0000000000000011,d2 ; onder
newbc:          cmpi.w  #155,player2x   ; links/rechts?
                blt.s   newbrechts2
                or.w    #%0000000000000101,d2
                bra.s   newbd

newbrechts2:    or.w    #%0000000000001010,d2

newbd:          and.w   d1,d2           ; d2 bevat de mogelijkheden
                bsr     getrandom       ; d1 random
                move.w  d1,d0
                and.w   #3,d0
                btst    d0,d2           ; kan deze?
                bne.s   foundnew        ; yup
                lsr.w   #4,d1
                move.w  d1,d0
                and.w   #3,d0
                btst    d0,d2
                bne.s   foundnew
                lsr.w   #4,d1
                move.w  d1,d0
                and.w   #3,d0
                btst    d0,d2
                bne.s   foundnew

                moveq   #0,d0
                btst    d0,d2
                bne.s   foundnew
                moveq   #1,d0
                btst    d0,d2
                bne.s   foundnew
                moveq   #2,d0

foundnew:       move.w  #3,bonusdir
                btst    #0,d0
                beq.s   newbf
                move.w  #2,bonusdir

newbf:          add.w   d0,d0
                add.w   d0,d0
                move.l  ldbonusstart(a0,d0.w),bonusx ; vul x&y coord in

                move.w  curlevel,d0
                lsr.w   #2,d0
                addq.w  #3,d0
                bsr     getrandom
                move.w  d1,d7
                bsr     getrandom       ; d1=random
                and.w   #31,d1

                tst.w   bonusmode       ;in bonusmode -> geen specials !
                bne.s   no_special
                cmp.w   d0,d1
                blt.s   special
no_special:
                and.w   #%0000000000000111,d7
                move.w  curlevel,d0
                subq.w  #1,d0
                cmp.w   d0,d7
                blt.s   newb1
                move.w  d0,d7
                bra.s   newb1

special:        and.w   #3,d7           ;4 specials
                bne.s   not_it          ;if not IT then everthing is ok.
                move.w  player1plays,d0 ;
                and.w   #1,d0           ;d0=1 -> player1 plays
                move.w  player2plays,d1
                and.w   #1,d1           ;d1=1 -> player2 plays
                add.w   d1,d0           ;combine them
                cmp.w   #2,d0           ;2 players active?
                beq.s   yes_it          ;then IT is ok.
                bsr     getrandom       ;otherwhise -> get new random number
                and.w   #3,d7           ;4 specials again
                bne.s   not_it          ;IT again?
                moveq   #3,d7           ;if IT again -> extra life
yes_it:
not_it:         addq.w  #8,d7

newb1:          move.w  d7,d0
newb1a:         add.w   d0,d0
                add.w   d0,d0
                move.w  d0,bonussoort
                move.w  taalkeuze,d1
                add.w   d1,d1
                add.w   d1,d1
                movea.l bonustaal(pc,d1.w),a0
                move.l  0(a0,d0.w),bonuswaarde
                rts


; score x2

bonustaal:    dc.l boned,boeng,bofra,bodui,bojiv
boned:        dc.l kers,aardbei,appel,perzik
              dc.l druiven,aubergine,banaan,meloen
              dc.l itned,doubleeng,doublespeedned,lifened
boeng:        dc.l kers,aardbei,appel,perzik
              dc.l druiven,aubergine,banaan,meloen
              dc.l iteng,doubleeng,doublespeedeng,lifeeng
bofra:        dc.l kers,aardbei,appel,perzik
              dc.l druiven,aubergine,banaan,meloen
              dc.l itfra,doublefra,doublespeedfra,lifefra
bodui:        dc.l kers,aardbei,appel,perzik
              dc.l druiven,aubergine,banaan,meloen
              dc.l itdui,doubledui,doublespeeddui,lifedui
bojiv:        dc.l kers,aardbei,appel,perzik
              dc.l druiven,aubergine,banaan,meloen
              dc.l itjiv,doublejiv,doublespeedjiv,lifejiv

kers:         dc.l 100
              dc.l bp9
              dc.w 0
              dc.l bp8
              dc.w 0
              dc.l bp7
              dc.w 1
              dc.w -1

aardbei:      dc.l 300
              dc.l bp9
              dc.w 0
              dc.l bp8
              dc.w 0
              dc.l bp7
              dc.w 3
              dc.w -1

appel:        dc.l 500
              dc.l bp9
              dc.w 0
              dc.l bp8
              dc.w 0
              dc.l bp7
              dc.w 5
              dc.w -1

perzik:       dc.l 700
              dc.l bp9
              dc.w 0
              dc.l bp8
              dc.w 0
              dc.l bp7
              dc.w 7
              dc.w -1

druiven:      dc.l 1000
              dc.l bp10
              dc.w 0
              dc.l bp11
              dc.w 0
              dc.l bp12
              dc.w 0
              dc.l bp13
              dc.w 1
              dc.w -1

aubergine:    dc.l 3000
              dc.l bp10
              dc.w 0
              dc.l bp11
              dc.w 0
              dc.l bp12
              dc.w 0
              dc.l bp13
              dc.w 3
              dc.w -1

banaan:       dc.l 5000
              dc.l bp10
              dc.w 0
              dc.l bp11
              dc.w 0
              dc.l bp12
              dc.w 0
              dc.l bp13
              dc.w 5
              dc.w -1

meloen:       dc.l 7000
              dc.l bp10
              dc.w 0
              dc.l bp11
              dc.w 0
              dc.l bp12
              dc.w 0
              dc.l bp13
              dc.w 7
              dc.w -1

itned:        dc.l 2000+1
              dc.l bp7
              dc.w 17                   ; H
              dc.l bp8
              dc.w 14                   ; E
              dc.l bp9
              dc.w 29                   ; T
              dc.w -1

doublespeedned:
              dc.l 2000+1+8
              dc.l bpp
              dc.w 28                   ; S
              dc.l bpq
              dc.w 23                   ; N
              dc.l bpr
              dc.w 14                   ; E
              dc.l bps
              dc.w 21                   ; L
              dc.l bpt
              dc.w 17                   ; H
              dc.l bpu
              dc.w 14                   ; E
              dc.l bpv
              dc.w 18                   ; I
              dc.l bpw
              dc.w 13                   ; D
              dc.w -1

lifened:      dc.l 2000+1+12
              dc.l bp14
              dc.w 21                   ; L
              dc.l bp15
              dc.w 14                   ; E
              dc.l bp16
              dc.w 31                   ; V
              dc.l bp17
              dc.w 14                   ; E
              dc.l bp18
              dc.w 23                   ; N
              dc.w -1

iteng:        dc.l 2000+1
              dc.l bp4
              dc.w 18                   ; I
              dc.l bp5
              dc.w 29                   ; T
              dc.w -1

doubleeng:    dc.l 2000+1+4
              dc.l bp14
              dc.w 28                   ; S
              dc.l bp15
              dc.w 12                   ; C
              dc.l bp16
              dc.w 24                   ; O
              dc.l bp17
              dc.w 27                   ; R
              dc.l bp18
              dc.w 14                   ; E
              dc.w -1

doublespeedeng:
              dc.l 2000+1+8
              dc.l bp14
              dc.w 28                   ; S
              dc.l bp15
              dc.w 25                   ; P
              dc.l bp16
              dc.w 14                   ; E
              dc.l bp17
              dc.w 14                   ; E
              dc.l bp18
              dc.w 13                   ; D
              dc.w -1

lifeeng:      dc.l 2000+1+12
              dc.l bp10
              dc.w 14                   ; E
              dc.l bp11
              dc.w 15                   ; F
              dc.l bp12
              dc.w 18                   ; I
              dc.l bp13
              dc.w 21                   ; L
              dc.w -1

itfra:        dc.l 2000+1
              dc.l bp7
              dc.w 14                   ; E
              dc.l bp8
              dc.w 21                   ; L
              dc.l bp9
              dc.w 30                   ; U
              dc.w -1

doublespeedfra:
              dc.l 2000+1+8
              dc.l bpe
              dc.w 31                   ; V
              dc.l bpf
              dc.w 18                   ; I
              dc.l bpg
              dc.w 29                   ; T
              dc.l bph
              dc.w 14                   ; E
              dc.l bpi
              dc.w 28                   ; S
              dc.l bpj
              dc.w 28                   ; S
              dc.l bpk
              dc.w 14                   ; E
              dc.w -1

doublefra:    dc.l 2000+1+4
              dc.l bpq
              dc.w 25                   ; P
              dc.l bpr
              dc.w 24                   ; O
              dc.l bps
              dc.w 18                   ; I
              dc.l bpt
              dc.w 23                   ; N
              dc.l bpu
              dc.w 29                   ; T
              dc.l bpv
              dc.w 28                   ; S
              dc.w -1

lifefra:      dc.l 2000+1+12
              dc.l bp7
              dc.w 31                   ; V
              dc.l bp8
              dc.w 18                   ; I
              dc.l bp9
              dc.w 14                   ; E
              dc.w -1

itdui:        dc.l 2000+1
              dc.l bp4
              dc.w 14                   ; E
              dc.l bp5
              dc.w 28                   ; S
              dc.w -1

doublespeeddui:
              dc.l 2000+1+8
              dc.l bpa
              dc.w 16                   ; G
              dc.l bpb
              dc.w 14                   ; E
              dc.l bpc
              dc.w 28                   ; S
              dc.l bpd
              dc.w 12                   ; C
              dc.l bpe
              dc.w 17                   ; H
              dc.l bpf
              dc.w 32                   ; W
              dc.l bpg
              dc.w 18                   ; I
              dc.l bph
              dc.w 23                   ; N
              dc.l bpi
              dc.w 13                   ; D
              dc.l bpj
              dc.w 18                   ; I
              dc.l bpk
              dc.w 16                   ; G
              dc.l bpl
              dc.w 20                   ; K
              dc.l bpm
              dc.w 14                   ; E
              dc.l bpn
              dc.w 18                   ; I
              dc.l bpo
              dc.w 29                   ; T
              dc.w -1

doubledui:    dc.l 2000+1+4
              dc.l bpq
              dc.w 25                   ; P
              dc.l bpr
              dc.w 30                   ; U
              dc.l bps
              dc.w 23                   ; N
              dc.l bpt
              dc.w 20                   ; K
              dc.l bpu
              dc.w 29                   ; T
              dc.l bpv
              dc.w 14                   ; E
              dc.w -1

lifedui:      dc.l 2000+1+12
              dc.l bp14
              dc.w 21                   ; L
              dc.l bp15
              dc.w 14                   ; E
              dc.l bp16
              dc.w 11                   ; B
              dc.l bp17
              dc.w 14                   ; E
              dc.l bp18
              dc.w 23                   ; N
              dc.w -1

doublespeedjiv:
              dc.l 2000+1+8
              dc.l bpd
              dc.w 11                   ; B
              dc.l bpe
              dc.w 10                   ; A
              dc.l bpf
              dc.w 21                   ; L
              dc.l bpg
              dc.w 21                   ; L
              dc.l bph
              dc.w 18                   ; I
              dc.l bpi
              dc.w 28                   ; S
              dc.l bpj
              dc.w 29                   ; T
              dc.l bpk
              dc.w 18                   ; I
              dc.l bpl
              dc.w 12                   ; C
              dc.w -1

itjiv:        dc.l 2000+1
              dc.l bpe
              dc.w 21                   ; L
              dc.l bpf
              dc.w 24                   ; O
              dc.l bpg
              dc.w 12                   ; C
              dc.l bph
              dc.w 20                   ; K
              dc.l bpj
              dc.w 24                   ; O
              dc.l bpk
              dc.w 23                   ; N
              dc.w -1

doublejiv:    dc.l 2000+1+4
              dc.l bpc
              dc.w 19                   ; J
              dc.l bpd
              dc.w 30                   ; U
              dc.l bpe
              dc.w 28                   ; S
              dc.l bpf
              dc.w 29                   ; T
              dc.l bph
              dc.w 14                   ; E
              dc.l bpi
              dc.w 10                   ; A
              dc.l bpj
              dc.w 29                   ; T
              dc.l bpl
              dc.w 18                   ; I
              dc.l bpm
              dc.w 29                   ; T
              dc.w -1

lifejiv:      dc.l 2000+1+12
              dc.l bp14
              dc.w 20                   ; K
              dc.l bp15
              dc.w 10                   ; A
              dc.l bp16
              dc.w 27                   ; R
              dc.l bp17
              dc.w 22                   ; M
              dc.l bp18
              dc.w 10                   ; A
              dc.w -1

bonusx:       ds.w 1                    ; xcoordinaat van bonus
bonusy:       ds.w 1                    ; ycoordinaat van bonus
bonusdir:     ds.w 1                    ; richting van bonus
bonussoort:   ds.w 1                    ; welke is het
bonustijd:    ds.w 1                    ; hoe lang tot bonus verdwijnt
bonuswaarde:  ds.l 1                    ; pointer naar score

              endpart
              >PART 'Print bonus'
printbonus:
                cmpi.w  #playmode,gamestate
                beq.s   pbonus0
                clr.w   bonusjump
pbe:            rts

bonusjumptabel:
              dc.w 1,1,-1,-1,-2,-2,-1,-1
pbonus0:
                move.w  bonustijd,d0
                cmp.w   #16,d0          ; knipperen op einde
                bhi.s   pbonus1
                btst    #0,d0
                bne.s   pbe
pbonus1:
                move.w  bonusx,d0
                bmi.s   pbe             ; x=-1 -> geen bonus
                movea.l abgp,a6
                move.w  bonusjump,d2    ; springbeweging
                subq.w  #2,d2
                bpl.s   bjump0
                move.w  #14,d2
bjump0:         move.w  d2,bonusjump
                move.w  bonusjumptabel(pc,d2.w),d2
                moveq   #0,d1
                move.w  bonusy,d1
                add.w   d2,d1
                lea     scherm1,a0
                lsl.l   #5,d1
                adda.l  d1,a0
                lsl.l   #2,d1
                adda.l  d1,a0           ;a0+160*y
                move.w  d0,d1
                and.w   #$fff0,d1
                lsr.w   #1,d1
                adda.w  d1,a0
                lea     bonussymbolsbss,a1
                and.w   #$000f,d0       ; welke preshift
                mulu    #(bonussymbolslijn*bonussymbolshoogte)/(16/bonussymbolspreshifts),d0
                adda.w  d0,a1
                moveq   #0,d0
                move.w  bonussoort,d0
                lsl.l   #5,d0
                adda.l  d0,a1
                lsl.l   #2,d0
                adda.l  d0,a1
                add.l   d0,d0
                adda.l  d0,a1
                lsl.l   #2,d0
                adda.l  d0,a1

              rept 15

                movem.l (a1)+,d0-d3     ; mask0,data0,data1,mask1
                movem.l (a0),d4-d7      ; haal schermdata
                movem.l d4-d7,-(a6)     ; bewaar achtergrond
                and.l   d0,d4           ; mask
                and.l   d0,d5           ; mask
                or.l    d1,d4           ; data
                or.l    d2,d5           ; data
                and.l   d3,d6           ; mask
                and.l   d3,d7           ; mask
                or.l    (a1)+,d6
                or.l    (a1)+,d7
                movem.l d4-d7,(a0)      ; zet op scherm
                lea     160(a0),a0

              endr

                move.w  #4,-(a6)        ; lengte van object (0,4,8 enz)
                move.w  #14,-(a6)       ; hoogte van object
                move.l  a0,-(a6)        ; screenadres

                move.l  a6,abgp
                rts

bonussymbolslijn equ 24
bonussymbolshoogte equ 15
bonussymbolspreshifts equ 16
bonusaantal   equ 12
bonuspreshifts:
                lea     bonuspic,a0
                lea     bonusmsk,a4
                lea     bonussymbolsbss,a3
                moveq   #bonusaantal-1,d7
bpsaa:
                movea.l a3,a2
                moveq   #bonussymbolshoogte-1,d6
bpsa:
                movea.l a2,a1
                moveq   #0,d0
                moveq   #0,d1
                moveq   #0,d2
                moveq   #0,d3
                moveq   #0,d4
                move.w  (a0)+,d0
                move.w  (a0)+,d1
                move.w  (a0)+,d2
                move.w  (a0)+,d3
                move.w  (a4)+,d4
                not.l   d4
                moveq   #bonussymbolspreshifts-1,d5
bpsb:
                move.w  d4,(a1)+        ;mask0
                move.w  d4,(a1)+
                move.w  d0,(a1)+        ;data0

                move.w  d1,(a1)+        ;data1
                move.w  d2,(a1)+        ;data2
                move.w  d3,(a1)+        ;data3

                swap    d4
                swap    d0
                swap    d1
                swap    d2
                swap    d3
                move.w  d4,(a1)+        ;mask1
                move.w  d4,(a1)+
                move.w  d0,(a1)+        ;data4
                move.w  d1,(a1)+        ;data5
                move.w  d2,(a1)+        ;data6
                move.w  d3,(a1)+        ;data7

                ror.l   #1,d0
                ror.l   #1,d1
                ror.l   #1,d2
                ror.l   #1,d3
                ror.l   #1,d4

                swap    d4
                swap    d0
                swap    d1
                swap    d2
                swap    d3

                lea     (bonussymbolshoogte-1)*bonussymbolslijn(a1),a1
                dbra    d5,bpsb
                lea     bonussymbolslijn(a2),a2
                dbra    d6,bpsa
                lea     bonussymbolslijn*bonussymbolshoogte*bonussymbolspreshifts(a3),a3
                dbra    d7,bpsaa
                rts

              endpart
              >PART 'Vul hiscores in'   ; **Z**

; aanpassingen -> alleen text aangepast.

highscore:      cmpi.w  #hiscoremode,gamestate
                beq.s   highscore_yeah
                clr.w   hsmode
                rts

highscore_yeah: tst.w   hsmode
                bne     hs1

                move.l  keybp1(pc),keybp2
                clr.w   hslengte
                move.b  #sluitteken,highbuffer

* test of er nog highscores zijn
                lea     hiscores(pc),a0
                moveq   #4,d0

hiscore_loop:   cmpi.b  #128,(a0)       ; player1 heeft highscore?
                beq.s   hsfound0
                lea     hitot(a0),a0
                dbra    d0,hiscore_loop

                lea     hiscores(pc),a0
                moveq   #4,d0

hsloop1:        cmpi.b  #129,(a0)       ; player 2 heeft highscore?
                beq.s   hsfound1
                lea     hitot(a0),a0
                dbra    d0,hsloop1

                clr.w   newint
                move.w  #stopthiscrazything,gamestate
                rts

hsfound0:       clr.w   newint
                move.w  #1,hsmode
                addq.l  #1,a0
                lea     score1(pc),a1
                lea     tempscore(pc),a2
                moveq   #8,d0
hf0:            move.b  (a1),(a2)+      ; save score tijdelijk
                move.b  (a0)+,(a1)+     ; vervang door highscore
                dbra    d0,hf0
                clr.w   highfader
                rts

hsfound1:       clr.w   newint
                move.w  #2,hsmode
                addq.l  #1,a0
                lea     score2(pc),a1
                lea     tempscore(pc),a2
                moveq   #8,d0
hf1:            move.b  (a1),(a2)+
                move.b  (a0)+,(a1)+
                dbra    d0,hf1
                clr.w   highfader
hs3:            rts

hs1:            cmpi.w  #1,hsmode
                bne.s   hs2
                lea     player1taal(pc),a1
                move.w  taalkeuze(pc),d0
                add.w   d0,d0
                adda.w  d0,a1
                add.w   d0,d0
                adda.w  d0,a1
                movea.l (a1)+,a0
                move.w  (a1),d0
                lea     101*160.w,a1
                bsr     print
                addq.w  #1,highfader
                clr.w   player1plays
                cmpi.w  #4,highfader
                blt.s   hs1b
                move.w  #1,player1plays
                cmpi.w  #9,highfader
                bne.s   hs1b
                clr.w   highfader
hs1b:           bra.s   getname

hs2:            cmpi.w  #2,hsmode
                bne.s   hs3
                lea     player2taal(pc),a1
                move.w  taalkeuze(pc),d0
                add.w   d0,d0
                adda.w  d0,a1
                add.w   d0,d0
                adda.w  d0,a1
                movea.l (a1)+,a0
                move.w  (a1),d0
                lea     101*160.w,a1
                bsr     print
                addq.w  #1,highfader
                clr.w   player2plays
                cmpi.w  #4,highfader
                blt.s   getname
                move.w  #1,player2plays
                cmpi.w  #9,highfader
                bne.s   getname
                clr.w   highfader

getname:        lea     tiyntaal(pc),a1
                move.w  taalkeuze(pc),d0
                add.w   d0,d0
                adda.w  d0,a1
                add.w   d0,d0
                adda.w  d0,a1
                movea.l (a1)+,a0
                move.w  (a1),d0
                lea     111*160.w,a1
                bsr     print

                bsr     getkey
                tst.b   d7              ; is er een toets?
                bmi     hs1a
                movea.l keyboardtabelptr,a0
                move.b  0(a0,d7.w),d7

                cmp.b   #13,d7          ; return
                beq     hsready
                cmp.b   #27,d7          ; ESC
                bne.s   hs1k0
                move.b  #sluitteken,highbuffer
                clr.w   hslengte
                bra.s   kna
hs1k0:          cmp.b   #8,d7           ; BS
                bne.s   hs1k1
                moveq   #$70,d7         ; zomaar een code
                bra.s   hs1ke
hs1k1:          cmp.b   #' ',d7         ; spatie
                bne.s   hs1k2
                moveq   #-1,d7
                bra.s   hs1ke
hs1k2:          cmp.b   #'0',d7
                blt.s   hs1a            ;0-9
                cmp.b   #'9',d7
                bgt.s   hs1k3
                sub.b   #'0',d7
                bra.s   hs1ke
hs1k3:          cmp.b   #'a',d7         ; a-z
                blt.s   hs1a
                cmp.b   #'z',d7
                bgt.s   hs1a
                sub.b   #'a'-10,d7
hs1ke:          move.w  hslengte(pc),d0
                lea     highbuffer(pc),a0
                cmp.b   #$70,d7         ;BS?
                bne.s   hs1ke0
                tst.w   d0
                beq.s   hs1a
                cmp.w   #10,d0
                beq.s   .nosub
                cmpi.b  #sluitteken,0(a0,d0.w)
                bne.s   .nosub
                subq.w  #1,d0
.nosub:         move.b  #sluitteken,0(a0,d0.w)
                bra.s   kna
hs1ke0:         move.b  d7,0(a0,d0.w)
                move.b  #sluitteken,1(a0,d0.w)
                cmp.w   #9,d0
                beq.s   kna
                addq.w  #1,d0
kna:            move.w  d0,hslengte
hs1a:           lea     highbuffer(pc),a0
                lea     160*137.w,a1
                move.w  hslengte(pc),d0
                bsr     print
                move.w  #52,newx
                rts
hsready:
                move.w  #127,d0
                add.w   hsmode(pc),d0   ; speler 1 of 2
                lea     hiscores(pc),a0
                moveq   #4,d7
hsr0:           movea.l a0,a1
                cmp.b   (a1),d0         ; moet naam hier ingevuld worden?
                bne.s   hsr1
                andi.b  #%00000001,(a1) ; markeer als ingevuld
                lea     10(a1),a1

                lea     highbuffer(pc),a2
                move.w  hslengte(pc),d1
                bne.s   hsr01
                move.b  #-1,(a2)        ; verwijder sluitteken als lengte = 0
hsr01:          tst.w   d1
                beq.s   hsr03
                move.b  0(a2,d1.w),d2
                cmp.b   #-1,d2          ; spatie?
                beq.s   hsr01a
                cmp.b   #sluitteken,d2
                bne.s   hsr02
hsr01a:         subq.w  #1,d1           ; spatie vanaf achteraan weg
                bra.s   hsr01
hsr02:          tst.w   d1
                beq.s   hsr03
                cmpi.b  #-1,(a2)        ; spatie vooraan?
                bne.s   hsr03
                addq.l  #1,a2
                subq.w  #1,d1           ; verlaag lengte
                bra.s   hsr02
hsr03:                                  ; a2 is start, d1 is lengte
                moveq   #9,d2
hsr03c:         cmp.w   d1,d2
                ble.s   hsr03a
                move.b  #-1,(a1)+       ; spatie invullen
                bra.s   hsr03b
hsr03a:         move.b  (a2)+,(a1)+
hsr03b:         subq.w  #1,d2
                bpl.s   hsr03c

hsr1:           lea     hitot(a0),a0
                dbra    d7,hsr0

                lea     score1(pc),a2
                cmpi.w  #2,hsmode
                bne.s   hsrx
                lea     score2(pc),a2
hsrx:           lea     tempscore(pc),a1
                moveq   #8,d0
hsry:           move.b  (a1)+,(a2)+     ; echte score terug
                dbra    d0,hsry

                clr.w   hsmode
                clr.w   player1plays
                clr.w   player2plays
                move.l  #atthi,attptr   ; Voor de attractmode
                move.w  #-1,savedata
                rts

checkhighscore: lea     hs5,a0
                moveq   #4,d7
chs:            lea     1(a0),a1
                lea     hitot(a1),a2
                moveq   #8,d0
chs0:           tst.w   d0
                bmi.s   chs1
                move.b  (a1)+,d1
                move.b  (a2)+,d2
                cmp.b   d1,d2
                blt.s   chse            ; als lager dan stop
                bne.s   chs1            ; als hoger dan ah yeah
                subq.w  #1,d0           ; tja, gelijk
                bra.s   chs0
chs1:           movea.l a0,a1           ; 2 entrys omdraaien
                lea     hitot(a1),a2
                moveq   #4,d6           ;alleen als hitot = 20
chs2:           move.l  (a1),d1
                move.l  (a2),d2
                move.l  d1,(a2)+
                move.l  d2,(a1)+
                dbra    d6,chs2
                lea     -hitot(a0),a0
                dbra    d7,chs
chse:           rts

hsmode:       ds.w 1                    ;bss
highfader:    ds.w 1
hslengte:     ds.w 1                    ;bss
hitot         equ 20                    ;aantal tekens per entry
sluitteken    equ 36
hiscores:
; 0 player (0=Crap, 1=Cap, neg=moet nog invullen)
; 1 9*scorebyte
;10 10 initialen
; totaal 20
*                  1000000  MYSTERIA
              dc.b 0,0,0,1,0,0,0,0,0,0,-1,-1,22,34,28,29,14,27,18,10
*                   500000     ZANAC
              dc.b 1,0,0,0,5,0,0,0,0,0,-1,-1,-1,-1,-1,35,10,23,10,12
*                   250000 SCAVENGER
              dc.b 0,0,0,0,2,5,0,0,0,0,-1,28,12,10,31,14,23,16,14,27
*                   125000       BAT
              dc.b 1,0,0,0,1,2,5,0,0,0,-1,-1,-1,-1,-1,-1,-1,11,10,29
*                    62500    ODESSA
hs5:          dc.b 0,0,0,0,0,6,2,5,0,0,-1,-1,-1,-1,24,13,14,28,28,10
hcheck:       dc.b 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0

player1taal:  dc.l sp1ned
              dc.w 7
              dc.l sp1eng
              dc.w 7
              dc.l sp1fra
              dc.w 7
              dc.l sp1dui
              dc.w 8
              dc.l sp1jiv
              dc.w 8
player2taal:  dc.l sp2ned
              dc.w 7
              dc.l sp2eng
              dc.w 7
              dc.l sp2fra
              dc.w 7
              dc.l sp2dui
              dc.w 8
              dc.l sp2jiv
              dc.w 8
tiyntaal:     dc.l typejenaamin
              dc.w 14
              dc.l typeinyourname
              dc.w 16
              dc.l vulinfra
              dc.w 18
              dc.l ihrnamebitte
              dc.w 15
              dc.l dotherightthin
              dc.w 18

*                  SPELER 1
sp1ned:       dc.b 28,25,14,21,14,27,-1,1
*                  SPELER 2
sp2ned:       dc.b 28,25,14,21,14,27,-1,2
*                  TYPE JE NAAM IN
typejenaamin: dc.b 29,34,25,14,-1,19,14,-1,23,10,10,22,-1,18,23
*                  PLAYER 1
sp1eng:       dc.b 25,21,10,34,14,27,-1,1
*                  PLAYER 2
sp2eng:       dc.b 25,21,10,34,14,27,-1,2
*                  TYPE IN YOUR NAME
typeinyourname:dc.b 29,34,25,14,-1,18,23,-1,34,24,30,27,-1,23,10,22,14
*                  JOUEUR 1
sp1fra:       dc.b 19,24,30,14,30,27,-1,1
*                  JOUEUR 2
sp2fra:       dc.b 19,24,30,14,30,27,-1,2
*                  INSCRIVER VOTRE NOM
vulinfra:     dc.b 18,23,28,12,27,18,31,14,35,-1,31,24,29,27,14,-1,23,24,22
*                  SPIELER 1
sp1dui:       dc.b 28,25,18,14,21,14,27,-1,1
*                  SPIELER 2
sp2dui:       dc.b 28,25,18,14,21,14,27,-1,2
*                  IHREN NAME BITTE
ihrnamebitte: dc.b 18,17,27,14,23,-1,23,10,22,14,-1,11,18,29,29,14
*                  YO DUDE 1
sp1jiv:       dc.b 34,24,-1,13,30,13,14,-1,1
*                  YO DUDE 2
sp2jiv:       dc.b 34,24,-1,13,30,13,14,-1,2
*                  TELL ME YOUR DREAMS
dotherightthin:dc.b 29,14,21,21,-1,22,14,-1,34,24,30,27,-1,13,27,14,10,22,28

highbuffer:   ds.b 12
tempscore:    ds.b 9
              even

              endpart
              >PART 'Pakt 1 v/d spelers een bonus?'

bonuscollision: cmpi.w  #playmode,gamestate
                beq.s   bcol0
brt:            rts

bcol0:          tst.w   bonusx
                bmi.s   brt             ; x=-1 -> geen bonus
                lea     bcollisiontable(pc),a0
                lea     bonusx,a1

bcol1:          tst.w   player1plays
                beq.s   bcol3
                move.w  player1stat,d0
                beq.s   bcol1_yep
                cmp.w   #12,d0          ; Alleen status 0 of 12 is ok
                bne.s   bcol3
bcol1_yep:      move.w  player1y,d4     ; ypos
                sub.w   2(a1),d4        ; bonusy-ypos
                add.w   #14,d4
                cmp.w   #28,d4          ; binnen limiet?
                bhi.s   bcol3
                add.w   d4,d4
                move.w  player1x,d5     ; xpos
                sub.w   (a1),d5         ; bonusx-xpos
                bpl.s   bcol2
                neg.w   d5

bcol2:          cmp.w   0(a0,d4.w),d5
                bgt.s   bcol3
                moveq   #0,d0           ;player1 heeft 'm
                bra.s   createbonus

bcol3:          tst.w   player2plays
                beq.s   bcole
                move.w  player2stat,d0
                beq.s   bcol3_yep
                cmp.w   #12,d0
                bne.s   bcole
bcol3_yep:      move.w  player2y,d4
                sub.w   2(a1),d4
                add.w   #14,d4
                cmp.w   #28,d4
                bhi.s   bcole
                add.w   d4,d4
                move.w  player2x,d5
                sub.w   (a1),d5
                bpl.s   bcol4
                neg.w   d5

bcol4:          cmp.w   0(a0,d4.w),d5
                bgt.s   bcole
                moveq   #1,d0           ; player2

createbonus:    movea.l bonuswaarde,a2
                lea     bonusx,a0
                bsr     createbonusscore
                move.w  #-1,(a0)        ; bonus verdwijnt
bcole:          rts

bcollisiontable:                        ; begint bij -14 loopt tot +14
              dc.w 8,10,11,12,12,13
              dc.w 13,13,13,13,13,13,13,13
              dc.w 13
              dc.w 13,13,13,13,12,12,11,11
              dc.w 10,9,8,7,4,3

              endpart
              >PART 'Na game-over lvl1 op scherm'

stct:           cmpi.w  #endmode2,gamestate
                beq.s   stct0
                cmpi.w  #stopthiscrazything,gamestate
                beq.s   stct0
                clr.w   stctcntr
                rts

stct0:          addq.w  #1,stctcntr
                cmpi.w  #5,stctcntr
                blt.s   stcta
                cmpi.w  #8,stctcntr
                blt.s   stctb
stctc:          cmpi.w  #endmode2,gamestate
                beq.s   endie2
                move.w  #attractmode,gamestate
                clr.w   newint          ; kleuren aan
                rts
endie2:         move.w  #hiscoremode,gamestate
                rts

stctb:          bsr     initlevel
                move.w  #40,teller
inity:          bsr     buildbackground
                subq.w  #1,teller
                bne.s   inity

                movea.l curlevelptr,a0
                movea.l (a0),a0
                move.w  (a0),levelctr
                move.w  #40,teller
initx:          bsr     buildforeground
                subq.w  #1,teller
                bne.s   initx
                rts

stcta:          move.w  #32*7,newint    ;kleuren uit
                move.l  #level,curlevelptr
                move.l  level,curlevelptrptr

                cmpi.w  #6,new_song
                beq.s   nono
                moveq   #4,d1
                moveq   #cm2_fade_out_song,d0
                jsr     sound_handler
                move.w  #6,new_song
                sf      startmusinactive
nono:           rts

stctcntr:     ds.w 1

              endpart
              >PART 'Bonuslevel'

bonuslevel:     cmpi.w  #playmode,gamestate
                beq.s   blv0
                rts
blv0:           tst.w   bonusmode       ; bonuslevel?
                bne.s   blv1
                rts

blv1:           subq.w  #1,bonusafteltijd
                bpl.s   blv2
                clr.w   aantalpuntjes
                move.w  #4,newx
                rts

blv2:           move.w  bonusafteltijd,d0
                lsr.w   #2,d0
                lea     bonuscol,a1
                cmp.w   #10*4,d0
                bge.s   blv3
                btst    #0,d0
                beq.s   blv3
                lea     bonuscol2,a1
blv3:           move.l  a1,bonus_col_ptr
                move.w  #76,newx

                lsr.w   #2,d0
                lea     0.w,a1
                bsr     checknumber
                rts

bonusmode:    dc.w 0
bonus_col_ptr:dc.l 0

              endpart
              >PART 'Intropicture'

intropiccie:    cmpi.w  #intropicture,gamestate
                beq.s   intropiccie_yes
                rts

intropiccie_yes:lea     picture,a0
                move.w  #166,d0
                movea.l screen,a1
                lea     16*160+16(a1),a1
ip_loop:      rept 16
                move.l  (a0)+,(a1)+
                move.l  (a0)+,(a1)+
              endr
                lea     32(a1),a1
                dbra    d0,ip_loop

                btst    #7,joy0
                bne.s   ipfinish
                btst    #7,joy1
                bne.s   ipfinish
                cmpi.b  #$39,key
                beq.s   ipfinish

                rts

ipfinish:       move.w  #introfader,gamestate
                move.w  taalkeuze,oldlang
                clr.b   joy0
                clr.b   joy1
                clr.b   key
                move.w  #7*32,newint    ; kleurtjes uit
                move.w  #11,itel
                rts

introfade:      cmpi.w  #introfader,gamestate
                beq.s   if_loop0
                rts

if_loop0:       subq.w  #1,itel
                beq.s   if_loop2
                bpl.s   if_rt
                move.w  #beginmode,gamestate

if_loop2:       lea     screenpos,a1
                moveq   #0,d1
                move.w  #16064-1,d0
if_loop1:       move.l  d1,(a1)+
                dbra    d0,if_loop1
                clr.w   newx
if_rt:          rts

itel:         ds.w 1                    ; bss

              endpart
              >PART 'Titel van filmpje' ;**B**

; aanpassingen -> joystick skip routine toegevoegd.
;              -> fade in verplaats naar movieplay (ofzoiets), vanwege
;                 depack tijd van movie graphics data.

leestijd      equ 45

moviet:         cmpi.w  #movietitle,gamestate
                beq.s   moviet0
                rts

moviet0:        clr.w   player1y        ; geen screensplit
                clr.w   player2y
                clr.w   split
                move.w  movietimer,d0
                subq.w  #1,d0
                move.w  d0,movietimer
                cmp.w   #2,d0           ;2- moviet1, 1- mclr, 0- go
                bge.s   moviet1
                tst.w   d0
                bpl.s   mclr

                move.w  #moviemode,gamestate ;map
                movea.l curlevelptr,a0
                movea.l moviecolors(a0),a0
                bsr     transformcolors0

                lea     movieblock,a0
                moveq   #maxobjects-1,d7
mt0:            move.w  #-1,(a0)        ; clear objecten
                clr.w   14(a0)          ; clear offset
                lea     movieblockl(a0),a0
                dbra    d7,mt0
                move.w  #60,movietexttimer

                movea.l curlevelptr,a0
                movea.l movieinit(a0),a0
                jsr     (a0)            ;init movie

;                clr.w   newint

mclr:           move.w  #20,newx        ; alleen score
                rts

moviet1_endie:  cmpi.w  #4,movietimer
                ble.s   continue_moviet1
                moveq   #3,d0
                move.w  d0,movietimer
                bra.s   continue_moviet1

moviet1:        btst    #7,joy0
                bne.s   moviet1_endie
                btst    #7,joy1
                bne.s   moviet1_endie
                cmpi.b  #$39,key
                beq.s   moviet1_endie

continue_moviet1:
                cmp.w   #leestijd,d0
                blt.s   movieprint
                movea.l screen,a0       ;cls vanwege textje
                moveq   #0,d1
                move.w  #32000/8-1,d0
cls:            move.l  d1,(a0)+
                move.l  d1,(a0)+
                dbra    d0,cls
                rts

movieprint:     move.w  #56,newx        ; timerb...

                movea.l curlevelptr,a1
                movea.l acttexttaal(a1),a1
                move.w  taalkeuze,d0
                add.w   d0,d0
                adda.w  d0,a1
                add.w   d0,d0
                adda.w  d0,a1
                movea.l (a1)+,a0
                move.w  (a1),d0
                lea     60*160.w,a1
                bsr     print

                movea.l curlevelptr,a1
                movea.l acttitletaal(a1),a1
                move.w  taalkeuze,d0
                add.w   d0,d0
                adda.w  d0,a1
                add.w   d0,d0
                adda.w  d0,a1
                movea.l (a1)+,a0
                move.w  (a1),d0
                lea     87*160.w,a1
                bsr     print
                rts

movietimer:   ds.w 1                    ;bss

              endpart
              >PART 'Afspelen van filmpje' ;**B**

; aanpassingen -> veel
;              -> aantal movie routines toegevoegd en veranderd.

maxobjects    equ 22
m             equ $00008000

movieplay:      cmpi.w  #moviemode,gamestate
                beq.s   mp0
                rts

mpjump:       dc.l crapman              ;0
              dc.l object               ;4
              dc.l objecttimed          ;8
              dc.l objecttimedback      ;12
              dc.l objectanim           ;16
              dc.l objecttimedforthback ;20
              dc.l objectmasked         ;24
              dc.l objectmaskedtim      ;28
              dc.l special7             ;32
              dc.l maskding             ;36
              dc.l omtim                ;40
              dc.l shift                ;44
              dc.l objectored           ;48
              dc.l objectanim2          ;52
              dc.l objectanim3          ;56
              dc.l objectanim3_sub      ;60
              dc.l objectanim3_sub2     ;64
              dc.l objectanim_masked    ;68

movie_endie:    tst.w   movietexttimer
                bpl.s   continue_movie
                cmpi.w  #8,movietimer
                ble.s   continue_movie
                move.w  #8,movietimer
                bra.s   continue_movie

mp0:            subq.w  #1,movietimer
                bmi     mpx
                cmpi.w  #7,movietimer
                bge.s   mp_yes
                move.w  #7*32,newint

mp_yes:         btst    #7,joy0
                bne.s   movie_endie
                btst    #7,joy1
                bne.s   movie_endie
                cmpi.b  #$39,key
                beq.s   movie_endie

continue_movie: tst.w   movietexttimer
                bmi.s   mp_next
                clr.w   newint
                move.w  #1999,d0
                moveq   #0,d1
                movea.l screen,a0
mp_cls:         move.l  d1,(a0)+
                move.l  d1,(a0)+
                move.l  d1,(a0)+
                move.l  d1,(a0)+
                dbra    d0,mp_cls
no_cls:

mp_next:        tst.w   movietexttimer
                bpl.s   mp3

                lea     movieblock,a0
                moveq   #maxobjects-1,d7
mp1:            move.w  (a0),d0
                bmi.s   mp2
                lea     mpjump(pc),a1
                movea.l 0(a1,d0.w),a1
                jsr     (a1)
mp2:            lea     movieblockl(a0),a0
                dbra    d7,mp1

mp3:            subq.w  #1,movietexttimer
                movea.l curlevelptr,a0
                movea.l teksttaal(a0),a0
                move.w  taalkeuze,d0
                add.w   d0,d0
                add.w   d0,d0
                movea.l 0(a0,d0.w),a0
                movea.l screen,a1
                lea     160*10(a1),a1   ; teksthoogte
mp_loop1:       movea.l a1,a3
                moveq   #0,d0
                move.b  (a0)+,d0
                adda.w  d0,a1
mp_loop0:       moveq   #0,d0
                move.b  (a0)+,d0
                bmi     mp_exit
                move.w  d0,d6
                cmp.b   #27,d0          ;komma
                beq.s   mp_komma
                cmp.b   #38,d0          ;g
                beq.s   mp_komma
                cmp.b   #47,d0          ;p
                beq.s   mp_komma
                cmp.b   #48,d0          ;q
                beq.s   mp_komma
                cmp.b   #56,d0          ;y
                bne.s   mp_nok
mp_komma:       lea     160(a1),a1
mp_nok:
                lea     font,a2
                adda.w  d0,a2
                add.w   d0,d0
                adda.w  d0,a2
                add.w   d0,d0
                adda.w  d0,a2
                move.b  (a2)+,(a1)
                move.b  (a2)+,160(a1)
                move.b  (a2)+,320(a1)
                move.b  (a2)+,480(a1)
                move.b  (a2)+,640(a1)
                move.b  (a2)+,800(a1)
                move.b  (a2)+,960(a1)
                cmp.b   #27,d6          ;komma
                beq.s   mp_down
                cmp.b   #38,d6          ;g
                beq.s   mp_down
                cmp.b   #47,d6          ;p
                beq.s   mp_down
                cmp.b   #48,d6          ;q
                beq.s   mp_down
                cmp.b   #56,d6          ;y
                bne.s   mp_ndown
mp_down:        lea     -160(a1),a1
mp_ndown:       move.l  a1,d7
                btst    #0,d7
                beq.s   mp_not
                addq.w  #7,a1
                bra     mp_loop0
mp_not:         addq.l  #1,a1
                bra     mp_loop0
mp_exit:        lea     160*8(a3),a1
                tst.b   (a0)
                bpl     mp_loop1
                rts

mpx:            move.w  #betweenlevels,gamestate
                lea     cols_nl,a0
                bsr     transformcolors0
                move.w  #10,uitloop
                rts

****** CRAPMAN ************************************************************

crapman:        tst.w   12(a0)          ; timer
                bne.s   cma             ; is nog bezig met move
                movea.l 8(a0),a1        ; sequence pointer in a1
                move.w  (a1)+,d0
                bclr    #15,d0
                beq.s   cmseq0
                move.w  d0,6(a0)        ; zet nieuwe status
                move.w  (a1)+,12(a0)    ; zet nieuwe afteltijd
                btst    #14,d0
                beq.s   cmseq1
                move.w  #-1,(a0)
                rts
cmseq0:         move.w  d0,2(a0)        ; zet xpos
                move.w  (a1)+,4(a0)     ; zet ypos
cmseq1:         move.l  a1,8(a0)        ; sequence pointer terug

cma:
                tst.w   12(a0)
                beq.s   cmaa
                subq.w  #1,12(a0)       ; verlaag afteltijd
cmaa:           move.w  6(a0),d0        ; status
                move.w  d0,d1
                and.w   #%0000001100000000,d1
                lsr.w   #8,d1
                addq.w  #1,d1           ; d1 is speed

                btst    #0,d0
                beq.s   cma0
                sub.w   d1,4(a0)        ; omhoog
cma0:           btst    #1,d0
                beq.s   cma1
                add.w   d1,4(a0)        ; omlaag
cma1:           btst    #2,d0
                beq.s   cma2
                sub.w   d1,2(a0)        ; links
cma2:           btst    #3,d0
                beq.s   cma_rots
                add.w   d1,2(a0)        ; rechts
cma_rots:
                btst    #10,d0          ; Draait ie rond?
                beq.s   cmb
                move.w  d0,d1
                and.w   #%0000000000110000,d1
                btst    #11,d0          ; Welke richting?
                beq.s   cma_rotl
                add.w   #%0000000000010000,d1
                bra.s   cma_rote
cma_rotl:       sub.w   #%0000000000010000,d1
cma_rote:       and.w   #%0000000000110000,d1
                and.w   #%0011111111001111,d0
                or.w    d1,d0

cmb:
                move.w  d0,d3
                and.w   #%0000000011000000,d3
                btst    #12,d0          ; mondje beweegt?
                beq.s   cmc
                btst    #13,d0
                beq.s   cmb0
                add.w   #%0000000001000000,d3
                cmp.w   #%0000000100000000,d3
                bne.s   cmbx
                move.w  #%0000000010000000,d3
                bchg    #13,d0          ; chdir
                bra.s   cmbx
cmb0:           sub.w   #%0000000001000000,d3
                bpl.s   cmbx
                move.w  #%0000000001000000,d3
                bchg    #13,d0          ; chdir
cmbx:           and.w   #%0000000011000000,d3
                and.w   #%0011111100111111,d0
                or.w    d3,d0
cmc:
                movea.l screen,a1
                move.w  4(a0),d1        ;y
                lsl.w   #5,d1
                adda.w  d1,a1
                lsl.w   #2,d1
                adda.w  d1,a1
                move.w  2(a0),d1        ;x
                move.w  d1,d2
                and.w   #$fff0,d1
                and.w   #$000f,d2
                mulu    #print0,d2
                lsr.w   #1,d1
                adda.w  d1,a1
                lea     crapbss,a2

                move.w  d0,d1
                and.w   #%0000000000110000,d1
                lsr.w   #2,d1
                mulu    #print1,d1      ; dir (is dus 4*print1)
                adda.l  d1,a2
                adda.w  d2,a2
                lsr.w   #6,d3
                mulu    #print1,d3
                adda.w  d3,a2
                move.w  d0,6(a0)        ; bewaar status

                cmp.l   #4*print1*3,d1
                beq     spiegel_y2
                suba.l  a3,a3
spiegel_ret:
.offset       set 0
              rept 15
                movem.l .offset(a1),d3-d6
                move.l  (a2)+,d0
                and.l   d0,d3
                and.l   d0,d4
                or.l    (a2)+,d3
                or.l    (a2)+,d4
                move.l  (a2)+,d0
                and.l   d0,d5
                and.l   d0,d6
                or.l    (a2)+,d5
                or.l    (a2)+,d6
                movem.l d3-d6,.offset(a1)
                suba.l  a3,a2
.offset       set .offset+160
              endr

                rts

spiegel_y2:     suba.l  #4*print1,a2
                lea     6*4*14(a2),a2
                movea.l #6*4*2,a3
                bra     spiegel_ret

***** OBJECT ***********************************************************

object:         movea.l screen,a1       ; 4 zet object neer
                adda.w  2(a0),a1        ; pos op scherm
                movea.l 4(a0),a2        ; blokdata
                adda.w  14(a0),a2       ; evt. offset
                move.w  8(a0),d0        ; hoogte
                move.w  10(a0),d1       ; lengte
                move.w  d1,d2
                lsl.w   #3,d2
                move.w  #160,d3
                sub.w   d2,d3           ; d3 is optel
                subq.w  #1,d1
obj_loop1:      move.w  d1,d2
obj_loop0:      move.l  (a2)+,(a1)+
                move.l  (a2)+,(a1)+
                dbra    d2,obj_loop0
                adda.w  d3,a1
                dbra    d0,obj_loop1
                rts

****** OBJECT TIMED ******************************************************

objecttimed:                            ; 8 zet object een tijdje neer
                subq.w  #1,12(a0)       ; verlaag teller
                bne.s   object
                move.w  #-1,(a0)        ; verwijder object
                rts

****** OBJECT TIMED BACKWARDS *********************************************

objecttimedback:                        ; 12 zet object na een tijd neer
                tst.w   12(a0)
                beq.s   object
                subq.w  #1,12(a0)       ; verlaag teller
                rts

****** OBJECT ANIMATE LOOPED **********************************************

objectanim:                             ; 16 animerend object
                move.w  14(a0),d1       ; 14=momentele waarde
                move.w  18(a0),d0       ; 18=maxvertraging
                cmp.w   20(a0),d0
                beq.s   oa_yep
                addq.w  #1,20(a0)       ; verhoog teller
                bra.s   oa_not
oa_yep:         clr.w   20(a0)          ; reset teller
                add.w   12(a0),d1       ; 12=optelwaarde
                cmp.w   16(a0),d1       ; 16=max waarde
                bne.s   oa_not
                clr.w   d1
oa_not:         move.w  d1,14(a0)
                bra.s   object

****** MASKED OBJECT ANIMATE LOOPED ***************************************

objectanim_masked:                      ; 16 animerend object
                move.w  14(a0),d1       ; 14=momentele waarde
                move.w  18(a0),d0       ; 18=maxvertraging
                cmp.w   20(a0),d0
                beq.s   oam_yep
                addq.w  #1,20(a0)       ; verhoog teller
                bra.s   oam_not
oam_yep:        clr.w   20(a0)          ; reset teller
                add.w   12(a0),d1       ; 12=optelwaarde
                cmp.w   16(a0),d1       ; 16=max waarde
                bne.s   oam_not
                clr.w   d1
oam_not:        move.w  d1,14(a0)
                bra     objectmasked

***** OBJECT ANIMATE SINGLE ***********************************************

objectanim2:    move.w  14(a0),d1
                subq.w  #1,20(a0)
                bpl.s   oa_not2
                move.w  18(a0),20(a0)
                add.w   12(a0),d1
                cmp.w   16(a0),d1
                bne.s   oa_not2
                move.w  #-1,(a0)
                rts
oa_not2:        move.w  d1,14(a0)
                bra     object

***** OBJECT ANIMATE SPECIAL **********************************************

objectanim3:    movea.l 16(a0),a1       ;ptr to track info
                movea.l (a1),a2         ;ptr to track
                move.w  20(a0),d1       ;delay ctr
                addq.w  #1,d1           ;update delay
                cmp.w   12(a0),d1       ;delay done ?
                beq.s   new_anim
                move.w  d1,20(a0)       ;store delay ctr
                bra     object

new_anim:       clr.w   20(a0)          ;reset delay ctr
                move.w  (a2)+,d0        ;fetch new offset
                bmi     reset_anim
                move.w  d0,14(a0)
                move.l  a2,(a1)         ;store ptr
                bra     object

reset_anim:     lea     12(a1),a2       ;reset track ptr
                move.l  a2,(a1)
                move.w  4(a1),d1        ;fetch repeat ctr
                addq.w  #1,d1           ;update
                cmp.w   6(a1),d1        ;more repeat's ?
                beq.s   stop_anim       ;
                move.w  d1,4(a1)        ;store
                move.w  #60,(a0)        ;object becomes objectanim3_sub
                bra     object

stop_anim:      clr.w   4(a1)           ;reset repeat ctr
                clr.w   8(a1)           ;reset repeat delay ctr
                move.w  #-1,(a0)        ;remove this object
                rts

objectanim3_sub:
                movea.l 16(a0),a1
                move.w  8(a1),d0
                addq.w  #1,d0
                cmp.w   10(a1),d0
                beq.s   go_anim
                move.w  d0,8(a1)
                bra     object

go_anim:        move.w  #56,(a0)        ;objectanim3
                clr.w   8(a1)
                bra     object

objectanim3_sub2:
                movea.l 16(a0),a1       ;ptr to track info
                movea.l (a1),a2         ;ptr to track
                move.w  20(a0),d1       ;delay ctr
                addq.w  #1,d1           ;update delay
                cmp.w   12(a0),d1       ;delay done ?
                beq.s   new_anim2
                move.w  d1,20(a0)       ;store delay ctr
                rts
new_anim2:      move.w  #56,(a0)
                bra     new_anim

***** OBJECT TIMESLICED ***************************************************

objecttimedforthback:                   ; 20, zet object na een tijdje neer & haal weer weg na een tijd
                tst.w   12(a0)
                beq.s   ot_o1
                subq.w  #1,12(a0)
ot_not:         rts
ot_o1:          tst.w   16(a0)
                beq.s   ot_not
                subq.w  #1,16(a0)
                bra     object

***** ????? ***************************************************************

objscroll:      movea.l screen,a1
                move.w  (a0),d0         ;x
                move.w  d0,d1
                and.w   #$000f,d0
                and.w   #$fff0,d1
                lsr.w   #1,d1
                adda.w  d1,a1
                move.w  2(a0),d1
                lsl.w   #5,d1
                adda.w  d1,a1
                lsl.w   #2,d1
                adda.w  d1,a1
                move.w  6(a0),d1        ; preshift

                movea.l 8(a0),a1        ; sequence pointer in a1
                move.w  (a1)+,d0
                bclr    #15,d0
                beq.s   .noway
                move.w  (a1)+,4(a0)
.noway:         move.w  d0,2(a0)
                move.l  a1,8(a0)        ; sequence pointer terug
                bra.s   objectmasked

***** OBJECT TIMED & MASKED ***********************************************

objectmaskedtim:                        ; 28 zet object na tijd gemaskeerd neer
                subq.w  #1,12(a0)
                bmi.s   objectmasked
                rts

***** OBJECT MASKED *******************************************************

objectmasked:
                movea.l screen,a1       ; 24 zet object gemaskeerd neer
                adda.w  2(a0),a1
                movea.l 4(a0),a2
                adda.w  14(a0),a2
                move.w  8(a0),d0
                movea.w 10(a0),a3
                move.w  a3,d2
                lsl.w   #3,d2
                move.w  #160,d3
                sub.w   d2,d3           ; d3 is optel
om_loop1:       move.w  a3,d2
om_loop0:       move.w  (a2)+,d4
                move.w  (a2)+,d5
                move.w  (a2)+,d6
                move.w  (a2),d1
                or.w    d4,d1
                or.w    d5,d1
                or.w    d6,d1
                not.w   d1
                and.w   d1,(a1)
                or.w    d4,(a1)+
                and.w   d1,(a1)
                or.w    d5,(a1)+
                and.w   d1,(a1)
                or.w    d6,(a1)+
                and.w   d1,(a1)
                move.w  (a2)+,d4
                or.w    d4,(a1)+
                subq.w  #1,d2
                bne.s   om_loop0
                adda.w  d3,a1
                dbra    d0,om_loop1
                rts

***** SPECIAL7 ************************************************************

special7:       subq.w  #1,14(a0)       ; Voor Duitsland 32
                bpl.s   s7_yes
                rts

s7_yes:         cmpi.w  #11,14(a0)
                blt.s   s7_more
                rts

s7_tabel:     dc.w 2*10*20*0
              dc.w 2*10*20*1
              dc.w 2*10*20*2
              dc.w 2*10*20*3
              dc.w 2*10*20*4
              dc.w 2*10*20*5
              dc.w 2*10*20*4
              dc.w 2*10*20*3
              dc.w 2*10*20*2
              dc.w 2*10*20*1
              dc.w 2*10*20*0

s7_more:        move.w  14(a0),d0
                add.w   d0,d0
                move.w  s7_tabel(pc,d0.w),d0
                movea.l 6(a0),a1
                lea     0(a1,d0.w),a1

                move.w  2(a0),d0
                move.w  4(a0),d1
                move.w  12(a0),d2
                move.w  10(a0),d3

                move.l  a0,-(sp)
                movea.l screen,a0
                bsr     draw_sprite
                movea.l (sp)+,a0
                rts

***** OBJECT MASK ONLY ****************************************************

maskding:                               ;36
                movea.l screen,a1       ; 4 zet object neer
                adda.w  2(a0),a1        ; pos op scherm
                movea.l 4(a0),a2        ; blokdata
                move.w  8(a0),d0        ; hoogte
                move.w  10(a0),d1       ; lengte
                move.w  d1,d2
                lsl.w   #3,d2
                move.w  #160,d3
                sub.w   d2,d3           ; d3 is optel
md_loop1:       move.w  d1,d2
md_loop0:       move.w  (a2),d4
                swap    d4
                move.w  (a2)+,d4
                and.l   d4,(a1)+
                and.l   d4,(a1)+
                subq.w  #1,d2
                bne.s   md_loop0
                adda.w  d3,a1
                dbra    d0,md_loop1
                rts

***** DELAYED OBJECT MASK ONLY ********************************************

omtim:                                  ;40
                subq.w  #1,12(a0)
                cmpi.w  #2,12(a0)
                bls     objectmasked
                rts

***** SHIFTED OBJECT ******************************************************

shift:          move.l  a0,-(sp)
                move.w  2(a0),d0
                move.w  4(a0),d1
                move.w  12(a0),d2
                move.w  10(a0),d3
                movea.l 6(a0),a1
                movea.l screen,a0
                bsr     draw_sprite
                movea.l (sp)+,a0

                subq.w  #1,14(a0)
                bne.s   s_end
                movea.l 16(a0),a1
                move.w  (a1)+,2(a0)
                move.w  (a1)+,14(a0)
                move.l  a1,16(a0)
s_end:          rts

***** OBJECT OR-ED ONLY ***************************************************

objectored:
                movea.l screen,a1       ; 48 zet object gemaskeerd neer
                adda.w  2(a0),a1
                movea.l 4(a0),a2
                adda.w  14(a0),a2
                move.w  8(a0),d0
                movea.w 10(a0),a3
                move.w  a3,d2
                lsl.w   #3,d2
                move.w  #160,d3
                sub.w   d2,d3           ; d3 is optel
oo_loop1:       move.w  a3,d2
oo_loop0:       move.l  (a2)+,d4
                move.l  (a2)+,d5
                or.l    d4,(a1)+
                or.l    d5,(a1)+
                subq.w  #1,d2
                bne.s   oo_loop0
                adda.w  d3,a1
                dbra    d0,oo_loop1
                rts


movietexttimer:ds.w 1                   ;bss
movieblockl   equ 22
movieblock:                             ;bss
              rept maxobjects
              ds.w 1                    ;0 soort
              ds.w 1                    ;2 x
              ds.w 1                    ;4 y
              ds.l 1                    ;6 general
              ds.l 1                    ;10 general
              ds.l 1                    ;14 general
              ds.l 1                    ;18 general
              endr

; 0 - up, 1 - down, 2 - left, 3- right
; 4,5 - dir
; 6,7 - move
; 8,9 - spd
; 10 - CM draait
; 11 - Draairichting

              endpart
              >PART '5 Keuzes aan begin'

begin:          cmpi.w  #beginmode,gamestate
                beq.s   begin0
                clr.w   beginteller
                rts

begin0:         tst.w   beginteller
                bne.s   begin1
                lea     begincolors,a0
                bsr     transformcolors0
                clr.w   newint          ; kleuren faden aan
                move.w  #1,beginteller
                movea.l screenx,a0
                move.w  #3999,d0
                moveq   #0,d1
be_cls:         move.l  d1,(a0)+
                move.l  d1,(a0)+
                move.l  d1,(a0)+
                move.l  d1,(a0)+
                dbra    d0,be_cls
                rts

begin1:         cmpi.w  #13,beginteller
                bge.s   be_nop
                bsr     beginicons
be_nop:         move.w  beginteller,d0
                cmp.w   #7,d0
                beq     beginselect
                addq.w  #1,d0
                cmp.w   #15,d0
                beq.s   begin_end       ;-)
                move.w  d0,beginteller
                cmp.w   #13,d0
                blt.s   be_not
                movea.l screen,a0
                move.w  #7999,d0
                moveq   #0,d1
be_clr:         move.l  d1,(a0)+
                dbra    d0,be_clr
be_not:         rts

begin_end:      move.w  biconsel,d7
                move.l  #attlist,attptr ; Voor de attractmode
                move.w  #stopthiscrazything,gamestate
                tst.w   d7              ; Kies taal?
                bne.s   beg_not0
                move.w  #languageselect,gamestate
beg_not0:       cmp.w   #2,d7           ; Instructies?
                bne.s   beg_not1
                move.w  #instructiemode,gamestate
beg_not1:       cmp.w   #3,d7           ; exit?
                bne.s   beg_not2
                move.w  #stopit,gamestate
                move.w  taalkeuze,d0
                cmp.w   oldlang,d0
                beq.s   beg_not2
                move.w  #-1,savedata
beg_not2:       cmp.w   #4,d7           ;muziek/sfx?
                bne.s   beg_not3
                move.w  #musickeysmenu,gamestate
beg_not3:       rts

beginselect:    btst    #7,joy0
                bne.s   bsfinish
                btst    #7,joy1
                bne.s   bsfinish
                btst    #7,joykey
                bne.s   bsfinish
                clr.b   joy0
                clr.b   joy1
                clr.b   joykey
                rts

bsfinish:       addq.w  #1,beginteller
                move.w  #7*32,newint
                rts

beginicons:     lea     beginicon,a0
                movea.l screen,a1
                moveq   #94,d0
be_loop:
              rept 6
                move.l  (a0)+,(a1)
                addq.l  #8,a1
              endr
                lea     160-48(a1),a1
                dbra    d0,be_loop

                movea.l screen,a1
                lea     14*8(a1),a1
                moveq   #94,d0
be_loop1:
              rept 6
                move.l  (a0)+,(a1)
                addq.l  #8,a1
              endr
                lea     160-48(a1),a1
                dbra    d0,be_loop1

                movea.l screen,a1
                lea     160*31+7*8(a1),a1
                moveq   #94,d0
be_loop2:
              rept 6
                move.l  (a0)+,(a1)
                addq.l  #8,a1
              endr
                lea     160-48(a1),a1
                dbra    d0,be_loop2

                movea.l screen,a1
                lea     160*104(a1),a1
                moveq   #94,d0
be_loop3:
              rept 7
                move.l  (a0)+,(a1)
                addq.l  #8,a1
              endr
                lea     160-56(a1),a1
                dbra    d0,be_loop3

                movea.l screen,a1
                lea     160*104+13*8(a1),a1
                moveq   #94,d0
be_loop4:
              rept 7
                move.l  (a0)+,(a1)
                addq.l  #8,a1
              endr
                lea     160-56(a1),a1
                dbra    d0,be_loop4

                movea.l screen,a0       ; plaats
                lea     160*156+5*8(a0),a0
                lea     beginvlag,a1
                move.w  taalkeuze,d0    ; welk vlaggetje
                mulu    #832,d0
                adda.w  d0,a1
                lea     beginvlagmask,a2
                tst.w   biconsel
                bne.s   be_not0
                lea     480(a2),a2
be_not0:        bsr     bplaceicon

                movea.l screen,a0
                lea     160*111+8*8(a0),a0
                lea     beginvlag+832*5,a1
                lea     beginvlagmask+96,a2
                cmpi.w  #1,biconsel
                bne.s   be_not1
                lea     480(a2),a2
be_not1:        bsr     bplaceicon

                movea.l screen,a0
                lea     160*60+4*8(a0),a0
                lea     beginvlag+832*6,a1
                lea     beginvlagmask+96*2,a2
                cmpi.w  #2,biconsel
                bne.s   be_not2
                lea     480(a2),a2
be_not2:        bsr     bplaceicon

                movea.l screen,a0
                lea     160*156+11*8(a0),a0
                lea     beginvlag+832*7,a1
                lea     beginvlagmask+96*3,a2
                cmpi.w  #3,biconsel
                bne.s   be_not3
                lea     480(a2),a2
be_not3:        bsr     bplaceicon

                movea.l screen,a0
                lea     160*59+13*8(a0),a0
                lea     beginvlag+832*8,a1
                lea     beginvlagmask+96*4,a2
                cmpi.w  #4,biconsel
                bne.s   be_not4
                lea     480(a2),a2
be_not4:        bsr     bplaceicon

                move.b  joy0,d0
                bne.s   bsjla
                move.b  joy1,d0
                bne.s   bsjla
                move.b  joykey,d0
                beq.s   bsjex
bsjla:          move.w  biconsel,d1
                add.w   d1,d1
                add.w   d1,d1
                and.w   #%0000000000001111,d0
                movea.l bsjlj(pc,d1.w),a0
                jmp     (a0)
bsjex:          rts

bsjlj:        dc.l kiestaal,playdis,instruct,exitdis,kiesmuziek


kiestaal:       move.w  #%0000000000000010,vreemd
                cmp.w   #%0000000000001010,d0 ;right/down
                bne.s   ktnot0
                moveq   #3,d0           ;exit
                bra     bsjxx
ktnot0:         cmp.w   #%0000000000000101,d0 ;left/up
                bne.s   ktnot1
                moveq   #2,d0           ;inst
                bra     bsjxx
ktnot1:         cmp.w   #%0000000000001001,d0 ;right/up
                bne     ktnot2
                moveq   #1,d0           ;play
                bra     bsjxx
ktnot2:         cmp.w   #%0000000000001000,d0 ;right
                bne.s   ktnot2a
                moveq   #3,d0
                bra     bsjxx
ktnot2a:        cmp.w   #%0000000000000001,d0 ;up
                bne     bsjxxx
                moveq   #1,d0           ;play
                bra     bsjxx


playdis:        cmp.w   #%0000000000001010,d0 ;right/down
                bne.s   pdnot0
                moveq   #3,d0           ;exit
                bra     bsjxx
pdnot0:         cmp.w   #%0000000000000101,d0 ;left/up
                bne.s   pdnot1
                moveq   #2,d0           ;inst
                bra     bsjxx
pdnot1:         cmp.w   #%0000000000001001,d0 ;right/up
                bne.s   pdnot2
                moveq   #4,d0           ;kiesmuziek
                bra     bsjxx
pdnot2:         cmp.w   #%0000000000000110,d0 ;left/down
                bne.s   pdnot3
                moveq   #0,d0           ;kiestaal
                bra     bsjxx

pdnot3:         cmp.w   #%0000000000000001,d0 ;up
                bne.s   pdnot4
                moveq   #2,d0           ;ins
                btst    #1,vreemd+1
                bne     bsjxx
                moveq   #4,d0           ;kiesmuziek
                bra     bsjxx
pdnot4:         cmp.w   #%0000000000000010,d0 ;down
                bne.s   pdnot5
                moveq   #0,d0           ;kiestaal
                btst    #1,vreemd+1
                bne     bsjxx
                moveq   #3,d0           ;ex
                bra     bsjxx
pdnot5:         cmp.w   #%0000000000000100,d0 ;left
                bne.s   pdnot6
                moveq   #2,d0           ;ins
                btst    #0,vreemd+1
                bne     bsjxx
                moveq   #0,d0           ;kiestaal
                bra     bsjxx
pdnot6:         cmp.w   #%0000000000001000,d0 ;right
                bne     bsjxxx
                moveq   #4,d0           ;cc
                btst    #0,vreemd+1
                bne     bsjxx
                moveq   #3,d0           ;ex
                bra     bsjxx

instruct:       move.w  #%0000000000000011,vreemd
                cmp.w   #%0000000000001001,d0 ;right/up
                bne.s   innot0
                moveq   #4,d0
                bra     bsjxx
innot0:         cmp.w   #%0000000000000110,d0 ;left/down
                bne.s   innot1
                moveq   #0,d0
                bra     bsjxx
innot1:         cmp.w   #%0000000000001010,d0 ;right/down
                bne.s   innot2
                moveq   #1,d0
                bra     bsjxx
innot2:         cmp.w   #%0000000000001000,d0 ;right
                bne.s   innot2a
                moveq   #4,d0
                bra.s   bsjxx
innot2a:        cmp.w   #%0000000000000010,d0 ;down
                bne.s   bsjxxx
                moveq   #1,d0
                bra.s   bsjxx


exitdis:        move.w  #%0000000000000000,vreemd
                cmp.w   #%0000000000000110,d0
                bne.s   exnot0
                moveq   #0,d0
                bra.s   bsjxx
exnot0:         cmp.w   #%0000000000001001,d0
                bne.s   exnot1
                moveq   #4,d0
                bra.s   bsjxx
exnot1:         cmp.w   #%0000000000000101,d0
                bne.s   exnot2
                moveq   #1,d0
                bra.s   bsjxx
exnot2:         cmp.w   #%0000000000000100,d0
                bne.s   exnot2a
                moveq   #0,d0
                bra.s   bsjxx
exnot2a:        cmp.w   #%0000000000000001,d0
                bne.s   bsjxxx
                moveq   #1,d0
                bra.s   bsjxx


kiesmuziek:     move.w  #%0000000000000001,vreemd
                cmp.w   #%0000000000000101,d0
                bne.s   kmnot0
                moveq   #2,d0
                bra.s   bsjxx
kmnot0:         cmp.w   #%0000000000001010,d0
                bne.s   kmnot1
                moveq   #3,d0
                bra.s   bsjxx
kmnot1:         cmp.w   #%0000000000000110,d0
                bne.s   kmnot2
                moveq   #1,d0
                bra.s   bsjxx
kmnot2:         cmp.w   #%0000000000000100,d0
                bne.s   kmnot2a
                moveq   #2,d0
                bra.s   bsjxx
kmnot2a:        cmp.w   #%0000000000000010,d0
                bne.s   bsjxxx
                moveq   #1,d0
                bra.s   bsjxx

bsjxx:          move.w  d0,biconsel
bsjxxx:         rts

bplaceicon:     moveq   #7,d0
bp_loop0:       move.l  (a1)+,(a0)+
                dbra    d0,bp_loop0
                lea     128(a0),a0

                moveq   #7,d0
bp_loop1:       move.l  (a1)+,d1
                or.l    (a2)+,d1
                move.l  d1,(a0)+
                dbra    d0,bp_loop1
                lea     128(a0),a0

                movea.l a2,a3

                moveq   #21,d0
bloop:
                movea.l a3,a2
              rept 8
                move.l  (a1)+,d1
                or.l    (a2)+,d1
                move.l  d1,(a0)+
              endr
                lea     128(a0),a0
                dbra    d0,bloop

                moveq   #7,d0
bloop2:         move.l  (a1)+,d1
                or.l    (a2)+,d1
                move.l  d1,(a0)+
                dbra    d0,bloop2
                lea     128(a0),a0

                moveq   #7,d0
bloop3:         move.l  (a1)+,(a0)+
                dbra    d0,bloop3

                rts

biconsel:     dc.w 1                    ; play is selected
biconselt:    dc.w 0
vreemd:       dc.w %0000000000000011    ;default


              endpart
              >PART 'Taalselector'      ;**B**

; aanpassingen -> music routines vervangen en op andere plek gezet !!!!

language:       cmpi.w  #languageselect,gamestate
                beq.s   lan0
                clr.w   lanteller
                rts

lan0:           tst.w   lanteller
                bne.s   lan1
                lea     languagecolors,a0
                bsr     transformcolors0
                clr.w   newint          ; kleuren faden aan
                move.w  #1,lanteller
                move.w  taalkeuze,lansel

                moveq   #cm2_save_song,d0
                bsr     sound_handler

                move.w  taalkeuze,d1
                move.w  d1,riedeltje
                moveq   #cm2_play_song,d0
                bsr     sound_handler
                rts

lan1:           move.w  taalkeuze,d1
                cmp.w   riedeltje,d1
                beq.s   no_riedel
                move.w  d1,riedeltje
                moveq   #cm2_play_song,d0
                bsr     sound_handler
no_riedel:
                cmpi.w  #13,lanteller
                bge.s   lnop
                bsr     printflags
lnop:           move.w  lanteller,d0
                cmp.w   #7,d0
                beq.s   lanselect
                addq.w  #1,d0
                cmp.w   #15,d0
                beq.s   lan_end
                move.w  d0,lanteller
                cmp.w   #13,d0
                blt.s   lnot
                move.w  #3999,d1
                moveq   #0,d2
                movea.l screen,a0
lclr:           move.l  d2,(a0)+
                move.l  d2,(a0)+
                dbra    d1,lclr
lnot:           rts

lan_end:        move.w  #beginmode,gamestate

                moveq   #cm2_restore_song,d0
                bsr     sound_handler
                moveq   #4,d1
                moveq   #cm2_fade_in_song,d0
                bsr     sound_handler
                rts

lanselect:      moveq   #0,d0
                move.b  joy0,d0
                bne.s   llan0
                move.b  joy1,d0
                bne.s   llan0
                move.b  joykey,d0
llan0:          clr.b   joy0
                clr.b   joy1
                clr.b   joykey
                btst    #7,d0
                beq.s   llnot
                move.w  lansel,d0
                cmp.w   taalkeuze,d0
                beq.s   lkill
                move.w  d0,taalkeuze
                rts

lkill:          move.w  #7*32,newint    ;kleuren uit
                move.w  #8,lanteller
                rts

llnot:          move.w  lansel,d1
                move.w  d1,d2
                add.w   d2,d2
                add.w   d2,d2
                movea.l ljump(pc,d2.w),a0
                jmp     (a0)

ljump:        dc.l llan1,llan2,llan3,llan4,llan5

llan1:          cmp.w   #jright,d0
                bne.s   llan1a
                moveq   #eng,d1
llan1a:         cmp.w   #jdown,d0
                bne.s   llan1b
                moveq   #fra,d1
llan1b:         cmp.w   #jdown+jright,d0
                bne     llane
                moveq   #dui,d1
                bra     llane

llan2:          cmp.w   #jleft,d0
                bne.s   llan2a
                moveq   #ned,d1
llan2a:         cmp.w   #jdown,d0
                bne.s   llan2b
                moveq   #dui,d1
llan2b:         cmp.w   #jleft+jdown,d0
                bne     llane
                moveq   #fra,d1
                bra     llane

llan3:          cmp.w   #jup,d0
                bne.s   llan3a
                moveq   #ned,d1
llan3a:         cmp.w   #jup+jright,d0
                bne.s   llan3b
                moveq   #eng,d1
llan3b:         cmp.w   #jright,d0
                bne.s   llan3c
                moveq   #dui,d1
llan3c:         cmp.w   #jright+jdown,d0
                bne.s   llan3d
                moveq   #jiv,d1
                move.w  #dui,tempjiv
llan3d:         cmp.w   #jdown,d0
                bne.s   llane
                move.w  #dui,tempjiv
                moveq   #jiv,d1
                bra.s   llane

llan4:          cmp.w   #jup,d0
                bne.s   llan4a
                moveq   #eng,d1
llan4a:         cmp.w   #jup+jleft,d0
                bne.s   llan4b
                moveq   #ned,d1
llan4b:         cmp.w   #jleft,d0
                bne.s   llan4c
                moveq   #fra,d1
llan4c:         cmp.w   #jleft+jdown,d0
                bne.s   llan4d
                moveq   #jiv,d1
                move.w  #fra,tempjiv
llan4d:         cmp.w   #jdown,d0
                bne.s   llane
                moveq   #jiv,d1
                move.w  #fra,tempjiv
                bra.s   llane

llan5:          cmp.w   #jup+jleft,d0
                bne.s   llan5a
                moveq   #fra,d1
llan5a:         cmp.w   #jup+jright,d0
                bne.s   llan5b
                moveq   #dui,d1
llan5b:         cmp.w   #jup,d0
                bne.s   llane
                move.w  tempjiv,d1

llane:          move.w  d1,lansel
                rts

printflags:     bsr     printgreenback

                lea     flags,a0
                lea     flagsmask,a1
                movea.l screen,a2
                lea     160*20+5*8(a2),a2
                lea     flaghilite,a3
                tst.w   taalkeuze
                beq.s   .ned
                lea     flags+30*40,a3
.ned:           lea     flagblock,a4
                tst.w   lansel
                bne.s   .ned1
                lea     flagblock+120,a4
.ned1:          bsr     placeflag

                lea     flags+1800,a0
                lea     flagsmask+900,a1
                movea.l screen,a2
                lea     160*20+11*8(a2),a2
                lea     flaghilite+1*40*9,a3
                cmpi.w  #eng,taalkeuze
                beq.s   .eng
                lea     flags+1800+40*30,a3
.eng:           lea     flagblock,a4
                cmpi.w  #eng,lansel
                bne.s   .eng1
                lea     flagblock+120,a4
.eng1:          bsr     placeflag

                lea     flags+2*1800,a0
                lea     flagsmask+2*900,a1
                movea.l screen,a2
                lea     160*75+4*8(a2),a2
                lea     flaghilite+2*40*9,a3
                cmpi.w  #fra,taalkeuze
                beq.s   .fra
                lea     flags+2*1800+40*30,a3
.fra:           lea     flagblock,a4
                cmpi.w  #fra,lansel
                bne.s   .fra1
                lea     flagblock+120,a4
.fra1:          bsr     placeflag

                lea     flags+3*1800,a0
                lea     flagsmask+3*900,a1
                movea.l screen,a2
                lea     160*75+12*8(a2),a2
                lea     flaghilite+3*40*9,a3
                cmpi.w  #dui,taalkeuze
                beq.s   .dui
                lea     flags+3*1800+40*30,a3
.dui:           lea     flagblock,a4
                cmpi.w  #dui,lansel
                bne.s   .dui1
                lea     flagblock+120,a4
.dui1:          bsr     placeflag

                lea     flags+4*1800,a0
                lea     flagsmask+4*900,a1
                movea.l screen,a2
                lea     160*130+8*8(a2),a2
                lea     flaghilite+4*40*9,a3
                cmpi.w  #jiv,taalkeuze
                beq.s   .jiv
                lea     flags+4*1800+40*30,a3
.jiv:           lea     flagblock,a4
                cmpi.w  #jiv,lansel
                bne.s   .jiv1
                lea     flagblock+120,a4
.jiv1:          bsr     placeflag

                rts

placeflag:      moveq   #4,d0
p_loop:         move.l  (a2),d1
                and.l   (a1),d1
                or.l    (a0)+,d1
                move.l  d1,(a2)+
                move.l  (a2),d1
                and.l   (a1)+,d1
                or.l    (a0)+,d1
                move.l  d1,(a2)+
                dbra    d0,p_loop
                lea     160-10*4(a2),a2

                moveq   #4,d0
p_loop1:        move.l  (a2),d1
                and.l   (a1),d1
                or.l    (a0)+,d1
                or.l    (a4)+,d1        ; blok om vlag
                move.l  d1,(a2)+
                move.l  (a2),d1
                and.l   (a1)+,d1
                or.l    (a0)+,d1
                or.l    (a4)+,d1
                move.l  d1,(a2)+
                dbra    d0,p_loop1
                lea     160-10*4(a2),a2

                moveq   #21,d0          ;27
pfa:            movea.l a4,a5
              rept 5
                move.l  (a2),d1
                and.l   (a1),d1
                or.l    (a0)+,d1
                or.l    (a5)+,d1
                move.l  d1,(a2)+
                move.l  (a2),d1
                and.l   (a1)+,d1
                or.l    (a0)+,d1
                or.l    (a5)+,d1
                move.l  d1,(a2)+
              endr
                lea     160-10*4(a2),a2
                dbra    d0,pfa

                moveq   #4,d0
p_loopa:        move.l  (a2),d1
                and.l   (a1),d1
                or.l    (a0)+,d1
                or.l    (a5)+,d1
                move.l  d1,(a2)+
                move.l  (a2),d1
                and.l   (a1)+,d1
                or.l    (a0)+,d1
                or.l    (a5)+,d1
                move.l  d1,(a2)+
                dbra    d0,p_loopa
                lea     160-10*4(a2),a2

                moveq   #4,d0
pfb:          rept 5
                move.l  (a2),d1
                and.l   (a1),d1
                or.l    (a0)+,d1
                move.l  d1,(a2)+
                move.l  (a2),d1
                and.l   (a1)+,d1
                or.l    (a0)+,d1
                move.l  d1,(a2)+
              endr
                lea     160-10*4(a2),a2
                dbra    d0,pfb

                moveq   #8,d0
pfc:          rept 5
                move.l  (a2),d1
                and.l   (a1),d1
                or.l    (a3)+,d1
                move.l  d1,(a2)+
                move.l  (a2),d1
                and.l   (a1)+,d1
                or.l    (a3)+,d1
                move.l  d1,(a2)+
              endr
                lea     160-10*4(a2),a2
                dbra    d0,pfc

                lea     40*9(a0),a0

                moveq   #5,d0
pfd:          rept 5
                move.l  (a2),d1
                and.l   (a1),d1
                or.l    (a0)+,d1
                move.l  d1,(a2)+
                move.l  (a2),d1
                and.l   (a1)+,d1
                or.l    (a0)+,d1
                move.l  d1,(a2)+
              endr
                lea     160-10*4(a2),a2
                dbra    d0,pfd

                rts

printgreenback: lea     flagback,a0
                movea.l screen,a1
                lea     24(a1),a1
                moveq   #8,d0
pf0:            movem.l (a0)+,d1-d7/a2-a6
                movem.l d1-d7/a2-a6,(a1)
                movem.l (a0)+,d1-d7/a2-a6
                movem.l d1-d7/a2-a6,12*4(a1)
                movem.l (a0)+,d1-d4
                movem.l d1-d4,24*4(a1)
                lea     160(a1),a1
                dbra    d0,pf0

                move.w  #181,d0
                movea.l a0,a6
pf1:            movea.l a6,a0
                movem.l (a0)+,d1-d7/a2-a5
                movem.l d1-d7/a2-a5,(a1)
                movem.l (a0)+,d1-d7/a2-a5
                movem.l d1-d7/a2-a5,11*4(a1)
                movem.l (a0)+,d1-d6
                movem.l d1-d6,22*4(a1)
                lea     160(a1),a1
                dbra    d0,pf1

                moveq   #8,d0
pf2:            movem.l (a0)+,d1-d7/a2-a6
                movem.l d1-d7/a2-a6,(a1)
                movem.l (a0)+,d1-d7/a2-a6
                movem.l d1-d7/a2-a6,12*4(a1)
                movem.l (a0)+,d1-d4
                movem.l d1-d4,24*4(a1)
                lea     160(a1),a1
                dbra    d0,pf2
                rts

              endpart
              >PART 'Terug naar hoofdmenu'

backtomainmenu: cmpi.w  #btmm,gamestate
                beq.s   b_yes
                rts

b_yes:          move.w  #7*32,newint
                subq.w  #1,btmmteller
                bmi.s   b_ok
                cmpi.w  #1,btmmteller
                bne.s   ba_not
                clr.w   newx
ba_not:         rts
b_ok:           move.w  #beginmode,gamestate

                cmpi.w  #6,new_song
                beq     not_6
                moveq   #4,d1
                moveq   #cm2_fade_out_song,d0
                bsr     sound_handler
                move.w  #6,new_song
                sf      startmusinactive
not_6:          rts

              endpart
              >PART 'Kleur intensiteits berekening'
transformcolors0:
                moveq   #7,d0
                lea     bsscolors,a1
                movea.l a1,a2
t_loop0:        move.l  (a0)+,(a1)+
                dbra    d0,t_loop0

                movea.l a2,a1
                lea     32(a1),a1       ; loopt 1 seq voor
                moveq   #16*7-1,d0

t_loop1:        move.w  (a2)+,d1
                move.w  d1,d2
                move.w  d1,d3
                and.w   #$0700,d1
                beq.s   t_not0
                sub.w   #$0100,d1
t_not0:         and.w   #$0070,d2
                beq.s   t_not1
                sub.w   #$0010,d2
t_not1:         and.w   #$0007,d3
                beq.s   t_not2
                subq.w  #$01,d3
t_not2:         or.w    d2,d1
                or.w    d3,d1
                move.w  d1,(a1)+
                dbra    d0,t_loop1
                rts

              endpart
              >PART 'Saven j/n ?'       ; **Z**

; aanpassingen -> text veranderd !

stopit1:        cmpi.w  #stopit,gamestate
                beq.s   s_yes
                clr.w   saveerror
                rts

s_yes:          cmpi.w  #1,saveerror
                beq     print_error1
                cmpi.w  #2,saveerror
                beq     print_error2
                cmpi.w  #3,saveerror
                beq     print_error3
                tst.w   savedata
                beq     s_rtx
                move.w  #64,newx

                bsr     cls_save
                lea     saveittaal(pc),a1
                bsr     printie1
                lea     replytaal(pc),a1
                bsr     printie2

                move.w  taalkeuze(pc),d1
                moveq   #0,d0
                move.b  key,d0
                movea.l keyboardtabelptr,a0
                bmi.s   s_rt
                move.b  0(a0,d0.w),d0
                cmp.b   saveyes(pc,d1.w),d0
                bne.s   s_next0
                bsr     savedat
                tst.l   d0
                bpl.s   write_ok
                cmp.l   #-1,d0
                beq.s   wrongdisk
                cmp.l   #-4,d0
                beq.s   writeprot
                bra.s   write_error

saveyes:      dc.b 'j','y','o','j','y'
              even

s_next0:        cmp.b   #'n',d0
                bne.s   s_next1
                move.w  #2,exitflag     ; 2=niet saven
s_next1:        cmp.b   #1,d0
                bne.s   s_rt
s_rtx:          move.w  #2,exitflag     ; 2=niet saven
s_rt:           rts

write_ok:       move.w  #1,exitflag     ; 1=wel saven
                rts

wrongdisk:      move.w  #3,saveerror
                rts
writeprot:      move.w  #2,saveerror
                rts
write_error:    move.w  #1,saveerror
                rts

print_error1:   lea     error_text1,a1
                bra     print_error
print_error2:   lea     error_text2,a1
                bra     print_error
print_error3:   lea     error_text3,a1

print_error:    move.w  #64,newx
                bsr     cls_save
                bsr     printie1x
                btst    #7,joy0
                bne     return_e
                btst    #7,joy1
                bne     return_e
                btst    #7,joykey
                bne     return_e
                rts
return_e:       clr.w   saveerror
                rts

cls_save:       movea.l screen,a0
                move.w  #32000/8-1,d0
clspe:          clr.l   (a0)+
                clr.l   (a0)+
                dbra    d0,clspe
                rts

printie1:       move.w  taalkeuze(pc),d0
                add.w   d0,d0
                adda.w  d0,a1
                add.w   d0,d0
                adda.w  d0,a1
printie1x:      movea.l (a1)+,a0
                move.w  (a1),d0
                lea     160*100.w,a1
                bsr     print
                rts

printie2:       move.w  taalkeuze(pc),d0
                add.w   d0,d0
                adda.w  d0,a1
                add.w   d0,d0
                adda.w  d0,a1
                movea.l (a1)+,a0
                move.w  (a1),d0
                lea     160*120.w,a1
                bsr     print
                rts

saveittaal:   dc.l savened
              dc.w 11
              dc.l saveeng
              dc.w 12
              dc.l savefra
              dc.w 13
              dc.l savedui
              dc.w 14
              dc.l savejiv
              dc.w 16

error_text1:  dc.l error_1_text
              dc.w 10
error_text2:  dc.l error_2_text
              dc.w 19
error_text3:  dc.l error_3_text
              dc.w 12

replytaal:    dc.l replyned
              dc.w 9
              dc.l replyeng
              dc.w 9
              dc.l replyfra
              dc.w 9
              dc.l replydui
              dc.w 11
              dc.l replyjiv
              dc.w 9

*                  (O) OU (N)
replyfra:     dc.b 37,24,38,-1,24,30,-1,37,23,38
*                  (J) OF (N)
replyned:     dc.b 37,19,38,-1,24,15,-1,37,23,38
*                  (Y) OR (N)
replyeng:     dc.b 37,34,38,-1,24,27,-1,37,23,38
*                  (J) ODER (N)
replydui:     dc.b 37,19,38,-1,24,13,14,27,-1,37,23,38
*                  (Y) OR (N)
replyjiv:     dc.b 37,34,38,-1,24,27,-1,37,23,38

*                  CONSERVEZ DATA
savefra:      dc.b 12,24,23,28,14,27,31,14,35,-1,13,10,29,10
*                  DATEI SPEICHERN
savedui:      dc.b 13,10,29,14,18,-1,28,25,14,18,12,17,14,27,23
*                  DATA BEWAREN
savened:      dc.b 13,10,29,10,-1,11,14,32,10,27,14,23
*                  SAVE NEW DATA
saveeng:      dc.b 28,10,31,14,-1,23,14,32,-1,13,10,29,10
*                  DUMP SHIT ON DISK
savejiv:      dc.b 13,30,22,25,-1,28,17,18,29,-1,24,23,-1,13,18,28,20

*                  WRITE ERROR
error_1_text: dc.b 32,27,18,29,14,-1,14,27,27,24,27
*                  DISK WRITE PROTECTED
error_2_text: dc.b 13,18,28,20,-1,32,27,18,29,14,-1,25,27,24,29,14,12,29,14,13
*                  INSERT DISK B
error_3_text: dc.b 18,23,28,14,27,29,-1,13,18,28,20,-1,11
              even

saveerror:    ds.w 1

              endpart
              >PART 'Data laden en saven'
loaddat:        jsr     load_cake
                tst.l   d0
                bmi     l_nogood
                bsr     sleutel
                bsr     checksumcheck
                cmp.w   buffer,d2
                bne.s   l_nogood
                cmp.w   buffer+2,d3
                bne.s   l_nogood
                move.w  buffer+10,taalkeuze ; values terugzetten
                move.w  buffer+12,player1input
                move.w  buffer+14,player2input
                move.w  buffer+16,realmusicoo
                moveq   #4,d0
                lea     hiscores,a0
                lea     buffer+35,a1
l_loop1:        moveq   #19,d1
l_loop0:        move.b  (a1)+,(a0)+
                dbra    d1,l_loop0
                lea     13(a1),a1
                dbra    d0,l_loop1
l_nogood:       rts

savedat:        move.w  #255,d7         ; random data in buffer
                lea     buffer,a6
ss_loop:        bsr     nextrandom
                bsr     getrandom
                move.b  d1,0(a6,d7.w)
                dbra    d7,ss_loop
                move.w  taalkeuze,buffer+10 ; values saven
                move.w  player1input,buffer+12
                move.w  player2input,buffer+14
                move.w  realmusicoo,buffer+16
                moveq   #4,d0
                lea     hiscores,a0
                lea     buffer+35,a1
xloop1:         moveq   #19,d1
xloop0:         move.b  (a0)+,(a1)+
                dbra    d1,xloop0
                lea     13(a1),a1
                dbra    d0,xloop1
                bsr     checksumcheck
                move.w  d2,buffer
                move.w  d3,buffer+2
                bsr     sleutel
                jsr     save_cake
                rts

checksumcheck:  lea     buffer+4,a6     ; Bereken checksum
                lea     256-4(a6),a5
                moveq   #1,d0
                moveq   #0,d2
                moveq   #0,d3
                move.w  #251,d7

c_loop1:        moveq   #0,d1
                move.b  (a6)+,d1
                mulu    d0,d1
                add.w   d1,d2

                moveq   #0,d1
                move.b  -(a5),d1
                mulu    d0,d1
                add.w   d1,d3

                addq.w  #1,d0
                dbra    d7,c_loop1
                rts

sleutel:        lea     buffer,a6
                move.w  #255,d0
                moveq   #23,d1          ; eor pointer 1
                moveq   #24,d2          ; eor pointer 2
                moveq   #99,d3          ; eor value 1
                moveq   #42,d4          ; eor value 2

c_loop2:        eor.b   d3,0(a6,d1.w)
                eor.b   d4,0(a6,d2.w)
                addq.w  #7,d1
                add.w   #11,d2
                addq.w  #3,d3
                add.w   #17,d4
                and.w   #$00ff,d1
                and.w   #$00ff,d2
                dbra    d0,c_loop2
                rts

              endpart
              >PART 'Muziek/SFX aan/uit'

muselect:       cmpi.w  #musickeysmenu,gamestate
                beq.s   myes
                clr.w   musteller
                rts

myes:           lea     muskeysicon,a0
                movea.l screen,a1
                lea     16(a1),a1
                moveq   #94,d0
mloop:        rept 6
                move.l  (a0)+,(a1)
                addq.l  #8,a1
              endr
                lea     160-48(a1),a1
                dbra    d0,mloop

                movea.l screen,a1
                lea     12*8(a1),a1
                moveq   #94,d0
mloop1:       rept 6
                move.l  (a0)+,(a1)
                addq.l  #8,a1
              endr
                lea     160-48(a1),a1
                dbra    d0,mloop1

                movea.l screen,a1
                lea     105*160+8*8(a1),a1
                moveq   #94,d0
mloop2:       rept 6
                move.l  (a0)+,(a1)
                addq.l  #8,a1
              endr
                lea     160-48(a1),a1
                dbra    d0,mloop2

                movea.l screen,a0
                lea     160*60+7*8(a0),a0
                lea     muskeysvlag,a1
                lea     muskeysvlagmsk,a2
                tst.w   mussel
                bne.s   bnot1
                lea     288(a2),a2
bnot1:          bsr     bplaceicon

                movea.l screen,a0
                lea     160*60+11*8(a0),a0
                lea     muskeysvlag+832,a1
                lea     muskeysvlagmsk+96,a2
                cmpi.w  #1,mussel
                bne.s   bnot2
                lea     288(a2),a2
bnot2:          bsr     bplaceicon

                movea.l screen,a0
                lea     160*116+9*8(a0),a0
                lea     muskeysvlag+832*2,a1
                lea     muskeysvlagmsk+192,a2
                cmpi.w  #2,mussel
                bne.s   bnot3
                lea     288(a2),a2
bnot3:          bsr     bplaceicon

                tst.w   musteller
                bne.s   musmenu_cn0
                lea     begincolors,a0
                bsr     transformcolors0
                move.w  #1,musteller
                clr.w   newint
                cmpi.w  #2,mussel
                bne.s   mussel_ok
                clr.w   mussel
mussel_ok:      rts

musmenu_cn0:           cmpi.w  #8,musteller
                beq.s   musmenu_cn2
                addq.w  #1,musteller
                cmpi.w  #15,musteller
                bne.s   musmenu_cn1
                cmpi.w  #2,mussel
                beq     back2
                cmpi.w  #1,mussel
                bne     sksk
                move.w  #musiconoffmenu,gamestate
                rts
back2:          move.w  #beginmode,gamestate
musmenu_cn1:           rts

sksk:           move.w  #input_select,gamestate
                rts

musmenu_cn2:           btst    #7,joy0
                bne.s   selectmusoo
                btst    #7,joy1
                bne.s   selectmusoo
                btst    #7,joykey
                beq.s   musooct

selectmusoo:    clr.b   joy0
                clr.b   joy1
                clr.b   joykey
                move.w  #9,musteller
                move.w  #7*32,newint
                rts

musooct:        move.b  joy0,d0
                bne.s   bx
                move.b  joy1,d0
                bne.s   bx
                move.b  joykey,d0
                bne.s   bx
                rts

bx:             tst.w   mussel
                beq.s   choosecontrols
                cmpi.w  #1,mussel
                beq.s   muselect2
exitm:          cmp.b   #jup+jleft,d0
                bne.s   .ex0
                clr.w   mussel
.ex0:           cmp.b   #jup+jright,d0
                bne.s   .ex1
                move.w  #1,mussel
.ex1:           clr.b   joy0
                clr.b   joy1
                clr.b   joykey
                rts

choosecontrols: cmp.b   #jdown,d0
                beq.s   .cc0
                cmp.b   #jdown+jright,d0
                bne.s   .cc1
.cc0:           move.w  #2,mussel
.cc1:           cmp.b   #jright,d0
                bne.s   .ccx
                move.w  #1,mussel
.ccx:           clr.b   joy0
                clr.b   joy1
                clr.b   joykey
                rts

muselect2:      cmp.b   #jdown,d0
                beq.s   .ms0
                cmp.b   #jdown+jleft,d0
                bne.s   .ms1
.ms0:           move.w  #2,mussel
.ms1:           cmp.b   #jleft,d0
                bne.s   .msx
                clr.w   mussel
.msx:           clr.b   joy0
                clr.b   joy1
                clr.b   joykey
                rts

musteller:    ds.w 1

              endpart
              >PART 'Music On/Off'
musonoff:       cmpi.w  #musiconoffmenu,gamestate
                beq.s   musonoff1
                clr.w   musoteller
                rts

start_topx    equ 0
fx_icon0      equ start_topx+14*8*10
fx_icon1      equ fx_icon0+4*8*29
fx_icon0_hi   equ fx_icon1+4*8*29
fx_icon1_hi   equ fx_icon0_hi+4*16*2

musonoff1:      tst.w   musoteller
                bne.s   musonoff2
                lea     musonoffcolors,a0
                bsr     transformcolors0
                clr.w   newint          ; kleuren faden aan
                move.w  #1,musoteller
                move.w  realmusicoo,musicoo
                movea.l screenx,a0
                move.w  #3999,d0
                moveq   #0,d1
mus_cls:        move.l  d1,(a0)+
                move.l  d1,(a0)+
                move.l  d1,(a0)+
                move.l  d1,(a0)+
                dbra    d0,mus_cls
                rts

musonoff2:      cmpi.w  #13,musoteller
                bge.s   mus_nop
                bsr     musonofficons
mus_nop:        move.w  musoteller,d0
                cmp.w   #7,d0
                beq     musonoffselect
                addq.w  #1,d0
                cmp.w   #15,d0
                beq.s   musonoff_end    ;-)
                move.w  d0,musoteller
                cmp.w   #13,d0
                blt.s   mus_not
                movea.l screen,a0
                move.w  #7999,d0
                moveq   #0,d1
mus_clr:        move.l  d1,(a0)+
                dbra    d0,mus_clr
mus_not:        rts

musonoff_end:   move.w  #musickeysmenu,gamestate
                move.w  musicoo,d0
                cmp.w   realmusicoo,d0
                beq.s   nochange_mus
                move.w  #-1,savedata
nochange_mus:   move.w  d0,realmusicoo
                rts

musonoffselect: btst    #7,joy0
                bne.s   musonofffinish
                btst    #7,joy1
                bne.s   musonofffinish
                btst    #7,joykey
                bne.s   musonofffinish
                move.b  joy0,d0
                bne.s   check_musooselect
                move.b  joy1,d0
                bne     check_musooselect
                move.b  joykey,d0
                bne     check_musooselect
                rts

check_musooselect:
                cmp.b   #jright,d0
                bne.s   check_not_right
                clr.w   musicoo
check_not_right:cmp.b   #jleft,d0
                bne.s   check_not_left
                move.w  #1,musicoo
check_not_left: clr.b   joy0
                clr.b   joy1
                clr.b   joykey
                rts

musonofffinish: clr.b   joy0
                clr.b   joy1
                clr.b   joykey
                addq.w  #1,musoteller
                move.w  #7*32,newint
                rts

musonofficons:  lea     mus_fx+start_topx,a0
                movea.l screen,a1
                lea     66*160+3*8(a1),a1
                moveq   #7-1,d1
muslp2:         moveq   #14-1,d0
muslp1:         move.l  (a0)+,(a1)+
                move.l  (a0)+,(a1)+
                dbra    d0,muslp1
                lea     160-8*14(a1),a1
                dbra    d1,muslp2
                moveq   #50-1,d1
muslp4:         moveq   #14-1,d0
                movea.l a0,a2
muslp3:         move.l  (a2)+,(a1)+
                move.l  (a2)+,(a1)+
                dbra    d0,muslp3
                lea     160-8*14(a1),a1
                dbra    d1,muslp4
                moveq   #8-1,d1
muslp6:         moveq   #14-1,d0
muslp5:         move.l  (a0)+,(a1)+
                move.l  (a0)+,(a1)+
                dbra    d0,muslp5
                lea     160-8*14(a1),a1
                lea     -14*8*2(a0),a0
                dbra    d1,muslp6

                movea.l screen,a0
                lea     84*160+5*8(a0),a0
                lea     mus_fx+fx_icon0,a1
                bsr     placemusicon
                movea.l screen,a0
                lea     84*160+11*8(a0),a0
                lea     mus_fx+fx_icon1,a1
                bsr     placemusicon

                tst.w   musicoo
                beq     icon0_ok
                movea.l screen,a0
                lea     85*160+5*8(a0),a0
                lea     mus_fx+fx_icon0_hi,a1
                bsr     placemusiconmsk
                bra     skip_icon1
icon0_ok:       movea.l screen,a0
                lea     85*160+11*8(a0),a0
                lea     mus_fx+fx_icon1_hi,a1
                bsr     placemusiconmsk
skip_icon1:
                rts

placemusicon:   moveq   #29-1,d1
muslp8:         moveq   #4-1,d0
muslp7:         move.l  (a1)+,(a0)+
                move.l  (a1)+,(a0)+
                dbra    d0,muslp7
                lea     160-4*8(a0),a0
                dbra    d1,muslp8
                rts

placemusiconmsk:
                moveq   #8-1,d1
muslp9:         move.l  (a0),d0
                and.l   (a1)+,d0
                or.l    (a1)+,d0
                move.l  d0,(a0)+
                dbra    d1,muslp9

                lea     -4*8+160(a0),a0

                moveq   #22-1,d1
muslp12:        moveq   #8-1,d2
                movea.l a1,a2
muslp11:        move.l  (a0),d0
                and.l   (a2)+,d0
                or.l    (a2)+,d0
                move.l  d0,(a0)+
                dbra    d2,muslp11
                lea     -4*8+160(a0),a0
                dbra    d1,muslp12

                lea     -4*16(a1),a1

                moveq   #8-1,d1
muslp10:        move.l  (a0),d0
                and.l   (a1)+,d0
                or.l    (a1)+,d0
                move.l  d0,(a0)+
                dbra    d1,muslp10
                rts

musoteller:   ds.w 1

              endpart
              >PART 'Input Selection'
inputsel:       cmpi.w  #input_select,gamestate
                beq.s   input1
                clr.w   inputteller
                rts

input1:         tst.w   inputteller
                bne.s   input2
                lea     input_colors,a0
                bsr     transformcolors0
                clr.w   newint          ; kleuren faden aan
                move.w  #1,inputteller
                clr.w   which_player

                lea     input_sel1,a0
                lea     joy_conv,a1
                move.w  player1input,d0
                move.w  player2input,d1
                add.w   d0,d0
                add.w   d1,d1
                move.w  0(a1,d0.w),(a0)
                move.w  0(a1,d1.w),2(a0)

                movea.l screenx,a0
                move.w  #3999,d0
                moveq   #0,d1
input_cls:      move.l  d1,(a0)+
                move.l  d1,(a0)+
                move.l  d1,(a0)+
                move.l  d1,(a0)+
                dbra    d0,input_cls
                rts

input2:         cmpi.w  #13,inputteller
                bge.s   input_nop
                bsr     inputicons
input_nop:      move.w  inputteller,d0
                cmp.w   #7,d0
                beq     inputselect
                addq.w  #1,d0
                cmp.w   #15,d0
                beq.s   input_end       ;-)
                move.w  d0,inputteller
                cmp.w   #13,d0
                blt.s   input_not
                movea.l screen,a0
                move.w  #7999,d0
                moveq   #0,d1
input_clr:      move.l  d1,(a0)+
                dbra    d0,input_clr
input_not:      rts

input_end:      move.w  #musickeysmenu,gamestate
                rts

inputselect:    btst    #7,joy0
                bne     inputfinish
                btst    #7,joy1
                bne     inputfinish
                btst    #7,joykey
                bne     inputfinish
                move.b  joy0,d0
                bne.s   check_inputselect
                move.b  joy1,d0
                bne     check_inputselect
                move.b  joykey,d0
                bne     check_inputselect
                rts

check_inputselect:
                tst.w   which_player
                bne.s   check_input2

                lea     input_sel1,a0
                cmp.b   #jleft,d0
                bne.s   check_ileft1
                tst.w   (a0)
                beq.s   no_i
                subq.w  #1,(a0)
                bra     no_i
check_ileft1:   cmp.b   #jright,d0
                bne.s   no_i
                cmpi.w  #2,(a0)
                beq.s   no_i
                addq.w  #1,(a0)

no_i:           clr.b   joy0
                clr.b   joy1
                clr.b   joykey
                rts

check_input2:   lea     input_sel2,a0
                lea     input_sel1,a1
                cmp.b   #jleft,d0
                bne.s   check_iright2
                move.w  (a0),d0
                beq.s   no_i
                subq.w  #1,d0
                cmp.w   (a1),d0
                bne.s   do_ileft2
                tst.w   d0
                beq.s   no_i
                subq.w  #1,d0
do_ileft2:      move.w  d0,(a0)
                bra     no_i

check_iright2:  cmp.b   #jright,d0
                bne.s   no_i
                move.w  (a0),d0
                cmp.w   #2,d0
                beq.s   no_i
                addq.w  #1,d0
                cmp.w   (a1),d0
                bne.s   do_iright2
                cmp.w   #2,d0
                beq.s   no_i
                addq.w  #1,d0
do_iright2:     move.w  d0,(a0)
                bra     no_i


inputfinish:    clr.b   joy0
                clr.b   joy1
                clr.b   joykey

                tst.w   which_player
                beq.s   next_player

                lea     input_sel1,a0
                lea     joy_conv,a1
                move.w  (a0),d0
                move.w  2(a0),d1
                add.w   d0,d0
                add.w   d1,d1
                move.w  0(a1,d0.w),d0
                move.w  0(a1,d1.w),d1

                cmp.w   player1input,d0
                bne.s   changep1
                cmp.w   player2input,d1
                beq.s   nochangep1
changep1:       move.w  #-1,savedata
nochangep1:     move.w  d0,player1input
                move.w  d1,player2input

                addq.w  #1,inputteller
                move.w  #7*32,newint
                rts

next_player:    addq.w  #1,which_player
                lea     input_sel1,a0
                move.w  (a0),d0
                cmp.w   2(a0),d0
                bne.s   input_ok
                clr.w   2(a0)
                cmp.w   2(a0),d0
                bne.s   input_ok
                addq.w  #1,2(a0)
input_ok:       rts

inputicons:     movea.l screen,a0
                lea     40*160+4*8(a0),a0
                lea     input_data,a1
                move.w  #119-1,d0
ii2:            move.w  #12-1,d1
ii1:            move.l  (a1)+,(a0)+
                move.l  (a1)+,(a0)+
                dbra    d1,ii1
                lea     160-12*8(a0),a0
                dbra    d0,ii2

                movea.l screen,a0
                lea     67*160(a0),a0
                lea     input_offsets,a1
                move.w  input_sel1,d0
                lsl.w   #3,d0
                adda.l  0(a1,d0.w),a0
                movea.l 4(a1,d0.w),a1
                bsr     highlite_keys

                movea.l screen,a0
                lea     123*160(a0),a0
                lea     input_offsets,a1
                move.w  input_sel2,d0
                lsl.w   #3,d0
                adda.l  0(a1,d0.w),a0
                movea.l 4(a1,d0.w),a1
                bsr     highlite_keys

                rts

highlite_keys:  moveq   #8-1,d1
inputlp9:       move.l  (a0),d0
                and.l   (a1)+,d0
                or.l    (a1)+,d0
                move.l  d0,(a0)+
                dbra    d1,inputlp9
                lea     -4*8+160(a0),a0
                moveq   #22-1,d1
inputlp12:      moveq   #8-1,d2
                movea.l a1,a2
inputlp11:      move.l  (a0),d0
                and.l   (a2)+,d0
                or.l    (a2)+,d0
                move.l  d0,(a0)+
                dbra    d2,inputlp11
                lea     -4*8+160(a0),a0
                dbra    d1,inputlp12
                lea     -4*16(a1),a1
                moveq   #8-1,d1
inputlp10:      move.l  (a0),d0
                and.l   (a1)+,d0
                or.l    (a1)+,d0
                move.l  d0,(a0)+
                dbra    d1,inputlp10
                rts

input_offsets:dc.l 5*8,input_data+12*8*119+4*0
              dc.l 8*8,input_data+12*8*119+4*32
              dc.l 12*8,input_data+12*8*119+4*64

joy_conv:     dc.w 1,0,2

inputteller:  ds.w 1
which_player: ds.w 1
input_sel1:   ds.w 1
input_sel2:   ds.w 1

              endpart

max_x         equ 320
max_y         equ 200

draw_sprite:  >PART
* in:  d0.w = x-co in pixels
*      d1.w = y-co in pixels
*      d2.w = x-size in pixels (op 16 pixel boundaries !!!)
*      d3.w = y-size in pixels
*      a0.l = screen adr
*      a1.l = sprite adr


                movem.l d0-a6,-(sp)

                cmp.w   #max_x,d0       ;total x clip left
                bge     no_draw
                move.w  d0,d4           ;total x clip right
                add.w   d2,d4
                bmi     no_draw

                tst.w   d0
                bmi     clip_left

                move.w  d0,d4
                add.w   d2,d4
                cmp.w   #max_x+16,d4
                bge     clip_right

* normal routine

                move.w  d0,d4
                and.w   #$fff0,d4
                lsr.w   #1,d4
                lea     0(a0,d4.w),a0
                and.w   #$000f,d0

                lsl.w   #5,d1
                adda.w  d1,a0
                add.w   d1,d1
                add.w   d1,d1
                adda.w  d1,a0

                move.w  #160,d4
                lsr.w   #1,d2
                sub.w   d2,d4
                move.w  d4,mod1+2
                clr.w   mod2+2
                lsr.w   #3,d2
                subq.w  #1,d2
                subq.w  #1,d3

                move.w  d2,d7           ;x ctr in low word
                swap    d7
                move.w  d3,d7           ;y ctr in high word

                suba.l  a2,a2
                suba.l  a3,a3
                suba.l  a4,a4
                suba.l  a5,a5
                suba.l  a6,a6

y_loop:         swap    d7
                move.w  d7,d6
x_loop:         move.w  a2,d1
                move.w  a3,d2
                move.w  a4,d3
                move.w  a5,d4
                move.w  a6,d5
                swap    d1
                swap    d2
                swap    d3
                swap    d4
                swap    d5
                movem.w (a1)+,a2-a6
                move.w  a2,d1
                move.w  a3,d2
                move.w  a4,d3
                move.w  a5,d4
                move.w  a6,d5
                lsr.l   d0,d1
                lsr.l   d0,d2
                lsr.l   d0,d3
                lsr.l   d0,d4
                lsr.l   d0,d5
                not.w   d5
                and.w   d5,(a0)
                or.w    d1,(a0)+
                and.w   d5,(a0)
                or.w    d2,(a0)+
                and.w   d5,(a0)
                or.w    d3,(a0)+
                and.w   d5,(a0)
                or.w    d4,(a0)+
                dbra    d6,x_loop
                swap    d7
mod1:           lea     160(a0),a0
mod2:           lea     $1234(a1),a1
                suba.w  a2,a2
                suba.w  a3,a3
                suba.w  a4,a4
                suba.w  a5,a5
                suba.w  a6,a6
                dbra    d7,y_loop
no_draw:        movem.l (sp)+,d0-a6
                rts


clip_right:     move.w  d0,d4
                and.w   #$fff0,d4
                asr.w   #1,d4
                move.w  d4,mod1+2

                move.w  d2,d4
                lsr.w   #4,d4
                sub.w   #20,d4
                move.w  d0,d5
                asr.w   #4,d5
                add.w   d5,d4
                mulu    #10,d4
                move.w  d4,mod2+2

                move.w  d0,d4
                lsr.w   #4,d4
                move.w  #20,d2
                sub.w   d4,d2

                move.w  d0,d4
                and.w   #$fff0,d4
                lsr.w   #1,d4
                lea     0(a0,d4.w),a0
                and.w   #$000f,d0
                lsl.w   #5,d1
                adda.w  d1,a0
                add.w   d1,d1
                add.w   d1,d1
                adda.w  d1,a0

                subq.w  #1,d2
                subq.w  #1,d3
                move.w  d2,d7           ;x ctr in low word
                swap    d7
                move.w  d3,d7           ;y ctr in high word
                suba.w  a2,a2
                suba.w  a3,a3
                suba.w  a4,a4
                suba.w  a5,a5
                suba.w  a6,a6
                bra     y_loop

clip_left:      move.w  d0,d4
                sub.w   #16,d4
                add.w   d2,d4
                ble     no_draw

                move.w  d2,d4
                lsr.w   #4,d4
                move.w  d0,d5
                neg.w   d5
                subq.w  #1,d5
                lsr.w   #4,d5
                sub.w   d5,d4
                move.w  #160,d5
                lsl.w   #3,d4
                sub.w   d4,d5
                move.w  d5,mod1a+2

                move.w  d0,d4
                neg.w   d4
                subq.w  #1,d4
                lsr.w   #4,d4
                mulu    #10,d4
                move.w  d4,mod2a+2
                lea     0(a1,d4.w),a1

                move.w  d0,d4
                add.w   d2,d4
                and.w   #$000f,d4       ;shift

                move.w  d0,d5
                neg.w   d5
                subq.w  #1,d5
                lsr.w   #4,d5
                move.w  d2,d6
                lsr.w   #4,d6
                sub.w   d5,d6

                move.w  d6,d2
                move.w  d4,d0
                subq.w  #1,d2
                addi.w  #8,mod1a+2

                lsl.w   #5,d1
                adda.w  d1,a0
                add.w   d1,d1
                add.w   d1,d1
                adda.w  d1,a0

                subq.w  #1,d2
                subq.w  #1,d3
                move.w  d2,d7           ;x ctr in low word
                swap    d7
                move.w  d3,d7           ;y ctr in high word

                movem.w (a1)+,a2-a6
y_loopa:        swap    d7
                move.w  d7,d6
x_loopa:        move.w  a2,d1
                move.w  a3,d2
                move.w  a4,d3
                move.w  a5,d4
                move.w  a6,d5
                swap    d1
                swap    d2
                swap    d3
                swap    d4
                swap    d5
                movem.w (a1)+,a2-a6
                move.w  a2,d1
                move.w  a3,d2
                move.w  a4,d3
                move.w  a5,d4
                move.w  a6,d5
                lsr.l   d0,d1
                lsr.l   d0,d2
                lsr.l   d0,d3
                lsr.l   d0,d4
                lsr.l   d0,d5
                not.w   d5
                and.w   d5,(a0)
                or.w    d1,(a0)+
                and.w   d5,(a0)
                or.w    d2,(a0)+
                and.w   d5,(a0)
                or.w    d3,(a0)+
                and.w   d5,(a0)
                or.w    d4,(a0)+
                dbra    d6,x_loopa
                swap    d7
mod1a:          lea     160(a0),a0
mod2a:          lea     $1234(a1),a1
                movem.w (a1)+,a2-a6
                dbra    d7,y_loopa

                movem.l (sp)+,d0-a6
                rts
              endpart
depack:       >PART

dec_space     equ $00000080             ;MAX IS $7FFE (no odd value!)

                movem.l d0-a6,-(sp)
                cmpi.l  #"ATM5",(a0)+
                bne     not_packed
                link    a2,#-28
                move.l  (a0)+,d0
                movea.l a1,a5
                adda.l  d0,a5
                movea.l a5,a4
                lea     -$000c(a4),a4
                move.l  (a0)+,d0
                movea.l a0,a6
                adda.l  d0,a6
                moveq   #0,d0
                move.b  -(a6),d0
                move.w  d0,-2(a2)
                pea     (a5)
                move.b  -(a6),d7
                bra     take_type
decrunch:       move.w  d3,d5
take_lenght:    add.b   d7,d7
.cont_take:     dbcs    d5,take_lenght
                beq.s   .empty1
                bcc.s   .next_cod
                sub.w   d3,d5
                neg.w   d5
                bra.s   .do_copy1
.next_cod:      moveq   #3,d6
                bsr.s   get_bit2
                beq.s   .next_cod1
                bra.s   .do_copy
.next_cod1:     moveq   #7,d6
                bsr.s   get_bit2
                beq.s   .next_cod2
                add.w   #15,d5
                bra.s   .do_copy
.empty1:        move.b  -(a6),d7
                addx.b  d7,d7
                bra.s   .cont_take
.next_cod2:     moveq   #13,d6
                bsr.s   get_bit2
                add.w   #255+15,d5
.do_copy:       add.w   d3,d5
.do_copy1:      lea     decrun_table(pc),a4
                move.w  d5,d2
                bne.s   bigger
                add.b   d7,d7
                bne.s   .not_empty
                move.b  -(a6),d7
                addx.b  d7,d7
.not_empty:     bcs.s   .ho_kesako
                moveq   #1,d6
                bra.s   word
.ho_kesako:     moveq   #3,d6
                bsr.s   get_bit2
                tst.b   -28(a2)
                beq.s   .ho_kesako1
                move.b  10-28(a2,d5.w),-(a5)
                bra     tst_end
.ho_kesako1:    move.b  (a5),d0
                btst    #3,d5
                bne.s   .ho_kesako2
                bra.s   .ho_kesako3
.ho_kesako2:    add.b   #$f0,d5
.ho_kesako3:    sub.b   d5,d0
                move.b  d0,-(a5)
                bra.s   tst_end

get_bit2:       clr.w   d5
.get_bits:      add.b   d7,d7
                beq.s   .empty
.cont:          addx.w  d5,d5
                dbra    d6,.get_bits
                tst.w   d5
                rts

.empty:         move.b  -(a6),d7
                addx.b  d7,d7
                bra.s   .cont
bigger:         moveq   #2,d6
word:           bsr.s   get_bit2
contus:         move.w  d5,d4
                move.b  14(a4,d4.w),d6
                ext.w   d6
                tst.b   1-28(a2)
                bne.s   .spe_ofcod1
                addq.w  #4,d6
                bra.s   .nospe_ofcod1
.spe_ofcod1:    bsr.s   get_bit2
                move.w  d5,d1
                lsl.w   #4,d1
                moveq   #2,d6
                bsr.s   get_bit2
                cmp.b   #7,d5
                blt.s   .take_orof
                moveq   #0,d6
                bsr.s   get_bit2
                beq.s   .its_little
                moveq   #2,d6
                bsr.s   get_bit2
                add.w   d5,d5
                or.w    d1,d5
                bra.s   .spe_ofcod2
.its_little:    or.b    2-28(a2),d1
                bra.s   .spe_ofcod3
.take_orof:     or.b    3-28(a2,d5.w),d1
.spe_ofcod3:    move.w  d1,d5
                bra.s   .spe_ofcod2
.nospe_ofcod1:  bsr.s   get_bit2
.spe_ofcod2:    add.w   d4,d4
                beq.s   .first
                add.w   -2(a4,d4.w),d5
.first:         lea     1(a5,d5.w),a4
                move.b  -(a4),-(a5)
.copy_same:     move.b  -(a4),-(a5)
                dbra    d2,.copy_same
                bra.s   tst_end
make_jnk:       add.b   d7,d7
                bne.s   .dnot_empty
                move.b  -(a6),d7
                addx.b  d7,d7
.dnot_empty:    bcs.s   string
                move.b  -(a6),-(a5)
tst_end:        cmpa.l  a5,a3
                bne.s   make_jnk
                cmpa.l  a6,a0
                beq.s   work_done
take_type:      moveq   #0,d6
                bsr     get_bit2
                beq.s   .nospe_ofcod
                move.b  -(a6),d0
                lea     2-28(a2),a1
                move.b  d0,(a1)+
                moveq   #1,d1
                moveq   #6,d2
.dnext:         cmp.b   d0,d1
                bne.s   .no_off_4b
                addq.w  #2,d1
.no_off_4b:     move.b  d1,(a1)+
                addq.w  #2,d1
                dbra    d2,.dnext
                st      1-28(a2)
                bra.s   .spe_ofcod
.nospe_ofcod:   sf      1-28(a2)
.spe_ofcod:     moveq   #0,d6
                bsr     get_bit2
                beq.s   .relatif
                lea     10-28(a2),a1
                moveq   #15,d0
.next_f:        move.b  -(a6),(a1)+
                dbra    d0,.next_f
                st      -28(a2)
                bra.s   .freq
.relatif:       sf      -28(a2)
.freq:          clr.w   d3
                move.b  -(a6),d3
                move.b  -(a6),d0
                lsl.w   #8,d0
                move.b  -(a6),d0
                movea.l a5,a3
                suba.w  d0,a3
                bra.s   make_jnk
string:         bra     decrunch
work_done:      movea.l (sp)+,a0
                pea     (a2)
                bsr.s   decod_picture
                movea.l (sp)+,a2
                unlk    a2
not_packed:     movem.l (sp)+,d0-a6
                rts

decrun_table: dc.w 32,96,352,864,1888,3936,8032
              dc.b 0,1,3,4,5,6,7,8
              even

decod_picture:  move.w  -2(a2),d7
.next_picture:  dbra    d7,.decod_algo
                rts
.decod_algo:    move.l  -(a0),d0
                lea     0(a5,d0.l),a1
.no_odd:        lea     $7d00(a1),a2
.next_planes:   moveq   #3,d6
.next_word:     move.w  (a1)+,d0
                moveq   #3,d5
.next_bits:     add.w   d0,d0
                addx.w  d1,d1
                add.w   d0,d0
                addx.w  d2,d2
                add.w   d0,d0
                addx.w  d3,d3
                add.w   d0,d0
                addx.w  d4,d4
                dbra    d5,.next_bits
                dbra    d6,.next_word
                movem.w d1-d4,-8(a1)
                cmpa.l  a1,a2
                bne.s   .next_planes
                bra.s   .next_picture

              endpart

              >PART 'Keyboard interrupt'

keyaan:       dc.b $14
muisaan:      dc.b 8
muisuit:      dc.b $12,$13
              even

keyboard:       move    #$2500,sr
                cmpi.b  #$fe,$fffffc02.w
                beq.s   keyboard1
                cmpi.b  #$ff,$fffffc02.w
                beq.s   keyboard2
                move.l  a0,-(sp)
                move.w  d0,-(sp)
                movea.l keybp1,a0
                clr.w   d0
                move.b  $fffffc02.w,d0
                move.b  d0,(a0)+
                move.b  d0,key
                cmpa.l  #kbcircbufend,a0
                bne.s   keyboard0
                lea     kbcircbuffer,a0
keyboard0:      move.l  a0,keybp1
                lea     keyboardblock,a0
                bclr    #7,d0
                beq.s   kok
                clr.b   0(a0,d0.w)
                move.w  (sp)+,d0
                movea.l (sp)+,a0
                rte
kok:            move.b  #-1,0(a0,d0.w)
                move.w  (sp)+,d0
                movea.l (sp)+,a0
                rte
keyboard1:
                move.l  #keyboard3,$00000118.w
                rte
keyboard2:
                move.l  #keyboard4,$00000118.w
                rte
keyboard3:      move    #$2500,sr
                move.l  #keyboard,$00000118.w
                move.b  $fffffc02.w,joy1
                rte
keyboard4:      move    #$2500,sr
                move.l  #keyboard,$00000118.w
                move.b  $fffffc02.w,joy0
                rte

sendikbd:                               ; a0=stringaddress, d0=aantal-1
                lea     $fffffc00.w,a1
.tryagain:
                btst    #1,(a1)
                beq.s   .tryagain
                move.b  (a0)+,2(a1)
                dbra    d0,.tryagain
                rts

getkey:         moveq   #-1,d7
                movea.l keybp2,a6
                cmpa.l  keybp1,a6
                beq.s   getkeyr
                moveq   #0,d7
                move.b  (a6)+,d7
                cmpa.l  #kbcircbufend,a6
                bne.s   getkey0
                lea     kbcircbuffer(pc),a6
getkey0:        move.l  a6,keybp2
getkeyr:        rts

keybp1:       dc.l kbcircbuffer
keybp2:       dc.l kbcircbuffer
kbcircbuffer: ds.b 16                   ; BSS
kbcircbufend:
              endpart
              >PART 'Genereert semi-random nummers'
random:
                lea     random1,a0      ; get previous value
                move.l  (a0),d0         ; seed
                move.l  d0,d2
                move.l  #127773,d1
                bsr.s   divide
                move.l  d4,d5           ; copy K1
                muls    #-2836,d5
                mulu    #42591,d4
                sub.l   d4,d0
                sub.l   d4,d0
                sub.l   d4,d0
                moveq   #4,d4
ran1:
                move.l  d0,d2
                lsl.l   #3,d0
                sub.l   d2,d0
                dbra    d4,ran1
                add.l   d5,d0
                bpl.s   exit
                neg.l   d0
exit:
                move.l  d0,(a0)
                rts

divide:
                add.l   d2,d2           ; shift out unused bit
                moveq   #0,d4           ; quotient
                moveq   #14,d3          ; counter
                move.w  d2,d5           ; save low word
                move.w  #0,d2
                swap    d2
div1:
                add.w   d4,d4
                add.w   d5,d5
                addx.l  d2,d2
                cmp.l   d1,d2
                bmi.s   div2
                sub.l   d1,d2
                addq.w  #1,d4
div2:
                dbra    d3,div1
                rts

random1:
              dc.l $fe740c38
rpointer1:    dc.w 0
rpointer2:    dc.w 0
circrbuf:     ds.w 32
nextrandom:
                bsr     random
                lea     circrbuf,a0
                move.w  rpointer1,d1
                move.w  d0,0(a0,d1.w)
                addq.w  #2,d1
                and.w   #31,d1
                move.w  d1,rpointer1
                rts

getrandom:
                move.w  d0,-(sp)
                move.l  a0,-(sp)
                move.w  rpointer2,d0
                lea     circrbuf,a0
                move.w  0(a0,d0.w),d1
                addq.w  #2,d0
                and.w   #31,d0
                move.w  d0,rpointer2
                movea.l (sp)+,a0
                move.w  (sp)+,d0
                rts

              endpart
              >PART 'Inits voordat spel begint'
init:
                moveq   #cm2_initialize,d0
                bsr     sound_handler
                move.l  d0,vblmus+2

                moveq   #cm2_play_song,d0
                moveq   #6,d1           ;song number: Intro Song
                bsr     sound_handler

                bsr     bonuspreshifts
                bsr     printpreshift
                bsr     buildpreshift
                bsr     preshiftcm
                bsr     prebblock
                bsr     bonuspreshift
                bsr     ghostpreshift
                move.l  #level,curlevelptr
                move.l  level,curlevelptrptr

                bsr     initlevel
                move.w  #40,teller
init1:          bsr     buildbackground
                subq.w  #1,teller
                bne.s   init1

                movea.l curlevelptr,a0
                movea.l (a0),a0
                move.w  (a0),levelctr
                move.w  #40,teller
init2:          bsr     buildforeground
                subq.w  #1,teller
                bne.s   init2
                lea     intropiccolors1,a0
                bsr     transformcolors0
                lea     bsscolors,a0
                lea     tempcol,a1
                moveq   #16*8-1,d0
l_col0:         move.w  (a0)+,(a1)+
                dbra    d0,l_col0
                lea     intropiccolors2,a0
                bsr     transformcolors0
                lea     tempcol+16*8*2,a1
                lea     bsscolors,a0
                moveq   #16*8-1,d0
l_col1:         move.w  (a0)+,(a1)+
                dbra    d0,l_col1
                lea     intropiccolors,a0
                bsr     transformcolors0
                rts
teller:       ds.w 1                    ;bss

              endpart
              >PART 'Preshift bblock'
aantalbblock  equ 10
prebblock:
                lea     bblock,a0
                lea     bblockbss,a2
                moveq   #aantalbblock-1,d7
pre_loop2:      moveq   #1,d0
pre_loop1:      movea.l a0,a1
                moveq   #63,d1
pre_loop0:      move.b  (a1),(a2)+
                addq.l  #2,a1
                dbra    d1,pre_loop0
                addq.l  #1,a0
                dbra    d0,pre_loop1
                lea     126(a0),a0
                dbra    d7,pre_loop2
                rts


              endpart
              >PART 'Preshift crapman'  ;**B**
cm1           equ 24
cm2           equ 15
cm3           equ 12

preshiftcm:
                lea     crapimg,a0      ; Kopieren naar BSS
                lea     crapbss,a2
                moveq   #cm3-1,d0       ; 16 standen van CM
pscm0:          moveq   #cm2-1,d1       ; 15 lijnen hoog
                movea.l a2,a1
pscm1:          move.w  (a0)+,d2
                move.w  (a0)+,d3
                move.w  (a0)+,d4
                move.w  (a0)+,d5
                move.w  d2,d6
                or.w    d3,d6
                or.w    d4,d6
                or.w    d5,d6
                not.w   d6
                move.w  d6,(a1)+
                move.w  d6,(a1)+
                move.w  d2,(a1)+
                move.w  d3,(a1)+
                move.w  d4,(a1)+
                move.w  d5,(a1)+
                move.l  #-1,(a1)+
                clr.l   (a1)+
                clr.l   (a1)+
                dbra    d1,pscm1
                lea     cm1*cm2*16(a2),a2
                dbra    d0,pscm0

                lea     crapbss,a0      ; Het echte preshiften
                moveq   #cm3-1,d0
pscm2:          moveq   #(cm1/4)-1,d1
                movea.l a0,a1
pscm3:          move.w  #(15*15*2)-1,d2
                movea.l a1,a2
                lea     (cm1*cm2)(a2),a3 ;skip whole sprite
                andi    #$ffef,sr
                btst    #7,(a2)
                beq.s   pscm3a
                ori     #$0010,sr
pscm3a:
pscm4:          move.w  (a2),d3
                roxr.w  #1,d3
                move.w  d3,(a3)
                lea     (cm1/2)(a2),a2
                lea     (cm1/2)(a3),a3
                dbra    d2,pscm4
                addq.l  #2,a1
                dbra    d1,pscm3
                lea     cm1*cm2*16(a0),a0
                dbra    d0,pscm2


                lea     capimg,a0       ; Kopieren naar BSS
                lea     capbss,a2
                moveq   #cm3-1,d0       ; 16 standen van CM
pscma0:         moveq   #cm2-1,d1       ; 15 lijnen hoog
                movea.l a2,a1
pscma1:         move.w  (a0)+,d2
                move.w  (a0)+,d3
                move.w  (a0)+,d4
                move.w  (a0)+,d5
                move.w  d2,d6
                or.w    d3,d6
                or.w    d4,d6
                or.w    d5,d6
                not.w   d6
                move.w  d6,(a1)+
                move.w  d6,(a1)+
                move.w  d2,(a1)+
                move.w  d3,(a1)+
                move.w  d4,(a1)+
                move.w  d5,(a1)+
                move.l  #-1,(a1)+
                clr.l   (a1)+
                clr.l   (a1)+
                dbra    d1,pscma1
                lea     cm1*cm2*16(a2),a2
                dbra    d0,pscma0

                lea     capbss,a0       ; Het echte preshiften
                moveq   #cm3-1,d0
pscma2:         moveq   #(cm1/4)-1,d1
                movea.l a0,a1
pscma3:         move.w  #449,d2
                movea.l a1,a2
                lea     (cm1*cm2)(a2),a3
                andi    #$ffef,sr
                btst    #7,(a2)
                beq.s   pscma3a
                ori     #$0010,sr
pscma3a:
pscma4:         move.w  (a2),d3
                roxr.w  #1,d3
                move.w  d3,(a3)
                lea     (cm1/2)(a2),a2
                lea     (cm1/2)(a3),a3
                dbra    d2,pscma4
                addq.l  #2,a1
                dbra    d1,pscma3
                lea     cm1*cm2*16(a0),a0
                dbra    d0,pscma2

                rts

              endpart
              >PART 'Preshift bonus cijfers&letters'
aantalbonus   equ 74
bonushoogte   equ 7
bonuslengte   equ 24
bonuspreshift:

                lea     smlnum,a0
                lea     smlbss,a1
                moveq   #aantalbonus-1,d0
bpre1:          moveq   #bonushoogte-1,d1
bpre2:          move.w  (a0)+,d2
                move.w  d2,(a1)+
                move.w  d2,(a1)+
                move.l  #-1,(a1)+
                move.l  (a0)+,(a1)+
                move.l  (a0)+,(a1)+
                clr.l   (a1)+
                clr.l   (a1)+
                dbra    d1,bpre2
                lea     15*bonushoogte*bonuslengte(a1),a1
                dbra    d0,bpre1

                lea     smlbss,a0
                moveq   #aantalbonus-1,d0
bpre3a:         movea.l a0,a1
                lea     bonushoogte*bonuslengte(a1),a2
                moveq   #7*(16-1)-1,d1
bpre3b:
                ori     #$0010,sr
                move.w  (a1),d2         ; Preshift mask
                roxr.w  #1,d2
                move.w  d2,2(a2)
                move.w  d2,(a2)
                move.w  4(a1),d2
                roxr.w  #1,d2
                move.w  d2,6(a2)
                move.w  d2,4(a2)

                addq.l  #8,a1
                addq.l  #8,a2
                andi    #$ffef,sr

                move.w  (a1),d2         ; Preshift data
                roxr.w  #1,d2
                move.w  d2,(a2)
                move.w  8(a1),d2
                roxr.w  #1,d2
                move.w  d2,8(a2)

                move.w  2(a1),d2
                roxr.w  #1,d2
                move.w  d2,2(a2)
                move.w  10(a1),d2
                roxr.w  #1,d2
                move.w  d2,10(a2)

                move.w  4(a1),d2
                roxr.w  #1,d2
                move.w  d2,4(a2)
                move.w  12(a1),d2
                roxr.w  #1,d2
                move.w  d2,12(a2)

                move.w  6(a1),d2
                roxr.w  #1,d2
                move.w  d2,6(a2)
                move.w  14(a1),d2
                roxr.w  #1,d2
                move.w  d2,14(a2)
                lea     16(a1),a1
                lea     16(a2),a2
                dbra    d1,bpre3b
                lea     bonushoogte*bonuslengte*16(a0),a0
                dbra    d0,bpre3a
                rts


              endpart
              >PART 'All player variables'
player1x:     dc.w 0                    ; 0  x position player1
player1y:     dc.w 0                    ; 2  y position player1
player1dir:   dc.w 0                    ; 4  0=li, 1=re, 2=up, 3=do
player1fase0: dc.w 0                    ; 6  Beweging vd mond
player1fase1: dc.w 0                    ; 8  Heen of weer
player1plays: dc.w 0                    ; 10 Is player 1 playing?
player1scocol:dc.w 4*18                 ; 12 Intensiteit vd scorekleur
player1block: dc.w 0                    ; 14 Staat speler tegen een muur
player1lives: dc.w 0                    ; 16 Hoeveel levens heeft speler
player1aftel: dc.w 0                    ; 18 'Onkwetsbaar' tijd
player1exptr: dc.l 0                    ; 20 Pointer naar extra-score
player1stat:  dc.w 0                    ; 24 Status     (0-speelt
;            4-gaat dood
;            8-terug naar base
;            12-wachtlusje
;            16-highscorecheck)
player1cont:  dc.w 0                    ; 26 Continues
player1double:dc.w 0                    ; 28 Dubbele score
player1speed: dc.w 0                    ; 30 Extra speed
player1score: dc.l 0                    ; 32 Score als longword
player1input: dc.w 0                    ; 36 input device,0=joy0,1=joy1(muispoort),2=keyb
score1:       dc.b 0,0,0,0,0,0,0,0,0    ; Guess
              even

player2x:     dc.w 0
player2y:     dc.w 0
player2dir:   dc.w 0
player2fase0: dc.w 0
player2fase1: dc.w 0
player2plays: dc.w 0
player2scocol:dc.w 4*18
player2block: dc.w 0
player2lives: dc.w 0
player2aftel: dc.w 0
player2exptr: dc.l 0
player2stat:  dc.w 0
player2cont:  dc.w 0
player2double:dc.w 0
player2speed: dc.w 0
player2score: dc.l 0
player2input: dc.w 1                    ; standaard instelling=1
score2:       dc.b 0,0,0,0,0,0,0,0,0
              even
xpos          equ 0
ypos          equ 2
dir           equ 4
fase0         equ 6
fase1         equ 8
plays         equ 10
scol          equ 12
block         equ 14
lives         equ 16
aftel         equ 18
exptr         equ 20
stat          equ 24
cont          equ 26
double        equ 28
speed         equ 30
scorel        equ 32
input         equ 36
scores        equ 38

              endpart
              >PART 'Level parameters'  ;**ZB**

magic_ala_bat equ $10293847

llengte       equ 48                    ;lengte van een gewoon level
llengtem      equ 24                    ;lengte van een movielevel
llengtemap    equ 6                     ;lengte van een maplevel
acttexttaal   equ 4
acttitletaal  equ 8
movieinit     equ 12
moviecolors   equ 16
teksttaal     equ 20
whichone      equ 4

levelbegin    equ 98
ldplayer1xy   equ 2
ldplayer2xy   equ 8
ldgvar        equ 14
ldbonusstart  equ 74
ldbonustijd   equ 90

level:
***************************************************************************
* 1. Nederland (2)
***************************************************************************
layout:       dc.l layout0              ; 0
ghostvars:    dc.w 0,1,1                ; 4  Release-time,speed,intelligence(1-15)
              dc.w 90,1,1               ; 10
              dc.w 180,1,1              ; 16
              dc.w 270,0,1              ; 22
              dc.w 360,0,1              ; 28
speedcm:      dc.w 1                    ; 34 Snelheid van CM
puntscore:    dc.w 10                   ; 36 Score van de puntjes
haptijd       equ 38
              dc.w 250                  ; 38 Tijd dat spookjes 'eetbaar' blijven
soortlevel:   dc.w 0                    ; 40 0-normaal 1-bonuslevel
levelcolor:   dc.l cols_nl              ; 42 kleur van level
              dc.w 128*0                ; 46 achtergrondblokje

              dc.l mapmagic             ; Map Holland
              dc.w 9

              dc.l layout3              ; Level 2
              dc.w 30,1,1               ; Release-time,speed,intelligence
              dc.w 60,1,1
              dc.w 90,1,1
              dc.w 120,1,1
              dc.w 150,0,1
              dc.w 1                    ; Crapman speed
              dc.w 11                   ; Points/dot
              dc.w 248                  ; Ghosts-edible Time
              dc.w 0
              dc.l cols_nl
              dc.w 128*0

              dc.l moviemagic           ; 0
              dc.l act1texttaal         ; 4
              dc.l act1titletaal        ; 8
              dc.l movie1init           ; 12
              dc.l act1colors           ; 16
              dc.l act1text             ; 20

***************************************************************************
* 2. Belgie (2)
***************************************************************************

              dc.l mapmagic             ; Map Belgium
              dc.w 8

              dc.l layout5              ; Level 3
              dc.w 30,1,2
              dc.w 60,1,2
              dc.w 90,1,1
              dc.w 120,1,1
              dc.w 150,1,1
              dc.w 1                    ; Crapman speed
              dc.w 20                   ; Points/dot
              dc.w 246                  ; Ghosts-edible Time
              dc.w 0
              dc.l cols_b
              dc.w 128*1

              dc.l layout9              ; Level 4
              dc.w 30,1,2
              dc.w 60,1,2
              dc.w 90,1,2
              dc.w 120,1,2
              dc.w 150,1,2
              dc.w 1
              dc.w 21                   ; Points/dot
              dc.w 244                  ; Ghosts-edible Time
              dc.w 0
              dc.l cols_b
              dc.w 128*1

              dc.l moviemagic           ; 0
              dc.l act2texttaal         ; 4
              dc.l act2titletaal        ; 8
              dc.l movie2init           ; 12
              dc.l act2colors           ; 16
              dc.l act2text             ; 20


***************************************************************************
* 3. France (4)
***************************************************************************

              dc.l mapmagic             ; Map France
              dc.w 7

              dc.l layouta6             ; Level 5
              dc.w 30,2,3
              dc.w 60,1,2
              dc.w 90,1,2
              dc.w 120,1,2
              dc.w 150,1,3
              dc.w 2
              dc.w 30                   ; Points/dot
              dc.w 242                  ; Ghosts-edible Time
              dc.w 0
              dc.l cols_f
              dc.w 128*2

              dc.l layout10             ; Level 6
              dc.w 30,2,3
              dc.w 60,1,3
              dc.w 90,1,2
              dc.w 120,1,2
              dc.w 150,1,3
              dc.w 2
              dc.w 31                   ; Points/dot
              dc.w 240                  ; Ghosts-edible Time
              dc.w 0
              dc.l cols_f
              dc.w 128*2

              dc.l layout12             ; Level 7
              dc.w 30,2,3
              dc.w 60,1,3
              dc.w 90,1,3
              dc.w 120,1,2
              dc.w 150,1,3
              dc.w 2
              dc.w 32                   ; Points/dot
              dc.w 238                  ; Ghosts-edible Time
              dc.w 0
              dc.l cols_f
              dc.w 128*2

              dc.l layout2              ; Level 8
              dc.w 30,2,3
              dc.w 60,1,3
              dc.w 90,1,3
              dc.w 120,1,3
              dc.w 150,1,3
              dc.w 2
              dc.w 33                   ; Points/dot
              dc.w 236                  ; Ghosts-edible Time
              dc.w 0
              dc.l cols_f
              dc.w 128*2

              dc.l moviemagic           ; 0
              dc.l act3texttaal         ; 4
              dc.l act3titletaal        ; 8
              dc.l movie3init           ; 12
              dc.l act3colors           ; 16
              dc.l act3text             ; 20


***************************************************************************
* 4. Espana (5)
***************************************************************************

              dc.l mapmagic             ; Map Spain
              dc.w 6

              dc.l layout11             ; Level 9
              dc.w 30,2,4
              dc.w 60,1,3
              dc.w 90,1,3
              dc.w 120,1,3
              dc.w 150,1,3
              dc.w 2
              dc.w 40                   ; Points/dot
              dc.w 234                  ; Ghosts-edible Time
              dc.w 0
              dc.l cols_e
              dc.w 128*3

              dc.l layoutj1             ; Level 10
              dc.w 30,2,4
              dc.w 60,1,4
              dc.w 90,1,3
              dc.w 120,1,3
              dc.w 150,1,3
              dc.w 2
              dc.w 41                   ; Points/dot
              dc.w 232                  ; Ghosts-edible Time
              dc.w 0
              dc.l cols_e
              dc.w 128*3

              dc.l layoutz2             ; Level 11
              dc.w 30,2,4
              dc.w 60,1,4
              dc.w 90,1,4
              dc.w 120,1,3
              dc.w 150,1,3
              dc.w 2
              dc.w 42                   ; Points/dot
              dc.w 230                  ; Ghosts-edible Time
              dc.w 0
              dc.l cols_e
              dc.w 128*3

              dc.l layoutm1             ; Level 12
              dc.w 30,2,4
              dc.w 60,1,4
              dc.w 90,1,4
              dc.w 120,1,4
              dc.w 150,1,3
              dc.w 2
              dc.w 43                   ; Points/dot
              dc.w 228                  ; Ghosts-edible Time
              dc.w 0
              dc.l cols_e
              dc.w 128*3

              dc.l layout15             ; Level 13
              dc.w 30,2,4
              dc.w 60,2,4
              dc.w 90,1,4
              dc.w 120,1,4
              dc.w 150,1,4
              dc.w 2
              dc.w 44                   ; Points/dot
              dc.w 226                  ; Ghosts-edible Time
              dc.w 0
              dc.l cols_e
              dc.w 128*3

              dc.l moviemagic           ; 0
              dc.l act4texttaal         ; 4
              dc.l act4titletaal        ; 8
              dc.l movie4init           ; 12
              dc.l act4colors           ; 16
              dc.l act4text             ; 20


***************************************************************************
* 5. Italia (6)
***************************************************************************

              dc.l mapmagic             ; Map Italy
              dc.w 5

              dc.l layout13             ; Level 14
              dc.w 30,2,5
              dc.w 60,2,4
              dc.w 90,1,4
              dc.w 120,1,4
              dc.w 150,1,4
              dc.w 2
              dc.w 50                   ; Points/dot
              dc.w 224                  ; Ghosts-edible Time
              dc.w 0
              dc.l cols_i
              dc.w 128*4

              dc.l layoutm3             ; Level 15
              dc.w 30,2,5
              dc.w 60,2,5
              dc.w 90,1,4
              dc.w 120,1,4
              dc.w 150,1,4
              dc.w 2
              dc.w 51                   ; Points/dot
              dc.w 222                  ; Ghosts-edible Time
              dc.w 0
              dc.l cols_i
              dc.w 128*4

              dc.l layout14             ; Level 16
              dc.w 30,2,5
              dc.w 60,2,5
              dc.w 90,1,5
              dc.w 120,1,4
              dc.w 150,1,4
              dc.w 2
              dc.w 52                   ; Points/dot
              dc.w 220                  ; Ghosts-edible Time
              dc.w 0
              dc.l cols_i
              dc.w 128*4

              dc.l layoutj3             ; Level 17
              dc.w 30,2,5
              dc.w 60,2,5
              dc.w 90,1,5
              dc.w 120,1,4
              dc.w 150,1,4
              dc.w 2
              dc.w 53                   ; Points/dot
              dc.w 218                  ; Ghosts-edible Time
              dc.w 0
              dc.l cols_i
              dc.w 128*4

              dc.l layouta0             ; Level 18
              dc.w 30,2,5
              dc.w 60,2,5
              dc.w 90,1,5
              dc.w 120,1,5
              dc.w 150,1,4
              dc.w 2
              dc.w 54                   ; Points/dot
              dc.w 216                  ; Ghosts-edible Time
              dc.w 0
              dc.l cols_i
              dc.w 128*4

              dc.l layoutm2             ; Level 19
              dc.w 30,2,5
              dc.w 60,2,5
              dc.w 90,1,5
              dc.w 120,1,5
              dc.w 150,1,5
              dc.w 2
              dc.w 55                   ; Points/dot
              dc.w 214                  ; Ghosts-edible Time
              dc.w 0
              dc.l cols_i
              dc.w 128*4

              dc.l moviemagic           ; 0
              dc.l act5texttaal         ; 4
              dc.l act5titletaal        ; 8
              dc.l movie5init           ; 12
              dc.l act5colors           ; 16
              dc.l act5text             ; 20


***************************************************************************
* 6. Oesterreich (6)
***************************************************************************

              dc.l mapmagic             ; Map Austria
              dc.w 4

              dc.l layoutj2             ; Level 20
              dc.w 30,2,6
              dc.w 60,2,5
              dc.w 90,1,5
              dc.w 120,1,5
              dc.w 150,1,5
              dc.w 2
              dc.w 60                   ; Points/dot
              dc.w 212                  ; Ghosts-edible Time
              dc.w 0
              dc.l cols_o
              dc.w 128*5

              dc.l layoutj7             ; Level 21
              dc.w 30,2,6
              dc.w 60,2,6
              dc.w 90,2,5
              dc.w 120,1,5
              dc.w 150,1,5
              dc.w 2
              dc.w 61                   ; Points/dot
              dc.w 210                  ; Ghosts-edible Time
              dc.w 0
              dc.l cols_o
              dc.w 128*5

              dc.l layouta1             ; Level 22
              dc.w 30,2,6
              dc.w 60,2,6
              dc.w 90,2,6
              dc.w 120,1,5
              dc.w 150,1,5
              dc.w 2
              dc.w 62                   ; Points/dot
              dc.w 208                  ; Ghosts-edible Time
              dc.w 0
              dc.l cols_o
              dc.w 128*5

              dc.l layoutj9             ; Level 23
              dc.w 30,2,6
              dc.w 60,2,6
              dc.w 90,2,6
              dc.w 120,1,5
              dc.w 150,1,5
              dc.w 2
              dc.w 63                   ; Points/dot
              dc.w 206                  ; Ghosts-edible Time
              dc.w 0
              dc.l cols_o
              dc.w 128*5

              dc.l layouta2             ; Level 24
              dc.w 30,2,6
              dc.w 60,2,6
              dc.w 90,2,6
              dc.w 120,1,6
              dc.w 150,1,5
              dc.w 2
              dc.w 64                   ; Points/dot
              dc.w 204                  ; Ghosts-edible Time
              dc.w 0
              dc.l cols_o
              dc.w 128*5

********* BONUS LEVEL ********
              dc.l layoutz6             ; Level 25
              dc.w 30,2,6
              dc.w 60,2,6
              dc.w 90,2,6
              dc.w 120,1,6
              dc.w 150,1,6
              dc.w 2
              dc.w 65                   ; Points/dot
              dc.w 202                  ; Ghosts-edible Time
              dc.w 1
              dc.l cols_o
              dc.w 128*5

              dc.l moviemagic           ; 0
              dc.l act6texttaal         ; 4
              dc.l act6titletaal        ; 8
              dc.l movie6init           ; 12
              dc.l act6colors           ; 16
              dc.l act6text             ; 20


***************************************************************************
* 7. Deutschland (6)
***************************************************************************

              dc.l mapmagic             ; Map Germany
              dc.w 3

              dc.l layouta3             ; Level 26
              dc.w 30,2,7
              dc.w 60,2,6
              dc.w 90,2,6
              dc.w 120,1,6
              dc.w 150,1,6
              dc.w 2
              dc.w 70                   ; Points/dot
              dc.w 200                  ; Ghosts-edible Time
              dc.w 0
              dc.l cols_d
              dc.w 128*6

              dc.l layoutj8             ; Level 27
              dc.w 30,2,7
              dc.w 60,2,7
              dc.w 90,2,6
              dc.w 120,1,6
              dc.w 150,1,6
              dc.w 2
              dc.w 71                   ; Points/dot
              dc.w 198                  ; Ghosts-edible Time
              dc.w 0
              dc.l cols_d
              dc.w 128*6

              dc.l layoutz4             ; Level 28
              dc.w 30,2,7
              dc.w 60,2,7
              dc.w 90,2,7
              dc.w 120,1,6
              dc.w 150,1,6
              dc.w 2
              dc.w 72                   ; Points/dot
              dc.w 196                  ; Ghosts-edible Time
              dc.w 0
              dc.l cols_d
              dc.w 128*6

              dc.l layout4              ; Level 29
              dc.w 30,2,7
              dc.w 60,2,7
              dc.w 90,2,7
              dc.w 120,2,6
              dc.w 150,1,6
              dc.w 2
              dc.w 73                   ; Points/dot
              dc.w 194                  ; Ghosts-edible Time
              dc.w 0
              dc.l cols_d
              dc.w 128*6

              dc.l layoutz3             ; Level 30
              dc.w 30,2,7
              dc.w 60,2,7
              dc.w 90,2,7
              dc.w 120,2,7
              dc.w 150,1,6
              dc.w 2
              dc.w 74                   ; Points/dot
              dc.w 192                  ; Ghosts-edible Time
              dc.w 0
              dc.l cols_d
              dc.w 128*6

              dc.l layouta5             ; Level 31
              dc.w 30,2,7
              dc.w 60,2,7
              dc.w 90,2,7
              dc.w 120,2,7
              dc.w 150,1,7
              dc.w 2
              dc.w 75                   ; Points/dot
              dc.w 190                  ; Ghosts-edible Time
              dc.w 0
              dc.l cols_d
              dc.w 128*6

              dc.l moviemagic           ; 0
              dc.l act7texttaal         ; 4
              dc.l act7titletaal        ; 8
              dc.l movie7init           ; 12
              dc.l act7colors           ; 16
              dc.l act7text             ; 20


***************************************************************************
* 8. Sverige (7)
***************************************************************************

              dc.l mapmagic             ; Map Sweden
              dc.w 2

              dc.l layoutj4             ; Level 32
              dc.w 30,2,8
              dc.w 60,2,7
              dc.w 90,2,7
              dc.w 120,2,7
              dc.w 150,1,7
              dc.w 2
              dc.w 80                   ; Points/dot
              dc.w 188                  ; Ghosts-edible Time
              dc.w 0
              dc.l cols_s
              dc.w 128*7

              dc.l layout8              ; Level 33
              dc.w 30,2,8
              dc.w 60,2,8
              dc.w 90,2,7
              dc.w 120,2,7
              dc.w 150,1,7
              dc.w 2
              dc.w 81                   ; Points/dot
              dc.w 186                  ; Ghosts-edible Time
              dc.w 0
              dc.l cols_s
              dc.w 128*7

              dc.l layouta4             ; Level 34
              dc.w 30,2,8
              dc.w 60,2,8
              dc.w 90,2,7
              dc.w 120,2,7
              dc.w 150,1,7
              dc.w 2
              dc.w 82                   ; Points/dot
              dc.w 184                  ; Ghosts-edible Time
              dc.w 0
              dc.l cols_s
              dc.w 128*7

              dc.l layoutj5             ; Level 35
              dc.w 30,2,8
              dc.w 60,2,8
              dc.w 90,2,8
              dc.w 120,2,7
              dc.w 150,1,7
              dc.w 2
              dc.w 83                   ; Points/dot
              dc.w 182                  ; Ghosts-edible Time
              dc.w 0
              dc.l cols_s
              dc.w 128*7

              dc.l layoutm4             ; Level 36
              dc.w 30,2,8
              dc.w 60,2,8
              dc.w 90,2,8
              dc.w 120,2,7
              dc.w 150,1,7
              dc.w 2
              dc.w 84                   ; Points/dot
              dc.w 180                  ; Ghosts-edible Time
              dc.w 0
              dc.l cols_s
              dc.w 128*7

              dc.l layoutm5             ; Level 37
              dc.w 30,2,8
              dc.w 60,2,8
              dc.w 90,2,8
              dc.w 120,2,8
              dc.w 150,2,7
              dc.w 2
              dc.w 85                   ; Points/dot
              dc.w 178                  ; Ghosts-edible Time
              dc.w 0
              dc.l cols_s
              dc.w 128*7

              dc.l layout7              ; Level 38
              dc.w 30,2,8
              dc.w 60,2,8
              dc.w 90,2,8
              dc.w 120,2,8
              dc.w 150,2,8
              dc.w 2
              dc.w 86                   ; Points/dot
              dc.w 176                  ; Ghosts-edible Time
              dc.w 0
              dc.l cols_s
              dc.w 128*7

              dc.l moviemagic           ; 0
              dc.l act8texttaal         ; 4
              dc.l act8titletaal        ; 8
              dc.l movie8init           ; 12
              dc.l act8colors           ; 16
              dc.l act8text             ; 20


***************************************************************************
* 9. Thailand (7)
***************************************************************************

              dc.l mapmagic             ; Map Thailand
              dc.w 1

              dc.l layoutz1             ; Level 39
              dc.w 30,2,9
              dc.w 60,2,8
              dc.w 90,2,8
              dc.w 120,2,8
              dc.w 150,2,8
              dc.w 2
              dc.w 90                   ; Points/dot
              dc.w 174                  ; Ghosts-edible Time
              dc.w 0
              dc.l cols_th
              dc.w 128*8

              dc.l layoutj6             ; Level 40
              dc.w 30,2,9
              dc.w 60,2,9
              dc.w 90,2,8
              dc.w 120,2,8
              dc.w 150,2,8
              dc.w 2
              dc.w 91                   ; Points/dot
              dc.w 172                  ; Ghosts-edible Time
              dc.w 0
              dc.l cols_th
              dc.w 128*8

              dc.l layoutz5             ; Level 41
              dc.w 30,2,9
              dc.w 60,2,9
              dc.w 90,2,8
              dc.w 120,2,8
              dc.w 150,2,8
              dc.w 2
              dc.w 92                   ; Points/dot
              dc.w 170                  ; Ghosts-edible Time
              dc.w 0
              dc.l cols_th
              dc.w 128*8

              dc.l layoutm6             ; Level 42
              dc.w 30,2,9
              dc.w 60,2,9
              dc.w 90,2,9
              dc.w 120,2,8
              dc.w 150,2,8
              dc.w 2
              dc.w 93                   ; Points/dot
              dc.w 168                  ; Ghosts-edible Time
              dc.w 0
              dc.l cols_th
              dc.w 128*8

              dc.l layoutma             ; Level 43
              dc.w 30,2,9
              dc.w 60,2,9
              dc.w 90,2,9
              dc.w 120,2,8
              dc.w 150,2,8
              dc.w 2
              dc.w 94                   ; Points/dot
              dc.w 166                  ; Ghosts-edible Time
              dc.w 0
              dc.l cols_th
              dc.w 128*8

              dc.l layoutm9             ; Level 44
              dc.w 30,2,9
              dc.w 60,2,9
              dc.w 90,2,9
              dc.w 120,2,9
              dc.w 150,2,8
              dc.w 2
              dc.w 95                   ; Points/dot
              dc.w 164                  ; Ghosts-edible Time
              dc.w 0
              dc.l cols_th
              dc.w 128*8

              dc.l layouts1             ; Level 45
              dc.w 30,2,9
              dc.w 60,2,9
              dc.w 90,2,9
              dc.w 120,2,9
              dc.w 150,2,9
              dc.w 2
              dc.w 96                   ; Points/dot
              dc.w 162                  ; Ghosts-edible Time
              dc.w 0
              dc.l cols_th
              dc.w 128*8

              dc.l moviemagic           ; 0
              dc.l act9texttaal         ; 4
              dc.l act9titletaal        ; 8
              dc.l movie9init           ; 12
              dc.l act9colors           ; 16
              dc.l act9text             ; 20


***************************************************************************
* 10. Nederland (5)
***************************************************************************

              dc.l mapmagic             ; Map Holland
              dc.w 0                    ; (with Thailand also visible)

              dc.l layoutm8             ; Level 46
              dc.w 30,3,10
              dc.w 60,3,10
              dc.w 90,3,10
              dc.w 120,3,10
              dc.w 150,3,10
              dc.w 3
              dc.w 100                  ; Points/dot
              dc.w 160                  ; Ghosts-edible Time
              dc.w 0
              dc.l cols_nl
              dc.w 128*0

              dc.l layoutja             ; Level 47
              dc.w 30,3,10
              dc.w 60,3,10
              dc.w 90,3,10
              dc.w 120,3,10
              dc.w 150,3,10
              dc.w 3
              dc.w 200                  ; Points/dot
              dc.w 158                  ; Ghosts-edible Time
              dc.w 0
              dc.l cols_nl
              dc.w 128*0

              dc.l layout6              ; Level 48
              dc.w 30,3,10
              dc.w 60,3,10
              dc.w 90,3,10
              dc.w 120,3,10
              dc.w 150,3,10
              dc.w 3
              dc.w 500                  ; Points/dot
              dc.w 156                  ; Ghosts-edible Time
              dc.w 0
              dc.l cols_nl
              dc.w 128*0

              dc.l layoutm7             ; Level 49
              dc.w 30,3,10
              dc.w 60,3,10
              dc.w 90,3,10
              dc.w 120,3,10
              dc.w 150,3,10
              dc.w 3
              dc.w 750                  ; Points/dot
              dc.w 154                  ; Ghosts-edible Time
              dc.w 0
              dc.l cols_nl
              dc.w 128*0

              dc.l layout1              ; Level 50
              dc.w 30,3,10
              dc.w 60,3,10
              dc.w 90,3,10
              dc.w 120,3,10
              dc.w 150,3,10
              dc.w 4
              dc.w 1000                 ; Points/dot
              dc.w 152                  ; Ghosts-edible Time
              dc.w 0
              dc.l cols_nl
              dc.w 128*0

              dc.l moviemagic           ; 0
              dc.l act10texttaal        ; 4
              dc.l act10titletaal       ; 8
              dc.l movie10init          ; 12
              dc.l act10colors          ; 16
              dc.l act10text            ; 20

              dc.l endmagic

              endpart
              >PART 'All global variables' ;**B**
;       Global wars... Ehhmmm... vars

onkwetsbaartijd equ 100
continuetijd  equ 1000
moviemagic    equ $31415927
mapmagic      equ $76777879
endmagic      equ $12345678

undo          equ $00000061
space         equ $00000039

exitflag:     dc.w 0                    ; als <> 0, exit
cheatmode:    dc.w showc
taalkeuze:    dc.w eng
realmusicoo:  dc.w 1                    ;1=muziek aan, 0=uit

ned           equ 0
eng           equ 1
fra           equ 2
dui           equ 3
jiv           equ 4

jup           equ 1
jdown         equ 2
jleft         equ 4
jright        equ 8

gamestate:    dc.w intropicture
beginmode     equ 30
instructiemode equ 40
languageselect equ 50
input_select  equ 52
musiconoffmenu equ 53
musickeysmenu equ 54
musicsfxselect equ 56
stopit        equ 57
intropicture  equ 58
introfader    equ 59
endmode       equ 60
endmode2      equ 61
mapmode       equ 64
movietitle    equ 65
btmm          equ 70
moviemode     equ 80
attractmode   equ 90
selectmode    equ 100
drawmode      equ 110
playmode      equ 120
betweenlevels equ 130
pausemode     equ 140
hiscoremode   equ 150
gameovermode  equ 170
stopthiscrazything equ 180

aantalpuntjes:ds.w 1                    ; aantal te eten puntjes
; Wordt gevuld in START.S

curlevel:     ds.w 1                    ; Mag in BSS
; Huidige level, wordt gezet in options.s
curlevelptr:  ds.l 1                    ; idem
curlevelptrptr:ds.l 1                   ; idem

ghostvalue:   ds.w 1                    ; Waarde van spookje (0=200, 30=400 enz)

whosit:       ds.w 1                    ; Geeft wie van de spelers it is

veldlengte    equ 39

              endpart
              >PART 'Spookjes op scherm'
printgst:
                cmpi.w  #playmode,gamestate
                beq.s   printgst0
                rts
printgst0:
                move.w  #aantalghosts-1,gtel
                movea.l abgp,a6
                lea     ghostdata,a0
pgst1:          bsr.s   printghosts
                lea     ngvar(a0),a0
                subq.w  #1,gtel
                bpl.s   pgst1
                move.l  a6,abgp
nextghost:
                rts
printghosts:
                lea     ghostbdybss,a2
                lea     scherm1,a1
                tst.w   gplays(a0)      ;plays?
                beq.s   nextghost
                moveq   #0,d0
                move.w  gypos(a0),d0    ; y
                lsl.l   #5,d0
                adda.l  d0,a1
                lsl.l   #2,d0
                adda.l  d0,a1           ; ypos*160
                move.w  gxpos(a0),d0
                move.w  d0,d1
                and.w   #$fff0,d0
                lsr.w   #1,d0
                adda.w  d0,a1
                and.w   #$000f,d1
                mulu    #(gbytes*ghoogte),d1
                move.w  gfase(a0),d2    ; Fase
                and.w   #$000f,d2
                mulu    #(gbytes*ghoogte*16),d2
                adda.w  d2,a2
                adda.w  d1,a2

                move.w  gcolor(a0),currentcolor
                tst.w   gblue(a0)       ; Blauw?
                beq.s   notblue
                move.w  #6,currentcolor ; blauw
                move.w  gblue(a0),d0
                cmp.w   #64,d0
                bge.s   notblue
                and.w   #8,d0
                beq.s   notblue
                move.w  #7,currentcolor ; wit
notblue:

                movea.l a1,a3
                lea     3*160(a3),a3
                cmpi.w  #8,gstat(a0)    ;oogjes?
                beq     nobody

                moveq   #0,d2
                moveq   #0,d3

                cmpi.w  #2,currentcolor
                beq     ft
                cmpi.w  #4,currentcolor
                beq     fts

              rept ghoogte
                move.l  (a2)+,d0
                move.l  (a2)+,d1
                movem.l (a1),d4-d7
                movem.l d4-d7,-(a6)
                move.w  (a2)+,d2
                move.w  (a2)+,d3
                and.l   d0,d4
                and.l   d0,d5
                and.l   d1,d6
                and.l   d1,d7
                btst    #1,currentcolor+1(pc)
                beq.s   *+4
                or.w    d2,d4
                or.w    d3,d6

                btst    #3,currentcolor+1(pc)
                beq.s   *+4
                or.w    d2,d5
                or.w    d3,d7

                swap    d2
                swap    d3

                btst    #0,currentcolor+1(pc)
                beq.s   *+4
                or.l    d2,d4
                or.l    d3,d6

                btst    #2,currentcolor+1(pc)
                beq.s   *+4
                or.l    d2,d5
                or.l    d3,d7

                swap    d2
                swap    d3

                movem.l d4-d7,(a1)
                lea     160(a1),a1
              endr

ftaa:           move.w  #4,-(a6)        ; lengte van object (0,4,8 enz)
                move.w  #14,-(a6)       ; hoogte van object
                move.l  a1,-(a6)        ; screenadres

                move.w  gxpos(a0),d0    ; x
                and.w   #$000f,d0
                mulu    #ebytes*ehoogte,d0
                lea     ghosteyebss,a2
                adda.l  d0,a2
                move.w  gdir(a0),d0     ; dir
                tst.w   gblue(a0)       ; blauw
                beq.s   .notblue
                moveq   #4,d0
.notblue:
                mulu    #ebytes*ehoogte*16,d0
                adda.l  d0,a2

              rept ehoogte

                movem.l (a3),d4-d7
                move.l  (a2)+,d0
                move.l  (a2)+,d1
                and.l   d0,d4
                and.l   d0,d5
                and.l   d1,d6
                and.l   d1,d7
                or.l    (a2)+,d4
                or.l    (a2)+,d5
                or.l    (a2)+,d6
                or.l    (a2)+,d7
                movem.l d4-d7,(a3)
                lea     160(a3),a3
              endr

                rts

nobody:
                move.w  gxpos(a0),d0    ; x
                and.w   #$000f,d0
                mulu    #ebytes*ehoogte,d0
                lea     ghosteyebss,a2
                adda.l  d0,a2
                move.w  gdir(a0),d0     ; dir
                tst.w   gblue(a0)       ; blauw
                beq.s   nobody_notblue
                moveq   #4,d0
nobody_notblue:
                mulu    #ebytes*ehoogte*16,d0
                adda.l  d0,a2

              rept ehoogte
                movem.l (a3),d4-d7
                movem.l d4-d7,-(a6)
                move.l  (a2)+,d0
                move.l  (a2)+,d1
                and.l   d0,d4
                and.l   d0,d5
                and.l   d1,d6
                and.l   d1,d7
                or.l    (a2)+,d4
                or.l    (a2)+,d5
                or.l    (a2)+,d6
                or.l    (a2)+,d7
                movem.l d4-d7,(a3)
                lea     160(a3),a3
              endr

                move.w  #4,-(a6)
                move.w  #4,-(a6)
                move.l  a3,-(a6)
                rts

ft:
              rept ghoogte
                move.l  (a2)+,d0
                move.l  (a2)+,d1
                movem.l (a1),d4-d7
                movem.l d4-d7,-(a6)
                move.w  (a2)+,d2
                move.w  (a2)+,d3
                and.l   d0,d4
                and.l   d0,d5
                and.l   d1,d6
                and.l   d1,d7
                or.w    d2,d4
                or.w    d3,d6

                movem.l d4-d7,(a1)
                lea     160(a1),a1
              endr
                bra     ftaa

fts:          rept ghoogte
                move.l  (a2)+,d0
                move.l  (a2)+,d1
                movem.l (a1),d4-d7
                movem.l d4-d7,-(a6)
                move.l  (a2)+,d2
                move.w  d2,d3
                swap    d3
                clr.w   d2
                clr.w   d3
                and.l   d0,d4
                and.l   d0,d5
                and.l   d1,d6
                and.l   d1,d7

                or.l    d2,d5
                or.l    d3,d7

                movem.l d4-d7,(a1)
                lea     160(a1),a1
              endr
                bra     ftaa

currentcolor:
              dc.w 0

              endpart
              >PART 'Kaart van de wereld (Europa)' ;**B**
mapthai_offset equ 18048                ;(size 'map.bin')

kaart:          cmpi.w  #mapmode,gamestate
                beq.s   kaart_yes
                clr.w   mapteller
                rts

kaart_yes:      addi.w  #192,mapk
                cmpi.w  #2*192,mapk
                bne.s   kaart_no
                clr.w   mapk
kaart_no:       clr.w   player1y
                clr.w   player2y        ; Score altijd onder
                cmpi.w  #7,mapteller
                bhs.s   map1
                addq.w  #1,mapteller
                cmpi.w  #5,mapteller
                bne.s   no_depack_map
                lea     map,a0
                lea     depack_space,a1
                jsr     depack
                lea     mapthai,a0
                lea     depack_space+mapthai_offset,a1
                jsr     depack
no_depack_map:  cmpi.w  #4,mapteller
                bhs.s   map1a
                rts

map1:           cmpi.w  #7,mapteller
                bne.s   map2
                move.w  #20,newx        ; Alleen onderaan scorekleur
                move.w  #1,mapteller
                move.w  #75,maptime
                clr.w   newint
                lea     mapcolors,a0
                bsr     transformcolors0
                move.w  #8,mapteller
map1a:          movea.l screen,a0
                moveq   #0,d0
                move.w  #1999,d1
kaart_cls:      move.l  d0,(a0)+
                move.l  d0,(a0)+
                move.l  d0,(a0)+
                move.l  d0,(a0)+
                dbra    d1,kaart_cls
                rts
map2:           cmpi.w  #15,mapteller
                bhs.s   map3
                addq.w  #1,mapteller
                bsr     printmap
                bsr     mappos
                rts

map_endie:      move.w  #80,mapteller
                bra.s   mapie

map3:
                btst    #7,joy0
                bne.s   map_endie
                btst    #7,joy1
                bne.s   map_endie
                btst    #7,joykey
                bne.s   map_endie

mapie:          cmpi.w  #80,mapteller
                bhs.s   map4
                bsr     printmap
                bsr     mappos
                addq.w  #1,mapteller
                rts
map4:           move.w  #7*32,newint    ; kleuren uit
                cmpi.w  #87,mapteller
                bhs.s   map5
                movea.l screen,a0
                move.w  #1999,d0
                moveq   #0,d1
map_cls:        move.l  d1,(a0)+
                move.l  d1,(a0)+
                move.l  d1,(a0)+
                move.l  d1,(a0)+
                dbra    d0,map_cls
                addq.w  #1,mapteller
                rts
map5:           move.w  #betweenlevels,gamestate
                rts

mappos:         lea     mapdat,a3
                movea.l curlevelptr,a0
                move.w  whichone(a0),d6
                moveq   #9,d7
mappos_loop:    lea     maprand,a0
                adda.w  (a3)+,a0
                movea.w (a3)+,a1
                bsr.s   brand
                dbra    d7,mappos_loop
                rts

mapdat:       dc.w 0,160*51+9*8         ;9 nederland1
              dc.w 32,160*64+7*8        ;8 belgie
              dc.w 96,160*103+9*8       ;7 frankrijk
              dc.w 64,160*117+6*8       ;6 spanje
              dc.w 128,160*150+10*8     ;5 italie
              dc.w 64,160*105+12*8      ;4 oostenrijk
              dc.w 64,160*74+11*8       ;3 duitsland
              dc.w 64,160*15+12*8       ;2 zweden
              dc.w 160,160*15+4*8       ;1 thailand
              dc.w 0,160*51+9*8         ;0 nederland2

;conditions: 1. current==ned2 & mark==ned1 -> no mark
;            2. current<>ned2 & mark==ned2 -> no mark
;            3. current<=thai & mark==thai -> no mark

check_ned1:     tst.w   d6
                bne     brand_notb
                rts
check_ned2:     tst.w   d6
                beq     brand_notb
                rts
check_thai:     cmp.w   #1,d6
                ble     brand_notb
                rts

brand:          cmp.w   #9,d7
                beq.s   check_ned1
                tst.w   d7
                beq.s   check_ned2
                cmp.w   #1,d7
                beq.s   check_thai

brand_notb:     cmp.w   d7,d6
                beq.s   brand_not1
                blt.s   brand_not2
                bra.s   brand_not3
brand_not1:     adda.w  mapk,a0
                bra.s   brand_not3
brand_not2:     adda.w  #192,a0
brand_not3:     adda.l  screen,a1
                movea.l a0,a2
                move.w  (a0)+,d1
                move.w  (a0)+,d2
                move.w  (a0)+,d3
                move.w  (a0)+,d4
                move.w  d4,d5
                or.w    d3,d5
                or.w    d2,d5
                or.w    d1,d5
                not.w   d5
                and.w   d5,(a1)
                or.w    d1,(a1)
                and.w   d5,2(a1)
                or.w    d2,2(a1)
                and.w   d5,4(a1)
                or.w    d3,4(a1)
                and.w   d5,6(a1)
                or.w    d4,6(a1)

                move.w  (a0)+,d1
                move.w  (a0)+,d2
                move.w  (a0)+,d3
                move.w  (a0)+,d4
                move.w  d4,d5
                or.w    d3,d5
                or.w    d2,d5
                or.w    d1,d5
                not.w   d5
                and.w   d5,8(a1)
                or.w    d1,8(a1)
                and.w   d5,10(a1)
                or.w    d2,10(a1)
                and.w   d5,12(a1)
                or.w    d3,12(a1)
                and.w   d5,14(a1)
                or.w    d4,14(a1)

                lea     160(a1),a1

                moveq   #17,d0
                move.l  (a0)+,d1
                move.l  (a0)+,d2
                move.l  (a0)+,d3
                move.l  (a0)+,d4
brand_loop:     or.l    d1,(a1)
                or.l    d2,4(a1)
                or.l    d3,8(a1)
                or.l    d4,12(a1)
                lea     160(a1),a1
                dbra    d0,brand_loop

                move.l  (a2)+,d1
                move.l  (a2)+,d2
                move.l  (a2)+,d3
                move.l  (a2)+,d4
                or.l    d1,(a1)
                or.l    d2,4(a1)
                or.l    d3,8(a1)
                or.l    d4,12(a1)

                rts

printmap:       lea     depack_space,a0
                movea.l screen,a1
                move.w  #187,d0
printmap_loop1:
              rept 8
                clr.l   (a1)+
              endr
              rept 24
                move.l  (a0)+,(a1)+
              endr
              rept 8
                clr.l   (a1)+
              endr
                dbra    d0,printmap_loop1

                moveq   #11,d0
                moveq   #0,d1
printmap_loop0:
              rept 40
                move.l  d1,(a1)+
              endr
                dbra    d0,printmap_loop0

                movea.l curlevelptr,a0
                move.w  whichone(a0),d6
                cmp.w   #1,d6
                bgt.s   printmap_nothai

                lea     depack_space+mapthai_offset,a0
                movea.l screen,a1
                lea     12*160+3*8(a1),a1
                moveq   #73,d0
printmap_loop3:
              rept 10
                move.l  (a0)+,(a1)+
              endr
                lea     160-10*4(a1),a1
                dbra    d0,printmap_loop3

                movea.l screen,a1
                lea     44*160+8*8(a1),a1
                moveq   #2,d0
printmap_loop2:
              rept 10
                move.l  (a0)+,(a1)+
              endr
                lea     160-10*4(a1),a1
                dbra    d0,printmap_loop2
printmap_nothai:
                rts

maptime:      ds.w 1                    ;bss
mapteller:    ds.w 1                    ;bss
mapk:         ds.w 1                    ;bss

              endpart
              >PART 'Uitleg'            ;**B**
instructies:    cmpi.w  #instructiemode,gamestate
                beq.s   inst_yes
                clr.w   inst
                rts

inst_yes:       move.w  inst,d0
                movea.l inst_jump(pc,d0.w),a0
                jmp     (a0)

inst_jump:    dc.l inst0
              dc.l inst1

inst0:          lea     instcol,a0
                bsr     transformcolors0
                move.w  #4,inst
                clr.w   instctr
                move.w  taalkeuze,d0
                add.w   d0,d0
                add.w   d0,d0
                move.l  insttaal(pc,d0.w),taalptr

                moveq   #2,d1
                moveq   #cm2_fade_out_song,d0
                bsr     sound_handler
                moveq   #cm2_save_song,d0
                bsr     sound_handler
                clr.w   intro_song_active
                rts

insttaal:     dc.l instned,insteng,instfra,instger,instjiv

intro_song_active:ds.b 1                ;beetje cryptisch -> text song
no_intro_activate:ds.b 1

inst1:          tst.w   intro_song_active
                bne.s   intro_song_done
                moveq   #cm2_check_fade_out,d0
                bsr     sound_handler
                tst.w   d0
                bne.s   intro_song_done
                moveq   #5,d1
                moveq   #cm2_play_song,d0
                bsr     sound_handler
                st      intro_song_active

intro_song_done:cmpi.w  #2,instctr
                bhs.s   inst1a
                bsr     putblock
                bsr     inst1text
                clr.w   newint
                addq.w  #1,instctr
                rts

inst1a:         cmpi.w  #7,instctr
                bne.s   inst1b
                cmpi.b  #space,key
                beq.s   inst1exit
                btst    #7,joy0
                bne.s   inst1exit
                btst    #7,joy1
                bne.s   inst1exit
                btst    #7,joykey
                bne.s   inst1exit
                cmpi.b  #undo,key
                beq.s   instexit
                rts

instexit:       move.l  #mineen-4,taalptr
inst1exit:      move.w  #7*32,newint
                move.w  #8,instctr

                rts

inst1b:         addq.w  #1,instctr
                cmpi.w  #15,instctr
                beq.s   inst1c
                rts

inst1c:         movea.l taalptr,a0
                addq.l  #4,a0
                tst.l   (a0)
                bmi.s   inst1d
                move.l  a0,taalptr
                clr.w   instctr
                rts

inst1d:         move.w  #beginmode,gamestate
                movea.l screenx,a0
                moveq   #0,d1
                move.w  #3999,d0
inst_cls:       move.l  d1,(a0)+
                move.l  d1,(a0)+
                move.l  d1,(a0)+
                move.l  d1,(a0)+
                dbra    d0,inst_cls

                tst.b   intro_song_active
                beq.s   back_2_base
                moveq   #cm2_restore_song,d0
                bsr     sound_handler
back_2_base:    tst.b   no_intro_activate
                bne.s   back_2_reality
                moveq   #4,d1
                moveq   #cm2_fade_in_song,d0
                bsr     sound_handler
                st      no_intro_activate
back_2_reality:
                rts

putblock:       lea     iblok,a0
                movea.l screen,a1
                moveq   #0,d1
                moveq   #123,d0         ;123
pb_loop:        movem.l (a0)+,d2-d7/a2-a4
                move.l  d2,72(a1)
                move.l  d2,144(a1)
                move.l  d2,(a1)
                move.l  d1,76(a1)
                move.l  d1,148(a1)
                move.l  d1,4(a1)
                move.l  d3,80(a1)
                move.l  d3,152(a1)
                move.l  d3,8(a1)
                move.l  d1,84(a1)
                move.l  d1,156(a1)
                move.l  d1,12(a1)
                move.l  d4,88(a1)
                move.l  d4,16(a1)
                move.l  d1,92(a1)
                move.l  d1,20(a1)
                move.l  d5,96(a1)
                move.l  d5,24(a1)
                move.l  d1,100(a1)
                move.l  d1,28(a1)
                move.l  d6,104(a1)
                move.l  d6,32(a1)
                move.l  d1,108(a1)
                move.l  d1,36(a1)
                move.l  d7,112(a1)
                move.l  d7,40(a1)
                move.l  d1,116(a1)
                move.l  d1,44(a1)
                move.l  a2,120(a1)
                move.l  a2,48(a1)
                move.l  d1,124(a1)
                move.l  d1,52(a1)
                move.l  a3,128(a1)
                move.l  a3,56(a1)
                move.l  d1,132(a1)
                move.l  d1,60(a1)
                move.l  a4,136(a1)
                move.l  a4,64(a1)
                move.l  d1,140(a1)
                move.l  d1,68(a1)
                lea     160(a1),a1
                dbra    d0,pb_loop

                lea     iblok,a0
                moveq   #75,d0          ;123
pb_loop1:       movem.l (a0)+,d2-d7/a2-a4
                move.l  d2,72(a1)
                move.l  d2,144(a1)
                move.l  d2,(a1)
                move.l  d1,76(a1)
                move.l  d1,148(a1)
                move.l  d1,4(a1)
                move.l  d3,80(a1)
                move.l  d3,152(a1)
                move.l  d3,8(a1)
                move.l  d1,84(a1)
                move.l  d1,156(a1)
                move.l  d1,12(a1)
                move.l  d4,88(a1)
                move.l  d4,16(a1)
                move.l  d1,92(a1)
                move.l  d1,20(a1)
                move.l  d5,96(a1)
                move.l  d5,24(a1)
                move.l  d1,100(a1)
                move.l  d1,28(a1)
                move.l  d6,104(a1)
                move.l  d6,32(a1)
                move.l  d1,108(a1)
                move.l  d1,36(a1)
                move.l  d7,112(a1)
                move.l  d7,40(a1)
                move.l  d1,116(a1)
                move.l  d1,44(a1)
                move.l  a2,120(a1)
                move.l  a2,48(a1)
                move.l  d1,124(a1)
                move.l  d1,52(a1)
                move.l  a3,128(a1)
                move.l  a3,56(a1)
                move.l  d1,132(a1)
                move.l  d1,60(a1)
                move.l  a4,136(a1)
                move.l  a4,64(a1)
                move.l  d1,140(a1)
                move.l  d1,68(a1)
                lea     160(a1),a1
                dbra    d0,pb_loop1
                rts

inst1text:      movea.l taalptr,a0
                movea.l (a0),a0
                movea.l screen,a1
                lea     160*35(a1),a1   ; teksthoogte
in_loop1:       movea.l a1,a3
                moveq   #0,d0
                move.b  (a0)+,d0
                adda.w  d0,a1
                lea     481(a1),a5      ; voor schaduw
                btst    #0,d0
                beq.s   in_loop0
                addq.l  #6,a5
in_loop0:       moveq   #0,d0
                move.b  (a0)+,d0
                bmi     in_exit
                cmp.b   #27,d0          ;komma
                beq.s   in_komma
                cmp.b   #38,d0          ;g
                beq.s   in_komma
                cmp.b   #47,d0          ;p
                beq.s   in_komma
                cmp.b   #48,d0          ;q
                beq.s   in_komma
                cmp.b   #56,d0          ;y
                bne.s   in_nok
in_komma:       lea     160(a1),a1
                lea     160(a5),a5
in_nok:         move.w  d0,d1
                move.w  d1,d4
                lea     font,a2
                adda.w  d0,a2
                add.w   d0,d0
                adda.w  d0,a2
                add.w   d0,d0
                adda.w  d0,a2
                lea     fontmask,a4
                adda.w  d1,a4
                lsl.w   #3,d1
                adda.w  d1,a4

                move.b  (a4)+,d0
                and.b   d0,(a1)
                and.b   d0,2(a1)
                not.b   d0
                move.b  d0,6(a5)

                move.b  (a4)+,d0
                and.b   d0,160(a1)
                and.b   d0,162(a1)
                not.b   d0
                move.b  d0,166(a5)
                move.b  (a2)+,d0
                or.b    d0,164(a1)

                move.b  (a4)+,d0
                and.b   d0,320(a1)
                and.b   d0,322(a1)
                not.b   d0
                move.b  d0,326(a5)
                move.b  (a2)+,d0
                or.b    d0,324(a1)

                move.b  (a4)+,d0
                and.b   d0,480(a1)
                and.b   d0,482(a1)
                not.b   d0
                move.b  d0,486(a5)
                move.b  (a2)+,d0
                or.b    d0,484(a1)


                move.b  (a4)+,d0
                and.b   d0,640(a1)
                and.b   d0,642(a1)
                not.b   d0
                move.b  d0,646(a5)
                move.b  (a2)+,d0
                or.b    d0,644(a1)

                move.b  (a4)+,d0
                and.b   d0,800(a1)
                and.b   d0,802(a1)
                not.b   d0
                move.b  d0,806(a5)
                move.b  (a2)+,d0
                or.b    d0,804(a1)

                move.b  (a4)+,d0
                and.b   d0,960(a1)
                and.b   d0,962(a1)
                not.b   d0
                move.b  d0,966(a5)
                move.b  (a2)+,d0
                or.b    d0,964(a1)

                move.b  (a4)+,d0
                and.b   d0,1120(a1)
                and.b   d0,1122(a1)
                not.b   d0
                move.b  d0,1126(a5)
                move.b  (a2)+,d0
                or.b    d0,1124(a1)

                move.b  (a4)+,d0
                and.b   d0,1280(a1)
                and.b   d0,1282(a1)
                not.b   d0
                move.b  d0,1286(a5)

                cmp.b   #27,d4          ;komma
                beq.s   in_sub
                cmp.b   #38,d4          ;g
                beq.s   in_sub
                cmp.b   #47,d4          ;p
                beq.s   in_sub
                cmp.b   #48,d4          ;q
                beq.s   in_sub
                cmp.b   #56,d4          ;y
                bne.s   in_nosub
in_sub:         lea     -160(a1),a1
                lea     -160(a5),a5
in_nosub:
                move.l  a1,d7
                btst    #0,d7
                beq.s   in_not
                addq.w  #7,a1
                addq.w  #1,a5
                bra     in_loop0
in_not:         addq.w  #1,a1
                addq.w  #7,a5
                bra     in_loop0
in_exit:        lea     160*11(a3),a1
                tst.b   (a0)
                bpl     in_loop1
                rts


inst:         ds.w 1                    ;bss
instctr:      ds.w 1
taalptr:      ds.l 1

insteng:      dc.l inst1eng,inst2eng,inst3eng,inst4eng,inst5eng,inst6eng,inst7eng,inst8eng,-1
instfra:      dc.l inst1fra,inst2fra,inst3fra,inst4fra,inst5fra,inst6fra,inst7fra,-1
instger:      dc.l inst1ger,inst2ger,inst3ger,inst4ger,inst5ger,inst6ger,inst7ger,-1
instjiv:      dc.l inst1jiv,inst2jiv,inst3jiv,inst4jiv,inst5jiv,inst6jiv,inst7jiv,inst8jiv,-1
instned:      dc.l inst1ned,inst2ned,inst3ned,inst4ned,inst5ned,inst6ned,inst7ned,inst8ned
mineen:       dc.l -1

              endpart
              >PART 'Muziek'
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;
; Chipmon2¿ Sound Handler v.1.0ž
; ½1993 by B.A.T from -=>SyNeRgY<=-
;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; handler:      function number in d0.w.
;               parameters in d1.w (FOR NOW !)
;               all regs are saved except for d0.l (used for return values)
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; functions:
;               function 0: Initialize Sound System.
;                           In:  -
;                           Out: d0.l -> pointer to VBL handler
;
;               function 1: Play song.
;                           In:  d1.w -> song number
;                           Out: -
;
;               function 2: Fade out song. Starts fade out.
;                           In:  d1.w -> fade out speed
;                           Out: -
;
;               function 3: Fade in song. Starts fade in.
;                           In:  d1.w -> fade in speed
;                           Out: -
;
;               function 4: Fade out check.
;                           In:  -
;                           Out: d0.l -> 0=fader done, <>0=fader busy
;
;               function 5: Fade in check.
;                           In:  -
;                           Out: d0.l -> 0=fader done, <>0=fader busy
;
;               function 6: Riedel check. (1 pattern tunes)
;                           In:  -
;                           Out: d0.l -> 0=Riedel done, <>0=Riedel busy
;
;               function 7: Save song.
;                           In:  -
;                           Out: -
;
;               function 8: Restore song.
;                           In:  -
;                           Out: -
;
;               function 9: System shutdown.
;                           In:  -
;                           Out: -
;

cm2_initialize equ 0
cm2_play_song equ 1
cm2_fade_out_song equ 2
cm2_fade_in_song equ 3
cm2_check_fade_out equ 4
cm2_check_fade_in equ 5
cm2_check_riedel equ 6
cm2_save_song equ 7
cm2_restore_song equ 8
cm2_shutdown  equ 9

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; function 0 only to be called once at start up. Never again, wow !
; function 2 best value for fade out is +/- 10
; function 3 best value for fade in is +/- 6
; function 6 only works with riedeltjes (1 pattern tunes), you are
;            warned !
; function 7 saves values over the previous one !
; function 8 restores only the last saved song !
;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; INTERNAL INFO: DO 'NOT' USE THESE VALUES !!!
;                   -----
; player:       cm2+0  = relocate song. (a0.l song ptr)
;               cm2+4  = init song in replayer. (a0.l song ptr, d0.w position)
;               cm2+8  = play song (VBL routine)
;               cm2+12 = stop song (clears volume registers)
;               cm2+16 = set general volume. (d0.w 0-15)
;               cm2+20 = save internal registers to a0.l
;               cm2+24 = restore internal register from a0.l
;               cm2+28 = pattern mode flag. (<>0 = pattern mode on)
;               cm2+29 = no play flag. (<>0 = no replay)
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;


;- Constants -------------------------------------------------------;

max_functions equ 10
max_songs     equ 12


;- Sound Handler ---------------------------------------------------;

sound_handler:  movem.l d1-a6,-(sp)
                cmp.w   #max_functions,d0
                bge.s   no_function
                add.w   d0,d0
                move.w  function_list(pc,d0.w),d0
                jsr     function_list(pc,d0.w)
no_function:    movem.l (sp)+,d1-a6
                rts

function_list:dc.w init_songs-function_list ;0
              dc.w play_song-function_list ;1
              dc.w fade_o_song-function_list ;2
              dc.w fade_i_song-function_list ;3
              dc.w fade_o_check-function_list ;4
              dc.w fade_i_check-function_list ;5
              dc.w riedel_check-function_list ;6
              dc.w save_song-function_list ;7
              dc.w rest_song-function_list ;8
              dc.w shutdown-function_list ;9

;- FUNCTION 0: Relocate all songs in song list ---------------------;

init_songs:     lea     sng_list,a6     ;a6 not used in reloc!
                move.w  #max_songs-1,d2 ;d2 not used in reloc!
reloc_loop:     movea.l (a6)+,a0        ;fetch song-file pointer
                movea.l (a6)+,a1
                jsr     (a1)            ;reloc call
                dbra    d2,reloc_loop   ;next song-file
reloc_done:
                st      cmm2+29         ;disable player
                st      cmm22+29
                move.l  #cm2_vbl,d0     ;vbl pointer
                rts


;- FUNCTION 1: Play song -------------------------------------------;

play_song:      st      cmm2+29         ;disable player
                st      cmm22+29
                lea     riedel_list,a0  ;song info's
                lea     sng_list,a1     ;song pointers
                moveq   #0,d0           ;for .w offset
                moveq   #0,d2           ;for .w offset
                mulu    #3,d1           ;size song info blocks
                move.b  0(a0,d1.w),d2   ;song number
                move.b  1(a0,d1.w),d0   ;position start
                move.b  2(a0,d1.w),cmm2+28 ;pattern_play flag
                move.b  2(a0,d1.w),cmm22+28
                movea.l 0(a1,d2.w),a0   ;song file pointer
                movea.l 4(a1,d2.w),a1
                move.l  a1,cm2_routine
                jsr     4(a1)           ;init music in player
                move.l  #dummy_rout,fade_routine ;init VBL
                move.w  #15,current_volume ;volume at max
                sf      cmm2+29         ;enable player
                sf      cmm22+29
                rts


;- FUNCTION 2: Fade out song ---------------------------------------;

fade_o_song:    move.w  d1,fade_delay
                move.w  d1,fade_speed
                move.l  #fade_out,fade_routine ;install fade in VBL
                move.w  #15,current_volume ;DIRTY
                rts


;- FUNCTION 3: Fade in song ----------------------------------------;

fade_i_song:    move.w  d1,fade_delay
                move.w  d1,fade_speed
                move.l  #fade_in,fade_routine ;install fade in VBL
                clr.w   current_volume  ;DIRTY
                rts


;- FUNCTION 4: Fade out done check ---------------------------------;

fade_o_check:   tst.w   current_volume  ;volume at min ?
                beq.s   fade_fin        ;if so -> fade out done
                moveq   #-1,d0          ;mark: fade out busy
                rts

fade_fin:       move.l  #dummy_rout,fade_routine ;remove fader
                moveq   #0,d0           ;mark: fade out done
                rts


;- FUNCTION 5: Fade in done check ----------------------------------;

fade_i_check:   cmpi.w  #15,current_volume ;volume at max ?
                beq.s   fade_fin        ;if so -> fade in done
                moveq   #-1,d0          ;mark: fade in busy
                rts


;- FUNCTION 6: Riedel end check ------------------------------------;

riedel_check:   tst.b   cmm2+29         ;player disabled (DIRTY)
                bne.s   riedel_done     ;if so -> riedel done
                moveq   #-1,d0          ;mark: riedel busy
                rts
riedel_done:    moveq   #0,d0           ;mark: riedel done
                rts


;- FUNCTION 7: Save song registers ---------------------------------;

save_song:
;                move.l  #rte,$00000070.w
;                move    #$2700,sr
;                illegal

                st      cmm2+29         ;disable player
                st      cmm22+29
                lea     temp_registers,a0 ;Register storage
                bsr     cmm2+20         ;save song
                lea     temp_registers2,a0
                bsr     cmm22+20
                sf      cmm2+29         ;enable player
                sf      cmm22+29
                rts


;- FUNCTION 8: Restore song registers ------------------------------;

rest_song:                              ;illegal
                st      cmm2+29         ;disable player
                st      cmm22+29
                lea     temp_registers,a0 ;Register storage
                bsr     cmm2+24         ;restore song
                lea     temp_registers2,a0
                bsr     cmm22+24
                sf      cmm2+28         ;disable riedel gedoe
                sf      cmm22+28
                clr.w   current_volume  ;
                sf      cmm2+29         ;enable player
                sf      cmm22+29
                rts

;- FUNCTION 9: System Shutdown -------------------------------------;

shutdown:       st      cmm2+29
                st      cmm22+29
                bsr     cmm2+12
                bsr     cmm22+12
                rts

;- Other Routines --------------------------------------------------;

cm2_vbl:        movem.l d0-a6,-(sp)
                subq.w  #1,fade_delay   ;delay fade
                bpl.s   no_fade
                move.w  fade_speed,fade_delay
                movea.l fade_routine(pc),a0 ;call possible fader
                jsr     (a0)
no_fade:        movea.l cm2_routine,a0
                jsr     8(a0)           ;do play
                movem.l (sp)+,d0-a6
                rts

cm2_routine:  dc.l cmm2

fade_routine: dc.l dummy_rout

fade_in:        move.w  current_volume,d0
                cmp.w   #15,d0
                beq.s   dummy_rout
                addq.w  #1,d0
fade_on:        move.w  d0,current_volume
                movea.l cm2_routine,a0
                jsr     16(a0)
;                bsr     cmm2+16         ;set volume
;                bsr     cmm22+16
dummy_rout:     rts

fade_out:       move.w  current_volume,d0
                beq.s   dummy_rout
                subq.w  #1,d0
                bra.s   fade_on


;-------------------------------------------------------------------;

;Section Data

sng_list:     dc.l song1,cmm2
              dc.l song2,cmm2
              dc.l song3,cmm2
              dc.l song4,cmm2
              dc.l song5,cmm2
              dc.l song6,cmm2
              dc.l song7,cmm2
              dc.l song8,cmm2
              dc.l song9,cmm22
              dc.l song10,cmm22
              dc.l song11,cmm22
              dc.l song12,cmm22

riedel_list:  dc.b 0*8,0,-65281         ;0 land selection songs
              dc.b 0*8,1,-65281         ;1
              dc.b 0*8,2,-65281         ;2
              dc.b 0*8,3,-65281         ;3
              dc.b 0*8,4,-65281         ;4
              dc.b 0*8,5,0              ;5 text song * fin
              dc.b 1*8,0,0              ;6 intro song * fin
              dc.b 2*8,0,0              ;7 crap3 * fin
              dc.b 3*8,0,0              ;8 crap4
              dc.b 4*8,1,0              ;9 end song * fin
              dc.b 5*8,0,0              ;10 last levels *fin
              dc.b 4*8,0,-65281         ;11 game over * fin
              dc.b 6*8,0,0              ;12 level2 *fin
              dc.b 7*8,0,0              ;13 level3 *fin
              dc.b 8*8,0,0              ;14 crap1 *fin
              dc.b 9*8,0,0              ;15 crap2 *fin
              dc.b 10*8,0,0             ;16 crap3 *fin
              dc.b 11*8,0,0             ;17 crap4 *fin
              even

;Section BSS

current_volume:ds.w 1
fade_speed:   ds.w 1
fade_delay:   ds.w 1
temp_registers:ds.b 150                 ;(iets in die richting)
temp_registers2:ds.b 150                ;(iets in die richting)

              endpart
              >PART 'End Sequence'

end_sequence:   cmpi.w  #endmode,gamestate
                beq.s   end_yes
                rts

end_yes:        cmpi.w  #1,end_timer
                beq     z_init
                tst.w   end_timer
                beq     z_vbl
                subq.w  #1,end_timer
                rts

end_timer:    ds.w 1

endcols:      dc.l $00020002,$00030003
              dc.l $00130013,$00440044
              dc.l $00240024,$00550055
              dc.l $00350035,$00660066
              dc.l $00460046,$00770077
              dc.l $00350035,$00660066
              dc.l $00240024,$00550055
              dc.l $00130013,$00440044
              dc.l $00020002,$00030003

***************************************************************************
***************************************************************************
* ___________________________________________________________________________
* INPUT NEEDED:-> a0: screenaddress active (visible) screen
*                 a1: screenaddress inactive screen
* ---------------------------------------------------------------------------

z_init:         bsr     init_pop
                lea     end_font,a0
                lea     movie_data,a1   ;fontje space
                bsr     depack
                clr.w   zscrl_cnt
                clr.w   zbuf_off
                move.l  #zend_txt_tab,zend_txt_ptr
                lea     zscrl_buf,a0
                moveq   #0,d1
                move.w  #19*20*4/8-1,d0
clrbuf:         move.l  d1,(a0)+
                move.l  d1,(a0)+
                dbra    d0,clrbuf
                lea     end_pal(pc),a0
                bsr     transformcolors0
                clr.w   newint
                subq.w  #1,end_timer

                cmpi.w  #9,new_song
                beq.s   no_9
                moveq   #4,d1
                moveq   #cm2_fade_out_song,d0
                bsr     sound_handler
                sf      startmusinactive
                move.w  #9,new_song
no_9:
                rts

z_vbl:          bsr     zscrl_text
                move.w  #72,newx
                btst    #7,joy0
                bne.s   end_end
                btst    #7,joy1
                bne.s   end_end
                btst    #7,joykey
                bne.s   end_end
                rts

end_end:        clr.w   newx
                move.w  #32*7,newint
                lea     player1x(pc),a0
                jsr     maybehigh
                lea     player2x(pc),a0
                jsr     maybehigh
                move.w  #endmode2,gamestate
                rts

init_pop:       lea     end_pop,a0
                movea.l screenx,a1
                bsr     depack
                movea.l screenx,a0
                lea     32000(a0),a1
                move.w  #200*160/8-1,d0
init_pop1:      move.l  (a0)+,(a1)+
                move.l  (a0)+,(a1)+
                dbra    d0,init_pop1
                rts

zscrl_text:     movea.l screen,a0
                addq.l  #4,a0           ; add till 2nd plane
                lea     movie_data,a1   ;fontje
                lea     zscrl_buf(pc),a2

                subq.w  #1,zscrl_cnt    ; check for buffer update y/n
                bpl.s   zscrl2

                move.w  #18,zscrl_cnt   ; do update buffer
                move.w  #0,zbuf_off

                movea.l zend_txt_ptr(pc),a3
                tst.b   (a3)
                bpl.s   zscrl3
                lea     zend_txt_tab(pc),a3

zscrl3:         move.w  #40-1,d7

zscrl4:         moveq   #0,d6           ; get bitmap-address of current char
                move.b  (a3)+,d6
                subi.w  #32,d6
                mulu    #19*2,d6
                lea     0(a1,d6.w),a4

                lea     (a2),a5

                move.w  #19-1,d6        ; put one character in buffer
zscrl5:         move.w  (a4)+,(a5)
                lea     80(a5),a5
                dbra    d6,zscrl5

                addq.l  #2,a2           ; set buf_ptr to next char

                dbra    d7,zscrl4

                move.l  a3,zend_txt_ptr ; store new text pointer


zscrl2:         movea.l zscrn_on(pc),a4
                lea     20*160+4(a4),a4

                lea     20*160(a0),a5
                move.w  #170-1,d0       ; scroll inactive screen
zscrl1:
z             set 0
              rept 20
                move.l  z+160(a4),z(a5)
z             set z+8
              endr
                lea     160(a4),a4
                lea     160(a5),a5
                dbra    d0,zscrl1

                adda.w  zbuf_off(pc),a2 ; go to right line in buffer
                lea     160*180(a0),a5  ; get screen pos for buffer copy
                move.w  #20-1,d7
zscrl6:         move.b  (a2)+,(a5)
                move.b  (a2)+,2(a5)
                move.b  (a2)+,1(a5)
                move.b  (a2)+,3(a5)
                addq.l  #8,a5
                dbra    d7,zscrl6

                addi.w  #80,zbuf_off    ; add til next line of buffer

                rts

zscrl_cnt:    ds.w 1
zscrl_buf:    ds.w 19*20*4
zbuf_off:     ds.w 1
zend_txt_ptr: ds.l 1

* tjeerd =  #$%
* eric   =  &*+
* joris  =  <=>

zend_txt_tab: dc.b '    C O N G R A T U L A T I O N S  !    '
              dc.b '                                        '
              dc.b '      YOU HAVE COMPLETED THE GAME!      '
              dc.b '                                        '
              dc.b '                                        '
              dc.b '                                        '
              dc.b '        SYNERGY HAS BROUGHT YOU:        '
              dc.b '                                        '
              dc.b '             C R A P M A N,             '
              dc.b '        THE GAME FOR REAL HEROES        '
              dc.b '                                        '
              dc.b '                                        '
              dc.b '                                        '
              dc.b '         FOR ALL CORRESPONDENCE         '
              dc.b '            PLEASE WRITE TO:            '
              dc.b '                                        '
              dc.b '                SYNERGY,                '
              dc.b '            STATENLAAN 104,             '
              dc.b '          NL-2582GV THE HAGUE,          '
              dc.b '            THE NETHERLANDS.            '
              dc.b '                                        '
              dc.b '                                        '
              dc.b '                                        '
              dc.b ' #$% TJEERD WANTS TO SAY THE FOLLOWING: '
              dc.b '                                        '
              dc.b '                                        '
              dc.b '   SO, YOU DECIDED YOU HAD TO FINISH    '
              dc.b "         THE GAME, DIDN'T YOU?          "
              dc.b ' OH WELL, CONGRATULATIONS ARE IN ORDER, '
              dc.b ' SO HAPPY BIRTHDAY, PERSON READING THIS.'
              dc.b '                                        '
              dc.b "      I'M WRITING THIS ON 30-12-93,     "
              dc.b '          AND THOUGH THE GAME           '
              dc.b '      SHOULD BE FINISHED TOMORROW,      '
              dc.b '   THERE ARE STILL SOME PROBLEMS LEFT.  '
              dc.b '                                        '
              dc.b '                                        '
              dc.b "    PERHAPS IT'S INTERESTING TO KNOW    "
              dc.b '          HOW THE GAME WAS MADE.        '
              dc.b ' THE GAME IS CODED IN ASSEMBLY LANGUAGE,'
              dc.b "      USING HISOFT'S GENST PACKAGE.     "
              dc.b ' A WEEK AGO, THE SOURCE WAS TRANSLATED  '
              dc.b '       INTO TURBOASSEMBLER FORMAT,      '
              dc.b ' TO REDUCE ASSEMBLY TIME BY 91 PERCENT. '
              dc.b '                                        '
              dc.b '   AT FIRST I HAD DRAWN SOME GRAPHICS   '
              dc.b '    TO GO WITH THE GAME, AND I STILL    '
              dc.b '     REMEMBER THE SUDDEN IMPROVEMENT    '
              dc.b '        IN COLORS AND SHAPE, WHEN       '
              dc.b ' ZANAC HAD REDRAWN MOST OF THE GRAPHICS.'
              dc.b '                                        '
              dc.b ' MUSIC ADDED A PERFECT FINISHING TOUCH. '
              dc.b "   UNFORTUNATELY, I DIDN'T HAVE TIME    "
              dc.b " TO FINISH IT, BUT B.A.T HAD SOME TIME  "
              dc.b "  AT THE END OF THE YEAR, SO HE CODED   "
              dc.b "     THE LAST BITS. THANKS, TOMMIE!     "
              dc.b "  THIS END SEQUENCE WAS ALSO CODED BY   "
              dc.b "SOMEONE ELSE, ZANAC TO BE EXACT, THANKS "
              dc.b "             TO YOU TOO!                "
              dc.b '                                        '
              dc.b "  GREETINGS TO ALL PEOPLE WHO LIKE ME.  "
              dc.b "                                        "
              dc.b "     GOODBYE, AND HAVE A NICE LIFE.     "
              dc.b '                                        '
              dc.b '                                        '
              dc.b '----------------------------------------'
              dc.b '                                        '
              dc.b '                                        '
              dc.b '  &*+ ERIC WANTS TO SAY THE FOLLOWING:  '
              dc.b '                                        '
              dc.b '                                        '
              dc.b '               THANKS TO:               '
              dc.b '          NATURE FOR ITS BEAUTY         '
              dc.b '                                        '
              dc.b '             MANY KISSES TO:            '
              dc.b '      MY LOVE AND BEST FRIEND FIONA     '
              dc.b '                                        '
              dc.b '           SPECIAL THANKS TO:           '
              dc.b '   B.A.T FOR PUTTING SO MUCH ENERGY     '
              dc.b '     INTO FINISHING THIS PRODUCT.       '
              dc.b '                                        '
              dc.b '           SCENE-GREETINGS TO:          '
              dc.b '                ODYSSEY                 '
              dc.b '                SENTRY                  '
              dc.b '                TOS-CREW                '
              dc.b '                DBA                     '
              dc.b '                SLEDGE                  '
              dc.b '                JOVIS                   '
              dc.b '                ECG                     '
              dc.b '                MC FLY                  '
              dc.b '                RESPECTABLES            '
              dc.b '                OMEGA                   '
              dc.b '                                        '
              dc.b '    REGARDS TO ALL TRUE ASTROLOGISTS    '
              dc.b '                                        '
              dc.b ' WELCOME COLLECTIVITY AS A WAY OF LIFE! '
              dc.b '                                        '
              dc.b '                                        '
              dc.b '----------------------------------------'
              dc.b '                                        '
              dc.b '                                        '
              dc.b ' <=> JORIS WANTS TO SAY THE FOLLOWING:  '
              dc.b '                                        '
              dc.b '            CONGRATULATIONS             '
              dc.b '      (THIS IS GETTING REPETATIVE)      '
              dc.b '                                        '
              dc.b "    I PERSONALLY THINK GOOD'OL CRAP     "
              dc.b '   SHOULD HAVE GONE FOR THE THAIBITCH,  '
              dc.b '                BUT HEY,                '
              dc.b '    SHE LOOKS LIKE A GOOD SHAG ANYWAY   '
              dc.b '                                        '
              dc.b '   THANKS TO B.A.T FOR YOU KNOW WHAT    '
              dc.b "  (MAKES YOU WONDER WHAT, DOESN'T IT?)  "
              dc.b '                                        '
              dc.b '            THANKS TO ZANAC             '
              dc.b '                                        '
              dc.b '   THANKS TO FRONT 242 FOR RELEASING    '
              dc.b ' 2 FUCKING PHENOMENAL ALBUMS THIS YEAR. '
              dc.b '                                        '
              dc.b ' THANKS TO YOU FOR WATCHING AND PLAYING '
              dc.b '        ANOTHER SYNERGY PRODUCT.        '
              dc.b '                                        '
              dc.b '            BYE FOR NOW...              '
              dc.b '                                        '
              dc.b '                                        '
              dc.b '        CANCER, A DISEASE TO SOME       '
              dc.b '        A WAY OF LIFE TO OTHERS..       '
              rept 25
              dc.b '                                        '
              endr
              dc.b -1

zscrn_on:     ds.l 1

end_pal:      dc.w $0000,$0000,$0002,$0003
              dc.w $0001,$0001,$0001,$0001
              dc.w $0046,$0046,$0046,$0046
              dc.w $0077,$0077,$0077,$0077

              path 'D:\CRAPMAN\END\'
end_pop:      ibytes 'END_POP.ATM'
end_font:     ibytes 'END_FONT.ATM'
              even
              endpart

              >PART 'Music Data'

              path 'D:\CRAPMAN\'
cmm2:         ibytes 'MUSIC\SCAVYCM2.MUS'
              even
cmm22:        ibytes 'MUSIC\CRAPY.MUS'
              even
song1:        ibytes 'MUSIC\LANDSEL.SNG' * fin
              even
song2:        ibytes 'MUSIC\CRAP2.SNG'  * fin
              even
song3:        ibytes 'MUSIC\CRAP3.SNG'  * fin
              even
song4:        ibytes 'MUSIC\CRAP4.SNG'
              even
song5:        ibytes 'MUSIC\GAME_END.SNG' * fin
              even
song6:        ibytes 'MUSIC\LAST.SNG'   * fin
              even
song7:        ibytes 'MUSIC\LEVEL2.SNG' * fin
              even
song8:        ibytes 'MUSIC\LEVEL3.SNG' * fin
              even
song9:        ibytes 'MUSIC\CRAP1.NEW'  * fin
              even
song10:       ibytes 'MUSIC\CRAP2.NEW'  * fin
              even
song11:       ibytes 'MUSIC\CRAP3.NEW'  * fin
              even
song12:       ibytes 'MUSIC\CRAP4.NEW'  * fin
              even

              endpart
              >PART 'Instructions Data'

              path 'D:\CRAPMAN\INSTTEXT.TXT\'

inst1ned:     ibytes 'NED1INST.BIN'
inst2ned:     ibytes 'NED2INST.BIN'
inst3ned:     ibytes 'NED3INST.BIN'
inst4ned:     ibytes 'NED4INST.BIN'
inst5ned:     ibytes 'NED5INST.BIN'
inst6ned:     ibytes 'NED6INST.BIN'
inst7ned:     ibytes 'NED7INST.BIN'
inst8ned:     ibytes 'NED8INST.BIN'

inst1ger:     ibytes 'GER1INST.BIN'
inst2ger:     ibytes 'GER2INST.BIN'
inst3ger:     ibytes 'GER3INST.BIN'
inst4ger:     ibytes 'GER4INST.BIN'
inst5ger:     ibytes 'GER5INST.BIN'
inst6ger:     ibytes 'GER6INST.BIN'
inst7ger:     ibytes 'GER7INST.BIN'

inst1eng:     ibytes 'ENG1INST.BIN'
inst2eng:     ibytes 'ENG2INST.BIN'
inst3eng:     ibytes 'ENG3INST.BIN'
inst4eng:     ibytes 'ENG4INST.BIN'
inst5eng:     ibytes 'ENG5INST.BIN'
inst6eng:     ibytes 'ENG6INST.BIN'
inst7eng:     ibytes 'ENG7INST.BIN'
inst8eng:     ibytes 'ENG8INST.BIN'

inst1fra:     ibytes 'FRA1INST.BIN'
inst2fra:     ibytes 'FRA2INST.BIN'
inst3fra:     ibytes 'FRA3INST.BIN'
inst4fra:     ibytes 'FRA4INST.BIN'
inst5fra:     ibytes 'FRA5INST.BIN'
inst6fra:     ibytes 'FRA6INST.BIN'
inst7fra:     ibytes 'FRA7INST.BIN'

inst1jiv:     ibytes 'JIV1INST.BIN'
inst2jiv:     ibytes 'JIV2INST.BIN'
inst3jiv:     ibytes 'JIV3INST.BIN'
inst4jiv:     ibytes 'JIV4INST.BIN'
inst5jiv:     ibytes 'JIV5INST.BIN'
inst6jiv:     ibytes 'JIV6INST.BIN'
inst7jiv:     ibytes 'JIV7INST.BIN'
inst8jiv:     ibytes 'JIV8INST.BIN'
              even
              endpart

              >PART 'music level list'
muslevels:    dc.w 5                    ;1
              dc.w 7                    ;2
              dc.w 12                   ;3
              dc.w 13                   ;4
              dc.w 14                   ;5
              dc.w 15                   ;6
              dc.w 16
              dc.w 17
              dc.w 5
              dc.w 7

              dc.w 12
              dc.w 13
              dc.w 14
              dc.w 15
              dc.w 16
              dc.w 17
              dc.w 5
              dc.w 7
              dc.w 12
              dc.w 13

              dc.w 14
              dc.w 15
              dc.w 16
              dc.w 17
              dc.w 5
              dc.w 7
              dc.w 12
              dc.w 13
              dc.w 14
              dc.w 15

              dc.w 16
              dc.w 17
              dc.w 5
              dc.w 7
              dc.w 12
              dc.w 13
              dc.w 14
              dc.w 15
              dc.w 16
              dc.w 17

              dc.w 5
              dc.w 7
              dc.w 12
              dc.w 13
              dc.w 14
              dc.w 10
              dc.w 10
              dc.w 10
              dc.w 10
              dc.w 10

              endpart

              >PART 'Filmpjes commentaar'
;mpjump:       dc.l crapman              ;0      ;
;              dc.l object               ;4      ; vast object not masked
;              dc.l objecttimed          ;8      ; object tijdje actief
;              dc.l objecttimedback      ;12     ; object na een tijdje actief
;              dc.l objectanim           ;16     ; animerend object not masked
;              dc.l objecttimedforthback ;20     ; tijdelijk object na een tijdje
;              dc.l objectmasked         ;24     ; vast object masked
;              dc.l objectmaskedtim      ;28     ; vast object tijdje actief
;              dc.l special7             ;32     ; oogjes voor duitsland
;              dc.l maskding             ;36     ;
;              dc.l omtim                ;40
;              dc.l shift                ;44     ; geshift & gemaskeerd object
;              dc.l objectored           ;48
;              dc.l objectanim2          ;52
;              dc.l objectanim3          ;56

* crapman              -> 1,3,4,5,7,8,10.
* object               -> 1,2,3,4,5,6,7,8,9,10
* objecttimed          -> 1,6.
* objecttimerback      -> 1,10.
* objectanim           -> 4,5,7,8.
* objecttimedforthback -> 3.
* objectmasked         -> 5.
* objectmaskedtim      -> 8.
* special7             -> 7.
* maskding             ->
* omtim                -> 8.
* shift                -> 6.
* objectored           ->
* objectanim2          -> 3.

mv_s          equ %00000000000000000000000000000000
mv_u          equ %00000000000000000000000000000001
mv_d          equ %00000000000000000000000000000010
mv_l          equ %00000000000000000000000000000100
mv_r          equ %00000000000000000000000000001000
mv_d_l        equ %00000000000000000000000000000000
mv_d_r        equ %00000000000000000000000000010000
mv_d_u        equ %00000000000000000000000000100000
mv_d_d        equ %00000000000000000000000000110000
mv_m_0        equ %00000000000000000000000000000000
mv_m_1        equ %00000000000000000000000001000000
mv_m_2        equ %00000000000000000000000010000000
mv_m_3        equ %00000000000000000000000011000000
mv_s1         equ %00000000000000000000000000000000
mv_s2         equ %00000000000000000000000100000000
mv_s3         equ %00000000000000000000001000000000
mv_s4         equ %00000000000000000000001100000000
mv_rot        equ %00000000000000000000010000000000
mv_rotdir     equ %00000000000000000000100000000000
mv_neat       equ %00000000000000000000000000000000
mv_deat       equ %00000000000000000001000000000000

; 0 - up, 1 - down, 2 - left, 3- right
; 4,5 - dir
; 6,7 - move
; 8,9 - spd
; 10 - CM draait
; 11 - Draairichting
; 12 - vreten aan
; 13 - vreet richting

              endpart

              path 'D:\CRAPMAN\MOVIES\'

              >PART 'Eerste filmpje  (Ned)'

glas1_x       equ 6
glas2_x       equ 7
glas1_y       equ 94
glas2_y       equ 94

movie1init:     move.w  #355,movietimer

                lea     act1dat,a0
                lea     movie_data,a1
                jsr     depack

** Achtergrond

                lea     movieblock,a0
                move.w  #4,(a0)         ;   routine
                move.w  #160*(45+14)+8,2(a0) ;   screen offset
                move.l  #movie_data+10*8+11*8+16,4(a0) ;data
                move.w  #141-14,8(a0)   ;   height
                move.w  #18,10(a0)      ;   length

* Volle glazen

                lea     movieblockl(a0),a0
                move.w  #8,(a0)
                move.w  #glas1_x*8+(glas1_y+1)*160,2(a0)
                move.l  #movie_data,4(a0)
                move.w  #9,8(a0)
                move.w  #1,10(a0)
                move.w  #60,12(a0)      ;timer

                lea     movieblockl(a0),a0
                move.w  #8,(a0)
                move.w  #glas2_x*8+(glas2_y+1)*160,2(a0)
                move.l  #movie_data,4(a0)
                move.w  #9,8(a0)
                move.w  #1,10(a0)
                move.w  #86,12(a0)

** Lege glazen

                lea     movieblockl(a0),a0
                move.w  #12,(a0)
                move.w  #glas1_x*8+glas1_y*160,2(a0)
                move.l  #movie_data+11*8,4(a0)
                move.w  #10,8(a0)
                move.w  #1,10(a0)
                move.w  #60,12(a0)

                lea     movieblockl(a0),a0
                move.w  #12,(a0)
                move.w  #glas2_x*8+glas2_y*160,2(a0)
                move.l  #movie_data+11*8,4(a0)
                move.w  #10,8(a0)
                move.w  #1,10(a0)
                move.w  #86,12(a0)

** Crapman

                lea     movieblockl(a0),a0
                move.w  #0,(a0)         ; soort
                move.w  #40,2(a0)       ; x
                move.w  #90,4(a0)       ; y
                move.w  #0,6(a0)        ; stat
                move.l  #movie1data0,8(a0) ; sequencepointer
                move.w  #0,12(a0)       ; timer

                rts

act1texttaal: dc.l act1ned
              dc.w 6
              dc.l act1eng
              dc.w 4
              dc.l act1fra
              dc.w 6
              dc.l act1dui
              dc.w 5
              dc.l act1jiv
              dc.w 7

act1titletaal:dc.l tit1ned
              dc.w 13
              dc.l tit1eng
              dc.w 8
              dc.l tit1fra
              dc.w 11
              dc.l tit1dui
              dc.w 13
              dc.l tit1jiv
              dc.w 14

act1text:     dc.l text1ned,text1eng,text1fra,text1dui,text1jiv

*                  1E ACTE
act1ned:      dc.b 1,14,-1,10,12,29,14
*                  SCENE 1
act1fra:      dc.b 28,12,14,23,14,-1,1
*                  AKTE 1
act1dui:      dc.b 10,20,29,14,-1,1
*                  ACT 1
act1eng:      dc.b 10,12,29,-1,1
*                  1ST SHOW
act1jiv:      dc.b 1,28,29,-1,28,17,24,32

*                  AFSCHEIDSFEEST
tit1ned:      dc.b 10,15,28,12,17,14,18,13,28,15,14,14,28,29
*                  FETE D'ADIEU
tit1fra:      dc.b 15,14,29,14,-1,13,39,10,13,18,14,30
*                  ABSCHIEDSTRUNK
tit1dui:      dc.b 10,11,28,12,17,18,14,13,28,29,27,30,23,20
*                  PARTYTIME
tit1eng:      dc.b 25,10,27,29,34,29,18,22,14
*                  PAAAAAAARTYYYYY
tit1jiv:      dc.b 25,10,10,10,10,10,10,10,27,29,34,34,34,34,34

text1eng:     ibytes 'ENG1TEXT.BIN'
text1dui:     ibytes 'GER1TEXT.BIN'
text1fra:     ibytes 'FRA1TEXT.BIN'
text1jiv:     ibytes 'JIV1TEXT.BIN'
text1ned:     ibytes 'NED1TEXT.BIN'
              even

act1dat:      ibytes 'ACT1.ATM'
              even

movie1data0:  dc.w m+%0001000000011000,53 ; loop
              dc.w m+%0001000000010000,10 ; stop
              dc.w m+%0001000000011000,16 ; loop
              dc.w m+%0001000000010000,10 ; stop
              dc.w m+%0001000000011000,41 ; loop
              dc.w m+%0001000000000100,0
              dc.w m+%0001000000011000,0
              dc.w m+%0000010001010000,1

*** track1.trk

o             equ 7

              dc.w 145+16,84+o
              dc.w 146+16,85+o
              dc.w 147+16,87+o
              dc.w 148+16,90+o
              dc.w 149+16,94+o
              dc.w 150+16,97+o
              dc.w 151+16,94+o
              dc.w 152+16,92+o
              dc.w 153+16,91+o
              dc.w 154+16,91+o
              dc.w 155+16,92+o
              dc.w 156+16,94+o
              dc.w 157+16,97+o
              dc.w 158+16,96+o
              dc.w 159+16,94+o
              dc.w 160+16,93+o
              dc.w 161+16,93+o
              dc.w 162+16,94+o
              dc.w 163+16,96+o
              dc.w 164+16,99+o
              dc.w 165+16,103+o
              dc.w 166+16,108+o
              dc.w 167+16,111+o
              dc.w 168+16,107+o
              dc.w 169+16,104+o
              dc.w 170+16,102+o
              dc.w 171+16,101+o
              dc.w 172+16,101+o
              dc.w 173+16,102+o
              dc.w 174+16,104+o
              dc.w 175+16,107+o
              dc.w 176+16,111+o
              dc.w 177+16,109+o
              dc.w 178+16,106+o
              dc.w 179+16,104+o
              dc.w 180+16,103+o
              dc.w 181+16,103+o
              dc.w 182+16,104+o
              dc.w 183+16,106+o
              dc.w 184+16,109+o
              dc.w 185+16,113+o
              dc.w 186+16,118+o
              dc.w 187+16,124+o
              dc.w 188+16,122+o
              dc.w 189+16,117+o
              dc.w 190+16,113+o
              dc.w 191+16,110+o
              dc.w 192+16,108+o
              dc.w 193+16,107+o
              dc.w 194+16,107+o
              dc.w 195+16,108+o
              dc.w 196+16,110+o
              dc.w 197+16,113+o
              dc.w 198+16,117+o
              dc.w 199+16,122+o
              dc.w 200+16,128+o
              dc.w 201+16,135+o
              dc.w 202+16,138+o
              dc.w 203+16,132+o
              dc.w 204+16,127+o
              dc.w 205+16,123+o
              dc.w 206+16,120+o
              dc.w 207+16,118+o
              dc.w 208+16,117+o
              dc.w 209+16,117+o
              dc.w 210+16,118+o
              dc.w 211+16,120+o
              dc.w 212+16,123+o
              dc.w 213+16,127+o
              dc.w 214+16,132+o
              dc.w 215+16,138+o
              dc.w 216+16,136+o
              dc.w 217+16,131+o
              dc.w 218+16,127+o
              dc.w 219+16,124+o
              dc.w 220+16,122+o
              dc.w 221+16,121+o
              dc.w 222+16,121+o
              dc.w 223+16,122+o
              dc.w 224+16,124+o
              dc.w 225+16,127+o
              dc.w 226+16,131+o
              dc.w 227+16,136+o
              dc.w 228+16,139+o
              dc.w 229+16,135+o
              dc.w 230+16,132+o
              dc.w 231+16,130+o
              dc.w 232+16,129+o
              dc.w 233+16,129+o
              dc.w 234+16,130+o
              dc.w 235+16,132+o
              dc.w 236+16,135+o
              dc.w 237+16,139+o
              dc.w 238+16,137+o
              dc.w 239+16,134+o
              dc.w 240+16,132+o
              dc.w 241+16,131+o
              dc.w 242+16,131+o
              dc.w 243+16,132+o
              dc.w 244+16,134+o
              dc.w 245+16,137+o
              dc.w 246+16,139+o
              dc.w 247+16,137+o
              dc.w 248+16,136+o
              dc.w 249+16,136+o
              dc.w 250+16,137+o
              dc.w 251+16,139+o
              dc.w 252+16,139+o
              dc.w 253+16,138+o
              dc.w 254+16,138+o
              dc.w 255+16,139+o
***
              dc.w m+%0000000001110000,1000

              endpart
              >PART 'Tweede filmpje  (Bel)'
piss          equ 0
act2_pic      equ piss+1*8*40*4

movie2init:
                move.w  #360+32*2,movietimer

                lea     act2dat,a0
                lea     movie_data,a1
                jsr     depack

                lea     movieblock,a0
                move.w  #4,(a0)
                move.w  #50*160+4*8,2(a0)
                move.l  #movie_data+act2_pic,4(a0)
                move.w  #109-1,8(a0)
                move.w  #11,10(a0)

                lea     movieblockl(a0),a0
                move.w  #56,(a0)        ;                object anim 3
                move.w  #90*160+9*8,2(a0) ;              screen add
                move.l  #movie_data+piss,4(a0) ;         gfx data
                move.w  #40-1,8(a0)     ;                y size -1
                move.w  #1,10(a0)       ;                x columns
                move.w  #3,12(a0)       ;                frame delay
                move.w  #1*8*40*3,14(a0) ;               offset
                move.l  #piss_track2,16(a0) ;            anim track
                move.w  #-84-32-35,20(a0)

                lea     movieblockl(a0),a0
                move.w  #56,(a0)        ;                object anim 3
                move.w  #90*160+9*8,2(a0) ;              screen add
                move.l  #movie_data+piss,4(a0) ;         gfx data
                move.w  #40-1,8(a0)     ;                y size -1
                move.w  #1,10(a0)       ;                x columns
                move.w  #3,12(a0)       ;                frame delay
                move.w  #1*8*40*3,14(a0) ;               offset
                move.l  #piss_track,16(a0) ;             anim track
                move.w  #-84-5,20(a0)


                lea     movieblockl(a0),a0
                move.w  #0,(a0)         ; soort
                move.w  #14*16,2(a0)    ; x
                move.w  #134,4(a0)      ; y
                move.w  #0,6(a0)        ; stat
                move.l  #movie2data0,8(a0) ; sequencepointer
                move.w  #0,12(a0)       ; timer

                rts

piss_track:   dc.l piss_trackx          ; 0 track ptr
              dc.w 0                    ; 4 repeat ctr
              dc.w 1                    ; 6 repeat cnt
              dc.w 0                    ; 8 repeat delay ctr
              dc.w 1                    ;10 repeat delay cnt

piss_track2:  dc.l piss_trackx
              dc.w 0,1,0,1

piss_trackx:
              rept 3
              dc.w 1*8*40*0             ;12 track
              dc.w 1*8*40*1
              dc.w 1*8*40*2
              endr
              dc.w -1

movie2data0:  dc.w m|mv_l|mv_d_l|mv_m_0|mv_s1|mv_deat,84+33
              dc.w m|mv_s|mv_d_r|mv_m_2|mv_s1|mv_neat,30
              dc.w m|mv_l|mv_d_l|mv_m_2|mv_s1|mv_deat,33
              dc.w m|mv_s|mv_d_r|mv_m_2|mv_s1|mv_neat,30
              dc.w m|mv_r|mv_d_r|mv_m_2|mv_s1|mv_deat,33+33+32
              dc.w m|mv_s|mv_d_l|mv_m_2|mv_s1|mv_neat,30
              dc.w m|mv_r|mv_d_r|mv_m_2|mv_s2|mv_deat,26
              dc.w m|mv_s|mv_d_r|mv_m_2|mv_s1|mv_deat,2000

act2texttaal: dc.l act2ned
              dc.w 6
              dc.l act2eng
              dc.w 4
              dc.l act2fra
              dc.w 6
              dc.l act2dui
              dc.w 5
              dc.l act2jiv
              dc.w 7

act2titletaal:dc.l tit2ned
              dc.w 15
              dc.l tit2eng
              dc.w 19
              dc.l tit2fra
              dc.w 10
              dc.l tit2ger
              dc.w 18
              dc.l tit2jiv
              dc.w 15

act2text:     dc.l text2ned,text2eng,text2fra,text2ger,text2jiv

*                  2E ACTE
act2ned:      dc.b 2,14,-1,10,12,29,14
*                  SCENE 2
act2fra:      dc.b 28,12,14,23,14,-1,2
*                  AKTE 2
act2dui:      dc.b 10,20,29,14,-1,2
*                  ACT 2
act2eng:      dc.b 10,12,29,-1,2
*                  2ND SHOW
act2jiv:      dc.b 2,23,13,-1,28,17,24,32

*                  ERGENS IN BELGIE
tit2ned:      dc.b 14,27,16,14,23,28,-1,18,23,-1,11,14,21,16,18,14
*                  EN BELGIQUE
tit2fra:      dc.b 14,23,-1,11,14,21,16,18,26,30,14
*                  IRGENDWO IN BELGIEN
tit2ger:      dc.b 18,27,16,14,23,13,32,24,-1,18,23,-1,11,14,21,16,18,14,23
*                  SOMEWHERE IN BELGIUM
tit2eng:      dc.b 28,24,22,14,32,17,14,27,14,-1,18,23,-1,11,14,21,16,18,30,22
*                  DOWNTOWN BELGIUM
tit2jiv:      dc.b 13,24,32,23,29,24,32,23,-1,11,14,21,16,18,30,22

text2fra:     ibytes 'FRA2TEXT.BIN'
text2ger:     ibytes 'GER2TEXT.BIN'
text2eng:     ibytes 'ENG2TEXT.BIN'
text2jiv:     ibytes 'JIV2TEXT.BIN'
text2ned:     ibytes 'NED2TEXT.BIN'
              even

act2dat:      ibytes 'ACT2.ATM'

              endpart
              >PART 'Derde filmpje   (Fra)'

vraagteken    equ 0
anim_female   equ vraagteken+29*16
act3_pic      equ anim_female+16*23*16

movie3init:     move.w  #367,movietimer

                lea     act3dat,a0
                lea     movie_data,a1
                jsr     depack

** Achtergrond

                lea     movieblock,a0
                move.w  #4,(a0)
                move.w  #60*160+2*8,2(a0)
                move.l  #movie_data+act3_pic,4(a0)
                move.w  #95-1,8(a0)
                move.w  #16,10(a0)

** Animation?

                lea     movieblockl(a0),a0
                move.w  #20,(a0)
                move.w  #101*160+13*8,2(a0)
                move.l  #movie_data+vraagteken,4(a0)
                move.w  #29-1,8(a0)
                move.w  #2,10(a0)
                move.w  #193-75+40,12(a0)
                move.w  #70,16(a0)

** Animation female

                lea     movieblockl(a0),a0
                move.w  #52,(a0)
                move.w  #13*8+131*160,2(a0)
                move.l  #movie_data+anim_female,4(a0)
                move.w  #23-1,8(a0)     ;height
                move.w  #2,10(a0)       ;width
                move.w  #16*23,12(a0)   ;frame size
                clr.w   14(a0)          ;frame ctr
                move.w  #16*23*16,16(a0) ;max frame size
                move.w  #3,18(a0)       ;frame delay
                move.w  #100,20(a0)     ;frame delay start

** Crapman

                lea     movieblockl(a0),a0
                move.w  #0,(a0)         ; soort
                move.w  #48,2(a0)       ; x
                move.w  #138,4(a0)      ; y
                move.w  #0,6(a0)        ; stat
                move.l  #movie3data0,8(a0) ; sequencepointer
                move.w  #0,12(a0)       ; timer

                rts

act3texttaal: dc.l act3ned
              dc.w 6
              dc.l act3eng
              dc.w 4
              dc.l act3fra
              dc.w 6
              dc.l act3dui
              dc.w 5
              dc.l act3jiv
              dc.w 7

act3titletaal:dc.l tit3ned
              dc.w 16
              dc.l tit3eng
              dc.w 8
              dc.l tit3fra
              dc.w 8
              dc.l tit3dui
              dc.w 12
              dc.l tit3jiv
              dc.w 11

act3text:     dc.l text3ned,text3eng,text3fra,text3ger,text3jiv

act3dat:      ibytes 'ACT3.ATM'

*                  3E ACTE
act3ned:      dc.b 3,14,-1,10,12,29,14
*                  AKTE 3
act3dui:      dc.b 10,20,29,14,-1,3
*                  SCENE 3
act3fra:      dc.b 28,12,14,23,14,-1,3
*                  ACT 3
act3eng:      dc.b 10,12,29,-1,3
*                  3RD SHOW
act3jiv:      dc.b 3,27,13,-1,28,17,24,32

*                  EEN DROOMVAKANTIE
tit3ned:      dc.b 14,14,23,-1,13,27,24,24,22,31,10,20,10,23,29,18,14
*                  EN FRANCE
tit3fra:      dc.b 14,23,-1,15,27,10,23,12,14
*                  IN FRANKREICH
tit3dui:      dc.b 18,23,-1,15,27,10,23,20,27,14,18,12,17
*                  IN FRANCE
tit3eng:      dc.b 18,23,-1,15,27,10,23,12,14
*                  FROG COUNTRY
tit3jiv:      dc.b 15,27,24,16,-1,12,24,30,23,29,27,34

text3eng:     ibytes 'ENG3TEXT.BIN'
text3ger:     ibytes 'GER3TEXT.BIN'
text3fra:     ibytes 'FRA3TEXT.BIN'
text3jiv:     ibytes 'JIV3TEXT.BIN'
text3ned:     ibytes 'NED3TEXT.BIN'
              even

movie3data0:  dc.w m|mv_r|mv_d_r|mv_m_0|mv_s1|mv_deat,60
              dc.w m|mv_s|mv_d_r|mv_m_1|mv_s1|mv_neat,6
              dc.w m|mv_s|mv_d_r|mv_m_2|mv_s1|mv_neat,7
              dc.w m|mv_s|mv_d_r|mv_m_3|mv_s1|mv_neat,15
              dc.w m|mv_r|mv_d_r|mv_m_0|mv_s2|mv_deat,53

              dc.w m|mv_s|mv_d_r|mv_m_0|mv_s1|mv_deat,30
              dc.w m|mv_s|mv_d_l|mv_m_0|mv_s1|mv_deat,15
              dc.w m|mv_s|mv_d_u|mv_m_0|mv_s1|mv_deat,15
              dc.w m|mv_s|mv_d_d|mv_m_0|mv_s1|mv_deat,15
              dc.w m|mv_s|mv_d_r|mv_m_0|mv_s1|mv_deat,15
              dc.w m|mv_l|mv_d_l|mv_m_0|mv_s2|mv_deat,(60+53*2)/2

              dc.w m|mv_s|mv_d_l|mv_m_0|mv_s1|mv_neat,2000

              endpart
              >PART 'Vierde filmpje  (Spa)'

feet          equ 0
act4_crap     equ feet+3*8*7*2
honker        equ act4_crap+1*8*15*4
act4_pic      equ honker+2*8*16*3

honk_delay    equ 5
start_speed   equ 32+honk_delay*3+1

movie4init:     move.w  #200,movietimer

                lea     act4dat,a0
                lea     movie_data,a1
                jsr     depack

* Background
                lea     movieblock,a0
                move.w  #4,(a0)
                move.w  #160*50+2*8,2(a0)
                move.l  #movie_data+act4_pic,4(a0)
                move.w  #109-1,8(a0)
                move.w  #16,10(a0)
* Feet
                lea     movieblockl(a0),a0
                move.w  #16,(a0)
                move.w  #160*(93+50)+6*8,2(a0)
                move.l  #movie_data+feet,4(a0)
                move.w  #7-1,8(a0)
                move.w  #3,10(a0)
                move.w  #3*7*8,12(a0)   ; optel
                clr.w   14(a0)          ; momentele
                move.w  #3*7*8*2,16(a0) ; max
                move.w  #5,18(a0)
                clr.w   20(a0)
* Crapman
                lea     movieblockl(a0),a0
                move.w  #0,(a0)
                move.w  #260,2(a0)      ; x
                move.w  #109,4(a0)      ; y
                move.w  #0,6(a0)        ; stat
                move.l  #movie4data0,8(a0) ; sequencepointer
                move.w  #0,12(a0)       ; timer
* Honk animation

                lea     movieblockl(a0),a0
                move.w  #20,(a0)
                move.w  #160*111+12*8,2(a0)
                move.l  #movie_data+honker+2*8*16*0,4(a0)
                move.w  #16-1,8(a0)
                move.w  #2,10(a0)
                move.w  #64/2,12(a0)
                move.w  #honk_delay,16(a0)

                lea     movieblockl(a0),a0
                move.w  #20,(a0)
                move.w  #160*111+12*8,2(a0)
                move.l  #movie_data+honker+2*8*16*1,4(a0)
                move.w  #16-1,8(a0)
                move.w  #2,10(a0)
                move.w  #64/2+honk_delay,12(a0)
                move.w  #honk_delay,16(a0)

                lea     movieblockl(a0),a0
                move.w  #20,(a0)
                move.w  #160*111+12*8,2(a0)
                move.l  #movie_data+honker+2*8*16*2,4(a0)
                move.w  #16-1,8(a0)
                move.w  #2,10(a0)
                move.w  #64/2+honk_delay*2,12(a0)
                move.w  #honk_delay,16(a0)


* Speedy return
                lea     movieblockl(a0),a0
                move.w  #40,(a0)        ;omtim
                move.w  #160*109+12*8,2(a0)
                move.l  #movie_data+act4_crap+1*8*15*0,4(a0)
                move.w  #15-1,8(a0)
                move.w  #1,10(a0)
                move.w  #start_speed,12(a0)

                lea     movieblockl(a0),a0
                move.w  #40,(a0)        ;omtim
                move.w  #160*109+13*8,2(a0)
                move.l  #movie_data+act4_crap+1*8*15*1,4(a0)
                move.w  #15-1,8(a0)
                move.w  #1,10(a0)
                move.w  #start_speed+1,12(a0)

                lea     movieblockl(a0),a0
                move.w  #40,(a0)        ;omtim
                move.w  #160*109+14*8,2(a0)
                move.l  #movie_data+act4_crap+1*8*15*2,4(a0)
                move.w  #15-1,8(a0)
                move.w  #1,10(a0)
                move.w  #start_speed+2,12(a0)

                lea     movieblockl(a0),a0
                move.w  #40,(a0)        ;omtim
                move.w  #160*109+15*8,2(a0)
                move.l  #movie_data+act4_crap+1*8*15*3,4(a0)
                move.w  #15-1,8(a0)
                move.w  #1,10(a0)
                move.w  #start_speed+3,12(a0)

                lea     movieblockl(a0),a0
                move.w  #28,(a0)        ;objectmaskedtim
                move.w  #160*109+16*8,2(a0)
                move.l  #movie_data+act4_crap+1*8*15*2,4(a0)
                move.w  #15-1,8(a0)
                move.w  #1,10(a0)
                move.w  #start_speed+4,12(a0)

                rts


act4texttaal: dc.l act4ned
              dc.w 6
              dc.l act4eng
              dc.w 4
              dc.l act4fra
              dc.w 6
              dc.l act4dui
              dc.w 5
              dc.l act4jiv
              dc.w 7

act4titletaal:dc.l tit4ned
              dc.w 18
              dc.l tit4eng
              dc.w 15
              dc.l tit4fra
              dc.w 18
              dc.l tit4ger
              dc.w 19
              dc.l tit4jiv
              dc.w 6

movie4data0:  dc.w m+mv_l|mv_d_l|mv_m_3|mv_s2|mv_deat,32
              dc.w m+%0100000000000000

act4text:     dc.l text4ned,text4eng,text4fra,text4ger,text4jiv

act4dat:      ibytes 'ACT4.ATM'

*                  4E ACTE
act4ned:      dc.b 4,14,-1,10,12,29,14
*                  ACT 4
act4eng:      dc.b 10,12,29,-1,4
*                  SCENE 4
act4fra:      dc.b 28,12,14,23,14,-1,4
*                  AKTE 4
act4dui:      dc.b 10,20,29,14,-1,4
*                  4TH SHOW
act4jiv:      dc.b 4,29,17,-1,28,17,24,32

*                  EEN NATTE BEDOELING
tit4ned:      dc.b 14,14,23,-1,23,10,29,29,14,-1,11,14,13,24,14,21,18,23,16
*                  EXPERIENCE MOUILLEE
tit4fra:      dc.b 14,33,25,14,27,18,14,23,12,14,-1,22,24,30,18,21,21,14,14
*                  EINE NASSE ERFAHRUNG
tit4ger:      dc.b 14,18,23,14,-1,23,10,28,28,14,-1,14,27,15,10,17,27,30,23,16
*                  A WET EXPERIENCE
tit4eng:      dc.b 10,-1,32,14,29,-1,14,33,25,14,27,18,14,23,12,14
*                  NO BULL
tit4jiv:      dc.b 23,24,-1,11,30,21,21

text4eng:     ibytes 'ENG4TEXT.BIN'
text4ger:     ibytes 'GER4TEXT.BIN'
text4fra:     ibytes 'FRA4TEXT.BIN'
text4jiv:     ibytes 'JIV4TEXT.BIN'
text4ned:     ibytes 'NED4TEXT.BIN'
              even

              endpart
              >PART 'Vijfde filmpje  (Ita)'

anim_oogjes   equ 0
bootje        equ anim_oogjes+7*7*8
water         equ bootje+43*9*8
act5_pic      equ water+6*8*15

movie5init:     move.w  #250,movietimer

                lea     act5dat,a0
                lea     movie_data,a1
                jsr     depack

* Achtergrond
                lea     movieblock,a0
                move.w  #4,(a0)
                move.w  #160*(60-16)+2*8,2(a0)
                move.l  #movie_data+act5_pic,4(a0)
                move.w  #102+16-1,8(a0)
                move.w  #16,10(a0)

* Crapman
                lea     movieblockl(a0),a0
                move.w  #0,(a0)         ; soort
                move.w  #40,2(a0)       ; x
                move.w  #115,4(a0)      ; y
                move.w  #0,6(a0)        ; stat
                move.l  #movie5data,8(a0) ; sequencepointer
                move.w  #0,12(a0)       ; timer

* Water
                lea     movieblockl(a0),a0
                move.w  #4,(a0)
                move.w  #160*147+12*8,2(a0)
                move.l  #movie_data+water,4(a0)
                move.w  #15-1,8(a0)
                move.w  #6,10(a0)

* Bootje
                lea     movieblockl(a0),a0
                move.w  #24,(a0)
                move.w  #160*(55+60)+6*8,2(a0)
                move.l  #movie_data+bootje,4(a0)
                move.w  #43-1,8(a0)
                move.w  #9,10(a0)

* Animation Oogjes
                lea     movieblockl(a0),a0
                move.w  #68,(a0)
                move.w  #160*(72+60)+11*8,2(a0)
                move.l  #movie_data+anim_oogjes,4(a0)
                move.w  #7-1,8(a0)      ;height
                move.w  #1,10(a0)       ;width
                move.w  #8*7,12(a0)     ;frame size
                clr.w   14(a0)          ;frame ctr
                move.w  #8*7*7,16(a0)   ;max frame size
                move.w  #3,18(a0)       ;frame delay
                move.w  #0,20(a0)       ;frame delay start

                rts

act5texttaal: dc.l act5ned
              dc.w 6
              dc.l act5eng
              dc.w 4
              dc.l act5fra
              dc.w 6
              dc.l act5dui
              dc.w 5
              dc.l act5jiv
              dc.w 7

act5titletaal:dc.l tit5ned
              dc.w 16
              dc.l tit5eng
              dc.w 18
              dc.l tit5fra
              dc.w 19
              dc.l tit5ger
              dc.w 18
              dc.l tit5jiv
              dc.w 16

act5text:     dc.l text5ned,text5eng,text5fra,text5ger,text5jiv

act5dat:      ibytes 'ACT5.ATM'

*                  5E ACTE
act5ned:      dc.b 5,14,-1,10,12,29,14
*                  ACT 5
act5eng:      dc.b 10,12,29,-1,5
*                  SCENE 5
act5fra:      dc.b 28,12,14,23,14,-1,5
*                  AKTE 5
act5dui:      dc.b 10,20,29,14,-1,5
*                  5TH SHOW
act5jiv:      dc.b 5,29,17,-1,28,17,24,32

*                  ONGELUK BIJ GELUK
tit5ned:      dc.b 24,23,16,14,21,30,20,-1,11,18,19,-1,16,14,21,30,20
*                  UN ACCIDENT A VENISE
tit5fra:      dc.b 30,23,-1,10,12,12,18,13,14,23,29,-1,10,-1,31,14,23,18,28,14
*                  UNGLUECK IN VENEDIG
tit5ger:      dc.b 30,23,16,21,30,14,12,20,-1,18,23,-1,31,14,23,14,13,18,16
*                  THE VENETIAN EFFECT
tit5eng:      dc.b 29,17,14,-1,31,14,23,14,29,18,10,23,-1,14,15,15,14,12,29
*                  IT'S WETSUIT TIME
tit5jiv:      dc.b 18,29,39,28,-1,32,14,29,28,30,18,29,-1,29,18,22,14

text5eng:     ibytes 'ENG5TEXT.BIN'
text5ger:     ibytes 'GER5TEXT.BIN'
text5fra:     ibytes 'FRA5TEXT.BIN'
text5jiv:     ibytes 'JIV5TEXT.BIN'
text5ned:     ibytes 'NED5TEXT.BIN'
              even

movie5data:   dc.w m+%0001000000011000,30 ;loop
              dc.w m+%0000000010010000,10 ;wacht
              dc.w m+%0000010010010000,1 ;wacht

*** Track5.trk

u             equ 11

              dc.w 70,104+u
              dc.w 72,101+u
              dc.w 74,97+u
              dc.w 76,93+u
              dc.w 78,90+u
              dc.w 80,86+u
              dc.w 82,82+u
              dc.w 84,79+u
              dc.w 86,76+u
              dc.w 88,72+u
              dc.w 90,69+u
              dc.w 92,66+u
              dc.w 94,63+u
              dc.w 96,61+u

              dc.w 98,58+u
              dc.w 100,56+u
              dc.w 102,54+u
              dc.w 104,52+u
              dc.w 106,50+u
              dc.w 108,49+u
              dc.w 110,47+u
              dc.w 112,46+u
              dc.w 114,46+u
              dc.w 116,45+u
              dc.w 118,45+u
              dc.w 120,44+u
              dc.w 122,45+u
              dc.w 124,45+u
              dc.w 126,46+u
              dc.w 128,46+u
              dc.w 130,47+u
              dc.w 132,49+u
              dc.w 134,50+u
              dc.w 136,52+u
              dc.w 138,54+u
              dc.w 140,56+u
              dc.w 142,58+u

              dc.w 144,61+u
              dc.w 146,63+u
              dc.w 148,66+u
              dc.w 150,69+u
              dc.w 152,72+u
              dc.w 154,76+u
              dc.w 156,79+u
              dc.w 158,82+u
              dc.w 160,86+u
              dc.w 162,90+u
              dc.w 164,93+u
              dc.w 166,97+u
              dc.w 168,101+u
              dc.w 170,105+u
              dc.w 172,108+u
              dc.w 174,112+u
              dc.w 176,116+u
              dc.w 178,119+u
              dc.w 180,123+u
              dc.w 182,127+u
***
              dc.w m+%0000000010100000,1 ;drijf

*** Track5a.trk

              dc.w 182,126+u
              dc.w 183,126+u
              dc.w 184,125+u
              dc.w 185,124+u
              dc.w 186,124+u
              dc.w 187,124+u
              dc.w 188,123+u
              dc.w 189,123+u
              dc.w 190,123+u
              dc.w 191,123+u
              dc.w 192,123+u
              dc.w 193,124+u
              dc.w 194,124+u
              dc.w 195,124+u
              dc.w 196,125+u
              dc.w 197,126+u
              dc.w 198,126+u
              dc.w 199,127+u
              dc.w 200,127+u
              dc.w 201,128+u
              dc.w 202,128+u
              dc.w 203,128+u
              dc.w 204,129+u
              dc.w 205,129+u
              dc.w 206,129+u
              dc.w 207,129+u
              dc.w 208,129+u
              dc.w 209,129+u
              dc.w 210,128+u
              dc.w 211,128+u
              dc.w 212,128+u
              dc.w 213,127+u
              dc.w 214,127+u
              dc.w 215,127+u
              dc.w 216,126+u
              dc.w 217,126+u
              dc.w 218,126+u
              dc.w 219,125+u
              dc.w 220,125+u
              dc.w 221,125+u
              dc.w 222,125+u
              dc.w 223,125+u
              dc.w 224,125+u
              dc.w 225,125+u
              dc.w 226,125+u
              dc.w 227,125+u
              dc.w 228,126+u
              dc.w 229,126+u
              dc.w 230,126+u
              dc.w 231,126+u
              dc.w 232,127+u
              dc.w 233,127+u
              dc.w 234,127+u
              dc.w 235,127+u
              dc.w 236,127+u
              dc.w 237,127+u
              dc.w 238,127+u
              dc.w 239,127+u
              dc.w 240,127+u
              dc.w 241,127+u
              dc.w 242,127+u
              dc.w 243,127+u
              dc.w 244,127+u
              dc.w 245,127+u
              dc.w 246,127+u
              dc.w 247,127+u
              dc.w 248,127+u
***
              dc.w m+%0000000010101000,1
              dc.w m+%0000000010100000,1
              dc.w m+%0000000010101000,1
              dc.w m+%0000000010100000,1
              dc.w m+%0000000010101000,1
              dc.w m+%0000000010101000,1
              dc.w m+%0000000010100000,1
              dc.w m+%0000000010101000,1
              dc.w m+%0000000010100000,1
              dc.w m+%0000000010101000,1
              dc.w m+%0000000010100000,2000

              endpart
              >PART 'Zesde filmpje   (Oos)'

boom_gr       equ 0
bord_gr       equ boom_gr+4*42*10
ski1_gr       equ bord_gr+3*30*10
ski2_gr       equ ski1_gr+3*21*10
ski1_gr2      equ ski2_gr+3*21*10
ski2_gr2      equ ski1_gr2+3*21*10
act6_pic      equ ski2_gr2+3*21*10

movie6init:     move.w  #297,movietimer

                lea     act6dat,a0
                lea     movie_data,a1
                jsr     depack

* Background, main part
                lea     movieblock,a0
                move.w  #8,(a0)
                move.w  #160*(40+10),2(a0)
                move.l  #movie_data+act6_pic,4(a0)
                move.w  #127-1,8(a0)
                move.w  #20,10(a0)
                move.w  #3,12(a0)

* Background, redraw part
                lea     movieblockl(a0),a0
                move.w  #4,(a0)
                move.w  #(126+10)*160,2(a0)
                move.l  #movie_data+act6_pic+86*160,4(a0)
                move.w  #21-1,8(a0)
                move.w  #20,10(a0)

* Skier 1, naar links
                lea     movieblockl(a0),a0
                move.w  #44,(a0)
                move.w  #400,2(a0)      ;x
                move.w  #126+10,4(a0)   ;y
                move.l  #movie_data+ski1_gr,6(a0)
                move.w  #21,10(a0)      ;height
                move.w  #3*16,12(a0)    ;width
                move.w  #1,14(a0)       ;speed
                move.l  #track6a,16(a0)

* Skier 2, naar links
                lea     movieblockl(a0),a0
                move.w  #44,(a0)
                move.w  #400,2(a0)
                move.w  #126+10,4(a0)
                move.l  #movie_data+ski2_gr,6(a0)
                move.w  #21,10(a0)
                move.w  #3*16,12(a0)
                move.w  #1,14(a0)
                move.l  #track6b,16(a0)

* Skier 1, naar rechts
                lea     movieblockl(a0),a0
                move.w  #44,(a0)
                move.w  #400,2(a0)
                move.w  #126+10,4(a0)
                move.l  #movie_data+ski1_gr2,6(a0)
                move.w  #21,10(a0)
                move.w  #3*16,12(a0)
                move.w  #1,14(a0)
                move.l  #track6a1,16(a0)

* Skier 2, naar rechts
                lea     movieblockl(a0),a0
                move.w  #44,(a0)
                move.w  #400,2(a0)
                move.w  #126+10,4(a0)
                move.l  #movie_data+ski2_gr2,6(a0)
                move.w  #21,10(a0)
                move.w  #3*16,12(a0)
                move.w  #1,14(a0)
                move.l  #track6b1,16(a0)

* Boom
                lea     movieblockl(a0),a0
                move.w  #44,(a0)
                move.w  #10*16,2(a0)
                move.w  #105+10,4(a0)
                move.l  #movie_data+boom_gr,6(a0)
                move.w  #42,10(a0)
                move.w  #4*16,12(a0)
                move.w  #1,14(a0)
                move.l  #boom_pos,16(a0)

* Bord
                lea     movieblockl(a0),a0
                move.w  #44,(a0)
                move.w  #4*16,2(a0)
                move.w  #117+10,4(a0)
                move.l  #movie_data+bord_gr,6(a0)
                move.w  #30,10(a0)
                move.w  #3*16,12(a0)
                move.w  #1,14(a0)
                move.l  #bord_pos,16(a0)

                rts

boom_pos:     dc.w 10*16,2000
bord_pos:     dc.w 4*16,2000

track6a:      dc.w 400,50               ;x,delay
pos           set 301
              rept 66
pos           set pos-5
              dc.w pos,1
              endr
              dc.w pos,2000
              dc.w -1

track6b:      dc.w 400,66
pos           set 301
              rept 66
pos           set pos-5
              dc.w pos,1
              endr
              dc.w pos,2000

track6a1:     dc.w 400,120
pos           set -32*2
              rept 66+64/5
pos           set pos+5
              dc.w pos,1
              endr
              dc.w pos,2000

track6b1:     dc.w 400,130
pos           set -32*2
              rept 30
pos           set pos+4
              dc.w pos,1
              endr

              rept 30
pos           set pos+3
              dc.w pos,1
              endr

              rept 25
pos           set pos+2
              dc.w pos,1
              endr

              rept 20
pos           set pos+1
              dc.w pos,1
              endr

              dc.w pos,2000

act6texttaal: dc.l act6ned
              dc.w 6
              dc.l act6eng
              dc.w 4
              dc.l act6fra
              dc.w 6
              dc.l act6dui
              dc.w 5
              dc.l act6jiv
              dc.w 7

act6titletaal:dc.l tit6ned
              dc.w 17
              dc.l tit6eng
              dc.w 13
              dc.l tit6fra
              dc.w 6
              dc.l tit6ger
              dc.w 6
              dc.l tit6jiv
              dc.w 15

act6text:     dc.l text6ned,text6eng,text6fra,text6ger,text6jiv

act6dat:      ibytes 'ACT6.ATM'

*                  6E ACTE
act6ned:      dc.b 6,14,-1,10,12,29,14
*                  ACT 6
act6eng:      dc.b 10,12,29,-1,6
*                  SCENE 6
act6fra:      dc.b 28,12,14,23,14,-1,6
*                  AKTE 6
act6dui:      dc.b 10,20,29,14,-1,6
*                  6TH SHOW
act6jiv:      dc.b 6,29,17,-1,28,17,24,32

*                  EEN SPORTIEVE VENT
tit6ned:      dc.b 14,14,23,-1,28,25,24,27,29,18,14,31,14,-1,31,14,23,29
*                  SPORTIF
tit6fra:      dc.b 28,25,24,27,29,18,15
*                  SPORTIV
tit6ger:      dc.b 28,25,24,27,29,18,31
*                  A SPORTING GUY
tit6eng:      dc.b 10,-1,28,25,24,27,29,18,23,16,-1,16,30,34
*                  GO WITH THE SNOW
tit6jiv:      dc.b 16,24,-1,32,18,29,17,-1,29,17,14,-1,28,23,24,32

text6eng:     ibytes 'ENG6TEXT.BIN'
text6ger:     ibytes 'GER6TEXT.BIN'
text6fra:     ibytes 'FRA6TEXT.BIN'
text6jiv:     ibytes 'JIV6TEXT.BIN'
text6ned:     ibytes 'NED6TEXT.BIN'
              even

              endpart
              >PART 'Zevende filmpje (Dui)'

oog_start     equ 0
fles1_start   equ oog_start+20*10*6*2
fles2_start   equ fles1_start+16*9*3
act7_pic      equ fles2_start+16*9*3

movie7init:     move.w  #305,movietimer

                lea     act7dat,a0
                lea     movie_data,a1
                jsr     depack

* Background
                lea     movieblock,a0
                move.w  #4,(a0)
                move.w  #160*50+4*8,2(a0)
                move.l  #movie_data+act7_pic,4(a0)
                move.w  #101-1,8(a0)
                move.w  #12,10(a0)

* Glas 1
                lea     movieblockl(a0),a0
                move.w  #16,(a0)
                move.w  #160*99+6*8,2(a0)
                move.l  #movie_data+fles1_start,4(a0)
                move.w  #9-1,8(a0)
                move.w  #2,10(a0)
                move.w  #16*9,12(a0)    ; optel
                clr.w   14(a0)          ; momentele
                move.w  #16*9*3,16(a0)  ; max
                move.w  #3,18(a0)
                clr.w   20(a0)

* Glas 2
                lea     movieblockl(a0),a0
                move.w  #16,(a0)
                move.w  #160*99+10*8,2(a0)
                move.l  #movie_data+fles2_start,4(a0)
                move.w  #9-1,8(a0)
                move.w  #2,10(a0)
                move.w  #16*9,12(a0)    ; optel
                move.w  #16*9*1,14(a0)  ; momentele
                move.w  #16*9*3,16(a0)  ; max
                move.w  #3,18(a0)
                clr.w   20(a0)

* Crapman
                lea     movieblockl(a0),a0
                move.w  #0,(a0)         ; soort
                move.w  #242,2(a0)      ; x
                move.w  #128,4(a0)      ; y
                move.w  #0,6(a0)        ; stat
                move.l  #movie7data,8(a0) ; sequencepointer
                move.w  #0,12(a0)       ; timer

* Crapman's eyes, part 1
                lea     movieblockl(a0),a0
                move.w  #32,(a0)
                move.w  #9*16+6,2(a0)   ;x
                move.w  #80+15,4(a0)    ;y
                move.l  #movie_data+oog_start,6(a0) ;data
                move.w  #20,10(a0)      ;height
                move.w  #2*16,12(a0)    ;width
                move.w  #150,14(a0)     ;ctr

* Crapman's eyes, part 2
                lea     movieblockl(a0),a0
                move.w  #32,(a0)
                move.w  #9*16+6,2(a0)   ;x
                move.w  #80+15,4(a0)    ;y
                move.l  #movie_data+oog_start,6(a0) ;data
                move.w  #20,10(a0)      ;height
                move.w  #2*16,12(a0)    ;width
                move.w  #161,14(a0)     ;ctr

                rts

act7texttaal: dc.l act7ned
              dc.w 6
              dc.l act7eng
              dc.w 4
              dc.l act7fra
              dc.w 6
              dc.l act7dui
              dc.w 5
              dc.l act7jiv
              dc.w 7

act7titletaal:dc.l tit7ned
              dc.w 19
              dc.l tit7eng
              dc.w 13
              dc.l tit7fra
              dc.w 18
              dc.l tit7dui
              dc.w 19
              dc.l tit7jiv
              dc.w 4

act7text:     dc.l text7ned,text7eng,text7fra,text7dui,text7jiv
act7dat:      ibytes 'ACT7.ATM'

movie7data:   dc.w m+%0001000000000100,91 ;loop
              dc.w m+%0000000010000000,10 ;wacht
              dc.w m+%0000000010100000,5 ;wacht up
              dc.w m+%0000001110100001,3 ;spring up
              dc.w m+%0000001010100001,3 ;spring up
              dc.w m+%0000000110100001,4 ;spring up
              dc.w m+%0000000010100001,3 ;spring up
              dc.w m+%0000000010100000,3 ;zweef
              dc.w m+%0000000010100010,3 ;spring down
              dc.w m+%0000000010000010,1 ;spring down
              dc.w m+%0000000001000000,40 ;zit
              dc.w m+%0000010010000010,3 ;spring down
              dc.w m+%0000010110000010,2
              dc.w m+%0000011010000010,3
              dc.w m+%0000011110000010,3
              dc.w m,2000

*                  7E ACTE
act7ned:      dc.b 7,14,-1,10,12,29,14
*                  SCENE 7
act7fra:      dc.b 28,12,14,23,14,-1,7
*                  AKTE 7
act7dui:      dc.b 10,20,29,14,-1,7
*                  ACT 7
act7eng:      dc.b 10,12,29,-1,7
*                  7TH SHOW
act7jiv:      dc.b 7,29,17,-1,28,17,24,32

*                  EEN GROTE VERRASSING
tit7ned:      dc.b 14,14,23,-1,16,27,24,29,14,-1,31,14,27,27,10,28,28,18,23,16
*                  UNE GRANDE SURPRISE
tit7fra:      dc.b 30,23,14,-1,16,27,10,23,13,14,-1,28,30,27,25,27,18,28,14
*                  GROSSE UEBERRASCHUNG
tit7dui:      dc.b 16,27,24,28,28,14,-1,30,14,11,14,27,27,10,28,12,17,30,23,16
*                  A BIG SURPRISE
tit7eng:      dc.b 10,-1,11,18,16,-1,28,30,27,25,27,18,28,14
*                  HEAVY
tit7jiv:      dc.b 17,14,10,31,34

text7eng:     ibytes 'ENG7TEXT.BIN'
text7dui:     ibytes 'GER7TEXT.BIN'
text7fra:     ibytes 'FRA7TEXT.BIN'
text7jiv:     ibytes 'JIV7TEXT.BIN'
text7ned:     ibytes 'NED7TEXT.BIN'
              even

              endpart
              >PART 'Achste filmpje  (Zwe)'

cabin_piece   equ 0
fountain      equ cabin_piece+8*16
smoke         equ fountain+8*6*5
redhot        equ smoke+8*23*5
act8_pic      equ redhot+8*15*4

start_redhot  equ 170

movie8init:     move.w  #275,movietimer

                lea     act8dat,a0
                lea     movie_data,a1
                jsr     depack

* Background
                lea     movieblock,a0
                move.w  #4,(a0)         ;vast object
                move.w  #160*50,2(a0)
                move.l  #movie_data+act8_pic,4(a0)
                move.w  #112-1,8(a0)
                move.w  #20,10(a0)

* Smoke
                lea     movieblockl(a0),a0
                move.w  #16,(a0)        ;anim object
                move.w  #160*66+3*8,2(a0)
                move.l  #movie_data+smoke,4(a0)
                move.w  #23-1,8(a0)
                move.w  #1,10(a0)
                move.w  #8*23,12(a0)    ; optel
                clr.w   14(a0)          ; momentele
                move.w  #8*23*5,16(a0)  ; max
                move.w  #2,18(a0)
                clr.w   20(a0)

* Fountain
                lea     movieblockl(a0),a0
                move.w  #16,(a0)        ;anim object
                move.w  #160*127+10*8,2(a0)
                move.l  #movie_data+fountain,4(a0)
                move.w  #6-1,8(a0)
                move.w  #1,10(a0)
                move.w  #8*6,12(a0)     ; optel
                clr.w   14(a0)          ; momentele
                move.w  #8*6*5,16(a0)   ; max
                move.w  #3,18(a0)
                clr.w   20(a0)

* Crapman
                lea     movieblockl(a0),a0
                move.w  #0,(a0)         ; soort
                move.w  #320-32,2(a0)   ; x
                move.w  #131,4(a0)      ; y
                move.w  #0,6(a0)        ; stat
                move.l  #movie8data,8(a0) ; sequencepointer
                move.w  #0,12(a0)       ; timer

* Smoking Red Crapman
                lea     movieblockl(a0),a0
                move.w  #40,(a0)        ;omtim
                move.w  #160*124+6*8,2(a0)
                move.l  #movie_data+redhot+15*8*0,4(a0)
                move.w  #14,8(a0)
                move.w  #1,10(a0)
                move.w  #start_redhot,12(a0)
                lea     movieblockl(a0),a0
                move.w  #40,(a0)        ;omtim
                move.w  #160*124+7*8,2(a0)
                move.l  #movie_data+redhot+15*8*1,4(a0)
                move.w  #14,8(a0)
                move.w  #1,10(a0)
                move.w  #start_redhot+1,12(a0)
                lea     movieblockl(a0),a0
                move.w  #40,(a0)        ;omtim
                move.w  #160*124+8*8,2(a0)
                move.l  #movie_data+redhot+15*8*2,4(a0)
                move.w  #14,8(a0)
                move.w  #1,10(a0)
                move.w  #start_redhot+2,12(a0)
                lea     movieblockl(a0),a0
                move.w  #40,(a0)        ;omtim
                move.w  #160*124+9*8,2(a0)
                move.l  #movie_data+redhot+15*8*3,4(a0)
                move.w  #14,8(a0)
                move.w  #1,10(a0)
                move.w  #start_redhot+3,12(a0)
                lea     movieblockl(a0),a0
                move.w  #40,(a0)        ;omtim
                move.w  #160*124+10*8,2(a0)
                move.l  #movie_data+redhot+15*8*3,4(a0)
                move.w  #14,8(a0)
                move.w  #1,10(a0)
                move.w  #start_redhot+4,12(a0)
                lea     movieblockl(a0),a0
                move.w  #40,(a0)        ;omtim
                move.w  #160*124+11*8,2(a0)
                move.l  #movie_data+redhot+15*8*3,4(a0)
                move.w  #14,8(a0)
                move.w  #1,10(a0)
                move.w  #start_redhot+5,12(a0)
                lea     movieblockl(a0),a0
                move.w  #28,(a0)        ;objectmaskedtim
                move.w  #160*124+12*8,2(a0)
                move.l  #movie_data+redhot+15*8*2,4(a0)
                move.w  #14,8(a0)
                move.w  #1,10(a0)
                move.w  #start_redhot+5,12(a0)
* Cabin piece
                lea     movieblockl(a0),a0
                move.w  #4,(a0)
                move.w  #123*160+5*8,2(a0)
                move.l  #movie_data+cabin_piece,4(a0)
                move.w  #16-1,8(a0)
                move.w  #1,10(a0)

                rts

act8texttaal: dc.l act8ned
              dc.w 6
              dc.l act8eng
              dc.w 4
              dc.l act8fra
              dc.w 6
              dc.l act8dui
              dc.w 5
              dc.l act8jiv
              dc.w 7

act8titletaal:dc.l tit8ned
              dc.w 12
              dc.l tit8eng
              dc.w 8
              dc.l tit8fra
              dc.w 4
              dc.l tit8ger
              dc.w 11
              dc.l tit8jiv
              dc.w 16

act8text:     dc.l text8ned,text8eng,text8fra,text8ger,text8jiv

movie8data:   dc.w 320-32,124
              dc.w m|mv_deat|mv_l|mv_d_l|mv_m_0|mv_s2,104
              dc.w m,2000

act8dat:      ibytes 'ACT8.ATM'

*                  8E ACTE
act8ned:      dc.b 8,14,-1,10,12,29,14
*                  ACT 8
act8eng:      dc.b 10,12,29,-1,8
*                  SCENE 8
act8fra:      dc.b 28,12,14,23,14,-1,8
*                  AKTE 8
act8dui:      dc.b 10,20,29,14,-1,8
*                  8TH SHOW
act8jiv:      dc.b 8,29,17,-1,28,17,24,32

*                  EEN HETE BOEL
tit8ned:      dc.b 14,14,23,-1,17,14,29,14,-1,11,24,14,21
*                  CHAUD
tit8fra:      dc.b 12,17,10,30,13
*                  HEISSE LADEN
tit8ger:      dc.b 17,14,18,28,28,14,-1,21,10,13,14,23
*                  HOT STUFF
tit8eng:      dc.b 17,24,29,-1,28,29,30,15,15
*                  TOO HOT TO HANDLE
tit8jiv:      dc.b 29,24,24,-1,17,24,29,-1,29,24,-1,17,10,23,13,21,14

text8eng:     ibytes 'ENG8TEXT.BIN'
text8ger:     ibytes 'GER8TEXT.BIN'
text8fra:     ibytes 'FRA8TEXT.BIN'
text8jiv:     ibytes 'JIV8TEXT.BIN'
text8ned:     ibytes 'NED8TEXT.BIN'
              even

              endpart
              >PART 'Negende filmpje (Tha)'

boomstam      equ 0
crap_smile    equ boomstam+1*8*11
thaipop_anim  equ crap_smile+1*8*15*9
thaipop_walk  equ thaipop_anim+2*8*22*3
boat          equ thaipop_walk+3*10*22
fisherman     equ boat+2*10*11
huisje        equ fisherman+2*8*26*2
act9_pic      equ huisje+5*8*22

pop_knipper1  equ 30

movie9init:     move.w  #500,movietimer

                lea     act9dat,a0
                lea     movie_data,a1
                jsr     depack
* Background
                lea     movieblock,a0
                move.w  #4,(a0)
                move.w  #160*59,2(a0)
                move.l  #movie_data+act9_pic,4(a0)
                move.w  #83-1,8(a0)
                move.w  #20,10(a0)
* Bootje
                lea     movieblockl(a0),a0
                move.w  #44,(a0)
                move.w  #0,2(a0)        ;x
                move.w  #63+59,4(a0)    ;y
                move.l  #movie_data+boat,6(a0)
                move.w  #11,10(a0)      ;height
                move.w  #2*16,12(a0)    ;width
                move.w  #1,14(a0)       ;speed
                move.l  #track9a,16(a0)
* Boompje
                lea     movieblockl(a0),a0
                move.w  #24,(a0)
                move.w  #(63+59)*160+11*8,2(a0)
                move.l  #movie_data+boomstam,4(a0)
                move.w  #11-1,8(a0)
                move.w  #1,10(a0)
* Fisherman
                lea     movieblockl(a0),a0
                move.w  #16,(a0)
                move.w  #(49+59)*160+14*8,2(a0)
                move.l  #movie_data+fisherman,4(a0)
                move.w  #26-1,8(a0)
                move.w  #2,10(a0)
                move.w  #2*8*26,12(a0)  ; optel
                clr.w   14(a0)          ; momentele
                move.w  #2*8*26*2,16(a0) ; max
                move.w  #50,18(a0)
                clr.w   20(a0)

* Thaipop
                lea     movieblockl(a0),a0
                move.w  #56,(a0)        ;                object anim 3
                move.w  #(61+59)*160+7*8,2(a0) ;         screen add
                move.l  #movie_data+thaipop_anim,4(a0) ; gfx data
                move.w  #22-1,8(a0)     ;                y size -1
                move.w  #2,10(a0)       ;                x columns
                move.w  #5,12(a0)       ;                frame delay
                clr.w   14(a0)          ;                offset
                move.l  #knip_track,16(a0) ;             anim track
                move.w  #-pop_knipper1+5,20(a0)

* Thaipop move
                lea     movieblockl(a0),a0
                move.w  #44,(a0)
                move.w  #320,2(a0)      ;x
                move.w  #62+59,4(a0)    ;y
                move.l  #movie_data+thaipop_walk,6(a0)
                move.w  #22-1,10(a0)    ;height
                move.w  #3*16,12(a0)    ;width
                move.w  #1,14(a0)       ;speed
                move.l  #track9b,16(a0)

* Crapman
                lea     movieblockl(a0),a0
                move.w  #0,(a0)
                move.w  #320-32,2(a0)   ; x
                move.w  #64+59,4(a0)    ; y
                move.w  #0,6(a0)        ; stat
                move.l  #movie9data0,8(a0) ; sequencepointer
                move.w  #0,12(a0)       ; timer

* Smily
                lea     movieblockl(a0),a0
                move.w  #64,(a0)        ;                object anim 3
                move.w  #(64+59)*160+9*8,2(a0) ;         screen add
                move.l  #movie_data+crap_smile,4(a0) ;   gfx data
                move.w  #15-1,8(a0)     ;                y size -1
                move.w  #1,10(a0)       ;                x columns
                move.w  #2,12(a0)       ;                frame delay
                move.w  #0,14(a0)       ;                offset
                move.l  #smile_track,16(a0) ;            anim track
                move.w  #-320,20(a0)

* Huisje
                lea     movieblockl(a0),a0
                move.w  #24,(a0)
                move.w  #(61+59)*160+2*8,2(a0)
                move.l  #movie_data+huisje,4(a0)
                move.w  #22-1,8(a0)
                move.w  #5,10(a0)

                rts


* knipper track

knip_track:   dc.l knip_track2          ; 0 track ptr
              dc.w 0                    ; 4 repeat ctr
              dc.w 2                    ; 6 repeat cnt
              dc.w 0                    ; 8 repeat delay ctr
              dc.w pop_knipper1         ;10 repeat delay cnt

knip_track2:  dc.w 2*8*22*0             ;12 track
              dc.w 2*8*22*1
              dc.w 2*8*22*2
              dc.w 2*8*22*1
              dc.w 2*8*22*0
              dc.w -1

* smile track

smile_track:  dc.l smile_track2
              dc.w 0
              dc.w 1
              dc.w 0
              dc.w 20

smile_track2:
;dc.w 1*8*15*0
              dc.w 1*8*15*1
              dc.w 1*8*15*2
              dc.w 1*8*15*3
              dc.w 1*8*15*4
              dc.w 1*8*15*5
              dc.w 1*8*15*6
              dc.w 1*8*15*7
              dc.w 1*8*15*8
              dc.w 1*8*15*7
              dc.w 1*8*15*6
              dc.w 1*8*15*5
              dc.w 1*8*15*4
              dc.w 1*8*15*3
              dc.w 1*8*15*2
              dc.w 1*8*15*1
;dc.w 1*8*15*0
              dc.w -1

* Boat track
track9a:
.offset       set 0
              rept 320
              dc.w .offset,5
.offset       set .offset+1
              endr
              dc.w .offset,2000

* Walking Pop
track9b:
.offset       set 7*16
              dc.w 320,pop_knipper1*2+5*5*2+3
              rept 24
              dc.w .offset,1
.offset       set .offset-1
              endr
              dc.w .offset,2000

;mv_s          equ %00000000000000000000000000000000
;mv_u          equ %00000000000000000000000000000001
;mv_d          equ %00000000000000000000000000000010
;mv_l          equ %00000000000000000000000000000100
;mv_r          equ %00000000000000000000000000001000
;mv_d_l        equ %00000000000000000000000000000000
;mv_d_r        equ %00000000000000000000000000010000
;mv_d_u        equ %00000000000000000000000000100000
;mv_d_d        equ %00000000000000000000000000110000
;mv_m_0        equ %00000000000000000000000000000000
;mv_m_1        equ %00000000000000000000000001000000
;mv_m_2        equ %00000000000000000000000010000000
;mv_m_3        equ %00000000000000000000000011000000
;mv_s1         equ %00000000000000000000000000000000
;mv_s2         equ %00000000000000000000000100000000
;mv_s3         equ %00000000000000000000001000000000
;mv_s4         equ %00000000000000000000001100000000
;mv_rot        equ %00000000000000000000010000000000
;mv_rotdir     equ %00000000000000000000100000000000
;mv_neat       equ %00000000000000000000000000000000
;mv_deat       equ %00000000000000000001000000000000
;
movie9data0:  dc.w m|mv_l|mv_d_l|mv_m_0|mv_s1|mv_deat,50
              dc.w m|mv_s|mv_d_l|mv_m_1|mv_s1|mv_neat,6
              dc.w m|mv_s|mv_d_l|mv_m_2|mv_s1|mv_neat,7
              dc.w m|mv_s|mv_d_l|mv_m_3|mv_s1|mv_neat,15
              dc.w m|mv_l|mv_d_l|mv_m_0|mv_s2|mv_deat,75
              dc.w m|mv_s|mv_d_l|mv_m_0|mv_s1|mv_neat,100
              dc.w m|mv_r|mv_d_r|mv_m_3|mv_s1|mv_deat,24+16+16+1
              dc.w m|mv_s|mv_d_r|mv_m_0|mv_s1|mv_neat,15*3+2
              dc.w m|mv_r|mv_d_r|mv_m_0|mv_s2|mv_deat,80

              dc.w m,2000

act9texttaal: dc.l act9ned
              dc.w 6
              dc.l act9eng
              dc.w 4
              dc.l act9fra
              dc.w 6
              dc.l act9dui
              dc.w 5
              dc.l act9jiv
              dc.w 7

act9titletaal:dc.l tit9ned
              dc.w 17
              dc.l tit9eng
              dc.w 17
              dc.l tit9fra
              dc.w 8
              dc.l tit9dui
              dc.w 7
              dc.l tit9jiv
              dc.w 12

act9text:     dc.l text9ned,text9eng,text9fra,text9ger,text9jiv

act9dat:      ibytes 'ACT9.ATM'

*                  9E ACTE
act9ned:      dc.b 9,14,-1,10,12,29,14
*                  ACT 9
act9eng:      dc.b 10,12,29,-1,9
*                  SCENE 9
act9fra:      dc.b 28,12,14,23,14,-1,9
*                  AKTE 9
act9dui:      dc.b 10,20,29,14,-1,9
*                  9TH SHOW
act9jiv:      dc.b 9,29,17,-1,28,17,24,32

*                 HET MOOIE THAILAND
tit9ned:      dc.b 17,14,29,-1,22,24,24,18,14,-1,29,17,10,18,21,10,23,13
*                 BEAUTIFUL THAILAND
tit9eng:      dc.b 11,14,10,30,29,18,15,30,21,-1,29,17,10,18,21,10,23,13
*                 THAILANDE
tit9fra:      dc.b 29,17,10,18,21,10,23,13,14
*                 THAILAND
tit9dui:      dc.b 29,17,10,18,21,10,23,13
*                 LET'S GO THAI
tit9jiv:      dc.b 21,14,29,39,28,-1,16,24,-1,29,17,10,18

text9fra:     ibytes 'FRA9TEXT.BIN'
text9ger:     ibytes 'GER9TEXT.BIN'
text9jiv:     ibytes 'JIV9TEXT.BIN'
text9ned:     ibytes 'NED9TEXT.BIN'
text9eng:     ibytes 'ENG9TEXT.BIN'
              even
              endpart
              >PART 'Tiende filmpje  (Hol)'

hartje        equ 0
act10_pic     equ hartje+16*20

movie10init:    clr.w   player1lives
                clr.w   player2lives
                move.w  #355,movietimer

                lea     act10dat,a0
                lea     movie_data,a1
                jsr     depack

* Background
                lea     movieblock,a0
                move.w  #4,(a0)
                move.w  #160*(70+8)+3*8,2(a0)
                move.l  #movie_data+act10_pic,4(a0)
                move.w  #73-1,8(a0)
                move.w  #15,10(a0)

* Crapman
                lea     movieblockl(a0),a0
                move.w  #0,(a0)         ; soort
                move.w  #262,2(a0)      ; x
                move.w  #123+8,4(a0)    ; y
                clr.w   6(a0)           ; stat
                move.l  #movieadata0,8(a0) ; sequencepointer
                clr.w   12(a0)          ; timer

* Heart
                lea     movieblockl(a0),a0
                move.w  #12,(a0)
                move.w  #160*(88+8)+9*8,2(a0)
                move.l  #movie_data+hartje,4(a0)
                move.w  #20-1,8(a0)
                move.w  #2,10(a0)
                move.w  #100,12(a0)

                rts

movieadata0:  dc.w m+%0001000000000100,42 ;loop
              dc.w m+%0000000010000000,15 ;wacht
              dc.w m+%0000000001000000,0
              dc.w m+%0000000000000000,0
              dc.w m+%0000000001000000,0
              dc.w m+%0000000010000000,3 ;wacht
              dc.w m+%0000011110000001,2 ;sprong 1
              dc.w m+%0000011010000001,2 ;sprong 2
              dc.w m+%0000010110000001,2 ;sprong 3
              dc.w m+%0000010010000001,2 ;sprong 4
              dc.w m+%0000010010000010,2 ;sprong 5
              dc.w m+%0000010110000010,2 ;sprong 6
              dc.w m+%0000011010000010,2 ;sprong 7
              dc.w m+%0000011110000010,2 ;sprong 8
              dc.w m+%0000000010000000,10 ;wacht
              dc.w m+%0001001100000100,14 ;ren
              dc.w m,2000

act10texttaal:dc.l act10ned
              dc.w 7
              dc.l act10eng
              dc.w 5
              dc.l act10fra
              dc.w 7
              dc.l act10dui
              dc.w 6
              dc.l act10jiv
              dc.w 14

act10titletaal:dc.l tit10ned
              dc.w 14
              dc.l tit10eng
              dc.w 14
              dc.l tit10fra
              dc.w 8
              dc.l tit10ger
              dc.w 11
              dc.l tit10jiv
              dc.w 13


act10text:    dc.l text10ned,text10eng,text10fra,text10ger,text10jiv

act10dat:     ibytes 'ACT10.ATM'

*                  10E ACTE
act10ned:     dc.b 1,0,14,-1,10,12,29,14
*                  ACT 10
act10eng:     dc.b 10,12,29,-1,1,0
*                  SCENE 10
act10fra:     dc.b 28,12,14,23,14,-1,1,0
*                  AKTE 10
act10dui:     dc.b 10,20,29,14,-1,1,0
*                  THE FINAL TOUCH
act10jiv:     dc.b 29,17,14,-1,15,18,23,10,21,-1,29,24,30,12,17

*                  TERUG NAAR HUIS
tit10ned:     dc.b 29,14,27,30,16,-1,23,10,10,27,-1,17,30,18,28
*                  AU RETOUR
tit10fra:     dc.b 10,30,-1,27,14,29,24,30,27
*                  DIE HEIMKEHR
tit10ger:     dc.b 13,18,14,-1,17,14,18,22,20,14,17,27
*                  BACK TO HOLLAND
tit10eng:     dc.b 11,10,12,20,-1,29,24,-1,17,24,21,21,10,23,13
*                  BACK TO BASICS
tit10jiv:     dc.b 11,10,12,20,-1,29,24,-1,11,10,28,18,12,28


text10eng:    ibytes 'ENGATEXT.BIN'
text10ger:    ibytes 'GERATEXT.BIN'
text10fra:    ibytes 'FRAATEXT.BIN'
text10jiv:    ibytes 'JIVATEXT.BIN'
text10ned:    ibytes 'NEDATEXT.BIN'
              even

              endpart

              path 'D:\CRAPMAN\LEVELS\'

* Tjeerd(16): OK
              >PART 'Layout 0'          ; OK
layout0:      dc.w 25
              dc.w 116,140,0
              dc.w 180,140,1
              dc.w 196,84,3,148,60,1
              dc.w 196,84,3,148,60,1
              dc.w 196,84,3,148,60,1
              dc.w 196,84,3,148,60,1
              dc.w 196,84,3,148,60,1
              dc.w 28,28
              dc.w 268,28
              dc.w 20,156
              dc.w 276,156
              dc.w 303/5*4
              dc.w 303/5*3
              dc.w 303/5*2
              dc.w 303/5*1
              ibytes 'LAYOUT0.BIN'
              even
              endpart
              >PART 'Layout 1'          ; OK
layout1:      dc.w 48
              dc.w 4,4,0
              dc.w 292,364,1
              dc.w 172,76,3,148,100,0
              dc.w 172,76,3,148,100,0
              dc.w 172,76,3,148,100,0
              dc.w 172,76,3,148,100,0
              dc.w 172,76,3,148,100,0
              dc.w 36,4
              dc.w 260,4
              dc.w 36,364
              dc.w 260,364
              dc.w 959/5*4
              dc.w 959/5*3
              dc.w 959/5*2
              dc.w 959/5*1
              ibytes 'LAYOUT1.BIN'
              even
              endpart
              >PART 'Layout 2'          ; OK
layout2:      dc.w 50
              dc.w 60,364,0
              dc.w 236,364,1
              dc.w 172,92,3,148,68,1
              dc.w 172,92,3,148,68,1
              dc.w 172,92,3,148,68,1
              dc.w 172,92,3,148,68,1
              dc.w 172,92,3,148,68,1
              dc.w 28,28
              dc.w 268,28
              dc.w 12,348
              dc.w 284,348
              dc.w 693/5*4
              dc.w 693/5*3
              dc.w 693/5*2
              dc.w 693/5
              ibytes 'LAYOUT2.BIN'
              even
              endpart
              >PART 'Layout 3'          ; Adjusted houses: OK
layout3:      dc.w 25
              dc.w 4,100,0
              dc.w 292,100,1

;              dc.w 132,116,3,28,140,0
;              dc.w 276,116,3,268,140,0
;              dc.w 276,116,3,268,140,0
;              dc.w 276,116,3,268,140,0
;              dc.w 276,116,3,268,140,0

              dc.w 3*8-4,15*8-4,2,4*8-4,15*8+20,0
              dc.w 17*8-4,15*8-4,3,4*8-4,15*8+20,0
              dc.w 21*8-4,15*8-4,2,34*8-4,15*8+20,0
              dc.w 35*8-4,15*8-4,3,34*8-4,15*8+20,0
              dc.w 3*8-4,15*8-4,2,4*8-4,15*8+20,0

              dc.w 60,28
              dc.w 236,28
              dc.w 60,156
              dc.w 236,156
              dc.w 365/5*4
              dc.w 365/5*3
              dc.w 365/5*2
              dc.w 365/5
              ibytes 'LAYOUT3.BIN'
              even
              endpart
              >PART 'Layout 4'          ; OK
layout4:      dc.w 31
              dc.w 36,84,0
              dc.w 260,84,1
              dc.w 188,44,3,148,68,0
              dc.w 188,44,3,148,68,0
              dc.w 188,44,3,148,68,0
              dc.w 188,44,3,148,68,0
              dc.w 188,44,3,148,68,0
              dc.w 44,68
              dc.w 252,68
              dc.w 108,204
              dc.w 188,204
              dc.w 429/5*4
              dc.w 429/5*3
              dc.w 429/5*2
              dc.w 429/5
              ibytes 'LAYOUT4.BIN'
              even
              endpart
              >PART 'Layout 5'          ; Adjusted houses: OK
layout5:      dc.w 25
              dc.w 60,92,0
              dc.w 236,92,1

;              dc.w 36,4,3,20,28,0
;              dc.w 292,4,3,276,28,0
;              dc.w 164,92,3,148,116,0
;              dc.w 36,180,3,20,156,1
;              dc.w 292,180,3,276,156,1

              dc.w 1*8-4,1*8-4,2,3*8-4,1*8+20,0
              dc.w 1*8-4,23*8-4,2,3*8-4,23*8-28,1
              dc.w 33*8-4,1*8-4,2,35*8-4,1*8+20,0
              dc.w 33*8-4,23*8-4,2,35*8-4,23*8-28,1
              dc.w 17*8-4,12*8-4,2,19*8-4,12*8+20,0

              dc.w 84,4
              dc.w 204,4
              dc.w 84,180
              dc.w 204,180

              dc.w 344/5*4
              dc.w 344/5*3
              dc.w 344/5*2
              dc.w 344/5
              ibytes 'LAYOUT5.BIN'
              even
              endpart
              >PART 'Layout 6'          ; OK
layout6:      dc.w 50
              dc.w 4,44,0
              dc.w 292,340,1
              dc.w 172,188,3,148,164,1
              dc.w 172,188,3,148,164,1
              dc.w 172,188,3,148,164,1
              dc.w 172,188,3,148,164,1
              dc.w 172,188,3,148,164,1
              dc.w 60,124
              dc.w 236,124
              dc.w 52,300
              dc.w 244,300
              dc.w 954/5*4
              dc.w 954/5*3
              dc.w 954/5*2
              dc.w 954/5
              ibytes 'LAYOUT6.BIN'
              even
              endpart
              >PART 'Layout 7'          ; OK
layout7:      dc.w 46
              dc.w 108,300,0
              dc.w 188,300,1
              dc.w 156,204,3,148,180,1
              dc.w 156,204,3,148,180,1
              dc.w 156,204,3,148,180,1
              dc.w 156,204,3,148,180,1
              dc.w 156,204,3,148,180,1
              dc.w 60,76
              dc.w 236,76
              dc.w 100,300
              dc.w 196,300
              dc.w 621/5*4
              dc.w 621/5*3
              dc.w 621/5*2
              dc.w 621/5
              ibytes 'LAYOUT7.BIN'
              even
              endpart
              >PART 'Layout 8'          ; OK
layout8:      dc.w 50
              dc.w 4,124,0
              dc.w 292,124,1
              dc.w 180,124,3,148,100,1
              dc.w 180,124,3,148,100,1
              dc.w 180,124,3,148,100,1
              dc.w 180,124,3,148,100,1
              dc.w 180,124,3,148,100,1
              dc.w 76,52
              dc.w 220,52
              dc.w 44,332
              dc.w 260,332
              dc.w 724/5*4
              dc.w 724/5*3
              dc.w 724/5*2
              dc.w 724/5
              ibytes 'LAYOUT8.BIN'
              even
              endpart
              >PART 'Layout 9'          ; OK
layout9:      dc.w 25
              dc.w 4,4,0
              dc.w 292,180,1
              dc.w 92,28,3,84,4,1
              dc.w 220,28,3,212,4,1
              dc.w 92,156,3,84,180,0
              dc.w 220,156,3,212,180,0
              dc.w 220,156,3,212,180,0
              dc.w 84,60
              dc.w 212,60
              dc.w 84,124
              dc.w 212,124
              dc.w 368/5*4
              dc.w 368/5*3
              dc.w 368/5*2
              dc.w 368/5
              ibytes 'LAYOUT9.BIN'
              even
              endpart
              >PART 'Layout 10'         ; OK
layout10:     dc.w 49
              dc.w 4,188,0
              dc.w 292,188,1
              dc.w 156,252,3,148,228,1
              dc.w 156,252,3,148,228,1
              dc.w 156,252,3,148,228,1
              dc.w 156,252,3,148,228,1
              dc.w 156,252,3,148,228,1
              dc.w 60,4
              dc.w 236,4
              dc.w 68,372
              dc.w 228,372
              dc.w 848/5*4
              dc.w 848/5*3
              dc.w 848/5*2
              dc.w 848/5
              ibytes 'LAYOUT10.BIN'
              even
              endpart
              >PART 'Layout 11'         ; OK
layout11:     dc.w 25
              dc.w 4,92,0
              dc.w 292,92,1
              dc.w 180,92,3,148,68,1

              dc.w 180,92,3,148,68,1
              dc.w 180,92,3,148,68,1
              dc.w 180,92,3,148,68,1
              dc.w 180,92,3,148,68,1
              dc.w 84,28
              dc.w 212,28
              dc.w 84,156
              dc.w 212,156
              dc.w 340/5*4
              dc.w 340/5*3
              dc.w 340/5*2
              dc.w 340/5
              ibytes 'LAYOUT11.BIN'
              even
              endpart
              >PART 'Layout 12'         ; OK
layout12:     dc.w 25
              dc.w 4,124,0
              dc.w 292,124,1
              dc.w 180,124,3,148,100,1
              dc.w 180,124,3,148,100,1
              dc.w 180,124,3,148,100,1
              dc.w 180,124,3,148,100,1
              dc.w 180,124,3,148,100,1
              dc.w 52,36
              dc.w 244,36
              dc.w 52,156
              dc.w 244,156
              dc.w 457/5*4
              dc.w 457/5*3
              dc.w 457/5*2
              dc.w 457/5
              ibytes 'LAYOUT12.BIN'
              even
              endpart
              >PART 'Layout 13'         ; OK
layout13:     dc.w 25
              dc.w 108,156,0
              dc.w 188,156,1
              dc.w 156,92,3,148,116,0
              dc.w 156,92,3,148,116,0
              dc.w 156,92,3,148,116,0
              dc.w 156,92,3,148,116,0
              dc.w 156,92,3,148,116,0
              dc.w 44,28
              dc.w 252,28
              dc.w 44,156
              dc.w 252,156
              dc.w 422/5*4
              dc.w 422/5*3
              dc.w 422/5*2
              dc.w 422/5
              ibytes 'LAYOUT13.BIN'
              even
              endpart
              >PART 'Layout 14'         ; Adjusted houses: OK
layout14:     dc.w 36
              dc.w 100,148,0
              dc.w 196,124,1

;              dc.w 84,244,3,76,220,1
;              dc.w 228,244,3,220,220,1
;              dc.w 228,244,3,220,220,1
;              dc.w 228,244,3,220,220,1
;              dc.w 228,244,3,220,220,1

              dc.w 9*8-4,31*8-4,2,10*8-4,31*8-28,1
              dc.w 27*8-4,31*8-4,2,28*8-4,31*8-28,1
              dc.w 11*8-4,31*8-4,3,10*8-4,31*8-28,1
              dc.w 29*8-4,31*8-4,3,28*8-4,31*8-28,1
              dc.w 9*8-4,31*8-4,2,10*8-4,31*8-28,1

              dc.w 76,52
              dc.w 220,52
              dc.w 76,220
              dc.w 220,220
              dc.w 466/5*4
              dc.w 466/5*3
              dc.w 466/5*2
              dc.w 466/5
              ibytes 'LAYOUT14.BIN'
              even
              endpart
              >PART 'Layout 15'         ; OK
layout15:     dc.w 25
              dc.w 4,124,0
              dc.w 292,124,1
              dc.w 300,180,3,148,156,1
              dc.w 300,180,3,148,156,1
              dc.w 300,180,3,148,156,1
              dc.w 300,180,3,148,156,1
              dc.w 300,180,3,148,156,1
              dc.w 52,28
              dc.w 236,28
              dc.w 76,148
              dc.w 220,148
              dc.w 413/5*4
              dc.w 413/5*3
              dc.w 413/5*2
              dc.w 413/5
              ibytes 'LAYOUT15.BIN'
              even
              endpart

* Arnoud(7): OK
              >PART 'Layout a0'         ; OK
layouta0:     dc.w 25
              dc.w 4,28,0
              dc.w 292,28,1
              dc.w 172,124,3,156,100,1
              dc.w 172,124,3,156,100,1
              dc.w 172,124,3,156,100,1
              dc.w 172,124,3,156,100,1
              dc.w 172,124,3,156,100,1
              dc.w 12,28
              dc.w 284,28
              dc.w 52,100
              dc.w 220,100
              dc.w 400/5*4
              dc.w 400/5*3
              dc.w 400/5*2
              dc.w 400/5
              ibytes 'LAYOUTA0.BIN'
              even
              endpart
              >PART 'Layout a1'         ; OK
layouta1:     dc.w 25
              dc.w 4,180,0
              dc.w 292,180,1
              dc.w 36,4,3,20,28,0
              dc.w 36,4,3,20,28,0
              dc.w 36,4,3,20,28,0
              dc.w 36,4,3,20,28,0
              dc.w 36,4,3,20,28,0
              dc.w 116,20
              dc.w 12,44
              dc.w 292,108
              dc.w 172,180
              dc.w 390/5*4
              dc.w 390/5*3
              dc.w 390/5*2
              dc.w 390/5
              ibytes 'LAYOUTA1.BIN'
              even
              endpart
              >PART 'Layout a2'         ; OK
layouta2:     dc.w 25
              dc.w 180,180,0
              dc.w 212,180,1
              dc.w 68,164,3,44,140,1
              dc.w 68,164,3,44,140,1
              dc.w 68,164,3,44,140,1
              dc.w 68,164,3,44,140,1
              dc.w 68,164,3,44,140,1
              dc.w 148,52
              dc.w 12,68
              dc.w 12,108
              dc.w 220,140
              dc.w 423/5*4
              dc.w 423/5*3
              dc.w 423/5*2
              dc.w 423/5
              ibytes 'LAYOUTA2.BIN'
              even
              endpart
              >PART 'Layout a3'         ; OK
layouta3:     dc.w 25
              dc.w 156,4,0
              dc.w 148,180,1
              dc.w 124,180,3,100,156,1
              dc.w 124,180,3,100,156,1
              dc.w 124,180,3,100,156,1
              dc.w 124,180,3,100,156,1
              dc.w 124,180,3,100,156,1
              dc.w 68,4
              dc.w 284,124
              dc.w 12,140
              dc.w 284,180
              dc.w 414/5*4
              dc.w 414/5*3
              dc.w 414/5*2
              dc.w 414/5
              ibytes 'LAYOUTA3.BIN'
              even
              endpart
              >PART 'Layout a4'         ; OK
layouta4:     dc.w 36
              dc.w 4,84,0
              dc.w 292,268,1
              dc.w 148,268,3,124,244,1
              dc.w 148,268,3,124,244,1
              dc.w 148,268,3,124,244,1
              dc.w 148,268,3,124,244,1
              dc.w 148,268,3,124,244,1
              dc.w 52,4
              dc.w 236,84
              dc.w 108,100
              dc.w 284,244
              dc.w 598/5*4
              dc.w 598/5*3
              dc.w 598/5*2
              dc.w 598/5
              ibytes 'LAYOUTA4.BIN'
              even
              endpart
              >PART 'Layout a5'         ; OK
layouta5:     dc.w 50
              dc.w 140,4,0
              dc.w 140,380,1
              dc.w 252,188,3,140,164,1
              dc.w 252,188,3,140,164,1
              dc.w 252,188,3,140,164,1
              dc.w 252,188,3,140,164,1
              dc.w 252,188,3,140,164,1
              dc.w 36,100
              dc.w 260,124
              dc.w 36,252
              dc.w 260,284
              dc.w 638/5*4
              dc.w 638/5*3
              dc.w 638/5*2
              dc.w 638/5
              ibytes 'LAYOUTA5.BIN'
              even
              endpart
              >PART 'Layout a6'         ; OK
layouta6:     dc.w 28
              dc.w 4,180,0
              dc.w 292,180,1
              dc.w 188,204,3,148,180,1
              dc.w 188,204,3,148,180,1
              dc.w 188,204,3,148,180,1
              dc.w 188,204,3,148,180,1
              dc.w 188,204,3,148,180,1
              dc.w 60,164
              dc.w 236,164
              dc.w 4,204
              dc.w 292,204
              dc.w 465/5*4
              dc.w 465/5*3
              dc.w 465/5*2
              dc.w 465/5
              ibytes 'LAYOUTA6.BIN'
              even
              endpart

* Martin(10): OK
              >PART 'Layout j1'         ; Adjusted houses: OK
layoutj1:     dc.w 50
              dc.w 292,4,0
              dc.w 4,4,1

;              dc.w 212,84,3,188,108,0
;              dc.w 132,300,3,108,276,1
;              dc.w 132,300,3,108,276,1
;              dc.w 132,300,3,108,276,1
;              dc.w 132,300,3,108,276,1

              dc.w 21*8-4,11*8-4,2,24*8-4,11*8+20,0
              dc.w 27*8-4,11*8-4,3,24*8-4,11*8+20,0
              dc.w 11*8-4,38*8-4,2,14*8-4,38*8-28,1
              dc.w 17*8-4,38*8-4,3,14*8-4,38*8-28,1
              dc.w 21*8-4,11*8-4,2,24*8-4,11*8+20,0

              dc.w 36,28
              dc.w 260,28
              dc.w 36,356
              dc.w 260,356
              dc.w 608/5*4
              dc.w 608/5*3
              dc.w 608/5*2
              dc.w 608/5
              ibytes 'LAYOUTJ1.BIN'
              even
              endpart
              >PART 'Layout j2'         ; OK
layoutj2:     dc.w 25
              dc.w 164,28,0
              dc.w 132,28,1
              dc.w 292,4,3,148,28,0
              dc.w 292,4,3,148,28,0
              dc.w 292,4,3,148,28,0
              dc.w 292,4,3,148,28,0
              dc.w 292,4,3,148,28,0
              dc.w 4,36
              dc.w 292,36
              dc.w 124,172
              dc.w 172,172
              dc.w 682
              dc.w 682
              dc.w 682
              dc.w 682
              ibytes 'LAYOUTJ2.BIN'
              even
              endpart
              >PART 'Layout j3'         ; Adjusted houses: OK
layoutj3:     dc.w 28
              dc.w 292,132,0
              dc.w 4,148,1

;              dc.w 44,92,3,28,116,0
;              dc.w 292,188,3,268,164,1
;              dc.w 292,188,3,268,164,1
;              dc.w 292,188,3,268,164,1
;              dc.w 292,188,3,268,164,1

              dc.w 1*8-4,12*8-4,2,4*8-4,12*8+20,0
              dc.w 6*8-4,12*8-4,3,4*8-4,12*8+20,0
              dc.w 32*8-4,24*8-4,2,34*8-4,24*8-28,1
              dc.w 37*8-4,24*8-4,3,34*8-4,24*8-28,1
              dc.w 1*8-4,12*8-4,2,4*8-4,12*8+20,0

              dc.w 12,4
              dc.w 284,4
              dc.w 12,204
              dc.w 284,204
              dc.w 446/5*4
              dc.w 446/5*3
              dc.w 446/5*2
              dc.w 446/5
              ibytes 'LAYOUTJ3.BIN'
              even
              endpart
              >PART 'Layout j4'         ; Adjusted points: OK, secret passage?
layoutj4:     dc.w 26
              dc.w 4,4,0
              dc.w 204,132,1
              dc.w 292,4,3,252,28,0
              dc.w 292,4,3,252,28,0
              dc.w 292,4,3,252,28,0
              dc.w 292,4,3,252,28,0
              dc.w 292,4,3,252,28,0
              dc.w 204,60
              dc.w 204,68
              dc.w 204,76
              dc.w 204,84
              dc.w 144/5*4
              dc.w 144/5*3
              dc.w 144/5*2
              dc.w 144/5
              ibytes 'LAYOUTJ4.BIN'
              even
              endpart
              >PART 'Layout j5'         ; OK
layoutj5:     dc.w 50
              dc.w 116,156,0
              dc.w 172,156,1
              dc.w 164,180,3,140,156,1
              dc.w 164,180,3,140,156,1
              dc.w 164,180,3,140,156,1
              dc.w 164,180,3,140,156,1
              dc.w 164,180,3,140,156,1
              dc.w 68,108
              dc.w 236,108
              dc.w 28,276
              dc.w 268,276
              dc.w 753/5*4
              dc.w 753/5*3
              dc.w 753/5*2
              dc.w 753/5
              ibytes 'LAYOUTJ5.BIN'
              even
              endpart
              >PART 'Layout j6'         ; OK
layoutj6:     dc.w 27
              dc.w 132,4,0
              dc.w 148,4,1
              dc.w 292,196,3,140,172,1
              dc.w 292,196,3,140,172,1
              dc.w 292,196,3,140,172,1
              dc.w 292,196,3,140,172,1
              dc.w 292,196,3,140,172,1
              dc.w 140,28
              dc.w 140,76
              dc.w 140,124
              dc.w 140,172
              dc.w 310/5*4
              dc.w 310/5*3
              dc.w 310/5*2
              dc.w 310/5
              ibytes 'LAYOUTJ6.BIN'
              even
              endpart
              >PART 'Layout j7'         ; OK
layoutj7:     dc.w 50
              dc.w 148,12,0
              dc.w 148,372,1
              dc.w 164,204,3,148,228,0
              dc.w 164,204,3,148,228,0
              dc.w 164,204,3,148,228,0
              dc.w 164,204,3,148,228,0
              dc.w 164,204,3,148,228,0
              dc.w 20,4
              dc.w 276,4
              dc.w 20,380
              dc.w 276,380
              dc.w 682/5*4
              dc.w 682/5*3
              dc.w 682/5*2
              dc.w 682/5
              ibytes 'LAYOUTJ7.BIN'
              even
              endpart
              >PART 'Layout j8'         ; OK
layoutj8:     dc.w 25
              dc.w 148,4,0
              dc.w 148,180,1
              dc.w 28,4,3,20,28,0
              dc.w 292,4,3,276,28,0
              dc.w 28,180,3,20,156,1
              dc.w 292,180,3,276,156,1
              dc.w 292,180,3,276,156,1
              dc.w 124,76
              dc.w 172,76
              dc.w 124,108
              dc.w 172,108
              dc.w 425/5*4
              dc.w 425/5*3
              dc.w 425/5*2
              dc.w 425/5
              ibytes 'LAYOUTJ8.BIN'
              even
              endpart
              >PART 'Layout j9'         ; Adjusted houses: OK
layoutj9:     dc.w 43
              dc.w 132,164,0
              dc.w 164,164,1

              dc.w 17*8-4,8*8-4,2,19*8-4,8*8-28,1
              dc.w 21*8-4,8*8-4,3,19*8-4,8*8-28,1
              dc.w 17*8-4,34*8-4,2,19*8-4,34*8+20,0
              dc.w 21*8-4,34*8-4,3,19*8-4,34*8+20,0
              dc.w 17*8-4,8*8-4,2,19*8-4,8*8-28,1

              dc.w 36,36
              dc.w 260,36
              dc.w 36,292
              dc.w 260,292
              dc.w 539/5*4
              dc.w 539/5*3
              dc.w 539/5*2
              dc.w 539/5
              ibytes 'LAYOUTJ9.BIN'
              even
              endpart
              >PART 'Layout jA'         ; OK
layoutja:     dc.w 28
              dc.w 292,4,0
              dc.w 4,180,1
              dc.w 292,204,3,140,180,1
              dc.w 292,204,3,140,180,1
              dc.w 292,204,3,140,180,1
              dc.w 292,204,3,140,180,1
              dc.w 292,204,3,140,180,1
              dc.w 12,4
              dc.w 92,4
              dc.w 204,180
              dc.w 284,180
              dc.w 464/5*4
              dc.w 464/5*3
              dc.w 464/5*2
              dc.w 464/5
              ibytes 'LAYOUTJA.BIN'
              even
              endpart

* Eric(6)
              >PART 'Layout z1'         ; OK
layoutz1:     dc.w 25
              dc.w 140,92,0
              dc.w 156,92,1
              dc.w 116,44,3,76,68,0
              dc.w 252,44,3,212,68,0
              dc.w 116,140,3,76,116,1
              dc.w 252,140,3,212,116,1
              dc.w 252,140,3,212,116,1
              dc.w 148,20
              dc.w 4,92
              dc.w 292,92
              dc.w 148,164
              dc.w 331/5*4
              dc.w 331/5*3
              dc.w 331/5*2
              dc.w 331/5
              ibytes 'LAYOUTZ1.BIN'
              even
              endpart
              >PART 'Layout z2'         ; OK
layoutz2:     dc.w 25
              dc.w 124,124,0
              dc.w 156,124,1
              dc.w 164,148,3,140,124,1
              dc.w 164,148,3,140,124,1
              dc.w 164,148,3,140,124,1
              dc.w 164,148,3,140,124,1
              dc.w 164,148,3,140,124,1
              dc.w 36,44
              dc.w 188,92
              dc.w 276,148
              dc.w 92,172
              dc.w 272/5*4
              dc.w 272/5*3
              dc.w 272/5*2
              dc.w 272/5
              ibytes 'LAYOUTZ2.BIN'
              even
              endpart
              >PART 'Layout z3'         ; Adjusted houses: OK
layoutz3:     dc.w 27
              dc.w 36,92,0
              dc.w 260,92,1

;              dc.w 52,20,3,28,44,0
;              dc.w 172,20,3,148,44,0
;              dc.w 292,20,3,268,44,0
;              dc.w 52,164,3,28,140,1
;              dc.w 292,164,3,268,140,1

              dc.w 31*8-4,3*8-4,2,34*8-4,3*8+20,0 ; green
              dc.w 1*8-4,21*8-4,2,4*8-4,21*8-28,1 ; red
              dc.w 1*8-4,3*8-4,2,4*8-4,3*8+20,0 ; blue
              dc.w 31*8-4,21*8-4,2,34*8-4,21*8-28,1 ; orange
              dc.w 16*8-4,3*8-4,2,19*8-4,3*8+20,0 ; purple

              dc.w 44,76
              dc.w 252,76
              dc.w 44,108
              dc.w 252,108
              dc.w 73/5*4
              dc.w 73/5*3
              dc.w 73/5*2
              dc.w 73/5
              ibytes 'LAYOUTZ3.BIN'
              even
              endpart
              >PART 'Layout z4'         ; Adjusted houses: OK
layoutz4:     dc.w 25
              dc.w 164,4,0
              dc.w 132,4,1

;              dc.w 148,76,3,12,100,0
;              dc.w 148,180,3,12,156,1
;              dc.w 148,180,3,12,156,1
;              dc.w 148,180,3,12,156,1
;              dc.w 148,180,3,12,156,1

              dc.w 1*8-4,10*8-4,2,2*8-4,10*8+20,0
              dc.w 19*8-4,10*8-4,3,2*8-4,10*8+20,0
              dc.w 1*8-4,23*8-4,2,2*8-4,23*8-28,1
              dc.w 19*8-4,23*8-4,3,2*8-4,23*8-28,1
              dc.w 1*8-4,10*8-4,2,2*8-4,10*8+20,0

              dc.w 196,76
              dc.w 268,76
              dc.w 196,180
              dc.w 268,180
              dc.w 219/5*4
              dc.w 219/5*3
              dc.w 219/5*2
              dc.w 219/5
              ibytes 'LAYOUTZ4.BIN'
              even
              endpart
              >PART 'Layout z5'         ; OK
layoutz5:     dc.w 25
              dc.w 20,28,0
              dc.w 268,180,1
              dc.w 20,4,3,12,28,0
              dc.w 20,4,3,12,28,0
              dc.w 20,4,3,12,28,0
              dc.w 20,4,3,12,28,0
              dc.w 20,4,3,12,28,0
              dc.w 108,100
              dc.w 188,100
              dc.w 108,124
              dc.w 188,124
              dc.w 374/5*4
              dc.w 374/5*3
              dc.w 374/5*2
              dc.w 374/5
              ibytes 'LAYOUTZ5.BIN'
              even
              endpart
              >PART 'Layout z6'         ; OK
layoutz6:     dc.w 25
              dc.w 60,140,0
              dc.w 236,140,1
              dc.w 148,164,3,140,140,1
              dc.w 148,164,3,140,140,1
              dc.w 148,164,3,140,140,1
              dc.w 148,164,3,140,140,1
              dc.w 148,164,3,140,140,1
              dc.w 68,52
              dc.w 220,52
              dc.w 68,132
              dc.w 220,132
              dc.w 6
              dc.w 6
              dc.w 6
              dc.w 6
              ibytes 'LAYOUTZ6.BIN'
              even
              endpart

* Joris(1): OK
              >PART 'Layout s1'         ; OK
layouts1:     dc.w 50
              dc.w 148,372,0
              dc.w 140,372,1
              dc.w 148,52,3,140,76,0
              dc.w 148,52,3,140,76,0
              dc.w 148,52,3,140,76,0
              dc.w 148,52,3,140,76,0
              dc.w 148,52,3,140,76,0
              dc.w 12,76
              dc.w 132,76
              dc.w 140,76
              dc.w 268,116
              dc.w 540/5*4
              dc.w 540/5*3
              dc.w 540/5*2
              dc.w 540/5
              ibytes 'LAYOUTS1.BIN'
              even
              endpart

* Erik(10)
              >PART 'Layout m1'         ; OK
layoutm1:     dc.w 49
              dc.w 292,372,0
              dc.w 4,12,1
              dc.w 52,204,3,28,180,1
              dc.w 52,204,3,28,180,1
              dc.w 52,204,3,28,180,1
              dc.w 52,204,3,28,180,1
              dc.w 52,204,3,28,180,1
              dc.w 236,36
              dc.w 164,132
              dc.w 4,220
              dc.w 268,244
              dc.w 367/5*4
              dc.w 367/5*3
              dc.w 367/5*2
              dc.w 367/5
              ibytes 'LAYOUTM1.BIN'
              even
              endpart
              >PART 'Layout m2'         ; OK
layoutm2:     dc.w 38
              dc.w 140,132,0
              dc.w 156,132,1
              dc.w 172,284,3,148,260,1
              dc.w 172,284,3,148,260,1
              dc.w 172,284,3,148,260,1
              dc.w 172,284,3,148,260,1
              dc.w 172,284,3,148,260,1
              dc.w 108,108
              dc.w 188,108
              dc.w 108,156
              dc.w 188,156
              dc.w 372/5*4
              dc.w 372/5*3
              dc.w 372/5*2
              dc.w 372/5
              ibytes 'LAYOUTM2.BIN'
              even
              endpart
              >PART 'Layout m3'         ; Adjusted points: OK
layoutm3:     dc.w 49
              dc.w 4,12,0
              dc.w 292,12,1
              dc.w 164,332,3,140,308,1
              dc.w 164,332,3,140,308,1
              dc.w 164,332,3,140,308,1
              dc.w 164,332,3,140,308,1
              dc.w 164,332,3,140,308,1
              dc.w 148,12
              dc.w 244,332
              dc.w 12,372
              dc.w 284,372
              dc.w 8
              dc.w 6
              dc.w 4
              dc.w 3
              ibytes 'LAYOUTM3.BIN'
              even
              endpart
              >PART 'Layout m4'         ; OK
layoutm4:     dc.w 49
              dc.w 12,12,0
              dc.w 284,172,1
              dc.w 268,196,3,124,172,1
              dc.w 268,196,3,124,172,1
              dc.w 268,196,3,124,172,1
              dc.w 268,196,3,124,172,1
              dc.w 268,196,3,124,172,1
              dc.w 68,12
              dc.w 228,12
              dc.w 68,172
              dc.w 228,172
              dc.w 431/5*4
              dc.w 431/5*3
              dc.w 431/5*2
              dc.w 431/5
              ibytes 'LAYOUTM4.BIN'
              even
              endpart
              >PART 'Layout m5'         ; Adjusted houses: OK, secret passage?
layoutm5:     dc.w 35
              dc.w 276,12,0
              dc.w 20,12,1

;              dc.w 212,132,3,204,156,0
;              dc.w 100,180,3,92,156,1
;              dc.w 100,180,3,92,156,1
;              dc.w 100,180,3,92,156,1
;              dc.w 100,180,3,92,156,1

              dc.w 25*8-4,17*8-4,2,26*8-4,17*8+20,0
              dc.w 27*8-4,17*8-4,3,26*8-4,17*8+20,0
              dc.w 11*8-4,23*8-4,2,12*8-4,23*8-28,1
              dc.w 13*8-4,23*8-4,3,12*8-4,23*8-28,1
              dc.w 25*8-4,17*8-4,2,26*8-4,17*8+20,0

              dc.w 92,28
              dc.w 204,28
              dc.w 28,108
              dc.w 268,108
              dc.w 472/5*4
              dc.w 472/5*3
              dc.w 472/5*2
              dc.w 472/5
              ibytes 'LAYOUTM5.BIN'
              even
              endpart
              >PART 'Layout m6'         ; OK
layoutm6:     dc.w 26
              dc.w 252,156,0
              dc.w 44,44,1
              dc.w 180,4,3,148,28,0
              dc.w 180,4,3,148,28,0
              dc.w 180,4,3,148,28,0
              dc.w 180,4,3,148,28,0
              dc.w 180,4,3,148,28,0
              dc.w 252,44
              dc.w 44,60
              dc.w 252,140
              dc.w 28,172
              dc.w 322/5*4
              dc.w 322/5*3
              dc.w 322/5*2
              dc.w 322/5
              ibytes 'LAYOUTM6.BIN'
              even
              endpart
              >PART 'Layout m7'         ; OK
layoutm7:     dc.w 39
              dc.w 276,292,0
              dc.w 4,292,1
              dc.w 196,44,3,148,20,1
              dc.w 196,44,3,148,20,1
              dc.w 196,44,3,148,20,1
              dc.w 196,44,3,148,20,1
              dc.w 196,44,3,148,20,1
              dc.w 140,20
              dc.w 148,20
              dc.w 156,20
              dc.w 148,68
              dc.w 480/5*4
              dc.w 480/5*3
              dc.w 480/5*2
              dc.w 480/5
              ibytes 'LAYOUTM7.BIN'
              even
              endpart
              >PART 'Layout m8'         ; OK
layoutm8:     dc.w 29
              dc.w 140,164,0
              dc.w 156,164,1
              dc.w 172,92,3,148,68,1
              dc.w 172,92,3,148,68,1
              dc.w 172,92,3,148,68,1
              dc.w 172,92,3,148,68,1
              dc.w 172,92,3,148,68,1
              dc.w 4,60
              dc.w 292,60
              dc.w 108,116
              dc.w 188,116
              dc.w 390/5*4
              dc.w 390/5*3
              dc.w 390/5*2
              dc.w 390/5
              ibytes 'LAYOUTM8.BIN'
              even
              endpart
              >PART 'Layout m9'         ; OK
layoutm9:     dc.w 30
              dc.w 140,172,0
              dc.w 156,172,1
              dc.w 180,100,3,148,76,1
              dc.w 180,100,3,148,76,1
              dc.w 180,100,3,148,76,1
              dc.w 180,100,3,148,76,1
              dc.w 180,100,3,148,76,1
              dc.w 148,4
              dc.w 148,28
              dc.w 148,124
              dc.w 148,220
              dc.w 367/5*4
              dc.w 367/5*3
              dc.w 367/5*2
              dc.w 367/5
              ibytes 'LAYOUTM9.BIN'
              even
              endpart
              >PART 'Layout mA'         ; OK
layoutma:     dc.w 29
              dc.w 140,164,0
              dc.w 156,164,1
              dc.w 188,100,3,148,76,1
              dc.w 188,100,3,148,76,1
              dc.w 188,100,3,148,76,1
              dc.w 188,100,3,148,76,1
              dc.w 188,100,3,148,76,1
              dc.w 4,4
              dc.w 292,4
              dc.w 116,164
              dc.w 180,164
              dc.w 345/5*4
              dc.w 345/5*3
              dc.w 345/5*2
              dc.w 345/5
              ibytes 'LAYOUTMA.BIN'
              even
              endpart

              >PART 'Tracks van scores'

bp0:          dc.w 0,0
              dc.w -1,-1
              dc.w -2,-2
              dc.w -3,-3
              dc.w -4,-4
              dc.w -5,-5
              dc.w -6,-6
              dc.w -7,-7
              dc.w -8,-8
              dc.w -9,-9
              dc.w -10,-10
              dc.w -10,-11
              dc.w -10,-12
              dc.w -10,-13
              dc.w -10,-14
              dc.w -10,-15
              dc.w -10,-16
              dc.w -10,-17
              dc.w -10,-18
              dc.w -10,-19
              rept 25
              dc.w -10,-20
              endr
              dc.w -9,-20
              dc.w -8,-20
              dc.w -7,-20
              dc.w -6,-20
              dc.w -5,-20
              dc.w -4,-20
              dc.w -3,-20
              dc.w -2,-20
              dc.w -1,-20
              dc.w 0,-20
              dc.w 127,0

bp1:          dc.w 0,0
              dc.w 0,-1
              dc.w 0,-2
              dc.w 0,-3
              dc.w 0,-4
              dc.w 0,-5
              dc.w 0,-6
              dc.w 0,-7
              dc.w 0,-8
              dc.w 0,-9
              dc.w 0,-10
              dc.w 0,-11
              dc.w 0,-12
              dc.w 0,-13
              dc.w 0,-14
              dc.w 0,-15
              dc.w 0,-16
              dc.w 0,-17
              dc.w 0,-18
              dc.w 0,-19
              rept 35
              dc.w 0,-20
              endr
bpx:          dc.w 127,0

bp2:          dc.w 0,0
              dc.w 1,-1
              dc.w 2,-2
              dc.w 3,-3
              dc.w 4,-4
              dc.w 5,-5
              dc.w 6,-6
              dc.w 7,-7
              dc.w 8,-8
              dc.w 9,-9
              dc.w 10,-10
              dc.w 10,-11
              dc.w 10,-12
              dc.w 10,-13
              dc.w 10,-14
              dc.w 10,-15
              dc.w 10,-16
              dc.w 10,-17
              dc.w 10,-18
              dc.w 10,-19
              rept 25
              dc.w 10,-20
              endr
              dc.w 9,-20
              dc.w 8,-20
              dc.w 7,-20
              dc.w 6,-20
              dc.w 5,-20
              dc.w 4,-20
              dc.w 3,-20
              dc.w 2,-20
              dc.w 1,-20
              dc.w 0,-20
              dc.w 127,0

bp3:          dc.w 0,0
              dc.w -1,-1
              dc.w -2,-2
              dc.w -3,-3
              dc.w -4,-4
              dc.w -5,-5
              dc.w -6,-6
              dc.w -7,-7
              dc.w -8,-8
              dc.w -9,-9
              dc.w -10,-10
              dc.w -11,-11
              dc.w -12,-12
              dc.w -13,-13
              dc.w -14,-14
              dc.w -15,-15
              dc.w -15,-16
              dc.w -15,-17
              dc.w -15,-18
              dc.w -15,-19
              rept 25
              dc.w -15,-20
              endr
              dc.w -14,-20
              dc.w -13,-20
              dc.w -12,-20
              dc.w -11,-20
              dc.w -10,-20
              dc.w -9,-20
              dc.w -8,-20
              dc.w -7,-20
              dc.w -6,-20
              dc.w -5,-20
              dc.w -4,-20
              dc.w -3,-20
              dc.w -2,-20
              dc.w -1,-20
              dc.w 0,-20
              dc.w 127,0

bp4:          dc.w 0,0
              dc.w -1,-1
              dc.w -2,-2
              dc.w -3,-3
              dc.w -4,-4
              dc.w -5,-5
              dc.w -5,-6
              dc.w -5,-7
              dc.w -5,-8
              dc.w -5,-9
              dc.w -5,-10
              dc.w -5,-11
              dc.w -5,-12
              dc.w -5,-13
              dc.w -5,-14
              dc.w -5,-15
              dc.w -5,-16
              dc.w -5,-17
              dc.w -5,-18
              dc.w -5,-19
              rept 25
              dc.w -5,-20
              endr
              dc.w -5,-20
              dc.w -5,-20
              dc.w -5,-20
              dc.w -4,-20
              dc.w -4,-20
              dc.w -4,-20
              dc.w -3,-20
              dc.w -3,-20
              dc.w -3,-20
              dc.w -2,-20
              dc.w -2,-20
              dc.w -2,-20
              dc.w -1,-20
              dc.w -1,-20
              dc.w 0,-20
              dc.w 127,0

bp5:          dc.w 0,0
              dc.w 1,-1
              dc.w 2,-2
              dc.w 3,-3
              dc.w 4,-4
              dc.w 5,-5
              dc.w 5,-6
              dc.w 5,-7
              dc.w 5,-8
              dc.w 5,-9
              dc.w 5,-10
              dc.w 5,-11
              dc.w 5,-12
              dc.w 5,-13
              dc.w 5,-14
              dc.w 5,-15
              dc.w 5,-16
              dc.w 5,-17
              dc.w 5,-18
              dc.w 5,-19
              rept 25
              dc.w 5,-20
              endr
              dc.w 5,-20
              dc.w 5,-20
              dc.w 5,-20
              dc.w 4,-20
              dc.w 4,-20
              dc.w 4,-20
              dc.w 3,-20
              dc.w 3,-20
              dc.w 3,-20
              dc.w 2,-20
              dc.w 2,-20
              dc.w 2,-20
              dc.w 1,-20
              dc.w 1,-20
              dc.w 0,-20
              dc.w 127,0

bp6:          dc.w 0,0
              dc.w 1,-1
              dc.w 2,-2
              dc.w 3,-3
              dc.w 4,-4
              dc.w 5,-5
              dc.w 6,-6
              dc.w 7,-7
              dc.w 8,-8
              dc.w 9,-9
              dc.w 10,-10
              dc.w 11,-11
              dc.w 12,-12
              dc.w 13,-13
              dc.w 14,-14
              dc.w 15,-15
              dc.w 15,-16
              dc.w 15,-17
              dc.w 15,-18
              dc.w 15,-19
              rept 25
              dc.w 15,-20
              endr
              dc.w 14,-20
              dc.w 13,-20
              dc.w 12,-20
              dc.w 11,-20
              dc.w 10,-20
              dc.w 9,-20
              dc.w 8,-20
              dc.w 7,-20
              dc.w 6,-20
              dc.w 5,-20
              dc.w 4,-20
              dc.w 3,-20
              dc.w 2,-20
              dc.w 1,-20
              dc.w 0,-20
              dc.w 127,0

bp7:          dc.w 0,0
              dc.w -1,0
              dc.w -2,0
              dc.w -3,0
              dc.w -4,0
              dc.w -5,0
              dc.w -6,-1
              dc.w -7,-3
              dc.w -8,-6
              dc.w -9,-10
              dc.w -10,-14
              dc.w -10,-17
              dc.w -10,-19
              dc.w -10,-20
              rept 31
              dc.w -10,-20
              endr
              dc.w -9,-20
              dc.w -8,-20
              dc.w -7,-20
              dc.w -6,-20
              dc.w -5,-20
              dc.w -4,-20
              dc.w -3,-20
              dc.w -2,-20
              dc.w -1,-20
              dc.w 0,-20
              dc.w 127,0

bp8:          dc.w 0,0
              dc.w 0,0
              dc.w 0,0
              dc.w 0,0
              dc.w 0,-1
              dc.w 0,-3
              dc.w 0,-6
              dc.w 0,-10
              dc.w 0,-14
              dc.w 0,-17
              dc.w 0,-19
              dc.w 0,-20
              rept 43
              dc.w 0,-20
              endr
              dc.w 127,0

bp9:          dc.w 0,0
              dc.w 1,0
              dc.w 2,-1
              dc.w 3,-3
              dc.w 4,-6
              dc.w 5,-10
              dc.w 6,-14
              dc.w 7,-17
              dc.w 8,-19
              dc.w 9,-20
              rept 35
              dc.w 10,-20
              endr
              dc.w 9,-20
              dc.w 8,-20
              dc.w 7,-20
              dc.w 6,-20
              dc.w 5,-20
              dc.w 4,-20
              dc.w 3,-20
              dc.w 2,-20
              dc.w 1,-20
              dc.w 0,-20
              dc.w 127,0

bp10:         dc.w 0,0
              dc.w -3,0
              dc.w -6,0
              dc.w -9,0
              dc.w -12,0
              dc.w -15,0
              dc.w -13,-5
              dc.w -10,-10
              dc.w -6,-14
              dc.w 0,-18
              dc.w 8,-20
              rept 27
              dc.w 15,-21
              endr
              dc.w 13,-16
              dc.w 10,-11
              dc.w 6,-7
              dc.w 0,-3
              dc.w -8,-1
              dc.w -15,0
              dc.w -15,0
              dc.w -15,0
              dc.w -15,0
              dc.w -15,0
              dc.w -15,0
              dc.w -15,0
              dc.w -12,0
              dc.w 9,0
              dc.w 6,0
              dc.w 3,0
              dc.w 0,0
              dc.w 127,0

bp11:         dc.w 0,0
              dc.w -1,0
              dc.w -2,0
              dc.w -3,0
              dc.w -4,0
              dc.w -5,0
              dc.w -4,-3
              dc.w -2,-7
              dc.w 1,-9
              dc.w 5,-12
              dc.w 10,-13
              dc.w 15,-14
              dc.w 13,-15
              dc.w 10,-15
              dc.w 8,-17
              dc.w 7,-18
              dc.w 6,-20
              dc.w 5,-21
              rept 20
              dc.w 5,-21
              endr
              dc.w 4,-18
              dc.w 2,-14
              dc.w -1,-12
              dc.w -5,-9
              dc.w -10,-8
              dc.w -15,-7
              dc.w -13,-6
              dc.w -10,-6
              dc.w -8,-4
              dc.w -7,-3
              dc.w -6,-1
              dc.w -5,0
              dc.w -4,0
              dc.w -3,0
              dc.w -2,0
              dc.w -1,0
              dc.w 0,0
              dc.w 127,0

bp12:         dc.w 0,0
              dc.w 1,0
              dc.w 2,0
              dc.w 3,0
              dc.w 4,0
              dc.w 5,0
              dc.w 6,-1
              dc.w 7,-3
              dc.w 8,-4
              dc.w 10,-6
              dc.w 13,-6
              dc.w 15,-7
              dc.w 10,-8
              dc.w 5,-9
              dc.w 1,-12
              dc.w -2,-14
              dc.w -4,-18
              rept 21
              dc.w -5,-21
              endr
              dc.w -6,-20
              dc.w -7,-18
              dc.w -8,-17
              dc.w -10,-15
              dc.w -13,-15
              dc.w -15,-14
              dc.w -10,-13
              dc.w -5,-12
              dc.w -1,-9
              dc.w 2,-7
              dc.w 4,-3
              dc.w 5,0
              dc.w 4,0
              dc.w 3,0
              dc.w 2,0
              dc.w 1,0
              dc.w 0,0
              dc.w 127,0

bp13:         dc.w 0,0
              dc.w 3,0
              dc.w 6,0
              dc.w 9,0
              dc.w 12,0
              dc.w 15,0
              dc.w 15,0
              dc.w 15,0
              dc.w 15,0
              dc.w 15,0
              dc.w 15,0
              dc.w 15,0
              dc.w 8,-1
              dc.w 0,-3
              dc.w -6,-7
              dc.w -10,-11
              dc.w -13,-16
              rept 27
              dc.w -15,-21
              endr
              dc.w -8,-20
              dc.w 0,-18
              dc.w 6,-14
              dc.w 10,-10
              dc.w 13,-5
              dc.w 15,0
              dc.w 12,0
              dc.w 9,0
              dc.w 6,0
              dc.w 3,0
              dc.w 0,0
              dc.w 127,0

bp14:         dc.w 0,0
              dc.w 2,-1
              dc.w 4,-2
              dc.w 7,-3
              dc.w 9,-4
              dc.w 11,-5
              dc.w 12,-6
              dc.w 13,-7
              dc.w 13,-8
              dc.w 12,-9
              dc.w 10,-10
              dc.w 8,-11
              dc.w 4,-12
              dc.w 1,-13
              dc.w -3,-14
              dc.w -7,-15
              dc.w -11,-16
              dc.w -15,-17
              dc.w -17,-18
              dc.w -19,-19
              rept 30
              dc.w -20,-20
              endr
ofs           set -20
              rept 10
              dc.w ofs,-20
ofs           set ofs+2
              endr
              dc.w 127,0

bp15:         dc.w 0,0
              dc.w 1,-1
              dc.w 2,-2
              dc.w 3,-3
              dc.w 4,-4
              dc.w 5,-5
              dc.w 6,-6
              dc.w 6,-7
              dc.w 6,-8
              dc.w 6,-9
              dc.w 5,-10
              dc.w 4,-11
              dc.w 2,-12
              dc.w 0,-13
              dc.w -2,-14
              dc.w -4,-15
              dc.w -6,-16
              dc.w -8,-17
              dc.w -9,-18
              dc.w -10,-19
              rept 30
              dc.w -10,-20
              endr
ofs           set -10
              rept 10
              dc.w ofs,-20
ofs           set ofs+1
              endr
              dc.w 127,0

bp16:         dc.w 0,0
              dc.w 0,-1
              dc.w 0,-2
              dc.w 0,-3
              dc.w 0,-4
              dc.w 0,-5
              dc.w 0,-6
              dc.w 0,-7
              dc.w 0,-8
              dc.w 0,-9
              dc.w 0,-10
              dc.w 0,-11
              dc.w 0,-12
              dc.w 0,-13
              dc.w 0,-14
              dc.w 0,-15
              dc.w 0,-16
              dc.w 0,-17
              dc.w 0,-18
              dc.w 0,-19
              rept 40
              dc.w 0,-20
              endr
              dc.w 127,0

bp17:         dc.w 0,0
              dc.w -1,-1
              dc.w -2,-2
              dc.w -3,-3
              dc.w -4,-4
              dc.w -5,-5
              dc.w -6,-6
              dc.w -6,-7
              dc.w -6,-8
              dc.w -6,-9
              dc.w -5,-10
              dc.w -4,-11
              dc.w -2,-12
              dc.w 0,-13
              dc.w 2,-14
              dc.w 4,-15
              dc.w 6,-16
              dc.w 8,-17
              dc.w 9,-18
              dc.w 10,-19
              rept 30
              dc.w 10,-20
              endr
ofs           set 10
              rept 10
              dc.w ofs,-20
ofs           set ofs-1
              endr
              dc.w 127,0

bp18:         dc.w 0,0
              dc.w -2,-1
              dc.w -4,-2
              dc.w -7,-3
              dc.w -9,-4
              dc.w -11,-5
              dc.w -12,-6
              dc.w -13,-7
              dc.w -13,-8
              dc.w -12,-9
              dc.w -10,-10
              dc.w -8,-11
              dc.w -4,-12
              dc.w -1,-13
              dc.w 3,-14
              dc.w 7,-15
              dc.w 11,-16
              dc.w 15,-17
              dc.w 17,-18
              dc.w 19,-19
              rept 30
              dc.w 20,-20
              endr
ofs           set 20
              rept 10
              dc.w ofs,-20
ofs           set ofs-2
              endr
              dc.w 127,0

bpa:          dc.w 0,0
              dc.w 0,-1
              dc.w 3,-2
              dc.w 6,-3
              dc.w 11,-4
              dc.w 16,-5
              dc.w 20,-6
              dc.w 24,-7
              dc.w 26,-8
              dc.w 26,-9
              dc.w 24,-10
              dc.w 20,-11
              dc.w 12,-12
              dc.w 3,-13
              dc.w -8,-14
              dc.w -21,-15
              dc.w -33,-16
              dc.w -46,-17
              dc.w -57,-18
              dc.w -65,-19
              rept 30
              dc.w -70,-20
              endr
ofs           set -70
              rept 10
              dc.w ofs,-20
ofs           set ofs+7
              endr
              dc.w 127,0

bpb:          dc.w 0,0
              dc.w 0,-1
              dc.w 2,-2
              dc.w 5,-3
              dc.w 9,-4
              dc.w 13,-5
              dc.w 17,-6
              dc.w 20,-7
              dc.w 22,-8
              dc.w 23,-9
              dc.w 21,-10
              dc.w 17,-11
              dc.w 11,-12
              dc.w 3,-13
              dc.w -7,-14
              dc.w -18,-15
              dc.w -29,-16
              dc.w -39,-17
              dc.w -49,-18
              dc.w -56,-19
              rept 30
              dc.w -60,-20
              endr
ofs           set -60
              rept 10
              dc.w ofs,-20
ofs           set ofs+6
              endr
              dc.w 127,0

bpc:          dc.w 0,0
              dc.w 0,-1
              dc.w 2,-2
              dc.w 4,-3
              dc.w 8,-4
              dc.w 11,-5
              dc.w 14,-6
              dc.w 17,-7
              dc.w 19,-8
              dc.w 19,-9
              dc.w 17,-10
              dc.w 14,-11
              dc.w 9,-12
              dc.w 2,-13
              dc.w -6,-14
              dc.w -15,-15
              dc.w -24,-16
              dc.w -33,-17
              dc.w -41,-18
              dc.w -47,-19
              rept 30
              dc.w -50,-20
              endr
ofs           set -50
              rept 10
              dc.w ofs,-20
ofs           set ofs+5
              endr
              dc.w 127,0

bpd:          dc.w 0,0
              dc.w 0,-1
              dc.w 1,-2
              dc.w 3,-3
              dc.w 6,-4
              dc.w 9,-5
              dc.w 11,-6
              dc.w 13,-7
              dc.w 15,-8
              dc.w 15,-9
              dc.w 14,-10
              dc.w 11,-11
              dc.w 7,-12
              dc.w 2,-13
              dc.w -5,-14
              dc.w -12,-15
              dc.w -19,-16
              dc.w -26,-17
              dc.w -33,-18
              dc.w -37,-19
              rept 30
              dc.w -40,-20
              endr
ofs           set -40
              rept 10
              dc.w ofs,-20
ofs           set ofs+4
              endr
              dc.w 127,0

bpe:          dc.w 0,0
              dc.w 0,-1
              dc.w 1,-2
              dc.w 2,-3
              dc.w 4,-4
              dc.w 6,-5
              dc.w 8,-6
              dc.w 10,-7
              dc.w 11,-8
              dc.w 11,-9
              dc.w 10,-10
              dc.w 8,-11
              dc.w 5,-12
              dc.w 1,-13
              dc.w -4,-14
              dc.w -9,-15
              dc.w -15,-16
              dc.w -20,-17
              dc.w -25,-18
              dc.w -28,-19
              rept 30
              dc.w -30,-20
              endr
ofs           set -30
              rept 10
              dc.w ofs,-20
ofs           set ofs+3
              endr
              dc.w 127,0

bpf:          dc.w 0,0
              dc.w 0,-1
              dc.w 0,-2
              dc.w 1,-3
              dc.w 3,-4
              dc.w 4,-5
              dc.w 5,-6
              dc.w 6,-7
              dc.w 7,-8
              dc.w 7,-9
              dc.w 7,-10
              dc.w 5,-11
              dc.w 3,-12
              dc.w 1,-13
              dc.w -3,-14
              dc.w -6,-15
              dc.w -10,-16
              dc.w -13,-17
              dc.w -17,-18
              dc.w -19,-19
              rept 30
              dc.w -20,-20
              endr
ofs           set -20
              rept 10
              dc.w ofs,-20
ofs           set ofs+2
              endr
              dc.w 127,0

bpg:          dc.w 0,0
              dc.w 0,-1
              dc.w 0,-2
              dc.w 0,-3
              dc.w 1,-4
              dc.w 2,-5
              dc.w 2,-6
              dc.w 3,-7
              dc.w 3,-8
              dc.w 3,-9
              dc.w 3,-10
              dc.w 2,-11
              dc.w 1,-12
              dc.w 0,-13
              dc.w -2,-14
              dc.w -3,-15
              dc.w -5,-16
              dc.w -7,-17
              dc.w -9,-18
              dc.w -10,-19
              rept 30
              dc.w -10,-20
              endr
ofs           set -10
              rept 10
              dc.w ofs,-20
ofs           set ofs+1
              endr
              dc.w 127,0

bph:          dc.w 0,0
              dc.w 0,-1
              dc.w 0,-2
              dc.w 0,-3
              dc.w 0,-4
              dc.w 0,-5
              dc.w 0,-6
              dc.w 0,-7
              dc.w 0,-8
              dc.w 0,-9
              dc.w 0,-10
              dc.w 0,-11
              dc.w 0,-12
              dc.w 0,-13
              dc.w 0,-14
              dc.w 0,-15
              dc.w 0,-16
              dc.w 0,-17
              dc.w 0,-18
              dc.w 0,-19
              rept 40
              dc.w 0,-20
              endr
              dc.w 127,0

bpi:          dc.w 0,0
              dc.w 0,-1
              dc.w 0,-2
              dc.w 0,-3
              dc.w -1,-4
              dc.w -2,-5
              dc.w -2,-6
              dc.w -3,-7
              dc.w -3,-8
              dc.w -3,-9
              dc.w -3,-10
              dc.w -2,-11
              dc.w -1,-12
              dc.w 0,-13
              dc.w 2,-14
              dc.w 3,-15
              dc.w 5,-16
              dc.w 7,-17
              dc.w 9,-18
              dc.w 10,-19
              rept 30
              dc.w 10,-20
              endr
ofs           set 10
              rept 10
              dc.w ofs,-20
ofs           set ofs-1
              endr
              dc.w 127,0

bpj:          dc.w 0,0
              dc.w 0,-1
              dc.w 0,-2
              dc.w -1,-3
              dc.w -3,-4
              dc.w -4,-5
              dc.w -5,-6
              dc.w -6,-7
              dc.w -7,-8
              dc.w -7,-9
              dc.w -7,-10
              dc.w -5,-11
              dc.w -3,-12
              dc.w -1,-13
              dc.w 3,-14
              dc.w 6,-15
              dc.w 10,-16
              dc.w 13,-17
              dc.w 17,-18
              dc.w 19,-19
              rept 30
              dc.w 20,-20
              endr
ofs           set 20
              rept 10
              dc.w ofs,-20
ofs           set ofs-2
              endr
              dc.w 127,0

bpk:          dc.w 0,0
              dc.w 0,-1
              dc.w -1,-2
              dc.w -2,-3
              dc.w -4,-4
              dc.w -6,-5
              dc.w -8,-6
              dc.w -10,-7
              dc.w -11,-8
              dc.w -11,-9
              dc.w -10,-10
              dc.w -8,-11
              dc.w -5,-12
              dc.w -1,-13
              dc.w 4,-14
              dc.w 9,-15
              dc.w 15,-16
              dc.w 20,-17
              dc.w 25,-18
              dc.w 28,-19
              rept 30
              dc.w 30,-20
              endr
ofs           set 30
              rept 10
              dc.w ofs,-20
ofs           set ofs-3
              endr
              dc.w 127,0

bpl:          dc.w 0,0
              dc.w 0,-1
              dc.w -1,-2
              dc.w -3,-3
              dc.w -6,-4
              dc.w -9,-5
              dc.w -11,-6
              dc.w -13,-7
              dc.w -15,-8
              dc.w -15,-9
              dc.w -14,-10
              dc.w -11,-11
              dc.w -7,-12
              dc.w -2,-13
              dc.w 5,-14
              dc.w 12,-15
              dc.w 19,-16
              dc.w 26,-17
              dc.w 33,-18
              dc.w 37,-19
              rept 30
              dc.w 40,-20
              endr
ofs           set 40
              rept 10
              dc.w ofs,-20
ofs           set ofs-4
              endr
              dc.w 127,0

bpm:          dc.w 0,0
              dc.w 0,-1
              dc.w -2,-2
              dc.w -4,-3
              dc.w -8,-4
              dc.w -11,-5
              dc.w -14,-6
              dc.w -17,-7
              dc.w -19,-8
              dc.w -19,-9
              dc.w -17,-10
              dc.w -14,-11
              dc.w -9,-12
              dc.w -2,-13
              dc.w 6,-14
              dc.w 15,-15
              dc.w 24,-16
              dc.w 33,-17
              dc.w 41,-18
              dc.w 47,-19
              rept 30
              dc.w 50,-20
              endr
ofs           set 50
              rept 10
              dc.w ofs,-20
ofs           set ofs-5
              endr
              dc.w 127,0

bpn:          dc.w 0,0
              dc.w 0,-1
              dc.w -2,-2
              dc.w -5,-3
              dc.w -9,-4
              dc.w -13,-5
              dc.w -17,-6
              dc.w -20,-7
              dc.w -22,-8
              dc.w -23,-9
              dc.w -21,-10
              dc.w -17,-11
              dc.w -11,-12
              dc.w -3,-13
              dc.w 7,-14
              dc.w 18,-15
              dc.w 29,-16
              dc.w 39,-17
              dc.w 49,-18
              dc.w 56,-19
              rept 30
              dc.w 60,-20
              endr
ofs           set 60
              rept 10
              dc.w ofs,-20
ofs           set ofs-6
              endr
              dc.w 127,0

bpo:          dc.w 0,0
              dc.w 0,-1
              dc.w -3,-2
              dc.w -6,-3
              dc.w -11,-4
              dc.w -16,-5
              dc.w -20,-6
              dc.w -24,-7
              dc.w -26,-8
              dc.w -26,-9
              dc.w -24,-10
              dc.w -20,-11
              dc.w -12,-12
              dc.w -3,-13
              dc.w 8,-14
              dc.w 21,-15
              dc.w 33,-16
              dc.w 46,-17
              dc.w 57,-18
              dc.w 65,-19
              rept 30
              dc.w 70,-20
              endr
ofs           set 70
              rept 10
              dc.w ofs,-20
ofs           set ofs-7
              endr
              dc.w 127,0

bpp:          dc.w 0,0
              dc.w 0,-1
              dc.w 1,-2
              dc.w 3,-3
              dc.w 5,-4
              dc.w 8,-5
              dc.w 10,-6
              dc.w 12,-7
              dc.w 13,-8
              dc.w 13,-9
              dc.w 12,-10
              dc.w 10,-11
              dc.w 6,-12
              dc.w 1,-13
              dc.w -4,-14
              dc.w -11,-15
              dc.w -17,-16
              dc.w -23,-17
              dc.w -29,-18
              dc.w -33,-19
              rept 30
              dc.w -35,-20
              endr
ofs           set -35
              rept 5
              dc.w ofs,-20
              dc.w ofs+3,-20
ofs           set ofs+7
              endr
              dc.w 127,0

bpq:          dc.w 0,0
              dc.w 0,-1
              dc.w 1,-2
              dc.w 2,-3
              dc.w 4,-4
              dc.w 5,-5
              dc.w 7,-6
              dc.w 8,-7
              dc.w 9,-8
              dc.w 9,-9
              dc.w 8,-10
              dc.w 7,-11
              dc.w 4,-12
              dc.w 1,-13
              dc.w -3,-14
              dc.w -8,-15
              dc.w -12,-16
              dc.w -17,-17
              dc.w -21,-18
              dc.w -24,-19
              rept 30
              dc.w -25,-20
              endr
ofs           set -25
              rept 5
              dc.w ofs,-20
              dc.w ofs+2,-20
ofs           set ofs+5
              endr
              dc.w 127,0

bpr:          dc.w 0,0
              dc.w 0,-1
              dc.w 0,-2
              dc.w 1,-3
              dc.w 2,-4
              dc.w 3,-5
              dc.w 4,-6
              dc.w 5,-7
              dc.w 5,-8
              dc.w 5,-9
              dc.w 5,-10
              dc.w 4,-11
              dc.w 2,-12
              dc.w 0,-13
              dc.w -2,-14
              dc.w -5,-15
              dc.w -8,-16
              dc.w -10,-17
              dc.w -13,-18
              dc.w -14,-19
              rept 30
              dc.w -15,-20
              endr
ofs           set -15
              rept 5
              dc.w ofs,-20
              dc.w ofs+1,-20
ofs           set ofs+3
              endr
              dc.w 127,0

bps:          dc.w 0,0
              dc.w 0,-1
              dc.w 0,-2
              dc.w 0,-3
              dc.w 0,-4
              dc.w 1,-5
              dc.w 1,-6
              dc.w 1,-7
              dc.w 1,-8
              dc.w 1,-9
              dc.w 1,-10
              dc.w 1,-11
              dc.w 0,-12
              dc.w 0,-13
              dc.w -1,-14
              dc.w -2,-15
              dc.w -3,-16
              dc.w -4,-17
              dc.w -5,-18
              dc.w -5,-19
              rept 30
              dc.w -5,-20
              endr
ofs           set -5
              rept 5
              dc.w ofs,-20
              dc.w ofs,-20
ofs           set ofs+1
              endr
              dc.w 127,0

bpt:          dc.w 0,0
              dc.w 0,-1
              dc.w 0,-2
              dc.w 0,-3
              dc.w 0,-4
              dc.w -1,-5
              dc.w -1,-6
              dc.w -1,-7
              dc.w -1,-8
              dc.w -1,-9
              dc.w -1,-10
              dc.w -1,-11
              dc.w 0,-12
              dc.w 0,-13
              dc.w 1,-14
              dc.w 2,-15
              dc.w 3,-16
              dc.w 4,-17
              dc.w 5,-18
              dc.w 5,-19
              rept 30
              dc.w 5,-20
              endr
ofs           set 5
              rept 5
              dc.w ofs,-20
              dc.w ofs,-20
ofs           set ofs-1
              endr
              dc.w 127,0

bpu:          dc.w 0,0
              dc.w 0,-1
              dc.w 0,-2
              dc.w -1,-3
              dc.w -2,-4
              dc.w -3,-5
              dc.w -4,-6
              dc.w -5,-7
              dc.w -5,-8
              dc.w -5,-9
              dc.w -5,-10
              dc.w -4,-11
              dc.w -2,-12
              dc.w 0,-13
              dc.w 2,-14
              dc.w 5,-15
              dc.w 8,-16
              dc.w 10,-17
              dc.w 13,-18
              dc.w 14,-19
              rept 30
              dc.w 15,-20
              endr
ofs           set 15
              rept 5
              dc.w ofs,-20
              dc.w ofs-1,-20
ofs           set ofs-3
              endr
              dc.w 127,0

bpv:          dc.w 0,0
              dc.w 0,-1
              dc.w -1,-2
              dc.w -2,-3
              dc.w -4,-4
              dc.w -5,-5
              dc.w -7,-6
              dc.w -8,-7
              dc.w -9,-8
              dc.w -9,-9
              dc.w -8,-10
              dc.w -7,-11
              dc.w -4,-12
              dc.w -1,-13
              dc.w 3,-14
              dc.w 8,-15
              dc.w 12,-16
              dc.w 17,-17
              dc.w 21,-18
              dc.w 24,-19
              rept 30
              dc.w 25,-20
              endr
ofs           set 25
              rept 5
              dc.w ofs,-20
              dc.w ofs-2,-20
ofs           set ofs-5
              endr
              dc.w 127,0

bpw:          dc.w 0,0
              dc.w 0,-1
              dc.w -1,-2
              dc.w -3,-3
              dc.w -5,-4
              dc.w -8,-5
              dc.w -10,-6
              dc.w -12,-7
              dc.w -13,-8
              dc.w -13,-9
              dc.w -12,-10
              dc.w -10,-11
              dc.w -6,-12
              dc.w -1,-13
              dc.w 4,-14
              dc.w 11,-15
              dc.w 17,-16
              dc.w 23,-17
              dc.w 29,-18
              dc.w 33,-19
              rept 30
              dc.w 35,-20
              endr
ofs           set 35
              rept 5
              dc.w ofs,-20
              dc.w ofs-3,-20
ofs           set ofs-7
              endr
              dc.w 127,0

              endpart
              >PART 'All Colors'

cols_nl:      dc.w $0000,$0770,$0070,$0702,$0057,$0740,$0007,$0777
              dc.w $0002,$0003,$0004,$0105,$0206,$0317,$0047,$0400

cols_b:       dc.w $0000,$0770,$0070,$0702,$0057,$0740,$0007,$0777
              dc.w $0001,$0002,$0003,$0004,$0015,$0026,$0047,$0400

cols_f:       dc.w $0000,$0770,$0070,$0702,$0057,$0740,$0007,$0777
              dc.w $0100,$0201,$0311,$0412,$0523,$0723,$0047,$0400

cols_e:       dc.w $0000,$0770,$0070,$0702,$0057,$0740,$0007,$0777
              dc.w $0100,$0210,$0320,$0431,$0542,$0653,$0047,$0400

cols_i:       dc.w $0000,$0770,$0070,$0702,$0057,$0740,$0007,$0777
              dc.w $0101,$0102,$0213,$0324,$0435,$0546,$0047,$0400

cols_o:       dc.w $0000,$0770,$0070,$0702,$0057,$0740,$0007,$0777
              dc.w $0001,$0012,$0023,$0134,$0245,$0356,$0047,$0400

cols_d:       dc.w $0000,$0770,$0070,$0702,$0057,$0740,$0007,$0777
              dc.w $0001,$0011,$0121,$0132,$0242,$0352,$0047,$0400

cols_s:       dc.w $0000,$0770,$0070,$0702,$0057,$0740,$0007,$0777
              dc.w $0100,$0200,$0310,$0421,$0532,$0643,$0047,$0400

cols_th:      dc.w $0000,$0770,$0070,$0702,$0057,$0740,$0007,$0777
              dc.w $0100,$0201,$0302,$0413,$0524,$0635,$0047,$0400


instcol:      dc.w $0002,$0002,$0013,$0015,$0770,$0707,$0707,$0707
              dc.w $0000,$0001,$0002,$0004,$0770,$0707,$0707,$0707

intropiccolors2:
              dc.w $0000,$0001,$0200,$0210,$0320,$0430,$0540,$0650
              dc.w $0760,$0770,$0025,$0036,$0047,$0067,$0100,$0720

intropiccolors1:
              dc.w $0000,$0001,$0200,$0210,$0320,$0430,$0103,$0214
              dc.w $0325,$0000,$0400,$0510,$0620,$0730,$0727,$0436

intropiccolors:
              dc.w $0000,$0001,$0200,$0210,$0320,$0430,$0540,$0650
              dc.w $0100,$0200,$0300,$0401,$0502,$0603,$0704,$0725

begincolors:  dc.w $0000,$0001,$0001,$0002,$0002,$0660,$0040,$0050
              dc.w $0720,$0600,$0733,$0555,$0216,$0005,$0400,$0627

languagecolors:
              dc.w $0000,$0627,$0002,$0103,$0660,$0001,$0111,$0020
              dc.w $0720,$0600,$0733,$0555,$0216,$0005,$0400,$0042
musonoffcolors:
              dc.w $0000,$0627,$0002,$0103,$0547,$0001,$0111,$0020
              dc.w $0720,$0600,$0733,$0555,$0216,$0005,$0400,$0042

input_colors: dc.w $0000,$0627,$0002,$0103,$0001,$0740,$0111,$0020
              dc.w $0333,$0222,$0770,$0777,$0216,$0005,$0400,$0444

mapcolors:    dc.w $0000,$0030,$0040,$0020,$0660,$0710,$0011,$0020
              dc.w $0500,$0720,$0733,$0555,$0024,$0004,$0400,$0003

act1colors:   dc.w $0000,$0770,$0410,$0200,$0300,$0740,$0520,$0777
              dc.w $0100,$0760,$0011,$0113,$0204,$0227,$0112,$0040

act2colors:   dc.w $0000,$0770,$0234,$0011,$0122,$0740,$0355,$0777
              dc.w $0020,$0031,$0001,$0002,$0320,$0450,$0660,$0550

act3colors:   dc.w $0000,$0660,$0777,$0650,$0122,$0640,$0355,$0666
              dc.w $0232,$0600,$0200,$0100,$0300,$0401,$0502,$0613

act4colors:   dc.w $0000,$0770,$0400,$0500,$0026,$0740,$0010,$0777
              dc.w $0020,$0520,$0005,$0710,$0633,$0522,$0744,$0030

act5colors:   dc.w $0000,$0770,$0203,$0315,$0426,$0740,$0355,$0777
              dc.w $0500,$0002,$0537,$0026,$0015,$0410,$0520,$0070

act6colors:   dc.w $0000,$0770,$0040,$0030,$0020,$0740,$0355,$0777
              dc.w $0500,$0700,$0013,$0024,$0035,$0046,$0067,$0077

act7colors:   dc.w $0000,$0770,$0400,$0500,$0034,$0740,$0010,$0777
              dc.w $0020,$0520,$0004,$0710,$0633,$0522,$0744,$0030

act8colors:   dc.w $0000,$0770,$0400,$0510,$0621,$0740,$0522,$0777
              dc.w $0633,$0744,$0013,$0024,$0035,$0046,$0067,$0077

act9colors:   dc.w $0000,$0770,$0100,$0310,$0010,$0740,$0030,$0777
              dc.w $0500,$0700,$0013,$0024,$0035,$0421,$0067,$0020

act10colors:  dc.w $0000,$0770,$0400,$0500,$0357,$0740,$0010,$0777
              dc.w $0020,$0520,$0750,$0710,$0633,$0266,$0744,$0030

scorecolor1:  dc.w $0770,$0770,$0770,$0672,$0474,$0276,$0077,$0077,$0077
              dc.w $0660,$0660,$0660,$0662,$0363,$0265,$0066,$0066,$0066
              dc.w $0550,$0550,$0550,$0551,$0353,$0154,$0055,$0055,$0055
              dc.w $0440,$0440,$0440,$0441,$0242,$0143,$0044,$0044,$0044
              dc.w $0330,$0330,$0330,$0330,$0232,$0032,$0033,$0033,$0033

              dc.w $0070,$0070,$0070,$0270,$0470,$0670,$0770,$0770,$0770
              dc.w $0060,$0060,$0060,$0260,$0360,$0660,$0660,$0660,$0660
              dc.w $0050,$0050,$0050,$0150,$0350,$0550,$0550,$0550,$0550
              dc.w $0040,$0040,$0040,$0140,$0240,$0440,$0440,$0440,$0440
              dc.w $0030,$0030,$0030,$0030,$0230,$0330,$0330,$0330,$0330

              dc.w $0070,$0070,$0070,$0072,$0074,$0076,$0077,$0077,$0077
              dc.w $0060,$0060,$0060,$0062,$0063,$0066,$0066,$0066,$0066
              dc.w $0050,$0050,$0050,$0051,$0053,$0055,$0055,$0055,$0055
              dc.w $0040,$0040,$0040,$0041,$0042,$0044,$0044,$0044,$0044
              dc.w $0030,$0030,$0030,$0030,$0032,$0033,$0033,$0033,$0033

scorecolor:   dc.w $0700,$0700,$0700,$0720,$0740,$0760,$0770,$0770,$0770
              dc.w $0600,$0600,$0600,$0620,$0630,$0660,$0660,$0660,$0660
              dc.w $0500,$0500,$0500,$0510,$0530,$0550,$0550,$0550,$0550
              dc.w $0400,$0400,$0400,$0410,$0420,$0440,$0440,$0440,$0440
              dc.w $0300,$0300,$0300,$0300,$0320,$0330,$0330,$0330,$0330

optioncolors: dc.w $0303,$0303,$0303,$0303,$0323,$0333,$0333,$0333,$0333
              dc.w $0404,$0404,$0404,$0404,$0424,$0444,$0444,$0444,$0444
              dc.w $0505,$0505,$0505,$0515,$0535,$0555,$0555,$0555,$0555
              dc.w $0606,$0606,$0606,$0616,$0636,$0656,$0666,$0666,$0666
              dc.w $0707,$0707,$0707,$0727,$0747,$0767,$0777,$0777,$0777

levelcol:     dc.w $0077,$0277,$0477,$0677,$0777,$0677,$0477,$0277,$0077

progbycol:    dc.w $0270,$0370,$0470,$0570,$0770,$0750,$0740,$0730,$0720

gfxbycol:     dc.w $0027,$0037,$0047,$0057,$0077,$0075,$0074,$0073,$0072

musbycol:     dc.w $0234,$0345,$0456,$0567,$0676,$0765,$0654,$0543,$0432

weirdbycol:   dc.w $0047,$0047,$0057,$0167,$0272,$0761,$0750,$0740,$0740

highbycol:    dc.w $0333,$0444,$0555,$0666,$0777,$0666,$0555,$0444,$0333
              dc.w $0400,$0500,$0600,$0700,$0700,$0700,$0600,$0500,$0400
              dc.w $0420,$0530,$0630,$0740,$0740,$0740,$0630,$0530,$0420
              dc.w $0440,$0550,$0660,$0770,$0770,$0770,$0660,$0550,$0440

colgameover:  dc.w $0730,$0740,$0750,$0760,$0770,$0760,$0750,$0740,$0730

pause0col:    dc.w $0337,$0447,$0557,$0667,$0777,$0766,$0755,$0744,$0733

pause1col:    dc.w $0373,$0474,$0575,$0676,$0777,$0767,$0757,$0747,$0737

pftscol:      dc.w $0300,$0400,$0500,$0600,$0700,$0600,$0500,$0400,$0300
              dc.w $0330,$0440,$0550,$0660,$0770,$0660,$0550,$0440,$0330
              dc.w $0030,$0040,$0050,$0060,$0070,$0060,$0050,$0040,$0030
              dc.w $0033,$0044,$0055,$0066,$0077,$0066,$0055,$0044,$0033
              dc.w $0003,$0004,$0005,$0006,$0007,$0006,$0005,$0004,$0003
              dc.w $0303,$0404,$0505,$0606,$0707,$0606,$0505,$0404,$0303

grtcolor:     dc.w $0770,$0760,$0740,$0720,$0700,$0720,$0740,$0760,$0770
              dc.w $0700,$0720,$0740,$0760,$0770,$0760,$0740,$0720,$0700
              dc.w $0433,$0444,$0455,$0664,$0477,$0664,$0455,$0444,$0433
              dc.w $0334,$0444,$0554,$0646,$0774,$0646,$0554,$0444,$0334

getnamecol:   dc.w $0707,$0717,$0726,$0735,$0744,$0753,$0762,$0771,$0770
              dc.w $0770,$0771,$0672,$0573,$0474,$0375,$0276,$0177,$0077
              dc.w $0077,$0177,$0267,$0357,$0447,$0537,$0627,$0717,$0707

movie0color:  dc.w $0037,$0037,$0037,$0047,$0057,$0067,$0077,$0077,$0077

movie1color:  dc.w $0700,$0733,$0755,$0777,$0777,$0777,$0567,$0357,$0047

stop0col:     dc.w $0740,$0751,$0752,$0763,$0774,$0763,$0752,$0751,$0740

stop1col:     dc.w $0074,$0175,$0275,$0376,$0477,$0376,$0275,$0175,$0074

bonuscol:     dc.w $0305,$0305,$0305,$0416,$0527,$0637,$0747,$0757,$0767
bonuscol2:    dc.w $0102,$0102,$0102,$0103,$0204,$0304,$0414,$0424,$0434

              endpart

              path 'D:\CRAPMAN\'

font:         ibytes 'FONT.BIN'         ; Font
fontmask:     ibytes 'FONTMASK.BIN'     ; Fontmask
buildblk:     ibytes 'BUILDBLK.BIN'     ; Onderdelen voorgrond
buildmsk:     ibytes 'BUILDMSK.BIN'     ; Mask van onderdelen voorgrond
bblock:       ibytes 'BBLOCK.BIN'       ; Achtergrond patroon
logo:         ibytes 'LOGO.BIN'         ; Crapman logo
bonuspic:     ibytes 'BONUSPIC.BIN'     ; Fruitgebeuren
bonusmsk:     ibytes 'BONUSMSK.BIN'     ; Fruit mask
livesg:       ibytes 'LIVESG.BIN'       ; Levens bovenaan
contg:        ibytes 'CONTG.BIN'        ; Continue's
bignumx:      ibytes 'BIGNUMX.BIN'      ; Grote letters
flags:        ibytes 'FLAGS.BIN'        ; Landen vlaggen
map:          ibytes 'MAP.ATM'          ; Kaart voor filmpjes
flagsmask:    ibytes 'FLAGSMS.BIN'      ; Maskeringen
flagback:     ibytes 'FLAGBACK.BIN'     ; Achtergrond vlaggen
flaghilite:   ibytes 'FLAGHILT.BIN'     ; Gehilite teksten
flagblock:    ibytes 'FLAGBLOK.BIN'     ; Blok om vlag
beginicon:    ibytes 'BEGICON0.BIN'     ; Begin ikoontjes
beginvlag:    ibytes 'BEGICON1.BIN'     ; Begin vlaggetjes
beginvlagmask:ibytes 'BEGICN1M.BIN'     ; Begin vlaggetjes mask
mapthai:      ibytes 'MAP2.ATM'         ; Thailand
maprand:      ibytes 'MAP1.BIN'         ; Randjes
iblok:        ibytes 'IBLOK.BIN'        ; Achtergrond bij instructies
crapimg:      ibytes 'CRAPIMG.BIN'      ; Crapman himself (1920)
capimg:       ibytes 'CAPIMG.BIN'       ; Capman (1920)
smlnum:       ibytes 'SMLNUM.BIN'       ; Bonus cijfers & letters (1400)
ghosteye:     ibytes 'GHOSTEYE.BIN'     ; Oogjes van de spookjes (240)
ghostbdy:     ibytes 'GHOSTBDY.BIN'     ; Lichaam van de spookjes (150)
mus_fx:       ibytes 'MUS_FX.BIN'
muskeysicon:  ibytes 'MUSKEYS0.BIN'
muskeysvlag:  ibytes 'MUSKEYS1.BIN'
muskeysvlagmsk:ibytes 'MUKEYS1M.BIN'
input_data:   ibytes 'JOY_KEY.BIN'
              even

do_music:     >PART                     ;**B**

                tst.b   no_8800
                beq.s   go_8800
                rts

go_8800:        tst.w   realmusicoo
                bne.s   vblmus
                move.l  #$080b0000,$ffff8800.w
                move.l  #$090a0000,$ffff8800.w
                move.l  #$0a0d0000,$ffff8800.w
                rts
vblmus:         jsr     $12345678
                rts
              endpart

              >PART 'VBL interrupt'     ;**B**
vbl:
                movem.l d0-a6,-(sp)

                bsr     do_music
                jsr     key_emulate

                move.w  #1,vblflag

                lea     bsscolors,a0
                adda.w  curint,a0       ; gradatie van kleuren
                lea     $ffff8240.w,a1
                move.l  (a0)+,(a1)+
                move.l  (a0)+,(a1)+
                move.l  (a0)+,(a1)+
                move.l  (a0)+,(a1)+
                move.l  (a0)+,(a1)+
                move.l  (a0)+,(a1)+
                move.l  (a0)+,(a1)+
                move.l  (a0)+,(a1)+

                cmpi.w  #stopit,gamestate
                blt     vbla

                lea     timerbtabel,a0
                adda.w  realx,a0
                movea.l (a0),a0
                move.l  (a0)+,$00000120.w
                move.l  (a0)+,timerbcolptr
                move.b  #0,$fffffa1b.w
                move.w  (a0)+,d0
                move.b  d0,$fffffa21.w
                move.b  #8,$fffffa1b.w
                move.b  #1,$fffffa21.w
                move.w  #9,hblcounter
                move.l  a0,timerbptr

                lea     opctr0,a0
                moveq   #0,d0
oploop:         cmp.w   choice,d0
                bne.s   opdecint
                cmpi.w  #4*18,(a0)
                beq.s   opnext
                addi.w  #18,(a0)
                bra.s   opnext
opdecint:
                tst.w   (a0)
                beq.s   opnext
                subi.w  #18,(a0)
opnext:         addq.l  #2,a0
                addq.w  #1,d0
                cmp.w   #4,d0
                bne.s   oploop

opend:          lea     opcol0,a0
                lea     opctr0,a1
                moveq   #3,d0
oploop1:
                movea.l #optioncolors,a2
                adda.w  (a1)+,a2
                move.l  a2,(a0)+
                dbra    d0,oploop1

                moveq   #18,d0
                tst.w   player1plays
                beq.s   pldeccol1
                tst.w   player1scocol
                beq.s   plend1
                sub.w   d0,player1scocol
                bra.s   plend1
pldeccol1:
                cmpi.w  #4*18,player1scocol
                beq.s   plend1
                add.w   d0,player1scocol
plend1:         lea     scorecolor,a0
                adda.w  player1scocol,a0
                move.l  a0,colorbptr1
                move.l  a0,colorbptr1a

                tst.w   player2plays
                beq.s   pldeccol2
                tst.w   player2scocol
                beq.s   plend2
                sub.w   d0,player2scocol
                bra.s   plend2
pldeccol2:
                cmpi.w  #4*18,player2scocol
                beq.s   plend2
                add.w   d0,player2scocol
plend2:         lea     scorecolor1,a0
                adda.w  player2scocol,a0
                move.l  a0,colorbptr2
                move.l  a0,colorbptr2a

vbla:           move.w  newint,d0
                cmp.w   curint,d0
                beq.s   nochange
                blt.s   intup
                addi.w  #32,curint
                bra.s   nochange
intup:          subi.w  #32,curint
nochange:
                lea     pftscol,a0
                adda.w  dombo1,a0
                move.l  a0,sequencepfts+4

                movem.l (sp)+,d0-a6
                rte

riedeltje:    dc.w -1
riedeltjec:   dc.w 0
curint:       dc.w 0
newint:       dc.w 0

              endpart
              >PART 'Timer B interrupt' ;**B**

timerbtabel:  dc.l sequence0            ;0
              dc.l sequence1            ;4
              dc.l sequence2            ;8
              dc.l sequence3            ;12
              dc.l sequence4            ;16     prog by
              dc.l sequence5            ;20
              dc.l sequence6            ;24     gfx by
              dc.l sequence7            ;28     mus by
              dc.l sequence8            ;32     weird
              dc.l sequence9            ;36     hiscore
              dc.l sequencea            ;40     game over kleur
              dc.l sequencepause        ;44     pause
              dc.l sequencegrt          ;48     greetings to
              dc.l sequencegetname      ;52     getnamecol
              dc.l sequencemovie        ;56     voor 't filmpje
              dc.l sequencepfts         ;60     Press fire
              dc.l sequencestop         ;64
              dc.l sequenceintro        ;68
              dc.l sequence_end         ;72     eindscherm
              dc.l sequence_bonus       ;76

opcol0:       ds.l 1                    ;options
opcol1:       ds.l 1
opcol2:       ds.l 1
opcol3:       ds.l 1

coltimerb:      move.l  a0,-(sp)
                movea.l colorbptr1(pc),a0
                move.w  (a0)+,$ffff825c.w
                move.l  a0,colorbptr1
                movea.l colorbptr2(pc),a0
                move.w  (a0)+,$ffff825e.w
                move.l  a0,colorbptr2
                subq.w  #1,hblcounter
                bne.s   col_not
                move.w  d0,-(sp)
                movea.l timerbptr(pc),a0
                move.l  (a0)+,$00000120.w
                move.l  (a0)+,timerbcolptr
                move.b  #0,$fffffa1b.w
                move.w  (a0)+,d0
                move.b  d0,$fffffa21.w
                move.b  #8,$fffffa1b.w
                move.b  #1,$fffffa21.w
                move.w  #9,hblcounter
                move.l  a0,timerbptr
                move.w  (sp)+,d0
col_not:        movea.l (sp)+,a0
rte:            rte

coltimerb1:     move.l  a0,-(sp)
                movea.l colorbptr1a(pc),a0
                move.w  (a0)+,$ffff825c.w
                move.l  a0,colorbptr1a
                movea.l colorbptr2a(pc),a0
                move.w  (a0)+,$ffff825e.w
                move.l  a0,colorbptr2a
                subq.w  #1,hblcounter
                bne.s   t1_not
                move.b  #0,$fffffa1b.w
                move.b  #-1,$fffffa21.w
                move.b  #8,$fffffa1b.w
t1_not:         movea.l (sp)+,a0
                rte


optimerb0:      move.l  a0,-(sp)
                movea.l opcol0(pc),a0
                move.w  (a0)+,$ffff825c.w
                move.l  a0,opcol0
                subq.w  #1,hblcounter
                bne.s   t2_not
                move.w  d0,-(sp)
                movea.l timerbptr(pc),a0
                move.l  (a0)+,$00000120.w
                move.b  #0,$fffffa1b.w
                move.w  (a0)+,d0
                move.b  d0,$fffffa21.w
                move.b  #8,$fffffa1b.w
                move.b  #1,$fffffa21.w
                move.w  #9,hblcounter
                move.l  a0,timerbptr
                move.w  (sp)+,d0
t2_not:         movea.l (sp)+,a0
                rte

optimerb1:      move.l  a0,-(sp)
                movea.l opcol1(pc),a0
                move.w  (a0)+,$ffff825c.w
                move.l  a0,opcol1
                subq.w  #1,hblcounter
                bne.s   t3_not
                move.w  d0,-(sp)
                movea.l timerbptr(pc),a0
                move.l  (a0)+,$00000120.w
                move.b  #0,$fffffa1b.w
                move.w  (a0)+,d0
                move.b  d0,$fffffa21.w
                move.b  #8,$fffffa1b.w
                move.b  #1,$fffffa21.w
                move.w  #9,hblcounter
                move.l  a0,timerbptr
                move.w  (sp)+,d0
t3_not:         movea.l (sp)+,a0
                rte

optimerb2:      move.l  a0,-(sp)
                movea.l opcol2(pc),a0
                move.w  (a0)+,$ffff825c.w
                move.l  a0,opcol2
                subq.w  #1,hblcounter
                bne.s   t4_not
                move.w  d0,-(sp)
                movea.l timerbptr(pc),a0
                move.l  (a0)+,$00000120.w
                move.b  #0,$fffffa1b.w
                move.w  (a0)+,d0
                move.b  d0,$fffffa21.w
                move.b  #8,$fffffa1b.w
                move.b  #1,$fffffa21.w
                move.w  #9,hblcounter
                move.l  a0,timerbptr
                move.w  (sp)+,d0
t4_not:         movea.l (sp)+,a0
                rte

optimerb3:      move.l  a0,-(sp)
                movea.l opcol3(pc),a0
                move.w  (a0)+,$ffff825c.w
                move.l  a0,opcol3
                subq.w  #1,hblcounter
                bne.s   t5_not
                move.w  d0,-(sp)
                movea.l timerbptr(pc),a0
                move.l  (a0)+,$00000120.w
                move.b  #0,$fffffa1b.w
                move.w  (a0)+,d0
                move.b  d0,$fffffa21.w
                move.b  #8,$fffffa1b.w
                move.b  #1,$fffffa21.w
                move.w  #9,hblcounter
                move.l  a0,timerbptr
                move.w  (sp)+,d0
t5_not:         movea.l (sp)+,a0
                rte

timerba:        move.l  a0,-(sp)
                movea.l timerbcolptr(pc),a0
                move.w  (a0)+,$ffff825c.w
                move.l  a0,timerbcolptr
                subq.w  #1,hblcounter
                bne.s   t6_not
                move.w  d0,-(sp)
                movea.l timerbptr(pc),a0
                move.l  (a0)+,$00000120.w
                move.l  (a0)+,timerbcolptr
                move.b  #0,$fffffa1b.w
                move.w  (a0)+,d0
                move.b  d0,$fffffa21.w
                move.b  #8,$fffffa1b.w
                move.b  #1,$fffffa21.w
                move.w  #9,hblcounter
                move.l  a0,timerbptr
                move.w  (sp)+,d0
t6_not:         movea.l (sp)+,a0
                rte

timerbi:        move.l  a0,-(sp)
                lea     tempcol+12,a0
                adda.w  curint,a0
                move.l  (a0)+,$ffff824c.w
                move.l  (a0)+,$ffff8250.w
                move.l  (a0)+,$ffff8254.w
                move.l  (a0)+,$ffff8258.w
                move.l  (a0)+,$ffff825c.w
                move.b  #0,$fffffa1b.w
                move.b  #17,$fffffa21.w
                move.b  #8,$fffffa1b.w
                move.l  #timerbi1,$00000120.w
                movea.l (sp)+,a0
                rte
timerbi1:       move.l  a0,-(sp)
                lea     tempcol+16*8*2+12,a0
                adda.w  curint,a0
                move.l  (a0)+,$ffff824c.w
                move.l  (a0)+,$ffff8250.w
                move.l  (a0)+,$ffff8254.w
                move.l  (a0)+,$ffff8258.w
                move.l  (a0)+,$ffff825c.w
                move.b  #0,$fffffa1b.w
                move.b  #255,$fffffa21.w
                move.b  #8,$fffffa1b.w
                movea.l (sp)+,a0
                rte

timerb_end:     move.l  a0,-(sp)
                movea.l timerbcolptr(pc),a0
                move.l  (a0),$ffff8240+16.w
                move.l  (a0)+,$ffff8240+20.w
                move.l  (a0),$ffff8240+24.w
                move.l  (a0)+,$ffff8240+28.w
                move.l  a0,timerbcolptr
                clr.b   $fffffa1b.w
                move.b  #2,$fffffa21.w
                move.b  #8,$fffffa1b.w
                move.l  #timerb_end2,$00000120.w
                move.w  #3,hblcounter
                movea.l (sp)+,a0
                rte
timerb_end2:    move.l  a0,-(sp)
                movea.l timerbcolptr(pc),a0
                move.l  (a0),$ffff8240+16.w
                move.l  (a0)+,$ffff8240+20.w
                move.l  (a0),$ffff8240+24.w
                move.l  (a0)+,$ffff8240+28.w
                move.l  a0,timerbcolptr
                subq.w  #1,hblcounter
                bpl.s   timerb_end_ok1
                clr.b   $fffffa1b.w
                move.b  #72*2+1,$fffffa21.w
                move.b  #8,$fffffa1b.w
                move.b  #2,$fffffa21.w
                move.l  #timerb_end3,$00000120.w
                move.w  #3,hblcounter
timerb_end_ok1: movea.l (sp)+,a0
                rte
timerb_end3:    move.l  a0,-(sp)
                movea.l timerbcolptr(pc),a0
                move.l  (a0),$ffff8240+16.w
                move.l  (a0)+,$ffff8240+20.w
                move.l  (a0),$ffff8240+24.w
                move.l  (a0)+,$ffff8240+28.w
                move.l  a0,timerbcolptr
                subq.w  #1,hblcounter
                bpl.s   timerb_end_ok1
                clr.b   $fffffa1b.w
                movea.l (sp)+,a0
                rte

timerbcolptr: ds.l 1                    ;bss

timerbptr:    ds.l 1                    ;bss
colorbptr1:   ds.l 1                    ;bss
colorbptr1a:  ds.l 1                    ;bss
colorbptr2:   ds.l 1                    ;bss
colorbptr2a:  ds.l 1                    ;bss

newx:         dc.w 68                   ; Mogelijke nieuwe waarde voor HBI
realx:        dc.w 68                   ; Standaard waarde voor HBI

* coltimerb:
* - colorbptr1 -> $ffff825c
* - colorbptr2 -> $ffff825e
*
* coltimerb1:
* - colorbptr1a -> $ffff825c
* - colorbptr2a -> $ffff825e
*
* optimerb0:
* - opcol0 -> $ffff825c
*
* optimerb1:
* - opcol1 -> $ffff825c
*
* optimerb2:
* - opcol2 -> $ffff825c
*
* optimerb3:
* - opcol3 -> $ffff825c
*
* timerba:
* - timerbcolptr -> $ffff825c
*
* timerbi + timerbi1 -> fixed 2 palette switches
*
* timerb_end + timerb_end2 + timerb_end3 -> end sequence rasters
*

; 1.l interrupt ptr
; 1.l timerbcolptr
; 1.w start value timer b data register

sequence0:    dc.l rte,0                ;nothing
              dc.w 255

sequence1:    dc.l coltimerb,0          ;
              dc.w 88
              dc.l coltimerb1,0
              dc.w 93

sequence2:    dc.l optimerb0,0
              dc.w 88
              dc.l optimerb1
              dc.w 7
              dc.l optimerb2
              dc.w 7
              dc.l optimerb3
              dc.w 7
              dc.l coltimerb1
              dc.w 48

sequence3:    dc.l coltimerb,0
              dc.w 88
              dc.l timerba,levelcol
              dc.w 5
              dc.l coltimerb1,0
              dc.w 80

sequence4:    dc.l timerba,progbycol    ;prog by
              dc.w 101
              dc.l timerba,progbycol
              dc.w 25
              dc.l coltimerb1,0
              dc.w 47

sequence5:    dc.l coltimerb1,0
              dc.w 189

sequence6:    dc.l timerba,gfxbycol     ;gfx by
              dc.w 101
              dc.l timerba,gfxbycol
              dc.w 25
              dc.l timerba,gfxbycol
              dc.w 4
              dc.l coltimerb1,0
              dc.w 35

sequence7:    dc.l timerba,musbycol     ;mus by
              dc.w 101
              dc.l timerba,musbycol
              dc.w 25
              dc.l coltimerb1,0
              dc.w 47

sequence8:    dc.l timerba,weirdbycol   ;weird
              dc.w 101
              dc.l timerba,weirdbycol
              dc.w 25
              dc.l timerba,weirdbycol
              dc.w 4
              dc.l coltimerb1,0
              dc.w 35

sequence9:    dc.l timerba,highbycol
              dc.w 101
              dc.l timerba,highbycol+18
              dc.w 25
              dc.l timerba,highbycol+36
              dc.w 4
              dc.l timerba,highbycol+54
              dc.w 4
              dc.l coltimerb1,0
              dc.w 23

sequencea:    dc.l coltimerb,0
              dc.w 88
              dc.l timerba,colgameover
              dc.w 5
              dc.l coltimerb1,0
              dc.w 80

sequencepause:dc.l coltimerb,0
              dc.w 88
              dc.l timerba,pause0col
              dc.w 6
              dc.l timerba,pause1col
              dc.w 12
              dc.l coltimerb1,0
              dc.w 59

sequencegrt:  dc.l timerba,grtcolor
              dc.w 101
              dc.l timerba,grtcolor+18
              dc.w 25
              dc.l timerba,grtcolor+18
              dc.w 4
              dc.l coltimerb1,0
              dc.w 35

sequencegetname:
              dc.l timerba,getnamecol
              dc.w 102
              dc.l timerba,getnamecol+18
              dc.w 2
              dc.l timerba,getnamecol+36
              dc.w 18
              dc.l coltimerb1,0
              dc.w 43

sequencemovie:dc.l timerba,movie0color
              dc.w 61
              dc.l timerba,movie1color
              dc.w 19
              dc.l coltimerb1,0
              dc.w 93

sequencepfts: dc.l timerba,pftscol
              dc.w 111
              dc.l coltimerb1,0
              dc.w 70

sequencestop: dc.l timerba,stop0col
              dc.w 101
              dc.l timerba,stop1col
              dc.w 12
              dc.l rte,0
              dc.w -1

sequenceintro:dc.l timerbi,-1
              dc.w 56

sequence_end: dc.l timerb_end,endcols
              dc.w 20

sequence_bonus:dc.l timerba,bonuscol
              dc.w 1
              dc.l coltimerb1,0
              dc.w 180
              dc.l rte,0
              dc.w -1

              endpart
              >PART 'DMA routines'

boot_block:   dc.w 0,1
              dc.b 5,"?"
              dc.w 0
              dc.l boot_space

score_block:  dc.w 79,1
              dc.b 5,"B"
              dc.w 0
              dc.l buffer


* d0 = -1 wrong disk
*    = -2 read error
*    = -3 write error
*    = -4 write protect

load_cake:      movem.l d1-a6,-(sp)
                st      no_8800
                lea     boot_block,a6
                bsr     dma_load
                tst.w   d0
                bne     no_load
                move.b  boot_space+2,current_disk
                lea     score_block,a6
                bsr     dma_load
no_load:        movem.l (sp)+,d1-a6
                sf      no_8800
                rts

save_cake:      movem.l d1-a6,-(sp)
                st      no_8800
                move.l  #$080b0000,$ffff8800.w
                move.l  #$090a0000,$ffff8800.w
                move.l  #$0a0d0000,$ffff8800.w
                lea     boot_block,a6
                bsr     dma_load
                tst.w   d0
                bne     no_load
                move.b  boot_space+2,current_disk
                lea     score_block,a6
                bsr     dma_save
                movem.l (sp)+,d1-a6
                sf      no_8800
                rts

no_8800:      ds.w 1

dma_load:       move.l  a6,-(sp)
                move    sr,-(sp)
                move    #$2300,sr

                move.l  (a6)+,dma_track ;track+sector !
                move.l  (a6)+,dma_side  ;side+disk+length !

                move.w  #%0000000000011000,error_mask

                move.b  dma_disk,d0
                cmp.b   #"?",d0
                beq     load_boot
                cmp.b   current_disk,d0
                bne     wrong_disk

load_boot2:     clr.w   dma_error
                clr.w   dma_error2
                clr.w   current_dma
                clr.w   errorr
                sf      dma_finished
                clr.w   realerror

                move.b  #7,$ffff8800.w
                move.b  $ffff8800.w,d0
                or.b    #%11000000,d0
                move.b  d0,$ffff8802.w

                move.b  dma_side,dma_side2+2
                move.b  $00000300.w,d0
                eor.b   d0,dma_side2+2
                move.l  dma_side2,$ffff8800.w

                move.l  #dma_load_int,$0000011c.w
                bset    #7,$fffffa09.w
                bset    #7,$fffffa15.w

                move.w  #$0090,$ffff8606.w
                move.w  #$0190,$ffff8606.w
                move.w  #$0090,$ffff8606.w

                move.l  (a6)+,dma_buffer
                move.b  dma_buffer+3,$ffff860d.w
                move.b  dma_buffer+2,$ffff860b.w
                move.b  dma_buffer+1,$ffff8609.w

                move.w  #$0080,$ffff8606.w
                nop
                nop
                move.w  #%0000000000000111,$ffff8604.w

                bsr     wait_drive

                move    (sp)+,sr
                movea.l (sp)+,a6
                move.w  errorr,d0
                rts

load_boot:      move.w  #%0000000000001000,error_mask
                bra     load_boot2

wrong_disk:     move.b  d0,new_disk
                move    (sp)+,sr
                movea.l (sp)+,a6
                moveq   #-1,d0
                rts

dma_load_int:   move.l  d0,-(sp)

                move.w  #$0080,$ffff8606
                nop
                nop
                move.w  $ffff8604,d0
                and.w   error_mask,d0
                bne     fdc_error

                clr.w   dma_error

                move.w  current_dma,d0
                beq     dma_seek
                cmp.w   #1,d0
                beq     dma_read

                clr.w   dma_error2

                addi.l  #512,dma_buffer
                subq.w  #1,dma_ctr
                bmi     dma_end
                addq.w  #1,dma_sector
                cmpi.w  #11,dma_sector
                blt.s   dma_read

                move.w  #1,dma_sector
                eori.b  #1,dma_side2+2
                move.l  dma_side2,$ffff8800.w ;correct side
                btst    #0,dma_side2+2
                beq.s   dma_read
                addq.w  #1,dma_track
                bra     dma_step

dma_read:       move.w  #$0090,$ffff8606.w
                nop
                nop
                move.w  #1,$ffff8604.w
                nop
                nop
                move.w  #$0082,$ffff8606.w
                nop
                nop
                move.w  dma_track,$ffff8604.w
                nop
                nop
                move.w  #$0084,$ffff8606.w
                nop
                nop
                move.w  dma_sector,$ffff8604.w
                nop
                nop
                move.w  #$0080,$ffff8606.w
                nop
                nop
                move.w  #%0000000010000000,$ffff8604.w
                move.w  #2,current_dma
                move.l  (sp)+,d0
                rte

dma_seek:       move.w  #$0086,$ffff8606.w
                nop
                nop
                move.w  dma_track,$ffff8604.w
                nop
                nop
                move.w  #$0080,$ffff8606.w
                nop
                nop
                move.w  #%0000000000010111,$ffff8604.w
                move.w  #1,current_dma
                move.l  (sp)+,d0
                rte

dma_step:       move.w  #$0080,$ffff8606.w
                nop
                nop
                move.w  #%0000000001010111,$ffff8604.w
                move.w  #1,current_dma
                move.l  (sp)+,d0
                rte

dma_end:        st      dma_finished
                bclr    #7,$fffffa09
                bclr    #7,$fffffa15
                move.l  (sp)+,d0
                rte

fdc_error:      move.w  d0,realerror
                move.w  current_dma,d0
                beq     fdc_err_restore
                cmp.w   #1,d0
                beq     fdc_err_restore

                addq.w  #1,dma_error
                cmpi.w  #3,dma_error
                bne     dma_read
                clr.w   dma_error

fdc_err_restore:addq.w  #1,dma_error2
                cmpi.w  #3,dma_error2
                beq     dma_dead
                move.w  #$0080,$ffff8606.w
                nop
                nop
                move.w  #%0000000000000111,$ffff8604.w
                clr.w   current_dma
                move.l  (sp)+,d0
                rte

dma_dead:       move.w  #-1,errorr
                bra     dma_end

*******************************************

dma_save:       move.l  a6,-(sp)
                move    sr,-(sp)
                move    #$2300,sr

                move.l  (a6)+,dma_track ;!!!!
                move.l  (a6)+,dma_side

                move.w  #%0000000001011000,error_mask

                move.b  dma_disk,d0
                cmp.b   current_disk,d0
                bne     wrong_disk

load_boot2x:    clr.w   dma_error
                clr.w   dma_error2
                clr.w   current_dma
                sf      dma_finished
                clr.w   errorr
                clr.w   realerror

                move.b  #7,$ffff8800.w
                move.b  $ffff8800.w,d0
                or.b    #%11000000,d0
                move.b  d0,$ffff8802.w

                move.b  dma_side,dma_side2+2
                move.b  $00000300.w,d0
                eor.b   d0,dma_side2+2
                move.l  dma_side2,$ffff8800.w

                move.l  #dma_save_int,$0000011c.w
                bset    #7,$fffffa09.w
                bset    #7,$fffffa15.w

                move.w  #$0190,$ffff8606.w
                move.w  #$0090,$ffff8606.w
                move.w  #$0190,$ffff8606.w

                move.l  (a6)+,dma_buffer
                move.b  dma_buffer+3,$ffff860d.w
                move.b  dma_buffer+2,$ffff860b.w
                move.b  dma_buffer+1,$ffff8609.w

                move.w  #$0080,$ffff8606.w
                nop
                nop
                move.w  #%0000000000000111,$ffff8604.w

                bsr     wait_drive

                move.w  realerror,d0
                beq.s   saveok
                btst    #6,d0
                bne     disk_write_protect
                moveq   #-3,d0
                bra.s   saverr
disk_write_protect:
                moveq   #-4,d0
                bra.s   saverr
saveok:         moveq   #0,d0
saverr:         move    (sp)+,sr
                movea.l (sp)+,a6
                rts

dma_save_int:   move.l  d0,-(sp)

                move.w  #$0080,$ffff8606.w
                nop
                nop
                move.w  $ffff8604.w,d0
                and.w   error_mask,d0
                bne     fdc_error2

                clr.w   dma_error

                move.w  current_dma,d0
                beq     dma_seek
                cmp.w   #1,d0
                beq     dma_save2

                clr.w   dma_error2

                addi.l  #512,dma_buffer
                subq.w  #1,dma_ctr
                bmi     dma_end
                addq.w  #1,dma_sector
                cmpi.w  #10,dma_sector
                blt.s   dma_save2

                move.w  #1,dma_sector
                eori.b  #1,dma_side2+2
                move.l  dma_side2,$ffff8800.w ;correct side
                btst    #0,dma_side2+2
                beq.s   dma_save2
                addq.w  #1,dma_track
                bra     dma_step

dma_save2:      move.w  #$0190,$ffff8606.w
                nop
                nop
                move.w  #1,$ffff8604.w
                nop
                nop
                move.w  #$0182,$ffff8606.w
                nop
                nop
                move.w  dma_track,$ffff8604.w
                nop
                nop
                move.w  #$0184,$ffff8606.w
                nop
                nop
                move.w  dma_sector,$ffff8604.w
                nop
                nop
                move.w  #$0180,$ffff8606.w
                nop
                nop
                move.w  #%0000000010100100,$ffff8604.w
                move.w  #2,current_dma
                move.l  (sp)+,d0
                rte

fdc_error2:     move.w  d0,realerror
                move.w  current_dma,d0
                beq     fdc_err_restore2
                cmp.w   #1,d0
                beq     fdc_err_restore2

                addq.w  #1,dma_error
                cmpi.w  #3,dma_error
                bne     dma_save
                clr.w   dma_error

fdc_err_restore2:addq.w #1,dma_error2
                cmpi.w  #3,dma_error2
                beq     dma_dead
                move.w  #$0080,$ffff8606.w
                nop
                nop
                move.w  #%0000000000000111,$ffff8604.w
                clr.w   current_dma
                move.l  (sp)+,d0
                rte

dma_busy:       tst.b   dma_finished
                beq.s   dma_busy
                rts

wait_drive:     tst.b   dma_finished
                beq.s   wait_drive
                move.w  d0,-(sp)
                move.w  #$0080,$ffff8606.w
wait_drive2:    move.w  $ffff8604.w,d0
                btst    #7,d0
                bne.s   wait_drive2
                move.w  (sp)+,d0
                move.l  #$0e0e0707,$ffff8800.w
                rts

dma_buffer:   dc.l 0

dma_track:    dc.w 0
dma_sector:   dc.w 0
dma_side:     dc.b 0
dma_disk:     dc.b 0
dma_ctr:      dc.w 0

dma_side2:    dc.l $0e0e0000
dma_error:    dc.w 0
dma_error2:   dc.w 0
current_dma:  dc.w 0
dma_finished: dc.b 0
current_disk: dc.b "A"
new_disk:     dc.b 0
drive_flag:   dc.b 0
to_load:      dc.w 0
error_mask:   dc.w %0000000000011000
errorr:       dc.w 0
realerror:    dc.w 0

              endpart
              >PART 'Base'
old_regs:     ds.l 100
              ds.b 1024*2
stack:        ds.l 1
              ds.b 1024*2
ustack:       ds.l 1
              ds.b 1024
              endpart

depack_space:
movie_data:   ds.b 5*1024
picture:      ibytes 'INTROPIC.BIN'
              even

              bss
              >PART 'bss'
start_bss:

alienbackground:                        ; Crapimg t/m ghostbody & picture worden
; overschreven in het spel

bsscolors:    ds.w 16*8                 ; 8 intensiteiten van elke kleur

vblflag:      ds.w 1
hblcounter:   ds.w 1

bonussymbolsbss:
              ds.b bonussymbolslijn*bonussymbolshoogte*bonussymbolspreshifts*bonusaantal
capbss:       ds.b cm1*cm2*cm3*16
crapbss:      ds.b cm1*cm2*cm3*16

bignumxbss:   ds.b 16*11*aantalchars
bblockbss:    ds.b 32*2*2*aantalbblock
buildbss:     ds.l aantalblokjes*8
smlbss:       ds.b bonuslengte*bonushoogte*aantalbonus*16

ghostbdybss:  ds.b gbytes*ghoogte*aantalghosts*16

ghosteyebss:  ds.b ebytes*ehoogte*aantaleyes*16


dirlayout:
              ds.b 39*50
              even
puntjeslayout:
              ds.b 39*50
              even
vorigerichting:
              ds.b 39*50
              even
vorigerichting1:
              ds.b 39*50
              even

keyboardblock:ds.b 256

bonusblok:                              ;bonus.s
              rept maxbonus
              ds.l 1                    ; pointer
              ds.w 1                    ; posx
              ds.w 1                    ; posy
              ds.w 1                    ; teken
              endr

ghostdata:    ds.b ngvar*aantalghosts   ;ghosts.s

mussel:       ds.w 1
musicoo:      ds.w 1
gameovertimer:ds.w 1                    ;gameover
startctr:     ds.w 1                    ;start
bblockptr:    ds.l 1
bblockscrptr: ds.l 1
leveltextl:   ds.w 1
levelptr:     ds.l 1                    ;(layout)
split:        ds.w 1                    ;scroller
whosup:       ds.w 1
templimiet:   ds.w 1
pauseteller:  ds.w 1                    ;pause
pausestat:    ds.w 1
bonusjump:    ds.w 1                    ;printbonus
beginteller:  ds.w 1                    ;begin
caught1:      ds.w 1                    ;gotcha. 1 & 2 moeten bij elkaar
caught2:      ds.w 1
attm6ptr0:    ds.l 1                    ; attract.s
attm6ptr1:    ds.l 1
logoteller:   ds.w 1
logodir:      ds.w 1
dombo1:       ds.w 1
dombo:        ds.w 1
bonusafteltijd:ds.w 1                   ;bonuslvl
uitloop:      ds.w 1                    ;checknext
btmmteller:   ds.w 1                    ;backmain
gtel:         ds.w 1                    ;printgst
lansel:       ds.w 1                    ;language
tempjiv:      ds.w 1
lanteller:    ds.w 1                    ;bss
savedata:     ds.w 1                    ;stopit
oldlang:      ds.w 1

buffer:       ds.b 256*4
keyboardtabelptr:ds.l 1
ustk:         ds.l 1
paletsave:    ds.l 8
screen:       ds.l 1
screenx:      ds.l 1
oldscreen:    ds.l 1
res:          ds.w 1
oldb:         ds.l 1
oldkey:       ds.l 1
old70:        ds.l 1
olda:         ds.l 1
old7:         ds.b 1
old9:         ds.b 1
old13:        ds.b 1
old15:        ds.b 1
old17:        ds.b 1
old11:        ds.b 1
old1d:        ds.b 1
old0d:        ds.b 1
old25:        ds.b 1
key:          ds.b 1

joy0:         ds.b 1                    ;moet in deze volgorde
joy1:         ds.b 1
joykey:       ds.b 1

oldhz:        ds.b 1
              even
tempcol:
              ds.l 200
              ds.l 1

screenbase:   ds.b 256
screenpos:
              ds.b 32000
              ds.b 32000
scherm1:      ds.b 32000
scherm2:      ds.b 32000

boot_space:   ds.b 1024

end_bss:
              endpart

              end
