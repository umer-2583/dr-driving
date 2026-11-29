[org 0x0100]

; --------------------------------------------------------------------------
; Phase 3 Parking Settings & Macros
; --------------------------------------------------------------------------
MAX_FORWARD_SPEED        equ 60
MAX_REVERSE_SPEED        equ 20
SPEED_POINTS_PER_STEP    equ 30
MAX_DRIVE_DISTANCE       equ 96
ALIGN_CHECK_DISTANCE     equ 64
MIN_PARK_DISTANCE        equ 80
SENSOR_YELLOW_DISTANCE   equ 32
CAR_LEFT_LIMIT           equ 14
CAR_RIGHT_LIMIT          equ 56
CAR_CENTER_X             equ 36
BAY_MIN_CAR_X            equ 32
BAY_MAX_CAR_X            equ 40
FRAMES_PER_TIME_BLOCK    equ 45

BLACK           equ 0
SKY_BLUE        equ 1
GRASS_GREEN     equ 2
ROAD_GREY       equ 3
ORANGE          equ 4
DASH_GREY       equ 5
WHITE           equ 6
RED             equ 7
DARK_RED        equ 8
YELLOW          equ 9
BAY_GREEN       equ 10
CONE_ORANGE     equ 11
WINDOW_BLUE     equ 12
LIGHT_GREY      equ 13
GREEN           equ 14
DARK_GREY       equ 15
WIN_BOX_COLOR   equ 16
LOSE_BOX_COLOR  equ 17
WHEEL_HUB_GREY  equ 18
SKY_TOP         equ 19
SKY_LOW         equ 20
BUILDING_GREY   equ 21
BUILDING_DARK   equ 22
BUILDING_TAN    equ 23
WINDOW_LIT      equ 24
HEDGE_GREEN     equ 25
TRUNK_BROWN     equ 26
HOOD_LIGHT      equ 27
HOOD_DARK       equ 28
ASPHALT_LIGHT   equ 29
CLOUD_WHITE     equ 30
SUN_YELLOW      equ 31
SIGN_BLUE       equ 32

    %macro RECT 5
    mov   byte [draw_color], %5
    mov   ax, %1
    mov   bx, %2
    mov   cx, %3
    mov   dx, %4
    call  fill_rect
%endmacro

    %macro WRITE 5
    mov   si, %1
    mov   ax, %2
    mov   bx, %3
    mov   byte [draw_color], %4
    mov   word [text_scale], %5
    call  draw_text
%endmacro

    jmp   start

; ===========================================================================
; SHARED MENU DATA
; ===========================================================================
menu_title:
    db '=== DR. DRIVING LITE ===', 0
menu_option1:
    db 'Press 1 : Highway Level (Phase 2)', 0
menu_option2:
    db 'Press 2 : Parking Level (Phase 3)', 0
menu_option3:
    db 'Press ESC : Exit', 0

; ===========================================================================
; PHASE 2 HIGHWAY DATA
; ===========================================================================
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
    dw 1            ; 0 = left, 1 = center, 2 = right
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
    dw 10
time_div:
    dw 0

score_label:
    db 'Score'
current_score:
    dw 500
total_score:
    dw 0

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
    dw 0
road_scroll_div:
    dw 0
road_scroll_phase:
    db 0

game_status:
    dw 0            ; 0=Running, 1=Win, 2=Out of Fuel, 3=Time Up
quit_flag:
    dw 0

old_int08:
    dd 0
old_int09:
    dd 0

msg_win:
    db ' LEVEL COMPLETE! 1000M REACHED! '
msg_fuel:
    db '   GAME OVER: OUT OF FUEL!      '
msg_time:
    db '   GAME OVER: TIME RAN OUT!     '
msg_quit:
    db '         GAME EXITED            '
msg_prompt:
    db '  Press any key for Menu...     '

pedal_state:
    db 0            ; 0 = none, 1 = gas, 2 = brake, 3 = reverse
pedal_timer:
    db 0            ; how many task runs the pedal stays lit
hw_banner_text:
    db '  HIGHWAY LEVEL 1  '
hw_brake_text:
    db 'BRK'
hw_gas_text:
    db 'GAS'
hw_gear_text:
    db 'GEAR'

; Skyline: first column, width, height in rows, building colour. Ends with 0xFF
skyline_data:
    db  1, 8, 2, 0x01
    db  9, 6, 3, 0x08
    db 15, 9, 2, 0x0D
    db 24, 7, 3, 0x01
    db 31, 6, 2, 0x08
    db 37, 8, 3, 0x0D
    db 45, 7, 2, 0x01
    db 52, 6, 3, 0x08
    db 58, 9, 2, 0x0D
    db 67, 6, 3, 0x01
    db 73, 6, 2, 0x08
    db 0xFF

pcb:
    times 9 * 14 dw 0
current_task:
    dw 0
stacks:
    times 9 * 256 db 0

npc_car_sprite:
    dw    0x08DB, 0x08DB, 0x3320, 0x3320, 0x3320, 0x3320, 0x3320, 0x3320, 0x3320, 0x3320, 0x08DB, 0x08DB
    dw    0x08DB, 0x3320, 0x08B1, 0x08B1, 0x08B1, 0x08B1, 0x08B1, 0x08B1, 0x08B1, 0x08B1, 0x3320, 0x08DB
    dw    0x08DB, 0x3320, 0x3320, 0x3320, 0x3320, 0x3320, 0x3320, 0x3320, 0x3320, 0x3320, 0x3320, 0x08DB
    dw    0x08DB, 0x3320, 0x4CDB, 0x4CDB, 0x3320, 0x3320, 0x3320, 0x3320, 0x4CDB, 0x4CDB, 0x3320, 0x08DB
    dw    0x08DB, 0x3420, 0x3420, 0x3320, 0x3320, 0x3320, 0x3320, 0x3320, 0x3320, 0x3420, 0x3420, 0x08DB

bonnet_custom_chars:
    ; Right Curve (0x80..0x91)
    db    0x00,0x00,0x00,0x00,0x00,0x00,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF
    db    0x00,0x00,0x00,0x00,0x00,0x00,0xE0,0xE0,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF
    db    0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF
    db    0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0xF8,0xF8,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF
    db    0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF
    db    0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0xE0,0xE0,0xFF,0xFF,0xFF,0xFF
    db    0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0xFF,0xFF,0xFF,0xFF
    db    0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0xE0,0xE0,0xFF,0xFF
    db    0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0xFF,0xFF
    db    0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0xFE,0xFE
    db    0x80,0x80,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF
    db    0x00,0x00,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF
    db    0x00,0x00,0xC0,0xC0,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF
    db    0x00,0x00,0x00,0x00,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF
    db    0x00,0x00,0x00,0x00,0xC0,0xC0,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF
    db    0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0xFC,0xFC,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF
    db    0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0xFE,0xFE,0xFF,0xFF
    db    0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0xE0,0xE0
    ; Left Mirrored Curve (0x92..0xA3)
    db    0x00,0x00,0x00,0x00,0x00,0x00,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF
    db    0x00,0x00,0x00,0x00,0x00,0x00,0x07,0x07,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF
    db    0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF
    db    0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x1F,0x1F,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF
    db    0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF
    db    0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x07,0x07,0xFF,0xFF,0xFF,0xFF
    db    0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0xFF,0xFF,0xFF,0xFF
    db    0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x07,0x07,0xFF,0xFF
    db    0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0xFF,0xFF
    db    0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x7F,0x7F
    db    0x01,0x01,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF
    db    0x00,0x00,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF
    db    0x00,0x00,0x03,0x03,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF
    db    0x00,0x00,0x00,0x00,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF
    db    0x00,0x00,0x00,0x00,0x03,0x03,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF
    db    0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x3F,0x3F,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF
    db    0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x7F,0x7F,0xFF,0xFF
    db    0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x07,0x07

bonnet_row19_arc:
    db    0x9B, 0x9A, 0x99, 0x98, 0x98, 0x97, 0x96, 0x96, 0x96, 0x95, 0x94, 0x94, 0x94, 0x94, 0x93
    db    0x92, 0x92, 0x92, 0x92, 0x92, 0x92, 0x92, 0x80, 0x80, 0x80, 0x80, 0x80, 0x80, 0x80
    db    0x81, 0x82, 0x82, 0x82, 0x82, 0x83, 0x84, 0x84, 0x84, 0x85, 0x86, 0x86, 0x87, 0x88, 0x89

bonnet_row20_left:
    db    0xA3, 0x9A, 0xA2, 0x97, 0x96, 0xA1, 0x94, 0x92, 0xA0, 0x9F, 0x9E, 0x9D, 0x9C

bonnet_row20_right:
    db    0x8A, 0x8B, 0x8C, 0x8D, 0x8E, 0x80, 0x82, 0x8F, 0x84, 0x85, 0x90, 0x88, 0x91

wheel_chars_part1:
    db    0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x07,0x07,0x07,0x07
    db    0x00,0x00,0x00,0x00,0x03,0x03,0x03,0x03,0x7F,0x7F,0x7F,0x7F,0xFF,0xFF,0xFF,0xFF
    db    0x03,0x03,0x03,0x03,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF
    db    0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0x80,0x80,0x80,0x80
    db    0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0x00,0x00,0x00,0x00
    db    0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0x01,0x01,0x01,0x01
    db    0xC0,0xC0,0xC0,0xC0,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF
    db    0x00,0x00,0x00,0x00,0xC0,0xC0,0xC0,0xC0,0xFE,0xFE,0xFE,0xFE,0xFF,0xFF,0xFF,0xFF
    db    0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0xE0,0xE0,0xE0,0xE0
    db    0x00,0x00,0x00,0x00,0x01,0x01,0x01,0x01,0x07,0x07,0x07,0x07,0x1F,0x1F,0x1F,0x1F
    db    0x7F,0x7F,0x7F,0x7F,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF
    db    0x00,0x00,0x00,0x00,0x03,0x03,0x03,0x03,0x3F,0x3F,0x3F,0x3F,0xFF,0xFF,0xFF,0xFF
    db    0xC0,0xC0,0xC0,0xC0,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00
    db    0x03,0x03,0x03,0x03,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00
    db    0xFF,0xFF,0xFF,0xFF,0x3F,0x3F,0x3F,0x3F,0x03,0x03,0x03,0x03,0x00,0x00,0x00,0x00
    db    0xFE,0xFE,0xFE,0xFE,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF
    db    0x00,0x00,0x00,0x00,0x80,0x80,0x80,0x80,0xE0,0xE0,0xE0,0xE0,0xF8,0xF8,0xF8,0xF8
    db    0x3F,0x3F,0x3F,0x3F,0x7F,0x7F,0x7F,0x7F,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF
    db    0xFC,0xFC,0xFC,0xFC,0xF8,0xF8,0xF8,0xF8,0xF0,0xF0,0xF0,0xF0,0xFF,0xFF,0xFF,0xFF
    db    0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0xFF,0xFF,0xFF,0xFF
    db    0x00,0x00,0x00,0x00,0x03,0x03,0x03,0x03,0x0F,0x0F,0x0F,0x0F,0xFF,0xFF,0xFF,0xFF
    db    0x0F,0x0F,0x0F,0x0F,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF
    db    0xF0,0xF0,0xF0,0xF0,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF
    db    0x00,0x00,0x00,0x00,0xC0,0xC0,0xC0,0xC0,0xF0,0xF0,0xF0,0xF0,0xFF,0xFF,0xFF,0xFF
    db    0x3F,0x3F,0x3F,0x3F,0x1F,0x1F,0x1F,0x1F,0x0F,0x0F,0x0F,0x0F,0xFF,0xFF,0xFF,0xFF
    db    0xFC,0xFC,0xFC,0xFC,0xFE,0xFE,0xFE,0xFE,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF
    db    0xFF,0xFF,0xFF,0xFF,0x7F,0x7F,0x7F,0x7F,0x7F,0x7F,0x7F,0x7F,0x1F,0x1F,0x1F,0x1F
    db    0xF0,0xF0,0xF0,0xF0,0xF8,0xF8,0xF8,0xF8,0xFC,0xFC,0xFC,0xFC,0xFF,0xFF,0xFF,0xFF
    db    0x1F,0x1F,0x1F,0x1F,0x07,0x07,0x07,0x07,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00
    db    0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0x3F,0x3F,0x3F,0x3F,0x00,0x00,0x00,0x00
    db    0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFC,0xFC,0xFC,0xFC,0x00,0x00,0x00,0x00

