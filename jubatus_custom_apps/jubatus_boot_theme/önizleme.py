#!/usr/bin/env python3
"""
Jubatus Plymouth Theme Preview - Advanced Glitch Effect
RGB Shift, Slicing, Jitter, Scanlines
"""

import tkinter as tk
from PIL import Image, ImageTk, ImageDraw, ImageFilter
import math
import random
import time

class PlymouthPreview:
    def __init__(self, root):
        self.root = root
        self.root.title("Jubatus Boot Theme - Glitch Preview")
        self.root.geometry("900x700")
        self.root.configure(bg='#0a0a0f')
        
        # Canvas
        self.canvas = tk.Canvas(root, width=900, height=650, bg='#0a0a0f', highlightthickness=0)
        self.canvas.pack(fill=tk.BOTH, expand=True)
        
        # Değişkenler
        self.progress = 0.0
        self.frame_count = 0
        self.running = False
        self.glitch_active = False
        self.glitch_timer = 0
        
        # Logo yükle
        try:
            self.logo = Image.open("logo.png").convert('RGBA')
            self.logo = self.logo.resize((150, 150), Image.LANCZOS)
        except:
            self.logo = Image.new('RGBA', (150, 150), (66, 133, 244, 255))
            draw = ImageDraw.Draw(self.logo)
            draw.ellipse([10, 10, 140, 140], fill=(66, 133, 244, 255))
        
        self.logo_w, self.logo_h = self.logo.size
        self.center_x = 450
        self.center_y = 300
        
        # Scanlines oluştur
        self.scanlines = Image.new('RGBA', (900, 650), (0, 0, 0, 0))
        draw = ImageDraw.Draw(self.scanlines)
        for y in range(0, 650, 2):
            draw.line([(0, y), (900, y)], fill=(0, 0, 0, 30))
        
        # Noise oluştur
        self.noise = Image.new('RGBA', (900, 650), (0, 0, 0, 0))
        pixels = self.noise.load()
        for y in range(650):
            for x in range(900):
                if random.random() < 0.05:
                    brightness = random.randint(50, 150)
                    pixels[x, y] = (brightness, brightness, brightness, 100)
        
        # Kontrol paneli
        btn_frame = tk.Frame(root, bg='#1a1a2e')
        btn_frame.pack(fill=tk.X, padx=10, pady=5)
        
        tk.Button(btn_frame, text="▶ Başlat", command=self.start, 
                 bg='#ff8c00', fg='white', font=('Arial', 10, 'bold')).pack(side=tk.LEFT, padx=5)
        tk.Button(btn_frame, text="⏸ Durdur", command=self.stop, 
                 bg='#333', fg='white', font=('Arial', 10)).pack(side=tk.LEFT, padx=5)
        tk.Button(btn_frame, text="↺ Sıfırla", command=self.reset, 
                 bg='#333', fg='white', font=('Arial', 10)).pack(side=tk.LEFT, padx=5)
        tk.Button(btn_frame, text="⚡ Manuel Glitch", command=self.manual_glitch, 
                 bg='#ff4444', fg='white', font=('Arial', 10)).pack(side=tk.LEFT, padx=5)
        
        self.progress_label = tk.Label(btn_frame, text="Progress: 0%", 
                                      bg='#1a1a2e', fg='white', font=('Arial', 10))
        self.progress_label.pack(side=tk.RIGHT, padx=10)
        
        self.slider = tk.Scale(btn_frame, from_=0, to=100, orient=tk.HORIZONTAL,
                              bg='#1a1a2e', fg='white', troughcolor='#333',
                              command=self.set_progress)
        self.slider.pack(side=tk.RIGHT, padx=10)
        
    def create_glow(self, size=170, intensity=150):
        """Küçük turuncu glow"""
        glow = Image.new('RGBA', (size, size), (0, 0, 0, 0))
        draw = ImageDraw.Draw(glow)
        
        center = size // 2
        for y in range(size):
            for x in range(size):
                dx = x - center
                dy = y - center
                dist = math.sqrt(dx*dx + dy*dy)
                max_dist = center
                
                if dist < max_dist:
                    alpha = int(intensity * (1 - dist / max_dist))
                    if alpha > 0:
                        glow.putpixel((x, y), (255, 165, 0, alpha))
        
        return glow
    
    def apply_rgb_shift(self, img, shift_amount):
        """RGB Shift efekti - Kırmızı ve Mavi katmanlar"""
        # Kırmızı katman (sağa yukarı)
        red_layer = img.copy()
        red_layer = red_layer.transform(
            img.size,
            Image.AFFINE,
            (1, 0, shift_amount, 0, 1, -shift_amount//2),
            resample=Image.NEAREST
        )
        
        # Mavi katman (sola aşağı)
        blue_layer = img.copy()
        blue_layer = blue_layer.transform(
            img.size,
            Image.AFFINE,
            (1, 0, -shift_amount, 0, 1, shift_amount//2),
            resample=Image.NEAREST
        )
        
        return red_layer, blue_layer
    
    def apply_slicing(self, img, intensity):
        """Dilimleme efekti - Yatay şeritleri kaydır"""
        if intensity < 0.1:
            return img
        
        sliced = img.copy()
        num_slices = random.randint(3, 6)
        slice_height = self.logo_h // num_slices
        
        for i in range(num_slices):
            if random.random() < 0.5:
                y_start = i * slice_height
                y_end = min(y_start + slice_height, self.logo_h)
                
                # Rastgele yatay kaydırma
                offset = int((random.random() - 0.5) * intensity * 30)
                
                # Dilimi kes ve kaydır
                slice_img = img.crop((0, y_start, self.logo_w, y_end))
                sliced.paste(slice_img, (offset, y_start))
        
        return sliced
    
    def create_progress_bar(self, progress, width=500, height=6):
        """Progress bar"""
        bar_bg = Image.new('RGBA', (width, height), (42, 42, 58, 255))
        draw = ImageDraw.Draw(bar_bg)
        
        filled_width = int(width * progress)
        if filled_width > 0:
            for x in range(filled_width):
                ratio = x / filled_width
                r = 255
                g = int(140 + ratio * 50)
                b = int(ratio * 50)
                draw.line([(x, 0), (x, height)], fill=(r, g, b, 255))
        
        return bar_bg
    
    def manual_glitch(self):
        """Manuel glitch tetikle"""
        self.glitch_active = True
        self.glitch_timer = self.frame_count
    
    def draw_frame(self):
        """Frame çiz"""
        self.canvas.delete("all")
        
        # Glow
        pulse = 1.0 + 0.05 * math.sin(self.frame_count * 0.1)
        glow_size = int(170 * pulse)
        glow_img = self.create_glow(glow_size, 150 + 30 * math.sin(self.frame_count * 0.08))
        glow_tk = ImageTk.PhotoImage(glow_img)
        
        glow_x = self.center_x - glow_size // 2
        glow_y = self.center_y - glow_size // 2
        self.canvas.create_image(glow_x, glow_y, anchor=tk.NW, image=glow_tk)
        self.glow_tk = glow_tk  # GC koruması
        
        # Glitch kontrolü
        if self.glitch_active:
            glitch_duration = self.frame_count - self.glitch_timer
            
            if glitch_duration > 25:
                self.glitch_active = False
            else:
                intensity = self.progress * 2
                
                # RGB Shift
                shift = 3 + int(intensity * 5)
                red_layer, blue_layer = self.apply_rgb_shift(self.logo, shift)
                
                # Slicing
                if random.random() < 0.6:
                    main_logo = self.apply_slicing(self.logo, intensity)
                else:
                    main_logo = self.logo
                
                # Jitter
                jitter_x = int((random.random() - 0.5) * intensity * 3)
                jitter_y = int((random.random() - 0.5) * intensity * 2)
                
                # Red layer
                red_tk = ImageTk.PhotoImage(red_layer)
                self.canvas.create_image(
                    self.center_x - 75 + shift + jitter_x, 
                    self.center_y - 75 - shift//2 + jitter_y,
                    anchor=tk.NW, image=red_tk
                )
                self.red_tk = red_tk
                
                # Blue layer
                blue_tk = ImageTk.PhotoImage(blue_layer)
                self.canvas.create_image(
                    self.center_x - 75 - shift + jitter_x,
                    self.center_y - 75 + shift//2 + jitter_y,
                    anchor=tk.NW, image=blue_tk
                )
                self.blue_tk = blue_tk
                
                # Main logo
                main_tk = ImageTk.PhotoImage(main_logo)
                self.canvas.create_image(
                    self.center_x - 75 + jitter_x,
                    self.center_y - 75 + jitter_y,
                    anchor=tk.NW, image=main_tk
                )
                self.main_tk = main_tk
                
                # Scanlines
                scan_alpha = 60 + random.randint(0, 40)
                scanlines_mod = self.scanlines.copy()
                scanlines_mod.putalpha(scan_alpha)
                scan_tk = ImageTk.PhotoImage(scanlines_mod)
                self.canvas.create_image(0, 0, anchor=tk.NW, image=scan_tk)
                self.scan_tk = scan_tk
                
                # Noise
                noise_alpha = 30 + random.randint(0, 30)
                noise_mod = self.noise.copy()
                noise_mod.putalpha(noise_alpha)
                noise_tk = ImageTk.PhotoImage(noise_mod)
                self.canvas.create_image(0, 0, anchor=tk.NW, image=noise_tk)
                self.noise_tk = noise_tk
                
        else:
            # Normal durum
            logo_tk = ImageTk.PhotoImage(self.logo)
            self.canvas.create_image(
                self.center_x - 75,
                self.center_y - 75,
                anchor=tk.NW, image=logo_tk
            )
            self.logo_tk = logo_tk
        
        # Progress bar
        bar_img = self.create_progress_bar(self.progress)
        bar_tk = ImageTk.PhotoImage(bar_img)
        bar_x = self.center_x - 250
        bar_y = self.center_y + 75 + 80
        self.canvas.create_image(bar_x, bar_y, anchor=tk.NW, image=bar_tk)
        self.bar_tk = bar_tk
        
        self.frame_count += 1
        
        if self.running:
            self.progress = min(1.0, self.progress + 0.005)
            self.progress_label.config(text=f"Progress: {int(self.progress * 100)}%")
            
            # Rastgele glitch tetikle
            if self.progress > 0.2 and random.random() < 0.02 * self.progress:
                if not self.glitch_active:
                    self.manual_glitch()
            
            self.root.after(30, self.draw_frame)
    
    def start(self):
        self.running = True
        self.draw_frame()
    
    def stop(self):
        self.running = False
    
    def reset(self):
        self.running = False
        self.progress = 0.0
        self.frame_count = 0
        self.glitch_active = False
        self.progress_label.config(text="Progress: 0%")
        self.draw_frame()
    
    def set_progress(self, value):
        self.progress = int(value) / 100.0
        self.progress_label.config(text=f"Progress: {value}%")
        if not self.running:
            self.draw_frame()

if __name__ == "__main__":
    root = tk.Tk()
    app = PlymouthPreview(root)
    root.mainloop()
