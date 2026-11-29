    org   0x0100]

    jmp   start

; --- Data Segment ---

fuel_level:
    dw 18
max_fuel_level:
    dw 18
fuel_label:
    db 'FUEL'
fuel_accum:
    dw 0

speed_unit:
    db 'KM/H'
current_speed:
    dw 0
max_speed:
    dw 100
speed_step:
    dw 5

player_lane:
    dw 1            ; 0 = left lane, 1 = center, 2 = right lane
last_rendered_lane:
    dw 1
road_left_col:
    dw 16           ; 26 (lane 0), 16 (lane 1), 6 (lane 2)

distance_label:
    db 'DIST'
distance_traveled:
    dw 0
total_distance:
    dw 1000
distance_step:
    dw 10
dist_accum:
    dw 0

time_label:
    db 'TIME'
time_level:
    dw 10           ; 0..10 blocks
time_div:
    dw 0

score_label:
    db 'Score'
current_score:
    dw 500          ; starts at 500, +1 per meter, -50 on crash
total_score:
    dw 0

; Traffic (3 enemy cars: lane 0..2, row 7..18, active 0/1)
traffic_div:
    dw 0
spawn_pattern_idx:
    dw 0
spawn_lanes:
    db 0, 2, 1, 0, 1, 2
car_lanes:
    db 0, 2, 1
car_rows:
    db 7, 11, 15
car_active:
    db 1, 1, 1

scroll_flag:
    dw 0            ; 0 = normal/forward, 1 = reverse (at speed 0)
road_scroll_div:
    dw 0
road_scroll_phase:
    db 0            ; 0..3 phase for dashed lane dividers

; Overall game state: 0 = Running, 1 = 1000m Win, 2 = Out of Fuel, 3 = Time Up
game_status:
    dw 0
quit_flag:
    dw 0

old_int08:
    dd 0
old_int09:
    dd 0

; End-of-level messages
msg_win:
    db ' LEVEL COMPLETE! 1000M REACHED! '
msg_fuel:
    db '   GAME OVER: OUT OF FUEL!      '
msg_time:
    db '   GAME OVER: TIME RAN OUT!     '
msg_quit:
    db '         GAME EXITED            '
msg_prompt:
    db '   Press any key to exit...     '

; PCB Structure (14 words = 28 bytes per task)
; Offsets: 0:AX, 2:BX, 4:CX, 6:DX, 8:SI, 10:DI, 12:BP, 14:SP,
;          16:DS, 18:ES, 20:IP, 22:CS, 24:FLAGS, 26:NEXT
pcb:
    times 9 * 14 dw 0
current_task:
    dw 0
stacks:
    times 9 * 256 db 0  ; 9 private stacks (PCBs 0..8), 256 bytes each

; Custom sprite for NPC cars (5 rows x 12 cols)
npc_car_sprite:
    ; Row 0: Roof (inset by 2)
    dw    0x08DB, 0x08DB, 0x3320, 0x3320, 0x3320, 0x3320, 0x3320, 0x3320, 0x3320, 0x3320, 0x08DB, 0x08DB
    ; Row 1: Rear Windshield
    dw    0x08DB, 0x3320, 0x08B1, 0x08B1, 0x08B1, 0x08B1, 0x08B1, 0x08B1, 0x08B1, 0x08B1, 0x3320, 0x08DB
    ; Row 2: Main Body
    dw    0x08DB, 0x3320, 0x3320, 0x3320, 0x3320, 0x3320, 0x3320, 0x3320, 0x3320, 0x3320, 0x3320, 0x08DB
    ; Row 3: Trunk + Red Taillights
    dw    0x08DB, 0x3320, 0x4CDB, 0x4CDB, 0x3320, 0x3320, 0x3320, 0x3320, 0x4CDB, 0x4CDB, 0x3320, 0x08DB
    ; Row 4: Rear Bumper + Black Tires
    dw    0x08DB, 0x3420, 0x3420, 0x3320, 0x3320, 0x3320, 0x3320, 0x3320, 0x3320, 0x3420, 0x3420, 0x08DB

; Bonnet custom characters (36 custom chars 0x80..0xA3)
bonnet_custom_chars:
    ; --- Right Curve (0x80..0x91)
    db    0x00,0x00,0x00,0x00,0x00,0x00,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF ; 0x80
    db    0x00,0x00,0x00,0x00,0x00,0x00,0xE0,0xE0,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF ; 0x81
    db    0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF ; 0x82
    db    0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0xF8,0xF8,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF ; 0x83
    db    0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF ; 0x84
    db    0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0xE0,0xE0,0xFF,0xFF,0xFF,0xFF ; 0x85
    db    0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0xFF,0xFF,0xFF,0xFF ; 0x86
    db    0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0xE0,0xE0,0xFF,0xFF ; 0x87
    db    0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0xFF,0xFF ; 0x88
    db    0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0xFE,0xFE ; 0x89
    db    0x80,0x80,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF ; 0x8A
    db    0x00,0x00,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF ; 0x8B
    db    0x00,0x00,0xC0,0xC0,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF ; 0x8C
    db    0x00,0x00,0x00,0x00,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF ; 0x8D
    db    0x00,0x00,0x00,0x00,0xC0,0xC0,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF ; 0x8E
    db    0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0xFC,0xFC,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF ; 0x8F
    db    0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0xFE,0xFE,0xFF,0xFF ; 0x90
    db    0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0xE0,0xE0 ; 0x91

    ; --- Left Mirrored Curve (0x92..0xA3)
    db    0x00,0x00,0x00,0x00,0x00,0x00,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF ; 0x92
    db    0x00,0x00,0x00,0x00,0x00,0x00,0x07,0x07,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF ; 0x93
    db    0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF ; 0x94
    db    0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x1F,0x1F,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF ; 0x95
    db    0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF ; 0x96
    db    0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x07,0x07,0xFF,0xFF,0xFF,0xFF ; 0x97
    db    0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0xFF,0xFF,0xFF,0xFF ; 0x98
    db    0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x07,0x07,0xFF,0xFF ; 0x99
    db    0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0xFF,0xFF ; 0x9A
    db    0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x7F,0x7F ; 0x9B
    db    0x01,0x01,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF ; 0x9C
    db    0x00,0x00,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF ; 0x9D
    db    0x00,0x00,0x03,0x03,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF ; 0x9E
    db    0x00,0x00,0x00,0x00,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF ; 0x9F
    db    0x00,0x00,0x00,0x00,0x03,0x03,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF ; 0xA0
    db    0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x3F,0x3F,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF ; 0xA1
    db    0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x7F,0x7F,0xFF,0xFF ; 0xA2
    db    0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x07,0x07 ; 0xA3

