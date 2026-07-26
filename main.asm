format PE GUI 4.0
entry start

include 'fasm/INCLUDE/win32a.inc'

    collision rb 1
    c_hall_xmin dd -5.0
    c_hall_xmax dd 5.0
    c_hall_ymin dd -5.0
    c_hall_ymax dd 65.0
    
    c_room2_xmin dd -20.0
    c_room2_xmax dd 0.0
    c_room2_ymin dd 15.0
    c_room2_ymax dd 35.0
    
    c_room3_xmin dd 0.0
    c_room3_xmax dd 25.0
    c_room3_ymin dd 30.0
    c_room3_ymax dd 60.0
    
    c_atrium_xmin dd -15.0
    c_atrium_xmax dd 15.0
    c_atrium_ymin dd 60.0
    c_atrium_ymax dd 95.0
section '.bss' readable writeable
    game_memory rb 10485760 
    
    audio_buffer1 rw 8192
    audio_buffer2 rw 8192
    audio_float_buf rd 131072
    
    radio_pcm_buffer rw 524288
    radio_pcm_length rd 1
    radio_pcm_pos rd 1
    radio_playing rb 1
    t_float rd 1
    cur_F1 rd 1
    cur_F2 rd 1
    cur_F3 rd 1
    cur_BW1 rd 1
    cur_BW2 rd 1
    cur_BW3 rd 1
    delta_F1 rd 1
    delta_F2 rd 1
    delta_F3 rd 1
    ; Biquad filter state: x1,x2,y1,y2 for each of 3 formant filters + 1 fric filter
    f1_x1 rd 1
    f1_x2 rd 1
    f1_y1 rd 1
    f1_y2 rd 1
    f2_x1 rd 1
    f2_x2 rd 1
    f2_y1 rd 1
    f2_y2 rd 1
    f3_x1 rd 1
    f3_x2 rd 1
    f3_y1 rd 1
    f3_y2 rd 1
    fr_x1 rd 1
    fr_x2 rd 1
    fr_y1 rd 1
    fr_y2 rd 1
    ; Biquad coefficients (recomputed each sample as F glides)
    f1_b0 rd 1
    f1_a1 rd 1
    f1_a2 rd 1
    f2_b0 rd 1
    f2_a1 rd 1
    f2_a2 rd 1
    f3_b0 rd 1
    f3_a1 rd 1
    f3_a2 rd 1
    ; Glottal source state
    glot_phase rd 1
    glot_freq rd 1
    synth_time rd 1
    phoneme_type rd 1
    
    text_texture_id rd 1
    prompt_texture_id rd 1
    ppvBits rd 1
    prompt_ppvBits rd 1
    text_alpha rd 1
    last_prompt_mode rd 1
    cutscene_state rb 1
    selected_craft rb 1
    cutscene_timer rd 1
    cam_target_x rd 1
    cam_target_y rd 1
    cam_target_a rd 1
    cam_start_x rd 1
    cam_start_y rd 1
    cam_start_a rd 1
    prompt_craft_i rd 1
    door_open_f rd 1
    prev_space_enter rb 1

section '.data' data readable writeable
    className db 'AxiomAbyss',0
    windowName db 'Axiom Abyss',0
    msg MSG
    wc WNDCLASSEX

    hwnd dd ?
    hdc dd ?
    hrc dd ?

    freq dq ?
    t0 dq ?
    t1 dq ?
    time_float dd 0.0
    player_x dd 0.0
    player_y dd 0.0
    player_a dd 0.0
    player_speed dd 0.1
    player_rot_speed dd 0.05
    pulse_data dd 12 dup(0.0)
    pulse_index dd 0
    pulse_charge dd 0
    heartbeat_timer dd 0
    prev_space dd 0
    charge_float dd 0.0
    pulse_speed dd 0.2
    float_1_0 dd 1.0
    float_0_3 dd 0.3
    glow_energy dd 3000
    glow_energy_max_float dd 3000.0
    c_1_0_float dd 1.0
    c_pulse_speed dd 0.2
    float_30_0 dd 30.0
    float_3_0 dd 3.0
    glow_active_float dd 1.0
    prev_shift db 0
    glow_toggled db 1
    align 4
    
    pfd:
        dw 40, 1
        dd 37
        db 0, 32
        db 0,0,0,0,0,0,0,0,0,0,0,0,0
        db 24, 8, 0, 0, 0
        dd 0, 0, 0

    wfx:
        dw 1        ; WAVE_FORMAT_PCM
        dw 1        ; 1 channel
        dd 44100    ; 44100 Hz
        dd 88200    ; bytes per sec
        dw 2        ; block align
        dw 16       ; 16 bits
        dw 0        ; cbSize

    global_audio_idx dd 0
    hwaveout dd ?

    whdr1:
        dd audio_buffer1
        dd 16384
        dd 0
        dd 0
        dd 0
        dd 0
        dd 0
        dd 0

    whdr2:
        dd audio_buffer2
        dd 16384
        dd 0
        dd 0
        dd 0
        dd 0
        dd 0
        dd 0

    c_reverb_decay dd 0.45
    c_reverb_lpf_alpha dd 0.15
    reverb_lpf dd 0.0
        c_pad_f1 dd 0.00932
    c_pad_f2 dd 0.00938
    c_pad_f3 dd 0.01396
    c_pad_f4 dd 0.02216
    c_pad_lfo dd 0.00002
    c_pad_vol dd 0.25
    c_1_2 dd 1.2
