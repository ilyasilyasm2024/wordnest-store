#!/usr/bin/env python3
"""
Store screenshots for Google Play: a headline on top and an app screenshot in a phone frame.

    python3 make_screens.py <raw screenshots dir> <out dir> [fr|de|ar|en]

Each slide is an HTML page rendered by headless Chrome at 1080x1920 (9:16, what Play wants).
Edit SLIDES to change texts, pictures or colors.
"""
import html
import pathlib
import subprocess
import sys
import tempfile

RAW = pathlib.Path(sys.argv[1]).resolve()
OUT = pathlib.Path(sys.argv[2]).resolve()
OUT.mkdir(parents=True, exist_ok=True)
LANG = sys.argv[3] if len(sys.argv) > 3 else 'fr'

# WordNest palette (src/theme/palette.ts)
INDIGO = '#4F46E5'
INK = '#1E1B4B'

# (file name, headline, highlighted part, subtitle, screenshot, background top, background bottom)
SLIDES = {}
SLIDES['fr'] = [
    ('01-images', 'Apprenez l’anglais avec des images', 'avec des images',
     'Des milliers de mots illustrés, du niveau A1', '41-flashcard-light', '#EEF2FF', '#C7D2FE'),
    ('02-paquets', 'Des paquets prêts, par thème', 'prêts',
     'Salutations, nourriture, voyages, maison…', '24-decks-home', '#FEF3C7', '#FDE68A'),
    ('03-qcm', 'Testez ce que vous savez', 'Testez',
     'QCM, écriture, écoute et paires', '13-qcm-correct', '#DCFCE7', '#BBF7D0'),
    ('04-ecrire', 'Écrivez et retenez', 'Écrivez',
     'Chaque bonne réponse avec son image', '16-write-correct', '#E0F2FE', '#BAE6FD'),
    ('05-paires', 'Associez les mots en jouant', 'en jouant',
     'Un mini-jeu pour réviser vite', '22-match-progress', '#FCE7F3', '#FBCFE8'),
    ('06-ia', 'L’IA traduit pour vous', 'L’IA',
     'Traductions et exemples en un clic', '31-ai-suggest', '#EDE9FE', '#DDD6FE'),
    ('07-notifications', 'Un mot qui arrive tout seul', 'tout seul',
     'Des notifications de mots, même sans ouvrir l’app', '35-notification-headsup', '#FFEDD5', '#FED7AA'),
    ('08-progres', 'Suivez vos progrès', 'progrès',
     'Objectif du jour, série et statistiques', '26-stats', '#CCFBF1', '#99F6E4'),
    ('09-sombre', 'Aussi en mode sombre', 'mode sombre',
     'Agréable le soir, doux pour les yeux', '40-flashcard-dark', '#1E1B4B', '#312E81'),
]

COLORS = [('#EEF2FF', '#C7D2FE'), ('#FEF3C7', '#FDE68A'), ('#DCFCE7', '#BBF7D0'), ('#E0F2FE', '#BAE6FD'),
          ('#FCE7F3', '#FBCFE8'), ('#EDE9FE', '#DDD6FE'), ('#FFEDD5', '#FED7AA'), ('#CCFBF1', '#99F6E4'),
          ('#1E1B4B', '#312E81')]
NAMES = ['01-images', '02-decks', '03-quiz', '04-write', '05-pairs', '06-ai', '07-notifications', '08-progress',
         '09-dark']
SHOTS = ['41-flashcard-light', '24-decks-home', '13-qcm-correct', '16-write-correct', '22-match-progress',
         '31-ai-suggest', '35-notification-headsup', '26-stats', '40-flashcard-dark']