; 44-column top arc on Row 19 (Cols 18..61)
bonnet_row19_arc:
    db    0x9B, 0x9A, 0x99, 0x98, 0x98, 0x97, 0x96, 0x96, 0x96, 0x95, 0x94, 0x94, 0x94, 0x94, 0x93
    db    0x92, 0x92, 0x92, 0x92, 0x92, 0x92, 0x92, 0x80, 0x80, 0x80, 0x80, 0x80, 0x80, 0x80
    db    0x81, 0x82, 0x82, 0x82, 0x82, 0x83, 0x84, 0x84, 0x84, 0x85, 0x86, 0x86, 0x87, 0x88, 0x89

; 13-column left & right ends on Row 20 (Cols 3..15 and Cols 64..76)
bonnet_row20_left:
    db    0xA3, 0x9A, 0xA2, 0x97, 0x96, 0xA1, 0x94, 0x92, 0xA0, 0x9F, 0x9E, 0x9D, 0x9C

bonnet_row20_right:
    db    0x8A, 0x8B, 0x8C, 0x8D, 0x8E, 0x80, 0x82, 0x8F, 0x84, 0x85, 0x90, 0x88, 0x91

; Steering wheel custom characters (48 chars total)
wheel_chars_part1:
    ; 31 chars -> 0x01..0x1F
    db    0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x07,0x07,0x07,0x07 ; 0x01
    db    0x00,0x00,0x00,0x00,0x03,0x03,0x03,0x03,0x7F,0x7F,0x7F,0x7F,0xFF,0xFF,0xFF,0xFF ; 0x02
    db    0x03,0x03,0x03,0x03,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF ; 0x03
    db    0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0x80,0x80,0x80,0x80 ; 0x04
    db    0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0x00,0x00,0x00,0x00 ; 0x05
    db    0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0x01,0x01,0x01,0x01 ; 0x06
    db    0xC0,0xC0,0xC0,0xC0,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF ; 0x07
    db    0x00,0x00,0x00,0x00,0xC0,0xC0,0xC0,0xC0,0xFE,0xFE,0xFE,0xFE,0xFF,0xFF,0xFF,0xFF ; 0x08
    db    0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0xE0,0xE0,0xE0,0xE0 ; 0x09
    db    0x00,0x00,0x00,0x00,0x01,0x01,0x01,0x01,0x07,0x07,0x07,0x07,0x1F,0x1F,0x1F,0x1F ; 0x0A
    db    0x7F,0x7F,0x7F,0x7F,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF ; 0x0B
    db    0x00,0x00,0x00,0x00,0x03,0x03,0x03,0x03,0x3F,0x3F,0x3F,0x3F,0xFF,0xFF,0xFF,0xFF ; 0x0C
    db    0xC0,0xC0,0xC0,0xC0,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00 ; 0x0D
    db    0x03,0x03,0x03,0x03,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00 ; 0x0E
    db    0xFF,0xFF,0xFF,0xFF,0x3F,0x3F,0x3F,0x3F,0x03,0x03,0x03,0x03,0x00,0x00,0x00,0x00 ; 0x0F
    db    0xFE,0xFE,0xFE,0xFE,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF ; 0x10
    db    0x00,0x00,0x00,0x00,0x80,0x80,0x80,0x80,0xE0,0xE0,0xE0,0xE0,0xF8,0xF8,0xF8,0xF8 ; 0x11
    db    0x3F,0x3F,0x3F,0x3F,0x7F,0x7F,0x7F,0x7F,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF ; 0x12
    db    0xFC,0xFC,0xFC,0xFC,0xF8,0xF8,0xF8,0xF8,0xF0,0xF0,0xF0,0xF0,0xFF,0xFF,0xFF,0xFF ; 0x13
    db    0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0xFF,0xFF,0xFF,0xFF ; 0x14
    db    0x00,0x00,0x00,0x00,0x03,0x03,0x03,0x03,0x0F,0x0F,0x0F,0x0F,0xFF,0xFF,0xFF,0xFF ; 0x15
    db    0x0F,0x0F,0x0F,0x0F,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF ; 0x16
    db    0xF0,0xF0,0xF0,0xF0,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF ; 0x17
    db    0x00,0x00,0x00,0x00,0xC0,0xC0,0xC0,0xC0,0xF0,0xF0,0xF0,0xF0,0xFF,0xFF,0xFF,0xFF ; 0x18
    db    0x3F,0x3F,0x3F,0x3F,0x1F,0x1F,0x1F,0x1F,0x0F,0x0F,0x0F,0x0F,0xFF,0xFF,0xFF,0xFF ; 0x19
    db    0xFC,0xFC,0xFC,0xFC,0xFE,0xFE,0xFE,0xFE,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF ; 0x1A
    db    0xFF,0xFF,0xFF,0xFF,0x7F,0x7F,0x7F,0x7F,0x7F,0x7F,0x7F,0x7F,0x1F,0x1F,0x1F,0x1F ; 0x1B
    db    0xF0,0xF0,0xF0,0xF0,0xF8,0xF8,0xF8,0xF8,0xFC,0xFC,0xFC,0xFC,0xFF,0xFF,0xFF,0xFF ; 0x1C
    db    0x1F,0x1F,0x1F,0x1F,0x07,0x07,0x07,0x07,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00 ; 0x1D
    db    0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0x3F,0x3F,0x3F,0x3F,0x00,0x00,0x00,0x00 ; 0x1E
    db    0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFC,0xFC,0xFC,0xFC,0x00,0x00,0x00,0x00 ; 0x1F

wheel_chars_part2:
    ; 16 chars -> 0xE0..0xEF
    db    0xF8,0xF8,0xF8,0xF8,0xE0,0xE0,0xE0,0xE0,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00 ; 0xE0
    db    0x0F,0x0F,0x0F,0x0F,0x1F,0x1F,0x1F,0x1F,0x3F,0x3F,0x3F,0x3F,0xFF,0xFF,0xFF,0xFF ; 0xE1
    db    0xFF,0xFF,0xFF,0xFF,0xFE,0xFE,0xFE,0xFE,0xFE,0xFE,0xFE,0xFE,0xF8,0xF8,0xF8,0xF8 ; 0xE2
    db    0x0F,0x0F,0x0F,0x0F,0x03,0x03,0x03,0x03,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00 ; 0xE3
    db    0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0x7F,0x7F,0x7F,0x7F,0x0F,0x0F,0x0F,0x0F ; 0xE4
    db    0xC0,0xC0,0xC0,0xC0,0xF8,0xF8,0xF8,0xF8,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF ; 0xE5
    db    0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x80,0x80,0x80,0x80,0xFE,0xFE,0xFE,0xFE ; 0xE6
    db    0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x01,0x01,0x01,0x01,0x7F,0x7F,0x7F,0x7F ; 0xE7
    db    0x03,0x03,0x03,0x03,0x1F,0x1F,0x1F,0x1F,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF ; 0xE8
    db    0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFE,0xFE,0xFE,0xFE,0xF0,0xF0,0xF0,0xF0 ; 0xE9
    db    0xF0,0xF0,0xF0,0xF0,0xC0,0xC0,0xC0,0xC0,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00 ; 0xEA
    db    0xFF,0xFF,0xFF,0xFF,0x07,0x07,0x07,0x07,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00 ; 0xEB
    db    0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0x0F,0x0F,0x0F,0x0F,0x00,0x00,0x00,0x00 ; 0xEC
    db    0xC0,0xC0,0xC0,0xC0,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0x7F,0x7F,0x7F,0x7F ; 0xED
    db    0x03,0x03,0x03,0x03,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFE,0xFE,0xFE,0xFE ; 0xEE
    db    0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xF0,0xF0,0xF0,0xF0,0x00,0x00,0x00,0x00 ; 0xEF

