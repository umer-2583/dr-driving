

[org 0x0100]

; ---------------------------------------------------------------------------
; Settings
; ---------------------------------------------------------------------------
MAX_FORWARD_SPEED        equ 60
MAX_REVERSE_SPEED        equ 20
SPEED_POINTS_PER_STEP    equ 30     ; speed points that add up to 1 step of travel
MAX_DRIVE_DISTANCE       equ 96
ALIGN_CHECK_DISTANCE     equ 64     ; from here the car must be lined up with the bay
MIN_PARK_DISTANCE        equ 80
SENSOR_YELLOW_DISTANCE   equ 32
CAR_LEFT_LIMIT           equ 14
CAR_RIGHT_LIMIT          equ 56
CAR_CENTER_X             equ 36
BAY_MIN_CAR_X            equ 32     ; car_x must be between these two to fit the bay
BAY_MAX_CAR_X            equ 40
FRAMES_PER_TIME_BLOCK    equ 45     ; frames before the time bar drops one block

; Colours (palette numbers)
BLACK        equ 0
SKY_BLUE     equ 1
GRASS_GREEN  equ 2
ROAD_GREY    equ 3
ORANGE       equ 4
DASH_GREY    equ 5
WHITE        equ 6
RED          equ 7
DARK_RED     equ 8
YELLOW       equ 9
BAY_GREEN    equ 10
CONE_ORANGE  equ 11
WINDOW_BLUE  equ 12
LIGHT_GREY   equ 13
GREEN        equ 14
DARK_GREY    equ 15
WIN_BOX_COLOR   equ 16
LOSE_BOX_COLOR  equ 17
WHEEL_HUB_GREY  equ 18

%macro RECT 5                   ; x, y, width, height, colour
    mov byte [draw_color], %5
    mov ax, %1
    mov bx, %2
    mov cx, %3
    mov dx, %4
    call fill_rect
%endmacro

%macro WRITE 5                  ; text, x, y, colour, size
    mov si, %1
    mov ax, %2
    mov bx, %3
    mov byte [draw_color], %4
    mov word [text_scale], %5
    call draw_text
%endmacro

jmp start

; ---------------------------------------------------------------------------
; Text
; ---------------------------------------------------------------------------
menu_title:     db '=== DR. DRIVING LITE ===', 0
menu_option1:   db 'Press 1 : Highway Level (Phase 2)', 0
menu_option2:   db 'Press 2 : Parking Level (Phase 3)', 0
menu_option3:   db 'Press ESC : Exit', 0
highway_notice: db 'Highway Level (Phase 2). Press any key to return to Menu...', 0

score_text:     db 'SCORE 1200', 0
banner_text:    db ' PARKING ', 7, ' LEVEL 2 ', 0
time_text:      db 'Time', 0
sensor_text:    db 'SENSOR: ', 0
distance_far_text:  db '1.5 m', 0
distance_mid_text:  db '0.8 m', 0
distance_near_text: db '0.2 m', 0
kmh_text:       db 'km/h', 0
fuel_text:      db 'FUEL', 0
empty_text:     db 'E', 0
full_text:      db 'F', 0
parking_letter: db 'P', 0
press_key_text: db 'Press any key', 0

win_text:       db ' PARKED SAFELY! LEVEL COMPLETE! ', 0
crash_text:     db ' COLLISION! HIT CAR OR CONE! ', 0
time_up_text:   db ' TIME UP! TRY AGAIN! ', 0

; ---------------------------------------------------------------------------
; Game variables
; ---------------------------------------------------------------------------
car_x:                  dw 36   ; left/right position of the car
distance_driven:        dw 0    ; how far the car has driven into the lot
car_speed:              dw 0    ; km/h shown on the speedometer
gear:                   dw 0    ; 0 = neutral, 1 = drive, -1 = reverse
time_blocks_left:       dw 14
frame_count:            dw 0
frames_since_time_drop: dw 0
leftover_speed:         dw 0    ; speed points left over between steps

; Keyboard (1 while the key is held down)
key_gas:        db 0            ; UP arrow
key_reverse:    db 0            ; DOWN arrow
key_left:       db 0
key_right:      db 0
key_brake:      db 0            ; SPACE
key_esc:        db 0
keyboard_hooked: db 0
old_int9_offset:  dw 0
old_int9_segment: dw 0

