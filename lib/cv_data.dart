/// Everything shown in the app lives here — edit this file to update the CV.
/// Mirrors the `CV` object in the mobile-style HTML version
/// (https://goudaomar1.github.io/HTML-mobile-style-Resume/).
library;

import 'package:material_ui/material_ui.dart' show IconData, Icons;

class CvBullet {
  const CvBullet(this.text, {this.linkLabel, this.linkUrl});

  final String text;
  final String? linkLabel;
  final String? linkUrl;
}

class CvExperience {
  const CvExperience({
    required this.role,
    required this.company,
    required this.location,
    required this.period,
    required this.bullets,
    this.summary,
    this.apps = const [],
  });

  final String role;
  final String company;
  final String location;
  final String period;
  final String? summary;
  final List<CvBullet> bullets;

  /// Project ids (see [Cv.projects]) shipped during this role.
  final List<String> apps;
}

/// `kind` is `play`, `ios` or `github`.
class CvBadge {
  const CvBadge({required this.kind, this.url});

  final String kind;
  final String? url;
}

class CvProject {
  const CvProject({
    required this.id,
    required this.name,
    required this.kicker,
    required this.client,
    required this.tag,
    required this.one,
    required this.highlights,
    required this.problem,
    required this.approach,
    required this.stack,
    required this.hue,
    this.metric,
    this.metricLabel,
    this.resultNote,
    this.award,
    this.badges = const [],
  });

  final String id;
  final String name;
  final String kicker;
  final String client;
  final String tag;
  final String one;

  /// Headline result, e.g. `50K+` / `downloads`.
  final String? metric;
  final String? metricLabel;
  final String? resultNote;
  final List<CvBadge> badges;

  /// Hue (0–360) used to tint the project card and case-study banner.
  final double hue;
  final List<String> highlights;
  final String problem;
  final String approach;
  final String? award;
  final List<String> stack;

  CvBadge? badge(String kind) {
    for (final b in badges) {
      if (b.kind == kind) return b;
    }
    return null;
  }

  /// Store or repository link shown in the PDF.
  String? get primaryUrl => badge('play')?.url ?? badge('github')?.url;
}

class CvCert {
  const CvCert({required this.title, required this.org, this.url, this.cta});

  final String title;
  final String org;
  final String? url;
  final String? cta;
}

class CvSkillGroup {
  const CvSkillGroup({
    required this.group,
    required this.blurb,
    required this.icon,
    required this.items,
  });

  final String group;
  final String blurb;
  final IconData icon;
  final List<String> items;
}

class CvStat {
  const CvStat(this.value, this.label);

  final String value;
  final String label;
}

class Cv {

  static const name = 'Omar Mahmoud Gouda';
  static const shortName = 'Omar Gouda';
  static const initials = 'OG';
  static const title = 'Flutter Developer';
  static const platform = 'Android';
  static const years = 4;
  static const tagline =
      'I build Flutter apps that ship — from the first widget to a Play Store release, used by enterprise employees and 50k+ consumers.';
  static const location = 'Giza, Egypt';
  static const availability =
      'Giza, Egypt · open to remote · freelance and full-time';
  static const phone = '+20 115 004 8765';
  static const phoneRaw = '+201150048765';
  static const email = 'goudaomar1@gmail.com';
  static const github = 'https://github.com/Goudaomar1';
  static const htmlCv = 'https://goudaomar1.github.io/HTML-mobile-style-Resume/';
  static const badgeVerify =
      'https://academy.claude.com/verify/a27341aee003a8275c82f18669bfb53e';
  static const marketRepo = 'https://github.com/Goudaomar1/Omar-user--market';

  static const profile =
      'Flutter developer with 4 years of production experience at NTG Clarity, building Android apps used by enterprise employees and by 50k+ consumers. I own features end to end — UI, state management, API integration, tests and release builds — and every feature I deliver ships with automated tests, even when nobody asks for them.';
  static const profileHighlights = [
    '4 years of production experience',
    '50k+ consumers',
    'automated tests',
  ];
  static const topSkills = [
    'Flutter',
    'Dart',
    'Android',
    'TypeScript',
    'JavaScript',
    'Angular',
    'REST API',
    'Dio',
    'Firebase Auth',
    'Git',
    'CI/CD',
    'Postman',
    'AI-assisted development',
  ];

  static const stats = [
    CvStat('4+', 'Years shipping production apps'),
    CvStat('50K+', 'Google Play downloads · Salaty'),
    CvStat('3', 'Apps live on Google Play'),
  ];

