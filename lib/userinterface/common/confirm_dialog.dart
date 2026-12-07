import 'package:etc_meisai/userinterface/common/platform_style.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

/// Asks the user to confirm an action. Returns true only when confirmed.
/// It is an iOS alert on iOS, and a Material dialog on the other platforms.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String message,
  required String cancelLabel,
  required String okLabel,
}) async {
  final ok = useIosStyle(context)
      ? await showCupertinoDialog<bool>(
          context: context,
          builder: (context) => CupertinoAlertDialog(
            content: Text(message),
            actions: [
              CupertinoDialogAction(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(cancelLabel),
              ),
              CupertinoDialogAction(
                isDefaultAction: true,
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(okLabel),
              ),
            ],
          ),
        )
      : await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(cancelLabel),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(okLabel),
              ),
            ],
          ),
        );
  return ok ?? false;
}
