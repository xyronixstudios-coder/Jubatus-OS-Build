-- Jubatus Boot Theme - Advanced Glitch Effect
-- RGB Shift, Slicing, Jitter, Scanlines

window_width = Window:GetWidth()
window_height = Window:GetHeight()

-- Arka plan
background = Image.New(window_width, window_height)
background:Fill(0x0a, 0x0a, 0x0f)
bg_sprite = Sprite.New(background)
bg_sprite:SetZ(-100)

-- Logo yükle
logo_file = "logo.png"
logo_image = Image.New(logo_file)
logo_w = logo_image:GetWidth()
logo_h = logo_image:GetHeight()

-- Logoyu ortala
logo_x = (window_width - logo_w) / 2
logo_y = (window_height - logo_h) / 2

current_progress = 0
frame_count = 0
glitch_active = false
glitch_timer = 0

-- Küçük turuncu glow
function create_small_glow()
    local glow_size = 20
    local glow = Image.New(logo_w + glow_size * 2, logo_h + glow_size * 2)
    
    for y = 0, glow:GetHeight() - 1 do
        for x = 0, glow:GetWidth() - 1 do
            local dx = x - (glow:GetWidth() / 2)
            local dy = y - (glow:GetHeight() / 2)
            local dist = math.sqrt(dx * dx + dy * dy)
            local max_dist = glow:GetWidth() / 2
            
            if dist < max_dist then
                local alpha = 150 * (1 - dist / max_dist)
                if alpha > 0 then
                    glow:SetPixel(x, y, 255, 165, 0, alpha)
                end
            end
        end
    end
    
    return glow
end

glow_image = create_small_glow()
glow_sprite = Sprite.New(glow_image)
glow_sprite:SetPosition(logo_x - 20, logo_y - 20)
glow_sprite:SetZ(5)

-- Ana logo sprite
main_logo_sprite = Sprite.New(logo_image)
main_logo_sprite:SetPosition(logo_x, logo_y)
main_logo_sprite:SetZ(10)

-- RGB Katmanları (başlangıçta gizli)
red_layer_sprite = Sprite.New(logo_image)
red_layer_sprite:SetPosition(logo_x, logo_y)
red_layer_sprite:SetZ(9)
red_layer_sprite:SetOpacity(0)

blue_layer_sprite = Sprite.New(logo_image)
blue_layer_sprite:SetPosition(logo_x, logo_y)
blue_layer_sprite:SetZ(9)
blue_layer_sprite:SetOpacity(0)

-- Progress bar
progress_bar_width = 500
progress_bar_height = 6
progress_bar_x = (window_width - progress_bar_width) / 2
progress_bar_y = logo_y + logo_h + 80

-- Scanlines oluştur
function create_scanlines()
    local scanlines = Image.New(window_width, window_height)
    
    for y = 0, window_height - 1, 2 do
        for x = 0, window_width - 1 do
            scanlines:SetPixel(x, y, 0, 0, 0, 30)
        end
    end
    
    return scanlines
end

scanlines_image = create_scanlines()
scanlines_sprite = Sprite.New(scanlines_image)
scanlines_sprite:SetZ(50)
scanlines_sprite:SetOpacity(0)

-- Noise oluştur
function create_noise()
    local noise = Image.New(window_width, window_height)
    
    for y = 0, window_height - 1 do
        for x = 0, window_width - 1 do
            if math.random() < 0.05 then
                local brightness = math.random(50, 150)
                noise:SetPixel(x, y, brightness, brightness, brightness, 100)
            end
        end
    end
    
    return noise
end

noise_image = create_noise()
noise_sprite = Sprite.New(noise_image)
noise_sprite:SetZ(51)
noise_sprite:SetOpacity(0)

-- Glitch başlat/durdur
function trigger_glitch()
    glitch_active = true
    glitch_timer = frame_count
end

