import 'cv_data.dart';

/// Hash-based routes, the same ones the HTML CV uses, so old links keep working:
/// tabs `#home #work #skills #contact`, pushed pages `#about #experience
/// `#education`, and case studies `#elme #aura #salaty #market`.
class CvRoute {
  CvRoute._();

  static const tabs = ['home', 'work', 'skills', 'contact'];

  static const tabTitles = {
    'home': 'Portfolio',
    'work': 'Work',
    'skills': 'Skills',
    'contact': 'Contact',
  };

  static const tabSubtitles = {
    'home': 'Omar Mahmoud Gouda',
    'work': 'Apps · Experience · Education',
    'skills': 'The stack I ship with',
    'contact': "Let's build something",
  };

  static const pushed = ['about', 'experience', 'education'];

  static const pushedTitles = {
    'about': 'About me',
    'experience': 'Experience',
    'education': 'Education & Certifications',
  };

  /// Normalises `window.location.hash` into a known route.
  static String parse(String raw) {
    var r = raw.trim();
    if (r.startsWith('#')) r = r.substring(1);
    if (r.startsWith('/')) r = r.substring(1);
    if (r.startsWith('project-')) r = r.substring('project-'.length);
    r = r.toLowerCase();
    return isKnown(r) ? r : 'home';
  }

  /// Accepts anything the engine or the browser may hand us: `#salaty`,
  /// `salaty`, `/flutter-cv/#salaty` or a bare path segment.
  static String fromLocation(String location) {
    final uri = Uri.tryParse(location);
    if (uri != null && uri.hasFragment) return parse(uri.fragment);
    if (uri != null && uri.pathSegments.isNotEmpty) return parse(uri.pathSegments.last);
    return parse(location);
  }

  static bool isTab(String route) => tabs.contains(route);

  static bool isPushed(String route) => pushed.contains(route);

  static bool isProject(String route) => Cv.projectById(route) != null;

  static bool isKnown(String route) =>
      isTab(route) || isPushed(route) || isProject(route);

  /// Document title for a route.
  static String titleOf(String route) {
    if (isTab(route)) return tabTitles[route]!;
    if (isPushed(route)) return pushedTitles[route]!;
    final p = Cv.projectById(route);
    return p == null ? 'Portfolio' : '${p.name} — ${p.kicker}';
  }
}
