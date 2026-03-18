import 'package:flutter/material.dart';
import 'package:velvet/core/theme/app_colors.dart';
import 'package:velvet/core/theme/app_typography.dart';

enum VelvetButtonStyle { primary, secondary, ghost, lilac }

class VelvetButton extends StatefulWidget {
  const VelvetButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.style = VelvetButtonStyle.primary,
    this.isLoading = false,
    this.icon,
    this.trailingIcon,
    this.width,
    this.height = 54.0,
  });

  final String label;
  final VoidCallback? onPressed;
  final VelvetButtonStyle style;
  final bool isLoading;
  final Widget? icon;
  final Widget? trailingIcon;
  final double? width;
  final double height;

  @override
  State<VelvetButton> createState() => _VelvetButtonState();
}

class _VelvetButtonState extends State<VelvetButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pressController;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _pressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 80),
      reverseDuration: const Duration(milliseconds: 150),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.96).animate(
      CurvedAnimation(parent: _pressController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _pressController.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails _) => _pressController.forward();
  void _onTapUp(TapUpDetails _) => _pressController.reverse();
  void _onTapCancel() => _pressController.reverse();

  @override
  Widget build(BuildContext context) {
    final isDisabled = widget.onPressed == null || widget.isLoading;

    return GestureDetector(
      onTapDown: isDisabled ? null : _onTapDown,
      onTapUp: isDisabled ? null : _onTapUp,
      onTapCancel: isDisabled ? null : _onTapCancel,
      onTap: isDisabled ? null : widget.onPressed,
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) => Transform.scale(
          scale: _scaleAnimation.value,
          child: child,
        ),
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 150),
          opacity: isDisabled && !widget.isLoading ? 0.45 : 1.0,
          child: SizedBox(
            width: widget.width,
            height: widget.height,
            child: _buildButtonSurface(),
          ),
        ),
      ),
    );
  }

  Widget _buildButtonSurface() {
    switch (widget.style) {
      case VelvetButtonStyle.primary:
        return _PrimaryButton(
          label: widget.label,
          isLoading: widget.isLoading,
          icon: widget.icon,
          trailingIcon: widget.trailingIcon,
        );
      case VelvetButtonStyle.secondary:
        return _SecondaryButton(
          label: widget.label,
          isLoading: widget.isLoading,
          icon: widget.icon,
          trailingIcon: widget.trailingIcon,
        );
      case VelvetButtonStyle.ghost:
        return _GhostButton(
          label: widget.label,
          isLoading: widget.isLoading,
          icon: widget.icon,
          trailingIcon: widget.trailingIcon,
        );
      case VelvetButtonStyle.lilac:
        return _LilacButton(
          label: widget.label,
          isLoading: widget.isLoading,
          icon: widget.icon,
          trailingIcon: widget.trailingIcon,
        );
    }
  }
}

// ── Internal button surfaces ──────────────────────────────────────────────────

class _ButtonContent extends StatelessWidget {
  const _ButtonContent({
    required this.label,
    required this.isLoading,
    required this.textStyle,
    required this.loaderColor,
    this.icon,
    this.trailingIcon,
  });

  final String label;
  final bool isLoading;
  final TextStyle textStyle;
  final Color loaderColor;
  final Widget? icon;
  final Widget? trailingIcon;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Center(
        child: SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(loaderColor),
          ),
        ),
      );
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[icon!, const SizedBox(width: 8)],
        Text(label, style: textStyle),
        if (trailingIcon != null) ...[const SizedBox(width: 8), trailingIcon!],
      ],
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({
    required this.label,
    required this.isLoading,
    this.icon,
    this.trailingIcon,
  });

  final String label;
  final bool isLoading;
  final Widget? icon;
  final Widget? trailingIcon;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF14402B), AppColors.forestGreen],
        ),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: AppColors.forestGreen.withValues(alpha: 0.35),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: _ButtonContent(
        label: label,
        isLoading: isLoading,
        textStyle: AppTypography.labelLarge.copyWith(
          fontSize: 15,
          letterSpacing: 0.2,
        ),
        loaderColor: AppColors.textPrimary,
        icon: icon,
        trailingIcon: trailingIcon,
      ),
    );
  }
}

class _SecondaryButton extends StatelessWidget {
  const _SecondaryButton({
    required this.label,
    required this.isLoading,
    this.icon,
    this.trailingIcon,
  });

  final String label;
  final bool isLoading;
  final Widget? icon;
  final Widget? trailingIcon;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.surfaceBorder,
          width: 1.5,
        ),
      ),
      child: _ButtonContent(
        label: label,
        isLoading: isLoading,
        textStyle: AppTypography.labelLarge.copyWith(
          fontSize: 15,
          letterSpacing: 0.2,
        ),
        loaderColor: AppColors.textPrimary,
        icon: icon,
        trailingIcon: trailingIcon,
      ),
    );
  }
}

class _GhostButton extends StatelessWidget {
  const _GhostButton({
    required this.label,
    required this.isLoading,
    this.icon,
    this.trailingIcon,
  });

  final String label;
  final bool isLoading;
  final Widget? icon;
  final Widget? trailingIcon;

  @override
  Widget build(BuildContext context) {
    return _ButtonContent(
      label: label,
      isLoading: isLoading,
      textStyle: AppTypography.labelLarge.copyWith(
        fontSize: 15,
        color: AppColors.velvetLilac,
        letterSpacing: 0.2,
      ),
      loaderColor: AppColors.velvetLilac,
      icon: icon,
      trailingIcon: trailingIcon,
    );
  }
}

class _LilacButton extends StatelessWidget {
  const _LilacButton({
    required this.label,
    required this.isLoading,
    this.icon,
    this.trailingIcon,
  });

  final String label;
  final bool isLoading;
  final Widget? icon;
  final Widget? trailingIcon;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: AppColors.gradientLilac,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: AppColors.velvetLilac.withValues(alpha: 0.30),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: _ButtonContent(
        label: label,
        isLoading: isLoading,
        textStyle: AppTypography.labelLarge.copyWith(
          fontSize: 15,
          color: AppColors.deepForest,
          letterSpacing: 0.2,
        ),
        loaderColor: AppColors.deepForest,
        icon: icon,
        trailingIcon: trailingIcon,
      ),
    );
  }
}