; ---------------------------------------------------------------------------
; Drawing variables
; ---------------------------------------------------------------------------
draw_color:     db 0
text_scale:     dw 1
text_x:         dw 0
text_y:         dw 0
char_row:       dw 0
char_col:       dw 0
font_offset:    dw 0
font_segment:   dw 0
screen_buffer_segment: dw 0
zoom:           dw 16           ; 16 = normal size
sideways_shift: dw 0
object_x:       dw 0
object_y:       dw 0
object_width:   dw 0
bay_top_left:   dw 0
bay_top_right:  dw 0
bay_bottom_left:  dw 0
bay_bottom_right: dw 0
bay_top_y:      dw 0
bay_bottom_y:   dw 0
bay_height:     dw 0
bay_row_y:      dw 0
bay_row_offset: dw 0
bay_row_left_x: dw 0
bay_row_width:  dw 0
bonnet_strip_x: dw 0
dots_lit:       dw 0
dot_number:     dw 0
wheel_row_offset:     dw 0
wheel_outer_half_width: dw 0
wheel_inner_half_width: dw 0
wheel_row_y:    dw 0
radius_squared: dw 0
message_box_width: dw 0
message_box_x:  dw 0
message_box_color: db 0

wheel_outer_widths: times 43 db 0
wheel_inner_widths: times 43 db 0
wheel_hub_widths:   times 13 db 0

; Palette: red, green, blue (0..63) for colours 0..18
palette:
    db  0,  0,  0
    db 34, 51, 59
    db 22, 36, 15
    db 28, 28, 30
    db 58, 30,  5
    db  8,  8, 11
    db 63, 63, 63
    db 50, 10, 12
    db 36,  6,  8
    db 63, 52, 12
    db 14, 32, 22
    db 60, 30,  8
    db 12, 16, 26
    db 50, 50, 52
    db 14, 48, 20
    db 14, 14, 16
    db  4, 28, 10
    db 40,  4,  4
    db 12, 12, 14

; Parked cars and cones: x, y, width, height, colour. Ends with 0xFFFF
parked_objects:
    ; white van (left)
    dw  70, 85, 43, 26, LIGHT_GREY
    dw  75, 88, 33, 10, WINDOW_BLUE
    dw  70,103,  5,  4, RED
    dw 108,103,  5,  4, RED
    dw  72,108, 39,  4, DARK_GREY
    ; small red car
    dw 118, 88, 19, 11, RED
    dw 121, 90, 13,  4, WINDOW_BLUE
    dw 118, 95,  3,  3, WHITE
    dw 134, 95,  3,  3, WHITE
    ; small white car
    dw 190, 89, 16, 11, LIGHT_GREY
    dw 192, 91, 12,  4, WINDOW_BLUE
    dw 190, 96,  3,  3, RED
    dw 203, 96,  3,  3, RED
    ; big red car (right)
    dw 215, 83, 49, 29, RED
    dw 222, 87, 35, 11, WINDOW_BLUE
    dw 216,102,  6,  5, WHITE
    dw 257,102,  6,  5, WHITE
    dw 218,108, 45,  4, DARK_RED
    ; left cone
    dw 108,104,  4,  4, CONE_ORANGE
    dw 107,108,  6,  4, CONE_ORANGE
    dw 106,112,  8,  4, CONE_ORANGE
    dw 105,116, 10,  4, CONE_ORANGE
    dw 103,120, 14,  3, CONE_ORANGE
    dw 106,113,  8,  2, WHITE
    ; right cone
    dw 209,104,  4,  4, CONE_ORANGE
    dw 208,108,  6,  4, CONE_ORANGE
    dw 207,112,  8,  4, CONE_ORANGE
    dw 206,116, 10,  4, CONE_ORANGE
    dw 204,120, 14,  3, CONE_ORANGE
    dw 207,113,  8,  2, WHITE
    dw 0xFFFF

; ---------------------------------------------------------------------------
; Start and menu
; ---------------------------------------------------------------------------
start:
    mov ax, 0x0003
    int 0x10
    mov ah, 0x01
    mov cx, 0x2607
    int 0x10

main_menu:
    call restore_keyboard
    mov ax, 0x0003
    int 0x10
    mov ah, 0x01
    mov cx, 0x2607
    int 0x10
    call draw_menu
.wait_key:
    mov ah, 0x00
    int 0x16
    cmp al, '1'
    je show_highway_notice
    cmp al, '2'
    je start_parking
    cmp al, 27
    je exit_program
    jmp .wait_key

show_highway_notice:
    call clear_text_screen
    mov dh, 12
    mov dl, 10
    mov bl, 0x0E
    mov si, highway_notice
    call print_text
    mov ah, 0x00
    int 0x16
    jmp main_menu

exit_program:
    mov ax, 0x0003
    int 0x10
    mov ax, 0x4C00
    int 0x21