  static const skills = <CvSkillGroup>[
    CvSkillGroup(
      group: 'State & architecture',
      blurb: 'Choosing the pattern that fits the feature',
      icon: Icons.explore_outlined,
      items: ['BLoC / Cubit', 'Riverpod', 'Provider', 'setState', 'MVVM'],
    ),
    CvSkillGroup(
      group: 'APIs & data',
      blurb: 'REST integration, local persistence and auth',
      icon: Icons.alt_route_outlined,
      items: [
        'REST API integration',
        'CRUD',
        'JSON',
        'Dio',
        'HTTP',
        'Postman',
        'SharedPreferences',
        'Firebase Auth',
      ],
    ),
    CvSkillGroup(
      group: 'Device features',
      blurb: 'Native capabilities wired into Flutter',
      icon: Icons.phone_android_outlined,
      items: ['GPS', 'Biometric login', 'Push notifications'],
    ),
    CvSkillGroup(
      group: 'Quality',
      blurb: 'How I keep production stable',
      icon: Icons.bug_report_outlined,
      items: ['Automated testing', 'Memory-leak & crash debugging', 'Code review'],
    ),
    CvSkillGroup(
      group: 'Web',
      blurb: "Front-end foundations from my freelance years",
      icon: Icons.language_outlined,
      items: ['TypeScript', 'JavaScript', 'Angular', 'HTML', 'CSS'],
    ),
    CvSkillGroup(
      group: 'Workflow',
      blurb: 'The daily delivery loop',
      icon: Icons.tune_rounded,
      items: ['Git', 'GitHub', 'GitLab', 'CI/CD', 'Jira', 'Scrum'],
    ),
    CvSkillGroup(
      group: 'AI',
      blurb: 'AI as a daily pair — and a certified one',
      icon: Icons.auto_awesome_outlined,
      items: ['AI-assisted development', 'AI Fluency (Anthropic)'],
    ),
  ];

  static const philosophy = [
    'Own features end to end — UI, state, API integration, tests and release builds.',
    'Every feature ships with automated tests, even when nobody asks for them.',
    'Pick the state pattern (BLoC, Riverpod, Provider) that fits the feature — not the other way round.',
    'Hunt down the memory leak and still ship the feature in the same sprint.',
  ];

  static const experience = <CvExperience>[
    CvExperience(
      role: 'Flutter Developer',
      company: 'NTG Clarity',
      location: 'Cairo, Egypt',
      period: '2023 — Present',
      summary:
          'Scrum team of 8–15 Flutter developers working alongside backend and design (Jira, GitLab, code review by seniors and tech leads). Grew from building UI screens to owning complete features, from first widget to release build.',
      bullets: [
        CvBullet(
          'Built and maintained Flutter mobile and web apps with BLoC, Riverpod and Provider, choosing the pattern to fit each feature.',
        ),
        CvBullet(
          'Integrated REST APIs with Dio and HTTP, handled async data flows, and added Firebase Auth, GPS, biometric login and push notifications.',
        ),
        CvBullet(
          'Wrote automated tests for every delivered feature, including when tests were not required by the task.',
        ),
        CvBullet(
          'Tracked down and fixed memory leaks and crashes while delivering new features and enhancements in parallel.',
        ),
        CvBullet('Produced Android release builds and carried features through to production.'),
      ],
      apps: ['elme', 'aura', 'salaty'],
    ),
    CvExperience(
      role: 'Front-End Developer',
      company: 'Freelance',
      location: 'Remote',
      period: '2022 — 2023',
      bullets: [
        CvBullet(
          'Built responsive web interfaces with Angular, TypeScript, HTML, CSS and JavaScript. Sample: ',
          linkLabel: 'Omar-user--market',
          linkUrl: marketRepo,
        ),
      ],
    ),
  ];

