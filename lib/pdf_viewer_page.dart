import 'package:flutter/material.dart';
import 'package:pdfrx/pdfrx.dart';

class PdfViewerPage extends StatelessWidget {
  final String title;
  final String pdfUrl;

  const PdfViewerPage({super.key, required this.title, required this.pdfUrl});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF24243E),
      appBar: AppBar(
        title: Text(title, style: const TextStyle(color: Colors.white, fontSize: 18)),
        backgroundColor: const Color(0xFF0F0C29),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: PdfViewer.uri(
        Uri.parse(pdfUrl),
        params: const PdfViewerParams(
          enableTextSelection: false, // Prevents copying
          // No download buttons exist by default here
        ),
      ),
    );
  }
}