; ---------------------------------------------------------------------------
; Parking level
; ---------------------------------------------------------------------------
start_parking:
    mov word [car_x], CAR_CENTER_X
    mov word [distance_driven], 0
    mov word [car_speed], 0
    mov word [gear], 0
    mov word [time_blocks_left], 14
    mov word [frame_count], 0
    mov word [frames_since_time_drop], 0
    mov word [leftover_speed], 0

    mov ax, 0x0013
    int 0x10
    call setup_graphics
    call install_keyboard

parking_loop:
    call draw_scene
    call check_win_or_lose
    cmp al, 1
    jne .keep_playing
    jmp main_menu

.keep_playing:
    cmp byte [key_esc], 1
    jne .play
    jmp main_menu

.play:
    call update_car
    call delay_frame
    jmp parking_loop

; ---------------------------------------------------------------------------
; Keyboard: hook INT 9 so we can see which keys are held down
; ---------------------------------------------------------------------------
install_keyboard:
    cmp byte [keyboard_hooked], 0
    jne .done
    mov byte [key_gas], 0
    mov byte [key_reverse], 0
    mov byte [key_left], 0
    mov byte [key_right], 0
    mov byte [key_brake], 0
    mov byte [key_esc], 0
    push es
    xor ax, ax
    mov es, ax
    mov ax, [es:9*4]
    mov [old_int9_offset], ax
    mov ax, [es:9*4+2]
    mov [old_int9_segment], ax
    cli
    mov word [es:9*4], keyboard_handler
    mov [es:9*4+2], cs
    sti
    pop es
    mov byte [keyboard_hooked], 1
.done:
    ret

restore_keyboard:
    cmp byte [keyboard_hooked], 0
    je .done
    push es
    xor ax, ax
    mov es, ax
    cli
    mov ax, [old_int9_offset]
    mov [es:9*4], ax
    mov ax, [old_int9_segment]
    mov [es:9*4+2], ax
    sti
    pop es
    mov byte [keyboard_hooked], 0
.done:
    ret

keyboard_handler:
    push ax
    push bx
    push ds
    push cs
    pop ds
    in al, 0x60
    mov ah, al
    and al, 0x7F                ; scan code without the release bit
    mov bl, 1                   ; 1 = pressed
    test ah, 0x80               ; bit 7 set = key released
    jz .check_keys
    mov bl, 0                   ; 0 = released
.check_keys:
    cmp al, 0x48
    jne .not_gas
    mov [key_gas], bl
.not_gas:
    cmp al, 0x50
    jne .not_reverse
    mov [key_reverse], bl
.not_reverse:
    cmp al, 0x4B
    jne .not_left
    mov [key_left], bl
.not_left:
    cmp al, 0x4D
    jne .not_right
    mov [key_right], bl
.not_right:
    cmp al, 0x39
    jne .not_brake
    mov [key_brake], bl
.not_brake:
    cmp al, 0x01
    jne .not_esc
    mov [key_esc], bl
.not_esc:
    mov al, 0x20                ; end of interrupt
    out 0x20, al
    pop ds
    pop bx
    pop ax
    iret

; ---------------------------------------------------------------------------
; Car movement
; ---------------------------------------------------------------------------
update_car:
    inc word [frame_count]
    call steer_car
    call update_speed
    call move_car
    call update_time_bar
    ret

steer_car:
    cmp byte [key_left], 1
    jne .not_left
    cmp word [car_x], CAR_LEFT_LIMIT
    jle .not_left
    dec word [car_x]
.not_left:
    cmp byte [key_right], 1
    jne .done
    cmp word [car_x], CAR_RIGHT_LIMIT
    jge .done
    inc word [car_x]
.done:
    ret

update_speed:
    cmp byte [key_brake], 1
    jne .no_brake
    call press_brake
    ret
.no_brake:
    cmp byte [key_gas], 1
    jne .no_gas
    call press_gas
    ret
.no_gas:
    cmp byte [key_reverse], 1
    jne .no_reverse
    call press_reverse
    ret
.no_reverse:
    call coast_slowdown
    ret

; gas: speed goes up by 1 every second frame
press_gas:
    cmp word [gear], -1
    jne .go
    cmp word [car_speed], 0
    je .go
    call coast_slowdown         ; still rolling backwards, cannot go forward yet
    ret
.go:
    mov word [gear], 1
    test word [frame_count], 1
    jnz .done
    cmp word [car_speed], MAX_FORWARD_SPEED
    jge .done
    inc word [car_speed]
.done:
    ret

; reverse works only from a stop and never acts as a brake
press_reverse:
    cmp word [gear], 1
    jne .go
    cmp word [car_speed], 0
    je .go
    call coast_slowdown
    ret
.go:
    mov word [gear], -1
    test word [frame_count], 1
    jnz .done
    cmp word [car_speed], MAX_REVERSE_SPEED
    jge .done
    inc word [car_speed]
