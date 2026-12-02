part of 'settings_screen.dart';

extension _SettingsBackupRestorePicker on _SettingsScreenState {
  Future<void> _pickAndRestoreBackup() async {
    try {
      final result = await FilePicker.platform.pickFiles();

      if (result != null && result.files.isNotEmpty) {
        final path = result.files.single.path;
        if (path != null) {
          // ignore: use_build_context_synchronously // used immediately after await that doesn't block UI
          Navigator.pop(context); // Close the bottom sheet
          await _confirmRestore(path, isExternal: true);
        }
      }
    } on Exception catch (e) {
      // ignore: use_build_context_synchronously // error handling UI feedback
      _showError(S.of(context).errorSelectingFile('$e'));
    }
  }
}
