import 'package:flutter/material.dart';

import 'models.dart';

const String loginEmail = 'student@test.com';
const String loginPassword = '1234';

String? requiredText(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'This field is required';
  }
  return null;
}

String? validateEmail(String? value) {
  final email = value?.trim() ?? '';
  if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
    return 'Enter a valid email';
  }
  return null;
}

String? validatePassword(String? value) {
  return (value == null || value.isEmpty) ? 'Enter your password' : null;
}

class ItemCard extends StatelessWidget {
  const ItemCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.leading,
    this.trailing,
  });

  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Widget? leading;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: leading,
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: trailing ?? const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final formKey = GlobalKey<FormState>();
  String email = '';
  String password = '';

  void login() {
    if (!formKey.currentState!.validate()) return;
    formKey.currentState!.save();

    if (email == loginEmail && password == loginPassword) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomePage()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Wrong email or password')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SizedBox(
          width: 300,
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.auto_stories, size: 72),
                const SizedBox(height: 12),
                const Text(
                  'My Courses Notebook',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 24),
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  validator: validateEmail,
                  onSaved: (value) => email = value!.trim(),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Password',
                    border: OutlineInputBorder(),
                  ),
                  obscureText: true,
                  validator: validatePassword,
                  onSaved: (value) => password = value!,
                ),
                const SizedBox(height: 20),
                ElevatedButton(onPressed: login, child: const Text('Login')),
                const SizedBox(height: 12),
                const Text(
                  'Email: student@test.com\nPassword: 1234',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int tab = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [const CoursesPage(), const DatesPage(), const ProfilePage()];

    return Scaffold(
      body: pages[tab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (index) => setState(() => tab = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.menu_book), label: 'Courses'),
          NavigationDestination(icon: Icon(Icons.event), label: 'Dates'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}

class CoursesPage extends StatefulWidget {
  const CoursesPage({super.key});

  @override
  State<CoursesPage> createState() => _CoursesPageState();
}

class _CoursesPageState extends State<CoursesPage> {
  Future<void> openAddCourse() async {
    final course = await Navigator.push<Course>(
      context,
      MaterialPageRoute(builder: (_) => const AddCoursePage()),
    );
    if (!mounted || course == null) return;
    setState(() {
      courses.add(course);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Courses')),
      floatingActionButton: FloatingActionButton(
        onPressed: openAddCourse,
        child: const Icon(Icons.add),
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          for (final course in courses)
            ItemCard(
              leading: CircleAvatar(backgroundColor: course.color, radius: 12),
              title: course.name,
              subtitle: '${course.code} · ${course.instructor}',
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => CourseDetailsPage(course: course)),
                );
                setState(() {});
              },
            ),
        ],
      ),
    );
  }
}

class AddCoursePage extends StatefulWidget {
  const AddCoursePage({super.key, this.course});

  final Course? course;

  @override
  State<AddCoursePage> createState() => _AddCoursePageState();
}

class _AddCoursePageState extends State<AddCoursePage> {
  final formKey = GlobalKey<FormState>();
  String name = '';
  String code = '';
  String instructor = '';
  String description = '';
  late Color color = widget.course?.color ?? courseColors.first;

  void reset() {
    setState(() {
      color = widget.course?.color ?? courseColors.first;
    });
    formKey.currentState!.reset();
  }

