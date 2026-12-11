import os
from PIL import Image, ImageDraw, ImageFont, ImageFilter

def create_banner(language_code, title_text, tagline_text, output_path):
    width, height = 3840, 2560

    # Create high-res base image
    base = Image.new("RGBA", (width, height), (15, 23, 42, 255))
    draw = ImageDraw.Draw(base)

    # Draw radial/linear gradient background
    for y in range(height):
        r = int(15 + (30 - 15) * (y / height) + 15 * (y / height)**1.5)
        g = int(23 + (27 - 23) * (y / height) + 35 * (y / height)**1.5)
        b = int(42 + (75 - 42) * (y / height) + 90 * (y / height)**1.5)
        draw.line([(0, y), (width, y)], fill=(r, g, b, 255))

    # Add subtle glowing decorative circles in background
    overlay = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    ov_draw = ImageDraw.Draw(overlay)

    ov_draw.ellipse([width - 1200, -400, width + 600, 1400], fill=(59, 130, 246, 35))
    ov_draw.ellipse([-600, height - 1200, 800, height + 600], fill=(147, 51, 234, 30))

    base = Image.alpha_composite(base, overlay)
    draw = ImageDraw.Draw(base)

    # Load App Icon
    icon_path = "ios/Runner/Assets.xcassets/AppIcon.appiconset/weather_fit_logo-1024.png"
    if os.path.exists(icon_path):
        icon = Image.open(icon_path).convert("RGBA")
    else:
        icon = Image.new("RGBA", (1024, 1024), (59, 130, 246, 255))

    icon_size = 560
    icon = icon.resize((icon_size, icon_size), Image.Resampling.LANCZOS)

    card_width = 2400
    card_height = 1300
    card_x = (width - card_width) // 2
    card_y = (height - card_height) // 2 - 100

    # Draw drop shadow for main card
    shadow = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    shadow_draw = ImageDraw.Draw(shadow)
    shadow_rect = [card_x - 30, card_y - 20, card_x + card_width + 30, card_y + card_height + 50]
    shadow_draw.rounded_rectangle(shadow_rect, radius=80, fill=(0, 0, 0, 100))
    shadow = shadow.filter(ImageFilter.GaussianBlur(40))
    base = Image.alpha_composite(base, shadow)
    draw = ImageDraw.Draw(base)

    # Draw main glass card
    card = Image.new("RGBA", (card_width, card_height), (0, 0, 0, 0))
    card_draw = ImageDraw.Draw(card)
    card_draw.rounded_rectangle([0, 0, card_width - 1, card_height - 1], radius=60, fill=(255, 255, 255, 18), outline=(255, 255, 255, 50), width=3)

    base.paste(card, (card_x, card_y), card)

    icon_x = card_x + (card_width - icon_size) // 2
    icon_y = card_y + 160

    mask = Image.new("L", (icon_size, icon_size), 0)
    mask_draw = ImageDraw.Draw(mask)
    mask_draw.rounded_rectangle([0, 0, icon_size, icon_size], radius=120, fill=255)

    icon_bg = Image.new("RGBA", (icon_size, icon_size), (255, 255, 255, 255))
    base.paste(icon_bg, (icon_x, icon_y), mask)
    base.paste(icon, (icon_x, icon_y), mask)

    font_path_bold = "/System/Library/Fonts/HelveticaNeue.ttc"
    font_path_regular = "/Library/Fonts/Arial Unicode.ttf"

    try:
        title_font = ImageFont.truetype(font_path_bold, 140)
        tagline_font = ImageFont.truetype(font_path_regular, 72)
        badge_font = ImageFont.truetype(font_path_bold, 42)
    except Exception:
        title_font = ImageFont.load_default()
        tagline_font = ImageFont.load_default()
        badge_font = ImageFont.load_default()

    badge_text = "WEATHER & OUTFIT ASSISTANT"
    bbox = badge_font.getbbox(badge_text)
    bw = bbox[2] - bbox[0]
    bh = bbox[3] - bbox[1]
    bx = card_x + (card_width - bw) // 2
    by = icon_y + icon_size + 70

    pill_box = [bx - 40, by - 20, bx + bw + 40, by + bh + 25]
    card_draw_direct = ImageDraw.Draw(base)
    card_draw_direct.rounded_rectangle(pill_box, radius=30, fill=(59, 130, 246, 70), outline=(147, 51, 234, 150), width=2)
    card_draw_direct.text((bx, by), badge_text, font=badge_font, fill=(191, 219, 254, 255))

    t_bbox = title_font.getbbox(title_text)
    tw = t_bbox[2] - t_bbox[0]
    tx = card_x + (card_width - tw) // 2
    ty = by + 100
    card_draw_direct.text((tx, ty), title_text, font=title_font, fill=(255, 255, 255, 255))

    tg_bbox = tagline_font.getbbox(tagline_text)
    tgw = tg_bbox[2] - tg_bbox[0]
    tgx = card_x + (card_width - tgw) // 2
    tgy = ty + 180
    card_draw_direct.text((tgx, tgy), tagline_text, font=tagline_font, fill=(226, 232, 240, 255))

    os.makedirs(".artifacts", exist_ok=True)
    # Convert RGBA base to RGB (App Store Connect does not allow alpha channels / transparency)
    rgb_base = Image.new("RGB", (width, height), (15, 23, 42))
    rgb_base.paste(base, (0, 0), base)
    rgb_base.save(output_path, "PNG")
    print(f"Generated (RGB, no alpha): {output_path}")

if __name__ == "__main__":
    banners = [
        ("en", "WeatherFit", "Dress perfectly for every weather condition", ".artifacts/search_banner_en.png"),
        ("nl", "WeatherFit", "Kleed je perfect voor elk type weer", ".artifacts/search_banner_nl.png"),
        ("pl", "WeatherFit", "Ubierz się idealnie na każdą pogodę", ".artifacts/search_banner_pl.png"),
        ("uk", "WeatherFit", "Одягайся ідеально під будь-яку погоду", ".artifacts/search_banner_uk.png"),
    ]

    for lang, title, tagline, path in banners:
        create_banner(lang, title, tagline, path)
