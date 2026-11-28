/// All site content lives here, sourced from the résumé.
/// Anything marked `TODO(pending)` is waiting on details from Manish.
class Profile {
  static const name = 'Manish K V';
  static const firstName = 'Manish';
  static const initials = 'MKV';
  static const title = 'Mobile Application Developer';
  static const location = 'Mangalore, India';
  static const email = 'manishbangera18@gmail.com';
  static const phone = '+91-8861919319';
  static const linkedin = 'https://www.linkedin.com/in/manish-kv';
  static const linkedinLabel = 'linkedin.com/in/manish-kv';
  static const github = 'https://github.com/Manishkv05';
  static const githubLabel = 'github.com/Manishkv05';
  static const sourceCode = 'https://github.com/Manishkv05/manish-portfolio';
  static const resumePath = 'resume.pdf';

  static const roles = <String>[
    'Flutter Developer',
    'Offline-first Architect',
    'Android & iOS Builder',
    'Production Problem Solver',
  ];

  static const lede =
      'I design, build and support cross-platform Android & iOS apps with Flutter — '
      'apps that keep working when the network doesn\'t.';

  static const summary =
      'Mobile Application Developer with 3 years of experience designing, developing and '
      'supporting cross-platform applications for Android and iOS using Flutter. '
      'Experienced in offline-first mobile architecture, REST API integration, '
      'third-party package integration, Firebase and production support.';

  /// Scroll-reveal statement on the About section.
  static const statement =
      'I build Flutter apps that survive real life — patchy networks, data conflicts '
      'and late-night production bugs — and ship them cleanly to Android and iOS.';

  static const marquee = <String>[
    'Flutter',
    'Dart',
    'Offline-first',
    'REST APIs',
    'Firebase',
    'Moodle APIs',
    'SSO',
    'Push notifications',
    'Data sync',
    'Conflict resolution',
    'WebView',
    'Production support',
  ];
}

class Stat {
  final int value;
  final String suffix;
  final String label;
  const Stat(this.value, this.suffix, this.label);
}

const stats = <Stat>[
  Stat(3, '+', 'Years building\nFlutter apps'),
  Stat(2, '', 'Platforms —\nAndroid & iOS'),
  Stat(11, '', 'Learning modules\nin one LMS app'),
  Stat(2, '', 'Products built\n& supported'),
];

class SkillGroup {
  final String title;
  final String blurb;
  final List<String> items;
  const SkillGroup(this.title, this.blurb, this.items);
}

const skillGroups = <SkillGroup>[
  SkillGroup('Mobile Development', 'The core craft', [
    'Flutter',
    'Dart',
    'Android',
    'iOS',
    'Cross-platform / Hybrid',
    'WebView',
  ]),
  SkillGroup('Architecture & Data', 'Where reliability is born', [
    'Offline-first architecture',
    'Local database',
    'Data synchronization',
    'Conflict resolution',
  ]),
  SkillGroup('Integration', 'Wiring things together', [
    'REST APIs',
    'Moodle APIs',
    'SSO authentication',
    'Firebase',
    'Push notifications',
  ]),
  SkillGroup('Languages', 'What I write in', ['Dart', 'Java (basic)']),
  SkillGroup('Tools & Practices', 'How I ship', [
    'Git',
    'Testing & debugging',
    'Production support',
    'App Store & Play Store releases',
    'Claude AI / AI-assisted SDLC',
  ]),
];

class Role {
  final String company;
  final String position;
  final String unit;
  final String period;
  final List<String> points;
  final bool current;
  const Role({
    required this.company,
    required this.position,
    required this.unit,
    required this.period,
    required this.points,
    this.current = false,
  });
}

const roles = <Role>[
  Role(
    company: 'EGDK',
    position: 'Flutter Developer',
    unit: 'R&D · Construction Business Unit',
    period: 'Apr 2025 — Present',
    current: true,
    points: [
      'Designed and developed an offline-first Flutter construction application for Android, iOS, tablets and iPads.',
      'Built local database, data synchronization and conflict-resolution logic for reliable offline/online workflows.',
      'Integrated push notifications, in-app ratings and store-based app update flows across Android and iOS.',
      'Supported the production app by resolving complex issues, data conflicts and synchronization failures.',
      'Worked with QA and product teams to improve app stability and release reliability, using Claude AI in the SDLC.',
    ],
  ),
  Role(
    company: 'RAP Tech Solution',
    position: 'Flutter Developer (Freelance)',
    unit: 'Android / iOS',
    period: 'Sep 2023 — Apr 2025',
    points: [
      'Developed an end-to-end Flutter LMS application for Android and iOS.',
      'Integrated Moodle APIs, SSO authentication and WebView-based learning content.',
      'Integrated multiple learning modules and packages into one app — Video, PDF, Quiz, SCORM, H5P, GO1, Certificates, AI Roleplay, ILT, Assignments and Feedback.',
      'Implemented file downloading, PDF viewing, session handling and error/retry flows.',
      'Handled development, testing, debugging and ongoing production support.',
    ],
  ),
];