c_scale dd 14000.0
    c_0_5 dd 0.5
    c_0_3 dd 0.3
    c_3_0 dd 3.0
    c_4_0 dd 4.0
    c_5_0 dd 5.0
    
    ; Foley Variables
    lcg_seed dd 123456789
    c_32768 dd 32768.0
    c_0_01 dd 0.01
    c_0_02 dd 0.02
    c_0_0 dd 0.0
    temp_int dd 0
    
    c_drone_freq1 dd 0.0085
    c_drone_freq2 dd 0.0170
    c_drone_vol dd 0.25
    c_ping_vol dd 0.4

    str_glCreateShader db 'glCreateShader',0
    str_glShaderSource db 'glShaderSource',0
    str_glCompileShader db 'glCompileShader',0
    str_glCreateProgram db 'glCreateProgram',0
    str_glAttachShader db 'glAttachShader',0
    str_glLinkProgram db 'glLinkProgram',0
    str_glUseProgram db 'glUseProgram',0
    str_glGetUniformLocation db 'glGetUniformLocation',0
    str_glUniform1f db 'glUniform1f',0
    str_glUniform1i db 'glUniform1i',0
    str_glActiveTexture db 'glActiveTexture',0
    str_glUniform1i_tex db 'glUniform1i',0
    str_glUniform2f db 'glUniform2f',0
    str_glUniform2fv db 'glUniform2fv',0
    str_glUniform3f db 'glUniform3f',0
    str_glUniform3fv db 'glUniform3fv',0
    str_time db 'time',0
    str_player_pos db 'player_pos',0
    str_pulses db 'pulses',0
    str_glow_active db 'glow_active',0
    str_res db 'res',0
    str_vine_glow db 'vine_glow',0
    str_charge db 'charge',0
    str_footprints db 'footprints',0
    str_head_bob db 'head_bob',0
    PT_VOWEL equ 0
    PT_FRIC  equ 1
    PT_PLOS  equ 2
    PT_NASAL equ 3
    PT_SILENCE equ 4

    PH_AA equ 0
    PH_EH equ 1
    PH_IY equ 2
    PH_S  equ 3
    PH_T  equ 4
    PH_M  equ 5
    PH_N  equ 6
    PH_AH equ 7
    PH_P  equ 8
    PH_D  equ 9
    PH_W  equ 10
    PH_L  equ 11
    PH_K  equ 12
    PH_UW equ 13
    PH_B  equ 14
    PH_IH equ 15
    PH_Z  equ 16
    PH_AY equ 17
    PH_SPACE equ 18

    ; Phoneme table: F1, F2, F3, BW1, BW2, BW3, Type(int), Duration(int)
    ; Each entry = 8 dwords = 32 bytes
    PhonemeTable:
    dd  730.0, 1090.0, 2440.0,  60.0,  90.0, 150.0, PT_VOWEL,  7000  ; AA  'ah'
    dd  530.0, 1840.0, 2480.0,  60.0,  90.0, 150.0, PT_VOWEL,  6000  ; EH  'eh'
    dd  270.0, 2290.0, 3010.0,  60.0,  90.0, 150.0, PT_VOWEL,  7000  ; IY  'ee'
    dd    0.0, 5500.0,    0.0,   0.0, 500.0,   0.0, PT_FRIC,   5000  ; S
    dd    0.0, 1400.0,    0.0,   0.0, 300.0,   0.0, PT_PLOS,   2200  ; T
    dd  280.0,  900.0, 2200.0,  60.0, 100.0, 150.0, PT_NASAL,  5000  ; M
    dd  280.0, 1700.0, 2600.0,  60.0, 100.0, 150.0, PT_NASAL,  5500  ; N
    dd  640.0, 1190.0, 2390.0,  60.0,  90.0, 150.0, PT_VOWEL,  6000  ; AH  'uh'
    dd    0.0,  800.0,    0.0,   0.0, 300.0,   0.0, PT_PLOS,   2200  ; P
    dd    0.0, 1700.0,    0.0,   0.0, 300.0,   0.0, PT_PLOS,   2200  ; D
    dd  290.0,  610.0, 2150.0,  60.0,  80.0, 150.0, PT_VOWEL,  4500  ; W
    dd  360.0,  970.0, 2820.0,  60.0,  80.0, 150.0, PT_VOWEL,  5000  ; L
    dd    0.0, 1500.0,    0.0,   0.0, 400.0,   0.0, PT_PLOS,   1800  ; K
    dd  300.0,  870.0, 2240.0,  60.0,  80.0, 150.0, PT_VOWEL,  7000  ; UW  'oo'
    dd    0.0,  700.0,    0.0,   0.0, 300.0,   0.0, PT_PLOS,   1800  ; B
    dd  390.0, 1990.0, 2550.0,  60.0,  90.0, 150.0, PT_VOWEL,  5500  ; IH  'ih'
    dd    0.0, 3800.0,    0.0,   0.0, 400.0,   0.0, PT_FRIC,   4500  ; Z
    dd  660.0, 1720.0, 2410.0,  60.0,  90.0, 150.0, PT_VOWEL,  8000  ; AY  'eye'
    dd    0.0,    0.0,    0.0,   0.0,   0.0,   0.0, PT_SILENCE, 6000  ; SPACE

    msg_EnemySpotted db PH_W, PH_AH, PH_L, PH_K, PH_AH, PH_M, PH_SPACE, PH_T, PH_UW, PH_SPACE, PH_AA, PH_K, PH_S, PH_IY, PH_AH, PH_M, PH_SPACE, PH_AH, PH_B, PH_IH, PH_S, PH_SPACE, PH_S, PH_IH, PH_S, PH_T, PH_EH, PH_M, PH_SPACE, PH_IH, PH_Z, PH_SPACE, PH_AA, PH_N, PH_L, PH_AY, PH_N, 0xFF

    c_2pi_over_44100 dd 0.000142475
    c_inv_44100 dd 0.00002267574
    c_twopi dd 6.2831853
    c_pi_over_44100 dd 0.0000712375
    c_voiced_amp dd 12000.0
    c_noise_amp dd 6000.0
    c_glot_f dd 0.003061224
    c_glot_freq_const dd 0.003061224
    head_bob_loc dd ?
    footprints_loc dd ?
    footprints dd 24 dup(0.0)
    footprint_idx dd 0
    last_foot_x dd 0.0
    last_foot_y dd 0.0
    c_foot_step_sq dd 0.64
    c_foot_decay dd 0.992
    c_50005_0 dd 50005.0
    c_10_0 dd 10.0
    c_2_4 dd 2.4
    temp_chk_x dd 0.0
    temp_chk_y dd 0.0
    
    ; Collision AABBs (xmin, xmax, ymin, ymax)
    c_z1_xmin dd -1.5
    c_z1_xmax dd 1.5
    c_z1_ymin dd -10.0
    c_z1_ymax dd 21.0

    ; Craft collision boxes (game x/y coords, craft at y=82)
    craft1_xmin dd -13.2
    craft1_xmax dd -10.8
    craft1_ymin dd 79.4
    craft1_ymax dd 84.6
    craft2_xmin dd -9.3
    craft2_xmax dd -6.7
    craft2_ymin dd 80.0
    craft2_ymax dd 84.0
    craft3_xmin dd -5.1
    craft3_xmax dd -2.9
    craft3_ymin dd 79.6
    craft3_ymax dd 84.4
    craft4_xmin dd -1.2
    craft4_xmax dd 1.2
    craft4_ymin dd 79.4
    craft4_ymax dd 84.6
    craft5_xmin dd 2.7
    craft5_xmax dd 5.3
    craft5_ymin dd 80.0
    craft5_ymax dd 84.0
    craft6_xmin dd 6.8
    craft6_xmax dd 9.2
    craft6_ymin dd 79.8
    craft6_ymax dd 84.2
    craft7_xmin dd 10.9
    craft7_xmax dd 13.1
    craft7_ymin dd 79.8
    craft7_ymax dd 84.2
    
    str_Consolas db 'Consolas',0
    str_EnemySpottedTxt db 'WELCOME TO AXIOM ABYSS. SYSTEM IS ONLINE.',0
    str_prompt_enter db 'PRESS SPACE TO ENTER COCKPIT',0
    str_prompt_launch db 'PRESS SPACE TO OPEN LAUNCH BAY',0
    str_prompt_ignite db 'PRESS SPACE TO IGNITE ENGINES',0
    str_text_tex db 'text_tex',0
    str_prompt_tex db 'prompt_tex',0
    str_text_alpha db 'text_alpha',0
    str_cutscene db 'cutscene',0
    str_door_open db 'door_open',0
    str_prompt_craft db 'prompt_craft',0

    text_alpha_loc dd 0
    prompt_tex_loc dd 0
    cutscene_loc dd 0
    prompt_str_ptr dd str_prompt_enter
    door_open_loc dd 0
    prompt_craft_loc dd 0
    
    c_alpha_fade dd 0.005
    c_1_0 dd 1.0
    c_cutscene_speed dd 0.008
    c_door_speed dd 0.004
    ; Proximity check constants
    c_prox_x dd 1.8
    c_craft_ymin dd 79.0
    c_craft_ymax dd 82.0
    c_pi dd 3.14159265
    c_angle_tol dd 0.6
    ; Per-craft x positions for proximity and seat targets
    c_seat_x1 dd -12.0
    c_seat_x2 dd -8.0
    c_seat_x3 dd -4.0
    c_seat_x4 dd 0.0
    c_seat_x5 dd 4.0
    c_seat_x6 dd 8.0
    c_seat_x7 dd 12.0
    ; Cockpit seat positions for each craft (x, y, angle facing -z = pi)
    ; angle pi = 3.14159 faces back down the hall
    seat_x dd -12.0, -8.0, -4.0, 0.0, 4.0, 8.0, 12.0
    seat_y dd 82.8, 82.8, 82.8, 82.8, 82.8, 82.8, 82.8
    seat_a dd 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0
    
    dib_info:
    .biSize dd 40
    .biWidth dd 512
    .biHeight dd 128
    .biPlanes dw 1
    .biBitCount dw 32
    .biCompression dd 0
    .biSizeImage dd 0
    .biXPelsPerMeter dd 0
    .biYPelsPerMeter dd 0
    .biClrUsed dd 0
    .biClrImportant dd 0
    
    c_x1_xmin dd -16.0
    c_x1_xmax dd 16.0
    c_x1_ymin dd 18.5
    c_x1_ymax dd 21.5
    
    c_room_xmin dd 9.0
    c_room_xmax dd 21.0
    c_room_ymin dd 16.0
    c_room_ymax dd 24.0
    
    c_z2_xmin dd -16.5
    c_z2_xmax dd -13.5
    c_z2_ymin dd 19.0
    c_z2_ymax dd 40.0
    
    sub_env dd 0.0
    c_sub_decay dd 0.985
    c_sub_vol dd 0.7
    head_bob dd 0.0
    c_bob_step dd 0.15
    head_bob_height dd 0.0
    screen_w dd 0
    screen_h dd 0
    screen_wf dd 0.0
    screen_hf dd 0.0
    vine_glow dd 0.0
    c_vine_decay dd 0.99
    str_opengl32 db 'opengl32.dll',0

    glCreateShader dd ?
    glShaderSource dd ?
    glCompileShader dd ?
    glCreateProgram dd ?
    glAttachShader dd ?
    glLinkProgram dd ?
    glUseProgram dd ?
    glGetUniformLocation dd ?
    glUniform2f dd ?
    glUniform2fv dd ?
    glUniform3f dd ?
    glUniform3fv dd ?
    glUniform1f dd ?
    glUniform1i dd ?
    glActiveTexture dd ?

    time_loc dd ?
    player_pos_loc dd ?
    pulses_loc dd ?
    glow_active_loc dd ?
    res_loc dd ?
    vine_glow_loc dd ?
    charge_loc dd ?
    program_id dd ?

    fragmentShaderSource db \
        '#version 330',10,\
        'uniform float time;',10,\
        'uniform vec3 player_pos;',10,\
        'uniform float glow_active;',10,\
        'uniform vec3 pulses[4];',10,\
        'uniform vec2 res;',10,\
        'uniform float vine_glow;',10,\
        'uniform float charge;',10,\
        'uniform vec3 footprints[8];',10,\
        'uniform float head_bob;',10,\
        'uniform sampler2D text_tex;',10,\
        'uniform float text_alpha;',10,\
        'uniform float cutscene;',10,\
        'uniform float door_open;',10,\
        'uniform int prompt_craft;',10,\
        'uniform sampler2D prompt_tex;',10,\
        'out vec4 fragColor;',10,\
        'float sdBox(vec3 p, vec3 b) {',10,\
        '  vec3 q = abs(p) - b;',10,\
        '  return length(max(q, 0.0)) + min(max(q.x, max(q.y, q.z)), 0.0);',10,\
        '}',10,\
        'float sdCapsule(vec3 p, vec3 a, vec3 b, float r) {',10,\
        '  vec3 pa = p - a, ba = b - a;',10,\
        '  float h = clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0);',10,\
        '  return length(pa - ba * h) - r;',10,\
        '}',10,\
        'float env_maze(vec3 p) {',10,\
        '  float main_hall = max(abs(p.x) - 5.0, abs(p.z - 30.0) - 35.0);',10,\
        '  float room2 = max(abs(p.x + 10.0) - 10.0, abs(p.z - 25.0) - 10.0);',10,\
        '  float room3 = max(abs(p.x - 12.5) - 12.5, abs(p.z - 45.0) - 15.0);',10,\
        '  float atrium_base = max(abs(p.x) - 15.0, abs(p.z - 77.5) - 17.5);',10,\
        '  // When door opens, punch a hole through the z=95 back wall',10,\
        '  float atrium = atrium_base;',10,\
        '  if(door_open > 0.01) {',10,\
        '    float gap_x = abs(p.x) - 14.5;',10,\
        '    float gap_z = abs(p.z - 95.0) - 0.6;',10,\
        '    float open_gap = max(gap_x, gap_z);',10,\
        '    atrium = min(atrium_base, open_gap);',10,\
        '  }',10,\
        '  // Sliding door panels — solid boxes that retract sideways',10,\
        '  float slide = door_open * 16.0;',10,\
        '  vec3 lp = p - vec3(-7.5 - slide, 0.2, 95.0);',10,\
        '  vec3 rp = p - vec3( 7.5 + slide, 0.2, 95.0);',10,\
        '  float panel_l = sdBox(lp, vec3(7.5, 1.8, 0.3));',10,\
        '  float panel_r = sdBox(rp, vec3(7.5, 1.8, 0.3));',10,\
        '  float wall_panels = min(panel_l, panel_r);',10,\
        '  atrium = min(atrium, wall_panels);',10,\
        '  float hollow = min(main_hall, min(room2, min(room3, atrium)));',10,\
        '  float wall_d = hollow;',10,\
        '  float ceil_d = p.y - 1.6;',10,\
        '  float floor_d = -p.y - 1.2;',10,\
        '  float chamfer_top = wall_d + p.y - 0.6;',10,\
        '  float chamfer_bot = wall_d - p.y - 0.6;',10,\
        '  return max(max(floor_d, ceil_d), max(wall_d, max(chamfer_top, chamfer_bot)));',10,\
        '}',10,\
        'float hash(vec3 p) {',10,\
        '  return fract(sin(dot(p, vec3(12.9898, 78.233, 45.164))) * 43758.5453);',10,\
        '}',10,\
        'float no(vec3 p) {',10,\
        '  return sin(p.x*2.0+sin(p.y*4.0))+sin(p.y*2.0+sin(p.z*4.0))+sin(p.z*2.0+sin(p.x*4.0));',10,\
        '}',10,\
        'float oct(vec2 q, float l_axis) {',10,\
        '  float floor_d = -q.y - 1.2;',10,\
        '  float ceil_d = q.y - 1.6;',10,\
        '  float wall_d = abs(q.x) - 1.8;',10,\
        '  float chamfer_top = (abs(q.x) + q.y) - 2.4;',10,\
        '  float chamfer_bot = (abs(q.x) - q.y) - 2.4;',10,\
        '  float ceil_wall = max(ceil_d, max(wall_d, max(chamfer_top, chamfer_bot)));',10,\
        '  float d = max(floor_d, ceil_wall);',10,\
        '  float panel_z = abs(mod(l_axis, 2.5) - 1.25);',10,\
        '  if(q.y > 1.5 && abs(q.x) < 0.5 && panel_z < 0.6) {',10,\
        '    d -= 0.08;',10,\
        '  }',10,\
        '  return d;',10,\
        '}',10,\
        '// Rotate p around Y axis by angle, returns q with q.xz rotated',10,\
        'vec3 rotY(vec3 p, float a) {',10,\
        '  float c=cos(a),s=sin(a);',10,\
        '  return vec3(c*p.x+s*p.z, p.y, -s*p.x+c*p.z);',10,\
        '}',10,\
        '// Craft 1 (x=-12): Classic delta-wing single-seater, long needle nose',10,\
        'float craft1(vec3 p) {',10,\
        '  vec3 q = rotY(p - vec3(-12.0,-0.7,82.0), 0.0);',10,\
        '  float f = sdCapsule(q, vec3(0.0,0.0,-2.2), vec3(0.0,0.0,1.4), 0.3);',10,\
        '  f = min(f, sdCapsule(q, vec3(0.0,0.0,1.4), vec3(0.0,0.0,2.4), 0.12));',10,\
        '  vec3 wl = q-vec3(-0.3,-0.08,-0.2); wl.xz=mat2(0.94,0.34,-0.34,0.94)*wl.xz;',10,\
        '  float wings = min(sdBox(wl,vec3(0.75,0.025,0.45)), sdBox(q-vec3(0.3,-0.08,-0.2),vec3(0.75,0.025,0.45)));',10,\
        '  float eng = min(sdCapsule(q-vec3(-0.35,-0.1,-0.6),vec3(0,0,0),vec3(0,0,-0.9),0.1),',10,\
        '                  sdCapsule(q-vec3( 0.35,-0.1,-0.6),vec3(0,0,0),vec3(0,0,-0.9),0.1));',10,\
        '  float struts = min(min(sdCapsule(q-vec3(-0.2,-0.38, 0.9),vec3(0,0,0),vec3(0,-0.28,0),0.025),',10,\
        '                         sdCapsule(q-vec3( 0.2,-0.38, 0.9),vec3(0,0,0),vec3(0,-0.28,0),0.025)),',10,\
        '                    min(sdCapsule(q-vec3(-0.3,-0.38,-1.4),vec3(0,0,0),vec3(0,-0.28,0),0.025),',10,\
        '                         sdCapsule(q-vec3( 0.3,-0.38,-1.4),vec3(0,0,0),vec3(0,-0.28,0),0.025)));',10,\
        '  float body = min(min(f,wings),min(eng,struts));',10,\
        '  float cpit = sdBox(q-vec3(0.0,0.18,0.9),vec3(0.35,0.28,1.2))-0.06;',10,\
        '  return max(body,-cpit);',10,\
        '}',10,\
        '// Craft 2 (x=-8): Stocky twin-boom design, wide flat body',10,\
        'float craft2(vec3 p) {',10,\
        '  vec3 q = rotY(p - vec3(-8.0,-0.7,82.0), 0.0);',10,\
        '  float hull = sdBox(q-vec3(0.0,0.0,0.0),vec3(0.45,0.18,1.6))-0.1;',10,\
        '  float nose = sdCapsule(q,vec3(0.0,0.0,1.6),vec3(0.0,0.05,2.2),0.18);',10,\
        '  float bl = sdCapsule(q-vec3(-0.6,0.0,0.0),vec3(0,0,-1.7),vec3(0,0,1.1),0.09);',10,\
        '  float br = sdCapsule(q-vec3( 0.6,0.0,0.0),vec3(0,0,-1.7),vec3(0,0,1.1),0.09);',10,\
        '  float wings = min(sdBox(q-vec3(0.0,-0.05,0.2),vec3(1.1,0.02,0.5)),',10,\
        '                    sdBox(q-vec3(0.0,-0.05,-0.8),vec3(0.7,0.02,0.25)));',10,\
        '  float struts = min(min(sdCapsule(q-vec3(-0.35,-0.36, 1.2),vec3(0,0,0),vec3(0,-0.28,0),0.025),',10,\
        '                          sdCapsule(q-vec3( 0.35,-0.36, 1.2),vec3(0,0,0),vec3(0,-0.28,0),0.025)),',10,\
        '                     min(sdCapsule(q-vec3(-0.4,-0.36,-1.3),vec3(0,0,0),vec3(0,-0.28,0),0.025),',10,\
        '                          sdCapsule(q-vec3( 0.4,-0.36,-1.3),vec3(0,0,0),vec3(0,-0.28,0),0.025)));',10,\
        '  float body = min(min(hull,nose),min(min(bl,br),min(wings,struts)));',10,\
        '  float cpit = sdBox(q-vec3(0.0,0.16,0.9),vec3(0.4,0.25,1.3))-0.06;',10,\
        '  return max(body,-cpit);',10,\
        '}',10,\
        '// Craft 3 (x=-4): Teardrop pod racer, single central engine nacelle',10,\
        'float craft3(vec3 p) {',10,\
        '  vec3 q = rotY(p - vec3(-4.0,-0.7,82.0), 0.0);',10,\
        '  float pod = sdCapsule(q,vec3(0.0,0.0,-1.5),vec3(0.0,0.06,1.2),0.38);',10,\
        '  float nose = sdCapsule(q,vec3(0.0,0.06,1.2),vec3(0.0,0.02,2.0),0.15);',10,\
        '  float eng = sdCapsule(q-vec3(0.0,-0.22,-0.4),vec3(0,0,-0.9),vec3(0,0,0.3),0.13);',10,\
        '  float fin_t = sdBox(q-vec3(0.0,0.32,-0.5),vec3(0.02,0.28,0.55))-0.02;',10,\
        '  float fin_l = sdBox(q-vec3(-0.4,-0.08,-0.3),vec3(0.5,0.02,0.35))-0.02;',10,\
        '  float fin_r = sdBox(q-vec3( 0.4,-0.08,-0.3),vec3(0.5,0.02,0.35))-0.02;',10,\
        '  float struts = min(min(sdCapsule(q-vec3(-0.15,-0.42, 1.0),vec3(0,0,0),vec3(0,-0.24,0),0.025),',10,\
        '                          sdCapsule(q-vec3( 0.15,-0.42, 1.0),vec3(0,0,0),vec3(0,-0.24,0),0.025)),',10,\
        '                     min(sdCapsule(q-vec3(-0.25,-0.42,-1.1),vec3(0,0,0),vec3(0,-0.24,0),0.025),',10,\
        '                          sdCapsule(q-vec3( 0.25,-0.42,-1.1),vec3(0,0,0),vec3(0,-0.24,0),0.025)));',10,\
        '  float body = min(min(pod,nose),min(min(eng,fin_t),min(fin_l,min(fin_r,struts))));',10,\
        '  float cpit = sdBox(q-vec3(0.0,0.28,0.8),vec3(0.32,0.3,1.2))-0.06;',10,\
        '  return max(body,-cpit);',10,\
        '}',10,\
        '// Craft 4 (x=0): Swept canard fighter, front fins + swept wings',10,\
        'float craft4(vec3 p) {',10,\
        '  vec3 q = rotY(p - vec3(0.0,-0.7,82.0), 0.0);',10,\
        '  float f = sdCapsule(q,vec3(0.0,0.0,-1.9),vec3(0.0,0.0,1.6),0.28);',10,\
        '  f = min(f,sdCapsule(q,vec3(0.0,0.0,1.6),vec3(0.0,0.0,2.5),0.1));',10,\
        '  float canard_l = sdBox(q-vec3(-0.25,-0.05,1.5),vec3(0.35,0.02,0.18));',10,\
        '  float canard_r = sdBox(q-vec3( 0.25,-0.05,1.5),vec3(0.35,0.02,0.18));',10,\
        '  vec3 swl = q-vec3(-0.28,-0.06,-0.3);',10,\
        '  swl.xz = mat2(0.87,0.5,-0.5,0.87)*swl.xz;',10,\
        '  float wings = min(sdBox(swl,vec3(0.72,0.02,0.32)),',10,\
        '                    sdBox((q-vec3(0.28,-0.06,-0.3))*vec3(-1,1,1),vec3(0.72,0.02,0.32)));',10,\
        '  float eng = min(sdCapsule(q-vec3(-0.38,-0.12,-0.5),vec3(0,0,0),vec3(0,0,-1.0),0.11),',10,\
        '                  sdCapsule(q-vec3( 0.38,-0.12,-0.5),vec3(0,0,0),vec3(0,0,-1.0),0.11));',10,\
        '  float struts = min(min(sdCapsule(q-vec3(-0.18,-0.36,1.1),vec3(0,0,0),vec3(0,-0.28,0),0.025),',10,\
        '                          sdCapsule(q-vec3( 0.18,-0.36,1.1),vec3(0,0,0),vec3(0,-0.28,0),0.025)),',10,\
        '                     min(sdCapsule(q-vec3(-0.32,-0.36,-1.5),vec3(0,0,0),vec3(0,-0.28,0),0.025),',10,\
        '                          sdCapsule(q-vec3( 0.32,-0.36,-1.5),vec3(0,0,0),vec3(0,-0.28,0),0.025)));',10,\
        '  float body = min(min(f,min(canard_l,canard_r)),min(wings,min(eng,struts)));',10,\
        '  float cpit = sdBox(q-vec3(0.0,0.18,1.0),vec3(0.32,0.28,1.3))-0.06;',10,\
        '  return max(body,-cpit);',10,\
        '}',10,\
        '// Craft 5 (x=4): Catamaran hull, two parallel fuselages',10,\
        'float craft5(vec3 p) {',10,\
        '  vec3 q = rotY(p - vec3(4.0,-0.7,82.0), 0.0);',10,\
        '  float hl = sdCapsule(q-vec3(-0.42,0.0,0.0),vec3(0,0,-1.8),vec3(0,0,1.6),0.2);',10,\
        '  float hr = sdCapsule(q-vec3( 0.42,0.0,0.0),vec3(0,0,-1.8),vec3(0,0,1.6),0.2);',10,\
        '  float nl = sdCapsule(q-vec3(-0.42,0.0,0.0),vec3(0,0,1.6),vec3(0,0,2.3),0.1);',10,\
        '  float nr = sdCapsule(q-vec3( 0.42,0.0,0.0),vec3(0,0,1.6),vec3(0,0,2.3),0.1);',10,\
        '  float bridge_f = sdBox(q-vec3(0.0,0.05,0.8),vec3(0.42,0.12,0.35))-0.06;',10,\
        '  float bridge_r = sdBox(q-vec3(0.0,0.0,-0.6),vec3(0.42,0.1,0.25))-0.05;',10,\
        '  float wings = sdBox(q-vec3(0.0,-0.06,0.1),vec3(1.1,0.02,0.6));',10,\
        '  float struts = min(min(sdCapsule(q-vec3(-0.2,-0.38,1.3),vec3(0,0,0),vec3(0,-0.28,0),0.025),',10,\
        '                          sdCapsule(q-vec3( 0.2,-0.38,1.3),vec3(0,0,0),vec3(0,-0.28,0),0.025)),',10,\
        '                     min(sdCapsule(q-vec3(-0.5,-0.38,-1.4),vec3(0,0,0),vec3(0,-0.28,0),0.025),',10,\
        '                          sdCapsule(q-vec3( 0.5,-0.38,-1.4),vec3(0,0,0),vec3(0,-0.28,0),0.025)));',10,\
        '  float body = min(min(hl,hr),min(min(nl,nr),min(min(bridge_f,bridge_r),min(wings,struts))));',10,\
        '  float cpit = sdBox(q-vec3(0.0,0.18,1.2),vec3(0.42,0.25,1.4))-0.06;',10,\
        '  return max(body,-cpit);',10,\
        '}',10,\
        '// Craft 6 (x=8): Wedge slab body, top-mounted engine, tail fins',10,\
        'float craft6(vec3 p) {',10,\
        '  vec3 q = rotY(p - vec3(8.0,-0.7,82.0), 0.0);',10,\
        '  float slab = sdBox(q-vec3(0.0,0.0,-0.2),vec3(0.32,0.16,1.7))-0.08;',10,\
        '  float nose = sdCapsule(q,vec3(0.0,0.06,1.5),vec3(0.0,0.04,2.4),0.14);',10,\
        '  float eng = sdCapsule(q-vec3(0.0,0.28,-0.3),vec3(0,0,-1.0),vec3(0,0,0.4),0.15);',10,\
        '  float fin_l = sdBox(q-vec3(-0.32,-0.04,-0.8),vec3(0.02,0.26,0.5));',10,\
        '  float fin_r = sdBox(q-vec3( 0.32,-0.04,-0.8),vec3(0.02,0.26,0.5));',10,\
        '  float wings = sdBox(q-vec3(0.0,-0.1,0.3),vec3(1.05,0.025,0.55));',10,\
        '  float struts = min(min(sdCapsule(q-vec3(-0.22,-0.34,1.2),vec3(0,0,0),vec3(0,-0.3,0),0.025),',10,\
        '                          sdCapsule(q-vec3( 0.22,-0.34,1.2),vec3(0,0,0),vec3(0,-0.3,0),0.025)),',10,\
        '                     min(sdCapsule(q-vec3(-0.28,-0.34,-1.5),vec3(0,0,0),vec3(0,-0.3,0),0.025),',10,\
        '                          sdCapsule(q-vec3( 0.28,-0.34,-1.5),vec3(0,0,0),vec3(0,-0.3,0),0.025)));',10,\
        '  float body = min(min(slab,nose),min(min(eng,fin_l),min(fin_r,min(wings,struts))));',10,\
        '  float cpit = sdBox(q-vec3(0.0,0.17,0.9),vec3(0.35,0.28,1.25))-0.06;',10,\
        '  return max(body,-cpit);',10,\
        '}',10,\
        '// Craft 7 (x=12): Needle fuselage, ring engine, splayed outriggers',10,\
        'float craft7(vec3 p) {',10,\
        '  vec3 q = rotY(p - vec3(12.0,-0.7,82.0), 0.0);',10,\
        '  float spine = sdCapsule(q,vec3(0.0,0.0,-2.0),vec3(0.0,0.0,2.6),0.18);',10,\
        '  float mid = sdCapsule(q,vec3(0.0,0.0,-0.8),vec3(0.0,0.0,0.5),0.32);',10,\
        '  float ring = length(vec2(length(q.xz)-0.0,q.y+0.08))-0.09;',10,\
        '  float rg = sdBox(q-vec3(0.0,0.0,-1.5),vec3(0.45,0.04,0.04));',10,\
        '  float out_l = sdCapsule(q-vec3(-0.55,-0.05,0.0),vec3(0,0,-0.9),vec3(0,0,0.4),0.07);',10,\
        '  float out_r = sdCapsule(q-vec3( 0.55,-0.05,0.0),vec3(0,0,-0.9),vec3(0,0,0.4),0.07);',10,\
        '  float struts = min(min(sdCapsule(q-vec3(-0.12,-0.38,1.0),vec3(0,0,0),vec3(0,-0.28,0),0.025),',10,\
        '                          sdCapsule(q-vec3( 0.12,-0.38,1.0),vec3(0,0,0),vec3(0,-0.28,0),0.025)),',10,\
        '                     min(sdCapsule(q-vec3(-0.55,-0.38,-0.6),vec3(0,0,0),vec3(0,-0.28,0),0.025),',10,\
        '                          sdCapsule(q-vec3( 0.55,-0.38,-0.6),vec3(0,0,0),vec3(0,-0.28,0),0.025)));',10,\
        '  float body = min(min(spine,mid),min(min(ring,rg),min(min(out_l,out_r),struts)));',10,\
        '  float cpit = sdBox(q-vec3(0.0,0.22,0.7),vec3(0.3,0.3,1.2))-0.06;',10,\
        '  return max(body,-cpit);',10,\
        '}',10,\
        'float allCraft(vec3 p) {',10,\
        '  return min(min(min(craft1(p),craft2(p)),min(craft3(p),craft4(p))),',10,\
        '             min(min(craft5(p),craft6(p)),craft7(p)));',10,\
        '}',10,\
        '// Warning light housings — 3 on each sliding door panel',10,\
        'float warnLights(vec3 p) {',10,\
        '  float d = 1e9;',10,\
        '  float slide = door_open * 15.0;',10,\
        '  for(int i = 0; i < 3; i++) {',10,\
        '    float lx = -3.5 - float(i) * 3.5 - slide;',10,\
        '    float rx =  3.5 + float(i) * 3.5 + slide;',10,\
        '    d = min(d, length(p - vec3(lx, 0.85, 94.6)) - 0.18);',10,\
        '    d = min(d, length(p - vec3(rx, 0.85, 94.6)) - 0.18);',10,\
        '  }',10,\
        '  return d;',10,\
        '}',10,\
        'float map(vec3 p) {',10,\
        '  float env = -env_maze(p) * 0.6;',10,\
        '  float craft = allCraft(p);',10,\
        '  float lights = warnLights(p);',10,\
        '  return min(min(env, craft), lights);',10,\
        '}',10,\
        'void main() {',10,\
        '  vec2 uv = (gl_FragCoord.xy - res * 0.5) / res.y;',10,\
        '  vec3 ro = vec3(player_pos.x, -0.2 + head_bob, player_pos.y);',10,\
        '  vec3 rd = normalize(vec3(uv, 1.0));',10,\
        '  float a = player_pos.z;',10,\
        '  mat2 rot = mat2(cos(a), sin(a), -sin(a), cos(a));',10,\
        '  rd.xz *= rot;',10,\
        '  float t = 0.0;',10,\
        '  for(int i = 0; i < 128; i++) {',10,\
        '    vec3 p = ro + rd * t;',10,\
        '    float d = map(p);',10,\
        '    if(d < 0.001 || t > 120.0) break;',10,\
        '    t += d;',10,\
        '  }',10,\
        '  vec3 col = vec3(0.0);',10,\
        '  if(t > 120.0) {',10,\
        '    if(door_open > 0.01 && rd.z > 0.0) {',10,\
        '      // Space backdrop visible through open door',10,\
        '      float star_d = length(fract(rd.xyz * vec3(127.1, 311.7, 74.3)) - 0.5);',10,\
        '      float stars = pow(max(0.0, 1.0 - star_d * 18.0), 3.0);',10,\
        '      float neb = sin(rd.x * 8.0 + time * 0.1) * sin(rd.y * 6.0 + time * 0.07);',10,\
        '      vec3 nebula = vec3(0.06, 0.02, 0.18) * max(0.0, neb);',10,\
        '      col = vec3(stars * 0.9) + nebula + vec3(0.01, 0.02, 0.05);',10,\
        '      col *= door_open;',10,\
        '    } else {',10,\
        '      col = vec3(0.02, 0.04, 0.07);',10,\
        '    }',10,\
        '  } else {',10,\
        '    vec3 p = ro + rd * t;',10,\
        '    vec2 e = vec2(0.02, 0.0);',10,\
        '    vec3 n = normalize(vec3(map(p + e.xyy) - map(p - e.xyy), map(p + e.yxy) - map(p - e.yxy), map(p + e.yyx) - map(p - e.yyx)));',10,\
        '    float dist_to_player = length(p - ro);',10,\
        '    vec3 albedo = vec3(0.9);',10,\
        '    vec3 emissive = vec3(0.0);',10,\
        '    float ref_mask = 0.1;',10,\
        '    float craft_d = allCraft(p);',10,\
        '    bool on_craft = craft_d < 0.05;',10,\
        '    bool on_light = warnLights(p) < 0.05;',10,\
        '    if(on_craft) {',10,\
        '      albedo = vec3(0.88, 0.9, 0.92);',10,\
        '      ref_mask = 0.35;',10,\
        '      float nearest_x = round(p.x / 4.0) * 4.0;',10,\
        '      nearest_x = clamp(nearest_x, -12.0, 12.0);',10,\
        '      int craft_id = int(round((nearest_x + 12.0) / 4.0));',10,\
        '      vec3 qc = p - vec3(nearest_x, -0.7, 82.0);',10,\
        '      // Base: white-grey hull',10,\
        '      albedo = vec3(0.88, 0.90, 0.92);',10,\
        '      ref_mask = 0.3;',10,\
        '      // --- Livery per craft ---',10,\
        '      if(craft_id == 0) {',10,\
        '        // Craft 1: scarlet delta racer - red spine stripe + white flanks',10,\
        '        if(abs(qc.x) < 0.08) { albedo = vec3(0.85,0.06,0.06); }',10,\
        '        float stripe1 = abs(qc.z - 1.0);',10,\
        '        if(stripe1 < 0.06 && abs(qc.x) < 0.5) { albedo = vec3(0.85,0.06,0.06); }',10,\
        '        if(abs(qc.x) > 0.55 && abs(qc.y) < 0.06) { albedo = vec3(0.85,0.06,0.06); }',10,\
        '      } else if(craft_id == 1) {',10,\
        '        // Craft 2: cobalt blue twin-boom - blue hull, white nose band',10,\
        '        if(qc.z > 1.2) { albedo = vec3(0.88,0.90,0.92); }',10,\
        '        else if(abs(qc.z - 1.1) < 0.12) { albedo = vec3(0.92,0.92,0.92); }',10,\
        '        else { albedo = vec3(0.08, 0.18, 0.72); ref_mask = 0.4; }',10,\
        '        float boom_d = min(length(qc.xz - vec2(-0.6,0.0)), length(qc.xz - vec2(0.6,0.0)));',10,\
        '        if(boom_d < 0.12) { albedo = vec3(0.92,0.14,0.08); }',10,\
        '      } else if(craft_id == 2) {',10,\
        '        // Craft 3: emerald pod - deep green body, gold nose ring',10,\
        '        albedo = vec3(0.04, 0.42, 0.18); ref_mask = 0.35;',10,\
        '        float nose_ring = abs(length(qc.xz) - 0.12);',10,\
        '        if(nose_ring < 0.04 && qc.z > 1.5) { albedo = vec3(0.8, 0.65, 0.1); }',10,\
        '        float chev = abs(abs(qc.x) + abs(qc.z + 0.5) - 0.7);',10,\
        '        if(chev < 0.04 && qc.y > -0.1) { albedo = vec3(0.9, 0.88, 0.3); }',10,\
        '      } else if(craft_id == 3) {',10,\
        '        // Craft 4: stealth black canard - black with cyan accent lines',10,\
        '        albedo = vec3(0.08, 0.09, 0.1); ref_mask = 0.5;',10,\
        '        if(abs(qc.y - 0.0) < 0.025 && abs(qc.x) > 0.15) { albedo = vec3(0.1, 0.9, 0.85); ref_mask = 0.2; }',10,\
        '        float ac = abs(mod(qc.z + 10.0, 0.6) - 0.3);',10,\
        '        if(ac < 0.02 && abs(qc.x) < 0.22) { albedo = vec3(0.1, 0.9, 0.85); }',10,\
        '      } else if(craft_id == 4) {',10,\
        '        // Craft 5: catamaran orange - bright orange hulls, white bridge',10,\
        '        float in_hull = min(length(qc.xz - vec2(-0.42,0.0)), length(qc.xz - vec2(0.42,0.0)));',10,\
        '        if(in_hull < 0.22) { albedo = vec3(0.9, 0.42, 0.04); ref_mask = 0.25; }',10,\
        '        else { albedo = vec3(0.88,0.90,0.92); }',10,\
        '        if(abs(qc.z - 1.8) < 0.08) { albedo = vec3(0.9,0.9,0.1); }',10,\
        '      } else if(craft_id == 5) {',10,\
        '        // Craft 6: silver-purple wedge - metallic purple panels',10,\
        '        albedo = vec3(0.38, 0.12, 0.55); ref_mask = 0.5;',10,\
        '        if(abs(qc.x) < 0.34 && qc.y > 0.1) { albedo = vec3(0.72,0.72,0.76); }',10,\
        '        float pw = abs(mod(qc.z + 10.0, 0.5) - 0.25);',10,\
        '        if(pw < 0.018) { albedo = vec3(0.9, 0.85, 1.0); }',10,\
        '      } else {',10,\
        '        // Craft 7: ghost white needle - pure white with ice blue rings',10,\
        '        albedo = vec3(0.95, 0.96, 0.98); ref_mask = 0.45;',10,\
        '        float rng = abs(length(vec2(qc.x, qc.z)) - 0.44);',10,\
        '        if(rng < 0.05 && abs(qc.y) < 0.12) { albedo = vec3(0.4, 0.8, 1.0); emissive = vec3(0.2,0.5,0.8)*0.6; }',10,\
        '        if(abs(qc.x) < 0.08 && abs(qc.y) < 0.06) { albedo = vec3(0.4, 0.8, 1.0); }',10,\
        '      }',10,\
        '      // Shared: engine glow',10,\
        '      float d_eng = min(length(qc-vec3(-0.38,-0.1,-1.5)), length(qc-vec3(0.38,-0.1,-1.5)));',10,\
        '      d_eng = min(d_eng, min(length(qc-vec3(0.0,-0.22,-1.4)), length(qc-vec3(0.0,0.28,-1.3))));',10,\
        '      if(d_eng < 0.14) { emissive = vec3(0.3,0.6,1.0)*2.0; albedo = vec3(0.04,0.07,0.14); }',10,\
        '      // Shared: cockpit glass',10,\
        '      if(qc.y > 0.12 && length(qc-vec3(0.0,0.2,0.5)) < 0.52) {',10,\
        '        albedo = vec3(0.04, 0.1, 0.16);',10,\
        '        emissive = vec3(0.05, 0.45, 0.3) * 0.7;',10,\
        '        ref_mask = 0.55;',10,\
        '      }',10,\
        '    }',10,\
        '    float d_tz = abs(p.x);',10,\
        '    float d_tz2 = abs(p.x + 15.0);',10,\
        '    float d_tx = abs(p.z - 20.0);',10,\
        '    float d_room = max(abs(p.x - 15.0), abs(p.z - 20.0));',10,\
        '    float ax_z = mod(p.z, 2.5) - 1.25, ax_x = mod(p.x, 2.5) - 1.25;',10,\
        '    float ax = ax_z;',10,\
        '    if(d_tx < d_tz && d_tx < d_tz2 && d_room > 6.0) ax = ax_x;',10,\
        '    if(on_light) {',10,\
        '      float spin_angle = time * 3.0;',10,\
        '      float nearest_lx = round((p.x + 12.5) / 5.0) * 5.0 - 12.5;',10,\
        '      vec3 lc = p - vec3(nearest_lx, 0.8, 94.4);',10,\
        '      float ang = atan(lc.x, lc.y) + spin_angle;',10,\
        '      float sector = mod(ang / 3.14159, 2.0);',10,\
        '      float warn_on = step(0.0, door_open - 0.01) * step(sector, 1.0);',10,\
        '      float pre_warn = step(0.0, cutscene - 0.01) * (1.0 - step(0.01, door_open));',10,\
        '      float slow_spin = mod(time * 1.5, 6.28318);',10,\
        '      float pre_sector = step(0.5, mod((atan(lc.x,lc.y) + slow_spin) / 3.14159, 2.0));',10,\
        '      emissive = vec3(1.0, 0.15, 0.0) * 4.0 * warn_on;',10,\
        '      emissive += vec3(1.0, 0.55, 0.0) * 2.0 * pre_warn * pre_sector;',10,\
        '      albedo = vec3(0.15, 0.08, 0.06);',10,\
        '      ref_mask = 0.1;',10,\
        '    }',10,\
        '    if(!on_craft && !on_light) {',10,\
        '    if(n.y > 0.8) {',10,\
        '      vec2 r = vec2(1.73205, 1.5);',10,\
        '      vec2 h = r * 0.5;',10,\
        '      vec2 a = mod(p.xz * 2.0, r) - h;',10,\
        '      vec2 b = mod(p.xz * 2.0 - h, r) - h;',10,\
        '      vec2 g = dot(a,a) < dot(b,b) ? a : b;',10,\
        '      float hex_dist = max(abs(g.x), abs(g.x)*0.5 + abs(g.y)*0.866025);',10,\
        '      if(hex_dist > 0.82) { albedo = vec3(0.1); ref_mask = 0.02; }',10,\
        '      else { ref_mask = 0.3; }',10,\
        '    } else if(n.y < -0.8) {',10,\
        '      float cx, cz;',10,\
        '      if(d_room < 6.0) { cx = ax_x; cz = ax_z; }',10,\
        '      else if(d_tx < d_tz && d_tx < d_tz2) { cx = ax_x; cz = p.z - 20.0; }',10,\
        '      else if(d_tz2 < d_tz) { cx = p.x + 15.0; cz = ax_z; }',10,\
        '      else { cx = p.x; cz = ax_z; }',10,\
        '      float ceil_z = abs(cz), ceil_x = abs(cx);',10,\
        '      if(ceil_z < 0.9 && ceil_x < 0.9) {',10,\
        '        if(ceil_z < 0.7 && ceil_x < 0.7) {',10,\
        '          if(true) {',10,\
        '            emissive = vec3(1.0, 1.1, 1.2) * 3.0;',10,\
        '            albedo = vec3(1.0);',10,\
        '          } else { albedo = vec3(0.05); }',10,\
        '        } else { albedo = vec3(0.2); }',10,\
        '      }',10,\
        '    } else {',10,\
        '      float wall_strip1 = abs(p.y - (-0.3));',10,\
        '      float wall_strip2 = abs(p.y - (-0.8));',10,\
        '      if(wall_strip1 < 0.03 || wall_strip2 < 0.03) {',10,\
        '        if(true) {',10,\
        '          emissive = vec3(1.0, 1.1, 1.2) * 3.0;',10,\
        '          albedo = vec3(1.0);',10,\
        '        } else { albedo = vec3(0.05); }',10,\
        '      }',10,\
        '      ',10,\
        '      ref_mask = 0.05;',10,\
        '    }',10,\
        '    }',10,\
        '    float ao = clamp(map(p + n * 0.15) * 6.0, 0.1, 1.0);',10,\
        '    ao *= clamp(map(p + n * 0.3) * 3.0, 0.2, 1.0);',10,\
        '    ao *= clamp(map(p + n * 0.6) * 1.5, 0.3, 1.0);',10,\
        '    vec3 tan1 = normalize(cross(n, vec3(0.0, 1.0, 0.0) + step(abs(n.y), 0.9) * vec3(1.0, 0.0, 0.0)));',10,\
        '    vec3 tan2 = cross(n, tan1);',10,\
        '    float ao_side = clamp(map(p + n*0.1 + tan1*0.2) * 5.0, 0.0, 1.0);',10,\
        '    ao_side *= clamp(map(p + n*0.1 - tan1*0.2) * 5.0, 0.0, 1.0);',10,\
        '    ao_side *= clamp(map(p + n*0.1 + tan2*0.2) * 5.0, 0.0, 1.0);',10,\
        '    ao_side *= clamp(map(p + n*0.1 - tan2*0.2) * 5.0, 0.0, 1.0);',10,\
        '    ao = mix(ao, ao * ao_side, 0.5);',10,\
        '    albedo *= ao;',10,\
        '    vec3 view_dir = normalize(ro - p);',10,\
        '    vec3 amb_light = vec3(0.05, 0.05, 0.06);',10,\
        '    vec3 total_light = vec3(0.0);',10,\
        '    float ceil_y = 1.4;',10,\
        '    float ceil_x = floor(p.x / 2.5) * 2.5 + 1.25;',10,\
        '    float ceil_z = floor(p.z / 2.5) * 2.5 + 1.25;',10,\
        '    for(int ci = -1; ci <= 1; ci++) {',10,\
        '      for(int cj = -1; cj <= 1; cj++) {',10,\
        '        vec3 lp = vec3(ceil_x + float(ci)*2.5, ceil_y, ceil_z + float(cj)*2.5);',10,\
        '        vec3 ld = lp - p;',10,\
        '        float ld_d = length(ld);',10,\
        '        ld /= ld_d;',10,\
        '        float att = 1.0 / (1.0 + 0.3*ld_d + 0.15*ld_d*ld_d);',10,\
        '        float sh = clamp(map(p + n*0.02 + ld*0.3) * 4.0, 0.0, 1.0);',10,\
        '        float dif = max(0.0, dot(n, ld));',10,\
        '        float spc = pow(max(0.0, dot(n, normalize(ld + view_dir))), 32.0);',10,\
        '        total_light += vec3(1.0, 0.92, 0.82) * att * sh * (dif * 3.0 + spc * 1.5);',10,\
        '      }',10,\
        '    }',10,\
        '    col = albedo * amb_light + albedo * total_light;',10,\
        '    col += emissive;',10,\
        '    if(glow_active > 0.0) {',10,\
        '      float glow = exp(-dist_to_player * 0.18);',10,\
        '      float glow_diff = max(dot(n, normalize(ro - p)), 0.0);',10,\
        '      col += glow_diff * glow * 60.0 * glow_active * vec3(1.0, 0.8, 0.4);',10,\
        '    }',10,\
        '    if(vine_glow > 0.01) {',10,\
        '      float area_light = max(0.0, 1.0 - dist_to_player / 10.0) * vine_glow;',10,\
        '      float glow_diff = max(dot(n, normalize(ro - p)), 0.0);',10,\
        '      col += albedo * glow_diff * area_light * vec3(0.2, 1.0, 0.3) * 3.0;',10,\
        '    }',10,\
        '    if(charge > 0.01) {',10,\
        '      float charge_glow = pow(max(0.0, 1.0 - (dist_to_player / (2.0 + charge * 4.0))), 3.0);',10,\
        '      float glow_diff = max(dot(n, normalize(ro - p)), 0.0);',10,\
        '      col += albedo * glow_diff * charge_glow * charge * 5.0 * vec3(0.1, 0.8, 1.0);',10,\
        '    }',10,\
        '    for(int i = 0; i < 4; i++) {',10,\
        '      if(pulses[i].y > 0.01 && pulses[i].x < 140.0) {',10,\
        '        float ring_dist = abs(dist_to_player - pulses[i].x);',10,\
        '        vec3 p_color = (pulses[i].z > 0.5) ? vec3(1.0, 0.4, 0.2) : vec3(0.2, 0.85, 1.0);',10,\
        '        vec3 dir_p = normalize(p - ro);',10,\
        '        float diff = max(0.0, dot(n, -dir_p));',10,\
        '        if(ring_dist < 2.0) {',10,\
        '          float wave = smoothstep(2.0, 0.0, ring_dist);',10,\
        '          col += albedo * p_color * wave * (diff * 3.0 + 1.0) * pulses[i].y * 10.0;',10,\
        '        }',10,\
        '        if(dist_to_player < pulses[i].x) {',10,\
        '          float age = pulses[i].x - dist_to_player;',10,\
        '          float sustain = pow(max(0.0, 1.0 - age / 120.0), 1.2);',10,\
        '          col += albedo * p_color * sustain * (diff * 1.5 + 0.5) * pulses[i].y * 2.5;',10,\
        '        }',10,\
        '      }',10,\
        '    }',10,\
                '    col = col / (col + vec3(1.0));',10,\
        '    float vignette = smoothstep(1.5, 0.5, length(uv));',10,\
        '    col *= vignette;',10,\
        '    if(text_alpha > 0.0) {',10,\
        '      vec2 tuv = gl_FragCoord.xy / res;',10,\
        '      if(tuv.y < 0.25) {',10,\
        '        vec2 suv = vec2(tuv.x, tuv.y * 4.0);',10,\
        '        float txt = texture(text_tex, suv).x;',10,\
        '        if(txt > 0.0) {',10,\
        '           float scan = sin(suv.y * 100.0 - time * 20.0) * 0.1 + 0.9;',10,\
        '           col = mix(col, vec3(1.0, 0.5, 0.0) * 2.5 * scan, txt * text_alpha);',10,\
        '        }',10,\
        '      }',10,\
        '    }',10,\
        '  }',10,\
        '  // DEBUG: Visualize raymarch distance during cutscene',10,\
        '  if(cutscene > 0.0 && cutscene < 1.0) {',10,\
        '    if(t > 120.0) {',10,\
        '      col = vec3(1.0, 0.0, 0.0);',10,\
        '    } else if(t > 10.0) {',10,\
        '      col = vec3(0.0, 1.0, 0.0);',10,\
        '    } else {',10,\
        '      col = vec3(0.0, 0.0, 1.0);',10,\
        '    }',10,\
        '  }',10,\
        '  fragColor = vec4(col, 1.0);',10,\
        '  // Prompt overlay — mode: 0=enter, 1=launch, 2=ignite',10,\
        '  if(prompt_craft >= 0) {',10,\
        '    vec2 sc = gl_FragCoord.xy / res;',10,\
        '    float pulse = 0.6 + 0.4 * sin(time * 4.0);',10,\
        '    vec3 pcol = prompt_craft == 0 ? vec3(1.0, 0.85, 0.2) :',10,\
        '                prompt_craft == 1 ? vec3(0.2, 0.9, 1.0) :',10,\
        '                                    vec3(1.0, 0.3, 0.1);',10,\
        '    float cy = 0.15;',10,\
        '    vec2 d2 = abs(sc - vec2(0.5, cy)) - vec2(0.3, 0.05);',10,\
        '    float box = length(max(d2,0.0)) + min(max(d2.x,d2.y),0.0);',10,\
        '    float bg = smoothstep(0.005, 0.0, box) * 0.7 * pulse;',10,\
        '    fragColor.rgb = mix(fragColor.rgb, pcol * 0.15, bg);',10,\
        '    fragColor.rgb = mix(fragColor.rgb, pcol * 0.4, smoothstep(0.001,0.0,box+0.002));',10,\
        '    if(sc.y > cy - 0.06 && sc.y < cy + 0.06) {',10,\
        '      vec2 tuv = vec2(sc.x, (sc.y - (cy - 0.06)) / 0.12);',10,\
        '      float txt = texture(prompt_tex, tuv).x;',10,\
        '      if(txt > 0.0) {',10,\
        '        float scan = sin(tuv.y * 80.0 - time * 10.0) * 0.08 + 0.92;',10,\
        '        fragColor.rgb = mix(fragColor.rgb, pcol * scan * 1.5, txt * pulse);',10,\
        '      }',10,\
        '    }',10,\
        '  }',10,\
        '}',0

    fs_ptr dd fragmentShaderSource