wheel_chars_part3:
    ; 1 char -> 0xF4
    db    0xFF,0xFF,0xFF,0xFF,0xE0,0xE0,0xE0,0xE0,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00 ; 0xF4

; 6 rows (Rows 19..24) x 14 cols (Cols 64..77); 0x0000 = skip/transparent
steering_wheel_grid:
    ; Row 19 (over Bright Green grass 0xA)
    dw    0x0000, 0x0000, 0xA001, 0xA002, 0xA003, 0xA004, 0xA005, 0xA005, 0xA006, 0xA007, 0xA008, 0xA009, 0x0000, 0x0000
    ; Row 20 (Cols 65..67 over bonnet; Cols 68..73 skipped for smooth bonnet curve; Cols 74..76 over grass 0xA)
    dw    0x0000, 0x600A, 0x600B, 0x060C, 0x0000, 0x0000, 0x0000, 0x0000, 0x0000, 0x0000, 0xA00F, 0xA010, 0xA011, 0x0000
    ; Row 21 (over Charcoal dashboard 0x5: black rim/spokes 0x50 + light grey hub 0x57)
    dw    0x0000, 0x5012, 0x5013, 0x5014, 0x5014, 0x5715, 0x5716, 0x5717, 0x5718, 0x5014, 0x5014, 0x5019, 0x501A, 0x0000
    ; Row 22 (over Charcoal dashboard 0x5)
    dw    0x0000, 0x501B, 0x501C, 0x0000, 0x0000, 0x571D, 0x571E, 0x571F, 0x57E0, 0x0000, 0x0000, 0x50E1, 0x50E2, 0x0000
    ; Row 23 (over Charcoal dashboard 0x5)
    dw    0x0000, 0x50E3, 0x50E4, 0x50E5, 0x50E6, 0x0000, 0x0000, 0x0000, 0x0000, 0x50E7, 0x50E8, 0x50E9, 0x50EA, 0x0000
    ; Row 24 (over Charcoal dashboard 0x5)
    dw    0x0000, 0x0000, 0x0000, 0x50EB, 0x50EC, 0x5005, 0x50ED, 0x50EE, 0x5005, 0x50EF, 0x50F4, 0x0000, 0x0000, 0x0000

; --- END OF DATA SEGMENT ---


; --- START OF SUBROUTINES ---

clear_screen:
    push  ax
    push  cx
    push  es
    push  di

    mov   ax, 0xB800
    mov   es, ax
    mov   cx, 2000
    xor   di, di
    mov   ax, 0x0720
    cld   
    rep   stosw

    pop   di
    pop   es
    pop   cx
    pop   ax
    ret   

draw_sky_and_land:
    call  clear_screen
    push  ax
    push  cx
    push  es
    push  di

    mov   ax, 0xB800
    mov   es, ax
    mov   cx, 560                 ; first 7 rows (Rows 0..6)
    xor   di, di
    mov   ax, 0xB020              ; light cyan sky
    cld   
    rep   stosw

    mov   cx, 1120                ; next 14 rows (Rows 7..20)
    mov   ax, 0xAE20              ; bright green land
    rep   stosw

    pop   di
    pop   es
    pop   cx
    pop   ax
    ret   

draw_road:
    push  ax
    push  bx
    push  cx
    push  es
    push  di

    ; Unlock bright background colors (0x8..0xF) so 0x8x/0xAx don't blink
    mov   ax, 0x1003
    xor   bl, bl
    int   0x10

    call  redraw_road_window

    pop   di
    pop   es
    pop   cx
    pop   bx
    pop   ax
    ret   

; Redraws Grass + 48-col Straight Road + Active Enemy Cars on Rows 7..18
redraw_road_window:
    push  ax
    push  bx
    push  cx
    push  dx
    push  si
    push  di
    push  es

    mov   ax, 0xB800
    mov   es, ax
    cld   

    mov   cx, 12                  ; Rows 7..18 (12 rows)
    mov   bx, 7                   ; current row index

.row_loop:
    push  cx
    push  bx

    ; Row offset = bx * 160
    mov   ax, bx
    mov   dl, 160
    mul   dl
    mov   di, ax                  ; DI = start of row (Col 0)

    ; 1. Fill Cols 4..79 with Bright Green grass (skips Col 2 Time Bar!)
    push  di
    add   di, 8                   ; Col 4
    mov   cx, 76
    mov   ax, 0x0ADB
    rep   stosw
    pop   di

    ; 2. Draw 48-col Straight Road at [road_left_col]
    mov   ax, [road_left_col]
    shl   ax, 1
    add   di, ax                  ; DI = road left edge

    mov   word [es:di], 0x0FDB    ; Left white border
    push  di
    add   di, 2
    mov   cx, 46
    mov   ax, 0x08DB              ; Dark grey asphalt
    rep   stosw
    mov   word [es:di], 0x0FDB    ; Right white border
    pop   di

    ; 3. Draw dashed lane dividers using (row + road_scroll_phase)
    mov   al, bl
    add   al, [road_scroll_phase]
    test  al, 2
    jz    .next_row
    mov   word [es:di + 30], 0x0FDB   ; Divider 1 (+15 cols)
    mov   word [es:di + 64], 0x0FDB   ; Divider 2 (+32 cols)

.next_row:
    pop   bx
    pop   cx
    inc   bx
    loop  .row_loop

    call  draw_all_enemy_cars

    pop   es
    pop   di
    pop   si
    pop   dx
    pop   cx
    pop   bx
    pop   ax
    ret   