class Project {
  final String index;
  final String title;
  final String tagline;
  final String description;
  final List<String> tags;
  final List<String> highlights;
  final String icon;
  final List<String> shots;
  final String? playUrl;
  const Project({
    required this.index,
    required this.title,
    required this.tagline,
    required this.description,
    required this.tags,
    required this.highlights,
    required this.icon,
    required this.shots,
    this.playUrl,
  });
}

// TODO(pending): App Store links.
const projects = <Project>[
  Project(
    index: '01',
    title: 'EG Ajour',
    tagline: 'EGDK · Construction management',
    playUrl: 'https://play.google.com/store/apps/details?id=com.eg.construction.ajour',
    description:
        'An offline-first Flutter app for construction sites — inspections, defect reviews, quality control and '
        'document access that keep working with no signal on phones, tablets and iPads, then sync safely when the network returns.',
    tags: [
      'Flutter',
      'Local DB',
      'Data sync',
      'Conflict resolution',
      'Push notifications',
      'In-app ratings',
      'In-app updates',
      'Android',
      'iOS',
      'iPad',
    ],
    highlights: [
      'Local database + sync queue',
      'Conflict-resolution logic',
      'Store-based update flows',
    ],
    icon: 'assets/images/apps/ajour_icon.webp',
    shots: [
      'assets/images/apps/ajour_1.webp',
      'assets/images/apps/ajour_2.webp',
      'assets/images/apps/ajour_3.webp',
    ],
  ),
  Project(
    index: '02',
    title: 'Manubhai Learning',
    tagline: 'RAP Tech Solution · Freelance LMS',
    playUrl: 'https://play.google.com/store/apps/details?id=com.raptechsolutions.rapmobile',
    description:
        'A workplace-training app on Android & iOS, powered by Moodle APIs and SSO — courses, quizzes, certificates and '
        'upcoming sessions, stitching eleven learning module types into one smooth experience.',
    tags: [
      'Flutter',
      'Moodle APIs',
      'SSO',
      'WebView',
      'Push notifications',
      'PDF',
      'SCORM',
      'H5P',
    ],
    highlights: [
      'Moodle + SSO integration',
      'Downloads, PDF viewing, retry flows',
      'Session handling & production support',
    ],
    icon: 'assets/images/apps/manubhai_icon.webp',
    shots: [
      'assets/images/apps/manubhai_1.webp',
      'assets/images/apps/manubhai_2.webp',
      'assets/images/apps/manubhai_3.webp',
    ],
  ),
];

const lmsModules = <String>[
  'Video',
  'PDF',
  'Quiz',
  'SCORM',
  'H5P',
  'GO1',
  'Certificates',
  'AI Roleplay',
  'ILT',
  'Assignments',
  'Feedback',
];

class Cert {
  final String title;
  final String issuer;
  final String date;
  final String logo;
  final String image;
  final String url;
  final int colorValue;
  const Cert({
    required this.title,
    required this.issuer,
    required this.date,
    required this.logo,
    required this.image,
    required this.url,
    required this.colorValue,
  });
}

const certs = <Cert>[
  Cert(
    title: 'Flutter and Dart: Developing iOS, Android, and Mobile Apps',
    issuer: 'IBM',
    date: 'Feb 25, 2026',
    logo: 'assets/images/certs/ibm.png',
    image: 'assets/images/certs/cert_ibm.jpg',
    url: 'https://coursera.org/share/2da1f6444280c8030e19e9a1dcee7de5',
    colorValue: 0xFF4589FF,
  ),
  Cert(
    title: 'iOS App Capstone',
    issuer: 'Meta',
    date: 'Nov 13, 2026',
    logo: 'assets/images/certs/meta.png',
    image: 'assets/images/certs/cert_meta.jpg',
    url: 'https://coursera.org/share/75e650ac8de746b9eb85ed99ac858c93',
    colorValue: 0xFF2EE6C5,
  ),
  Cert(
    title: 'AI Fundamentals',
    issuer: 'Google',
    date: 'May 7, 2026',
    logo: 'assets/images/certs/google.png',
    image: 'assets/images/certs/cert_google.jpg',
    url: 'https://coursera.org/share/eb353f174fd0e49b9efb7923000e1232',
    colorValue: 0xFFFFB86B,
  ),
];