section '.text' code readable executable

GenerateAudioBlock:
    mov ecx, 8192
.audio_loop:
    mov eax, [global_audio_idx]
    mov [temp_int], eax
    
    ; Atmospheric Ethereal Pad (LFO-modulated C-minor chord: C2, G2, Eb3)
    fild dword [temp_int]
    fmul dword [c_pad_lfo]
    fsin
    fmul dword [c_0_5]
    fadd dword [c_0_5]
    
    fild dword [temp_int]
    fmul dword [c_pad_f1]
    fsin
    fild dword [temp_int]
    fmul dword [c_pad_f2]
    fsin
    faddp st1, st0
    
    fild dword [temp_int]
    fmul dword [c_pad_f3]
    fsin
    fmul dword [c_0_5]
    faddp st1, st0
    
    fild dword [temp_int]
    fmul dword [c_pad_f4]
    fsin
    fmul dword [c_0_3]
    faddp st1, st0
    
    fmulp st1, st0
    fmul dword [c_pad_vol]

    ; Clear Radio Voice
    cmp byte [radio_playing], 1
    jne .skip_radio
    mov eax, [radio_pcm_pos]
    cmp eax, [radio_pcm_length]
    jge .radio_done
    
    mov eax, [global_audio_idx]
    test eax, 1
    jz .skip_inc
    add dword [radio_pcm_pos], 2
