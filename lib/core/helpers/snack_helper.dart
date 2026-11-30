import 'package:material_ui/material_ui.dart';
import 'package:openerp_front/presentation/theme/app_colors.dart';

const _toastDuration = Duration(milliseconds: 2000);

/// Toast de sucesso: fundo verde, texto branco, canto superior direito,
/// acima de modais (Overlay root).
void showSuccessToast(BuildContext context, {String message = 'Salvo'}) {
  _showOverlayToast(
    context,
    message: message,
    background: AppColors.success,
    foreground: Colors.white,
    borderColor: null,
  );
}

/// Toast de falha: fundo branco, texto vermelho, borda vermelha,
/// canto superior direito, acima de modais.
void showErrorToast(BuildContext context, {required String message}) {
  _showOverlayToast(
    context,
    message: message,
    background: Colors.white,
    foreground: AppColors.error,
    borderColor: AppColors.error,
  );
}

/// Compatibilidade: sucesso (mesmo visual do [showSuccessToast]).
void showSavedSnack(BuildContext context, {String message = 'Salvo'}) {
  showSuccessToast(context, message: message);
}

void _showOverlayToast(
  BuildContext context, {
  required String message,
  required Color background,
  required Color foreground,
  Color? borderColor,
}) {
  if (!context.mounted) return;

  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) {
    _fallbackSnackBar(context, message: message, background: background, foreground: foreground);
    return;
  }

  late OverlayEntry entry;
  entry = OverlayEntry(
    builder: (ctx) {
      final top = MediaQuery.paddingOf(ctx).top + 16;
      return Positioned(
        top: top,
        right: 16,
        child: _ToastCard(
          message: message,
          background: background,
          foreground: foreground,
          borderColor: borderColor,
          onDismiss: () {
            if (entry.mounted) entry.remove();
          },
        ),
      );
    },
  );

  overlay.insert(entry);
  Future<void>.delayed(_toastDuration, () {
    if (entry.mounted) entry.remove();
  });
}

void _fallbackSnackBar(
  BuildContext context, {
  required String message,
  required Color background,
  required Color foreground,
}) {
  if (!context.mounted) return;
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: Text(
        message,
        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: foreground),
      ),
      behavior: SnackBarBehavior.floating,
      duration: _toastDuration,
      backgroundColor: background,
      margin: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
  );
}

class _ToastCard extends StatefulWidget {
  final String message;
  final Color background;
  final Color foreground;
  final Color? borderColor;
  final VoidCallback onDismiss;

  const _ToastCard({
    required this.message,
    required this.background,
    required this.foreground,
    required this.borderColor,
    required this.onDismiss,
  });

  @override
  State<_ToastCard> createState() => _ToastCardState();
}

class _ToastCardState extends State<_ToastCard> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 220));
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(begin: const Offset(0.08, -0.15), end: Offset.zero)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(
        position: _slide,
        child: Material(
          elevation: 8,
          shadowColor: Colors.black26,
          borderRadius: BorderRadius.circular(10),
          color: widget.background,
          child: Container(
            constraints: const BoxConstraints(minWidth: 200, maxWidth: 360),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: widget.borderColor != null
                  ? Border.all(color: widget.borderColor!, width: 1.5)
                  : null,
            ),
            child: Text(
              widget.message,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: widget.foreground,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