wheel_chars_part2:
    db    0xF8,0xF8,0xF8,0xF8,0xE0,0xE0,0xE0,0xE0,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00
    db    0x0F,0x0F,0x0F,0x0F,0x1F,0x1F,0x1F,0x1F,0x3F,0x3F,0x3F,0x3F,0xFF,0xFF,0xFF,0xFF
    db    0xFF,0xFF,0xFF,0xFF,0xFE,0xFE,0xFE,0xFE,0xFE,0xFE,0xFE,0xFE,0xF8,0xF8,0xF8,0xF8
    db    0x0F,0x0F,0x0F,0x0F,0x03,0x03,0x03,0x03,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00
    db    0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0x7F,0x7F,0x7F,0x7F,0x0F,0x0F,0x0F,0x0F
    db    0xC0,0xC0,0xC0,0xC0,0xF8,0xF8,0xF8,0xF8,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF
    db    0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x80,0x80,0x80,0x80,0xFE,0xFE,0xFE,0xFE
    db    0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x01,0x01,0x01,0x01,0x7F,0x7F,0x7F,0x7F
    db    0x03,0x03,0x03,0x03,0x1F,0x1F,0x1F,0x1F,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF
    db    0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFE,0xFE,0xFE,0xFE,0xF0,0xF0,0xF0,0xF0
    db    0xF0,0xF0,0xF0,0xF0,0xC0,0xC0,0xC0,0xC0,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00
    db    0xFF,0xFF,0xFF,0xFF,0x07,0x07,0x07,0x07,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00
    db    0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0x0F,0x0F,0x0F,0x0F,0x00,0x00,0x00,0x00
    db    0xC0,0xC0,0xC0,0xC0,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0x7F,0x7F,0x7F,0x7F
    db    0x03,0x03,0x03,0x03,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFE,0xFE,0xFE,0xFE
    db    0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xF0,0xF0,0xF0,0xF0,0x00,0x00,0x00,0x00

wheel_chars_part3:
    db    0xFF,0xFF,0xFF,0xFF,0xE0,0xE0,0xE0,0xE0,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00

steering_wheel_grid:
    dw    0x0000, 0x0000, 0xA001, 0xA002, 0xA003, 0xA004, 0xA005, 0xA005, 0xA006, 0xA007, 0xA008, 0xA009, 0x0000, 0x0000
    dw    0x0000, 0x600A, 0x600B, 0x060C, 0x0000, 0x0000, 0x0000, 0x0000, 0x0000, 0x0000, 0xA00F, 0xA010, 0xA011, 0x0000
    dw    0x0000, 0x5012, 0x5013, 0x5014, 0x5014, 0x5715, 0x5716, 0x5717, 0x5718, 0x5014, 0x5014, 0x5019, 0x501A, 0x0000
    dw    0x0000, 0x501B, 0x501C, 0x0000, 0x0000, 0x571D, 0x571E, 0x571F, 0x57E0, 0x0000, 0x0000, 0x50E1, 0x50E2, 0x0000
    dw    0x0000, 0x50E3, 0x50E4, 0x50E5, 0x50E6, 0x0000, 0x0000, 0x0000, 0x0000, 0x50E7, 0x50E8, 0x50E9, 0x50EA, 0x0000
    dw    0x0000, 0x0000, 0x0000, 0x50EB, 0x50EC, 0x5005, 0x50ED, 0x50EE, 0x5005, 0x50EF, 0x50F4, 0x0000, 0x0000, 0x0000

; ===========================================================================
; PHASE 3 PARKING DATA
; ===========================================================================
score_text:
    db 'SCORE 1200', 0
banner_text:
    db ' PARKING ', 7, ' LEVEL 2 ', 0
time_text:
    db 'Time', 0
sensor_text:
    db 'SENSOR: ', 0
distance_far_text:
    db '1.5 m', 0
distance_mid_text:
    db '0.8 m', 0
distance_near_text:
    db '0.2 m', 0
kmh_text:
    db 'km/h', 0
fuel_text:
    db 'FUEL', 0
empty_text:
    db 'E', 0
full_text:
    db 'F', 0
parking_letter:
    db 'P', 0
press_key_text:
    db 'Press any key', 0
brake_text:
    db 'BRK', 0
gas_text:
    db 'GAS', 0
gear_text:
    db 'GEAR', 0

win_text:
    db ' PARKED SAFELY! LEVEL COMPLETE! ', 0
crash_text:
    db ' COLLISION! HIT CAR OR CONE! ', 0
time_up_text:
    db ' TIME UP! TRY AGAIN! ', 0

car_x:
    dw 36
distance_driven:
    dw 0
car_speed:
    dw 0
gear:
    dw 0
time_blocks_left:
    dw 14
frame_count:
    dw 0
frames_since_time_drop:
    dw 0
leftover_speed:
    dw 0

key_gas:
    db 0
key_reverse:
    db 0
key_left:
    db 0
key_right:
    db 0
key_brake:
    db 0
key_esc:
    db 0
keyboard_hooked:
    db 0
old_int9_offset:
    dw 0
old_int9_segment:
    dw 0

draw_color:
    db 0
text_scale:
    dw 1
text_x:
    dw 0
text_y:
    dw 0
char_row:
    dw 0
char_col:
    dw 0
font_offset:
    dw 0
font_segment:
    dw 0
screen_buffer_segment:
    dw 0
zoom:
    dw 16
sideways_shift:
    dw 0
object_x:
    dw 0
object_y:
    dw 0
object_width:
    dw 0
bay_top_left:
    dw 0
bay_top_right:
    dw 0
bay_bottom_left:
    dw 0
bay_bottom_right:
    dw 0
bay_top_y:
    dw 0
bay_bottom_y:
    dw 0
bay_height:
    dw 0
bay_row_y:
    dw 0
bay_row_offset:
    dw 0
bay_row_left_x:
    dw 0
bay_row_width:
    dw 0
bonnet_strip_x:
    dw 0
bonnet_top_y:
    dw 0
background_shift:
    dw 0
fence_post_x:
    dw 0
dots_lit:
    dw 0
dot_number:
    dw 0
wheel_row_offset:
    dw 0
wheel_outer_half_width:
    dw 0
wheel_inner_half_width:
    dw 0
wheel_row_y:
    dw 0
radius_squared:
    dw 0
message_box_width:
    dw 0
message_box_x:
    dw 0
message_box_color:
    db 0

wheel_outer_widths:
    times 43 db 0
wheel_inner_widths:
    times 43 db 0
wheel_hub_widths:
    times 13 db 0

; Palette: red, green, blue (0..63) for colours 0..32
palette:
    db    0,  0,  0             ; 0  BLACK
    db    34, 51, 59            ; 1  SKY_BLUE
    db    22, 36, 15            ; 2  GRASS_GREEN
    db    28, 28, 30            ; 3  ROAD_GREY
    db    58, 30,  5            ; 4  ORANGE
    db    16, 17, 22            ; 5  DASH_GREY
    db    63, 63, 63            ; 6  WHITE
    db    50, 10, 12            ; 7  RED
    db    36,  6,  8            ; 8  DARK_RED
    db    63, 52, 12            ; 9  YELLOW
    db    14, 32, 22            ; 10 BAY_GREEN
    db    60, 30,  8            ; 11 CONE_ORANGE
    db    12, 16, 26            ; 12 WINDOW_BLUE
    db    50, 50, 52            ; 13 LIGHT_GREY
    db    14, 48, 20            ; 14 GREEN
    db    14, 14, 16            ; 15 DARK_GREY
    db     4, 28, 10            ; 16 WIN_BOX_COLOR
    db    40,  4,  4            ; 17 LOSE_BOX_COLOR
    db    12, 12, 14            ; 18 WHEEL_HUB_GREY
    db    18, 34, 56            ; 19 SKY_TOP
    db    44, 56, 63            ; 20 SKY_LOW
    db    30, 32, 38            ; 21 BUILDING_GREY
    db    20, 22, 28            ; 22 BUILDING_DARK
    db    48, 40, 30            ; 23 BUILDING_TAN
    db    58, 56, 30            ; 24 WINDOW_LIT
    db     8, 26, 10            ; 25 HEDGE_GREEN
    db    30, 18,  8            ; 26 TRUNK_BROWN
    db    63, 44, 18            ; 27 HOOD_LIGHT
    db    40, 18,  2            ; 28 HOOD_DARK
    db    34, 34, 36            ; 29 ASPHALT_LIGHT
    db    58, 60, 63            ; 30 CLOUD_WHITE
    db    63, 58, 24            ; 31 SUN_YELLOW
    db     8, 24, 56            ; 32 SIGN_BLUE

; Far background (drawn flat, slides slowly when steering): x, y, width, height, colour
background_list:
    ; sun
    dw    252,  8, 16, 24, SUN_YELLOW
    dw    248, 12, 24, 16, SUN_YELLOW
    ; clouds
    dw     44, 12, 28,  6, CLOUD_WHITE
    dw     50,  8, 16,  5, CLOUD_WHITE
    dw    196, 10, 26,  5, CLOUD_WHITE
    dw    202,  6, 14,  5, CLOUD_WHITE
    dw    284, 18, 30,  6, CLOUD_WHITE
    dw    290, 14, 16,  5, CLOUD_WHITE
    ; city buildings
    dw    -16, 44, 38, 28, BUILDING_GREY
    dw     24, 36, 22, 36, BUILDING_DARK
    dw     46, 50, 34, 22, BUILDING_TAN
    dw     82, 40, 26, 32, BUILDING_GREY
    dw    108, 52, 30, 20, BUILDING_DARK
    dw    140, 34, 24, 38, BUILDING_TAN
    dw    164, 46, 32, 26, BUILDING_GREY
    dw    198, 38, 22, 34, BUILDING_DARK
    dw    220, 48, 34, 24, BUILDING_TAN
    dw    256, 42, 28, 30, BUILDING_GREY
    dw    284, 52, 52, 20, BUILDING_DARK
    ; lit windows
    dw     -6, 50,  4,  3, WINDOW_LIT
    dw      6, 50,  4,  3, WINDOW_LIT
    dw     -6, 58,  4,  3, WINDOW_LIT
    dw      6, 58,  4,  3, WINDOW_LIT
    dw     29, 42,  4,  3, WINDOW_LIT
    dw     37, 42,  4,  3, WINDOW_LIT
    dw     29, 52,  4,  3, WINDOW_LIT
    dw     37, 52,  4,  3, WINDOW_LIT
    dw     52, 56,  4,  3, WINDOW_LIT
    dw     62, 56,  4,  3, WINDOW_LIT
    dw     72, 56,  4,  3, WINDOW_LIT
    dw     87, 46,  4,  3, WINDOW_LIT
    dw     97, 46,  4,  3, WINDOW_LIT
    dw     87, 56,  4,  3, WINDOW_LIT
    dw     97, 56,  4,  3, WINDOW_LIT
    dw    114, 58,  4,  3, WINDOW_LIT
    dw    126, 58,  4,  3, WINDOW_LIT
    dw    145, 40,  4,  3, WINDOW_LIT
    dw    153, 40,  4,  3, WINDOW_LIT
    dw    145, 50,  4,  3, WINDOW_LIT
    dw    153, 50,  4,  3, WINDOW_LIT
    dw    145, 60,  4,  3, WINDOW_LIT
    dw    170, 52,  4,  3, WINDOW_LIT
    dw    180, 52,  4,  3, WINDOW_LIT
    dw    188, 52,  4,  3, WINDOW_LIT
    dw    170, 62,  4,  3, WINDOW_LIT
    dw    203, 44,  4,  3, WINDOW_LIT
    dw    211, 44,  4,  3, WINDOW_LIT
    dw    203, 54,  4,  3, WINDOW_LIT
    dw    211, 54,  4,  3, WINDOW_LIT
    dw    226, 54,  4,  3, WINDOW_LIT
    dw    236, 54,  4,  3, WINDOW_LIT
    dw    246, 54,  4,  3, WINDOW_LIT
    dw    261, 48,  4,  3, WINDOW_LIT
    dw    271, 48,  4,  3, WINDOW_LIT
    dw    261, 58,  4,  3, WINDOW_LIT
    dw    271, 58,  4,  3, WINDOW_LIT
    dw    292, 58,  4,  3, WINDOW_LIT
    dw    304, 58,  4,  3, WINDOW_LIT
    dw    316, 58,  4,  3, WINDOW_LIT
    dw    328, 58,  4,  3, WINDOW_LIT
    dw    0x7FFF

