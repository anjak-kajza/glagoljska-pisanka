# Glagoljska pisanka

Autorica: **Anja Kajza**

Didaktička aplikacija za tablet koja djeci s teškoćama u razvoju približava
glagoljicu. Dijete prstom (širokim kistom) prelazi preko velikog glagoljskog
slova (oko 10 cm); kada popuni slovo i digne prst, glagoljsko slovo ostaje na
ekranu, a pokraj njega se prikažu hrvatsko slovo, riječ i slika, te se riječ
izgovori na hrvatskom jeziku.

## Značajke (verzija 1.0)

- 26 glagoljskih znakova (hrvatska uglata glagoljica), po jedan znak po
  latiničnom slovu; slova J i Đ dijele isti znak (đerv).
- Slovo se prikazuje u veličini od otprilike 10 cm na zaslonu (računa se iz
  dp-a uređaja), a kist kojim dijete crta širok je oko 1,1 cm.
- Prepoznavanje popunjenosti mrežom 48×48; dovoljno je prekriti 85 % znaka,
  a potezi izvan slova se zanemaruju (nema pogreške). Završetak se provjerava
  tek kada dijete digne prst, pa ga aplikacija ne prekida usred poteza.
- Sve 26 kartica stane na jedan ekran (i na ekranu 1280×720), a glagoljska
  slova su uvećana preko cijele kartice.
- Izgovor: unaprijed pripremljeni hrvatski glasovni isječci u
  `assets/audio/00.wav`..`25.wav` — svaki kaže ime slova, pauzu i riječ
  (npr. „Be… balon.”). Rade bez interneta (4 MB). Ako isječak ne može
  svirati, `AudioService` se automatski vraća na Androidov sustav za čitanje
  teksta (TTS, `hr-HR`).
- Ikona zvučnika u mjehuriću: dok zvuk traje, oko nje se šire valovi kao
  vizualni znak da uređaj govori.
- Ekran „O aplikaciji” (gumb s informacijom u zaglavlju): prikazuje ovaj
  README (o aplikaciji, zahvale, licenca) i popis licenci — Apache 2.0,
  obavijesti, licencu fonta (CC BY-SA 4.0) i licence svih korištenih paketa.
- Bez interneta, bez računa, bez oglasiv.

## Web verzija

Aplikacija radi i u web pregledniku (Flutter Web):

<https://anjak-kajza.github.io/glagoljska-pisanka/>

Web inačica objavljena je na grani `gh-pages` (sadržaj mape `build/web`, s
`<base href="/glagoljska-pisanka/">`). Za objavu na GitHub Pages treba u
postavkama repoa uključiti **Settings → Pages → Deploy from a branch →
`gh-pages` / (root)**; repo mora biti javan.

Lokalna izrada i pokretanje:

```bash
flutter pub get
flutter run                 # Android
flutter run -d chrome       # web
flutter build web --release --base-href /glagoljska-pisanka/
```

## Struktura

- `lib/letters.dart` — popis slova, riječi i slika (emoji)
- `lib/trace_screen.dart` — ekran za pisanje i prepoznavanje popunjenosti
- `lib/audio_service.dart` — sloj za reprodukciju glasa i pričuvni TTS
- `lib/about_screen.dart` — ekran „O aplikaciji” s README-om i licencama
- `lib/app_info.dart` — autorica i verzija aplikacije
- `lib/main.dart` — početni ekran s mrežom slova
- `assets/fonts/GlagolicaMissalDB.ttf` — font uglate glagoljice
  (CC BY-SA 4.0; vidi `assets/fonts/LICENSE-GlagolicaMissalDB.txt` i
  `assets/fonts/CC-BY-SA-4.0-pravni-tekst.txt`)
- `assets/audio/` — 26 hrvatskih glasovnih isječaka

## Zahvale

- **Nenad Hančić-Matejić** — autor fonta „Glagolica Missal DPG” (2011.)
- **Daniel Bunčić** — autor prilagodbe „Glagolica Missal DB” (2018.) za Unicode
- **Supertone (Supertonic 3)** — hrvatski glas
- **Flutter/Dart tim** — razvojni okvir
- Hvala i svima koji su pomogli u razvoju i testiranju na tabletu.

## Licenca

Kod aplikacije objavljen je pod licencom **Apache License 2.0** (vidi
`LICENSE`). Vanjski sadržaj zadržava svoje licence — vidi `NOTICE`:

- font `GlagolicaMissalDB.ttf` — CC BY-SA 4.0 (puni pravni tekst u
  `assets/fonts/CC-BY-SA-4.0-pravni-tekst.txt`)
- glasovni isječci — izrađeni modelom Supertonic 3 (Supertone); aplikacija
  ne sadrži model

Napomena: pravni tekstovi licenci (Apache 2.0, CC BY-SA 4.0) ostaju na
engleskom jeziku jer su to službeni i pravno obvezujući tekstovi; sav ostali
sadržaj repoa je na hrvatskom jeziku.
