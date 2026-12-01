; Relay Run - original maze chase for the Sinclair QL.
; Motorola 68000 syntax, restricted to instructions available on the 68008.
; Run as a QDOS job. This file assembles to the job body, with no loader header.
;
; A5 points to private, writable state for this copy of the job.
; A6 points to the mutable maze. Code and data references are PC-relative.
; The only fixed hardware address is the normal base-QL display memory.

MT_FRJOB equ     $05
MT_SUSJB equ     $08
MT_DMODE equ     $10
IO_OPEN  equ     $01
IO_CLOSE equ     $02
IO_FBYTE equ     $01
IO_SSTRG equ     $07
SD_CURS  equ     $0f
SD_PIXP  equ     $17
SD_CLEAR equ     $20
SD_CLRRT equ     $24
SD_SETPA equ     $27
SD_SETST equ     $28
SD_SETIN equ     $29
ERR_NC   equ     -1

WAITING  equ     0
RUNNING  equ     1
WON      equ     2
LOST     equ     3
NOWHERE  equ     -1
WIDTH    equ     25
HEIGHT   equ     21
STRIDE   equ     32
CELLS    equ     STRIDE*HEIGHT
TICKS    equ     7               ; 50 Hz QDOS frames, about 7 moves per second
FREEZE   equ     14              ; duration in movement turns
AHEAD    equ     4               ; maximum prediction distance for the interceptor
MAP_VRAM equ     $20000+40*128+14 ; map origin at pixel (56,40) in MODE 4

        bra.s   start
        dc.l    0
        dc.w    $4afb,9           ; QDOS job name marker and string length
        dc.b    "Relay Run"
        even

start:
        lea     state(pc),a5
        lea     maze(pc),a6
        moveq   #MT_DMODE,d0
        moveq   #-1,d1
        moveq   #-1,d2
        trap    #1               ; read display mode and preserve TV/monitor preference
        move.b  d1,old_mode-state(a5)
        tst.b   d1
        beq.s   open_console
        moveq   #MT_DMODE,d0
        moveq   #0,d1            ; 512x256, four colours
        moveq   #-1,d2
        trap    #1

open_console:
        lea     console(pc),a0
        moveq   #IO_OPEN,d0
        moveq   #-1,d1           ; the running job owns this console
        moveq   #0,d3            ; open a device
        trap    #2
        tst.l   d0
        bne.w   leave
        move.l  a0,channel-state(a5)
        moveq   #-1,d3
        moveq   #0,d1
        moveq   #SD_SETPA,d0
        trap    #3
        moveq   #0,d1
        moveq   #SD_SETST,d0
        trap    #3
        moveq   #7,d1
        moveq   #SD_SETIN,d0
        trap    #3
        moveq   #SD_CURS,d0
        trap    #3
        bsr.w   new_game

; Wait for a key on the ready and end screens, claiming QDOS keyboard focus.
; During play poll with a zero timeout and yield the CPU between turns.
; A queued turn persists until it is legal, so players can steer before a corner.
game_loop:
        movea.l channel-state(a5),a0
        moveq   #IO_FBYTE,d0
        moveq   #0,d3
        cmpi.b  #RUNNING,phase-state(a5)
        beq.s   read_key
        moveq   #-1,d3
read_key:
        trap    #3
        tst.l   d0
        bne.s   poll_empty
        bsr.w   handle_key
        bra.s   do_turn
poll_empty:
        cmpi.l  #ERR_NC,d0
        bne.w   close_console
do_turn:
        cmpi.b  #RUNNING,phase-state(a5)
        bne.s   wait_frame
        bsr.w   advance
wait_frame:
        moveq   #MT_SUSJB,d0
        moveq   #-1,d1
        moveq   #TICKS,d3
        suba.l  a1,a1            ; no wake-up flag
        trap    #1
        bra.s   game_loop

; D1.B is a QDOS key code. ASCII letters and the four cursor keys share
; one direction table. Q or ESC always leaves, R always starts a fresh game.
handle_key:
        cmpi.b  #27,d1
        beq.s   quit_key
        cmpi.b  #' ',d1
        beq.s   pulse_key
        move.b  d1,d2
        ori.b   #$20,d2
        cmpi.b  #'q',d2
        beq.s   quit_key
        cmpi.b  #'r',d2
        beq.w   new_game
        lea     key_pairs(pc),a0
        moveq   #7,d0
find_key:
        cmp.b   (a0)+,d1
        beq.s   got_direction
        cmp.b   -1(a0),d2
        beq.s   got_direction
        addq.l  #1,a0
        dbra    d0,find_key
        rts
