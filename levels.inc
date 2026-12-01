; Level offsets are relative to this table so the QDOS job can load anywhere.
; Each record begins with runner, tracker, interceptor and uplink cell indices.
; The board uses # for walls, * for signal cells, G for the uplink and spaces
; for floor. Seven padding walls give the 25 visible tiles a 32-byte stride.
level_offsets:
        dc.w    switchyard-level_offsets
        dc.w    ringworks-level_offsets
        dc.w    crosslink-level_offsets
        dc.w    last_relay-level_offsets
level_offsets_end:
LEVEL_COUNT equ (level_offsets_end-level_offsets)/2

; Switchyard
switchyard:
        dc.w    1*STRIDE+1,1*STRIDE+23,17*STRIDE+7,19*STRIDE+23
        dc.b    "################################"
        dc.b    "#        *              ########"
        dc.b    "#  ######    ######  #  ########"
        dc.b    "#  #       #         #  ########"
        dc.b    "#  #  ######  #####  # *########"
        dc.b    "#  #       #      #  #  ########"
        dc.b    "#* # ####  #      #     ########"
        dc.b    "#       #  #####  ##### ########"
        dc.b    "# ####  #      #        ########"
        dc.b    "#    #         #* ####  ########"
        dc.b    "#    #   ####  #     #  ########"
        dc.b    "#    #      #        #  ########"
        dc.b    "#  #      * #        #  ########"
        dc.b    "#  #    #   #  ####  #  ########"
        dc.b    "#  ######   #     # *   ########"
        dc.b    "#  #    #      #  #     ########"
        dc.b    "#  #    #      #        ########"
        dc.b    "#         #### #  ##### ########"
        dc.b    "# #  ####      #  #   # ########"
        dc.b    "#*#                 * #G########"
        dc.b    "################################"

; Ringworks
ringworks:
        dc.w    19*STRIDE+23,2*STRIDE+2,14*STRIDE+19,1*STRIDE+1
        dc.b    "################################"
        dc.b    "#G        #             ########"
        dc.b    "#    *    #             ########"
        dc.b    "#  # ########### #####  ########"
        dc.b    "#  #                 #  ########"
        dc.b    "#  #     *              ########"
        dc.b    "#      #### ######   #  ########"
        dc.b    "#  #   #        *#   ###########"
        dc.b    "#  #                *#  ########"
        dc.b    "#  #####  ## ##  #   #  ########"
        dc.b    "#  #   #    * #  #   #  ########"
        dc.b    "#  #   #  #####  #####  ########"
        dc.b    "#  #   #         #   #  ########"
        dc.b    "####   #             #  ########"
        dc.b    "#  #   ###### ####      ########"
        dc.b    "#                    #  ########"
        dc.b    "#  #*                #  ########"
        dc.b    "#  ##### ########## ##  ########"
        dc.b    "#           * #         ########"
        dc.b    "#             #      *  ########"
        dc.b    "################################"

; Crosslink
crosslink:
        dc.w    10*STRIDE+1,2*STRIDE+23,18*STRIDE+18,19*STRIDE+23
        dc.b    "################################"
        dc.b    "# * #          #        ########"
        dc.b    "#   #    #     #    #   ########"
        dc.b    "#      * ### ##     #   ########"
        dc.b    "## ##    #     #    ## #########"
        dc.b    "#   #          #   *#   ########"
        dc.b    "#   #    # *   ## ##    ########"
        dc.b    "#   ## ###     #    #   ########"
        dc.b    "#   #    #### ##    # * ########"
        dc.b    "#   #    #     #    ############"
        dc.b    "#        # #        #   ########"
        dc.b    "## ##      #   #        ########"
        dc.b    "#   #    # #   ### ##   ########"
        dc.b    "#   ### ##     #    #   ########"
        dc.b    "#   #    #     # *  #   ########"
        dc.b    "#   #    #          ## #########"
        dc.b    "# # #    ## ####        ########"
        dc.b    "# #   *     #  # #  #   ########"
        dc.b    "# # #    #  #    #  #   ########"
        dc.b    "#*          #*   #     G########"
        dc.b    "################################"

; Last Relay
last_relay:
        dc.w    19*STRIDE+1,1*STRIDE+21,10*STRIDE+9,1*STRIDE+23
        dc.b    "################################"
        dc.b    "#  *                  #G########"
        dc.b    "# ##### ####### ##### # ########"
        dc.b    "#                     # ########"
        dc.b    "# # ###### ####### #  # ########"
        dc.b    "#   # * #       #     # ########"
        dc.b    "#   #   #   #   #      *########"
        dc.b    "#   # #### ######## ##  ########"
        dc.b    "#     *              #  ########"
        dc.b    "# ### ########## ### #  ########"
        dc.b    "# #               *  ###########"
        dc.b    "# #  ##### #### ##   #  ########"
        dc.b    "#       #  *  #  #   #  ########"
        dc.b    "# #  #  # #####         ########"
        dc.b    "# #  #  #     #* #   #  ########"
        dc.b    "# #  ### ###### ##   #  ########"
        dc.b    "# #                    *########"
        dc.b    "#    # ### ##### ### #  ########"
        dc.b    "#    * #    #    #      ########"
        dc.b    "#      #    #    #      ########"
        dc.b    "################################"
