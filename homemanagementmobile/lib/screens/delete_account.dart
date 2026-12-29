import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../repository.dart';

Future<void> confirmDeleteAccount(BuildContext context) => showDialog<void>(
  context: context,
  barrierDismissible: false,
  builder: (_) => const _DeleteAccountDialog(),
);

class _DeleteAccountDialog extends StatefulWidget {
  const _DeleteAccountDialog();

  @override
  State<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<_DeleteAccountDialog> {
  bool _deleting = false;
  String? _error;

  Future<void> _delete() async {
    setState(() {
      _deleting = true;
      _error = null;
    });
    try {
      // Afterwards the app starts afresh on the login screen, without this dialog
      await AppScope.of(context).deleteAccount();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _deleting = false;
        _error = errorText(error);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final error = _error;
    return PopScope(
      canPop: !_deleting,
      child: AlertDialog(
        scrollable: true,
        title: const Text('Delete your account?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'This permanently deletes your account and saved homes, and '
              'cancels your upcoming inspections. It can\'t be undone.\n\n'
              'We keep a record of inspections, including the property '
              'address, without your name, contact details or notes.',
            ),
            if (error != null) ...[
              const SizedBox(height: 16),
              Text(error, style: TextStyle(color: colors.error)),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: _deleting ? null : () => Navigator.of(context).pop(),
            child: const Text('Keep account'),
          ),
          TextButton(
            onPressed: _deleting ? null : _delete,
            style: TextButton.styleFrom(foregroundColor: colors.error),
            child: Text(_deleting ? 'Deleting...' : 'Delete account'),
          ),
        ],
      ),
    );
  }
}
