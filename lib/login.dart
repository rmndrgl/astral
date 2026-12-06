import 'package:material_ui/material_ui.dart';

import 'package:local_auth/local_auth.dart';

import 'package:overlay_support/overlay_support.dart';

import 'package:astral/home.dart';

class Login extends StatefulWidget {
	const Login({super.key});

	@override
	State<Login> createState() => LoginView();
}

class LoginView extends State<Login> {

	final LocalAuthentication auth = LocalAuthentication();

	@override
	void initState() {
		super.initState();

		check();
	}

	@override
	Widget build(BuildContext context) {
		return Scaffold(backgroundColor: Colors.black);
	}

	Future<bool> checkBiometrics() async {
		try {
			bool canCheckBiometrics = await auth.canCheckBiometrics;

			toast('ok-> checkBiometrics(): $canCheckBiometrics');

			return canCheckBiometrics;
		} catch(e) {
			toast('error-> checkBiometrics(): $e.toString()');
		}
		return false;
	}

	Future<void> authenticate() async {
		try {
			bool authenticated = await auth.authenticate(
				localizedReason: 'Who are you?',
			);
			if(authenticated) {
				Navigator.pushReplacement(
					context,
					MaterialPageRoute(builder: (context) => Home()),
				);
			} else {
				toast('Authentication failed!');
			}
		} catch(e) {
			toast('error-> authenticate(): $e.toString()');
		}
	}

	Future<void> check() async {
		final canCheck = await checkBiometrics();

		if(canCheck) {
			await authenticate();
		}
	}

}
