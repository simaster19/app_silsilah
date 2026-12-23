import 'package:appku/core/theme/app_theme.dart';
import 'package:appku/screens/home.dart';
import 'package:appku/screens/splash_screen.dart';
import 'package:appku/screens/widgets/dashboard_data.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('SplashScreen menampilkan identitas aplikasi dan tombol Lewati', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: const SplashScreen(autoNavigate: false),
      ),
    );
    await tester.pump(const Duration(milliseconds: 900));

    expect(find.text('APPKU'), findsOneWidget);
    expect(find.text('SILSILAH KELUARGA'), findsOneWidget);
    expect(find.text('Lewati'), findsOneWidget);
  });

  testWidgets('HomeScreen menampilkan dashboard, menu, dan navigasi tab', (
    WidgetTester tester,
  ) async {
    final snapshot = DashboardDataLoader.sample();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: HomeScreen(initialSnapshot: snapshot),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Keluarga Besar Wijaya'), findsOneWidget);
    expect(find.text('Menu Utama'), findsOneWidget);
    expect(find.text('Lihat Pohon Silsilah'), findsOneWidget);

    // Berpindah ke tab Silsilah
    await tester.tap(find.text('Silsilah').last);
    await tester.pumpAndSettle();
    expect(find.text('Pohon Silsilah'), findsOneWidget);
    expect(find.text('GENERASI 1'), findsOneWidget);

    // Berpindah ke tab Anggota
    await tester.tap(find.text('Anggota').last);
    await tester.pumpAndSettle();
    expect(find.text('Daftar Anggota'), findsOneWidget);
    expect(find.text('H. Soekarno Wijaya'), findsOneWidget);

    // Berpindah ke tab Menu
    await tester.tap(find.text('Menu').last);
    await tester.pumpAndSettle();
    expect(find.text('Menu & Arsip'), findsOneWidget);
  });
}
