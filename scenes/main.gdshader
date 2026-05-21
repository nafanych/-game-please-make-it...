shader_type canvas_item;

// PSX crunch
uniform sampler2D SCREEN_TEXTURE : hint_screen_texture, filter_nearest;

// Настройки разрешения
uniform int resolution_x = 320;
uniform int resolution_y = 240; 
uniform int color_bit_depth = 4;
uniform float dither_strength = 0.01; // Уменьшено для мягкости

// Настройки дрожания (теперь почти незаметные)
uniform float jitter_amount = 0.002;  // Сильно снижено
uniform float jitter_speed = 0.5;    // Замедлено
uniform float jitter_frequency = 180.0;

// Хроматика и виньетка
uniform float chromatic_aberration_strength : hint_range(0.0, 0.1) = 0.005; // Слегка убавил
uniform float vignette_strength : hint_range(0.0, 1.0) = 0.8;
uniform float vignette_radius : hint_range(0.0, 2.0) = 0.9;

float hash(vec2 p){
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

vec2 psx_jitter(vec2 uv){
    // Замедляем обновление времени для более плавного эффекта
    float t = floor(TIME * jitter_speed * 2.0) / 2.0; 
    
    // Снижаем амплитуду движений
    float h_shake = hash(vec2(floor(uv.y * jitter_frequency), t)) - 0.5;
    h_shake *= jitter_amount * 0.25;
    
    float v_shake = hash(vec2(floor(uv.x * jitter_frequency * 0.4), t)) - 0.5;
    v_shake *= jitter_amount * 0.15;
    
    float micro = hash(uv * 600.0 + t) - 0.5;
    micro *= jitter_amount * 0.05;
    
    return uv + vec2(h_shake + micro, v_shake + micro);
}

void fragment(){
    // Снэп к пиксельной сетке
    vec2 px = vec2(1.0 / float(resolution_x), 1.0 / float(resolution_y));
    vec2 uv = floor(SCREEN_UV / px) * px + px * 0.5;
    
    uv = psx_jitter(uv); 
    
    vec3 col;
    if(chromatic_aberration_strength > 0.001){
        vec2 offset = (uv - 0.5) * chromatic_aberration_strength;
        col.r = texture(SCREEN_TEXTURE, uv + offset).r;
        col.g = texture(SCREEN_TEXTURE, uv).g;
        col.b = texture(SCREEN_TEXTURE, uv - offset).b;
    }else{
        col = texture(SCREEN_TEXTURE, uv).rgb;
    }
    
    // Цветовое сжатие
    float levels = pow(2.0, float(color_bit_depth));
    col = floor(col * levels) / levels;
    
    // Виньетка
    if(vignette_strength > 0.0){
        float dist = distance(SCREEN_UV, vec2(0.5));
        float vignette = 1.0 - vignette_strength * smoothstep(vignette_radius * 0.5, vignette_radius, dist);
        col *= vignette;
    }
    
    // Dither (шум теперь обновляется медленнее)
    if(dither_strength > 0.0){
        float noise = hash(SCREEN_UV * 80.0 + floor(TIME * 5.0));
        col += (noise - 0.5) * dither_strength;
    }
    
    COLOR = vec4(col, 1.0);
}