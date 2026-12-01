import 'package:flutter/material.dart';

/// Flat app bar on the page background. Uses a direction-aware back arrow
/// and keeps long titles on one line with an ellipsis (full title remains
/// available to screen readers).
class AppTopBar extends StatelessWidget implements PreferredSizeWidget {
  const AppTopBar({
    super.key,
    required this.title,
    this.actions = const [],
    this.showDivider = false,
  });

  final String title;
  final List<Widget> actions;

  /// Hairline under the bar, for screens whose content scrolls beneath it.
  final bool showDivider;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final canPop = ModalRoute.of(context)?.canPop ?? false;
    return AppBar(
      title: Semantics(
        header: true,
        child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      automaticallyImplyLeading: false,
      // BackButton is platform-adaptive, localized and mirrors in RTL.
      leading: canPop ? const BackButton() : null,
      actions: [...actions, const SizedBox(width: 4)],
      shape: showDivider
          ? Border(bottom: BorderSide(color: Theme.of(context).dividerColor))
          : null,
    );
  }
}
