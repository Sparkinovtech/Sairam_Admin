import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';
import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import 'package:sairam_main_admin/test/model/night_stay_student.dart';

class NightStayPdfGenerator {
  final String adminId;
  final String adminName;
  final String adminDepartment;
  final String projectName; // e.g. "Project X"

  NightStayPdfGenerator({
    required this.adminId,
    required this.adminName,
    required this.adminDepartment,
    required this.projectName,
  });

  Future<void> generateAndOpenPDF(
    BuildContext context,
    List<NightStayStudent> students,
  ) async {
    final pdf = pw.Document();
    final now = DateTime.now();
    final formattedDate = DateFormat('dd-MM-yyyy').format(now);

    // ---- 1. Letter Page ----
    pdf.addPage(
      pw.Page(
        margin: const pw.EdgeInsets.symmetric(horizontal: 32, vertical: 40),
        build: (pw.Context context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Align(
              alignment: pw.Alignment.topRight,
              child: pw.Text(
                'Date: $formattedDate',
                style: const pw.TextStyle(fontSize: 12),
              ),
            ),
            pw.SizedBox(height: 30),
            pw.Text(
              'From\n'
              '     $adminId\n'
              '     $adminName\n'
              '     $adminDepartment\n'
              '     Sri Sairam Engineering College,\n'
              '     Chennai',
              style: const pw.TextStyle(fontSize: 12),
            ),
            pw.SizedBox(height: 30),
            pw.Text(
              'To\n'
              '     Principal Sir,\n'
              '     Sri Sairam Engineering College,\n'
              '     Chennai',
              style: const pw.TextStyle(fontSize: 12),
            ),
            pw.SizedBox(height: 30),
            pw.Text(
              'Respected Sir,',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12),
            ),
            pw.SizedBox(height: 30),
            pw.Text(
              '                 Subject: Request for night stay in incubation on $formattedDate',
              style: const pw.TextStyle(fontSize: 12),
            ),
            pw.SizedBox(height: 30),
            pw.Text(
              'Our team $projectName is deeply involved in the project completion work, kindly grant permission for night stay at the incubation center on $formattedDate to ensure the timely completion of tasks.',
              style: const pw.TextStyle(fontSize: 12),
            ),
            pw.SizedBox(height: 60),
            pw.Align(
              alignment: pw.Alignment.center,
              child: pw.Text(
                'THANKING YOU',
                style: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
            pw.SizedBox(height: 20),
            pw.Align(
              alignment: pw.Alignment.centerRight,
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text(
                    'Yours truly',
                    style: const pw.TextStyle(fontSize: 12),
                  ),
                  pw.SizedBox(height: 20),
                  pw.Text('Signature', style: const pw.TextStyle(fontSize: 12)),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    // ---- 2. Table Page ----
    // Set desired table rows (e.g. 25 rows on A4 page)
    const int desiredRows = 25;
    final List<List<String>> tableData = [];

    for (int i = 0; i < desiredRows; i++) {
      if (i < students.length) {
        final s = students[i];
        tableData.add([
          (i + 1).toString(),
          s.studentId,
          s.studentName,
          s.scholarType,
        ]);
      } else {
        // Add empty row to fill the page
        tableData.add(['', '', '', '']);
      }
    }

    pdf.addPage(
      pw.Page(
        margin: const pw.EdgeInsets.symmetric(horizontal: 18, vertical: 20),
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) => pw.TableHelper.fromTextArray(
          headers: ['S.No', 'Student ID', 'Student Name', 'Scholar Type'],
          data: tableData,
          border: pw.TableBorder.all(width: 0.5, color: PdfColors.grey700),
          headerStyle: pw.TextStyle(
            fontWeight: pw.FontWeight.bold,
            color: PdfColors.white,
          ),
          headerDecoration: pw.BoxDecoration(color: PdfColors.blue),
          cellAlignment: pw.Alignment.center,
          cellStyle: const pw.TextStyle(fontSize: 11),
          cellHeight: 25,
        ),
      ),
    );

    // ---- Write and Open file ----
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/night_stay_list.pdf');
    await file.writeAsBytes(await pdf.save());

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("PDF Generated! Opening...")));

    OpenFile.open(file.path);
  }
}