.skip_inc:
    mov eax, [radio_pcm_pos]
    movsx edx, word [radio_pcm_buffer + eax]
    mov [temp_int], edx
    fild dword [temp_int]
    fdiv dword [c_32768]
    fmul dword [c_0_5]
    faddp st1, st0
    jmp .skip_radio
.radio_done:
    mov byte [radio_playing], 0
.skip_radio:
    
    fmul dword [c_scale]
    fistp word [esi]
    add esi, 2
    inc dword [global_audio_idx]
    dec ecx
    jnz .audio_loop
    ret

; -------------------------------------------------------
; CalcBiquad: compute resonator coefficients
;   input:  st0 = F (Hz), st1 = BW (Hz)  [st1 on top before call]
;   Actually called as: push F then BW on FP stack externally
;   We use a macro pattern instead - see inline usage
; -------------------------------------------------------
; BiquadF1: run biquad filter on F1 state
;   input: st0 = source sample
;   output: st0 = filtered sample
; Uses: f1_b0, f1_a1, f1_a2, f1_x1, f1_x2, f1_y1, f1_y2
BiquadF1:
    ; y = b0*(x - x2) - a1*y1 - a2*y2
    fld st0                         ; src src
    fsub dword [f1_x2]              ; (x-x2) src
    fmul dword [f1_b0]              ; b0*(x-x2) src
    fld dword [f1_a1]
    fmul dword [f1_y1]
    fsubrp st1, st0                 ; b0*(x-x2)-a1*y1  src
    fld dword [f1_a2]
    fmul dword [f1_y2]
    fsubrp st1, st0                 ; y  src
    ; shift state
    fld dword [f1_y1]
    fstp dword [f1_y2]
    fld st0
    fstp dword [f1_y1]
    fld dword [f1_x1]
    fstp dword [f1_x2]
    fxch st1                        ; src  y
    fstp dword [f1_x1]              ; y
    ret