got_direction:
        cmpi.b  #RUNNING,phase-state(a5)
        beq.s   remember_key
        tst.b   phase-state(a5)
        bne.s   ignore_key
        move.b  #RUNNING,phase-state(a5)
        st      hud_dirty-state(a5)
remember_key:
        move.b  (a0),queued-state(a5)
ignore_key:
        rts
pulse_key:
        cmpi.b  #RUNNING,phase-state(a5)
        bne.s   ignore_key
        tst.b   pulses-state(a5)
        beq.s   ignore_key
        tst.b   freeze-state(a5)  ; a repeated key cannot spend both pulses
        bne.s   ignore_key
        subq.b  #1,pulses-state(a5)
        move.b  #FREEZE,freeze-state(a5)
        st      hud_dirty-state(a5)
        rts
quit_key:
        moveq   #0,d0
close_console:
        move.l  d0,d7
        movea.l channel-state(a5),a0
        moveq   #SD_CLEAR,d0
        moveq   #-1,d3
        trap    #3
        moveq   #IO_CLOSE,d0
        trap    #2
        move.l  d7,d0
leave:
        move.l  d0,d7
        tst.b   old_mode-state(a5)
        beq.s   stop_job
        moveq   #MT_DMODE,d0
        move.b  old_mode-state(a5),d1
        moveq   #-1,d2
        trap    #1
stop_job:
        moveq   #MT_FRJOB,d0
        moveq   #-1,d1
        move.l  d7,d3
        trap    #1
        bra.s   stop_job

; A new game resets all progress. Clearing a sector retains spare lives
; and refills pulses. A capture only resets the actors in the current sector.
new_game:
        clr.b   level-state(a5)
        move.b  #3,lives-state(a5)
load_level:
        clr.b   remaining-state(a5)
        move.b  #2,pulses-state(a5)
        moveq   #0,d0
        move.b  level-state(a5),d0
        add.w   d0,d0
        lea     level_offsets(pc),a0
        adda.w  (a0,d0.w),a0
        move.w  (a0)+,runner_home-state(a5)
        move.w  (a0)+,tracker_home-state(a5)
        move.w  (a0)+,interceptor_home-state(a5)
        move.w  (a0)+,uplink-state(a5)
        movea.l a6,a1
        move.w  #CELLS-1,d0
copy_level:
        move.b  (a0)+,d1
        move.b  d1,(a1)+
        cmpi.b  #'*',d1
        bne.s   next_cell
        addq.b  #1,remaining-state(a5)
next_cell:
        dbra    d0,copy_level
        move.b  remaining-state(a5),total-state(a5)
        bsr.w   clear_console
        lea     title(pc),a1
        moveq   #56,d1
        moveq   #12,d2
        bsr.w   print_at
        lea     controls(pc),a1
        moveq   #56,d1
        moveq   #27,d2
        bsr.w   print_at
reset_players:
        move.w  runner_home-state(a5),runner-state(a5)
        move.w  tracker_home-state(a5),sentry_a-state(a5)
        move.w  interceptor_home-state(a5),sentry_b-state(a5)
        move.b  #NOWHERE,direction-state(a5)
        move.b  #NOWHERE,queued-state(a5)
        clr.b   phase-state(a5)
        clr.b   freeze-state(a5)
        clr.b   turn-state(a5)
        bra.w   draw_board

advance:
        move.w  runner-state(a5),old_runner-state(a5)
        move.w  sentry_a-state(a5),old_a-state(a5)
        move.w  sentry_b-state(a5),old_b-state(a5)
        bsr.w   move_runner
        bsr.w   touching_sentry
        tst.b   d0
        bne.w   caught
        move.w  runner-state(a5),d0
        cmp.w   uplink-state(a5),d0
        bne.s   patrol
        tst.b   remaining-state(a5)
        bne.s   patrol
        cmpi.b  #LEVEL_COUNT-1,level-state(a5)
        beq.s   all_sectors_clear
        addq.b  #1,level-state(a5)
        bra.w   load_level
all_sectors_clear:
        move.b  #WON,phase-state(a5)
        st      hud_dirty-state(a5)
        bra.w   redraw_turn
patrol:
        tst.b   freeze-state(a5)
        beq.s   send_sentry
        subq.b  #1,freeze-state(a5)
        bne.s   redraw_turn
        st      hud_dirty-state(a5)
        bra.s   redraw_turn
