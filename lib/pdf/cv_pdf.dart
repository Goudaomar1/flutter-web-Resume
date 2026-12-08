import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../cv_data.dart';

/// Builds the printable résumé: A4, two pages, same structure as the HTML
/// version's print sheet (page 1 — header, profile, skills, NTG Clarity entry
/// + Elme; page 2 — Aura, Salaty, freelance, web project, education).
class CvPdf {
  CvPdf._();

  static const filename = 'Omar_Mahmoud_Gouda_Flutter_Developer_CV.pdf';
  static const defaultAccentHex = '#0A84FF';

  static final PdfColor _ink = PdfColor.fromHex('#1B2231');
  static final PdfColor _muted = PdfColor.fromHex('#5B6475');
  static final PdfColor _rule = PdfColor.fromHex('#D8DEE8');

  /// Generates the PDF. [accentHex] tints headings and bullets to match the
  /// app's theme colour. Layout runs twice: once to learn the page count for
  /// the "Page x of y" footer, once for the final file.
  static Future<Uint8List> build({String accentHex = defaultAccentHex}) async {
    final theme = await _loadFonts();
    final accent = PdfColor.fromHex(accentHex);
    final probe = _document(theme, accent, totalPages: 0);
    probe.save();
    final total = probe.document.pdfPageList.pages.length;
    return _document(theme, accent, totalPages: total).save();
  }

  static Future<pw.ThemeData> _loadFonts() async {
    final regular = pw.Font.ttf(await rootBundle.load('assets/fonts/Roboto-Regular.ttf'));
    final bold = pw.Font.ttf(await rootBundle.load('assets/fonts/Roboto-Bold.ttf'));
    return pw.ThemeData.withFont(
      base: regular,
      bold: bold,
      italic: regular,
      boldItalic: bold,
    );
  }