BiquadF2:
    fld st0
    fsub dword [f2_x2]
    fmul dword [f2_b0]
    fld dword [f2_a1]
    fmul dword [f2_y1]
    fsubrp st1, st0
    fld dword [f2_a2]
    fmul dword [f2_y2]
    fsubrp st1, st0
    fld dword [f2_y1]
    fstp dword [f2_y2]
    fld st0
    fstp dword [f2_y1]
    fld dword [f2_x1]
    fstp dword [f2_x2]
    fxch st1
    fstp dword [f2_x1]
    ret

BiquadF3:
    fld st0
    fsub dword [f3_x2]
    fmul dword [f3_b0]
    fld dword [f3_a1]
    fmul dword [f3_y1]
    fsubrp st1, st0
    fld dword [f3_a2]
    fmul dword [f3_y2]
    fsubrp st1, st0
    fld dword [f3_y1]
    fstp dword [f3_y2]
    fld st0
    fstp dword [f3_y1]
    fld dword [f3_x1]
    fstp dword [f3_x2]
    fxch st1
    fstp dword [f3_x1]
    ret

BiquadFR:
    fld st0
    fsub dword [fr_x2]
    fmul dword [f1_b0]              ; reuse f1_b0 for fric filter (set at phoneme start)
    fld dword [f1_a1]
    fmul dword [fr_y1]
    fsubrp st1, st0
    fld dword [f1_a2]
    fmul dword [fr_y2]
    fsubrp st1, st0
    fld dword [fr_y1]
    fstp dword [fr_y2]
    fld st0
    fstp dword [fr_y1]
    fld dword [fr_x1]
    fstp dword [fr_x2]
    fxch st1
    fstp dword [fr_x1]
    ret

; -------------------------------------------------------
; TriggerRadioMessage: synthesise speech into radio_pcm_buffer
; Architecture: Klatt cascade formant synthesiser
;   Voiced: sawtooth glottal source -> F1 biquad -> F2 biquad -> F3 biquad
;   Fricative: noise -> F2 biquad (tuned to fricative band)
;   Plosive: short noise burst, no filtering
;   Nasal: voiced source -> F1 biquad (narrow BW) -> F2 biquad
; -------------------------------------------------------
TriggerRadioMessage:
    mov dword [radio_pcm_pos], 0
    mov dword [radio_pcm_length], 0
    ; init glottal oscillator at 135 Hz
    mov dword [glot_phase], 0
    mov dword [glot_freq], 0x3C7D70A4  ; 135.0/44100 = 0.00306122...
    mov dword [synth_time], 0
    ; clear all filter state
    xor eax, eax
    mov [f1_x1], eax
    mov [f1_x2], eax
    mov [f1_y1], eax
    mov [f1_y2], eax
    mov [f2_x1], eax
    mov [f2_x2], eax
    mov [f2_y1], eax
    mov [f2_y2], eax
    mov [f3_x1], eax
    mov [f3_x2], eax
    mov [f3_y1], eax
    mov [f3_y2], eax
    mov [fr_x1], eax
    mov [fr_x2], eax
    mov [fr_y1], eax
    mov [fr_y2], eax
    ; seed cur_F from first phoneme so glide starts correctly
    movzx eax, byte [msg_EnemySpotted]
    imul eax, 32
    add eax, PhonemeTable
    fld dword [eax]
    fstp dword [cur_F1]
    fld dword [eax + 4]
    fstp dword [cur_F2]
    fld dword [eax + 8]
    fstp dword [cur_F3]
    xor eax, eax
    mov esi, msg_EnemySpotted
    mov edi, radio_pcm_buffer

.phoneme_loop:
    movzx eax, byte [esi]
    cmp eax, 0xFF
    je .done_synth

    ; table entry = 8 dwords = 32 bytes: F1,F2,F3,BW1,BW2,BW3,Type,Duration
    imul eax, 32
    add eax, PhonemeTable

    mov ecx, [eax + 28]             ; duration in samples
    mov edx, [eax + 24]             ; phoneme type
    mov [phoneme_type], edx

    ; Load target formants - glide from current to target over duration
    ; F1
    fld dword [eax]                 ; target F1
    fld dword [cur_F1]
    fsubrp st1, st0                 ; target - cur
    mov [temp_int], ecx
    fild dword [temp_int]
    fdivp st1, st0
    fstp dword [delta_F1]

    ; F2
    fld dword [eax + 4]
    fld dword [cur_F2]
    fsubrp st1, st0
    fild dword [temp_int]
    fdivp st1, st0
    fstp dword [delta_F2]

    ; F3
    fld dword [eax + 8]
    fld dword [cur_F3]
    fsubrp st1, st0
    fild dword [temp_int]
    fdivp st1, st0
    fstp dword [delta_F3]

    ; Load bandwidths (no glide, snap at phoneme boundary)
    fld dword [eax + 12]
    fstp dword [cur_BW1]
    fld dword [eax + 16]
    fstp dword [cur_BW2]
    fld dword [eax + 20]
    fstp dword [cur_BW3]

    ; Reset synth_time for plosive decay envelope
    mov dword [synth_time], 0