; Parked cars, cones and scenery (they zoom as the car drives in): x, y, width, height, colour
parked_objects:
    ; tree (far left)
    dw     24, 62,  4, 26, TRUNK_BROWN
    dw     14, 38, 24, 10, HEDGE_GREEN
    dw     10, 46, 32, 12, HEDGE_GREEN
    dw     14, 56, 24, 10, HEDGE_GREEN
    dw     16, 42,  8,  4, GRASS_GREEN
    ; tree (left of the van)
    dw     48, 66,  4, 22, TRUNK_BROWN
    dw     40, 46, 20,  8, HEDGE_GREEN
    dw     36, 52, 28, 10, HEDGE_GREEN
    dw     40, 60, 20,  8, HEDGE_GREEN
    dw     42, 49,  6,  3, GRASS_GREEN
    ; tree (behind the big red car)
    dw    236, 66,  4, 22, TRUNK_BROWN
    dw    228, 46, 20,  8, HEDGE_GREEN
    dw    224, 52, 28, 10, HEDGE_GREEN
    dw    228, 60, 20,  8, HEDGE_GREEN
    dw    230, 49,  6,  3, GRASS_GREEN
    ; tree (far right)
    dw    278, 62,  4, 26, TRUNK_BROWN
    dw    268, 38, 24, 10, HEDGE_GREEN
    dw    264, 46, 32, 12, HEDGE_GREEN
    dw    268, 56, 24, 10, HEDGE_GREEN
    dw    270, 42,  8,  4, GRASS_GREEN
    ; street lamps
    dw    120, 50,  2, 38, LIGHT_GREY
    dw    116, 48, 10,  3, LIGHT_GREY
    dw    117, 51,  8,  2, WINDOW_LIT
    dw    200, 50,  2, 38, LIGHT_GREY
    dw    196, 48, 10,  3, LIGHT_GREY
    dw    197, 51,  8,  2, WINDOW_LIT
    ; blue P sign above the bay
    dw    159, 66,  2, 22, LIGHT_GREY
    dw    148, 48, 24, 20, SIGN_BLUE
    dw    154, 52,  3, 13, WHITE
    dw    154, 52, 10,  3, WHITE
    dw    161, 52,  3,  9, WHITE
    dw    154, 58, 10,  3, WHITE
    ; yellow dashes on the road, they rush past as you drive in
    dw     14,132, 26,  3, YELLOW
    dw     52,132, 26,  3, YELLOW
    dw    238,132, 26,  3, YELLOW
    dw    276,132, 26,  3, YELLOW
    ; concrete wheel stopper at the back of the bay
    dw    148,108, 44,  3, LIGHT_GREY
    dw    148,111, 44,  1, DARK_GREY
    ; white van (left)
    dw    70, 85, 43, 26, LIGHT_GREY
    dw    75, 88, 33, 10, WINDOW_BLUE
    dw    70,103,  5,  4, RED
    dw    108,103,  5,  4, RED
    dw    72,108, 39,  4, DARK_GREY
    ; small red car
    dw    118, 88, 19, 11, RED
    dw    121, 90, 13,  4, WINDOW_BLUE
    dw    118, 95,  3,  3, WHITE
    dw    134, 95,  3,  3, WHITE
    ; small white car
    dw    190, 89, 16, 11, LIGHT_GREY
    dw    192, 91, 12,  4, WINDOW_BLUE
    dw    190, 96,  3,  3, RED
    dw    203, 96,  3,  3, RED
    ; big red car (right)
    dw    215, 83, 49, 29, RED
    dw    222, 87, 35, 11, WINDOW_BLUE
    dw    216,102,  6,  5, WHITE
    dw    257,102,  6,  5, WHITE
    dw    218,108, 45,  4, DARK_RED
    ; left cone
    dw    108,104,  4,  4, CONE_ORANGE
    dw    107,108,  6,  4, CONE_ORANGE
    dw    106,112,  8,  4, CONE_ORANGE
    dw    105,116, 10,  4, CONE_ORANGE
    dw    103,120, 14,  3, CONE_ORANGE
    dw    106,113,  8,  2, WHITE
    ; right cone
    dw    209,104,  4,  4, CONE_ORANGE
    dw    208,108,  6,  4, CONE_ORANGE
    dw    207,112,  8,  4, CONE_ORANGE
    dw    206,116, 10,  4, CONE_ORANGE
    dw    204,120, 14,  3, CONE_ORANGE
    dw    207,113,  8,  2, WHITE
    dw    0xFFFF

; ===========================================================================
; START & MAIN MENU
; ===========================================================================
start:
    mov   ax, cs
    mov   ds, ax
    mov   es, ax

main_menu:
    call  restore_keyboard
    mov   ax, 0x0003
    int   0x10
    mov   ah, 0x01
    mov   cx, 0x2607                ; hide blinking cursor
    int   0x10
    call  draw_menu

.wait_key:
    xor   ah, ah
    int   0x16
    cmp   al, '1'
    je    start_highway
    cmp   al, '2'
    jne   .not_parking
    jmp   start_parking

.not_parking:
    cmp   al, 27
    je    exit_program
    jmp   .wait_key

exit_program:
    mov   ax, 0x0003
    int   0x10
    mov   ax, 0x4C00
    int   0x21

; ===========================================================================
; LEVEL 1: HIGHWAY (PHASE 2 - TEXT MODE + ROUND-ROBIN MULTITASKING)
; ===========================================================================
start_highway:
    mov   ax, cs
    mov   ds, ax
    mov   ax, 0x0003
    int   0x10
    mov   ah, 0x01
    mov   cx, 0x2607
    int   0x10

    ; Reset Highway state for fresh run
    mov   word [fuel_level], 18
    mov   word [fuel_accum], 0
    mov   word [current_speed], 0
    mov   word [player_lane], 1
    mov   word [last_rendered_lane], 1
    mov   word [road_left_col], 16
    mov   word [distance_traveled], 0
    mov   word [dist_accum], 0
    mov   word [time_level], 10
    mov   word [time_div], 0
    mov   word [current_score], 500
    mov   word [traffic_div], 0
    mov   word [spawn_pattern_idx], 0
    mov   byte [car_lanes], 0
    mov   byte [car_lanes + 1], 2
    mov   byte [car_lanes + 2], 1
    mov   byte [car_rows], 7
    mov   byte [car_rows + 1], 11
    mov   byte [car_rows + 2], 15
    mov   byte [car_active], 1
    mov   byte [car_active + 1], 1
    mov   byte [car_active + 2], 1
    mov   word [scroll_flag], 0
    mov   word [road_scroll_div], 0
    mov   byte [road_scroll_phase], 0
    mov   word [game_status], 0
    mov   word [quit_flag], 0
    mov   byte [pedal_state], 0
    mov   byte [pedal_timer], 0

    call  draw_sky_and_land
    call  hw_draw_scenery
    call  draw_road
    call  hw_draw_bonnet
    call  hw_draw_dashboard
    call  draw_fuel_bar
    call  draw_speed_meter
    call  hw_draw_time_bar
    call  draw_remaining_distance
    call  draw_score
    call  draw_steering_wheel
    call  hw_draw_dash_extras

    call  init_all_pcbs
    call  hook_isrs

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
.flush_hw_keys:
    mov   ah, 0x01
    int   0x16
    jz    .wait_hw_exit
    xor   ah, ah
    int   0x16
    jmp   .flush_hw_keys
.wait_hw_exit:
    xor   ah, ah
    int   0x16
    jmp   main_menu

show_end_message:
    push  ax
    push  bx
    push  cx
    push  si
    push  di
    push  es

    mov   ax, 0xB800
    mov   es, ax
    cld   

    mov   si, msg_quit
    mov   ah, 0x4F
    mov   bx, [game_status]
    cmp   bx, 1
    jne   .chk_fuel
    mov   si, msg_win
    mov   ah, 0x2F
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
    mov   di, 528                 ; Row 3, Col 24
    mov   cx, 32
.msg_loop:
    lodsb
    stosw
    loop  .msg_loop

    mov   si, msg_prompt
    mov   di, 688                 ; Row 4, Col 24
    mov   cx, 32
    mov   ah, 0x0F
.prompt_loop:
    lodsb
    stosw
    loop  .prompt_loop

    pop   es
    pop   di
    pop   si
    pop   cx
    pop   bx
    pop   ax
    ret   

    ; --- Highway Subroutines ---

draw_sky_and_land:
    call  clear_text_screen
    push  ax
    push  cx
    push  es
    push  di

    mov   ax, 0xB800
    mov   es, ax
    mov   cx, 560
    xor   di, di
    mov   ax, 0xB020
    cld   
    rep   stosw

    mov   cx, 1120
    mov   ax, 0xAE20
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

    mov   cx, 12
    mov   bx, 7

.row_loop:
    push  cx
    push  bx

    mov   ax, bx
    mov   dl, 160
    mul   dl
    mov   di, ax

    push  di
    add   di, 8
    mov   cx, 76
    mov   ax, 0x0ADB
    rep   stosw
    pop   di

    mov   word [es:di], 0x8020          ; left windscreen pillar
    mov   word [es:di + 158], 0x8020    ; right windscreen pillar
    mov   al, bl                        ; roadside bushes scroll with the road
    add   al, [road_scroll_phase]
    and   al, 3
    jnz   .bush_not_top
    mov   ax, 0x02DC
    jmp   .bush_draw
.bush_not_top:
    cmp   al, 1
    jne   .no_bush
    mov   ax, 0x02DB
.bush_draw:
    mov   [es:di + 8], ax
    mov   [es:di + 10], ax
    mov   [es:di + 152], ax
    mov   [es:di + 154], ax
.no_bush:

    mov   ax, [road_left_col]
    shl   ax, 1
    add   di, ax

    mov   word [es:di], 0x0FDB
    push  di
    add   di, 2
    mov   cx, 46
    mov   ax, 0x08DB
    rep   stosw
    mov   word [es:di], 0x0FDB
    pop   di

    mov   al, bl
    add   al, [road_scroll_phase]
    test  al, 2
    jz    .next_row
    mov   word [es:di + 30], 0x0FDB
    mov   word [es:di + 64], 0x0FDB

.next_row:
    pop   bx
    pop   cx
    inc   bx
    dec   cx
    jz    .rows_done
    jmp   .row_loop
.rows_done:
    call  draw_all_enemy_cars

    pop   es
    pop   di
    pop   si
    pop   dx
    pop   cx
    pop   bx
    pop   ax
    ret   

hw_draw_time_bar:
    push  ax
    push  bx
    push  cx
    push  dx
    push  es
    push  di

    mov   ax, 0xB800
    mov   es, ax
    mov   di, 804

    push  di
    sub   di, 164
    mov   word [es:di + 2], 0x0F54
    mov   word [es:di + 4], 0x0F69
    mov   word [es:di + 6], 0x0F6D
    mov   word [es:di + 8], 0x0F65
    pop   di

    mov   bx, [time_level]
    cmp   bx, 10
    jbe   .time_level_ok
    mov   bx, 10