.done:
    ret

; brake: speed goes down by 1 every frame
press_brake:
    cmp word [car_speed], 0
    je .stopped
    dec word [car_speed]
    jnz .done
.stopped:
    mov word [gear], 0
.done:
    ret

; no key: speed goes down by 1 every fourth frame
coast_slowdown:
    test word [frame_count], 3
    jnz .done
    cmp word [car_speed], 0
    je .done
    dec word [car_speed]
    jnz .done
    mov word [gear], 0
.done:
    ret

; the faster the car goes, the more steps it travels each frame
move_car:
    cmp word [car_speed], 0
    je .done
    mov ax, [car_speed]
    add ax, [leftover_speed]
    xor dx, dx
    mov bx, SPEED_POINTS_PER_STEP
    div bx                      ; ax = whole steps, dx = leftover
    mov [leftover_speed], dx
    cmp word [gear], -1
    je .backwards
    add ax, [distance_driven]
    cmp ax, MAX_DRIVE_DISTANCE
    jle .save
    mov ax, MAX_DRIVE_DISTANCE
    jmp .save
.backwards:
    mov bx, [distance_driven]
    sub bx, ax
    jge .back_ok
    xor bx, bx
.back_ok:
    mov ax, bx
.save:
    mov [distance_driven], ax
.done:
    ret

update_time_bar:
    inc word [frames_since_time_drop]
    cmp word [frames_since_time_drop], FRAMES_PER_TIME_BLOCK
    jl .done
    mov word [frames_since_time_drop], 0
    cmp word [time_blocks_left], 0
    je .done
    dec word [time_blocks_left]
.done:
    ret

; ---------------------------------------------------------------------------
; Win / lose check. Returns AL = 1 when the level is over
; ---------------------------------------------------------------------------
check_win_or_lose:
    cmp word [time_blocks_left], 0
    je .time_up

    cmp word [distance_driven], ALIGN_CHECK_DISTANCE
    jl .keep_playing

    mov ax, [car_x]
    cmp ax, BAY_MIN_CAR_X
    jl .crash
    cmp ax, BAY_MAX_CAR_X
    jg .crash

    cmp word [distance_driven], MIN_PARK_DISTANCE
    jl .keep_playing
    cmp word [car_speed], 0
    jne .keep_playing

    mov si, win_text
    mov bl, WIN_BOX_COLOR
    jmp .end_level

.crash:
    mov si, crash_text
    mov bl, LOSE_BOX_COLOR
    jmp .end_level

.time_up:
    mov si, time_up_text
    mov bl, LOSE_BOX_COLOR

.end_level:
    call restore_keyboard
    call show_message_box
    call wait_one_second
.flush_keys:
    mov ah, 0x01
    int 0x16
    jz .keys_flushed
    mov ah, 0x00
    int 0x16
    jmp .flush_keys
.keys_flushed:
    mov ah, 0x00
    int 0x16
    mov al, 1
    ret

.keep_playing:
    mov al, 0
    ret

wait_one_second:
    mov cx, 0x000F
    mov dx, 0x4240
    mov ah, 0x86
    int 0x15
    ret

delay_frame:
    xor cx, cx
    mov dx, 0xC350              ; about 50 ms
    mov ah, 0x86
    int 0x15
    ret

; ===========================================================================
; GRAPHICS
; ===========================================================================

setup_graphics:
    mov ax, cs                  ; off-screen buffer sits 64 KB after the program
    add ax, 0x1000
    mov [screen_buffer_segment], ax

    push es                     ; load colours
    push ds
    pop es
    mov ax, 0x1012
    xor bx, bx
    mov cx, 19
    mov dx, palette
    int 0x10
    pop es

    push es                     ; get pointer to the BIOS 8x8 font
    push bp
    mov ax, 0x1130
    mov bh, 3
    int 0x10
    mov [font_offset], bp
    mov [font_segment], es
    pop bp
    pop es

    push es                     ; circle shapes for the steering wheel
    push ds
    pop es
    mov di, wheel_outer_widths
    mov cx, 42
    call build_circle_table
    mov di, wheel_inner_widths
    mov cx, 33
    call build_circle_table
    mov cx, 9
    mov al, 255                 ; 255 = row is solid (no hole)
    rep stosb
    mov di, wheel_hub_widths
    mov cx, 12
    call build_circle_table
    pop es
    ret

; DI = table, CX = radius. Stores the half-width of the circle for each row.
build_circle_table:
    push bp
    mov ax, cx
    mul ax
    mov [radius_squared], ax
    xor bx, bx                  ; row
.next_row:
    xor si, si                  ; half-width