.sample_loop:
    ; -- Glide formants --
    fld dword [cur_F1]
    fadd dword [delta_F1]
    fstp dword [cur_F1]
    fld dword [cur_F2]
    fadd dword [delta_F2]
    fstp dword [cur_F2]
    fld dword [cur_F3]
    fadd dword [delta_F3]
    fstp dword [cur_F3]

    ; -- Recompute biquad coefficients for F1 --
    ; R = exp(-pi * BW / 44100)  approx 1 - pi*BW/44100 for narrow BW
    ; a2 = R*R,  a1 = -2*R*cos(2*pi*F/44100),  b0 = (1-R^2)/2
    fld dword [cur_BW1]
    fmul dword [c_pi_over_44100]
    fchs
    fldl2e
    fmulp st1, st0
    f2xm1
    fld1
    faddp st1, st0              ; R1 = exp(-pi*BW1/44100)
    fld st0
    fmul st0, st0               ; R1^2  R1
    fstp dword [f1_a2]          ; a2=R^2
    fld dword [cur_F1]
    fmul dword [c_2pi_over_44100]
    fcos
    fld st1                     ; R  cos  R
    fadd st0, st0               ; 2R  cos  R
    fmulp st1, st0              ; 2R*cos  R
    fchs
    fstp dword [f1_a1]          ; a1=-2R*cos
    fld1
    fsub dword [f1_a2]          ; 1-R^2
    fld dword [c_0_5]
    fmulp st1, st0
    fstp dword [f1_b0]          ; b0=(1-R^2)/2

    ; -- Recompute biquad for F2 --
    fld dword [cur_BW2]
    fmul dword [c_pi_over_44100]
    fchs
    fldl2e
    fmulp st1, st0
    f2xm1
    fld1
    faddp st1, st0
    fld st0
    fmul st0, st0
    fstp dword [f2_a2]
    fld dword [cur_F2]
    fmul dword [c_2pi_over_44100]
    fcos
    fld st1
    fadd st0, st0
    fmulp st1, st0
    fchs
    fstp dword [f2_a1]
    fld1
    fsub dword [f2_a2]
    fmul dword [c_0_5]
    fstp dword [f2_b0]

    ; -- Recompute biquad for F3 --
    fld dword [cur_BW3]
    fmul dword [c_pi_over_44100]
    fchs
    fldl2e
    fmulp st1, st0
    f2xm1
    fld1
    faddp st1, st0
    fld st0
    fmul st0, st0
    fstp dword [f3_a2]
    fld dword [cur_F3]
    fmul dword [c_2pi_over_44100]
    fcos
    fld st1
    fadd st0, st0
    fmulp st1, st0
    fchs
    fstp dword [f3_a1]
    fld1
    fsub dword [f3_a2]
    fmul dword [c_0_5]
    fstp dword [f3_b0]

    ; -- Glottal source: advance phase, generate sawtooth --
    fld dword [glot_phase]
    fadd dword [glot_freq]
    fld1
    fld st1
    fcompp
    fnstsw ax
    sahf
    jb .no_glot_wrap
    fld1
    fsubrp st1, st0
.no_glot_wrap:
    fst dword [glot_phase]
    ; sawtooth = phase*2 - 1  (range -1..+1)
    fadd st0, st0
    fld1
    fsubrp st1, st0
    fstp dword [t_float]        ; glottal sample in t_float

    ; -- Generate output based on phoneme type --
    mov eax, [phoneme_type]
    cmp eax, PT_VOWEL
    je .do_voiced
    cmp eax, PT_NASAL
    je .do_nasal
    cmp eax, PT_FRIC
    je .do_fric
    cmp eax, PT_PLOS
    je .do_plos
    ; PT_SILENCE
    fldz
    jmp .store_sample

.do_voiced:
    ; cascade: glottal -> F1 -> F2 -> F3
    fld dword [t_float]
    call BiquadF1
    call BiquadF2
    call BiquadF3
    fmul dword [c_voiced_amp]
    jmp .store_sample

.do_nasal:
    ; nasals: voiced source, only F1 and F2 (reduced F3)
    fld dword [t_float]
    call BiquadF1
    call BiquadF2
    fmul dword [c_voiced_amp]
    fmul dword [c_0_5]
    jmp .store_sample

.do_fric:
    ; noise source through F2 biquad (set to fricative band)
    call GenerateNoise
    fild dword [temp_int]
    call BiquadF2
    fmul dword [c_noise_amp]
    jmp .store_sample

.do_plos:
    ; short noise burst with fast decay envelope
    inc dword [synth_time]
    call GenerateNoise
    fild dword [temp_int]
    ; envelope: 1/(1 + synth_time*0.003)
    mov eax, [synth_time]
    mov [temp_int], eax
    fild dword [temp_int]
    fmul dword [c_glot_f]
    fmul dword [c_3_0]
    fld1
    faddp st1, st0
    fdivp st1, st0              ; noise * decay
    fmul dword [c_noise_amp]
    fmul dword [c_3_0]
    jmp .store_sample

.store_sample:
    fistp word [edi]
    movsx eax, word [edi]
    cmp eax, 30000
    jle .not_clip_h
    mov eax, 30000
.not_clip_h:
    cmp eax, -30000
    jge .not_clip_l
    mov eax, -30000
.not_clip_l:
    mov word [edi], ax
    add edi, 2
    add dword [radio_pcm_length], 2
    dec ecx
    jnz .sample_loop

    inc esi
    jmp .phoneme_loop

.done_synth:
    mov dword [radio_pcm_pos], 0
    mov byte [radio_playing], 1
    ret

GenerateNoise:
    mov edx, [lcg_seed]
    imul edx, 1664525
    add edx, 1013904223
    mov [lcg_seed], edx
    shr edx, 18
    sub edx, 8192
    mov [temp_int], edx
    ret

RenderTextTexture:
    push 0
    call [CreateCompatibleDC]
    mov ebx, eax
    
    push 0
    push 0
    push ppvBits
    push 0
    push dib_info
    push ebx
    call [CreateDIBSection]
    mov esi, eax
    
    push esi
    push ebx
    call [SelectObject]
    
    push str_Consolas
    push 0
    push 0
    push 0
    push 0
    push 0
    push 0
    push 0
    push 0
    push 0
    push 0
    push 0
    push 0
    push 64 ; height
    call [CreateFontA]
    
    push eax
    push ebx
    call [SelectObject]
    
    push 0x00FFFFFF
    push ebx
    call [SetTextColor]
    
    push 0x00000000
    push ebx
    call [SetBkColor]
    
    push 2 ; OPAQUE
    push ebx
    call [SetBkMode]
    
    push ebp
    mov ebp, esp
    sub esp, 16
    mov dword [ebp-16], 0
    mov dword [ebp-12], 0
    mov dword [ebp-8], 512
    mov dword [ebp-4], 128
    
    push 37 ; DT_CENTER|DT_VCENTER|DT_SINGLELINE
    lea eax, [ebp-16]
    push eax
    push -1
    push str_EnemySpottedTxt
    push ebx
    call [DrawTextA]
    
    mov esp, ebp
    pop ebp
    
    push text_texture_id
    push 1
    call [glGenTextures]
    
    push dword [text_texture_id]
    push 0x0DE1 ; GL_TEXTURE_2D
    call [glBindTexture]
    
    push 0x2601 ; GL_LINEAR
    push 0x2801 ; GL_TEXTURE_MIN_FILTER
    push 0x0DE1
    call [glTexParameteri]
    
    push 0x2601 ; GL_LINEAR
    push 0x2800 ; GL_TEXTURE_MAG_FILTER
    push 0x0DE1
    call [glTexParameteri]
    
    push [ppvBits]
    push 0x1401 ; GL_UNSIGNED_BYTE
    push 0x80E1 ; GL_BGRA_EXT
    push 0
    push 128
    push 512
    push 0x1908 ; GL_RGBA
    push 0
    push 0x0DE1 ; GL_TEXTURE_2D
    call [glTexImage2D]
    
    push esi
    call [DeleteObject]
    push ebx
    call [DeleteDC]
    ret

; UpdatePromptTexture: re-renders prompt text into prompt_texture_id
; esi = pointer to null-terminated string to render
UpdatePromptTexture:
    mov [prompt_str_ptr], esi
    push 0
    call [CreateCompatibleDC]
    mov ebx, eax

    push 0
    push 0
    push prompt_ppvBits
    push 0
    push dib_info
    push ebx
    call [CreateDIBSection]
    mov edi, eax

    push edi
    push ebx
    call [SelectObject]

    push str_Consolas
    push 0
    push 0
    push 0
    push 0
    push 0
    push 0
    push 0
    push 0
    push 0
    push 0
    push 0
    push 0
    push 48
    call [CreateFontA]

    push eax
    push ebx
    call [SelectObject]

    push 0x00FFFFFF
    push ebx
    call [SetTextColor]
    push 0x00000000
    push ebx
    call [SetBkColor]
    push 2
    push ebx
    call [SetBkMode]

    push ebp
    mov ebp, esp
    sub esp, 16
    mov dword [ebp-16], 0
    mov dword [ebp-12], 0
    mov dword [ebp-8], 512
    mov dword [ebp-4], 128
    push 37
    lea eax, [ebp-16]
    push eax
    push -1
    push dword [prompt_str_ptr]
    push ebx
    call [DrawTextA]
    mov esp, ebp
    pop ebp

    push prompt_texture_id
    push 1
    call [glGenTextures]

    push dword [prompt_texture_id]
    push 0x0DE1
    call [glBindTexture]

    push 0x2601
    push 0x2801
    push 0x0DE1
    call [glTexParameteri]
    push 0x2601
    push 0x2800
    push 0x0DE1
    call [glTexParameteri]

    push [prompt_ppvBits]
    push 0x1401
    push 0x80E1
    push 0
    push 128
    push 512
    push 0x1908
    push 0
    push 0x0DE1
    call [glTexImage2D]

    push edi
    call [DeleteObject]
    push ebx
    call [DeleteDC]
    ret

CheckMazeCollision:
        mov byte [collision], 1
        
        fld dword [temp_chk_x]
        fcomp dword [c_hall_xmax]
        fstsw ax
        sahf
        ja .try_room2
        fld dword [temp_chk_x]
        fcomp dword [c_hall_xmin]
        fstsw ax
        sahf
        jb .try_room2
        fld dword [temp_chk_y]
        fcomp dword [c_hall_ymax]
        fstsw ax
        sahf
        ja .try_room2
        fld dword [temp_chk_y]
        fcomp dword [c_hall_ymin]
        fstsw ax
        sahf
        jb .try_room2
        mov byte [collision], 0
        ret

    .try_room2:
        fld dword [temp_chk_x]
        fcomp dword [c_room2_xmax]
        fstsw ax
        sahf
        ja .try_room3
        fld dword [temp_chk_x]
        fcomp dword [c_room2_xmin]
        fstsw ax
        sahf
        jb .try_room3
        fld dword [temp_chk_y]
        fcomp dword [c_room2_ymax]
        fstsw ax
        sahf
        ja .try_room3
        fld dword [temp_chk_y]
        fcomp dword [c_room2_ymin]
        fstsw ax
        sahf
        jb .try_room3
        mov byte [collision], 0
        ret

    .try_room3:
        fld dword [temp_chk_x]
        fcomp dword [c_room3_xmax]
        fstsw ax
        sahf
        ja .try_atrium
        fld dword [temp_chk_x]
        fcomp dword [c_room3_xmin]
        fstsw ax
        sahf
        jb .try_atrium
        fld dword [temp_chk_y]
        fcomp dword [c_room3_ymax]
        fstsw ax
        sahf
        ja .try_atrium
        fld dword [temp_chk_y]
        fcomp dword [c_room3_ymin]
        fstsw ax
        sahf
        jb .try_atrium
        mov byte [collision], 0
        ret

    .try_atrium:
        fld dword [temp_chk_x]
        fcomp dword [c_atrium_xmax]
        fstsw ax
        sahf
        ja .fail
        fld dword [temp_chk_x]
        fcomp dword [c_atrium_xmin]
        fstsw ax
        sahf
        jb .fail
        fld dword [temp_chk_y]
        fcomp dword [c_atrium_ymax]
        fstsw ax
        sahf
        ja .fail
        fld dword [temp_chk_y]
        fcomp dword [c_atrium_ymin]
        fstsw ax
        sahf
        jb .fail
        mov byte [collision], 0
        ret
        
    .fail:
        ret

; Check if proposed position is inside any craft — sets collision=1 if blocked
; Uses a macro to test each AABB
CheckCraftCollision:
    macro craft_block xmn, xmx, ymn, ymx {
        local .outside
        fld dword [temp_chk_x]
        fcomp dword [xmn]
        fnstsw ax
        sahf
        jb .outside
        fld dword [temp_chk_x]
        fcomp dword [xmx]
        fnstsw ax
        sahf
        ja .outside
        fld dword [temp_chk_y]
        fcomp dword [ymn]
        fnstsw ax
        sahf
        jb .outside
        fld dword [temp_chk_y]
        fcomp dword [ymx]
        fnstsw ax
        sahf
        ja .outside
        mov byte [collision], 1
        ret
        .outside:
    }
    craft_block craft1_xmin, craft1_xmax, craft1_ymin, craft1_ymax
    craft_block craft2_xmin, craft2_xmax, craft2_ymin, craft2_ymax
    craft_block craft3_xmin, craft3_xmax, craft3_ymin, craft3_ymax
    craft_block craft4_xmin, craft4_xmax, craft4_ymin, craft4_ymax
    craft_block craft5_xmin, craft5_xmax, craft5_ymin, craft5_ymax
    craft_block craft6_xmin, craft6_xmax, craft6_ymin, craft6_ymax
    craft_block craft7_xmin, craft7_xmax, craft7_ymin, craft7_ymax
    ret


