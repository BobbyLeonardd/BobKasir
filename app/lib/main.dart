import 'package:flutter/material.dart';

import 'core/theme/bobkasir_theme.dart';
import 'core/theme/receipt_motif.dart';

void main() {
  runApp(const BobKasirApp());
}

class BobKasirApp extends StatelessWidget {
  const BobKasirApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BobKasir',
      theme: BobKasirTheme.light(),
      darkTheme: BobKasirTheme.dark(),
      home: const Scaffold(
        body: Center(
          child: SizedBox(
            width: 320,
            child: SerratedReceiptCard(
              child: Text(
                'BobKasir v0.4',
                textAlign: TextAlign.center,
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