.grow:
    mov ax, si
    inc ax
    mul ax
    mov bp, ax
    mov ax, bx
    mul ax
    add ax, bp
    cmp ax, [radius_squared]
    ja .row_done
    inc si
    jmp .grow
.row_done:
    mov ax, si
    stosb
    inc bx
    cmp bx, cx
    jbe .next_row
    pop bp
    ret

; AX = x, BX = y, CX = width, DX = height, colour = draw_color. Clipped to screen.
fill_rect:
    pusha
    mov si, ax
    add cx, ax                  ; right edge
    mov di, bx
    add dx, bx                  ; bottom edge
    cmp si, 0
    jge .left_ok
    xor si, si
.left_ok:
    cmp cx, 320
    jle .right_ok
    mov cx, 320
.right_ok:
    cmp di, 0
    jge .top_ok
    xor di, di
.top_ok:
    cmp dx, 200
    jle .bottom_ok
    mov dx, 200
.bottom_ok:
    sub cx, si
    jle .done
    sub dx, di
    jle .done
    mov ax, di                  ; offset = y * 320 + x  (y*256 + y*64)
    mov bx, di
    shl ax, 8
    shl bx, 6
    add ax, bx
    add ax, si
    mov di, ax
    mov al, [draw_color]
    cld
.draw_row:
    push cx
    push di
    rep stosb
    pop di
    add di, 320
    pop cx
    dec dx
    jnz .draw_row
.done:
    popa
    ret

; AL = character, drawn at text_x, text_y
draw_char:
    pusha
    xor ah, ah
    shl ax, 3
    add ax, [font_offset]
    mov si, ax
    mov word [char_row], 0
.next_row:
    push ds
    mov ds, [font_segment]
    mov bl, [si]
    pop ds
    inc si
    mov bh, 0x80
    mov word [char_col], 0
.next_col:
    test bl, bh
    jz .skip
    push bx
    mov bx, [char_row]
    imul bx, [text_scale]
    add bx, [text_y]
    mov ax, [char_col]
    imul ax, [text_scale]
    add ax, [text_x]
    mov cx, [text_scale]
    mov dx, cx
    call fill_rect
    pop bx
.skip:
    shr bh, 1
    inc word [char_col]
    cmp word [char_col], 8
    jb .next_col
    inc word [char_row]
    cmp word [char_row], 8
    jae .done
    jmp .next_row
.done:
    popa
    ret

; SI = text, AX = x, BX = y
draw_text:
    mov [text_x], ax
    mov [text_y], bx
.next_letter:
    lodsb
    or al, al
    jz .done
    call draw_char
    mov ax, [text_scale]
    shl ax, 3
    add [text_x], ax
    jmp .next_letter
.done:
    ret

; Scale a coordinate around the screen centre by zoom/16
zoom_x:
    sub ax, 160
    add ax, [sideways_shift]
    imul ax, [zoom]
    sar ax, 4
    add ax, 160
    ret

zoom_y:
    sub ax, 88
    imul ax, [zoom]
    sar ax, 4
    add ax, 88
    ret

; SI = object list (x, y, width, height, colour), ends with 0xFFFF
draw_object_list:
.next_object:
    mov ax, [si]
    cmp ax, 0xFFFF
    jne .draw
    ret
.draw:
    call zoom_x
    mov [object_x], ax
    mov ax, [si]
    add ax, [si+4]
    call zoom_x
    sub ax, [object_x]
    cmp ax, 1
    jge .width_ok
    mov ax, 1
.width_ok:
    mov [object_width], ax
    mov ax, [si+2]
    call zoom_y
    mov [object_y], ax
    mov ax, [si+2]
    add ax, [si+6]
    call zoom_y
    sub ax, [object_y]
    cmp ax, 1
    jge .height_ok
    mov ax, 1
.height_ok:
    mov dx, ax
    mov cx, [object_width]
    mov bx, [object_y]
    mov ax, [si+8]
    mov [draw_color], al
    mov ax, [object_x]
    call fill_rect
    add si, 10
    jmp .next_object

; Copy the off-screen buffer to video memory, synced to vertical retrace
copy_buffer_to_screen:
    push ds
    push es
    mov dx, 0x03DA
.wait_retrace_end:
    in al, dx
    test al, 8
    jnz .wait_retrace_end
.wait_retrace_start:
    in al, dx
    test al, 8
    jz .wait_retrace_start
    mov ax, [screen_buffer_segment]
    mov ds, ax
    mov ax, 0xA000
    mov es, ax
    xor si, si
    xor di, di
    mov cx, 32000
    cld
    rep movsw
    pop es
    pop ds
    ret

