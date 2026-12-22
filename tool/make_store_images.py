"""Gera as imagens da loja do OrganEasy (iPhone 6,9" e iPad 13") nos idiomas de CAPTIONS.

Uso: python3 -I tool/make_store_images.py <raw_dir> <out_dir> <caption_bin>

<raw_dir>/<idioma>_<aparelho>_<cena>.png vem de OrganEasyUITests/StoreCaptureTests
(CAPTURE_PREFIX = <idioma>_<iphone|ipad13>). <caption_bin> desenha o título com o texto do
macOS (`protectcall/app/tool/caption.swift` compilado).

Formato: verde do ícone, título branco de benefício em até 2 linhas e o aparelho grande,
cortado embaixo; o porta-moedas do ícone aparece na primeira e na última. Sem preço nem "grátis".
"""
import os
import subprocess
import sys
import tempfile

from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ART = os.path.join(ROOT, 'OrganEasyiOS/Resources/Assets.xcassets/LaunchArt.imageset/launch@3x.png')
SCENES = ['1_home', '2_ia', '4_grafico', '5_chat', '6_invest']
WITH_ART = {'1_home', '6_invest'}
TOP, BOTTOM = (17, 162, 73), (5, 92, 40)
CAPTIONS = {
    'pt-BR': ['Saiba quanto sobra\nno fim do mês', 'Veja o que vence\nantes de vencer', 'Compare seus gastos\nmês a mês', 'Pergunte sobre\nsuas contas', 'Ranking de ativos\npara o seu perfil'],
    'en': ['Know what’s left\neach month', 'See what’s due\nbefore it’s due', 'Compare spending\nmonth by month', 'Ask about\nyour bills', 'Assets ranked\nfor your profile'],
    'es': ['Sabe cuánto te queda\ncada mes', 'Mira qué vence\nantes de que venza', 'Compara tus gastos\nmes a mes', 'Pregunta sobre\ntus cuentas', 'Ranking de activos\nsegún tu perfil'],
    'fr': ['Sachez ce qu’il reste\nchaque mois', 'Voyez les échéances\nà temps', 'Comparez vos dépenses\nmois par mois', 'Posez vos questions\nsur vos factures', 'Actifs classés\nselon votre profil'],
    'it': ['Scopri quanto resta\nogni mese', 'Vedi le scadenze\nin anticipo', 'Confronta le spese\nmese per mese', 'Chiedi delle\ntue bollette', 'Classifica titoli\nper il tuo profilo'],
}
TARGETS = [('iphone', 'iphone_6.9', (1320, 2868)), ('ipad13', 'ipad_13', (2064, 2752))]


def gradient(size):
    column = Image.new('RGB', (1, size[1]))
    for y in range(size[1]):
        t = y / (size[1] - 1)
        column.putpixel((0, y), tuple(int(TOP[i] + (BOTTOM[i] - TOP[i]) * t) for i in range(3)))
    return column.resize(size)


def mask(size, radius):
    m = Image.new('L', size, 0)
    ImageDraw.Draw(m).rounded_rectangle([0, 0, size[0] - 1, size[1] - 1], radius, fill=255)
    return m


def caption(bin_path, text, width, size, lang):
    fd, path = tempfile.mkstemp(suffix='.png')
    os.close(fd)
    subprocess.run([bin_path, path, str(width), str(size), lang, text], check=True, capture_output=True, timeout=120)
    img = Image.open(path).convert('RGBA')
    os.remove(path)
    return img


def compose(shot, size, scene, text, lang, bin_path, tablet):
    w, h = size
    out = gradient(size)
    cap = caption(bin_path, text, int(w * 0.88), int(w * (0.060 if tablet else 0.088)), lang)
    top = int(h * 0.055)
    out.paste(cap, ((w - cap.width) // 2, top), cap)
    dev_w = int(w * (0.78 if tablet else 0.80))
    bezel = int(dev_w * (0.025 if tablet else 0.035))
    scr_w = dev_w - 2 * bezel
    scr_h = int(shot.height * scr_w / shot.width)
    dx, dy = (w - dev_w) // 2, top + cap.height + int(h * 0.04)
    r = int(dev_w * (0.05 if tablet else 0.13))
    out.paste(Image.new('RGB', (dev_w, scr_h + 2 * bezel), (18, 20, 26)), (dx, dy), mask((dev_w, scr_h + 2 * bezel), r))
    out.paste(shot.resize((scr_w, scr_h), Image.LANCZOS), (dx + bezel, dy + bezel), mask((scr_w, scr_h), r - bezel))
    if scene in WITH_ART:
        art = Image.open(ART).convert('RGBA')
        art = art.crop(art.getchannel('A').point(lambda v: 255 if v > 20 else 0).getbbox())
        aw = int(w * (0.34 if tablet else 0.46))
        art = art.resize((aw, int(art.height * aw / art.width)), Image.LANCZOS)
        out.paste(art, (w - aw - int(w * 0.03), h - art.height - int(h * 0.02)), art)
    return out


def clean_status_bar(shot):
    """Tira a data da barra do iPad (sai no idioma do simulador); hora e bateria ficam."""
    x0, x1, h = int(shot.width * 0.052), int(shot.width * 0.40), int(shot.height * 0.018)
    shot.paste(shot.crop((x1, 0, x1 + 1, h)).resize((x1 - x0, h)), (x0, 0))
    return shot


def main(raw_dir, out_dir, bin_path):
    for lang, titles in CAPTIONS.items():
        for device, folder, size in TARGETS:
            for n, (scene, title) in enumerate(zip(SCENES, titles), 1):
                src = os.path.join(raw_dir, f'{lang}_{device}_{scene}.png')
                if not os.path.exists(src):
                    print('falta', src)
                    continue
                shot = Image.open(src).convert('RGB')
                if device == 'ipad13':
                    shot = clean_status_bar(shot)
                os.makedirs(os.path.join(out_dir, lang, folder), exist_ok=True)
                compose(shot, size, scene, title, lang.split('-')[0], bin_path, device == 'ipad13').save(
                    os.path.join(out_dir, lang, folder, f'{n:02d}.png'))


if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2], sys.argv[3])