draw_time_bar:
    push  ax
    push  bx
    push  cx
    push  dx
    push  es
    push  di

    mov   ax, 0xB800
    mov   es, ax
    mov   di, 804                 ; Row 5, Col 2 (5*160 + 2*2)

    ; Print "Time" label on Row 4, Cols 1..4
    push  di
    sub   di, 164                 ; Row 4, Col 0
    mov   word [es:di + 2], 0xBF54 ; 'T'
    mov   word [es:di + 4], 0xBF69 ; 'i'
    mov   word [es:di + 6], 0xBF6D ; 'm'
    mov   word [es:di + 8], 0xBF65 ; 'e'
    pop   di

    ; Clamp [time_level] to 0..10 in BX
    mov   bx, [time_level]
    cmp   bx, 10
    jbe   time_level_ok
    mov   bx, 10
time_level_ok:
    mov   cx, 10                  ; 10 rows total (CX counts 10 down to 1)
time_bar_loop:
    cmp   cx, bx                  ; if current row index <= time_level, draw red
    jbe   time_draw_red
    mov   ax, 0x0720              ; empty/drained black slot
    jmp   time_store_cell

time_draw_red:
    mov   ax, 0x04DB              ; filled red time block

time_store_cell:
    mov   [es:di], ax
    add   di, 160
    loop  time_bar_loop

    pop   di
    pop   es
    pop   dx
    pop   cx
    pop   bx
    pop   ax
    ret   

draw_remaining_distance:
    push  ax
    push  bx
    push  cx
    push  dx
    push  si
    push  di
    push  es

    mov   ax, 0xB800
    mov   es, ax
    cld   
    mov   di, 6                   ; Row 0, Col 3 (3 * 2 = 6)

    ; 1. Print "DIST"
    mov   si, distance_label
    add   di, 2                   ; DI = 8 (Col 4)
    mov   cx, 4
    mov   ah, 0xBF                ; Sky blue bg, bright white fg
dist_lbl_loop:
    lodsb
    stosw
    loop  dist_lbl_loop

    ; 2. Print 4 digits of [distance_traveled]
    add   di, 2                   ; skip 1 space
    mov   ax, [distance_traveled]
    call  print_4_digits_sky

    ; 3. Print " / "
    mov   word [es:di], 0xBF20
    add   di, 2
    mov   word [es:di], 0xBF2F
    add   di, 2
    mov   word [es:di], 0xBF20
    add   di, 2

    ; 4. Print 4 digits of [total_distance]
    mov   ax, [total_distance]
    call  print_4_digits_sky

    pop   es
    pop   di
    pop   si
    pop   dx
    pop   cx
    pop   bx
    pop   ax
    ret   

draw_score:
    push  ax
    push  cx
    push  si
    push  di
    push  es

    mov   ax, 0xB800
    mov   es, ax
    cld   
    mov   di, 324                 ; Row 2, Col 2 (2*160 + 2*2)

    ; 1. Print "Score" in Yellow on Sky Blue (0xBE)
    mov   si, score_label
    add   di, 2                   ; DI = 326 (Col 3)
    mov   cx, 5
    mov   ah, 0xBE
score_lbl_loop:
    lodsb
    stosw
    loop  score_lbl_loop

    ; 2. Skip 1 space and print 4 digits of [current_score] in White on Sky Blue (0xBF)
    add   di, 2
    mov   ax, [current_score]
    call  print_4_digits_sky

    pop   es
    pop   di
    pop   si
    pop   cx
    pop   ax
    ret   

; Draws all 3 active NPC cars (5 rows x 12 cols) clipped cleanly above Row 19 bonnet
draw_all_enemy_cars:
    push  ax
    push  bx
    push  cx
    push  dx
    push  si
    push  di
    push  es

    mov   ax, 0xB800
    mov   es, ax
    cld   

    xor   bx, bx                  ; BX = car index (0..2)
.car_draw_loop:
    cmp   byte [car_active + bx], 1
    jne   .next_enemy

    xor   dh, dh
    mov   dl, [car_rows + bx]     ; DL = top row (7..18)
    cmp   dl, 18
    ja    .next_enemy

    ; Determine visible row count (clip so bottom never overwrites Row 19 bonnet)
    mov   al, 19
    sub   al, dl                  ; max visible rows before Row 19
    cmp   al, 5
    jbe   .rows_clamped
    mov   al, 5
.rows_clamped:
    xor   ch, ch
    mov   cl, al                  ; CX = rows to draw (1..5)

    ; Compute screen column = road_left_col + 2 + (car_lane * 16)
    xor   ah, ah
    mov   al, [car_lanes + bx]
    mov   di, ax
    shl   di, 1
    shl   di, 1
    shl   di, 1
    shl   di, 1                   ; lane * 16
    add   di, [road_left_col]
    add   di, 2                   ; center 12-col sprite in 14..16 col lane
    shl   di, 1                   ; * 2 bytes per col

    ; Add row byte offset = DL * 160
    mov   al, dl
    mov   ah, 160
    mul   ah
    add   di, ax                  ; DI = top-left video offset of NPC car

    mov   si, npc_car_sprite
.sprite_row_loop:
    push  cx
    mov   cx, 12
    rep   movsw
    add   di, 136                 ; next row (160 - 24 = 136)
    pop   cx
    loop  .sprite_row_loop

.next_enemy:
    inc   bx
    cmp   bx, 3
    jb    .car_draw_loop

    pop   es
    pop   di
    pop   si
    pop   dx
    pop   cx
    pop   bx
    pop   ax
    ret   

draw_bonnet:
    push  bp
    mov   bp, sp

    push  ax
    push  bx
    push  cx
    push  dx
    push  si
    push  di
    push  es

    ; 1. Load 36 custom characters (0x80..0xA3)
    push  ds
    pop   es
    mov   bp, bonnet_custom_chars
    mov   cx, 36
    mov   dx, 0x80
    mov   bx, 0x1000
    mov   ax, 0x1100
    int   0x10

    ; 2. Set attribute 6 (DAC index 0x14) to bright orange
    mov   dx, 0x3C8
    mov   al, 0x14
    out   dx, al
    inc   dx
    mov   al, 60
    out   dx, al
    mov   al, 28
    out   dx, al
    mov   al, 2
    out   dx, al

    mov   ax, 0xB800
    mov   es, ax
    cld   

    ; 3. Row 19 (Cols 18..61 = 44 cols)
    mov   si, bonnet_row19_arc
    mov   di, 3076                ; Row 19, Col 18 (19*160 + 18*2)
    mov   cx, 44
    mov   ah, 0x86
bonnet_row19_loop:
    lodsb
    stosw
    loop  bonnet_row19_loop

    ; 4. Row 20 (Cols 3..76 = 74 cols)
    mov   di, 3206                ; Row 20, Col 3 (20*160 + 3*2)
    mov   ah, 0xA6                ; Orange on bright green grass (Cols 3..15)

    mov   si, bonnet_row20_left
    mov   cx, 13
