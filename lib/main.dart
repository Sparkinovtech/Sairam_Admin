import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sairam_main_admin/firebase_options.dart';
import 'package:sairam_main_admin/test/model/night_stay_student.dart';
import 'package:sairam_main_admin/test/provider/night_stay_provider.dart';
import 'package:sairam_main_admin/test/util/night_stay_pdf_generator.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(
    MultiProvider(
      providers: [Provider(create: (_) => NightStayProvider())],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        home: NightStayAdminScreen(),
      ),
    ),
  );
}

class NightStayAdminScreen extends StatelessWidget {
  const NightStayAdminScreen({super.key});

  // PDF Generation method is adapted to work from UI for simplicity
  Future<void> generateAndOpenPDF(
    BuildContext context,
    List<NightStayStudent> students,
  ) async {
    final pdfGen = NightStayPdfGenerator(
      adminId: "A0123",
      adminName: "Dr. Ramesh",
      adminDepartment: "Computer Science",
      projectName: "AI Rover",
    );

    await pdfGen.generateAndOpenPDF(context, students);
  }

  @override
  Widget build(BuildContext context) {
    final nightStayProvider = Provider.of<NightStayProvider>(
      context,
      listen: false,
    );

    return Scaffold(
      appBar: AppBar(title: Text('Night Stay Requests')),
      body: StreamBuilder<List<NightStayStudent>>(
        stream: nightStayProvider.studentsStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text('No student has opted for night stay.'));
          }

          final students = snapshot.data!;
          return ListView.separated(
            itemCount: students.length,
            separatorBuilder: (ctx, idx) => Divider(),
            itemBuilder: (context, index) {
              final s = students[index];
              return ListTile(
                leading: Text('${index + 1}'),
                title: Text(s.studentName),
                subtitle: Text('ID: ${s.studentId} • ${s.scholarType}'),
              );
            },
          );
        },
      ),
      floatingActionButton: StreamBuilder<List<NightStayStudent>>(
        stream: nightStayProvider.studentsStream,
        builder: (context, snapshot) {
          final students = snapshot.data ?? [];
          return FloatingActionButton.extended(
            onPressed: students.isEmpty
                ? null
                : () => generateAndOpenPDF(context, students),
            label: Text("Generate PDF"),
            icon: Icon(Icons.picture_as_pdf),
          );
        },
      ),
    );
  }
}
