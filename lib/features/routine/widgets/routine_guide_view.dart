import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class RoutineGuideView extends StatelessWidget {
  const RoutineGuideView({super.key});

  @override
  Widget build(BuildContext context) {
    // Load HTML manually and display basic structure?
    // Or just display static content since the asset is static?
    // Requirement says "Display asset HTML inside app".
    // I can read it and display text.
    // Or better: Use a simple recursive parser to TextSpans.
    // For simplicity and offline rule: Read asset string and parse manually.

    return FutureBuilder<String>(
      future: rootBundle.loadString(
        'assets/routine/complete_fat_loss_health_guide.html',
      ),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final html = snapshot.data!;
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: _HtmlRenderer(htmlContent: html),
        );
      },
    );
  }
}

class _HtmlRenderer extends StatelessWidget {
  final String htmlContent;
  const _HtmlRenderer({required this.htmlContent});

  @override
  Widget build(BuildContext context) {
    // Very Basic Parser
    // Split by tags
    // <h1> -> HeadlineLarge
    // <h2> -> HeadlineMedium
    // <p> -> BodyMedium
    // <li> -> Row(dot, Text)
    // <table> -> Table widget? (Parses <tr> <td>)

    final List<Widget> children = [];

    // Regex based parsing is fragile but works for known robust asset content.
    // Step 1: Remove head/style
    String body = htmlContent;
    final bodyMatch = RegExp(
      r'<body>(.*?)</body>',
      dotAll: true,
    ).firstMatch(htmlContent);
    if (bodyMatch != null) body = bodyMatch.group(1)!;

    // Remove comments
    body = body.replaceAll(RegExp(r'<!--.*?-->', dotAll: true), '');

    // Split by block tags roughly
    final RegExp blockRegex = RegExp(
      r'<(h[1-6]|p|ul|table)>(.*?)</\1>',
      dotAll: true,
    );
    final matches = blockRegex.allMatches(body);

    // Note: Regex won't matching nested lists properly or mixed content perfectly.
    // But the asset is flat.

    for (final m in matches) {
      final tag = m.group(1);
      final content = m.group(2)?.trim() ?? '';

      if (tag!.startsWith('h')) {
        children.add(
          Text(
            _stripTags(content),
            style: tag == 'h1'
                ? Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: Colors.redAccent,
                    fontWeight: FontWeight.bold,
                  )
                : Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
        );
        children.add(const SizedBox(height: 8));
      } else if (tag == 'p') {
        children.add(
          Text(
            _stripTags(
              content,
            ), // Strip <em> etc for now or handle basic formatting
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        );
        children.add(const SizedBox(height: 12));
      } else if (tag == 'ul') {
        // Parse LIs
        final liRegex = RegExp(r'<li>(.*?)</li>', dotAll: true);
        final lis = liRegex.allMatches(content);
        for (final li in lis) {
          children.add(
            Padding(
              padding: const EdgeInsets.only(bottom: 4.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '• ',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Expanded(child: Text(_stripTags(li.group(1)!))),
                ],
              ),
            ),
          );
        }
        children.add(const SizedBox(height: 12));
      } else if (tag == 'table') {
        // Parse Table
        children.add(_buildTable(context, content));
        children.add(const SizedBox(height: 12));
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    );
  }

  String _stripTags(String html) {
    return html
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll('&amp;', '&')
        .trim();
  }

  Widget _buildTable(BuildContext context, String tableHtml) {
    final rows = <TableRow>[];
    final trRegex = RegExp(r'<tr>(.*?)</tr>', dotAll: true);
    final trMatches = trRegex.allMatches(tableHtml);

    for (final tr in trMatches) {
      final cells = <Widget>[];
      final content = tr.group(1)!;
      final tdRegex = RegExp(r'<(td|th)>(.*?)</\1>', dotAll: true);
      final tdMatches = tdRegex.allMatches(content);

      for (final td in tdMatches) {
        final isHeader = td.group(1) == 'th';
        cells.add(
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              _stripTags(td.group(2)!),
              style: isHeader
                  ? const TextStyle(fontWeight: FontWeight.bold)
                  : null,
            ),
          ),
        );
      }
      rows.add(TableRow(children: cells));
    }

    return Table(
      border: TableBorder.all(color: Colors.grey.shade300),
      children: rows,
    );
  }
}
