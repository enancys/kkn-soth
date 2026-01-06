// lib/widgets/news_content_widget.dart
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../models/news_model.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_html/flutter_html.dart';

class NewsContentWidget extends StatelessWidget {
  final NewsContent content;

  const NewsContentWidget({super.key, required this.content});

  @override
  Widget build(BuildContext context) {
    switch (content.type) {
      case 'text':
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Html(
            data: content.value,
            style: {
              "p": Style(fontSize: FontSize(16), lineHeight: LineHeight(1.5)),
              "strong": Style(fontWeight: FontWeight.bold),
              "h3": Style(
                fontSize: FontSize(20),
                fontWeight: FontWeight.bold,
                margin: Margins.symmetric(vertical: 12),
              ),
              "h4": Style(
                fontSize: FontSize(18),
                fontWeight: FontWeight.bold,
                margin: Margins.only(top: 10, bottom: 6),
              ),
              "ul": Style(margin: Margins.only(left: 16, bottom: 10)),
              "li": Style(fontSize: FontSize(16), lineHeight: LineHeight(1.5)),
              "em": Style(fontStyle: FontStyle.italic),
            },
          ),
        );

      case 'image':
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Image.network(content.value, fit: BoxFit.cover),
        );

      case 'video':
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: GestureDetector(
            onTap: () async {
              if (await canLaunchUrl(Uri.parse(content.value))) {
                launchUrl(Uri.parse(content.value));
              }
            },
            child: Container(
              color: Colors.black12,
              height: 200,
              child: const Center(
                child: Icon(
                  Icons.play_circle_fill,
                  size: 50,
                  color: Colors.red,
                ),
              ),
            ),
          ),
        );

      default:
        return const SizedBox.shrink();
    }
  }
}
