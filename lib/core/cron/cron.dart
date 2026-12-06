import 'dart:developer' as developer;

import 'dart:convert';

import 'dart:io';

import 'package:intl/intl.dart';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'package:workmanager/workmanager.dart';

import 'package:astral/core/database/sqlt3.dart';

@pragma('vm:entry-point')
void callbackDispatcher() {
	Workmanager().executeTask((taskName, inputData) async {
		switch(taskName) {
			case BackupCron.backupTaskName:
				try {
					await BackupCron().backupDrafts();
					return true;
				} catch(e, stackTrace) {
					developer.log(
						'Error executing scheduled backup task',
						error: e,
						stackTrace: stackTrace,
						name: 'callbackDispatcher',
					);
					return false;
				}
			default:
				return false;
		}
	});
}

class BackupCron {

	static const String backupTaskName     = 'drafts_backup_task';
	static const String periodicUniqueName = 'drafts_periodic_backup';
	static const String oneOffUniqueName   = 'drafts_one_off_backup';

	final SQLlt3 sql3;

	BackupCron({SQLlt3? sqlt}) : sql3 = sqlt ?? SQLlt3();

	static Future<void> initialize() async {
		await Workmanager().initialize(callbackDispatcher);
	}

	static Future<void> schedulePeriodicBackup({
		Duration frequency = const Duration(hours: 3),
		Duration? initialDelay,
		Constraints? constraints,
		ExistingPeriodicWorkPolicy existingWorkPolicy = ExistingPeriodicWorkPolicy.keep,
	}) async {
		await Workmanager().registerPeriodicTask(
			periodicUniqueName,
			backupTaskName,
			frequency: frequency,
			initialDelay: initialDelay,
			constraints: constraints,
			existingWorkPolicy: existingWorkPolicy,
		);
	}

	static Future<void> runOneOffBackup({
		Duration? initialDelay,
		Constraints? constraints,
		ExistingWorkPolicy existingWorkPolicy = ExistingWorkPolicy.replace,
	}) async {
		await Workmanager().registerOneOffTask(
			oneOffUniqueName,
			backupTaskName,
			initialDelay: initialDelay,
			constraints: constraints,
			existingWorkPolicy: existingWorkPolicy,
		);
	}

	static Future<void> cancelPeriodicBackup() async {
		await Workmanager().cancelByUniqueName(periodicUniqueName);
	}

	static Future<void> cancelAllBackups() async {
		await Workmanager().cancelAll();
	}

	static Future<bool> isBackupScheduled() async {
		return await Workmanager().isScheduledByUniqueName(periodicUniqueName);
	}

	Future<File> backupDrafts() async {
		try {
			final db = await sql3.getDB();

			final List<Map<String, dynamic>> drafts = await db.query('drafts');

			final now = DateTime.now();

			final backupData = {
				'version':       1,
				'exported_at':   now.toIso8601String(),
				'total_records': drafts.length,
				'drafts':        drafts,
			};

			final String jsonString = const JsonEncoder.withIndent('\t').convert(backupData);
			final String timestamp  = DateFormat('yyyy-MM-dd_HH-mm-ss').format(now);
			final String fileName   = 'drafts_backup_$timestamp.json';

			return await _writeBackupToInternalRoot(fileName, jsonString);
		} catch(e, stackTrace) {
			developer.log(
				'Error creating background backup',
				error: e,
				stackTrace: stackTrace,
				name: 'BackupCron -> backupDrafts()',
			);
			rethrow;
		}
	}

	Future<File> _writeBackupToInternalRoot(String fileName, String jsonString) async {
		final Directory primaryDir = await _resolveInternalStorageRoot();
		final File primaryFile = File(p.join(primaryDir.path, fileName));

		try {
			return await primaryFile.writeAsString(jsonString, flush: true);
		} on FileSystemException catch(e, stackTrace) {
			developer.log(
				'Could not write directly to ${primaryDir.path}; falling back to app storage directory',
				error: e,
				stackTrace: stackTrace,
				name: 'BackupCron -> _writeBackupToInternalRoot()',
			);

			final Directory fallbackDir =
				(await getExternalStorageDirectory()) ?? await getApplicationDocumentsDirectory();
			final File fallbackFile = File(p.join(fallbackDir.path, fileName));
			return await fallbackFile.writeAsString(jsonString, flush: true);
		}
	}

	Future<Directory> _resolveInternalStorageRoot() async {
		if (Platform.isAndroid) {
			final Directory? externalDir = await getExternalStorageDirectory();
			if (externalDir != null && externalDir.path.contains('/Android/data')) {
				final String rootPath        = externalDir.path.split('/Android/data').first;
				final Directory internalRoot = Directory(rootPath);
				if (await internalRoot.exists()) {
					return internalRoot;
				}
			}

			final Directory defaultAndroidRoot = Directory('/storage/emulated/0');
			if (await defaultAndroidRoot.exists()) {
				return defaultAndroidRoot;
			}
		}

		return await getApplicationDocumentsDirectory();
	}

}
