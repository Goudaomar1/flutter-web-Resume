import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_cv/cv_data.dart';
import 'package:flutter_cv/cv_routes.dart';

void main() {
  group('CvRoute.parse', () {
    test('normalises hashes, slashes, project- prefixes and case', () {
      expect(CvRoute.parse(''), 'home');
      expect(CvRoute.parse('  work  '), 'work');
      expect(CvRoute.parse('#work'), 'work');
      expect(CvRoute.parse('#/salaty'), 'salaty');
      expect(CvRoute.parse('/skills'), 'skills');
      expect(CvRoute.parse('project-elme'), 'elme');
      expect(CvRoute.parse('#project-ELME'), 'elme');
      expect(CvRoute.parse('WORK'), 'work');
    });

    test('unknown routes fall back to home', () {
      expect(CvRoute.parse('nope'), 'home');
      expect(CvRoute.parse('#nope'), 'home');
      expect(CvRoute.parse('#project-nope'), 'home');
      expect(CvRoute.parse('about me'), 'home');
    });
  });

  group('CvRoute.fromLocation', () {
    test('reads hash fragments first', () {
      expect(CvRoute.fromLocation('http://localhost:8080/#work'), 'work');
      expect(CvRoute.fromLocation('http://localhost:8080/flutter-cv/#salaty'), 'salaty');
      expect(CvRoute.fromLocation('#/salaty'), 'salaty');
      expect(CvRoute.fromLocation('#project-elme'), 'elme');
    });

    test('falls back to the last path segment, then to a bare location', () {
      expect(CvRoute.fromLocation('http://localhost:8080/flutter-cv/work'), 'work');
      expect(CvRoute.fromLocation('/flutter-cv/salaty'), 'salaty');
      expect(CvRoute.fromLocation('http://localhost:8080/'), 'home'); // root path, no last segment match
      expect(CvRoute.fromLocation('salaty'), 'salaty');
      expect(CvRoute.fromLocation(''), 'home');
      expect(CvRoute.fromLocation('nope'), 'home');
    });
  });

  test('route classification', () {
    for (final tab in CvRoute.tabs) {
      expect(CvRoute.isTab(tab), isTrue, reason: tab);
      expect(CvRoute.isKnown(tab), isTrue, reason: tab);
      expect(CvRoute.isPushed(tab), isFalse, reason: tab);
      expect(CvRoute.isProject(tab), isFalse, reason: tab);
    }
    for (final pushed in CvRoute.pushed) {
      expect(CvRoute.isPushed(pushed), isTrue, reason: pushed);
      expect(CvRoute.isKnown(pushed), isTrue, reason: pushed);
      expect(CvRoute.isTab(pushed), isFalse, reason: pushed);
    }
    for (final p in Cv.projects) {
      expect(CvRoute.isProject(p.id), isTrue, reason: p.id);
      expect(CvRoute.isKnown(p.id), isTrue, reason: p.id);
    }
    expect(CvRoute.isProject('nope'), isFalse);
    expect(CvRoute.isKnown('nope'), isFalse);
  });

  test('titles cover tabs, pushed pages, projects and unknowns', () {
    expect(CvRoute.titleOf('home'), 'Portfolio');
    expect(CvRoute.titleOf('work'), 'Work');
    expect(CvRoute.titleOf('skills'), 'Skills');
    expect(CvRoute.titleOf('contact'), 'Contact');
    expect(CvRoute.titleOf('about'), 'About me');
    expect(CvRoute.titleOf('experience'), 'Experience');
    expect(CvRoute.titleOf('education'), 'Education & Certifications');
    final p = Cv.projects.first;
    expect(CvRoute.titleOf(p.id), '${p.name} — ${p.kicker}');
    expect(CvRoute.titleOf('nope'), 'Portfolio');
  });

  test('CvRoute maps match CvRoute.titleOf output', () {
    expect(CvRoute.tabTitles, isNotEmpty);
    expect(CvRoute.tabSubtitles, isNotEmpty);
    expect(CvRoute.pushedTitles, isNotEmpty);
  });
}