start:
    ; Timer Setup
    invoke QueryPerformanceFrequency, freq
    invoke QueryPerformanceCounter, t0

    ; Initial Buffer Generation
    mov esi, audio_buffer1
    call GenerateAudioBlock
    mov esi, audio_buffer2
    call GenerateAudioBlock

    ; Start Audio Playback
    invoke waveOutOpen, hwaveout, -1, wfx, 0, 0, 0
    invoke waveOutPrepareHeader, [hwaveout], whdr1, 32
    invoke waveOutPrepareHeader, [hwaveout], whdr2, 32
    invoke waveOutWrite, [hwaveout], whdr1, 32
    invoke waveOutWrite, [hwaveout], whdr2, 32

    ; Window Setup
    mov [wc.cbSize], sizeof.WNDCLASSEX
    mov [wc.style], CS_HREDRAW or CS_VREDRAW or CS_OWNDC
    mov [wc.lpfnWndProc], WindowProc
    mov [wc.cbClsExtra], 0
    mov [wc.cbWndExtra], 0
    
    invoke GetModuleHandle, 0
    mov [wc.hInstance], eax
    
    invoke LoadCursor, 0, IDC_ARROW
    mov [wc.hCursor], eax
    mov [wc.lpszClassName], className

    invoke RegisterClassEx, wc

    mov [screen_w], 1280
    mov [screen_h], 720

    invoke CreateWindowEx, 0, className, windowName, 0x10CF0000, \
           100, 100, 1280, 720, 0, 0, [wc.hInstance], 0
    mov [hwnd], eax
    
    ; convert to float for uniform
    fild dword [screen_w]
    fstp dword [screen_wf]
    fild dword [screen_h]
    fstp dword [screen_hf]

    invoke GetDC, [hwnd]
    mov [hdc], eax

    invoke ChoosePixelFormat, [hdc], pfd
    invoke SetPixelFormat, [hdc], eax, pfd
    
    invoke wglCreateContext, [hdc]
    mov [hrc], eax
    invoke wglMakeCurrent, [hdc], [hrc]
    
    invoke GetModuleHandle, str_opengl32
    push eax

    invoke wglGetProcAddress, str_glCreateShader
    mov [glCreateShader], eax
    invoke wglGetProcAddress, str_glShaderSource
    mov [glShaderSource], eax
    invoke wglGetProcAddress, str_glCompileShader
    mov [glCompileShader], eax
    invoke wglGetProcAddress, str_glCreateProgram
    mov [glCreateProgram], eax
    invoke wglGetProcAddress, str_glAttachShader
    mov [glAttachShader], eax
    invoke wglGetProcAddress, str_glLinkProgram
    mov [glLinkProgram], eax
    invoke wglGetProcAddress, str_glUseProgram
    mov [glUseProgram], eax
    invoke wglGetProcAddress, str_glGetUniformLocation
    mov [glGetUniformLocation], eax
    
    invoke wglGetProcAddress, str_glUniform2f
    mov [glUniform2f], eax
    invoke wglGetProcAddress, str_glUniform2fv
    mov [glUniform2fv], eax
    
    invoke wglGetProcAddress, str_glUniform3f
    mov [glUniform3f], eax
    invoke wglGetProcAddress, str_glUniform3fv
    mov [glUniform3fv], eax
    invoke wglGetProcAddress, str_glUniform1f
    mov [glUniform1f], eax
    invoke wglGetProcAddress, str_glUniform1i
    mov [glUniform1i], eax
    invoke wglGetProcAddress, str_glActiveTexture
    mov [glActiveTexture], eax

    push 35632
    call [glCreateShader]
    mov ebx, eax

    push 0
    push fs_ptr
    push 1
    push ebx
    call [glShaderSource]

    push ebx
    call [glCompileShader]

    call [glCreateProgram]
    mov [program_id], eax

    push ebx
    push [program_id]
    call [glAttachShader]

    push [program_id]
    call [glLinkProgram]

    push [program_id]
    call [glUseProgram]

    push str_time
    push [program_id]
    call [glGetUniformLocation]
    mov [time_loc], eax

    push str_player_pos
    push [program_id]
    call [glGetUniformLocation]
    mov [player_pos_loc], eax

    push str_pulses
    push [program_id]
    call [glGetUniformLocation]
    mov [pulses_loc], eax

    push str_glow_active
    push [program_id]
    call [glGetUniformLocation]
    mov [glow_active_loc], eax
    
    push str_res
    push [program_id]
    call [glGetUniformLocation]
    mov [res_loc], eax

    push str_vine_glow
    push [program_id]
    call [glGetUniformLocation]
    mov [vine_glow_loc], eax

    push str_charge
    push [program_id]
    call [glGetUniformLocation]
    mov [charge_loc], eax

    push str_footprints
    push [program_id]
    call [glGetUniformLocation]
    mov [footprints_loc], eax
    
    push str_head_bob
    push [program_id]
    call [glGetUniformLocation]
    mov [head_bob_loc], eax

    call RenderTextTexture

    mov esi, str_prompt_enter
    call UpdatePromptTexture

    push str_text_alpha
    push [program_id]
    call [glGetUniformLocation]
    mov [text_alpha_loc], eax

    push str_prompt_tex
    push [program_id]
    call [glGetUniformLocation]
    mov [prompt_tex_loc], eax

    push str_cutscene
    push [program_id]
    call [glGetUniformLocation]
    mov [cutscene_loc], eax

    push str_door_open
    push [program_id]
    call [glGetUniformLocation]
    mov [door_open_loc], eax

    push str_prompt_craft
    push [program_id]
    call [glGetUniformLocation]
    mov [prompt_craft_loc], eax

.msg_loop:
    invoke PeekMessage, msg, 0, 0, 0, PM_REMOVE
    test eax, eax
    jz .no_msg

    cmp [msg.message], WM_QUIT
    je .exit

    invoke TranslateMessage, msg
    invoke DispatchMessage, msg
    jmp .msg_loop

.no_msg:
    ; Collision AABB Macro
    macro check_aabb xmin, xmax, ymin, ymax {
        local .fail
        fld dword [temp_chk_x]
        fcomp dword [xmin]
        fnstsw ax
        sahf
        jb .fail
        fld dword [temp_chk_x]
        fcomp dword [xmax]
        fnstsw ax
        sahf
        ja .fail
        fld dword [temp_chk_y]
        fcomp dword [ymin]
        fnstsw ax
        sahf
        jb .fail
        fld dword [temp_chk_y]
        fcomp dword [ymax]
        fnstsw ax
        sahf
        ja .fail
        jmp .valid_move
    .fail:
    }
    ; Calculate proposed movement (temp_chk_x, temp_chk_y)
    fld dword [player_x]
    fstp dword [temp_chk_x]
    fld dword [player_y]
    fstp dword [temp_chk_y]

    ; -------------------------------------------------------
    ; CUTSCENE STATE MACHINE
    ; state 0 = normal play
    ; state 1 = animating camera into cockpit
    ; state 2 = seated, waiting (door sequence trigger)
    ; state 3 = door opening
    ; -------------------------------------------------------
    cmp byte [cutscene_state], 0
    je .cutscene_idle

    cmp byte [cutscene_state], 1
    jne .not_state1
    mov dword [prompt_craft_i], 0xFFFFFFFF  ; Hide prompt during camera transition
    ; Advance timer
    fld dword [cutscene_timer]
    fadd dword [c_cutscene_speed]
    fst dword [cutscene_timer]
    ; Clamp t to 1.0
    fcomp dword [c_1_0]
    fnstsw ax
    sahf
    jb .do_lerp
    mov dword [cutscene_timer], 0x3F800000  ; clamp to 1.0
    fld dword [c_1_0]
.do_lerp:
    ; t is now on FP stack — apply smoothstep: t = t*t*(3-2*t)
    fld st0          ; t t
    fmul st0, st0    ; t^2 t
    fld dword [c_3_0]
    fld st2          ; t t^2 3 t
    fadd st0, st0    ; 2t t^2 3 t
    fsubrp st1, st0  ; (3-2t) t^2 t
    fmulp st1, st0   ; t^2*(3-2t) t
    fstp st1         ; smoothstep(t)
    fld dword [cam_target_x]
    fsub dword [cam_start_x]    ; target-start
    fmul st0, st1               ; (target-start)*t
    fadd dword [cam_start_x]
    fstp dword [player_x]

    fld dword [cam_target_y]
    fsub dword [cam_start_y]
    fmul st0, st1
    fadd dword [cam_start_y]
    fstp dword [player_y]

    fld dword [cam_target_a]
    fsub dword [cam_start_a]
    fmul st0, st1
    fadd dword [cam_start_a]
    fstp dword [player_a]

    fstp st0                    ; pop t

    ; Check if fully arrived
    fld dword [cutscene_timer]
    fcomp dword [c_1_0]
    fnstsw ax
    sahf
    jb .cutscene_skip_input
    ; Snap exact and advance
    fld dword [cam_target_x]
    fstp dword [player_x]
    fld dword [cam_target_y]
    fstp dword [player_y]
    fld dword [cam_target_a]
    fstp dword [player_a]
    mov byte [cutscene_state], 2
    mov dword [cutscene_timer], 0
    mov esi, str_prompt_launch
    call UpdatePromptTexture
    jmp .cutscene_skip_input
.not_state1:

    cmp byte [cutscene_state], 2
    jne .not_state2
    ; Seated — show "LAUNCH" prompt, wait for Space
    mov dword [prompt_craft_i], 1
    invoke GetAsyncKeyState, 0x20   ; VK_SPACE
    test eax, 0x8000
    jz .cutscene_skip_input
    cmp byte [prev_space_enter], 1
    je .cutscene_skip_input
    ; Space pressed — begin door open
    mov byte [cutscene_state], 3
    mov dword [cutscene_timer], 0
    jmp .cutscene_skip_input
.not_state2:

    cmp byte [cutscene_state], 3
    jne .not_state3
    ; Door opening — advance door_open
    fld dword [door_open_f]
    fadd dword [c_door_speed]
    fst dword [door_open_f]
    fcomp dword [c_1_0]
    fnstsw ax
    sahf
    jb .door_still_opening
    mov dword [door_open_f], 0x3F800000
    ; Door fully open — show ignite prompt
    mov dword [prompt_craft_i], 2
    invoke GetAsyncKeyState, 0x20
    test eax, 0x8000
    jz .cutscene_skip_input
    cmp byte [prev_space_enter], 1
    je .cutscene_skip_input
    ; Space — ignite engines
    mov byte [cutscene_state], 4
    mov dword [cutscene_timer], 0
    mov esi, str_prompt_ignite
    call UpdatePromptTexture
    jmp .cutscene_skip_input
.door_still_opening:
    mov dword [prompt_craft_i], 0xFFFFFFFF
    jmp .cutscene_skip_input
.not_state3:

    cmp byte [cutscene_state], 4
    jne .cutscene_skip_input
    ; Engine ignition — engine glow ramps up via cutscene_timer float
    ; Reuse cutscene_timer as float engine_power 0..1
    fld dword [cutscene_timer]
    fadd dword [c_door_speed]
    fstp dword [cutscene_timer]
    mov dword [prompt_craft_i], 0xFFFFFFFF
    jmp .cutscene_skip_input
    mov dword [door_open_f], 0x3F800000
    ; door fully open — stay in state 3 forever (player views space)
    jmp .cutscene_skip_input

.cutscene_idle:
    ; --- Proximity check: is player near a cockpit and facing it? ---
    ; Craft cockpits are at y≈83 (front face), craft at y=82
    ; Proximity check: player near a cockpit (within 3 units on x, within y 78..86)
    mov dword [prompt_craft_i], 0xFFFFFFFF  ; -1 = none

    macro check_cockpit_prox cx, craft_idx {
        local .skip
        ; x proximity
        fld dword [player_x]
        fsub dword [cx]
        fabs
        fcomp dword [c_prox_x]
        fnstsw ax
        sahf
        ja .skip
        ; y range check: player_y between c_craft_ymin and c_craft_ymax
        fld dword [player_y]
        fcomp dword [c_craft_ymin]
        fnstsw ax
        sahf
        jb .skip
        fld dword [player_y]
        fcomp dword [c_craft_ymax]
        fnstsw ax
        sahf
        ja .skip
        mov dword [prompt_craft_i], craft_idx
        jmp .prox_done
        .skip:
    }
    check_cockpit_prox c_seat_x1, 0
    check_cockpit_prox c_seat_x2, 1
    check_cockpit_prox c_seat_x3, 2
    check_cockpit_prox c_seat_x4, 3
    check_cockpit_prox c_seat_x5, 4
    check_cockpit_prox c_seat_x6, 5
    check_cockpit_prox c_seat_x7, 6
.prox_done:

    ; Space to enter — edge detect
    invoke GetAsyncKeyState, 0x20   ; VK_SPACE
    test eax, 0x8000
    setnz cl
    cmp byte [prev_space_enter], 1
    je .no_enter_edge
    test cl, cl
    jz .no_enter_edge
    cmp dword [prompt_craft_i], 0xFFFFFFFF
    je .no_enter_edge
    ; Begin cutscene!
    mov byte [cutscene_state], 1
    mov dword [cutscene_timer], 0
    ; Save start position
    fld dword [player_x]
    fstp dword [cam_start_x]
    fld dword [player_y]
    fstp dword [cam_start_y]
    fld dword [player_a]
    fstp dword [cam_start_a]
    ; Look up target seat
    mov eax, [prompt_craft_i]
    fld dword [seat_x + eax*4]
    fstp dword [cam_target_x]
    fld dword [seat_y + eax*4]
    fstp dword [cam_target_y]
    fld dword [seat_a + eax*4]
    fstp dword [cam_target_a]
.no_enter_edge:
    mov byte [prev_space_enter], cl

.cutscene_skip_input:
    ; Always update space edge state regardless of cutscene mode
    invoke GetAsyncKeyState, 0x20
    test eax, 0x8000
    setnz cl
    mov byte [prev_space_enter], cl
    cmp byte [cutscene_state], 0
    jne .skip_all_input
    invoke GetAsyncKeyState, 0x25 ; VK_LEFT
    test eax, 0x8000
    jnz .is_left
    invoke GetAsyncKeyState, 0x41 ; 'A' key
    test eax, 0x8000
    jz .no_left
.is_left:
    fld dword [player_a]
    fsub dword [player_rot_speed]
    fstp dword [player_a]
.no_left:

    invoke GetAsyncKeyState, 0x27 ; VK_RIGHT
    test eax, 0x8000
    jnz .is_right
    invoke GetAsyncKeyState, 0x44 ; 'D' key
    test eax, 0x8000
    jz .no_right
.is_right:
    fld dword [player_a]
    fadd dword [player_rot_speed]
    fstp dword [player_a]
