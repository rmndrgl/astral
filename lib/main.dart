import 'package:material_ui/material_ui.dart';

import 'package:overlay_support/overlay_support.dart';

import 'package:astral/core/cron/cron.dart';

import 'package:astral/themes/theme_controller.dart';

import 'views/authentication_gate.dart';

Future<void> main() async {
	WidgetsFlutterBinding.ensureInitialized();

	await themeNotifier.loadTheme();
	await BackupCron.initialize();

	runApp(
		OverlaySupport.global(
			child: const Astral()
		)
	);
}

class Astral extends StatelessWidget {
	const Astral({
		super.key
	});

	@override
	Widget build(BuildContext context) {
		return ValueListenableBuilder<ThemeMode>(
			valueListenable: themeNotifier,
			builder: (context, currentMode, child) {
				return MaterialApp(
					title: 'Astral',
					theme: ThemeData(
						brightness: Brightness.light,
						appBarTheme: const AppBarTheme(
							backgroundColor: Color(0xFF437A9C),
							foregroundColor: Colors.white,
						),
						useMaterial3: true,
						fontFamily: 'Fantasque Sans Mono',
					),
					darkTheme: ThemeData(
						brightness: Brightness.dark,
						appBarTheme: const AppBarTheme(
							backgroundColor: Color(0xFF1E293B),
							foregroundColor: Colors.white,
						),
						useMaterial3: true,
						fontFamily: 'Fantasque Sans Mono',
					),
					themeMode: currentMode,
					home: const AuthenticationGate(),
					debugShowCheckedModeBanner: false,
				);
			},
		);
	}
}