.time_level_ok:
    mov   cx, 10
.time_bar_loop:
    cmp   cx, bx
    jbe   .time_draw_red
    mov   ax, 0x0720
    jmp   .time_store_cell
.time_draw_red:
    mov   ax, 0x04DB
.time_store_cell:
    mov   [es:di], ax
    add   di, 160
    loop  .time_bar_loop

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
    mov   di, 6

    mov   si, distance_label
    add   di, 2
    mov   cx, 4
    mov   ah, 0x0F
.dist_lbl_loop:
    lodsb
    stosw
    loop  .dist_lbl_loop

    add   di, 2
    mov   ax, [distance_traveled]
    push  bp
    mov   bp, 0x0F00
    call  print_4_digits_sky
    pop   bp

    mov   word [es:di], 0x0F20
    add   di, 2
    mov   word [es:di], 0x0F2F
    add   di, 2
    mov   word [es:di], 0x0F20
    add   di, 2

    mov   ax, [total_distance]
    push  bp
    mov   bp, 0x0F00
    call  print_4_digits_sky
    pop   bp

    mov   word [es:di], 0x0F20
    add   di, 2
    mov   word [es:di], 0x0F6D    ; 'm'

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
    mov   di, 324

    mov   si, score_label
    add   di, 2
    mov   cx, 5
    mov   ah, 0x0E
.score_lbl_loop:
    lodsb
    stosw
    loop  .score_lbl_loop

    add   di, 2
    mov   ax, [current_score]
    push  bp
    mov   bp, 0x0E00
    call  print_4_digits_sky
    pop   bp

    pop   es
    pop   di
    pop   si
    pop   cx
    pop   ax
    ret   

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

    xor   bx, bx
.car_draw_loop:
    cmp   byte [car_active + bx], 1
    jne   .next_enemy

    xor   dh, dh
    mov   dl, [car_rows + bx]
    cmp   dl, 18
    ja    .next_enemy

    mov   al, 19
    sub   al, dl
    cmp   al, 5
    jbe   .rows_clamped
    mov   al, 5
.rows_clamped:
    xor   ch, ch
    mov   cl, al

    xor   ah, ah
    mov   al, [car_lanes + bx]
    mov   di, ax
    shl   di, 1
    shl   di, 1
    shl   di, 1
    shl   di, 1
    add   di, [road_left_col]
    add   di, 2
    shl   di, 1

    mov   al, dl
    mov   ah, 160
    mul   ah
    add   di, ax

    mov   si, npc_car_sprite
.sprite_row_loop:
    push  cx
    mov   cx, 12
    rep   movsw
    add   di, 136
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

hw_draw_bonnet:
    push  bp
    mov   bp, sp
    push  ax
    push  bx
    push  cx
    push  dx
    push  si
    push  di
    push  es

    push  ds
    pop   es
    mov   bp, bonnet_custom_chars
    mov   cx, 36
    mov   dx, 0x80
    mov   bx, 0x1000
    mov   ax, 0x1100
    int   0x10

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

    mov   si, bonnet_row19_arc
    mov   di, 3076
    mov   cx, 44
    mov   ah, 0x86
.row19_loop:
    lodsb
    stosw
    loop  .row19_loop

    mov   di, 3206
    mov   ah, 0xA6

    mov   si, bonnet_row20_left
    mov   cx, 13
.row20_left:
    lodsb
    stosw
    loop  .row20_left

    mov   cx, 48
    mov   ax, 0x86DB
    rep   stosw

    mov   si, bonnet_row20_right
    mov   cx, 13
    mov   ah, 0xA6
.row20_right:
    lodsb
    stosw
    loop  .row20_right

    pop   es
    pop   di
    pop   si
    pop   dx
    pop   cx
    pop   bx
    pop   ax
    pop   bp
    ret   

hw_draw_dashboard:
    push  ax
    push  cx
    push  dx
    push  es
    push  di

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

    mov   ax, 0xB800
    mov   es, ax
    mov   di, 3360
    mov   cx, 320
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

    mov   ax, 0xB800
    mov   es, ax
    mov   si, steering_wheel_grid
    mov   di, 3168
    mov   cx, 6
    cld   

.row_loop:
    push  cx
    mov   cx, 14
.col_loop:
    lodsw
    test  ax, ax
    jz    .skip_cell
    stosw
    jmp   .next_col
.skip_cell:
    add   di, 2
.next_col:
    loop  .col_loop

    add   di, 132
    pop   cx
    loop  .row_loop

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

    mov   si, fuel_label
    mov   di, 3448
    mov   cx, 4
    mov   ah, 0x5F
.lbl_loop:
    lodsb
    stosw
    loop  .lbl_loop

    mov   di, 3592
    mov   ax, 0x5FDA
    stosw
    mov   cx, 18
    mov   ax, 0x5FC4
.top_loop:
    mov   [es:di], ax
    add   di, 2
    loop  .top_loop

    mov   ax, 0x5FBF
    stosw

    mov   word [es:3748], 0x5F45
    mov   word [es:3752], 0x5FB3
    mov   word [es:3790], 0x5FB3
    mov   word [es:3794], 0x5F46

    mov   di, 3912
    mov   ax, 0x5FC0
    mov   [es:di], ax
    add   di, 2
    mov   cx, 18
    mov   ax, 0x5FC4
.bot_loop:
    mov   [es:di], ax
    add   di, 2
    loop  .bot_loop

    mov   ax, 0x5FD9
    mov   [es:di], ax

    call  update_fuel_bar

    pop   es
    pop   di
    pop   si
    pop   cx
    pop   ax
    ret   

update_fuel_bar:
    push  ax
    push  bx
    push  cx
    push  di
    push  es

    mov   ax, 0xB800
    mov   es, ax
    mov   di, 3754
    cld   

    xor   ax, ax
    mov   al, [fuel_level]
    cmp   al, 18
    jbe   .level_ok
    mov   al, 18
.level_ok:
    mov   bl, al

    mov   ah, 0x0A
    cmp   bl, 9
    ja    .color_ready
    mov   ah, 0x0E
    cmp   bl, 4
    ja    .color_ready
    mov   ah, 0x0C

.color_ready:
    xor   cx, cx
    mov   cl, bl
    jcxz  .draw_empty
    mov   al, 0xDB
    rep   stosw

.draw_empty:
    mov   cl, 18
    sub   cl, bl
    jcxz  .done
    mov   ax, 0x0020
    rep   stosw

.done:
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

    mov   di, 3374
    mov   ax, 0x5FDA
    stosw
    mov   word [es:di + 158], 0x5FB3
    mov   word [es:di + 318], 0x5FB3
    mov   cx, 10
    mov   ax, 0x5FC4
.top_loop:
    stosw
    loop  .top_loop

    mov   ax, 0x5FBF
    stosw
    add   di, 456
    mov   ax, 0x5FC0
    stosw
    mov   cx, 10
    mov   ax, 0x5FC4
.bot_loop:
    stosw
    loop  .bot_loop

    mov   ax, 0x5FD9
    stosw

    sub   di, 162
    mov   al, 0xB3
    stosw
    sub   di, 162
    mov   al, 0xB3
    stosw

    mov   di, 3704
    mov   si, speed_unit
    mov   ah, 0x5E
    mov   cx, 4
.unit_loop:
    lodsb
    stosw
    loop  .unit_loop

    call  update_speed_meter

    pop   es
    pop   di
    pop   si
    pop   cx
    pop   ax
    ret   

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
    div   bl
    mov   dl, ah

    mov   ah, 0x5E
    add   al, '0'
    stosw

    xor   ax, ax
    mov   al, dl
    mov   bl, 10
    div   bl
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

print_4_digits_sky:
    push  ax
    push  bx
    push  cx
    push  dx

    mov   cx, 4
    mov   bx, 10
.div_loop:
    xor   dx, dx
    div   bx
    add   dl, '0'
    or    dx, bp                ; BP high byte = text attribute
    push  dx
    loop  .div_loop

    mov   cx, 4
.out_loop:
    pop   ax
    stosw
    loop  .out_loop

    pop   dx
    pop   cx
    pop   bx
    pop   ax
    ret   

    ; --- Highway layout (same style as the parking level) ---

hw_draw_scenery:
    push  ax
    push  bx
    push  cx
    push  dx
    push  si
    push  di
    push  bp
    push  es

    mov   dx, 0x3C8                 ; extra colours: 9 deep sky, 1 grey, 2 hedge, 0x3D tan
    mov   al, 0x39
    out   dx, al
    inc   dx
    mov   al, 18
    out   dx, al
    mov   al, 34
    out   dx, al
    mov   al, 56
    out   dx, al
    dec   dx
    mov   al, 1
    out   dx, al
    inc   dx
    mov   al, 30
    out   dx, al
    mov   al, 32
    out   dx, al
    mov   al, 38
    out   dx, al
    dec   dx
    mov   al, 2
    out   dx, al
    inc   dx
    mov   al, 8
    out   dx, al
    mov   al, 26
    out   dx, al
    mov   al, 10
    out   dx, al
    dec   dx
    mov   al, 0x3D
    out   dx, al
    inc   dx
    mov   al, 48
    out   dx, al
    mov   al, 40
    out   dx, al
    mov   al, 30
    out   dx, al

    mov   ax, 0xB800
    mov   es, ax
    cld

    xor   di, di                    ; sky: two dark rows, one dithered row
    mov   cx, 160
    mov   ax, 0x9020
    rep   stosw
    mov   cx, 80
    mov   ax, 0xB9B1
    rep   stosw

    mov   ax, 0x9EDC                ; sun
    mov   di, 134
    mov   [es:di], ax
    mov   [es:di + 2], ax
    mov   ax, 0x9EDB
    mov   di, 292
    mov   cx, 4
    rep   stosw
    mov   ax, 0xBEDF
    mov   di, 454
    mov   [es:di], ax
    mov   [es:di + 2], ax

    mov   ax, 0x9FDC                ; clouds
    mov   di, 46
    mov   cx, 3
    rep   stosw
    mov   ax, 0x9FDB
    mov   di, 204
    mov   cx, 6
    rep   stosw
    mov   ax, 0x9FDC
    mov   di, 260
    mov   cx, 3
    rep   stosw
    mov   ax, 0xBFDB
    mov   di, 418
    mov   cx, 6
    rep   stosw

    mov   si, skyline_data          ; city buildings on rows 3 to 5
.next_building:
    cmp   byte [si], 0xFF
    je    .skyline_done
    mov   bl, [si]
    mov   bh, [si + 1]
    mov   dl, 6
    sub   dl, [si + 2]
    mov   dh, [si + 3]
    shl   dh, 4
    or    dh, 0x0E
.bld_row:
    cmp   dl, 6
    jae   .bld_done
    mov   al, dl
    mov   ah, 80
    mul   ah
    xor   cx, cx
    mov   cl, bl
    add   ax, cx
    shl   ax, 1
    mov   di, ax
    xor   bp, bp
.bld_cell:
    mov   al, 0x20
    cmp   dl, 5
    jae   .bld_store
    test  bp, bp
    jz    .bld_store
    mov   cx, bp
    inc   cl
    cmp   cl, bh
    jae   .bld_store
    mov   cx, bp
    add   cl, dl
    test  cl, 1
    jnz   .bld_store
    mov   al, 0xFE
.bld_store:
    mov   ah, dh
    stosw
    inc   bp
    mov   ax, bp
    cmp   al, bh
    jb    .bld_cell
    inc   dl
    jmp   .bld_row
.bld_done:
    add   si, 4
    jmp   .next_building
.skyline_done:

    mov   di, 960                   ; hedge on row 6
    mov   cx, 80
    mov   ax, 0x2AB1
    rep   stosw

    mov   di, 6                     ; black panels behind the HUD text
    mov   cx, 20
    mov   ax, 0x0F20
    rep   stosw
    mov   di, 324
    mov   cx, 12
    rep   stosw
    mov   di, 642
    mov   cx, 5
    rep   stosw
    mov   di, 802
    mov   cx, 11
