import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/entry.dart';

// A single card shown in the feed for one Entry.
class EntryCard extends StatelessWidget {
  final Entry entry;

  // The current search text. Matching parts are highlighted in yellow.
  final String highlight;

  const EntryCard({super.key, required this.entry, this.highlight = ''});

  // Builds a Text where every match of [highlight] has a yellow background.
  Widget _highlightedText(String text, TextStyle? style, {int? maxLines}) {
    if (highlight.isEmpty) {
      return Text(
        text,
        style: style,
        maxLines: maxLines,
        overflow: TextOverflow.ellipsis,
      );
    }
    final lowerText = text.toLowerCase();
    final lowerQuery = highlight.toLowerCase();
    final spans = <TextSpan>[];
    int start = 0;
    while (true) {
      final index = lowerText.indexOf(lowerQuery, start);
      if (index == -1) {
        spans.add(TextSpan(text: text.substring(start)));
        break;
      }
      if (index > start) {
        spans.add(TextSpan(text: text.substring(start, index)));
      }
      spans.add(
        TextSpan(
          text: text.substring(index, index + highlight.length),
          style: const TextStyle(
            backgroundColor: Colors.yellow,
            color: Colors.black,
          ),
        ),
      );
      start = index + highlight.length;
    }
    return Text.rich(
      TextSpan(style: style, children: spans),
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
    );
  }

  // Returns a color for each tag name.
  Color _tagColor(String tag) {
    const colors = {
      'Travel': Colors.blue,
      'Food': Colors.orange,
      'Erasmus': Colors.purple,
      'Ideas': Colors.green,
      'Culture': Colors.red,
      'Other': Colors.grey,
    };
    return colors[tag] ?? Colors.grey;
  }

  @override
  Widget build(BuildContext context) {
    final dateString = DateFormat('EEE, d MMM').format(entry.date);
    return Card(
      // The color the user picked (grey if none was chosen)
      color: entry.color != null ? Color(entry.color!) : Colors.grey.shade300,
      elevation: 8,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      clipBehavior: Clip.antiAlias, // keeps the color bar inside the rounded corners
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Color bar on the left edge
            Container(width: 4, color: Colors.deepPurple),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Photo thumbnail (Stage 5 Track A)
                    if (entry.imagePath != null) ...[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(
                          File(entry.imagePath!),
                          height: 160,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          // If the file was deleted, show a placeholder instead of crashing
                          errorBuilder: (context, error, stackTrace) => Container(
                            height: 160,
                            width: double.infinity,
                            color: Colors.grey.shade300,
                            child: const Icon(
                              Icons.broken_image_outlined,
                              color: Colors.grey,
                              size: 40,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                    // Title (left) and date (right) on the same line
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: _highlightedText(
                            entry.title,
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.deepPurple,
                                ),
                            maxLines: 2,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          dateString,
                          style: TextStyle(color: Colors.deepPurple.shade300),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // Text preview — capped at 3 lines
                    if (entry.text.isEmpty)
                      const Text(
                        'No description',
                        style: TextStyle(color: Colors.grey),
                      )
                    else
                      _highlightedText(
                        entry.text,
                        TextStyle(color: Colors.blue.shade800),
                        maxLines: 3,
                      ),
                    // Tag chips (Stage 4)
                    if (entry.tags.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 4,
                        runSpacing: 4,
                        children: entry.tags
                            .map(
                              (tag) => Chip(
                                label: _highlightedText(tag, null),
                                visualDensity: VisualDensity.compact,
                                backgroundColor:
                                    _tagColor(tag).withValues(alpha: 0.2),
                                side: BorderSide(color: _tagColor(tag)),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
