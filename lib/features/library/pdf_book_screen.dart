
import 'package:flutter/material.dart';
import 'package:pdfrx/pdfrx.dart';

class PdfBookScreen extends StatelessWidget {
  const PdfBookScreen({
    super.key,
    required this.title,
    required this.assetPath,
  });

  final String title;
  final String assetPath;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        centerTitle: true,
      ),
      body: PdfViewer.asset(
        assetPath,
        params: const PdfViewerParams(
          enableTextSelection: true,
        ),
      ),
    );
  }
}