send_sentry:
        ; Alternate the sentries' moves. The tracker aims at the runner.
        ; The interceptor aims ahead of the runner and guards that cell
        ; if it arrives there first. Both avoid the other sentry's cell.
        addq.b  #1,turn-state(a5)
        btst    #0,turn-state(a5)
        bne.s   patrol_b
        move.w  runner-state(a5),d0
        move.w  sentry_a-state(a5),d1
        move.w  sentry_b-state(a5),d2
        bsr.w   find_step
        move.w  d0,sentry_a-state(a5)
        bra.s   check_sentries
patrol_b:
        bsr.w   predict_runner
        move.w  sentry_a-state(a5),d2
        cmp.w   d2,d0
        bne.s   intercept_route
        move.w  runner-state(a5),d0
intercept_route:
        move.w  sentry_b-state(a5),d1
        bsr.w   find_step
        move.w  d0,sentry_b-state(a5)
check_sentries:
        bsr.w   touching_sentry
        tst.b   d0
        bne.s   caught
redraw_turn:
        move.w  old_runner-state(a5),d0
        bsr.w   draw_cell
        move.w  old_a-state(a5),d0
        bsr.w   draw_cell
        move.w  old_b-state(a5),d0
        bsr.w   draw_cell
        bsr.w   draw_actors
        tst.b   hud_dirty-state(a5)
        bne.w   draw_hud
        rts

caught:
        subq.b  #1,lives-state(a5)
        bne.w   reset_players
        move.b  #LOST,phase-state(a5)
        st      hud_dirty-state(a5)
        bra.s   redraw_turn

touching_sentry:
        move.w  runner-state(a5),d1
        moveq   #-1,d0
        cmp.w   sentry_a-state(a5),d1
        beq.s   collision_done
        cmp.w   sentry_b-state(a5),d1
        beq.s   collision_done
        moveq   #0,d0
collision_done:
        rts

; Try the requested direction first, falling back to the current heading.
; A wall or locked uplink leaves D0 negative. Off-board reads are prevented
; by the continuous outer wall and the 7 wall bytes after each visible row.
move_runner:
        move.b  queued-state(a5),d1
        bsr.s   runner_step
        tst.w   d0
        bpl.s   accept_step
        move.b  direction-state(a5),d1
        bsr.s   runner_step
        tst.w   d0
        bmi.s   runner_done
accept_step:
        move.w  d0,runner-state(a5)
        move.b  d1,direction-state(a5)
        cmpi.b  #'*',(a6,d0.w)
        bne.s   runner_done
        move.b  #' ',(a6,d0.w)
        subq.b  #1,remaining-state(a5)
        st      hud_dirty-state(a5)
        bne.s   runner_done
        ; ST does not change the flags. The final signal unlocks the uplink.
        move.w  uplink-state(a5),d0
        bra.w   draw_cell
runner_done:
        rts
runner_step:
        moveq   #-1,d0
        tst.b   d1
        bmi.s   step_done
        moveq   #0,d2
        move.b  d1,d2
        add.w   d2,d2
        lea     offsets(pc),a0
        move.w  (a0,d2.w),d0
        add.w   runner-state(a5),d0
        move.b  (a6,d0.w),d2
        cmpi.b  #'#',d2
        beq.s   blocked
        cmpi.b  #'G',d2
        bne.s   step_done
        tst.b   remaining-state(a5)
        beq.s   step_done
blocked:
        moveq   #-1,d0
step_done:
        rts

; Predict up to AHEAD legal moves along the runner's current heading.
; A wall or uplink ends the forecast at the last free square.
predict_runner:
        move.w  runner-state(a5),d0
        moveq   #0,d1
        move.b  direction-state(a5),d1
        bmi.s   prediction_done
        add.w   d1,d1
        lea     offsets(pc),a0
        move.w  (a0,d1.w),d1
        moveq   #AHEAD-1,d2
prediction_step:
        move.w  d0,d3
        add.w   d1,d3
        cmpi.b  #'#',(a6,d3.w)
        beq.s   prediction_done
        cmpi.b  #'G',(a6,d3.w)
        beq.s   prediction_done
        move.w  d3,d0
        dbra    d2,prediction_step
prediction_done:
        rts

; Reverse breadth-first search, with a byte of parent direction per map
; cell and a queue of word-sized indices. The first visit to a cell gives
; a shortest route back to the target. Stop as soon as the sentry is found.
; D0.W target, D1.W sentry, D2.W other sentry. Return next cell in D0.W,
; or the current cell if already on target or no route is available.
find_step:
        cmp.w   d0,d1
        beq.s   route_done
        move.w  d1,d5
        lea     parents-state(a5),a3
        movea.l a3,a0
        moveq   #-1,d3
        move.w  #CELLS/4-1,d4