  static const projects = <CvProject>[
    CvProject(
      id: 'elme',
      name: 'Elme',
      kicker: 'Employee Services Platform',
      client: 'Built by NTG Clarity for ELM Company · Saudi Arabia',
      tag: 'Google Play · Enterprise',
      one:
          'Employee self-service for ELM Company — leave, attendance, benefits, expenses and assets, in Arabic and English',
      metric: '~500',
      metricLabel: 'internal users',
      resultNote: 'first release live on Google Play, updated November 2026',
      badges: [
        CvBadge(kind: 'play', url: 'https://play.google.com/store/apps/details?id=sa.elm.elme'),
      ],
      hue: 0,
      highlights: [
        'Leave requests, leave balances, timesheets and attendance issues.',
        'Benefit, school allowance, expense and travel requests with approval tracking and receipt uploads.',
        'Assigned-asset viewing, asset write-off requests, system access requests and business-card requests.',
        'Learning certificates, idea submission, announcements and request-status notifications.',
        'Took full ownership of features end to end — the client issued a formal Certificate of Thanks for this work.',
      ],
      problem:
          'ELM Company employees handled leave, attendance, benefits, expenses and assets across separate channels and manual follow-up — slow to request, hard to track.',
      approach:
          "A bilingual (Arabic / English) Flutter app maintained by NTG Clarity, where I owned features end to end: request flows, approval tracking, receipt uploads and status notifications on top of the company's REST APIs, carried through to the Android release build.",
      award:
          'Issued by the client (ELM) in recognition of full end-to-end ownership of the delivered features.',
      stack: ['Flutter', 'Dart', 'REST API', 'Dio', 'Push notifications', 'Arabic / English'],
    ),
    CvProject(
      id: 'aura',
      name: 'Aura',
      kicker: 'Enterprise Mobile Platform',
      client: 'NTG Clarity · formerly NTG Apps · built on the NTG Aura platform',
      tag: 'Google Play · Enterprise',
      one:
          'Secure mobile access to the business apps, forms, approvals and dashboards built on the NTG Aura platform',
      metric: '1k+',
      metricLabel: 'internal users',
      resultNote: 'English, French, German and Arabic interfaces',
      badges: [
        CvBadge(kind: 'play', url: 'https://play.google.com/store/apps/details?id=com.ntg.smart2go'),
      ],
      hue: 32,
      highlights: [
        'Secure sign-in with administrator-issued credentials and role-based access control.',
        'Approvals, forms and dashboards with real-time push notifications.',
        'Full English, French, German and Arabic interfaces.',
      ],
      problem:
          'Employees needed one secure place to reach the apps, forms, approvals and dashboards their company built on the NTG Aura platform — from a phone, with the right access for each role.',
      approach:
          'A Flutter client for the NTG Aura platform: administrator-issued credentials, role-based access control and real-time push notifications, localised into four languages.',
      stack: ['Flutter', 'Dart', 'REST API', 'Role-based access', 'Push notifications', '4 languages'],
    ),
    CvProject(
      id: 'salaty',
      name: 'Salaty',
      kicker: 'Muslim Companion App',
      client: 'NTG Clarity · Google Play and the App Store',
      tag: 'Google Play · App Store',
      one: "Prayer times, athan, Qur'an, azkar and Qibla — free, no ads, no accounts, no tracking",
      metric: '50K+',
      metricLabel: 'downloads',
      resultNote: 'rated 5.0 on Google Play · also on the App Store',
      badges: [
        CvBadge(kind: 'play', url: 'https://play.google.com/store/apps/details?id=com.ntg.praytimes'),
        CvBadge(kind: 'ios'),
      ],
      hue: -62,
      highlights: [
        "Islamic companion app (prayer times, athan, Qur'an, azkar, Qibla) on Google Play and the App Store — free, no ads, no accounts, no tracking.",
        "Built the Qur'an recitation check using speech-to-text AI (Zipformer): the app listens to the user recite and corrects them from any ayah.",
        'AI-assisted tajweed marking in the Mushaf, with 17 reciters, verse-level highlighting and offline surah downloads.',
        'Worship Tracker for obligatory and voluntary prayers, daily wird and fasting, plus sunnah fasting reminders.',
      ],
      problem:
          "Muslims need a companion they can trust for prayer times, Qur'an recitation and daily worship — without ads, accounts or tracking getting in the way.",
      approach:
          "A Flutter app where I built the AI-assisted Qur'an features and the Worship Tracker: speech-to-text AI (Zipformer) checks the user's recitation against any ayah, tajweed markings are AI-assisted in the Mushaf, and the tracker keeps prayers, wird and fasting in one place with sunnah fasting reminders.",
      stack: ['Flutter', 'Dart', 'Speech-to-text AI (Zipformer)', 'GPS', 'Push notifications', 'Offline storage'],
    ),
    CvProject(
      id: 'market',
      name: 'Omar Market',
      kicker: 'Angular E-commerce UI',
      client: 'Freelance · open source on GitHub',
      tag: 'GitHub · Angular 16',
      one:
          'User-facing UI of an Angular e-commerce project — responsive interfaces with Angular, TypeScript, HTML, CSS and JavaScript',
      badges: [CvBadge(kind: 'github', url: marketRepo)],
      hue: 190,
      highlights: [
        'Responsive storefront UI built with Angular components and TypeScript.',
        'Companion admin UI published as Admin-market on GitHub.',
      ],
      problem:
          'The user-facing side of an e-commerce product needed a clean, responsive interface built on a modern component framework.',
      approach:
          'Built with Angular 16 and TypeScript, structured as reusable components with HTML and CSS — the sample referenced in my freelance experience.',
      stack: ['Angular 16', 'TypeScript', 'JavaScript', 'HTML', 'CSS'],
    ),
  ];

  static const degreeTitle = 'Bachelor of Laws';
  static const degreeOrg = 'Cairo University';
  static const degreeNote =
      'Legal background — contracts, negotiation and clear writing are part of the toolkit.';
  static const certs = <CvCert>[
    CvCert(
      title: 'AI Fluency: Framework and Foundations',
      org: 'Anthropic · Claude Academy — June 2026',
      url: badgeVerify,
      cta: 'Verify badge',
    ),
    CvCert(title: 'CS50: Introduction to Computer Science', org: 'Harvard University'),
    CvCert(title: 'Flutter & Dart — The Complete Guide', org: 'Course by Maximilian Schwarzmüller'),
    CvCert(title: 'English C1 · ICDL Certification', org: 'Professional working proficiency · ICDL'),
  ];

  /// Store / repository badges used on the home hero.
  static CvProject? projectById(String id) {
    for (final p in projects) {
      if (p.id == id) return p;
    }
    return null;
  }

  /// Projects with a Google Play listing (the three shipped apps).
  static List<CvProject> get playProjects =>
      projects.where((p) => p.badge('play') != null).toList();

  /// Projects without a Play listing (web / open-source work).
  static List<CvProject> get webProjects =>
      projects.where((p) => p.badge('play') == null).toList();
}