.time_panel_row:
    push  cx
    mov   cx, 3
    rep   stosw
    pop   cx
    add   di, 154
    loop  .time_panel_row

    mov   si, hw_banner_text        ; level banner
    mov   di, 540
    mov   cx, 19
    mov   ah, 0x0F
.banner_loop:
    lodsb
    stosw
    loop  .banner_loop

    mov   di, 64                    ; rear-view mirror frame
    mov   cx, 16
    mov   ax, 0x7020
    rep   stosw
    mov   word [es:224], 0x7020
    mov   word [es:254], 0x7020
    mov   word [es:384], 0x7020
    mov   word [es:414], 0x7020
    mov   di, 226                   ; glass: sky above, road below
    mov   cx, 14
    mov   ax, 0xB020
    rep   stosw
    mov   di, 386
    mov   cx, 14
    mov   ax, 0x8020
    rep   stosw
    mov   word [es:238], 0xBFDC     ; car behind us
    mov   word [es:240], 0xBFDC
    mov   word [es:396], 0x8EFE
    mov   word [es:398], 0x8FDB
    mov   word [es:400], 0x8FDB
    mov   word [es:402], 0x8EFE

    xor   di, di                    ; windscreen pillars on the sky rows
    mov   cx, 7
.sky_pillars:
    mov   word [es:di], 0x8020
    mov   word [es:di + 158], 0x8020
    add   di, 160
    loop  .sky_pillars
    mov   di, 3040                  ; and next to the bonnet
    mov   cx, 2
.bonnet_pillars:
    mov   word [es:di], 0x8020
    mov   word [es:di + 158], 0x8020
    add   di, 160
    loop  .bonnet_pillars

    pop   es
    pop   bp
    pop   di
    pop   si
    pop   dx
    pop   cx
    pop   bx
    pop   ax
    ret

hw_draw_dash_extras:
    push  ax
    push  cx
    push  si
    push  di
    push  es

    mov   ax, 0xB800
    mov   es, ax
    cld
    mov   ah, 0x57
    mov   si, hw_brake_text
    mov   di, 3882
    mov   cx, 3
.brake_label:
    lodsb
    stosw
    loop  .brake_label
    mov   si, hw_gas_text
    mov   di, 3894
    mov   cx, 3
.gas_label:
    lodsb
    stosw
    loop  .gas_label
    mov   si, hw_gear_text
    mov   di, 3478
    mov   cx, 4
.gear_label:
    lodsb
    stosw
    loop  .gear_label
    mov   word [es:3638], 0x075B
    mov   word [es:3642], 0x075D

    call  update_pedals_gear

    pop   es
    pop   di
    pop   si
    pop   cx
    pop   ax
    ret

; Pedals light up for a moment when their key is used. Gear: N, D or R.
update_pedals_gear:
    push  ax
    push  cx
    push  di
    push  es

    mov   ax, 0xB800
    mov   es, ax
    cld

    cmp   byte [pedal_timer], 0
    je    .pedals_released
    dec   byte [pedal_timer]
    jmp   .pedals_ready
.pedals_released:
    mov   byte [pedal_state], 0
.pedals_ready:

    mov   ax, 0x78CD
    cmp   byte [pedal_state], 2
    jne   .brake_ready
    mov   ax, 0xC0CD
.brake_ready:
    mov   di, 3562
    mov   cx, 4
    rep   stosw
    mov   di, 3722
    mov   cx, 4
    rep   stosw

    mov   ax, 0x78CD
    cmp   byte [pedal_state], 1
    jne   .gas_not_gas
    mov   ax, 0xA0CD
.gas_not_gas:
    cmp   byte [pedal_state], 3
    jne   .gas_ready
    mov   ax, 0xE0CD
.gas_ready:
    mov   di, 3574
    mov   cx, 4
    rep   stosw
    mov   di, 3734
    mov   cx, 4
    rep   stosw

    mov   ax, 0x0E4E
    cmp   word [scroll_flag], 1
    jne   .not_reverse_gear
    mov   ax, 0x0C52
    jmp   .gear_ready
.not_reverse_gear:
    cmp   word [current_speed], 0
    je    .gear_ready
    mov   ax, 0x0A44
.gear_ready:
    mov   [es:3640], ax

    pop   es
    pop   di
    pop   cx
    pop   ax
    ret

    ; --- Highway ISRs & Multitasking Scheduler ---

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

    in    al, 0x60

    cmp   al, 0x48
    je    .increase_speed
    cmp   al, 0x50
    je    .reverse_car
    cmp   al, 0x4B
    je    .move_left
    cmp   al, 0x4D
    je    .move_right
    cmp   al, 0x39
    je    .decrease_speed
    cmp   al, 0x01
    jne   .not_esc
    jmp   .exit_hw
.not_esc:
    jmp   .end_kbisr

.increase_speed:
    mov   byte [pedal_state], 1
    mov   byte [pedal_timer], 2
    mov   word [scroll_flag], 0
    mov   ax, [current_speed]
    cmp   ax, [max_speed]
    jae   .end_kbisr
    add   ax, [speed_step]
    cmp   ax, [max_speed]
    jae   .set_max
    mov   [current_speed], ax
    jmp   .end_kbisr
.set_max:
    mov   ax, [max_speed]
    mov   [current_speed], ax
    jmp   .end_kbisr

.reverse_car:
    mov   ax, [current_speed]
    cmp   ax, 0
    jnz   .end_kbisr
    mov   byte [pedal_state], 3
    mov   byte [pedal_timer], 2
    mov   word [scroll_flag], 1
    jmp   .end_kbisr

.move_left:
    mov   ax, [player_lane]
    cmp   ax, 0
    jle   .end_kbisr
    dec   word [player_lane]
    jmp   .end_kbisr

.move_right:
    mov   ax, [player_lane]
    cmp   ax, 2
    jge   .end_kbisr
    inc   word [player_lane]
    jmp   .end_kbisr

.decrease_speed:
    mov   byte [pedal_state], 2
    mov   byte [pedal_timer], 2
    mov   word [scroll_flag], 0
    mov   ax, [current_speed]
    cmp   ax, 0
    jle   .end_kbisr
    sub   ax, [speed_step]
    jge   .store_brake
    xor   ax, ax
.store_brake:
    mov   [current_speed], ax
    jmp   .end_kbisr

.exit_hw:
    mov   word [quit_flag], 1

.end_kbisr:
    mov   al, 0x20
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

    push  ax
    mov   al, [current_task]
    mov   bl, 28
    mul   bl
    mov   bx, ax
    pop   ax

    mov   [pcb + bx + 4], cx
    mov   [pcb + bx + 6], dx
    mov   [pcb + bx + 8], si
    mov   [pcb + bx + 10], di
    mov   [pcb + bx + 12], bp
    mov   [pcb + bx + 18], es

    pop   ax
    mov   [pcb + bx + 0], ax
    pop   ax
    mov   [pcb + bx + 2], ax
    pop   ax
    mov   [pcb + bx + 16], ax

    pop   ax
    mov   [pcb + bx + 20], ax
    pop   ax
    mov   [pcb + bx + 22], ax
    pop   ax
    mov   [pcb + bx + 24], ax
    mov   [pcb + bx + 14], sp

    mov   ax, [pcb + bx + 26]
    mov   [current_task], ax
    mov   bl, 28
    mul   bl
    mov   bx, ax

    mov   sp, [pcb + bx + 14]

    push  word [pcb + bx + 24]
    push  word [pcb + bx + 22]
    push  word [pcb + bx + 20]

    mov   ax, [pcb + bx + 0]
    mov   cx, [pcb + bx + 4]
    mov   dx, [pcb + bx + 6]
    mov   si, [pcb + bx + 8]
    mov   di, [pcb + bx + 10]
    mov   bp, [pcb + bx + 12]
    mov   es, [pcb + bx + 18]

    push  word [pcb + bx + 16]
    mov   bx, [pcb + bx + 2]
    pop   ds

    push  ax
    mov   al, 0x20
    out   0x20, al
    pop   ax

    iret  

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

    mov   word [pcb + bx + 0], 0
    mov   word [pcb + bx + 2], 0
    mov   word [pcb + bx + 4], 0
    mov   word [pcb + bx + 6], 0
    mov   word [pcb + bx + 8], 0
    mov   word [pcb + bx + 10], 0
    mov   word [pcb + bx + 12], 0
    mov   word [pcb + bx + 16], cs
    mov   word [pcb + bx + 18], 0xB800
    mov   word [pcb + bx + 20], si
    mov   word [pcb + bx + 22], cs
    mov   word [pcb + bx + 24], 0x0200

    xor   dh, dh
    mov   [pcb + bx + 26], dx

    inc   di
    mov   cl, 8
    shl   di, cl
    add   di, stacks
    sub   di, 2
    mov   [pcb + bx + 14], di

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

    ; --- Highway Background Tasks (PCBs 1..8) ---

task_traffic:
    mov   ax, [current_speed]
    cmp   ax, 0
    jne   .forward_traffic

    cmp   word [scroll_flag], 1
    je    .set_rev_speed
    jmp   .done
.set_rev_speed:
    mov   ax, 25

.forward_traffic:
    add   [traffic_div], ax
    cmp   word [traffic_div], 350
    jae   .run_traffic
    jmp   .done
.run_traffic:
    mov   word [traffic_div], 0

    xor   si, si
.car_loop:
    cmp   byte [car_active + si], 1
    jne   .next_car

    cmp   word [scroll_flag], 1
    je    .move_car_up

    inc   byte [car_rows + si]
    mov   al, [car_rows + si]
    cmp   al, 14
    jb    .next_car
    cmp   al, 18
    ja    .respawn_top
    jmp   .check_collision

.move_car_up:
    dec   byte [car_rows + si]
    mov   al, [car_rows + si]
    cmp   al, 7
    jb    .respawn_top
    cmp   al, 14
    jb    .next_car

.check_collision:
    xor   bh, bh
    mov   bl, [car_lanes + si]
    cmp   bx, [player_lane]
    jne   .next_car

    mov   word [current_speed], 0
    mov   word [scroll_flag], 0
    cmp   word [current_score], 50
    jbe   .zero_score
    sub   word [current_score], 50
    jmp   .respawn_top
.zero_score:
    mov   word [current_score], 0

.respawn_top:
    mov   byte [car_rows + si], 7
    mov   bx, [spawn_pattern_idx]
    mov   al, [spawn_lanes + bx]
    mov   [car_lanes + si], al
    inc   bx
    cmp   bx, 6
    jb    .save_idx
    xor   bx, bx
.save_idx:
    mov   [spawn_pattern_idx], bx

.next_car:
    inc   si
    cmp   si, 3
    jb    .car_loop

    call  redraw_road_window

.done:
    hlt   
    jmp   task_traffic

task_speed:
    call  update_speed_meter
    call  update_pedals_gear
    hlt   
    jmp   task_speed

task_fuel:
    mov   ax, [current_speed]
    cmp   ax, 0
    je    .end_fuel_task

    add   [fuel_accum], ax
    cmp   word [fuel_accum], 2500
    jb    .end_fuel_task
    mov   word [fuel_accum], 0

    cmp   word [fuel_level], 0
    je    .out_of_fuel
    dec   word [fuel_level]
    call  update_fuel_bar
    cmp   word [fuel_level], 0
    jne   .end_fuel_task

.out_of_fuel:
    mov   word [game_status], 2
.end_fuel_task:
    hlt   
    jmp   task_fuel

task_time:
    inc   word [time_div]
    cmp   word [time_div], 72
    jb    .end_task_time
    mov   word [time_div], 0

    cmp   word [time_level], 0
    je    .out_of_time
    dec   word [time_level]
    call  hw_draw_time_bar
    cmp   word [time_level], 0
    jne   .end_task_time

.out_of_time:
    mov   word [game_status], 3
.end_task_time:
    hlt   
    jmp   task_time

