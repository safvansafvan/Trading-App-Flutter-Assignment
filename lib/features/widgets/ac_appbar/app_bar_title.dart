import 'package:flutter/material.dart';
import 'package:trading_app_flutter_assignment/core/theme/app_colors.dart';
import 'package:trading_app_flutter_assignment/features/widgets/ac_text/ac_text.dart';

/// The title of every [AppBar] in the app. Pass it as `title:`.
///
/// A 17 / w800 title and, when the screen has one, an 11 pt subtitle under it.
/// Each stays on one line and ends in an ellipsis when it runs out of room.
class KAppBarTitle extends StatelessWidget {
  const KAppBarTitle({super.key, required this.title, this.subtitle});

  final String title;

  /// Left out when null or empty.
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final subtitle = this.subtitle;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        KLabel(
          text: title,
          fontSize: 17,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.2,
          overflow: TextOverflow.ellipsis,
          maxLines: 1,
        ),
        if (subtitle != null && subtitle.isNotEmpty)
          KLabel(
            text: subtitle,
            fontSize: 11,
            color: AppColors.textSecondary,
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
      ],
    );
  }
}
