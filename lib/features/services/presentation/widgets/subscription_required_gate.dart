import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hamro_futsal/core/helper/subscription_required_signal.dart';
import 'package:hamro_futsal/core/routers/app_router_params.dart';
import 'package:hamro_futsal/core/routers/app_routers.dart';
import 'package:hamro_futsal/core/routers/root_navigator_key.dart';
import 'package:hamro_futsal/core/theme/app_colors.dart';
import 'package:hamro_futsal/core/utils/string_constants.dart';
import 'package:hamro_futsal/core/widgets/custom_confirm_dialog.dart';

/// Answers `subscription_required` refusals from anywhere in the app: one
/// prompt with the server's reason, and "Renew plan" opens Services.
///
/// A screen often fires several requests at once, so repeats while the prompt
/// is open, or soon after it closed, are dropped.
class SubscriptionRequiredGate extends StatefulWidget {
  const SubscriptionRequiredGate({super.key, required this.child});

  final Widget child;

  @override
  State<SubscriptionRequiredGate> createState() =>
      _SubscriptionRequiredGateState();
}

class _SubscriptionRequiredGateState extends State<SubscriptionRequiredGate> {
  static const Duration _quietPeriod = Duration(seconds: 20);

  StreamSubscription<SubscriptionRequired>? _subscription;
  bool _showing = false;
  DateTime? _lastClosedAt;

  @override
  void initState() {
    super.initState();
    _subscription = SubscriptionRequiredSignal.instance.stream.listen(_onEvent);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  bool get _onServicesScreen {
    final GoRouter? router = AppRouters.instance;
    if (router == null) return false;
    final String path = router.routerDelegate.currentConfiguration.uri.path;
    return path.startsWith(AppRouterParams.services.path);
  }

  Future<void> _onEvent(SubscriptionRequired event) async {
    if (_showing || _onServicesScreen) return;
    final DateTime? closed = _lastClosedAt;
    if (closed != null && DateTime.now().difference(closed) < _quietPeriod) {
      return;
    }
    final BuildContext? navigatorContext = RootNavigatorKey.key.currentContext;
    if (navigatorContext == null) return;

    _showing = true;
    final bool renew = await showConfirmDialog(
      context: navigatorContext,
      title: StringConstants.planRenewalNeeded,
      message: event.message.isNotEmpty
          ? event.message
          : StringConstants.planRenewalNeededMessage,
      confirmText: StringConstants.renewPlan,
      cancelText: StringConstants.notNow,
      confirmColor: LightColor.secondaryColor,
      icon: Icons.workspace_premium_outlined,
    );
    _showing = false;
    _lastClosedAt = DateTime.now();
    if (renew && !_onServicesScreen) {
      AppRouters.instance?.pushNamed(AppRouterParams.services.name);
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
