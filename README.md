# ভিডিও মেকার (VidMaker) — সার্ভার-ছাড়া বাংলা ভিডিও মেকার

স্ক্রিপ্ট → TTS ভয়েস → সিন কার্ড → **MP4** — সবকিছু ফোনের ভেতরে, কোনো সার্ভার নেই।
Flutter দিয়ে বানানো (Android + iOS এক কোডে), ভাষা: বাংলা + English।

## অ্যাপে কী আছে

| ফিচার | কীভাবে কাজ করে | ইন্টারনেট? |
|---|---|---|
| স্ক্রিপ্ট | নিজে লেখো বা Gemini AI দিয়ে লেখাও | শুধু AI হলে |
| ভয়েসওভার | ফোনের বিল্ট-ইন TTS (বাংলা ভয়েস ইনস্টল করলে বাংলায় পড়বে) | না |
| সিন কার্ড | dart:ui canvas-এ 1280×720 PNG — ছবি + ক্যাপশন | না |
| রেন্ডার | ffmpeg (libx264 + AAC) ফোনেই মাখায় | না |
| AI ছবি/স্ক্রিপ্ট | ইউজারের নিজের Gemini key (BYOK) — কী ফোনেই থাকে | হ্যাঁ |

## বিল্ড করার ধাপ (Android)

1. Flutter SDK ইনস্টল (3.3+): https://docs.flutter.dev/get-started/install
2. Android Studio + Android SDK 34 সেটআপ করো।
3. এই ফোল্ডারটা টার্মিনালে খোলো, তারপর:

```bash
flutter pub get
flutter create --platforms=android .   # বাকি android/ ফাইলগুলো জেনারেট হবে
```

   (যেমন `MainActivity.kt`, `styles.xml` — manifest আমরা আগেই দিয়ে দিয়েছি।
   `flutter create` ওভাররাইট করলে আমাদের manifest টা ফিরিয়ে দিও।)

4. `android/app/build.gradle`-এ `minSdk 24` দরকার (ffmpeg লাইব্রেরির শর্ত)।
   `flutter create`-এর ডিফল্ট 21 — এটা পাল্টে 24 করবে।
5. ফোন USB-তে যুক্ত করে USB debugging চালু করো, তারপর:

```bash
flutter run            # ডিভাইসে চালিয়ে দেখো
flutter build apk --release   # ডিবাগের পরে: APK তৈরি হবে build/app/outputs/...
```

## iOS-এ চালাতে চাইলে

`flutter create --platforms=ios .` — ম্যাক + Xcode লাগবে। TTS ও ffmpeg iOS-এও কাজ করে।

## বাংলা TTS ভয়েস ইনস্টল (গুরুত্বপূর্ণ)

বেশিরভাগ Android ফোনে ডিফল্ট বাংলা ভয়েস থাকে না:

1. Settings → Accessibility → Text-to-speech → Google TTS
2. Language → বাংলা (Bangla) download করো
3. তারপর অ্যাপের Settings → ভাষা বাংলা → যেকোনো সিনে **▶ Listen** চেপে টেস্ট করো

বাংলা ভয়েস না থাকলে অ্যাপ English-এ fallback করে, ক্র্যাশ করে না।

## আর্কিটেকচার (সংক্ষেপে)

```
lib/
├── core/          → থিম (CapCut-স্টাইল ডার্ক) + দুই-ভাষার string
├── models/        → Scene, VideoProject (JSON-এ সেভ)
├── services/      → TTS, AI(Gemini BYOK), card renderer, ffmpeg pipeline
├── state/         → AppController (Provider)
├── screens/       → Home, Editor, Render, Settings
└── widgets/       → DarkCard
```

**কেন এই প্যাটার্ন:** UI-কে service থেকে আলাদা রাখলে টেস্ট করা সহজ, আর
নতুন ফিচার (যেমন ভিডিও ট্রানজিশন) শুধু `render_service.dart`-এ যোগ হয় —
স্ক্রিনে হাত দিতে হয় না।

## সিকিউরিটি নোট

- Gemini key `SharedPreferences`-এ ফোনেই থাকে — কোনো সার্ভারে যায় না, কোডে hardcode নেই।
- অ্যাপের মধ্যে কোনো analytics, ট্র্যাকিং বা ক্র্যাশ-রিপোর্টার নেই।

## পরের ভার্সনে যোগ করার মতো জিনিস

- সিন ট্রানজিশন (fade/slide) — ffmpeg filter
- ভিডিওব্যাকগ্রাউন্ড মিউজিক মাক্সিং
- 9:16 পোর্ট্রেট এক্সপোর্ট অপশন
- Gemini দিয়ে সিনের ছবি জেনারেশন (আর্ট স্টাইল প্রম্পট সহ)
