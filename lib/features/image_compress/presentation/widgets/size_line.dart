import 'package:material_ui/material_ui.dart';

import '../../../../core/format/byte_size.dart';
import '../../../../core/theme/theme_context.dart';

/// One labelled size, such as "Before 4.2 MB".
class SizeLine extends StatelessWidget {
  const SizeLine({super.key, required this.label, required this.bytes});

  final String label;
  final int bytes;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            '$label  ',
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: context.colors.textSecondary),
          ),
          Text(
            formatByteSize(bytes),
            // "2.0 MB" is a left-to-right run. Without this, an Arabic
            // paragraph lays it out as "MB 2.0", which reads wrong.
            textDirection: TextDirection.ltr,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: context.colors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
