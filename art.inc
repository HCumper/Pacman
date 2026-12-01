; MODE 4 tile art. Each 8-character design is doubled horizontally.
; Two words per raster row, with green in the high byte and red in the low byte.
; Legend: . black, g green, r red, w white.
tile_floor:
        dc.l    $00000000       ; ........
        dc.l    $00000000       ; ........
        dc.l    $00000000       ; ........
        dc.l    $00000000       ; ........
        dc.l    $00000000       ; ........
        dc.l    $00000000       ; ........
        dc.l    $00000000       ; ........
        dc.l    $00000000       ; ........
tile_wall:
        dc.l    $ff00ff00       ; gggggggg
        dc.l    $c0000300       ; g......g
        dc.l    $cf00f300       ; g.gggg.g
        dc.l    $c0000300       ; g......g
        dc.l    $c0000300       ; g......g
        dc.l    $cf00f300       ; g.gggg.g
        dc.l    $c0000300       ; g......g
        dc.l    $ff00ff00       ; gggggggg
tile_signal:
        dc.l    $00000000       ; ........
        dc.l    $0300c000       ; ...gg...
        dc.l    $0f03f0c0       ; ..gwwg..
        dc.l    $3f0ffcf0       ; .gwwwwg.
        dc.l    $3f0ffcf0       ; .gwwwwg.
        dc.l    $0f03f0c0       ; ..gwwg..
        dc.l    $0300c000       ; ...gg...
        dc.l    $00000000       ; ........
tile_locked:
        dc.l    $003f00fc       ; .rrrrrr.
        dc.l    $00f0000f       ; rr....rr
        dc.l    $00cc0033       ; r.r..r.r
        dc.l    $00c300c3       ; r..rr..r
        dc.l    $00c300c3       ; r..rr..r
        dc.l    $00cc0033       ; r.r..r.r
        dc.l    $00f0000f       ; rr....rr
        dc.l    $003f00fc       ; .rrrrrr.
tile_uplink:
        dc.l    $3f00fc00       ; .gggggg.
        dc.l    $f0000f00       ; gg....gg
        dc.l    $c303c3c0       ; g..ww..g
        dc.l    $cf0ff3f0       ; g.wwww.g
        dc.l    $cf0ff3f0       ; g.wwww.g
        dc.l    $c303c3c0       ; g..ww..g
        dc.l    $f0000f00       ; gg....gg
        dc.l    $3f00fc00       ; .gggggg.
tile_runner:
        dc.l    $0303c0c0       ; ...ww...
        dc.l    $0f0ff0f0       ; ..wwww..
        dc.l    $3f3cfc3c       ; .wwggww.
        dc.l    $fff0ff0f       ; wwggggww
        dc.l    $fff0ff0f       ; wwggggww
        dc.l    $3f3cfc3c       ; .wwggww.
        dc.l    $0c0c3030       ; ..w..w..
        dc.l    $3c3c3c3c       ; .ww..ww.
tile_sentry:
        dc.l    $0030000c       ; .r....r.
        dc.l    $000f00f0       ; ..rrrr..
        dc.l    $033fc0fc       ; .rrwwrr.
        dc.l    $03ffc0ff       ; rrrwwrrr
        dc.l    $03ffc0ff       ; rrrwwrrr
        dc.l    $003f00fc       ; .rrrrrr.
        dc.l    $000c0030       ; ..r..r..
        dc.l    $0030000c       ; .r....r.
tile_interceptor:
        dc.l    $00c00003       ; r......r
        dc.l    $00f0000f       ; rr....rr
        dc.l    $003c003c       ; .rr..rr.
        dc.l    $0f0ff0f0       ; ..wwww..
        dc.l    $0f0ff0f0       ; ..wwww..
        dc.l    $003c003c       ; .rr..rr.
        dc.l    $00f0000f       ; rr....rr
        dc.l    $00c00003       ; r......r
tile_frozen:
        dc.l    $30000c00       ; .g....g.
        dc.l    $0f00f000       ; ..gggg..
        dc.l    $3f03fcc0       ; .ggwwgg.
        dc.l    $ff03ffc0       ; gggwwggg
        dc.l    $ff03ffc0       ; gggwwggg
        dc.l    $3f00fc00       ; .gggggg.
        dc.l    $0c003000       ; ..g..g..
        dc.l    $30000c00       ; .g....g.
