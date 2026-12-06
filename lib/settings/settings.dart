import 'package:material_ui/material_ui.dart';

import 'package:overlay_support/overlay_support.dart';

import 'package:url_launcher/url_launcher.dart';

import 'package:permission_handler/permission_handler.dart';

import 'package:astral/core/utils/backup_service.dart';

import 'package:astral/core/cron/cron.dart';

class Settings extends StatefulWidget {
	const Settings({
		super.key,
	});

	@override
	State<Settings> createState() => SettingsView();
}

class SettingsView extends State<Settings> {

	final BackupService bckpsrvc = BackupService();

	bool isBackingup = false;
	bool isRestoring = false;
	bool isSchedulingCron = false;

	@override
	Widget build(BuildContext context) {
		return Scaffold(
			appBar: AppBar(
				title: Text('Settings'),
			),
			body: ListView(
				children: [
					ListTile(
						title: Text('Make backup'),
						subtitle: Text('Internal storage'),
						trailing: isBackingup ? const SizedBox(
							width: 20,
							height: 20,
							child: CircularProgressIndicator(strokeWidth: 2),
						)
						: const Icon(Icons.chevron_right),
						onTap: isBackingup || isRestoring || isSchedulingCron ? null : onBackupPressed,

					),
					Divider(thickness: 1,),
					ListTile(
						title: Text('Restore backup'),
						subtitle: Text('Internal storage'),
						trailing: isRestoring ? const SizedBox(
							width: 20,
							height: 20,
							child: CircularProgressIndicator(strokeWidth: 2),
						)
						: const Icon(Icons.chevron_right),
						onTap: isBackingup || isRestoring || isSchedulingCron ? null : onRestorePressed,
					),
					Divider(thickness: 1,),
					ListTile(
						title: Text('Enable cron backup'),
						subtitle: Text('Internal storage'),
						trailing: isSchedulingCron ? const SizedBox(
							width: 20,
							height: 20,
							child: CircularProgressIndicator(strokeWidth: 2),
						)
						: const Icon(Icons.chevron_right),
						onTap: isBackingup || isRestoring || isSchedulingCron ? null : onEnableCronPressed,
					),
					Divider(thickness: 1,),
					ListTile(
						title: Text('Disable cron backup'),
						subtitle: Text('Internal storage'),
						trailing: isSchedulingCron ? const SizedBox(
							width: 20,
							height: 20,
							child: CircularProgressIndicator(strokeWidth: 2),
						)
						: const Icon(Icons.chevron_right),
						onTap: isBackingup || isRestoring || isSchedulingCron ? null : onDisableCronPressed,
					),
					Divider(thickness: 1,),
					ListTile(
						title: const Text.rich(
							TextSpan(
								children: [
									TextSpan(text: 'Created with '),
									WidgetSpan(
										alignment: PlaceholderAlignment.middle,
										child: Icon(
											Icons.favorite,
											color: Colors.red,
											size: 18,
										),
									),
									TextSpan(text: ' by rmndrgl'),
								],
							),
						),
						subtitle: const Text('Fork my project!'),
						onTap: () {
							launchInBrowser();
						},
					),
				],
			),
		);
	}

	Future<void> onBackupPressed() async {
		if(isBackingup || isRestoring || isSchedulingCron) return;
		if (!await _requestStoragePermission()) return;
		setState(() => isBackingup = true);
		try{
			final Uri? resultUri = await bckpsrvc.backupDrafts();
			if(resultUri != null) {
				toast('Bakup ok!');
			} else {
				toast('Backup cancelled!');
			}
		} catch(e) {
			toast('Error in backing up!');
		} finally {
			if(mounted) {
				setState(() => isBackingup = false);
			}
		}
	}

	Future<void> onRestorePressed() async {
		if(isBackingup || isRestoring || isSchedulingCron) return;
		if (!await _requestStoragePermission()) return;
		setState(() => isRestoring = true);
		try {
			final int count = await bckpsrvc.restoreDrafts();
			if(count > 0) {
				toast('Restored $count drafts!');
			} else {
				toast('Restore cancelled!');
			}
		} catch(e) {
			toast('Error restoring backup!');
		} finally {
			if(mounted) {
				setState(() => isRestoring = false);
			}
		}
	}

	Future<void> onEnableCronPressed() async {
		if(isBackingup || isRestoring || isSchedulingCron) return;
		if (!await _requestStoragePermission()) return;
		setState(() => isSchedulingCron = true);
		try {
			await BackupCron.schedulePeriodicBackup();
			await BackupCron.runOneOffBackup();
			toast('Cron backup enabled!');
		} catch(e) {
			toast('Error enabling cron backup!');
		} finally {
			if(mounted) {
				setState(() => isSchedulingCron = false);
			}
		}
	}

	Future<void> onDisableCronPressed() async {
		if(isBackingup || isRestoring || isSchedulingCron) return;
		setState(() => isSchedulingCron = true);
		try {
			await BackupCron.cancelAllBackups();
			toast('Cron backup disabled!');
		} catch(e) {
			toast('Error disabling cron backup!');
		} finally {
			if(mounted) {
				setState(() => isSchedulingCron = false);
			}
		}
	}

	Future<void> launchInBrowser() async {
		try {
			if(!await launchUrl(Uri.parse('https://github.com/rmndrgl'), mode: LaunchMode.externalApplication)) {
				toast('Could not launch');
			}
		} catch(e) {
			toast('Could not launch');
		}
	}

	Future<bool> _requestStoragePermission() async {
		PermissionStatus storageStatus = await Permission.manageExternalStorage.request();
		if (storageStatus.isRestricted) {
			storageStatus = await Permission.storage.request();
		}
		if (!storageStatus.isGranted) {
			if (storageStatus.isPermanentlyDenied) {
				await openAppSettings();
			}
			toast('Storage permission denied!');
			return false;
		}
		return mounted;
	}

}