task_distance:
    mov   ax, [current_speed]
    cmp   ax, 0
    jne   .forward_dist

    cmp   word [scroll_flag], 1
    jne   .draw_dist
    inc   word [dist_accum]
    cmp   word [dist_accum], 10
    jb    .draw_dist
    mov   word [dist_accum], 0
    cmp   word [distance_traveled], 0
    je    .draw_dist
    dec   word [distance_traveled]
    jmp   .draw_dist

.forward_dist:
    add   [dist_accum], ax
    cmp   word [dist_accum], 20
    jb    .draw_dist
    mov   word [dist_accum], 0

    inc   word [distance_traveled]
    inc   word [current_score]
    cmp   word [distance_traveled], 1000
    jb    .draw_dist
    mov   word [distance_traveled], 1000
    mov   ax, [current_score]
    add   [total_score], ax
    mov   word [game_status], 1

.draw_dist:
    call  draw_remaining_distance
    hlt   
    jmp   task_distance

task_score:
    call  draw_score
    hlt   
    jmp   task_score

task_road_scroll:
    mov   ax, [current_speed]
    cmp   ax, 0
    jne   .forward_scroll

    cmp   word [scroll_flag], 1
    jne   .done
    inc   word [road_scroll_div]
    cmp   word [road_scroll_div], 4
    jb    .done
    mov   word [road_scroll_div], 0
    dec   byte [road_scroll_phase]
    and   byte [road_scroll_phase], 3
    call  redraw_road_window
    jmp   .done

.forward_scroll:
    add   [road_scroll_div], ax
    cmp   word [road_scroll_div], 150
    jb    .done
    mov   word [road_scroll_div], 0
    inc   byte [road_scroll_phase]
    and   byte [road_scroll_phase], 3
    call  redraw_road_window

.done:
    hlt   
    jmp   task_road_scroll

task_change_lane:
    mov   ax, [player_lane]
    cmp   ax, [last_rendered_lane]
    je    .done
    mov   [last_rendered_lane], ax

    mov   bx, 26
    cmp   ax, 0
    je    .set_col
    mov   bx, 16
    cmp   ax, 1
    je    .set_col
    mov   bx, 6
.set_col:
    mov   [road_left_col], bx
    call  redraw_road_window

.done:
    hlt   
    jmp   task_change_lane


; ===========================================================================
; LEVEL 2: PARKING (PHASE 3 - MODE 13h 320x200 GRAPHICS)
; ===========================================================================
start_parking:
    mov   word [car_x], CAR_CENTER_X
    mov   word [distance_driven], 0
    mov   word [car_speed], 0
    mov   word [gear], 0
    mov   word [time_blocks_left], 14
    mov   word [frame_count], 0
    mov   word [frames_since_time_drop], 0
    mov   word [leftover_speed], 0

    mov   ax, 0x0013
    int   0x10
    call  setup_graphics
    call  install_keyboard

parking_loop:
    call  draw_scene
    call  check_win_or_lose
    cmp   al, 1
    jne   .keep_playing
    jmp   main_menu

.keep_playing:
    cmp   byte [key_esc], 1
    jne   .play
    jmp   main_menu

.play:
    call  update_car
    call  delay_frame
    jmp   parking_loop

install_keyboard:
    cmp   byte [keyboard_hooked], 0
    jne   .done
    mov   byte [key_gas], 0
    mov   byte [key_reverse], 0
    mov   byte [key_left], 0
    mov   byte [key_right], 0
    mov   byte [key_brake], 0
    mov   byte [key_esc], 0
    push  es
    xor   ax, ax
    mov   es, ax
    mov   ax, [es:9*4]
    mov   [old_int9_offset], ax
    mov   ax, [es:9*4+2]
    mov   [old_int9_segment], ax
    cli   
    mov   word [es:9*4], keyboard_handler
    mov   [es:9*4+2], cs
    sti   
    pop   es
    mov   byte [keyboard_hooked], 1
.done:
    ret   

restore_keyboard:
    cmp   byte [keyboard_hooked], 0
    je    .done
    push  es
    xor   ax, ax
    mov   es, ax
    cli   
    mov   ax, [old_int9_offset]
    mov   [es:9*4], ax
    mov   ax, [old_int9_segment]
    mov   [es:9*4+2], ax
    sti   
    pop   es
    mov   byte [keyboard_hooked], 0
.done:
    ret   

keyboard_handler:
    push  ax
    push  bx
    push  ds
    push  cs
    pop   ds
    in    al, 0x60
    mov   ah, al
    and   al, 0x7F
    mov   bl, 1
    test  ah, 0x80
    jz    .check_keys
    mov   bl, 0
.check_keys:
    cmp   al, 0x48
    jne   .not_gas
    mov   [key_gas], bl
.not_gas:
    cmp   al, 0x50
    jne   .not_reverse
    mov   [key_reverse], bl
.not_reverse:
    cmp   al, 0x4B
    jne   .not_left
    mov   [key_left], bl
.not_left:
    cmp   al, 0x4D
    jne   .not_right
    mov   [key_right], bl
.not_right:
    cmp   al, 0x39
    jne   .not_brake
    mov   [key_brake], bl
.not_brake:
    cmp   al, 0x01
    jne   .not_esc
    mov   [key_esc], bl
.not_esc:
    mov   al, 0x20
    out   0x20, al
    pop   ds
    pop   bx
    pop   ax
    iret  

update_car:
    inc   word [frame_count]
    call  steer_car
    call  update_speed
    call  move_car
    call  p3_update_time_bar
    ret   

steer_car:
    cmp   byte [key_left], 1
    jne   .not_left
    cmp   word [car_x], CAR_LEFT_LIMIT
    jle   .not_left
    dec   word [car_x]
.not_left:
    cmp   byte [key_right], 1
    jne   .done
    cmp   word [car_x], CAR_RIGHT_LIMIT
    jge   .done
    inc   word [car_x]
.done:
    ret   

update_speed:
    cmp   byte [key_brake], 1
    jne   .no_brake
    call  press_brake
    ret   
.no_brake:
    cmp   byte [key_gas], 1
    jne   .no_gas
    call  press_gas
    ret   
.no_gas:
    cmp   byte [key_reverse], 1
    jne   .no_reverse
    call  press_reverse
    ret   
.no_reverse:
    call  coast_slowdown
    ret   

press_gas:
    cmp   word [gear], -1
    jne   .go
    cmp   word [car_speed], 0
    je    .go
    call  coast_slowdown
    ret   
.go:
    mov   word [gear], 1
    test  word [frame_count], 1
    jnz   .done
    cmp   word [car_speed], MAX_FORWARD_SPEED
    jge   .done
    inc   word [car_speed]
.done:
    ret   

press_reverse:
    cmp   word [gear], 1
    jne   .go
    cmp   word [car_speed], 0
    je    .go
    call  coast_slowdown
    ret   
.go:
    mov   word [gear], -1
    test  word [frame_count], 1
    jnz   .done
    cmp   word [car_speed], MAX_REVERSE_SPEED
    jge   .done
    inc   word [car_speed]
.done:
    ret   

press_brake:
    cmp   word [car_speed], 0
    je    .stopped
    dec   word [car_speed]
    jnz   .done
.stopped:
    mov   word [gear], 0
.done:
    ret   

coast_slowdown:
    test  word [frame_count], 3
    jnz   .done
    cmp   word [car_speed], 0
    je    .done
    dec   word [car_speed]
    jnz   .done
    mov   word [gear], 0
.done:
    ret   

move_car:
    cmp   word [car_speed], 0
    je    .done
    mov   ax, [car_speed]
    add   ax, [leftover_speed]
    xor   dx, dx
    mov   bx, SPEED_POINTS_PER_STEP
    div   bx
    mov   [leftover_speed], dx
    cmp   word [gear], -1
    je    .backwards
    add   ax, [distance_driven]
    cmp   ax, MAX_DRIVE_DISTANCE
    jle   .save
    mov   ax, MAX_DRIVE_DISTANCE
    jmp   .save
.backwards:
    mov   bx, [distance_driven]
    sub   bx, ax
    jge   .back_ok
    xor   bx, bx
.back_ok:
    mov   ax, bx
.save:
    mov   [distance_driven], ax
.done:
    ret   

p3_update_time_bar:
    inc   word [frames_since_time_drop]
    cmp   word [frames_since_time_drop], FRAMES_PER_TIME_BLOCK
    jl    .done
    mov   word [frames_since_time_drop], 0
    cmp   word [time_blocks_left], 0
    je    .done
    dec   word [time_blocks_left]
.done:
    ret   

check_win_or_lose:
    cmp   word [time_blocks_left], 0
    je    .time_up

    cmp   word [distance_driven], ALIGN_CHECK_DISTANCE
    jl    .keep_playing

    mov   ax, [car_x]
    cmp   ax, BAY_MIN_CAR_X
    jl    .crash
    cmp   ax, BAY_MAX_CAR_X
    jg    .crash

    cmp   word [distance_driven], MIN_PARK_DISTANCE
    jl    .keep_playing
    cmp   word [car_speed], 0
    jne   .keep_playing

    mov   si, win_text
    mov   bl, WIN_BOX_COLOR
    jmp   .end_level

.crash:
    mov   si, crash_text
    mov   bl, LOSE_BOX_COLOR
    jmp   .end_level

.time_up:
    mov   si, time_up_text
    mov   bl, LOSE_BOX_COLOR

.end_level:
    call  restore_keyboard
    call  show_message_box
    call  wait_one_second
.flush_keys:
    mov   ah, 0x01
    int   0x16
    jz    .keys_flushed
    mov   ah, 0x00
    int   0x16
    jmp   .flush_keys
.keys_flushed:
    mov   ah, 0x00
    int   0x16
    mov   al, 1
    ret   

.keep_playing:
    mov   al, 0
    ret   

wait_one_second:
    mov   cx, 0x000F
    mov   dx, 0x4240
    mov   ah, 0x86
    int   0x15
    ret   

delay_frame:
    xor   cx, cx
    mov   dx, 0xC350
    mov   ah, 0x86
    int   0x15
    ret   

setup_graphics:
    mov   ax, cs
    add   ax, 0x1000
    mov   [screen_buffer_segment], ax

    push  es
    push  ds
    pop   es
    mov   ax, 0x1012
    xor   bx, bx
    mov   cx, 33
    mov   dx, palette
    int   0x10
    pop   es

    push  es
    push  bp
    mov   ax, 0x1130
    mov   bh, 3
    int   0x10
    mov   [font_offset], bp
    mov   [font_segment], es
    pop   bp
    pop   es

    push  es
    push  ds
    pop   es
    mov   di, wheel_outer_widths
    mov   cx, 42
    call  build_circle_table
    mov   di, wheel_inner_widths
    mov   cx, 33
    call  build_circle_table
    mov   cx, 9
    mov   al, 255
    rep   stosb
    mov   di, wheel_hub_widths
    mov   cx, 12
    call  build_circle_table
    pop   es
    ret   

build_circle_table:
    push  bp
    mov   ax, cx
    mul   ax
    mov   [radius_squared], ax
    xor   bx, bx
.next_row:
    xor   si, si
.grow:
    mov   ax, si
    inc   ax
    mul   ax
    mov   bp, ax
    mov   ax, bx
    mul   ax
    add   ax, bp
    cmp   ax, [radius_squared]
    ja    .row_done
    inc   si
    jmp   .grow
.row_done:
    mov   ax, si
    stosb
    inc   bx
    cmp   bx, cx
    jbe   .next_row
    pop   bp
    ret   

fill_rect:
    pusha
    mov   si, ax
    add   cx, ax
    mov   di, bx
    add   dx, bx
    cmp   si, 0
    jge   .left_ok
    xor   si, si
.left_ok:
    cmp   cx, 320
    jle   .right_ok
    mov   cx, 320
.right_ok:
    cmp   di, 0
    jge   .top_ok
    xor   di, di
.top_ok:
    cmp   dx, 200
    jle   .bottom_ok
    mov   dx, 200
