import 'package:material_ui/material_ui.dart';

/// Shared heading style for script selection, presentation controls, and settings.
class TeleprompterSectionHeading extends StatelessWidget {
  final IconData icon;
  final String title;

  const TeleprompterSectionHeading({
    super.key,
    required this.icon,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 26, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 12),
        Flexible(
          child: Text(title, style: Theme.of(context).textTheme.titleLarge),
        ),
      ],
    );
  }
}