-- Glitch uygula
function apply_glitch_effect(progress)
    if not glitch_active then
        -- Normal durum
        main_logo_sprite:SetPosition(logo_x, logo_y)
        red_layer_sprite:SetOpacity(0)
        blue_layer_sprite:SetOpacity(0)
        scanlines_sprite:SetOpacity(0)
        noise_sprite:SetOpacity(0)
        return
    end
    
    local glitch_duration = frame_count - glitch_timer
    
    -- 15-30 frame arasında glitch devam etsin
    if glitch_duration > 25 then
        glitch_active = false
        main_logo_sprite:SetPosition(logo_x, logo_y)
        red_layer_sprite:SetOpacity(0)
        blue_layer_sprite:SetOpacity(0)
        scanlines_sprite:SetOpacity(0)
        noise_sprite:SetOpacity(0)
        return
    end
    
    -- Glitch şiddeti progress ile artar
    local intensity = progress * 2
    
    -- RGB Shift
    local shift_amount = 3 + intensity * 5
    local red_offset_x = shift_amount
    local blue_offset_x = -shift_amount
    local red_offset_y = (math.random() - 0.5) * 4
    local blue_offset_y = (math.random() - 0.5) * 4
    
    red_layer_sprite:SetPosition(logo_x + red_offset_x, logo_y + red_offset_y)
    blue_layer_sprite:SetPosition(logo_x + blue_offset_x, logo_y + blue_offset_y)
    
    -- Renk filtreleme (basit opacity ile)
    red_layer_sprite:SetOpacity(180)
    blue_layer_sprite:SetOpacity(180)
    
    -- Ana logoda hafif jitter
    local jitter_x = (math.random() - 0.5) * intensity * 3
    local jitter_y = (math.random() - 0.5) * intensity * 2
    main_logo_sprite:SetPosition(logo_x + jitter_x, logo_y + jitter_y)
    
    -- Scanlines ve noise göster
    scanlines_sprite:SetOpacity(60 + math.random() * 40)
    noise_sprite:SetOpacity(30 + math.random() * 30)
    
    -- Bazen ekranı hafif kaydır (skew efekti simülasyonu)
    if math.random() < 0.3 then
        local skew = (math.random() - 0.5) * intensity * 10
        main_logo_sprite:SetPosition(logo_x + skew, logo_y)
    end
end

-- Progress güncelleme
fun update_progress(progress)
    current_progress = progress
    
    -- Progress bar
    local bar_bg = Image.New(progress_bar_width, progress_bar_height)
    bar_bg:Fill(0x2a, 0x2a, 0x3a)
    
    local filled_width = progress_bar_width * progress
    if filled_width > 0 then
        local bar_fill = Image.New(filled_width, progress_bar_height)
        
        for x = 0, filled_width - 1 do
            local ratio = x / filled_width
            local r = 255
            local g = 140 + ratio * 50
            local b = ratio * 50
            bar_fill:FillRectangle(x, 0, 1, progress_bar_height, r, g, b, 255)
        end
        
        bar_bg:Blend(bar_fill, 0, 0)
    end
    
    local bar_sprite = Sprite.New(bar_bg)
    bar_sprite:SetPosition(progress_bar_x, progress_bar_y)
    bar_sprite:SetZ(20)
end

-- Animasyon döngüsü
fun animate()
    frame_count = frame_count + 1
    
    -- Glow pulse
    local pulse = 1.0 + 0.05 * math.sin(frame_count * 0.1)
    glow_sprite:SetScale(pulse, pulse)
    
    -- Rastgele glitch tetikle (sürekli değil!)
    -- İlerleme %20'den fazlaysa ve rastgele şans
    if current_progress > 0.2 and math.random() < 0.02 * current_progress then
        if not glitch_active then
            trigger_glitch()
        end
    end
    
    -- Glitch uygula
    apply_glitch_effect(current_progress)
end

Plymouth.SetBootProgressFunction(update_progress)
Plymouth.SetRefreshFunction(animate)