  static pw.Document _document(
    pw.ThemeData theme,
    PdfColor accent, {
    required int totalPages,
  }) {
    final doc = pw.Document(
      title: '${Cv.name} — ${Cv.title}',
      author: Cv.name,
      creator: 'flutter-cv',
      theme: theme,
    );
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(46, 44, 46, 40),
        theme: theme,
        build: (_) => [
          ..._header(accent),
          _section('Profile', [pw.Text(Cv.profile, style: _body())]),
          _section('Top skills', [_skillsGrid()]),
          _section('Experience', [
            _experience(Cv.experience.first, accent),
            if (Cv.projectById('elme') case final p?) _appBlock(p, accent),
          ]),
          pw.NewPage(),
          _section('Experience (continued)', [
            for (final id in const ['aura', 'salaty'])
              if (Cv.projectById(id) case final p?) _appBlock(p, accent),
            _experience(Cv.experience[1], accent),
            _webProject(accent),
          ], first: true),
          _section('Education & Certifications', [
            pw.Wrap(
              spacing: 4,
              children: [
                pw.Text(Cv.degreeTitle, style: _t(11, bold: true)),
                pw.Text('— ${Cv.degreeOrg}', style: _t(10.8, color: _muted)),
              ],
            ),
            pw.SizedBox(height: 2),
            pw.Text(Cv.degreeNote, style: _t(10.2, color: _muted)),
            pw.SizedBox(height: 8),
            for (final c in Cv.certs) _cert(c, accent),
          ]),
        ],
        footer: (ctx) => _footer(ctx.pageNumber, totalPages),
      ),
    );
    return doc;
  }

  // ---------------------------------------------------------------- styles

  static pw.TextStyle _t(
    double size, {
    bool bold = false,
    PdfColor? color,
    double height = 1.3,
    double? letterSpacing,
  }) =>
      pw.TextStyle(
        fontSize: size,
        fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
      );

  static pw.TextStyle _body({double size = 10.6}) => _t(size, color: _ink, height: 1.42);

  // -------------------------------------------------------------- building

  static List<pw.Widget> _header(PdfColor accent) => [
        pw.Text(Cv.name, style: _t(25, bold: true, color: _ink, letterSpacing: -0.6)),
        pw.SizedBox(height: 2),
        pw.Text('${Cv.title}  |  ${Cv.platform}', style: _t(12.5, bold: true, color: accent)),
        pw.SizedBox(height: 5),
        pw.Wrap(
          spacing: 0,
          children: [
            pw.Text('${Cv.location}  ·  ${Cv.phone}  ·  ${Cv.email}  ·  ', style: _t(10, color: _muted)),
            pw.UrlLink(
              destination: Cv.github,
              child: pw.Text('github.com/Goudaomar1', style: _t(10, color: accent)),
            ),
          ],
        ),
        pw.SizedBox(height: 7),
        pw.Container(
          decoration: pw.BoxDecoration(
            border: pw.Border(bottom: pw.BorderSide(color: accent, width: 2)),
          ),
        ),
        pw.SizedBox(height: 12),
      ];

  static pw.Widget _section(String title, List<pw.Widget> children, {bool first = false}) =>
      pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(title.toUpperCase(), style: _t(10.6, bold: true, color: _muted, letterSpacing: 1.2)),
          pw.SizedBox(height: 3),
          pw.Divider(height: 1, thickness: 0.8, color: _rule),
          pw.SizedBox(height: first ? 3 : 9),
          ...children,
          pw.SizedBox(height: 15),
        ],
      );

  static pw.Widget _skillsGrid() {
    const gap = 12.0;
    final width = (PdfPageFormat.a4.width - 92 - gap) / 2;
    return pw.Wrap(
      spacing: gap,
      runSpacing: 6,
      children: [
        for (final g in Cv.skills)
          pw.Container(
            width: width,
            child: pw.RichText(
              text: pw.TextSpan(
                style: _t(9.8, color: _ink, height: 1.4),
                children: [
                  pw.TextSpan(text: '${g.group}: ', style: _t(9.8, bold: true, color: _ink, height: 1.4)),
                  pw.TextSpan(text: g.items.join(' · ')),
                ],
              ),
            ),
          ),
      ],
    );
  }

  static pw.Widget _titleRow(String bold, String meta) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(bold, style: _t(11.4, bold: true)),
          pw.SizedBox(height: 1),
          pw.Text(meta, style: _t(10.2, color: _muted)),
        ],
      );

  static pw.Widget _bullet(String text, PdfColor accent) => pw.Bullet(
        text: text,
        style: _body(size: 10.4),
        bulletColor: accent,
        bulletSize: 3,
        margin: const pw.EdgeInsets.only(bottom: 3.4),
        bulletMargin: const pw.EdgeInsets.only(top: 5.6, right: 7),
      );

  static pw.Widget _experience(CvExperience x, PdfColor accent) => pw.Container(
        padding: const pw.EdgeInsets.only(bottom: 12),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            _titleRow('${x.role} — ${x.company}', '${x.location} · ${x.period}'),
            if (x.summary != null) ...[
              pw.SizedBox(height: 4),
              pw.Text(x.summary!, style: _body()),
            ],
            pw.SizedBox(height: 4),
            for (final b in x.bullets) ...[
              _bullet(b.text, accent),
              if (b.linkUrl != null)
                pw.Padding(
                  padding: const pw.EdgeInsets.only(left: 16, bottom: 3.5),
                  child: pw.UrlLink(
                    destination: b.linkUrl!,
                    child: pw.Text('${b.linkLabel} · ${b.linkUrl}', style: _t(9.4, color: accent)),
                  ),
                ),
            ],
          ],
        ),
      );

  static pw.Widget _appBlock(CvProject p, PdfColor accent) => pw.Container(
        padding: const pw.EdgeInsets.only(bottom: 12),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            _titleRow('${p.name} — ${p.kicker}', '${p.client}${p.metric != null ? ' · ${p.metric} ${p.metricLabel}' : ''}'),
            if (p.primaryUrl != null) ...[
              pw.SizedBox(height: 3),
              pw.UrlLink(
                destination: p.primaryUrl!,
                child: pw.Text(p.primaryUrl!, style: _t(9.4, color: accent)),
              ),
            ],
            pw.SizedBox(height: 4),
            for (final h in p.highlights) _bullet(h, accent),
          ],
        ),
      );

  static pw.Widget _webProject(PdfColor accent) {
    final web = Cv.webProjects;
    if (web.isEmpty) return pw.SizedBox(height: 0);
    return pw.Container(
      padding: const pw.EdgeInsets.only(bottom: 12),
      child: pw.Wrap(
        spacing: 4,
        children: [
          pw.Text('Selected web project — ', style: _t(11.4, bold: true)),
          for (final p in web) ...[
            pw.Text('${p.name} (${p.kicker}) ', style: _body()),
            if (p.primaryUrl != null)
              pw.UrlLink(
                destination: p.primaryUrl!,
                child: pw.Text(p.primaryUrl!, style: _t(9.8, color: accent)),
              ),
          ],
        ],
      ),
    );
  }

  static pw.Widget _cert(CvCert c, PdfColor accent) => pw.Container(
        padding: const pw.EdgeInsets.only(bottom: 5),
        child: pw.Wrap(
          spacing: 4,
          children: [
            pw.Text(c.title, style: _t(10.8, bold: true)),
            pw.Text('— ${c.org}', style: _t(10.4, color: _muted)),
            if (c.url != null)
              pw.UrlLink(
                destination: c.url!,
                child: pw.Text('· ${c.url}', style: _t(9.4, color: accent)),
              ),
          ],
        ),
      );

  static pw.Widget _footer(int page, int total) => pw.Container(
        margin: const pw.EdgeInsets.only(top: 6),
        padding: const pw.EdgeInsets.only(top: 5),
        decoration: pw.BoxDecoration(
          border: pw.Border(top: pw.BorderSide(color: _rule, width: 0.8)),
        ),
        child: pw.Row(
          children: [
            pw.Expanded(
              child: pw.Text(
                '${Cv.name} · ${Cv.title} · ${Cv.phone} · ${Cv.email}',
                style: _t(8.6, color: _muted),
              ),
            ),
            pw.Text(
              total > 1 ? 'Page $page of $total' : 'Page $page',
              style: _t(8.6, color: _muted),
            ),
          ],
        ),
      );
}
