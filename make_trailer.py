#!/usr/bin/env python3
"""
Promo video (trailer) for Google Play / YouTube, 1080x1920, from screen recordings of the app.

    python3 make_trailer.py <clips dir> <out.mp4>

Each segment: a background (gradient + headline) rendered by headless Chrome, the clip inside a
phone frame, then a frame overlay with rounded corners. Segments are joined with fades.
Edit SEGMENTS to change texts, clips or timings.
"""
import html
import pathlib
import subprocess
import sys
import tempfile

CLIPS = pathlib.Path(sys.argv[1]).resolve()
OUT = pathlib.Path(sys.argv[2]).resolve()
ICON = pathlib.Path('/home/iqabbal/Desktop/flash-card-react-native-app/assets/images/icon.png')
WORK = pathlib.Path(tempfile.mkdtemp(prefix='trailer-', dir=sys.argv[3] if len(sys.argv) > 3 else None))
FADE = 0.4
INK, INDIGO = '#1E1B4B', '#4F46E5'
# Screen area of the phone in the 1080x1920 frame.
PX, PY, PW, PH, BEZEL, RADIUS = 200, 560, 680, 1175, 22, 58
SX, SY, SW, SH = PX + BEZEL, PY + BEZEL, PW - 2 * BEZEL, PH - 2 * BEZEL

# (clip, start s, end s, speed, headline, highlighted part, background top, bottom)
SEGMENTS = [
    ('c1-flash.mp4', 0.3, 7.6, 1.0, 'Des cartes avec des images', 'avec des images', '#EEF2FF', '#C7D2FE'),
    ('c2-qcm.mp4', 0.6, 6.4, 1.0, 'Testez-vous en QCM', 'QCM', '#DCFCE7', '#BBF7D0'),
    ('c3-write.mp4', 0.6, 8.4, 1.0, 'Écrivez les mots', 'Écrivez', '#E0F2FE', '#BAE6FD'),
    ('c4-match.mp4', 0.4, 9.0, 1.2, 'Associez les paires', 'paires', '#FCE7F3', '#FBCFE8'),
    ('c5-ai.mp4', 0.5, 17.0, 1.8, 'L’IA traduit pour vous', 'L’IA', '#EDE9FE', '#DDD6FE'),
    ('notif.mp4', 2.5, 15.0, 1.5, 'Un mot qui arrive tout seul', 'tout seul', '#FFEDD5', '#FED7AA'),
    ('c7-home.mp4', 0.8, 10.6, 1.3, 'Suivez vos progrès', 'progrès', '#CCFBF1', '#99F6E4'),
]

HEAD = """<!doctype html><html><head><meta charset="utf-8">
<link href="https://fonts.googleapis.com/css2?family=Nunito:wght@600;800;900&display=block" rel="stylesheet">
<style>html,body{{margin:0;width:1080px;height:1920px;overflow:hidden;font-family:'Nunito','Ubuntu Sans',sans-serif}}
{css}</style></head><body>{body}</body></html>"""


def chrome(page: str, out: pathlib.Path, transparent=False):
    src = WORK / (out.stem + '.html')
    src.write_text(page)
    cmd = ['google-chrome', '--headless=new', '--disable-gpu', '--hide-scrollbars',
           '--allow-file-access-from-files', '--virtual-time-budget=8000',
           '--window-size=1080,1920', f'--screenshot={out}', src.as_uri()]
    if transparent:
        cmd.insert(3, '--default-background-color=00000000')
    subprocess.run(cmd, check=True, capture_output=True)


def background(i, headline, accent, top, bottom):
    h = html.escape(headline).replace(html.escape(accent), f'<em>{html.escape(accent)}</em>', 1)
    css = f"""body{{background:linear-gradient(180deg,{top},{bottom})}}
      h1{{position:absolute;top:150px;left:60px;right:60px;margin:0;font-size:96px;line-height:1.05;
          font-weight:900;text-align:center;color:{INK};letter-spacing:-1px}}
      h1 em{{font-style:normal;color:{INDIGO}}}
      .phone{{position:absolute;left:{PX}px;top:{PY}px;width:{PW}px;height:{PH}px;border-radius:76px;
          background:#0F172A;box-shadow:0 40px 80px rgba(30,27,75,.35)}}"""
    out = WORK / f'bg{i}.png'
    chrome(HEAD.format(css=css, body=f'<h1>{h}</h1><div class="phone"></div>'), out)
    return out