; SI = message, BL = box colour. Draws straight to the screen.
show_message_box:
    push es
    mov [message_box_color], bl
    mov ax, 0xA000
    mov es, ax
    mov di, si
    xor cx, cx
.count_letters:
    cmp byte [di], 0
    je .counted
    inc di
    inc cx
    jmp .count_letters
.counted:
    shl cx, 3
    mov [message_box_width], cx
    mov ax, 320
    sub ax, cx
    shr ax, 1
    mov [message_box_x], ax
    mov byte [draw_color], WHITE
    sub ax, 8
    mov bx, 76
    add cx, 16
    mov dx, 42
    call fill_rect
    mov al, [message_box_color]
    mov [draw_color], al
    mov ax, [message_box_x]
    sub ax, 6
    mov bx, 78
    mov cx, [message_box_width]
    add cx, 12
    mov dx, 38
    call fill_rect
    mov byte [draw_color], WHITE
    mov word [text_scale], 1
    mov ax, [message_box_x]
    mov bx, 84
    call draw_text
    mov byte [draw_color], YELLOW
    mov si, press_key_text
    mov ax, 108
    mov bx, 100
    call draw_text
    pop es
    ret

; ---------------------------------------------------------------------------
; Draw one frame
; ---------------------------------------------------------------------------
draw_scene:
    push es
    mov ax, [screen_buffer_segment]
    mov es, ax
    cld

    mov ax, 2048                ; zoom = 2048 / (128 - distance_driven)
    mov bx, 128
    sub bx, [distance_driven]
    xor dx, dx
    div bx
    mov [zoom], ax

    mov ax, CAR_CENTER_X        ; steering slides the scene the other way
    sub ax, [car_x]
    shl ax, 2
    mov [sideways_shift], ax

    RECT 0,   0, 320,  68, SKY_BLUE
    RECT 0,  68, 320,  20, GRASS_GREEN
    RECT 0,  88, 320,  78, ROAD_GREY
    RECT 0, 166, 320,  34, DASH_GREY

    call draw_parking_bay
    mov si, parked_objects
    call draw_object_list
    call draw_bonnet
    call draw_dashboard
    call draw_hud
    call draw_sensor
    call draw_wheel

    pop es
    call copy_buffer_to_screen
    ret

; Green parking bay with white outline and the P
draw_parking_bay:
    mov ax, 132
    call zoom_x
    mov [bay_top_left], ax
    mov ax, 193
    call zoom_x
    mov [bay_top_right], ax
    mov ax, 116
    call zoom_x
    mov [bay_bottom_left], ax
    mov ax, 209
    call zoom_x
    mov [bay_bottom_right], ax
    mov ax, 106
    call zoom_y
    mov [bay_top_y], ax
    mov ax, 123
    call zoom_y
    mov [bay_bottom_y], ax
    sub ax, [bay_top_y]
    mov [bay_height], ax
    mov ax, [bay_top_y]
    mov [bay_row_y], ax
.next_row:
    mov ax, [bay_row_y]
    cmp ax, [bay_bottom_y]
    jle .draw_row
    jmp .draw_letter
.draw_row:
    sub ax, [bay_top_y]
    mov [bay_row_offset], ax

    mov ax, [bay_bottom_left]   ; left edge of this row (top -> bottom blend)
    sub ax, [bay_top_left]
    imul ax, [bay_row_offset]
    cwd
    idiv word [bay_height]
    add ax, [bay_top_left]
    mov [bay_row_left_x], ax

    mov ax, [bay_bottom_right]  ; right edge of this row, stored as a width
    sub ax, [bay_top_right]
    imul ax, [bay_row_offset]
    cwd
    idiv word [bay_height]
    add ax, [bay_top_right]
    sub ax, [bay_row_left_x]
    mov [bay_row_width], ax

    mov byte [draw_color], BAY_GREEN
    mov ax, [bay_row_y]
    cmp ax, [bay_top_y]
    je .outline_row
    cmp ax, [bay_bottom_y]
    jne .fill
.outline_row:
    mov byte [draw_color], WHITE
.fill:
    mov ax, [bay_row_left_x]
    mov bx, [bay_row_y]
    mov cx, [bay_row_width]
    mov dx, 1
    call fill_rect

    mov byte [draw_color], WHITE
    mov ax, [bay_row_left_x]
    mov bx, [bay_row_y]
    mov cx, 2
    mov dx, 1
    call fill_rect
    mov ax, [bay_row_left_x]
    add ax, [bay_row_width]
    sub ax, 2
    mov bx, [bay_row_y]
    mov cx, 2
    mov dx, 1
    call fill_rect

    inc word [bay_row_y]
    jmp .next_row

