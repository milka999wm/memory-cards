import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import '../data/sample_entries.dart'; // for availableTags
import '../models/entry.dart';

// The colors the user can choose for a memory card (first one = default grey).
final List<Color> _cardColors = [
  Colors.grey.shade300,
  Colors.red.shade200,
  Colors.orange.shade200,
  Colors.yellow.shade200,
  Colors.green.shade200,
  Colors.teal.shade200,
  Colors.blue.shade200,
  Colors.purple.shade200,
  Colors.pink.shade200,
];

// Screen for creating a new memory.
class CreateEntryScreen extends StatefulWidget {
  // If an entry is given, the screen opens it for viewing/editing
  // instead of creating a new one.
  final Entry? entry;

  const CreateEntryScreen({super.key, this.entry});

  @override
  State<CreateEntryScreen> createState() => _CreateEntryScreenState();
}

class _CreateEntryScreenState extends State<CreateEntryScreen> {
  // Controllers read what the user typed in each TextField.
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _textController = TextEditingController();

  // The date the user picked (starts as today).
  DateTime _selectedDate = DateTime.now();

  // Stage 4: the tags the user selected (a Set has no duplicates).
  final Set<String> _selectedTags = {};

  // Stage 5 Track A: path of the attached photo (null = no photo).
  String? _imagePath;

  // The chosen card color.
  Color _selectedColor = _cardColors.first;

  // When opening an existing memory, fill the form with its data.
  @override
  void initState() {
    super.initState();
    final entry = widget.entry;
    if (entry != null) {
      _titleController.text = entry.title;
      _textController.text = entry.text;
      _selectedDate = entry.date;
      _selectedTags.addAll(entry.tags);
      _imagePath = entry.imagePath;
      if (entry.color != null) _selectedColor = Color(entry.color!);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _textController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(), // no future memories
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  // Opens the gallery, copies the photo into the app's documents folder
  // (the picker's own copy is in a cache folder that can be cleaned up)
  // and remembers the new path.
  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80, // Compress slightly to save storage
    );
    if (picked == null) return;

    String path = picked.path;
    try {
      final dir = await getApplicationDocumentsDirectory();
      final copy = await File(picked.path).copy(
        '${dir.path}/${DateTime.now().millisecondsSinceEpoch}_${picked.name}',
      );
      path = copy.path;
    } catch (_) {
      // If copying fails, fall back to the original path.
    }
    if (!mounted) return;
    setState(() => _imagePath = path);
  }

  // Validates the form, builds an Entry and sends it back to HomeScreen.
  void _save() {
    final title = _titleController.text.trim();

    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please enter a title for your memory.'),
          backgroundColor: Colors.red.shade400,
        ),
      );
      return;
    }

    final newEntry = Entry(
      // Keep the old id when editing, so it replaces the same memory
      id: widget.entry?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      text: _textController.text.trim(),
      date: _selectedDate,
      tags: _selectedTags.toList(), // Convert Set to List
      imagePath: _imagePath,
      color: _selectedColor.toARGB32(),
    );

    Navigator.pop(context, newEntry);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade700,
      appBar: AppBar(
        title: Text(widget.entry == null ? 'New Memory' : 'Edit Memory'),
        actions: [
          TextButton(
            onPressed: _save,
            child: const Text('Save'),
          ),
        ],
      ),
      // Scrollable so the form still fits with tags + photo on small screens
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Title',
                hintText: 'Give this memory a name',
                prefixIcon: Icon(Icons.title),
                border: OutlineInputBorder(),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _textController,
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'What happened?',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(foregroundColor: Colors.white),
              onPressed: _pickDate,
              icon: const Icon(Icons.calendar_today),
              label: Text(DateFormat('EEE, d MMM yyyy').format(_selectedDate)),
            ),
            // ---- Tags (Stage 4) ----
            const SizedBox(height: 16),
            const Text('Tags',
                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: availableTags.map((tag) {
                return FilterChip(
                  label: Text(tag),
                  selected: _selectedTags.contains(tag),
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        _selectedTags.add(tag);
                      } else {
                        _selectedTags.remove(tag);
                      }
                    });
                  },
                );
              }).toList(),
            ),
            // ---- Card color ----
            const SizedBox(height: 16),
            const Text('Card color',
                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: _cardColors.map((color) {
                final isSelected = color == _selectedColor;
                return GestureDetector(
                  onTap: () => setState(() => _selectedColor = color),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected ? Colors.black : Colors.grey,
                        width: isSelected ? 3 : 1,
                      ),
                    ),
                    child: isSelected
                        ? const Icon(Icons.check, color: Colors.black)
                        : null,
                  ),
                );
              }).toList(),
            ),
            // ---- Photo (Stage 5 Track A) ----
            const SizedBox(height: 16),
            if (_imagePath != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(
                  File(_imagePath!),
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              Row(
                children: [
                  TextButton(
                    style: TextButton.styleFrom(foregroundColor: Colors.white),
                    onPressed: _pickPhoto,
                    child: const Text('Change photo'),
                  ),
                  TextButton(
                    style: TextButton.styleFrom(foregroundColor: Colors.white),
                    onPressed: () => setState(() => _imagePath = null),
                    child: const Text('Remove photo'),
                  ),
                ],
              ),
            ] else
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(foregroundColor: Colors.white),
                onPressed: _pickPhoto,
                icon: const Icon(Icons.photo_library),
                label: const Text('Add Photo'),
              ),
          ],
        ),
      ),
    );
  }
}