.no_right:

    fld dword [player_a]
    fsincos

    invoke GetAsyncKeyState, 0x26 ; VK_UP
    test eax, 0x8000
    jnz .is_up
    invoke GetAsyncKeyState, 0x57 ; 'W' key
    test eax, 0x8000
    jz .no_up
.is_up:
    fld st1
    fmul dword [player_speed]
    fadd dword [temp_chk_x]
    fstp dword [temp_chk_x]
    fld st0
    fmul dword [player_speed]
    fadd dword [temp_chk_y]
    fstp dword [temp_chk_y]
    fld dword [head_bob]
    fadd dword [c_bob_step]
    fstp dword [head_bob]
.no_up:

    invoke GetAsyncKeyState, 0x28 ; VK_DOWN
    test eax, 0x8000
    jnz .is_down
    invoke GetAsyncKeyState, 0x53 ; 'S' key
    test eax, 0x8000
    jz .no_down
.is_down:
    fld st1
    fmul dword [player_speed]
    fld dword [temp_chk_x]
    fsubrp st1, st0
    fstp dword [temp_chk_x]
    fld st0
    fmul dword [player_speed]
    fld dword [temp_chk_y]
    fsubrp st1, st0
    fstp dword [temp_chk_y]
    fld dword [head_bob]
    fadd dword [c_bob_step]
    fstp dword [head_bob]
.no_down:
    fstp st0
    fstp st0

    call CheckMazeCollision
    cmp byte [collision], 1
    je .collision_fail
    call CheckCraftCollision
    cmp byte [collision], 1
    je .collision_fail
    
.valid_move:
    fld dword [temp_chk_x]
    fstp dword [player_x]
    fld dword [temp_chk_y]
    fstp dword [player_y]
.collision_fail:

    ; Footprint Placement Check
    fld dword [player_x]
    fsub dword [last_foot_x]
    fmul st0, st0
    fld dword [player_y]
    fsub dword [last_foot_y]
    fmul st0, st0
    faddp st1, st0
    fcomp dword [c_foot_step_sq]
    fnstsw ax
    sahf
    jbe .no_new_footprint
    mov eax, [footprint_idx]
    lea edx, [eax + eax*2]
    fld dword [player_x]
    fstp dword [footprints + edx*4]
    fld dword [player_y]
    fstp dword [footprints + edx*4 + 4]
    mov dword [footprints + edx*4 + 8], 0x3F800000
    inc eax
    and eax, 7
    mov [footprint_idx], eax
    fld dword [player_x]
    fstp dword [last_foot_x]
    fld dword [player_y]
    fstp dword [last_foot_y]
.no_new_footprint:

    ; Pulse Radius Updating
    mov ecx, 0
.update_pulses:
    lea edx, [ecx + ecx*2]
    fld dword [pulse_data + edx*4]
    fadd dword [pulse_speed]
    fld dword [pulse_data + edx*4 + 8]
    fcomp dword [c_0_5]
    fnstsw ax
    sahf
    jbe .not_fast
    fadd dword [pulse_speed]
.not_fast:
    fstp dword [pulse_data + edx*4]
    inc ecx
    cmp ecx, 4
    jl .update_pulses

    ; Toggle Logic
    invoke GetAsyncKeyState, 0x10 ; VK_SHIFT
    test eax, 0x8000
    setnz bl
    test bl, bl
    jz .shift_up
    cmp byte [prev_shift], 0
    jne .shift_done
    xor byte [glow_toggled], 1
    jmp .shift_done
.shift_up:
.shift_done:
    mov byte [prev_shift], bl

    mov dword [glow_active_float], 0
    cmp byte [glow_toggled], 1
    jne .glow_done
    mov dword [glow_active_float], 0x3F800000 ; 1.0 float
.glow_done:

    ; Sonar Input Logic
    invoke GetAsyncKeyState, 0xA2 ; VK_LCONTROL
    test eax, 0x8000
    setnz bl
    
    test bl, bl
    jz .space_up
    inc dword [pulse_charge]
    fild dword [pulse_charge]
    fdiv dword [float_30_0]
    fstp dword [charge_float]
    jmp .no_space_trigger
.space_up:
    mov dword [charge_float], 0
    cmp byte [prev_space], 1
    jne .no_space_trigger
    mov eax, [pulse_index]
    lea edx, [eax + eax*2]
    mov dword [pulse_data + edx*4], 0
    fld dword [float_1_0]
    fstp dword [pulse_data + edx*4 + 4]
    cmp dword [pulse_charge], 30
    jl .normal_pulse
    fld dword [float_1_0]
    fstp dword [pulse_data + edx*4 + 8]
    mov dword [vine_glow], 0x3F800000 ; 1.0 float
    jmp .pulse_done
.normal_pulse:
    mov dword [pulse_data + edx*4 + 8], 0
.pulse_done:
    mov dword [sub_env], 0x3F800000 ; trigger sub-bass thud!
    mov dword [pulse_charge], 0
    inc eax
    and eax, 3
    mov [pulse_index], eax
    mov dword [heartbeat_timer], 0
.no_space_trigger:
    mov byte [prev_space], bl

    ; Heartbeat Logic
    cmp dword [glow_active_float], 0
    jne .reset_heartbeat
    inc dword [heartbeat_timer]
    cmp dword [heartbeat_timer], 120
    je .heartbeat_pulse1
    cmp dword [heartbeat_timer], 130
    je .heartbeat_pulse2
    jmp .done_heartbeat
.reset_heartbeat:
    mov dword [heartbeat_timer], 0
    jmp .done_heartbeat
.heartbeat_pulse1:
    fld dword [float_0_3]
    mov eax, [pulse_index]
    lea edx, [eax + eax*2]
    mov dword [pulse_data + edx*4], 0
    fstp dword [pulse_data + edx*4 + 4]
    mov dword [pulse_data + edx*4 + 8], 0
    inc eax
    and eax, 3
    mov [pulse_index], eax
    jmp .done_heartbeat
.heartbeat_pulse2:
    fld dword [float_0_3]
    mov eax, [pulse_index]
    lea edx, [eax + eax*2]
    mov dword [pulse_data + edx*4], 0
    fstp dword [pulse_data + edx*4 + 4]
    mov dword [pulse_data + edx*4 + 8], 0
    inc eax
    and eax, 3
    mov [pulse_index], eax
    mov dword [heartbeat_timer], 0
.done_heartbeat:

.skip_all_input:

    invoke QueryPerformanceCounter, t1
    fild qword [t1]
    fild qword [t0]
    fsubp st1, st0
    fild qword [freq]
    fdivp st1, st0
    fstp dword [time_float]

    push [time_float]
    push [time_loc]
    call [glUniform1f]

    fld dword [head_bob]
    fsin
    fmul dword [c_0_02]
    fstp dword [head_bob_height]
    
    push [head_bob_height]
    push [head_bob_loc]
    call [glUniform1f]

    push [player_a]
    push [player_y]
    push [player_x]
    push [player_pos_loc]
    call [glUniform3f]

    push pulse_data
    push 4
    push [pulses_loc]
    call [glUniform3fv]
    
    push [glow_active_float]
    push [glow_active_loc]
    call [glUniform1f]

    push [screen_hf]
    push [screen_wf]
    push [res_loc]
    call [glUniform2f]
    
    push [vine_glow]
    push [vine_glow_loc]
    call [glUniform1f]

    push footprints
    push 8
    push [footprints_loc]
    call [glUniform3fv]
    
    ; Decay footprints
    mov ecx, 0
.decay_foot:
    lea edx, [ecx + ecx*2]
    fld dword [footprints + edx*4 + 8]
    fmul dword [c_foot_decay]
    fstp dword [footprints + edx*4 + 8]
    inc ecx
    cmp ecx, 8
    jl .decay_foot
    
    fld dword [vine_glow]
    fmul dword [c_vine_decay]
    fstp dword [vine_glow]
    
    ; Text Alpha Logic
    cmp byte [radio_playing], 1
    jne .fade_text
    fld dword [text_alpha]
    fadd dword [c_alpha_fade]
    fstp dword [text_alpha]
    jmp .clamp_alpha
.fade_text:
    fld dword [text_alpha]
    fsub dword [c_alpha_fade]
    fstp dword [text_alpha]
.clamp_alpha:
    fld dword [text_alpha]
    fcomp dword [c_1_0]
    fnstsw ax
    sahf
    jbe .not_over_1
    mov dword [text_alpha], 0x3F800000
.not_over_1:
    fld dword [text_alpha]
    fcomp dword [c_0_0]
    fnstsw ax
    sahf
    jae .not_under_0
    mov dword [text_alpha], 0
.not_under_0:

    push dword [text_alpha]
    push dword [text_alpha_loc]
    call [glUniform1f]

    push dword [door_open_f]
    push dword [door_open_loc]
    call [glUniform1f]

    push dword [cutscene_timer]
    push dword [cutscene_loc]
    call [glUniform1f]

    push dword [prompt_craft_i]
    push dword [prompt_craft_loc]
    call [glUniform1i]

    invoke glRects, -1, -1, 1, 1
    invoke SwapBuffers, [hdc]
    
    ; Audio Polling
    mov eax, [whdr1 + 16]
    test eax, 1
    jz .chk_whdr2
    mov esi, audio_buffer1
    call GenerateAudioBlock
    invoke waveOutWrite, [hwaveout], whdr1, 32
.chk_whdr2:
    mov eax, [whdr2 + 16]
    test eax, 1
    jz .audio_poll_done
    mov esi, audio_buffer2
    call GenerateAudioBlock
    invoke waveOutWrite, [hwaveout], whdr2, 32
.audio_poll_done:

    invoke Sleep, 16
    jmp .msg_loop

.exit:
    invoke waveOutReset, [hwaveout]
    invoke waveOutClose, [hwaveout]
    invoke wglMakeCurrent, 0, 0
    invoke wglDeleteContext, [hrc]
    invoke ReleaseDC, [hwnd], [hdc]
    invoke ExitProcess, 0

proc WindowProc hwnd, wmsg, wparam, lparam
    cmp [wmsg], WM_DESTROY
    je .wmdestroy
    cmp [wmsg], WM_KEYDOWN
    je .wmkeydown
    
  .defwndproc:
    invoke DefWindowProc, [hwnd], [wmsg], [wparam], [lparam]
    ret

  .wmdestroy:
    invoke PostQuitMessage, 0
    xor eax, eax
    ret

  .wmkeydown:
    cmp [wparam], VK_ESCAPE
    je .do_exit
    cmp [wparam], 0x52 ; 'R' key
    jne .defwndproc
    call TriggerRadioMessage
    xor eax, eax
    ret
  .do_exit:
    invoke PostQuitMessage, 0
    xor eax, eax
    ret
endp

section '.idata' import data readable writeable
    library kernel32, 'KERNEL32.DLL',\
            user32, 'USER32.DLL',\
            gdi32, 'GDI32.DLL',\
            opengl32, 'OPENGL32.DLL',\
            winmm, 'WINMM.DLL',\
            ole32, 'OLE32.DLL'

    import kernel32,\
           GetModuleHandle, 'GetModuleHandleA',\
           ExitProcess, 'ExitProcess',\
           Sleep, 'Sleep',\
           QueryPerformanceCounter, 'QueryPerformanceCounter',\
           QueryPerformanceFrequency, 'QueryPerformanceFrequency',\
           CreateFile, 'CreateFileA',\
           ReadFile, 'ReadFile',\
           CloseHandle, 'CloseHandle',\
           GetFileSize, 'GetFileSize'

    import ole32,\
           CoInitialize, 'CoInitialize',\
           CoCreateInstance, 'CoCreateInstance'

    import user32,\
           RegisterClassEx, 'RegisterClassExA',\
           CreateWindowEx, 'CreateWindowExA',\
           DefWindowProc, 'DefWindowProcA',\
           PeekMessage, 'PeekMessageA',\
           TranslateMessage, 'TranslateMessage',\
           DispatchMessage, 'DispatchMessageA',\
           LoadCursor, 'LoadCursorA',\
           GetAsyncKeyState, 'GetAsyncKeyState',\
           GetSystemMetrics, 'GetSystemMetrics',\
           GetDC, 'GetDC',\
           ReleaseDC, 'ReleaseDC',\
           PostQuitMessage, 'PostQuitMessage',\
           MessageBoxA, 'MessageBoxA',\
           DrawTextA, 'DrawTextA'

    import gdi32,\
           ChoosePixelFormat, 'ChoosePixelFormat',\
           SetPixelFormat, 'SetPixelFormat',\
           SwapBuffers, 'SwapBuffers',\
           CreateCompatibleDC, 'CreateCompatibleDC',\
           CreateDIBSection, 'CreateDIBSection',\
           CreateFontA, 'CreateFontA',\
           SelectObject, 'SelectObject',\
           SetTextColor, 'SetTextColor',\
           SetBkColor, 'SetBkColor',\
           SetBkMode, 'SetBkMode',\
           DeleteObject, 'DeleteObject',\
           DeleteDC, 'DeleteDC'

    import opengl32,\
           wglCreateContext, 'wglCreateContext',\
           wglMakeCurrent, 'wglMakeCurrent',\
           wglDeleteContext, 'wglDeleteContext',\
           wglGetProcAddress, 'wglGetProcAddress',\
           glRects, 'glRects',\
           glGenTextures, 'glGenTextures',\
           glBindTexture, 'glBindTexture',\
           glTexImage2D, 'glTexImage2D',\
           glTexParameteri, 'glTexParameteri',\
           glEnable, 'glEnable',\
           glDisable, 'glDisable'

    import winmm,\
           waveOutOpen, 'waveOutOpen',\
           waveOutPrepareHeader, 'waveOutPrepareHeader',\
           waveOutWrite, 'waveOutWrite',\
           waveOutReset, 'waveOutReset',\
           waveOutClose, 'waveOutClose'
