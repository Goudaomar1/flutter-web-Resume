import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_cv/cv_data.dart';

void main() {
  test('project lookup finds shipped projects and rejects unknown ids', () {
    expect(Cv.projectById('salaty')?.name, 'Salaty');
    expect(Cv.projectById('nope'), isNull);
  });

  test('badge picks matching kind and reports absent kinds', () {
    final project = Cv.projectById('salaty')!;
    expect(project.badge('play')?.kind, 'play');
    expect(project.badge('ios')?.kind, 'ios');
    expect(project.badge('github'), isNull);
  });

  test('primaryUrl prefers Play, falls back to GitHub, and can be null', () {
    expect(Cv.projectById('salaty')!.primaryUrl, contains('play.google.com'));
    expect(Cv.projectById('market')!.primaryUrl, Cv.marketRepo);
    expect(Cv.projectById('market')!.primaryUrl, isNot(contains('play.google.com')));
    final noLinks = CvProject(
      id: 'x',
      name: 'x',
      kicker: 'x',
      client: 'x',
      tag: 'x',
      one: 'x',
      highlights: const [],
      problem: 'x',
      approach: 'x',
      stack: const [],
      hue: 0,
      badges: const [CvBadge(kind: 'ios')],
    );
    expect(noLinks.primaryUrl, isNull);
  });

  test('CV statics are populated', () {
    expect(Cv.name, isNotEmpty);
    expect(Cv.shortName, isNotEmpty);
    expect(Cv.initials, isNotEmpty);
    expect(Cv.title, isNotEmpty);
    expect(Cv.platform, isNotEmpty);
    expect(Cv.years, greaterThan(0));
    expect(Cv.tagline, isNotEmpty);
    expect(Cv.location, isNotEmpty);
    expect(Cv.availability, isNotEmpty);
    expect(Cv.phone, isNotEmpty);
    expect(Cv.phoneRaw, isNotEmpty);
    expect(Cv.email, contains('@'));
    expect(Cv.github, startsWith('https://'));
    expect(Cv.htmlCv, startsWith('https://'));
    expect(Cv.badgeVerify, startsWith('https://'));
    expect(Cv.marketRepo, startsWith('https://'));
    expect(Cv.profile, isNotEmpty);
    expect(Cv.profileHighlights, isNotEmpty);
    expect(Cv.topSkills, isNotEmpty);
    expect(Cv.stats, isNotEmpty);
    expect(Cv.skills, isNotEmpty);
    expect(Cv.philosophy, isNotEmpty);
    expect(Cv.experience, isNotEmpty);
    expect(Cv.projects, isNotEmpty);
    expect(Cv.playProjects, isNotEmpty);
    expect(Cv.webProjects, isNotEmpty);
    expect(Cv.degreeTitle, isNotEmpty);
    expect(Cv.degreeOrg, isNotEmpty);
    expect(Cv.degreeNote, isNotEmpty);
    expect(Cv.certs, isNotEmpty);
  });

  test('CV constants can be constructed', () {
    const bullet = CvBullet('text', linkLabel: 'label', linkUrl: 'https://x');
    expect(bullet.text, 'text');
    expect(bullet.linkLabel, 'label');
    expect(bullet.linkUrl, 'https://x');

    const experience = CvExperience(
      role: 'r',
      company: 'c',
      location: 'l',
      period: 'p',
      bullets: [bullet],
      summary: 's',
      apps: ['elme'],
    );
    expect(experience.summary, 's');
    expect(experience.apps, ['elme']);
    expect(experience.bullets, [bullet]);

    const badge = CvBadge(kind: 'github', url: 'https://x');
    expect(badge.kind, 'github');
    expect(badge.url, 'https://x');

    const cert = CvCert(title: 't', org: 'o', url: 'https://x', cta: 'c');
    expect(cert.title, 't');
    expect(cert.org, 'o');
    expect(cert.url, 'https://x');
    expect(cert.cta, 'c');

    const stat = CvStat('1', 'one');
    expect(stat.value, '1');
    expect(stat.label, 'one');
  });
}