bonnet_row20_left_loop:
    lodsb
    stosw
    loop  bonnet_row20_left_loop

    mov   cx, 48
    mov   ax, 0x86DB              ; solid orange blocks (Cols 16..63)
    rep   stosw

    mov   si, bonnet_row20_right
    mov   cx, 13
    mov   ah, 0xA6                ; Orange on bright green grass (Cols 64..76)
bonnet_row20_right_loop:
    lodsb
    stosw
    loop  bonnet_row20_right_loop

    pop   es
    pop   di
    pop   si
    pop   dx
    pop   cx
    pop   bx
    pop   ax
    pop   bp
    ret   

draw_dashboard:
    push  ax
    push  cx
    push  dx
    push  es
    push  di

    ; Tune attribute 5 (DAC index 0x05) to very dark charcoal grey
    mov   dx, 0x3C8
    mov   al, 0x05
    out   dx, al
    inc   dx
    mov   al, 9
    out   dx, al
    mov   al, 9
    out   dx, al
    mov   al, 10
    out   dx, al

    ; Fill Rows 21..24 with attribute 0x5
    mov   ax, 0xB800
    mov   es, ax
    mov   di, 3360                ; Row 21, Col 0 (21 * 160)
    mov   cx, 320                 ; 4 rows (Rows 21..24) * 80 cols
    mov   ax, 0x05DB
    cld   
    rep   stosw

    pop   di
    pop   es
    pop   dx
    pop   cx
    pop   ax
    ret   

draw_steering_wheel:
    push  bp
    push  ax
    push  bx
    push  cx
    push  dx
    push  si
    push  di
    push  es

    ; 1. Load custom characters into free slots (0x01..0x1F, 0xE0..0xEF, 0xF4)
    push  ds
    pop   es
    mov   bx, 0x1000

    mov   bp, wheel_chars_part1
    mov   cx, 31
    mov   dx, 0x01
    mov   ax, 0x1100
    int   0x10

    mov   bp, wheel_chars_part2
    mov   cx, 16
    mov   dx, 0xE0
    mov   ax, 0x1100
    int   0x10

    mov   bp, wheel_chars_part3
    mov   cx, 1
    mov   dx, 0xF4
    mov   ax, 0x1100
    int   0x10

    ; 2. Blit 6x14 grid onto Rows 19..24, Cols 64..77 (skipping 0x0000 cells)
    mov   ax, 0xB800
    mov   es, ax
    mov   si, steering_wheel_grid
    mov   di, 3168                ; Row 19, Col 64 (19 * 160 + 64 * 2)
    mov   cx, 6                   ; 6 rows (Rows 19..24)
    cld   

steering_row_loop:
    push  cx
    mov   cx, 14                  ; 14 cols (Cols 64..77)
steering_col_loop:
    lodsw
    test  ax, ax
    jz    steering_skip_cell
    stosw
    jmp   steering_next_col
steering_skip_cell:
    add   di, 2
steering_next_col:
    loop  steering_col_loop

    add   di, 132                 ; Next row (160 - 14*2 = 132)
    pop   cx
    loop  steering_row_loop

    pop   es
    pop   di
    pop   si
    pop   dx
    pop   cx
    pop   bx
    pop   ax
    pop   bp
    ret   

draw_fuel_bar:
    push  ax
    push  cx
    push  si
    push  di
    push  es

    mov   ax, 0xB800
    mov   es, ax
    cld   

    ; 1. Row 21, Cols 44..47: "FUEL" label in White on Charcoal (0x5F)
    mov   si, fuel_label
    mov   di, 3448                ; 21*160 + 44*2
    mov   cx, 4
    mov   ah, 0x5F
fuel_label_loop:
    lodsb
    stosw
    loop  fuel_label_loop

    ; 2. Row 22, Cols 36..55: Top border of gauge box
    mov   di, 3592                ; 22*160 + 36*2
    mov   ax, 0x5FDA              ; '┌'
    stosw
    mov   cx, 18
    mov   ax, 0x5FC4              ; '─'
fuel_bar_outline_loop1:
    mov   [es:di], ax
    add   di, 2
    loop  fuel_bar_outline_loop1

    mov   ax, 0x5FBF              ; '┐'
    stosw

    ; 3. Row 23: 'E' (Col 34), left/right walls (Cols 36 & 55), 'F' (Col 57)
    mov   word [es:3748], 0x5F45  ; 'E'
    mov   word [es:3752], 0x5FB3  ; '│'
    mov   word [es:3790], 0x5FB3  ; '│'
    mov   word [es:3794], 0x5F46  ; 'F'

    ; 4. Row 24, Cols 36..55: Bottom border of gauge box
    mov   di, 3912                ; 24*160 + 36*2
    mov   ax, 0x5FC0              ; '└'
    mov   [es:di], ax
    add   di, 2
    mov   cx, 18
    mov   ax, 0x5FC4              ; '─'
fuel_bar_outline_loop2:
    mov   [es:di], ax
    add   di, 2
    loop  fuel_bar_outline_loop2

    mov   ax, 0x5FD9              ; '┘'
    mov   [es:di], ax

    ; 5. Fill the 18 inner bar cells on Row 23 (Cols 37..54)
    call  update_fuel_bar

    pop   es
    pop   di
    pop   si
    pop   cx
    pop   ax
    ret   

; Updates only the 18 inner fuel cells on Row 23 (Cols 37..54)
update_fuel_bar:
    push  ax
    push  bx
    push  cx
    push  di
    push  es

    mov   ax, 0xB800
    mov   es, ax
    mov   di, 3754                ; 23*160 + 37*2 (first inner cell)
    cld   

    ; Load and clamp fuel_level to 0..18
    xor   ax, ax
    mov   al, [fuel_level]
    cmp   al, 18
    jbe   update_fuel_level_ok
    mov   al, 18
update_fuel_level_ok:
    mov   bl, al                  ; BL = filled block count (0..18)

    ; Pick bar color based on remaining fuel
    mov   ah, 0x0A                ; Bright Green on Black (> 9 blocks)
    cmp   bl, 9
    ja    update_fuel_color_ready
    mov   ah, 0x0E                ; Yellow on Black (5..9 blocks)
    cmp   bl, 4
    ja    update_fuel_color_ready
    mov   ah, 0x0C                ; Bright Red on Black (0..4 blocks)

update_fuel_color_ready:
    xor   cx, cx
    mov   cl, bl
    jcxz  update_fuel_draw_empty
    mov   al, 0xDB                ; Solid full block
    rep   stosw

update_fuel_draw_empty:
    mov   cl, 18
    sub   cl, bl
    jcxz  update_fuel_done
    mov   ax, 0x0020              ; Space on Pure Black
    rep   stosw

update_fuel_done:
    pop   es
    pop   di
    pop   cx
    pop   bx
    pop   ax
    ret   