def ring():
    # Covers the corners of the clip so the screen looks rounded, plus the bezel.
    css = f""".s{{position:absolute;left:{SX}px;top:{SY}px;width:{SW}px;height:{SH}px;border-radius:{RADIUS}px;
          box-shadow:0 0 0 {BEZEL + 4}px #0F172A}}
          .o{{position:absolute;left:{PX - 30}px;top:{PY - 30}px;width:{PW + 60}px;height:{PH + 60}px;
          border-radius:100px;box-shadow:0 0 0 40px transparent}}"""
    out = WORK / 'ring.png'
    chrome(HEAD.format(css=css, body='<div class="s"></div>'), out, transparent=True)
    return out


def card(name, title, subtitle):
    css = f"""body{{background:linear-gradient(180deg,#4F46E5,#1E1B4B);display:flex;flex-direction:column;
          align-items:center;justify-content:center;color:#fff;text-align:center}}
          img{{width:300px;height:300px;border-radius:68px;box-shadow:0 30px 60px rgba(0,0,0,.35)}}
          h1{{margin:60px 0 0;font-size:130px;font-weight:900;letter-spacing:-2px}}
          p{{margin:24px 80px 0;font-size:56px;font-weight:700;color:#C7D2FE;line-height:1.2}}"""
    body = (f'<img src="{ICON.as_uri()}"><h1>{html.escape(title)}</h1>'
            f'<p>{html.escape(subtitle)}</p>')
    out = WORK / f'{name}.png'
    chrome(HEAD.format(css=css, body=body), out)
    return out


def ffmpeg(*args):
    subprocess.run(['ffmpeg', '-loglevel', 'error', '-y', *args], check=True)


def still(png, seconds, out):
    ffmpeg('-loop', '1', '-framerate', '30', '-t', str(seconds), '-i', str(png), '-vf', 'fps=30,format=yuv420p',
           '-c:v', 'libx264', '-pix_fmt', 'yuv420p', str(out))
    return out


def segment(i, clip, start, end, speed, headline, accent, top, bottom, frame):
    bg = background(i, headline, accent, top, bottom)
    out = WORK / f'seg{i}.mp4'
    length = (end - start) / speed
    ffmpeg('-loop', '1', '-framerate', '30', '-i', str(bg), '-ss', str(start), '-to', str(end), '-i', str(CLIPS / clip),
           '-loop', '1', '-framerate', '30', '-i', str(frame),
           '-filter_complex',
           f'[1:v]setpts=(PTS-STARTPTS)/{speed},scale={SW}:{SH},fps=30[c];'
           f'[0:v][c]overlay={SX}:{SY}:shortest=1[a];[a][2:v]overlay=0:0,format=yuv420p[v]',
           '-map', '[v]', '-t', f'{length:.2f}', '-c:v', 'libx264', '-pix_fmt', 'yuv420p', str(out))
    return out, length


def main():
    frame = ring()
    parts = [(still(card('intro', 'WordNest', 'Apprenez l’anglais avec des images'), 2.6,
                    WORK / 'intro.mp4'), 2.6)]
    for i, seg in enumerate(SEGMENTS):
        parts.append(segment(i, *seg, frame))
    parts.append((still(card('outro', 'WordNest', 'Gratuit sur Google Play'), 3.2,
                        WORK / 'outro.mp4'), 3.2))
    # Join with fades.
    inputs, chain, offset, last = [], '', 0.0, 'n0'
    for k, (path, _) in enumerate(parts):
        inputs += ['-i', str(path)]
        chain += f'[{k}:v]fps=30,settb=AVTB,format=yuv420p[n{k}];'
    for k in range(1, len(parts)):
        offset += parts[k - 1][1] - FADE
        label = f'x{k}'
        chain += f'[{last}][n{k}]xfade=transition=fade:duration={FADE}:offset={offset:.2f}[{label}];'
        last = label
    total = sum(p[1] for p in parts) - FADE * (len(parts) - 1)
    ffmpeg(*inputs, '-f', 'lavfi', '-t', f'{total:.2f}', '-i', 'anullsrc=r=44100:cl=stereo',
           '-filter_complex', chain.rstrip(';'), '-map', f'[{last}]', '-map', f'{len(parts)}:a',
           '-c:v', 'libx264', '-crf', '18', '-pix_fmt', 'yuv420p', '-c:a', 'aac', '-shortest',
           '-movflags', '+faststart', str(OUT))
    print(OUT, f'{total:.1f}s')


main()
