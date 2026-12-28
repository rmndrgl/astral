import 'package:material_ui/material_ui.dart';

import 'package:flutter/foundation.dart';

import 'package:local_auth/local_auth.dart';

class BiometricAuthentication {
	final LocalAuthentication authentication = LocalAuthentication();

	Future<bool> isDeviceSupported() async {
		try {
			final bool canCheckBiometrics = await authentication.canCheckBiometrics;
			final bool isSupported        = await authentication.isDeviceSupported();
			return canCheckBiometrics || isSupported;
		} catch(e) {
			debugPrint('Error verificando soporte biométrico: $e');
			return false;
		}
	}

	Future<bool> authenticate() async {
		try {
			final bool supported = await isDeviceSupported();
			if(!supported) {
				return false;
			}

			return await authentication.authenticate(
				localizedReason:            'Verifica tu identidad para acceder',
				biometricOnly:              false,
				persistAcrossBackgrounding: true,
			);
		} on LocalAuthException catch(e) {
			debugPrint('Error de autenticación local (${e.code}): ${e.description}');
			return false;
		} catch(e) {
			debugPrint('Error inesperado en autenticación: $e');
			return false;
		}
	}
}