draw_speed_meter:
    push  ax
    push  cx
    push  si
    push  di
    push  es

    mov   ax, 0xB800
    mov   es, ax
    cld   

    mov   di, 3374                ; Row 21, Col 7
    mov   ax, 0x5FDA              ; '┌'
    stosw
    mov   word [es:di + 158], 0x5FB3
    mov   word [es:di + 318], 0x5FB3
    mov   cx, 10
    mov   ax, 0x5FC4              ; '─'
speed_meter_boundary_loop1:
    stosw
    loop  speed_meter_boundary_loop1

    mov   ax, 0x5FBF              ; '┐'
    stosw
    add   di, 456
    mov   ax, 0x5FC0              ; '└'
    stosw
    mov   cx, 10
    mov   ax, 0x5FC4              ; '─'
speed_meter_boundary_loop2:
    stosw
    loop  speed_meter_boundary_loop2

    mov   ax, 0x5FD9              ; '┘'
    stosw

    sub   di, 162
    mov   al, 0xB3
    stosw
    sub   di, 162
    mov   al, 0xB3
    stosw

    ; Print "KM/H" on Row 23 (DI = 3704)
    mov   di, 3704
    mov   si, speed_unit
    mov   ah, 0x5E
    mov   cx, 4
speed_unit_loop:
    lodsb
    stosw
    loop  speed_unit_loop

    call  update_speed_meter

    pop   es
    pop   di
    pop   si
    pop   cx
    pop   ax
    ret   

; Updates the 3 numeric speed digits at DI = 3544 (Row 22)
update_speed_meter:
    push  ax
    push  bx
    push  dx
    push  di
    push  es

    mov   ax, 0xB800
    mov   es, ax
    mov   di, 3544
    cld   

    mov   ax, [current_speed]
    mov   bl, 100
    div   bl                      ; AL = hundreds, AH = remainder
    mov   dl, ah                  ; save remainder

    mov   ah, 0x5E                ; Bright Yellow on Charcoal
    add   al, '0'
    stosw

    xor   ax, ax
    mov   al, dl
    mov   bl, 10
    div   bl                      ; AL = tens, AH = ones
    mov   dl, ah

    mov   ah, 0x5E
    add   al, '0'
    stosw

    mov   al, dl
    add   al, '0'
    stosw

    pop   es
    pop   di
    pop   dx
    pop   bx
    pop   ax
    ret   

; --- END OF SUBROUTINES ---


; --- START OF ISRs ---

kbisr:
    push  ax
    push  bx
    push  cx
    push  dx
    push  es
    push  di
    push  ds

    push  cs
    pop   ds

    in    al, 0x60                 ; read key scan code from keyboard controller

    cmp   al, 0x48                ; Up arrow
    je    increase_car_speed

    cmp   al, 0x50                ; Down arrow
    je    reverse_car

    cmp   al, 0x4B                ; Left arrow
    je    move_car_left

    cmp   al, 0x4D                ; Right arrow
    je    move_car_right

    cmp   al, 0x39                ; Spacebar
    je    decrease_car_speed

    cmp   al, 0x01                ; Escape key
    je    exit_game

    jmp   end_kbisr               ; ignore release codes & unmapped keys

increase_car_speed:
    mov   word [scroll_flag], 0   ; clear reverse flag
    mov   ax, [current_speed]
    cmp   ax, [max_speed]
    jae   end_kbisr
    add   ax, [speed_step]
    cmp   ax, [max_speed]
    jae   set_max_speed
    mov   [current_speed], ax
    jmp   end_kbisr

set_max_speed:
    mov   ax, [max_speed]
    mov   [current_speed], ax
    jmp   end_kbisr

reverse_car:
    mov   ax, [current_speed]
    cmp   ax, 0
    jnz   end_kbisr               ; only reverse at speed 0, never brake
    mov   word [scroll_flag], 1
    jmp   end_kbisr

move_car_left:
    mov   ax, [player_lane]
    cmp   ax, 0
    jle   end_kbisr               ; already at leftmost lane
    sub   ax, 1
    mov   [player_lane], ax
    jmp   end_kbisr

move_car_right:
    mov   ax, [player_lane]
    cmp   ax, 2
    jge   end_kbisr               ; already at rightmost lane
    add   ax, 1
    mov   [player_lane], ax
    jmp   end_kbisr

decrease_car_speed:
    mov   word [scroll_flag], 0
    mov   ax, [current_speed]
    cmp   ax, 0
    jle   end_kbisr
    sub   ax, [speed_step]
    jge   .store_brake
    xor   ax, ax
.store_brake:
    mov   [current_speed], ax
    jmp   end_kbisr

exit_game:
    mov   word [quit_flag], 1
    jmp   end_kbisr

end_kbisr:
    mov   al, 0x20                ; EOI
    out   0x20, al

    pop   ds
    pop   di
    pop   es
    pop   dx
    pop   cx
    pop   bx
    pop   ax
    iret  

timer_isr:
    push  ds
    push  bx
    push  ax

    push  cs
    pop   ds

    ; Index calculation for current task's PCB
    push  ax
    mov   al, [current_task]
    mov   bl, 28
    mul   bl
    mov   bx, ax
    pop   ax

    ; 1. Save current task's state
    mov   [pcb + bx + 4], cx
    mov   [pcb + bx + 6], dx
    mov   [pcb + bx + 8], si
    mov   [pcb + bx + 10], di
    mov   [pcb + bx + 12], bp
    mov   [pcb + bx + 18], es

    pop   ax                      ; original AX
    mov   [pcb + bx + 0], ax
    pop   ax                      ; original BX
    mov   [pcb + bx + 2], ax
    pop   ax                      ; original DS
    mov   [pcb + bx + 16], ax

    pop   ax                      ; original IP
    mov   [pcb + bx + 20], ax
    pop   ax                      ; original CS
    mov   [pcb + bx + 22], ax
    pop   ax                      ; original FLAGS
    mov   [pcb + bx + 24], ax
    mov   [pcb + bx + 14], sp     ; original SP

    ; 2. Switch to next task
    mov   ax, [pcb + bx + 26]     ; next task index (0..8)
    mov   [current_task], ax
    mov   bl, 28
    mul   bl
    mov   bx, ax

    ; 3. Restore next task's state
    mov   sp, [pcb + bx + 14]     ; next task's private stack pointer

    push  word [pcb + bx + 24]   ; FLAGS
    push  word [pcb + bx + 22]   ; CS
    push  word [pcb + bx + 20]   ; IP

    mov   ax, [pcb + bx + 0]
    mov   cx, [pcb + bx + 4]
    mov   dx, [pcb + bx + 6]
    mov   si, [pcb + bx + 8]
    mov   di, [pcb + bx + 10]
    mov   bp, [pcb + bx + 12]
    mov   es, [pcb + bx + 18]

    push  word [pcb + bx + 16]   ; push next task's DS temporarily
    mov   bx, [pcb + bx + 2]      ; restore next task's BX
    pop   ds                      ; restore next task's DS

    push  ax
    mov   al, 0x20                ; EOI
    out   0x20, al
    pop   ax

    iret  

