import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:url_launcher/url_launcher.dart';

class MarkdownText extends StatelessWidget {
  const MarkdownText({required this.text, super.key, this.style});

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final String cleanedText = text
        // Replace escaped newlines with actual newlines.
        .replaceAll(r'\n', '\n')
        // Replace escaped quotes with actual quotes.
        .replaceAll(r'\"', '"');

    return MarkdownBody(
      data: cleanedText,
      styleSheet: MarkdownStyleSheet.fromTheme(
        Theme.of(context),
      ).copyWith(p: style ?? DefaultTextStyle.of(context).style),
      onTapLink: (String text, String? href, String title) {
        if (href != null) {
          _launchURL(context: context, url: href);
        }
      },
    );
  }

  Future<void> _launchURL({
    required BuildContext context,
    required String url,
  }) async {
    final Uri uri = Uri.parse(url);
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      } else if (context.mounted) {
        _showErrorSnackBar(context: context, url: uri);
      }
    } catch (e) {
      if (context.mounted) {
        _showErrorSnackBar(context: context, url: uri);
      }
    }
  }

  void _showErrorSnackBar({required BuildContext context, required Uri url}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: RichText(
          text: TextSpan(
            text: 'Could not launch ${url.path}. ',
            style: TextStyle(color: Theme.of(context).colorScheme.onPrimary),
            children: <InlineSpan>[
              const TextSpan(
                text:
                    'You can copy this link and paste it into your browser:\n',
              ),
              TextSpan(
                text: url.toString(),
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  // Makes the URL look like a clickable link
                  decoration: TextDecoration.underline,
                ),
                recognizer: TapGestureRecognizer()
                  ..onTap = () =>
                      Clipboard.setData(ClipboardData(text: url.toString())),
              ),
            ],
          ),
        ),
        action: SnackBarAction(
          label: 'Copy',
          onPressed: () =>
              Clipboard.setData(ClipboardData(text: url.toString())),
        ),
        // Extended duration for readability.
        duration: const Duration(seconds: 10),
      ),
    );
  }
}