clear_parents:
        move.l  d3,(a0)+         ; $ff means unvisited
        dbra    d4,clear_parents
        clr.b   (a3,d2.w)        ; reserve the occupied square before expanding
        clr.b   (a3,d0.w)
        lea     path_queue-state(a5),a0
        movea.l a0,a1
        move.w  d0,(a1)+
expand_cell:
        cmpa.l  a1,a0
        beq.s   no_path
        move.w  (a0)+,d4
        cmp.w   d5,d4
        beq.s   first_step

        ; Neighbours receive the reverse heading to get back to d4.
        ; The outside wall means only in-bounds, traversable indices enter
        ; the queue. No index can enter twice.
        move.w  d4,d0
        subi.w  #STRIDE,d0
        moveq   #2,d1
        bsr.s   visit_cell
        move.w  d4,d0
        addq.w  #1,d0
        moveq   #3,d1
        bsr.s   visit_cell
        move.w  d4,d0
        addi.w  #STRIDE,d0
        moveq   #0,d1
        bsr.s   visit_cell
        move.w  d4,d0
        subq.w  #1,d0
        moveq   #1,d1
        bsr.s   visit_cell
        bra.s   expand_cell

first_step:
        moveq   #0,d1
        move.b  (a3,d5.w),d1
        add.w   d1,d1
        lea     offsets(pc),a0
        add.w   (a0,d1.w),d5
no_path:
        move.w  d5,d0
route_done:
        rts

visit_cell:
        tst.b   (a3,d0.w)
        bpl.s   already_seen
        cmpi.b  #'#',(a6,d0.w)
        beq.s   already_seen
        cmpi.b  #'G',(a6,d0.w)
        beq.s   already_seen
        move.b  d1,(a3,d0.w)
        move.w  d0,(a1)+
already_seen:
        rts

; Full redraw is reserved for a new game or a respawn. During play redraw
; the old actor cells and their new sprites. Each tile is eight longwords.
draw_board:
        moveq   #0,d0
        moveq   #HEIGHT-1,d6
board_row:
        moveq   #WIDTH-1,d7
board_column:
        bsr.s   draw_cell
        addq.w  #1,d0
        dbra    d7,board_column
        addq.w  #STRIDE-WIDTH,d0
        dbra    d6,board_row
        bsr.s   draw_actors
        bra.w   draw_hud

draw_cell:
        lea     tile_floor(pc),a1
        move.b  (a6,d0.w),d1
        cmpi.b  #'#',d1
        bne.s   cell_signal
        lea     tile_wall(pc),a1
        bra.s   paint
cell_signal:
        cmpi.b  #'*',d1
        bne.s   cell_uplink
        lea     tile_signal(pc),a1
        bra.s   paint
cell_uplink:
        cmpi.b  #'G',d1
        bne.s   paint
        lea     tile_locked(pc),a1
        tst.b   remaining-state(a5)
        bne.s   paint
        lea     tile_uplink(pc),a1
        bra.s   paint
draw_actors:
        move.w  runner-state(a5),d0
        lea     tile_runner(pc),a1
        bsr.s   paint
        move.w  sentry_a-state(a5),d0
        lea     tile_sentry(pc),a1
        tst.b   freeze-state(a5)
        beq.s   paint_tracker
        lea     tile_frozen(pc),a1
paint_tracker:
        bsr.s   paint
        move.w  sentry_b-state(a5),d0
        lea     tile_interceptor(pc),a1
        tst.b   freeze-state(a5)
        beq.s   paint
        lea     tile_frozen(pc),a1

; D0.W cell index, A1 tile pixels. Preserve D0 and D4-D7/A2-A6.
; (index >> 5)*1024 selects the tile row, (index & 31)*4 the column.
paint:
        moveq   #0,d1
        move.w  d0,d1
        andi.w  #$ffe0,d1
        lsl.l   #5,d1
        move.w  d0,d2
        andi.w  #31,d2
        lsl.w   #2,d2
        add.w   d2,d1             ; visible board offset is below 32768
        lea     MAP_VRAM,a0
        adda.w  d1,a0
        moveq   #7,d3
paint_line:
        move.l  (a1)+,(a0)
        lea     128(a0),a0        ; 128 bytes per hardware raster
        dbra    d3,paint_line
        rts

