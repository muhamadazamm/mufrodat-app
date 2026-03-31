import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Set ke `true` untuk disable konfirmasi exit saat development/testing.
const bool kDisableExitConfirmation = false;

/// Menampilkan dialog konfirmasi keluar aplikasi.
/// 
/// Dialog ini reusable dan dapat dipanggil dari screen manapun.
/// - Jika user memilih "Tidak" → dialog ditutup, tetap di aplikasi
/// - Jika user memilih "Ya" → aplikasi ditutup
Future<bool?> showExitConfirmation(BuildContext context) {
  if (kDisableExitConfirmation) {
    SystemNavigator.pop();
    return Future.value(true);
  }

  return showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Row(
          children: [
            Icon(Icons.exit_to_app, color: Color(0xFF10B981)),
            SizedBox(width: 12),
            Text(
              'Konfirmasi',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ],
        ),
        content: const Text(
          'Yakin ingin keluar dari aplikasi?',
          style: TextStyle(fontSize: 16),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            child: const Text(
              'Tidak',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(dialogContext).pop(true);
              SystemNavigator.pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF10B981),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'Ya',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      );
    },
  );
}