; --- END OF ISRs ---


; --- PCB INITIALIZATION ---

init_pcb:
    push  ax
    push  bx
    push  cx
    push  dx
    push  di

    mov   dl, bl
    xor   ah, ah
    mov   di, ax

    mov   bl, 28
    mul   bl
    mov   bx, ax

    ; Set registers, segments, entry point, FLAGS, and NEXT link
    mov   word [pcb + bx + 0], 0          ; AX
    mov   word [pcb + bx + 2], 0          ; BX
    mov   word [pcb + bx + 4], 0          ; CX
    mov   word [pcb + bx + 6], 0          ; DX
    mov   word [pcb + bx + 8], 0          ; SI
    mov   word [pcb + bx + 10], 0         ; DI
    mov   word [pcb + bx + 12], 0         ; BP
    mov   word [pcb + bx + 16], cs        ; DS = CS (.COM model)
    mov   word [pcb + bx + 18], 0xB800    ; ES = VGA text video memory
    mov   word [pcb + bx + 20], si        ; IP = task entry label
    mov   word [pcb + bx + 22], cs        ; CS = CS
    mov   word [pcb + bx + 24], 0x0200    ; FLAGS (IF = 1, interrupts enabled)

    xor   dh, dh
    mov   [pcb + bx + 26], dx

    inc   di
    mov   cl, 8
    shl   di, cl
    add   di, stacks
    sub   di, 2
    mov   [pcb + bx + 14], di             ; SP = top of private stack

    pop   di
    pop   dx
    pop   cx
    pop   bx
    pop   ax
    ret   

init_all_pcbs:
    push  ax
    push  bx
    push  si

    xor   ax, ax
    xor   bx, bx

    mov   word [current_task], 0
    mov   word [pcb + 26], 1

    mov   al, 1
    mov   bl, 2
    mov   si, task_traffic
    call  init_pcb

    mov   al, 2
    mov   bl, 3
    mov   si, task_speed
    call  init_pcb

    mov   al, 3
    mov   bl, 4
    mov   si, task_fuel
    call  init_pcb

    mov   al, 4
    mov   bl, 5
    mov   si, task_time
    call  init_pcb

    mov   al, 5
    mov   bl, 6
    mov   si, task_distance
    call  init_pcb

    mov   al, 6
    mov   bl, 7
    mov   si, task_score
    call  init_pcb

    mov   al, 7
    mov   bl, 8
    mov   si, task_road_scroll
    call  init_pcb

    mov   al, 8
    mov   bl, 0
    mov   si, task_change_lane
    call  init_pcb

    pop   si
    pop   bx
    pop   ax
    ret   

; --- HOOK / UNHOOK ISRs ---

hook_isrs:
    push  ax
    push  bx
    push  dx
    push  es

    mov   ax, 0x3508
    int   0x21
    mov   [old_int08], bx
    mov   [old_int08 + 2], es

    mov   ax, 0x3509
    int   0x21
    mov   [old_int09], bx
    mov   [old_int09 + 2], es

    cli   
    mov   ax, 0x2508
    mov   dx, timer_isr
    int   0x21

    mov   ax, 0x2509
    mov   dx, kbisr
    int   0x21
    sti   

    pop   es
    pop   dx
    pop   bx
    pop   ax
    ret   

unhook_isrs:
    push  ax
    push  dx
    push  ds

    cli   
    lds   dx, [cs:old_int08]
    mov   ax, 0x2508
    int   0x21

    lds   dx, [cs:old_int09]
    mov   ax, 0x2509
    int   0x21
    sti   

    pop   ds
    pop   dx
    pop   ax
    ret   


; --- START OF MAIN PROGRAM (PCB 0) ---

start:
    mov   ax, cs
    mov   ds, ax
    mov   ax, 0x0003
    int   0x10

    ; Draw initial Phase 1 / Phase 2 cockpit and HUD
    call  draw_sky_and_land
    call  draw_road
    call  draw_bonnet
    call  draw_dashboard
    call  draw_fuel_bar
    call  draw_speed_meter
    call  draw_time_bar
    call  draw_remaining_distance
    call  draw_score
    call  draw_steering_wheel

    call  init_all_pcbs
    call  hook_isrs

; PCB 0 main loop: monitor level end or ESC
main_game_loop:
    cmp   word [quit_flag], 1
    je    level_finished
    cmp   word [game_status], 0
    jne   level_finished
    hlt   
    jmp   main_game_loop

level_finished:
    call  unhook_isrs
    call  show_end_message

exit:
    xor   ah, ah
    int   0x16                    ; wait for key press
    mov   ax, 0x0003
    int   0x10                    ; restore clean DOS text mode & default font
    mov   ax, 0x4C00
    int   0x21

; Displays end-of-level banner in the center of the sky (Rows 3..5, Cols 24..55)
show_end_message:
    push  ax
    push  cx
    push  si
    push  di
    push  es

    mov   ax, 0xB800
    mov   es, ax
    cld   

    mov   si, msg_quit
    mov   ah, 0x4F                ; White on Red banner
    mov   bx, [game_status]
    cmp   bx, 1
    jne   .chk_fuel
    mov   si, msg_win
    mov   ah, 0x2F                ; White on Green banner for Win
    jmp   .print_banner
.chk_fuel:
    cmp   bx, 2
    jne   .chk_time
    mov   si, msg_fuel
    jmp   .print_banner
.chk_time:
    cmp   bx, 3
    jne   .print_banner
    mov   si, msg_time

.print_banner:
    mov   di, 528                 ; Row 3, Col 24 (3*160 + 24*2)
    mov   cx, 32
.msg_loop:
    lodsb
    stosw
    loop  .msg_loop

    mov   si, msg_prompt
    mov   di, 688                 ; Row 4, Col 24 (4*160 + 24*2)
    mov   cx, 32
    mov   ah, 0x0F                ; White on Black prompt
.prompt_loop:
    lodsb
    stosw
    loop  .prompt_loop

    pop   es
    pop   di
    pop   si
    pop   cx
    pop   ax
    ret   


; --- START TASKS (PCBs 1..8) ---

; PCB 1: Traffic movement (forward & reverse) + collision detection
task_traffic:
    mov ax, [current_speed]
    cmp ax, 0
    jne .forward_traffic

    ; Check if reversing at speed 0
    cmp word [scroll_flag], 1
    jne .done
    mov ax, 25                          ; reverse traffic relative speed

