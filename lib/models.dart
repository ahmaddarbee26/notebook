import 'package:flutter/material.dart';

const List<String> noteTypes = ['Lecture note', 'Important date', 'Other'];

const List<Color> courseColors = [
  Colors.indigo,
  Colors.teal,
  Colors.pink,
  Colors.orange,
  Colors.green,
  Colors.purple,
];

class Course {
  Course({
    required this.name,
    required this.code,
    required this.instructor,
    required this.description,
    required this.color,
  });

  String name;
  String code;
  String instructor;
  String description;
  Color color;
  final List<Note> notes = [];
}

class Note {
  Note({
    required this.title,
    required this.content,
    required this.type,
    this.eventDate,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  String title;
  String content;
  String type;
  DateTime? eventDate;
  bool bookmarked = false;
  final DateTime createdAt;
}

final List<Course> courses = _sampleCourses();

List<Course> _sampleCourses() {
  final mobile = Course(
    name: 'Mobile Application Development',
    code: 'CS401',
    instructor: 'Dr. Mohammed Jabari',
    description: 'Flutter and Dart.',
    color: Colors.indigo,
  );
  mobile.notes.add(Note(
    title: 'Introduction to StatefulWidget',
    content: 'setState rebuilds the widget.',
    type: 'Lecture note',
    createdAt: DateTime(2026, 12, 1),
  ));
  mobile.notes.add(Note(
    title: 'Project submission',
    content: 'Submit the Flutter app.',
    type: 'Important date',
    eventDate: DateTime(2026, 12, 20),
    createdAt: DateTime(2026, 12, 2),
  )..bookmarked = true);

  return [mobile];
}

String formatDate(DateTime date) => '${date.day}/${date.month}/${date.year}';
