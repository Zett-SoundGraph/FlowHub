import 'package:flutter/material.dart';
import 'package:flowhub/core/theme/app_theme.dart';
import 'package:flowhub/domain/entities/index.dart';

import 'flowhub_reprint_label_dialog.dart';

/// "Cancel Order?" confirmation — the reprint popup with Back / Confirm.
/// Opened by a 2-second press on an order row or by swiping a NEW order
/// left; [onConfirm] runs only when Confirm is pressed.
Future<void> showCancelOrderDialog({
  required BuildContext context,
  required double scale,
  required Order order,
  required VoidCallback onConfirm,
}) {
  return FlowHubReprintLabelDialog.show(
    context: context,
    scale: scale,
    title: 'Cancel Order?',
    subtitle: 'Order ${order.orderNo} will be cancelled. '
        'This cannot be undone.',
    dismissLabel: 'Back',
    confirmLabel: 'Confirm',
    confirmColor: FlowHubColors.cancelRed,
    onReprint: onConfirm,
  );
}
