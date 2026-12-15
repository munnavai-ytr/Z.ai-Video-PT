/// All UI strings in both languages. Bangla is the default; every screen pulls
/// text from here so nothing is hardcoded in widgets.
class S {
  final bool bn;
  const S(this.bn);

  static const appTitle = {'bn': 'ভিডিও মেকার', 'en': 'Video Maker'};
  static const tagline = {
    'bn': 'স্ক্রিপ্ট → ভয়েস → ভিডিও · সার্ভার ছাড়া',
    'en': 'Script → Voice → Video · No server',
  };
  static const newProject = {'bn': 'নতুন প্রজেক্ট', 'en': 'New Project'};
  static const projects = {'bn': 'প্রজেক্ট', 'en': 'Projects'};
  static const settings = {'bn': 'সেটিংস', 'en': 'Settings'};
  static const script = {'bn': 'স্ক্রিপ্ট', 'en': 'Script'};
  static const scenes = {'bn': 'সিন', 'en': 'Scenes'};
  static const scene = {'bn': 'সিন', 'en': 'Scene'};
  static const render = {'bn': 'রেন্ডার', 'en': 'Render'};
  static const save = {'bn': 'সেভ', 'en': 'Save'};
  static const cancel = {'bn': 'বাতিল', 'en': 'Cancel'};
  static const delete = {'bn': 'মুছুন', 'en': 'Delete'};
  static const done = {'bn': 'হয়ে গেছে', 'en': 'Done'};
  static const addScene = {'bn': '+ সিন যোগ করুন', 'en': '+ Add scene'};
  static const aiScript = {'bn': 'AI স্ক্রিপ্ট', 'en': 'AI script'};
  static const aiWorking = {'bn': 'AI লিখছে…', 'en': 'AI is writing…'};
  static const aiNeedKey = {
    'bn': 'AI-র জন্য আগে সেটিংসে Gemini API key দাও',
    'en': 'Add your Gemini API key in Settings first',
  };
  static const speak = {'bn': 'শুনুন', 'en': 'Listen'};
  static const stop = {'bn': 'থামান', 'en': 'Stop'};
  static const previewVoice = {'bn': 'ভয়েস প্রিভিউ', 'en': 'Voice preview'};
  static const narration = {'bn': 'ভয়েসওভার', 'en': 'Voiceover'};
  static const chooseImage = {'bn': 'ছবি বাছাই', 'en': 'Pick image'};
  static const removeImage = {'bn': 'ছবি মুছুন', 'en': 'Remove image'};
  static const duration = {'bn': 'দৈর্ঘ্য (সে.)', 'en': 'Duration (s)'};
  static const textOnScreen = {'bn': 'স্ক্রিনে লেখা', 'en': 'On-screen text'};
  static const videoReady = {'bn': 'ভিডিও তৈরি!', 'en': 'Video ready!'};
  static const rendering = {'bn': 'রেন্ডার হচ্ছে…', 'en': 'Rendering…'};
  static const renderHint = {
    'bn': 'TTS ভয়েস রেকর্ড হচ্ছে, তারপর ffmpeg মালিক',
    'en': 'Recording TTS voice, then ffmpeg muxes',
  };
  static const share = {'bn': 'শেয়ার', 'en': 'Share'};
  static const watch = {'bn': 'দেখুন', 'en': 'Watch'};
  static const saveToGallery = {
    'bn': 'গ্যালারিতে সেভ (Share menu)',
    'en': 'Save to gallery (Share menu)',
  };
  static const language = {'bn': 'ভাষা', 'en': 'Language'};
  static const apiKey = {'bn': 'Gemini API Key', 'en': 'Gemini API Key'};
  static const apiKeyHint = {'bn': 'শুধু ফোনে থাকে, কোনো সার্ভারে যায় না', 'en': 'Stored only on this phone'};
  static const rate = {'bn': 'স্পিচ রেট', 'en': 'Speech rate'};
  static const pitch = {'bn': 'পিচ', 'en': 'Pitch'};
  static const voice = {'bn': 'ভয়েস', 'en': 'Voice'};
  static const noVoice = {
    'bn': 'এই ভাষার ভয়েস পাওয়া যায়নি — সিস্টেম TTS সেটিংসে ইনস্টল করো',
    'en': 'No voice for this language — install it in system TTS settings',
  };
  static const emptyProjects = {
    'bn': 'কোনো প্রজেক্ট নেই। প্রথমটা বানাও!',
    'en': 'No projects yet. Create your first!',
  };
  static const confirmDelete = {
    'bn': 'মুছে ফেলবে, নিশ্চিত?',
    'en': 'Delete this? Are you sure?',
  };
  static const renderFailed = {
    'bn': 'রেন্ডার ব্যর্থ — লগ দেখো',
    'en': 'Render failed — check log',
  };
  static const exportMp4 = {'bn': 'MP4 এক্সপোর্ট', 'en': 'Export MP4'};
  static const sceneLabel = {'bn': 'সিন', 'en': 'Scene'};

  String t(Map<String, String> m) => m[bn ? 'bn' : 'en'] ?? m['en']!;
  String get appName => t(appTitle);
  String get tag => t(tagline);
  String get newProj => t(newProject);
  String get proj => t(projects);
  String get cfg => t(settings);
  String get scr => t(script);
  String get scs => t(scenes);
  String get sc => t(scene);
  String get rnd => t(render);
  String get sv => t(save);
  String get ccl => t(cancel);
  String get del => t(delete);
  String get dne => t(done);
  String get addSc => t(addScene);
  String get aiScr => t(aiScript);
  String get aiWork => t(aiWorking);
  String get aiKey => t(aiNeedKey);
  String get spk => t(speak);
  String get stp => t(stop);
  String get pv => t(previewVoice);
  String get nar => t(narration);
  String get chImg => t(chooseImage);
  static const placeholder = '';
  String get rmImg => t(removeImage);
  String get dur => t(duration);
  String get tos => t(textOnScreen);
  String get ready => t(videoReady);
  String get rng => t(rendering);
  String get hint => t(renderHint);
  String get shr => t(share);
  String get wtch => t(watch);
  String get gallery => t(saveToGallery);
  String get lang => t(language);
  String get key => t(apiKey);
  String get keyHint => t(apiKeyHint);
  String get rt => t(rate);
  String get ptch => t(pitch);
  String get vc => t(voice);
  String get noVc => t(noVoice);
  String get emptyP => t(emptyProjects);
  String get confirmDel => t(confirmDelete);
  String get rndFail => t(renderFailed);
  String get expMp4 => t(exportMp4);
  String get scLabel => t(sceneLabel);
}