  void submit() {
    if (!formKey.currentState!.validate()) return;
    formKey.currentState!.save();

    final course = widget.course ??
        Course(name: '', code: '', instructor: '', description: '', color: courseColors.first);
    course
      ..name = name
      ..code = code
      ..instructor = instructor
      ..description = description
      ..color = color;
    Navigator.pop(context, course);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.course == null ? 'Add Course' : 'Edit Course'),
      ),
      body: Form(
        key: formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              initialValue: widget.course?.name ?? '',
              decoration: const InputDecoration(labelText: 'Course name'),
              validator: requiredText,
              onSaved: (value) => name = value!.trim(),
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: widget.course?.code ?? '',
              decoration: const InputDecoration(labelText: 'Course code'),
              validator: requiredText,
              onSaved: (value) => code = value!.trim(),
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: widget.course?.instructor ?? '',
              decoration: const InputDecoration(labelText: 'Instructor'),
              validator: requiredText,
              onSaved: (value) => instructor = value!.trim(),
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: widget.course?.description ?? '',
              decoration: const InputDecoration(labelText: 'Description'),
              onSaved: (value) => description = value!.trim(),
            ),
            const SizedBox(height: 20),
            const Text('Color'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              children: [
                for (final option in courseColors)
                  GestureDetector(
                    onTap: () => setState(() => color = option),
                    child: CircleAvatar(
                      radius: 18,
                      backgroundColor: option,
                      child: color == option
                          ? const Icon(Icons.check, color: Colors.white)
                          : null,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(onPressed: reset, child: const Text('Reset')),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(onPressed: submit, child: const Text('Save')),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class CourseDetailsPage extends StatefulWidget {
  const CourseDetailsPage({super.key, required this.course});

  final Course course;

  @override
  State<CourseDetailsPage> createState() => _CourseDetailsPageState();
}

class _CourseDetailsPageState extends State<CourseDetailsPage> {
  String search = '';
  String? typeFilter;
  bool bookmarkedOnly = false;

  Future<void> openAddNote() async {
    final note = await Navigator.push<Note>(
      context,
      MaterialPageRoute(builder: (_) => const AddNotePage()),
    );
    if (!mounted || note == null) return;
    setState(() {
      widget.course.notes.add(note);
    });
  }

  @override
  Widget build(BuildContext context) {
    final query = search.toLowerCase();
    final shown = widget.course.notes.where((note) {
      return (typeFilter == null || note.type == typeFilter) &&
          (!bookmarkedOnly || note.bookmarked) &&
          (note.title.toLowerCase().contains(query) ||
              note.content.toLowerCase().contains(query));
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.course.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AddCoursePage(course: widget.course),
                ),
              );
              setState(() {});
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () {
              courses.remove(widget.course);
              Navigator.pop(context);
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: openAddNote,
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search by title or content',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) => setState(() => search = value),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButton<String?>(
                    value: typeFilter,
                    isExpanded: true,
                    items: [
                      const DropdownMenuItem<String?>(
                        value: null,
                        child: Text('All types'),
                      ),
                      for (final type in noteTypes)
                        DropdownMenuItem<String?>(value: type, child: Text(type)),
                    ],
                    onChanged: (value) => setState(() => typeFilter = value),
                  ),
                ),
                const SizedBox(width: 12),
                FilterChip(
                  avatar: const Icon(Icons.star, size: 18),
                  label: const Text('Bookmarked'),
                  selected: bookmarkedOnly,
                  onSelected: (value) => setState(() => bookmarkedOnly = value),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: shown.isEmpty
                ? const Center(child: Text('No notes yet.'))
                : ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    children: [
                      for (final note in shown)
                        ItemCard(
                          title: note.title,
                          subtitle: note.type,
                          trailing: IconButton(
                            icon: Icon(note.bookmarked ? Icons.star : Icons.star_border),
                            onPressed: () => setState(() => note.bookmarked = !note.bookmarked),
                          ),
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => NoteDetailsPage(
                                  course: widget.course,
                                  note: note,
                                ),
                              ),
                            );
                            setState(() {});
                          },
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class AddNotePage extends StatefulWidget {
  const AddNotePage({super.key, this.note});

  final Note? note;

  @override
  State<AddNotePage> createState() => _AddNotePageState();
}

class _AddNotePageState extends State<AddNotePage> {
  final formKey = GlobalKey<FormState>();
  String title = '';
  String content = '';
  late String type = widget.note?.type ?? noteTypes.first;
  late DateTime? date = widget.note?.eventDate;

  Future<void> pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: date ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (!mounted || picked == null) return;
    setState(() => date = picked);
  }

  void reset() {
    setState(() {
      type = widget.note?.type ?? noteTypes.first;
      date = widget.note?.eventDate;
    });
    formKey.currentState!.reset();
  }

  void submit() {
    if (!formKey.currentState!.validate()) return;
    formKey.currentState!.save();

    final note = widget.note ?? Note(title: '', content: '', type: type);
    note
      ..title = title
      ..content = content
      ..type = type
      ..eventDate = date;
    Navigator.pop(context, note);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.note == null ? 'Add Note' : 'Edit Note'),
      ),
      body: Form(
        key: formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButtonFormField<String>(
              initialValue: type,
              decoration: const InputDecoration(labelText: 'Type'),
              items: [
                for (final option in noteTypes)
                  DropdownMenuItem(value: option, child: Text(option)),
              ],
              validator: (value) => value == null ? 'Select a type' : null,
              onChanged: (value) => setState(() => type = value!),
              onSaved: (value) => type = value!,
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: widget.note?.title ?? '',
              decoration: const InputDecoration(labelText: 'Title'),
              validator: requiredText,
              onSaved: (value) => title = value!.trim(),
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: widget.note?.content ?? '',
              decoration: const InputDecoration(labelText: 'Content'),
              maxLines: 4,
              validator: requiredText,
              onSaved: (value) => content = value!.trim(),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(date == null ? 'No date' : 'Date: ${formatDate(date!)}'),
                ),
                TextButton(onPressed: pickDate, child: const Text('Pick date')),
                if (date != null)
                  IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () => setState(() => date = null),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(onPressed: reset, child: const Text('Reset')),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(onPressed: submit, child: const Text('Save')),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class NoteDetailsPage extends StatefulWidget {
  const NoteDetailsPage({super.key, required this.course, required this.note});

  final Course course;
  final Note note;

  @override
  State<NoteDetailsPage> createState() => _NoteDetailsPageState();
}

class _NoteDetailsPageState extends State<NoteDetailsPage> {
  @override
  Widget build(BuildContext context) {
    final note = widget.note;

    return Scaffold(
      appBar: AppBar(
        title: Text(note.title),
        actions: [
          IconButton(
            icon: Icon(note.bookmarked ? Icons.star : Icons.star_border),
            onPressed: () => setState(() => note.bookmarked = !note.bookmarked),
          ),
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => AddNotePage(note: note)),
              );
              setState(() {});
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () {
              widget.course.notes.remove(note);
              Navigator.pop(context);
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Course: ${widget.course.name}'),
          const SizedBox(height: 8),
          Text('Type: ${note.type}'),
          const SizedBox(height: 8),
          Text('Created: ${formatDate(note.createdAt)}'),
          if (note.eventDate != null) ...[
            const SizedBox(height: 8),
            Text('Date: ${formatDate(note.eventDate!)}'),
          ],
          const Divider(height: 32),
          Text(note.content),
        ],
      ),
    );
  }
}

class DatesPage extends StatefulWidget {
  const DatesPage({super.key});

  @override
  State<DatesPage> createState() => _DatesPageState();
}

class _DatesPageState extends State<DatesPage> {
  @override
  Widget build(BuildContext context) {
    final dated = <(Course, Note)>[];
    for (final course in courses) {
      for (final note in course.notes) {
        if (note.eventDate != null) dated.add((course, note));
      }
    }
    dated.sort((a, b) => a.$2.eventDate!.compareTo(b.$2.eventDate!));

    return Scaffold(
      appBar: AppBar(title: const Text('Important Dates')),
      body: dated.isEmpty
          ? const Center(child: Text('No dates yet.'))
          : ListView(
              padding: const EdgeInsets.all(12),
              children: [
                for (final (course, note) in dated)
                  ItemCard(
                    leading: Text(formatDate(note.eventDate!)),
                    title: note.title,
                    subtitle: course.code,
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => NoteDetailsPage(course: course, note: note),
                        ),
                      );
                      setState(() {});
                    },
                  ),
              ],
            ),
    );
  }
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.person, size: 80),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              icon: const Icon(Icons.logout),
              label: const Text('Log out'),
              onPressed: () {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const LoginPage()),
                  (route) => false,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