.forward_traffic:
    add [traffic_div], ax
    cmp word [traffic_div], 350
    jb .done
    mov word [traffic_div], 0

    xor si, si                          ; SI = enemy car index (0..2)
.car_loop:
    cmp byte [car_active + si], 1
    jne .next_car

    cmp word [scroll_flag], 1
    je .move_car_up

    ; Normal forward driving: enemy cars move down toward player
    inc byte [car_rows + si]
    mov al, [car_rows + si]
    cmp al, 14
    jb .next_car
    cmp al, 18
    ja .respawn_top
    jmp .check_collision

.move_car_up:
    ; Reversing: enemy cars move up away from player
    dec byte [car_rows + si]
    mov al, [car_rows + si]
    cmp al, 7
    jb .respawn_top
    cmp al, 14
    jb .next_car

.check_collision:
    xor bh, bh
    mov bl, [car_lanes + si]
    cmp bx, [player_lane]
    jne .next_car

    ; COLLISION! Stop car, clear reverse, deduct 50 points, recycle enemy car
    mov word [current_speed], 0
    mov word [scroll_flag], 0
    cmp word [current_score], 50
    jbe .zero_score
    sub word [current_score], 50
    jmp .respawn_top
.zero_score:
    mov word [current_score], 0

.respawn_top:
    mov byte [car_rows + si], 7
    mov bx, [spawn_pattern_idx]
    mov al, [spawn_lanes + bx]
    mov [car_lanes + si], al
    inc bx
    cmp bx, 6
    jb .save_idx
    xor bx, bx
.save_idx:
    mov [spawn_pattern_idx], bx

.next_car:
    inc si
    cmp si, 3
    jb .car_loop

    call redraw_road_window

.done:
    hlt
    jmp task_traffic


; PCB 2: Speedometer digital readout
task_speed:
    call  update_speed_meter
    hlt   
    jmp   task_speed

; PCB 3: Fuel consumption & color-shifting fuel gauge
task_fuel:
    mov   ax, [current_speed]
    cmp   ax, 0
    je    .end_fuel_task           ; no fuel burned while stopped

    add   [fuel_accum], ax
    cmp   word [fuel_accum], 1800
    jb    .end_fuel_task
    mov   word [fuel_accum], 0

    cmp   word [fuel_level], 0
    je    .out_of_fuel
    dec   word [fuel_level]
    call  update_fuel_bar
    cmp   word [fuel_level], 0
    jne   .end_fuel_task

.out_of_fuel:
    mov   word [game_status], 2   ; 2 = Out of Fuel
.end_fuel_task:
    hlt   
    jmp   task_fuel

; PCB 4: Countdown time bar
task_time:
    inc   word [time_div]
    cmp   word [time_div], 45
    jb    .end_task_time
    mov   word [time_div], 0

    cmp   word [time_level], 0
    je    .out_of_time
    dec   word [time_level]
    call  draw_time_bar
    cmp   word [time_level], 0
    jne   .end_task_time

.out_of_time:
    mov   word [game_status], 3   ; 3 = Out of Time
.end_task_time:
    hlt   
    jmp   task_time

; PCB 5: Distance & score (increments forward, decrements slightly in reverse)
task_distance:
    mov ax, [current_speed]
    cmp ax, 0
    jne .forward_dist

    ; Reversing at speed 0
    cmp word [scroll_flag], 1
    jne .draw_dist
    inc word [dist_accum]
    cmp word [dist_accum], 10
    jb .draw_dist
    mov word [dist_accum], 0
    cmp word [distance_traveled], 0
    je .draw_dist
    dec word [distance_traveled]
    jmp .draw_dist

.forward_dist:
    add [dist_accum], ax
    cmp word [dist_accum], 20
    jb .draw_dist
    mov word [dist_accum], 0

    inc word [distance_traveled]
    inc word [current_score]
    cmp word [distance_traveled], 1000
    jb .draw_dist
    mov word [distance_traveled], 1000
    mov ax, [current_score]
    add [total_score], ax
    mov word [game_status], 1           ; 1 = Level Complete!

.draw_dist:
    call draw_remaining_distance
    hlt
    jmp task_distance

; PCB 6: Score HUD updater
task_score:
    call  draw_score
    hlt   
    jmp   task_score

; PCB 7: Road dashed line scroller (forward & reverse at speed 0)
task_road_scroll:
    mov   ax, [current_speed]
    cmp   ax, 0
    jne   .forward_scroll

    ; At speed 0: check Down Arrow reverse flag
    cmp   word [scroll_flag], 1
    jne   .done
    inc   word [road_scroll_div]
    cmp   word [road_scroll_div], 4       ; steady reverse scroll speed
    jb    .done
    mov   word [road_scroll_div], 0
    dec   byte [road_scroll_phase]        ; move dashes upward = car reversing
    and   byte [road_scroll_phase], 3
    call  redraw_road_window
    jmp   .done

.forward_scroll:
    add   [road_scroll_div], ax
    cmp   word [road_scroll_div], 150
    jb    .done
    mov   word [road_scroll_div], 0
    inc   byte [road_scroll_phase]        ; move dashes downward = car moving forward
    and   byte [road_scroll_phase], 3
    call  redraw_road_window

.done:
    hlt   
    jmp   task_road_scroll

; PCB 8: Horizontal road shift when player switches lanes
task_change_lane:
    mov   ax, [player_lane]
    cmp   ax, [last_rendered_lane]
    je    .done
    mov   [last_rendered_lane], ax

    mov   bx, 26                  ; Lane 0 (Left) -> road shifted right
    cmp   ax, 0
    je    .set_col
    mov   bx, 16                  ; Lane 1 (Center) -> road centered
    cmp   ax, 1
    je    .set_col
    mov   bx, 6                   ; Lane 2 (Right) -> road shifted left
.set_col:
    mov   [road_left_col], bx
    call  redraw_road_window

.done:
    hlt   
    jmp   task_change_lane

; --- END OF TASKS ---


; --- HELPER FUNCTIONS ---

; Prints AX as 4 zero-padded digits at ES:DI with attribute 0xBF, advances DI by 8
; Helper: Prints AX as 4 zero-padded digits at ES:DI with attribute 0xBF, advances DI by 8
print_4_digits_sky:
    push  ax
    push  bx
    push  cx
    push  dx

    mov   cx, 4
    mov   bx, 10
div_loop_4d:
    xor   dx, dx
    div   bx
    add   dl, '0'
    mov   dh, 0xBF
    push  dx
    loop  div_loop_4d

    mov   cx, 4
out_loop_4d:
    pop   ax
    stosw
    loop  out_loop_4d

    pop   dx
    pop   cx
    pop   bx
    pop   ax
    ret   