# (headline, highlighted part, subtitle) per slide
TEXTS = {
    'de': [
        ('Lerne Englisch mit Bildern', 'mit Bildern', 'Hunderte Wörter mit Bildern, ab Niveau A1'),
        ('Fertige Stapel nach Thema', 'Fertige', 'Begrüßung, Essen, Reisen, Wohnen…'),
        ('Teste, was du weißt', 'Teste', 'Multiple Choice, Schreiben, Hören und Paare'),
        ('Schreib es und merk es dir', 'Schreib', 'Jede richtige Antwort mit ihrem Bild'),
        ('Ordne Paare spielerisch zu', 'spielerisch', 'Ein Minispiel zum schnellen Wiederholen'),
        ('Die KI übersetzt für dich', 'Die KI', 'Übersetzungen und Beispiele mit einem Tipp'),
        ('Wörter, die von allein kommen', 'von allein', 'Wort-Benachrichtigungen, auch ohne die App zu öffnen'),
        ('Verfolge deine Fortschritte', 'Fortschritte', 'Tagesziel, Serie und Statistiken'),
        ('Auch im Dunkelmodus', 'Dunkelmodus', 'Angenehm am Abend, schonend für die Augen'),
    ],
    'ar': [
        ('تعلّم الإنجليزية بالصور', 'بالصور', 'مئات الكلمات المصوّرة، من مستوى A1'),
        ('مجموعات جاهزة حسب الموضوع', 'جاهزة', 'التحية، الطعام، السفر، البيت…'),
        ('اختبر ما تعرفه', 'اختبر', 'اختيار من متعدد، كتابة، استماع وأزواج'),
        ('اكتب الكلمة وتذكّرها', 'اكتب', 'كل إجابة صحيحة مع صورتها'),
        ('طابق الكلمات وأنت تلعب', 'وأنت تلعب', 'لعبة صغيرة للمراجعة بسرعة'),
        ('الذكاء الاصطناعي يترجم لك', 'الذكاء الاصطناعي', 'ترجمات وأمثلة بضغطة واحدة'),
        ('كلمة تصلك وحدها', 'وحدها', 'إشعارات بالكلمات، حتى دون فتح التطبيق'),
        ('تابع تقدّمك', 'تقدّمك', 'هدف يومي، سلسلة أيام وإحصائيات'),
        ('الوضع الداكن أيضًا', 'الداكن', 'مريح في المساء ولطيف على العينين'),
    ],
    'en': [
        ('Learn German with pictures', 'with pictures', 'Hundreds of words with pictures, for beginners'),
        ('Ready-made decks by topic', 'Ready-made', 'Greetings, food, travel, home…'),
        ('Test what you know', 'Test', 'Multiple choice, writing, listening and pairs'),
        ('Write it, remember it', 'Write it', 'Every right answer comes with its picture'),
        ('Match words while you play', 'while you play', 'A mini-game for a quick review'),
        ('AI makes decks for you', 'AI', 'Pick a topic: words, translations and examples'),
        ('Words that come to you', 'come to you', 'Word notifications, even without opening the app'),
        ('Track your progress', 'progress', 'Daily goal, streak and statistics'),
        ('Dark mode too', 'Dark mode', 'Easy on the eyes in the evening'),
    ],
}
# English learners of German: "Suggest translation" gave German words in 1.3.3, so slide 6 shows the AI deck
SHOT_OVERRIDES = {'en': {'31-ai-suggest': '30-ai-deck-result'}}
for lang, texts in TEXTS.items():
    SLIDES[lang] = [(NAMES[i], *texts[i], SHOT_OVERRIDES.get(lang, {}).get(SHOTS[i], SHOTS[i]), *COLORS[i])
                    for i in range(9)]

PAGE = """<!doctype html><html><head><meta charset="utf-8">
<link href="https://fonts.googleapis.com/css2?family=Nunito:wght@600;800;900&family=Noto+Sans+Arabic:wght@600;800;900&display=block" rel="stylesheet">
<style>
  html,body{{margin:0;width:1080px;height:1920px;overflow:hidden}}
  body{{background:linear-gradient(180deg,{top} 0%,{bottom} 100%);font-family:{font};
       display:flex;flex-direction:column;align-items:center}}
  h1{{margin:110px 70px 0;font-size:88px;line-height:1.05;font-weight:900;text-align:center;color:{ink};letter-spacing:-1px}}
  h1 em{{font-style:normal;color:{accent}}}
  p{{margin:30px 80px 0;font-size:42px;font-weight:600;text-align:center;color:{sub}}}
  .phone{{margin-top:60px;width:680px;height:1209px;border-radius:76px;background:#0F172A;padding:22px;box-sizing:border-box;
         box-shadow:0 40px 80px rgba(30,27,75,.35)}}
  .phone img{{width:100%;height:100%;border-radius:58px;object-fit:cover;object-position:top;display:block}}
</style></head><body>
<h1 dir="{dir}">{headline}</h1><p dir="{dir}">{subtitle}</p>
<div class="phone"><img src="{shot}"></div>
</body></html>"""


def render(name, headline, accent_part, subtitle, shot, top, bottom):
    dark = top.upper() in ('#1E1B4B',)
    h = html.escape(headline).replace(html.escape(accent_part), f'<em>{html.escape(accent_part)}</em>', 1)
    page = PAGE.format(
        top=top, bottom=bottom, headline=h, subtitle=html.escape(subtitle),
        shot=(RAW / f'{shot}.png').as_uri(),
        ink='#FFFFFF' if dark else INK, accent='#A5B4FC' if dark else INDIGO,
        sub='#C7D2FE' if dark else '#475569',
        dir='rtl' if LANG == 'ar' else 'ltr',
        font="'Noto Sans Arabic','Nunito',sans-serif" if LANG == 'ar' else "'Nunito','Ubuntu Sans',sans-serif")
    with tempfile.NamedTemporaryFile('w', suffix='.html', delete=False) as f:
        f.write(page)
    out = OUT / f'{name}.png'
    subprocess.run(['google-chrome', '--headless=new', '--disable-gpu', '--hide-scrollbars',
                    '--allow-file-access-from-files', '--virtual-time-budget=8000',
                    '--window-size=1080,1920', f'--screenshot={out}', pathlib.Path(f.name).as_uri()],
                   check=True, capture_output=True)
    print(out)


for slide in SLIDES[LANG]:
    render(*slide)