.draw_letter:
    mov ax, [zoom]              ; the P grows as the bay gets closer
    shr ax, 4
    mov [text_scale], ax
    mov ax, 160
    call zoom_x
    mov bx, [text_scale]
    shl bx, 2                   ; half the letter size
    sub ax, bx
    push ax
    mov ax, 114
    call zoom_y
    sub ax, bx
    mov bx, ax
    pop ax
    mov byte [draw_color], WHITE
    mov si, parking_letter
    call draw_text
    ret

; Orange bonnet with a curved top, always in the middle of the screen
draw_bonnet:
    mov word [bonnet_strip_x], 0
    mov byte [draw_color], ORANGE
.next_strip:
    mov ax, [bonnet_strip_x]
    add ax, 2
    sub ax, 160
    imul ax, ax
    shr ax, 11
    add ax, 146                 ; top of the bonnet at this strip
    mov bx, ax
    mov dx, 166
    sub dx, bx
    mov ax, [bonnet_strip_x]
    mov cx, 4
    call fill_rect
    add word [bonnet_strip_x], 4
    cmp word [bonnet_strip_x], 320
    jl .next_strip
    ret

draw_dashboard:
    RECT 100, 168, 56, 30, BLACK        ; speed box
    RECT  98, 170, 60, 26, BLACK
    call draw_speedometer
    WRITE kmh_text, 112, 189, LIGHT_GREY, 1

    WRITE fuel_text, 174, 167, LIGHT_GREY, 1
    RECT 173, 177, 62, 12, WHITE        ; fuel bar
    RECT 174, 178, 60, 10, DARK_GREY
    RECT 174, 178, 30, 10, GREEN
    WRITE empty_text, 174, 191, LIGHT_GREY, 1
    WRITE full_text, 227, 191, LIGHT_GREY, 1
    ret

; Three digits: first is R when reversing, then tens and units of the speed
draw_speedometer:
    mov word [text_scale], 2
    mov byte [draw_color], YELLOW
    mov word [text_y], 171
    mov al, '0'
    cmp word [gear], -1
    jne .first_digit
    mov al, 'R'
.first_digit:
    mov word [text_x], 104
    call draw_char
    mov ax, [car_speed]
    mov cl, 10
    div cl                      ; AL = tens, AH = units
    push ax
    add al, '0'
    mov word [text_x], 120
    call draw_char
    pop ax
    mov al, ah
    add al, '0'
    mov word [text_x], 136
    call draw_char
    ret

draw_hud:
    WRITE score_text, 2, 4, YELLOW, 1
    WRITE time_text, 2, 14, WHITE, 1
    call draw_time_bar

    RECT 88,  2, 156, 16, BLACK         ; banner
    RECT 86,  4, 160, 12, BLACK
    WRITE banner_text, 90, 6, WHITE, 1
    ret

; 8 pixels per time block; green, then yellow (<= 8), then red (<= 4)
draw_time_bar:
    RECT 12, 26, 6, 112, DARK_GREY
    mov dx, [time_blocks_left]
    shl dx, 3
    or dx, dx
    jz .done
    mov bx, 138
    sub bx, dx
    mov ax, 12
    mov cx, 6
    mov byte [draw_color], GREEN
    cmp word [time_blocks_left], 8
    jg .draw
    mov byte [draw_color], YELLOW
    cmp word [time_blocks_left], 4
    jg .draw
    mov byte [draw_color], RED
.draw:
    call fill_rect
.done:
    ret

; 9 dots: 3 green, 3 yellow, 3 red as the car gets closer
draw_sensor:
    WRITE sensor_text, 108, 126, WHITE, 1

    mov word [dots_lit], 3
    mov si, distance_far_text
    cmp word [distance_driven], SENSOR_YELLOW_DISTANCE
    jl .show_distance
    mov word [dots_lit], 6
    mov si, distance_mid_text
    cmp word [distance_driven], ALIGN_CHECK_DISTANCE
    jl .show_distance
    mov word [dots_lit], 9
    mov si, distance_near_text
.show_distance:
    mov byte [draw_color], WHITE
    mov word [text_scale], 1
    mov ax, 172
    mov bx, 126
    call draw_text

    mov word [dot_number], 0
.next_dot:
    mov ax, [dot_number]
    cmp ax, [dots_lit]
    jl .dot_on
    mov byte [draw_color], DARK_GREY
    jmp .draw_dot
.dot_on:
    mov byte [draw_color], GREEN
    cmp ax, 3
    jl .draw_dot
    mov byte [draw_color], YELLOW
    cmp ax, 6
    jl .draw_dot
    mov byte [draw_color], RED
