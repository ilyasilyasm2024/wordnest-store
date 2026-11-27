# WordNest store assets

One folder per language: `FR/`, `DE/`, `AR/`, `EN/`. Each has `screenshots/` (Play Store), `raw/` (plain app screenshots), `clips/` (screen recordings) and its trailer(s).
Scripts stay at the top: `make_screens.py`, `make_trailer.py`, `emu/` (emulator driving).

## FR (French UI, learning English → French)

- `FR/screenshots/` — 9 Play Store phone screenshots (1080×1920). Upload up to 8 in Play Console.
- `trailer-fr.mp4` — promo video (1080×1920, ~56 s, silent). Play needs a YouTube link: upload it to YouTube first.
- `FR/raw/` — the plain app screenshots (emulator, Android 37), one per feature.
- `FR/clips/` — the screen recordings used by the trailer.

Rebuild after changing texts:

    python3 make_screens.py FR/raw FR/screenshots
    python3 make_trailer.py FR/clips FR/trailer-fr.mp4 <temp dir>

## FR trailers with Nesty & Wordy (in `FR/`) (made in ~/Desktop/wordnest-studio, src/ReelTrailer.tsx)

- `trailer-fr-youtube.mp4` — YouTube 16:9 (1920×1080), phone in the middle, Nesty left, Wordy right, silent.
- `trailer-fr-birds-reel.mp4` — the same as a reel (1080×1920), birds left, phone right.
- `trailer-fr-birds.mp4` — the voiced version (trailer-03-store-fr, other session).

## FR with sound (use these, in `FR/`)

- `WordNest-bande-annonce-16x9-AVEC-SON.mp4` — YouTube / Play Store promo video, 1920×1080, voices + music (trailer-04-store-fr-16x9).
- `WordNest-bande-annonce-AVEC-SON.mp4` — the same, vertical 1080×1920 (Shorts / Reels / TikTok), = trailer-fr-birds.mp4.
- `WordNest-bande-annonce-youtube.txt` — title, description, tags, pinned comment.
- `trailer-fr.mp4`, `trailer-fr-youtube.mp4` and `trailer-fr-birds-reel.mp4` have NO sound.

## German, Arabic and English versions (2026-11-10)

Each version has its own app recording (fresh install on the emulator, app 1.3.3), so the app on screen speaks the same language as the texts and voices:

| Version | App language | Learns → translations | Voices |
|---|---|---|---|
| DE | Deutsch | English → German | MAI (Klaus, Mia) |
| AR | العربية (right to left) | English → Arabic | Azure Neural (Hamed, Zariyah), no Arabic MAI voice exists |
| EN | English | German → English | MAI (Ethan, Olivia) |

- `DE/WordNest-trailer-16x9-DE.mp4`, `AR/…-AR.mp4`, `EN/…-EN.mp4`: voiced trailers, same format as the FR one (1920×1080, 30 fps, AAC 44.1 kHz), 75–78 s. Made in the studio: `trailer-05-store-de-16x9`, `trailer-06-store-ar-16x9`, `trailer-07-store-en-16x9`.
- `DE/screenshots/`, `AR/screenshots/`, `EN/screenshots/`: 9 Play Store screenshots each.
- `DE/raw/`, `AR/raw/`, `EN/raw/`: the plain app screenshots (01–41).
- `DE/clips/`, `AR/clips/`, `EN/clips/`: the screen recordings used by the trailers.
- `emu/`: the scripts that drive the emulator (setup, study modes, AI, notifications, clips).

The EN version shows "Create a deck with AI" instead of "Suggest translation": in 1.3.3, for German words, "Suggest translation" answered with the German word ("Erdbeere" → "die Erdbeere").

Rebuild the screenshots after changing texts (texts are in make_screens.py):

    python3 make_screens.py DE/raw DE/screenshots de    # or AR … ar, EN … en
# wordnest-store
# wordnest-store