draw_hud:
        sf      hud_dirty-state(a5)
        lea     hud_text(pc),a1
        move.b  level-state(a5),d0
        addi.b  #'1',d0
        move.b  d0,hud_level-hud_text(a1)
        move.b  #'0'+LEVEL_COUNT,hud_count-hud_text(a1)
        move.b  total-state(a5),d0
        addi.b  #'0',d0
        move.b  d0,hud_total-hud_text(a1)
        sub.b   remaining-state(a5),d0
        move.b  d0,hud_found-hud_text(a1)
        move.b  lives-state(a5),d0
        addi.b  #'0',d0
        move.b  d0,hud_lives-hud_text(a1)
        move.b  pulses-state(a5),d0
        addi.b  #'0',d0
        move.b  d0,hud_pulses-hud_text(a1)
        moveq   #56,d1
        move.w  #211,d2
        bsr.w   print_at
        lea     msg_ready(pc),a1
        tst.b   phase-state(a5)
        beq.s   status_message
        lea     msg_won(pc),a1
        cmpi.b  #WON,phase-state(a5)
        beq.s   status_message
        lea     msg_lost(pc),a1
        cmpi.b  #LOST,phase-state(a5)
        beq.s   status_message
        lea     msg_freeze(pc),a1
        tst.b   freeze-state(a5)
        bne.s   status_message
        lea     msg_exit(pc),a1
        tst.b   remaining-state(a5)
        beq.s   status_message
        lea     msg_search(pc),a1
status_message:
        moveq   #56,d1
        move.w  #227,d2
        bra.s   print_at

clear_console:
        movea.l channel-state(a5),a0
        moveq   #SD_CLEAR,d0
        moveq   #-1,d3
        trap    #3
        rts

; A1 points to a NUL-terminated message. D1/D2 are window-relative pixels.
; Use the ROM font for the status panel and the tiles for the playfield.
print_at:
        move.l  a1,-(sp)
        movea.l channel-state(a5),a0
        moveq   #-1,d3
        moveq   #SD_PIXP,d0
        trap    #3
        moveq   #SD_CLRRT,d0
        trap    #3
        movea.l (sp)+,a1
        movea.l a1,a2
text_length:
        tst.b   (a2)+
        bne.s   text_length
        suba.l  a1,a2
        move.l  a2,d2
        subq.w  #1,d2
        moveq   #IO_SSTRG,d0
        trap    #3
        rts

offsets:
        dc.w    -STRIDE,1,STRIDE,-1
key_pairs:
        dc.b    'w',0,'d',1,'s',2,'a',3
        dc.b    $d0,0,$c8,1,$d8,2,$c0,3
console:
        dc.w    console_end-console_name
console_name:
        dc.b    "con_512x256a0x0"
console_end:
title:       dc.b "R E L A Y  R U N   /   SIGNAL RECOVERY",0
controls:    dc.b "Arrows or WASD   Space: pulse   R: restart   Q: quit",0
hud_text:    dc.b "SECTOR "
hud_level:   dc.b "0/"
hud_count:   dc.b "0     CELLS "
hud_found:   dc.b "0/"
hud_total:   dc.b "0     LIVES "
hud_lives:   dc.b "0     PULSES "
hud_pulses:  dc.b "0",0
msg_ready:   dc.b "Steer to start. Recover the cells, then reach the uplink.",0
msg_search:  dc.b "Recover the signal cells. Avoid the two sentries.",0
msg_freeze:  dc.b "Pulse active. The sentries are frozen but still dangerous.",0
msg_exit:    dc.b "Uplink open! Reach the white-and-green gate.",0
msg_won:     dc.b "All sectors relayed.  R: play again   Q: quit",0
msg_lost:    dc.b "All runners lost.  R: try again   Q: quit",0

        even
        include "levels.inc"
        include "art.inc"
        even
state:
channel:    dc.l    0
runner_home:      dc.w 0
tracker_home:     dc.w 0
interceptor_home: dc.w 0
uplink:           dc.w 0
runner:     dc.w    0
sentry_a:   dc.w    0
sentry_b:   dc.w    0
old_runner: dc.w    0
old_a:      dc.w    0
old_b:      dc.w    0
old_mode:   dc.b    0
phase:      dc.b    0
direction:  dc.b    0
queued:     dc.b    0
remaining:  dc.b    0
total:      dc.b    0
lives:      dc.b    0
pulses:     dc.b    0
freeze:     dc.b    0
turn:       dc.b    0
hud_dirty:  dc.b    0
level:      dc.b    0           ; zero based, HUD adds one
maze:       dcb.b   CELLS,0
        even
parents:    dcb.b   CELLS,0
path_queue: dcb.w   CELLS,0