.draw_dot:
    imul ax, ax, 9
    add ax, 120
    mov bx, 137
    mov cx, 7
    mov dx, 5
    call fill_rect
    inc word [dot_number]
    cmp word [dot_number], 9
    jl .next_dot
    ret

; Steering wheel centre (298, 176), partly off the screen.
; A width of 255 in wheel_inner_widths means the row is solid.
draw_wheel:
    mov byte [draw_color], BLACK
    mov word [wheel_row_offset], -42
.ring_row:
    mov bx, [wheel_row_offset]
    cmp bx, 0
    jge .abs_ok
    neg bx
.abs_ok:
    xor ah, ah
    mov al, [wheel_outer_widths+bx]
    mov [wheel_outer_half_width], ax
    mov al, [wheel_inner_widths+bx]
    mov [wheel_inner_half_width], ax
    mov ax, [wheel_row_offset]
    add ax, 176
    mov [wheel_row_y], ax
    cmp word [wheel_inner_half_width], 255
    je .solid_row
    mov ax, 298                 ; left side of the ring
    sub ax, [wheel_outer_half_width]
    mov bx, [wheel_row_y]
    mov cx, [wheel_outer_half_width]
    sub cx, [wheel_inner_half_width]
    mov dx, 1
    call fill_rect
    mov ax, 299                 ; right side of the ring
    add ax, [wheel_inner_half_width]
    mov bx, [wheel_row_y]
    mov cx, [wheel_outer_half_width]
    sub cx, [wheel_inner_half_width]
    mov dx, 1
    call fill_rect
    jmp .next_ring_row
.solid_row:
    mov ax, 298
    sub ax, [wheel_outer_half_width]
    mov bx, [wheel_row_y]
    mov cx, [wheel_outer_half_width]
    shl cx, 1
    inc cx
    mov dx, 1
    call fill_rect
.next_ring_row:
    inc word [wheel_row_offset]
    cmp word [wheel_row_offset], 42
    jg .draw_hub
    jmp .ring_row
.draw_hub:
    mov byte [draw_color], WHEEL_HUB_GREY
    mov word [wheel_row_offset], -12
.hub_row:
    mov bx, [wheel_row_offset]
    cmp bx, 0
    jge .hub_abs_ok
    neg bx
.hub_abs_ok:
    xor ah, ah
    mov al, [wheel_hub_widths+bx]
    mov [wheel_outer_half_width], ax
    mov ax, [wheel_row_offset]
    add ax, 176
    mov bx, ax
    mov ax, 298
    sub ax, [wheel_outer_half_width]
    mov cx, [wheel_outer_half_width]
    shl cx, 1
    inc cx
    mov dx, 1
    call fill_rect
    inc word [wheel_row_offset]
    cmp word [wheel_row_offset], 12
    jle .hub_row
    ret

; ===========================================================================
; TEXT MODE (menu only)
; ===========================================================================
draw_text_mode_rect:
    push es
    push ax
    mov ax, 0xB800
    mov es, ax
    pop ax

    mov cl, bh
    xor ch, ch
.next_row:
    push cx
    push dx
    push ax
    mov al, 80
    mul dh
    xor dh, dh
    add ax, dx
    shl ax, 1
    mov di, ax
    pop ax

    mov cl, bl
    xor ch, ch
    mov al, ' '
    rep stosw

    pop dx
    inc dh
    pop cx
    loop .next_row
    pop es
    ret

; SI = text, DH = row, DL = column, BL = colour attribute
print_text:
    push es
    push dx
    mov ax, 0xB800
    mov es, ax

    mov al, 80
    mul dh
    xor dh, dh
    add ax, dx
    shl ax, 1
    mov di, ax

    mov ah, bl
.next_char:
    lodsb
    cmp al, 0
    je .done
    stosw
    jmp .next_char
.done:
    pop dx
    pop es
    ret

draw_menu:
    call clear_text_screen
    mov dh, 5
    mov dl, 22
    mov bh, 3
    mov bl, 36
    mov ah, 0x6F
    call draw_text_mode_rect

    mov dh, 6
    mov dl, 28
    mov bl, 0x6F
    mov si, menu_title
    call print_text

    mov dh, 11
    mov dl, 23
    mov bl, 0x0F
    mov si, menu_option1
    call print_text

    mov dh, 13
    mov dl, 23
    mov bl, 0x0E
    mov si, menu_option2
    call print_text

    mov dh, 15
    mov dl, 23
    mov bl, 0x07
    mov si, menu_option3
    call print_text
    ret

clear_text_screen:
    push es
    mov ax, 0xB800
    mov es, ax
    xor di, di
    mov cx, 80 * 25
    mov ax, 0x0720
    rep stosw
    pop es
    ret