.bottom_ok:
    sub   cx, si
    jle   .done
    sub   dx, di
    jle   .done
    mov   ax, di
    mov   bx, di
    shl   ax, 8
    shl   bx, 6
    add   ax, bx
    add   ax, si
    mov   di, ax
    mov   al, [draw_color]
    cld   
.draw_row:
    push  cx
    push  di
    rep   stosb
    pop   di
    add   di, 320
    pop   cx
    dec   dx
    jnz   .draw_row
.done:
    popa  
    ret   

draw_char:
    pusha
    xor   ah, ah
    shl   ax, 3
    add   ax, [font_offset]
    mov   si, ax
    mov   word [char_row], 0
.next_row:
    push  ds
    mov   ds, [font_segment]
    mov   bl, [si]
    pop   ds
    inc   si
    mov   bh, 0x80
    mov   word [char_col], 0
.next_col:
    test  bl, bh
    jz    .skip
    push  bx
    mov   bx, [char_row]
    imul  bx, [text_scale]
    add   bx, [text_y]
    mov   ax, [char_col]
    imul  ax, [text_scale]
    add   ax, [text_x]
    mov   cx, [text_scale]
    mov   dx, cx
    call  fill_rect
    pop   bx
.skip:
    shr   bh, 1
    inc   word [char_col]
    cmp   word [char_col], 8
    jb    .next_col
    inc   word [char_row]
    cmp   word [char_row], 8
    jae   .done
    jmp   .next_row
.done:
    popa  
    ret   

draw_text:
    mov   [text_x], ax
    mov   [text_y], bx
.next_letter:
    lodsb
    or    al, al
    jz    .done
    call  draw_char
    mov   ax, [text_scale]
    shl   ax, 3
    add   [text_x], ax
    jmp   .next_letter
.done:
    ret   

zoom_x:
    sub   ax, 160
    add   ax, [sideways_shift]
    imul  ax, [zoom]
    sar   ax, 4
    add   ax, 160
    ret   

zoom_y:
    sub   ax, 88
    imul  ax, [zoom]
    sar   ax, 4
    add   ax, 88
    ret   

draw_object_list:
.next_object:
    mov   ax, [si]
    cmp   ax, 0xFFFF
    jne   .draw
    ret   
.draw:
    call  zoom_x
    mov   [object_x], ax
    mov   ax, [si]
    add   ax, [si+4]
    call  zoom_x
    sub   ax, [object_x]
    cmp   ax, 1
    jge   .width_ok
    mov   ax, 1
.width_ok:
    mov   [object_width], ax
    mov   ax, [si+2]
    call  zoom_y
    mov   [object_y], ax
    mov   ax, [si+2]
    add   ax, [si+6]
    call  zoom_y
    sub   ax, [object_y]
    cmp   ax, 1
    jge   .height_ok
    mov   ax, 1
.height_ok:
    mov   dx, ax
    mov   cx, [object_width]
    mov   bx, [object_y]
    mov   ax, [si+8]
    mov   [draw_color], al
    mov   ax, [object_x]
    call  fill_rect
    add   si, 10
    jmp   .next_object

copy_buffer_to_screen:
    push  ds
    push  es
    mov   dx, 0x03DA
.wait_retrace_end:
    in    al, dx
    test  al, 8
    jnz   .wait_retrace_end
.wait_retrace_start:
    in    al, dx
    test  al, 8
    jz    .wait_retrace_start
    mov   ax, [screen_buffer_segment]
    mov   ds, ax
    mov   ax, 0xA000
    mov   es, ax
    xor   si, si
    xor   di, di
    mov   cx, 32000
    cld   
    rep   movsw
    pop   es
    pop   ds
    ret   

show_message_box:
    push  es
    mov   [message_box_color], bl
    mov   ax, 0xA000
    mov   es, ax
    mov   di, si
    xor   cx, cx
.count_letters:
    cmp   byte [di], 0
    je    .counted
    inc   di
    inc   cx
    jmp   .count_letters
.counted:
    shl   cx, 3
    mov   [message_box_width], cx
    mov   ax, 320
    sub   ax, cx
    shr   ax, 1
    mov   [message_box_x], ax
    mov   byte [draw_color], WHITE
    sub   ax, 8
    mov   bx, 76
    add   cx, 16
    mov   dx, 42
    call  fill_rect
    mov   al, [message_box_color]
    mov   [draw_color], al
    mov   ax, [message_box_x]
    sub   ax, 6
    mov   bx, 78
    mov   cx, [message_box_width]
    add   cx, 12
    mov   dx, 38
    call  fill_rect
    mov   byte [draw_color], WHITE
    mov   word [text_scale], 1
    mov   ax, [message_box_x]
    mov   bx, 84
    call  draw_text
    mov   byte [draw_color], YELLOW
    mov   si, press_key_text
    mov   ax, 108
    mov   bx, 100
    call  draw_text
    pop   es
    ret   

draw_scene:
    push  es
    mov   ax, [screen_buffer_segment]
    mov   es, ax
    cld   

    mov   ax, 2048
    mov   bx, 128
    sub   bx, [distance_driven]
    xor   dx, dx
    div   bx
    mov   [zoom], ax

    mov   ax, CAR_CENTER_X
    sub   ax, [car_x]
    shl   ax, 2
    mov   [sideways_shift], ax

    mov   ax, [sideways_shift]         ; far background slides 1/8 as much
    sar   ax, 3
    mov   [background_shift], ax

    call  draw_sky
    mov   si, background_list
    call  draw_flat_list
    call  draw_ground
    call  draw_parking_bay
    mov   si, parked_objects
    call  draw_object_list
    call  draw_windshield_frame
    call  p3_draw_bonnet
    call  p3_draw_dashboard
    call  draw_mirror
    call  draw_hud
    call  draw_sensor
    call  draw_wheel

    pop   es
    call  copy_buffer_to_screen
    ret   

; ---------------------------------------------------------------------------
; Scene layout helpers
; ---------------------------------------------------------------------------
draw_sky:
    RECT  0,  0, 320, 24, SKY_TOP
    RECT  0, 24, 320, 22, SKY_BLUE
    RECT  0, 46, 320, 22, SKY_LOW
    ret

; SI = list of x, y, width, height, colour. Ends with 0x7FFF. No zoom.
draw_flat_list:
.next_item:
    mov   ax, [si]
    cmp   ax, 0x7FFF
    jne   .draw
    ret
.draw:
    mov   al, [si+8]
    mov   [draw_color], al
    mov   ax, [si]
    add   ax, [background_shift]
    mov   bx, [si+2]
    mov   cx, [si+4]
    mov   dx, [si+6]
    call  fill_rect
    add   si, 10
    jmp   .next_item

; Hedge, grass, fence, kerb and tarmac
draw_ground:
    RECT  0, 68, 320, 10, HEDGE_GREEN
    RECT  0, 78, 320, 10, GRASS_GREEN
    RECT  0, 78, 320,  2, LIGHT_GREY        ; fence rails
    RECT  0, 84, 320,  2, LIGHT_GREY
    mov   word [fence_post_x], 0
.next_post:
    mov   byte [draw_color], LIGHT_GREY
    mov   ax, [fence_post_x]
    mov   bx, 77
    mov   cx, 2
    mov   dx, 11
    call  fill_rect
    add   word [fence_post_x], 16
    cmp   word [fence_post_x], 320
    jl    .next_post
    RECT  0, 88, 320, 78, ROAD_GREY
    RECT  0, 128, 320, 38, ASPHALT_LIGHT    ; nearer tarmac looks lighter
    RECT  0, 88, 320,  3, LIGHT_GREY        ; kerb
    RECT  0, 91, 320,  1, DARK_GREY
    ret

; Roof edge and the two side pillars of the windscreen
draw_windshield_frame:
    RECT  0,   0, 320,   2, DASH_GREY
    RECT  0,   0,   5, 166, DASH_GREY
    RECT  315, 0,   5, 166, DASH_GREY
    ret

; Rear-view mirror with a small car behind us
draw_mirror:
    RECT  158, 0,  4,  3, DARK_GREY         ; stalk
    RECT  126, 2, 68, 19, DARK_GREY         ; frame
    RECT  128, 4, 64, 15, SKY_LOW           ; glass
    RECT  128, 12, 64, 7, ROAD_GREY         ; road seen in the mirror
    RECT  149, 11, 22,  6, LIGHT_GREY       ; car behind
    RECT  153,  8, 14,  4, WINDOW_BLUE
    RECT  150, 14,  3,  2, YELLOW
    RECT  167, 14,  3,  2, YELLOW
    RECT  149, 16, 22,  1, DARK_GREY
    ret

draw_parking_bay:
    mov   ax, 132
    call  zoom_x
    mov   [bay_top_left], ax
    mov   ax, 193
    call  zoom_x
    mov   [bay_top_right], ax
    mov   ax, 116
    call  zoom_x
    mov   [bay_bottom_left], ax
    mov   ax, 209
    call  zoom_x
    mov   [bay_bottom_right], ax
    mov   ax, 106
    call  zoom_y
    mov   [bay_top_y], ax
    mov   ax, 123
    call  zoom_y
    mov   [bay_bottom_y], ax
    sub   ax, [bay_top_y]
    mov   [bay_height], ax
    mov   ax, [bay_top_y]
    mov   [bay_row_y], ax
.next_row:
    mov   ax, [bay_row_y]
    cmp   ax, [bay_bottom_y]
    jle   .draw_row
    jmp   .draw_letter
.draw_row:
    sub   ax, [bay_top_y]
    mov   [bay_row_offset], ax

    mov   ax, [bay_bottom_left]
    sub   ax, [bay_top_left]
    imul  ax, [bay_row_offset]
    cwd   
    idiv  word [bay_height]
    add   ax, [bay_top_left]
    mov   [bay_row_left_x], ax

    mov   ax, [bay_bottom_right]
    sub   ax, [bay_top_right]
    imul  ax, [bay_row_offset]
    cwd   
    idiv  word [bay_height]
    add   ax, [bay_top_right]
    sub   ax, [bay_row_left_x]
    mov   [bay_row_width], ax

    mov   byte [draw_color], BAY_GREEN
    mov   ax, [bay_row_y]
    cmp   ax, [bay_top_y]
    je    .outline_row
    cmp   ax, [bay_bottom_y]
    jne   .fill
.outline_row:
    mov   byte [draw_color], WHITE
.fill:
    mov   ax, [bay_row_left_x]
    mov   bx, [bay_row_y]
    mov   cx, [bay_row_width]
    mov   dx, 1
    call  fill_rect

    mov   byte [draw_color], WHITE
    mov   ax, [bay_row_left_x]
    mov   bx, [bay_row_y]
    mov   cx, 2
    mov   dx, 1
    call  fill_rect
    mov   ax, [bay_row_left_x]
    add   ax, [bay_row_width]
    sub   ax, 2
    mov   bx, [bay_row_y]
    mov   cx, 2
    mov   dx, 1
    call  fill_rect

    inc   word [bay_row_y]
    jmp   .next_row

.draw_letter:
    mov   ax, [zoom]
    shr   ax, 4
    mov   [text_scale], ax
    mov   ax, 160
    call  zoom_x
    mov   bx, [text_scale]
    shl   bx, 2
    sub   ax, bx
    push  ax
    mov   ax, 114
    call  zoom_y
    sub   ax, bx
    mov   bx, ax
    pop   ax
    mov   byte [draw_color], WHITE
    mov   si, parking_letter
    call  draw_text
    ret   

p3_draw_bonnet:
    mov   word [bonnet_strip_x], 0
