import 'package:flutter/material.dart';
import 'package:petpal_app/core/theme/app_colors.dart';


class HoverCardButton extends StatefulWidget {
  final IconData icon;
  final String text;
  final VoidCallback onTap;

  const HoverCardButton({
    super.key,
    required this.icon,
    required this.text,
    required this.onTap,
  });

  @override
  State<HoverCardButton> createState() => _HoverCardButtonState();
}

class _HoverCardButtonState extends State<HoverCardButton> {
  bool isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => isHovered = true),
      onExit: (_) => setState(() => isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: isHovered
                ? AppColors.secondary100
                : AppColors.secondary50,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isHovered ? 0.15 : 0.05),
                blurRadius: isHovered ? 10 : 5,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Icon(widget.icon),
              const SizedBox(width: 12),
              Text(
                widget.text,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}