.next_strip:
    mov   ax, [bonnet_strip_x]
    add   ax, 2
    sub   ax, 160
    imul  ax, ax
    shr   ax, 11
    add   ax, 146
    mov   [bonnet_top_y], ax
    mov   bx, ax
    mov   dx, 166
    sub   dx, bx
    mov   byte [draw_color], ORANGE
    mov   ax, [bonnet_strip_x]
    mov   cx, 4
    call  fill_rect
    mov   byte [draw_color], HOOD_LIGHT     ; shiny top edge
    mov   ax, [bonnet_strip_x]
    mov   bx, [bonnet_top_y]
    mov   cx, 4
    mov   dx, 2
    call  fill_rect
    mov   byte [draw_color], HOOD_DARK      ; shaded bottom
    mov   ax, [bonnet_strip_x]
    mov   bx, 160
    mov   cx, 4
    mov   dx, 6
    call  fill_rect
    add   word [bonnet_strip_x], 4
    cmp   word [bonnet_strip_x], 320
    jl    .next_strip
    RECT  159, 148, 2, 12, HOOD_DARK        ; centre crease
    RECT  70, 158, 60, 2, BLACK             ; wiper blades
    RECT  190, 158, 60, 2, BLACK
    ret

p3_draw_dashboard:
    RECT  0, 166, 320, 34, DASH_GREY        ; covers anything that zoomed past the bonnet
    RECT  0, 166, 320, 2, DARK_GREY         ; top edge of the dashboard
    RECT  0, 168, 320, 1, BLACK
    call  draw_pedals
    call  draw_gear_indicator

    RECT  96, 167, 64, 31, DARK_GREY        ; speedometer frame
    RECT  100, 168, 56, 30, BLACK
    RECT  98, 170, 60, 26, BLACK
    call  draw_speedometer
    WRITE kmh_text, 112, 189, LIGHT_GREY, 1

    WRITE fuel_text, 174, 167, LIGHT_GREY, 1
    RECT  173, 177, 62, 12, WHITE
    RECT  174, 178, 60, 10, DARK_GREY
    RECT  174, 178, 30, 10, GREEN
    WRITE empty_text, 174, 191, LIGHT_GREY, 1
    WRITE full_text, 227, 191, LIGHT_GREY, 1
    ret

; Brake and gas pedals light up while their key is held
draw_pedals:
    mov   byte [draw_color], ROAD_GREY
    cmp   byte [key_brake], 1
    jne   .brake_color_ready
    mov   byte [draw_color], RED
.brake_color_ready:
    mov   ax, 6
    mov   bx, 172
    mov   cx, 26
    mov   dx, 16
    call  fill_rect
    mov   byte [draw_color], ROAD_GREY
    cmp   byte [key_reverse], 1
    jne   .no_reverse_light
    mov   byte [draw_color], YELLOW
.no_reverse_light:
    cmp   byte [key_gas], 1
    jne   .gas_color_ready
    mov   byte [draw_color], GREEN
.gas_color_ready:
    mov   ax, 38
    mov   bx, 172
    mov   cx, 20
    mov   dx, 16
    call  fill_rect
    RECT  9, 175, 20, 2, BLACK              ; grip lines
    RECT  9, 180, 20, 2, BLACK
    RECT  9, 185, 20, 2, BLACK
    RECT  41, 175, 14, 2, BLACK
    RECT  41, 180, 14, 2, BLACK
    RECT  41, 185, 14, 2, BLACK
    WRITE brake_text, 6, 190, LIGHT_GREY, 1
    WRITE gas_text, 36, 190, LIGHT_GREY, 1
    ret

; N = neutral, D = drive, R = reverse
draw_gear_indicator:
    RECT  62, 170, 32, 26, BLACK
    WRITE gear_text, 62, 171, LIGHT_GREY, 1
    mov   word [text_scale], 2
    mov   word [text_x], 70
    mov   word [text_y], 180
    mov   byte [draw_color], YELLOW
    mov   al, 'N'
    cmp   word [gear], 1
    jne   .not_drive
    mov   byte [draw_color], GREEN
    mov   al, 'D'
    jmp   .show
.not_drive:
    cmp   word [gear], -1
    jne   .show
    mov   byte [draw_color], RED
    mov   al, 'R'
.show:
    call  draw_char
    ret

draw_speedometer:
    mov   word [text_scale], 2
    mov   byte [draw_color], YELLOW
    mov   word [text_y], 171
    mov   al, '0'
    cmp   word [gear], -1
    jne   .first_digit
    mov   al, 'R'
.first_digit:
    mov   word [text_x], 104
    call  draw_char
    mov   ax, [car_speed]
    mov   cl, 10
    div   cl
    push  ax
    add   al, '0'
    mov   word [text_x], 120
    call  draw_char
    pop   ax
    mov   al, ah
    add   al, '0'
    mov   word [text_x], 136
    call  draw_char
    ret   

draw_hud:
    RECT  8,  2, 88, 12, BLACK              ; score panel
    WRITE score_text, 12, 4, YELLOW, 1
    RECT  8, 15, 36, 10, BLACK              ; time label panel
    WRITE time_text, 10, 16, WHITE, 1
    RECT  10, 25, 10, 116, BLACK            ; frame around the time bar
    call  p3_draw_time_bar

    RECT  80, 23, 160, 13, BLACK            ; level banner under the mirror
    WRITE banner_text, 84, 26, WHITE, 1
    ret

p3_draw_time_bar:
    RECT  12, 26, 6, 112, DARK_GREY
    mov   dx, [time_blocks_left]
    shl   dx, 3
    or    dx, dx
    jz    .done
    mov   bx, 138
    sub   bx, dx
    mov   ax, 12
    mov   cx, 6
    mov   byte [draw_color], GREEN
    cmp   word [time_blocks_left], 8
    jg    .draw
    mov   byte [draw_color], YELLOW
    cmp   word [time_blocks_left], 4
    jg    .draw
    mov   byte [draw_color], RED
.draw:
    call  fill_rect
.done:
    ret   

draw_sensor:
    RECT  103, 124, 114, 22, DARK_GREY       ; panel behind the sensor
    RECT  104, 125, 112, 20, BLACK
    WRITE sensor_text, 108, 126, WHITE, 1

    mov   word [dots_lit], 3
    mov   si, distance_far_text
    cmp   word [distance_driven], SENSOR_YELLOW_DISTANCE
    jl    .show_distance
    mov   word [dots_lit], 6
    mov   si, distance_mid_text
    cmp   word [distance_driven], ALIGN_CHECK_DISTANCE
    jl    .show_distance
    mov   word [dots_lit], 9
    mov   si, distance_near_text
.show_distance:
    mov   byte [draw_color], WHITE
    mov   word [text_scale], 1
    mov   ax, 172
    mov   bx, 126
    call  draw_text

    mov   word [dot_number], 0
.next_dot:
    mov   ax, [dot_number]
    cmp   ax, [dots_lit]
    jl    .dot_on
    mov   byte [draw_color], DARK_GREY
    jmp   .draw_dot
.dot_on:
    mov   byte [draw_color], GREEN
    cmp   ax, 3
    jl    .draw_dot
    mov   byte [draw_color], YELLOW
    cmp   ax, 6
    jl    .draw_dot
    mov   byte [draw_color], RED
.draw_dot:
    imul  ax, ax, 9
    add   ax, 120
    mov   bx, 137
    mov   cx, 7
    mov   dx, 5
    call  fill_rect
    inc   word [dot_number]
    cmp   word [dot_number], 9
    jl    .next_dot
    ret   

draw_wheel:
    mov   byte [draw_color], BLACK
    mov   word [wheel_row_offset], -42
.ring_row:
    mov   bx, [wheel_row_offset]
    cmp   bx, 0
    jge   .abs_ok
    neg   bx
.abs_ok:
    xor   ah, ah
    mov   al, [wheel_outer_widths+bx]
    mov   [wheel_outer_half_width], ax
    mov   al, [wheel_inner_widths+bx]
    mov   [wheel_inner_half_width], ax
    mov   ax, [wheel_row_offset]
    add   ax, 176
    mov   [wheel_row_y], ax
    cmp   word [wheel_inner_half_width], 255
    je    .solid_row
    mov   ax, 298
    sub   ax, [wheel_outer_half_width]
    mov   bx, [wheel_row_y]
    mov   cx, [wheel_outer_half_width]
    sub   cx, [wheel_inner_half_width]
    mov   dx, 1
    call  fill_rect
    mov   ax, 299
    add   ax, [wheel_inner_half_width]
    mov   bx, [wheel_row_y]
    mov   cx, [wheel_outer_half_width]
    sub   cx, [wheel_inner_half_width]
    mov   dx, 1
    call  fill_rect
    jmp   .next_ring_row
.solid_row:
    mov   ax, 298
    sub   ax, [wheel_outer_half_width]
    mov   bx, [wheel_row_y]
    mov   cx, [wheel_outer_half_width]
    shl   cx, 1
    inc   cx
    mov   dx, 1
    call  fill_rect
.next_ring_row:
    inc   word [wheel_row_offset]
    cmp   word [wheel_row_offset], 42
    jg    .draw_hub
    jmp   .ring_row
.draw_hub:
    RECT  266, 173, 64, 6, BLACK            ; spokes
    RECT  295, 179, 6, 24, BLACK
    mov   byte [draw_color], WHEEL_HUB_GREY
    mov   word [wheel_row_offset], -12
.hub_row:
    mov   bx, [wheel_row_offset]
    cmp   bx, 0
    jge   .hub_abs_ok
    neg   bx
.hub_abs_ok:
    xor   ah, ah
    mov   al, [wheel_hub_widths+bx]
    mov   [wheel_outer_half_width], ax
    mov   ax, [wheel_row_offset]
    add   ax, 176
    mov   bx, ax
    mov   ax, 298
    sub   ax, [wheel_outer_half_width]
    mov   cx, [wheel_outer_half_width]
    shl   cx, 1
    inc   cx
    mov   dx, 1
    call  fill_rect
    inc   word [wheel_row_offset]
    cmp   word [wheel_row_offset], 12
    jle   .hub_row
    mov   ax, 296                           ; white mark at the top of the wheel turns with the keys
    cmp   byte [key_right], 1
    jne   .mark_not_right
    add   ax, 8
.mark_not_right:
    cmp   byte [key_left], 1
    jne   .mark_not_left
    sub   ax, 8
.mark_not_left:
    mov   byte [draw_color], WHITE
    mov   bx, 136
    mov   cx, 4
    mov   dx, 5
    call  fill_rect
    ret   

; ===========================================================================
; TEXT MODE MENU HELPERS
; ===========================================================================
draw_text_mode_rect:
    push  es
    push  ax
    mov   ax, 0xB800
    mov   es, ax
    pop   ax

    mov   cl, bh
    xor   ch, ch
.next_row:
    push  cx
    push  dx
    push  ax
    mov   al, 80
    mul   dh
    xor   dh, dh
    add   ax, dx
    shl   ax, 1
    mov   di, ax
    pop   ax

    mov   cl, bl
    xor   ch, ch
    mov   al, ' '
    rep   stosw

    pop   dx
    inc   dh
    pop   cx
    loop  .next_row
    pop   es
    ret   

print_text:
    push  es
    push  dx
    mov   ax, 0xB800
    mov   es, ax

    mov   al, 80
    mul   dh
    xor   dh, dh
    add   ax, dx
    shl   ax, 1
    mov   di, ax

    mov   ah, bl
.next_char:
    lodsb
    cmp   al, 0
    je    .done
    stosw
    jmp   .next_char
.done:
    pop   dx
    pop   es
    ret   

draw_menu:
    call  clear_text_screen
    mov   dh, 5
    mov   dl, 22
    mov   bh, 3
    mov   bl, 36
    mov   ah, 0x6F
    call  draw_text_mode_rect

    mov   dh, 6
    mov   dl, 28
    mov   bl, 0x6F
    mov   si, menu_title
    call  print_text

    mov   dh, 11
    mov   dl, 23
    mov   bl, 0x0F
    mov   si, menu_option1
    call  print_text

    mov   dh, 13
    mov   dl, 23
    mov   bl, 0x0E
    mov   si, menu_option2
    call  print_text

    mov   dh, 15
    mov   dl, 23
    mov   bl, 0x07
    mov   si, menu_option3
    call  print_text
    ret   

clear_text_screen:
    push  es
    mov   ax, 0xB800
    mov   es, ax
    xor   di, di
    mov   cx, 80 * 25
    mov   ax, 0x0720
    cld   
    rep   stosw
    pop   es
    ret