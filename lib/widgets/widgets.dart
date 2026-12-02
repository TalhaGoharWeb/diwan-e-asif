import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../data/catalogue.dart';

/// The Idara Sirat-e-Mustaqeem emblem (supplied by the user as the app
/// icon/logo, 2026-12-02; SHA-256 recorded in DEVELOPER-HANDOFF.md).
/// Shown at its natural portrait aspect; never cropped. If the image
/// cannot load, the ع monogram is shown instead.
class AppEmblem extends StatelessWidget {
  final double height;
  const AppEmblem({super.key, required this.height});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/app-logo.png',
      height: height,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) => Text(
        'ع',
        style: TextStyle(
          fontFamily: 'NafeesNastaleeq',
          fontSize: height * 0.55,
          color: Colors.white,
          height: 1.9,
        ),
      ),
    );
  }
}

/// Verification badge — text pill, never colour alone (v6 brief).
class VerificationBadge extends StatelessWidget {
  final VerificationStatus status;
  const VerificationBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColorsExt>()!.colors;
    final (Color bg, Color fg, Color border) = switch (status) {
      VerificationStatus.verified => (
          c.success.withValues(alpha: 0.15),
          c.success,
          c.success.withValues(alpha: 0.4),
        ),
      VerificationStatus.inReview => (
          c.warning.withValues(alpha: 0.15),
          c.warning,
          c.warning.withValues(alpha: 0.4),
        ),
      VerificationStatus.comingSoon => (
          c.surfaceSubtle,
          c.muted,
          c.border,
        ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: border, width: 0.8),
      ),
      child: Text(status.label, style: AppText.ui(fg, 11)),
    );
  }
}

/// Small gold star marker used for featured/section markers (v6 ornament).
class GoldStar extends StatelessWidget {
  final double size;
  const GoldStar({super.key, this.size = 14});

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColorsExt>()!.colors;
    return Text('✦', style: TextStyle(color: c.gold, fontSize: size));
  }
}

/// Section header row: small icon + label + optional trailing widget.
class SectionHeader extends StatelessWidget {
  final IconData icon;
  final String label;
  final Widget? trailing;
  const SectionHeader({
    super.key,
    required this.icon,
    required this.label,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColorsExt>()!.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
      child: Row(
        children: [
          Icon(icon, size: 18, color: c.primary),
          const SizedBox(width: 8),
          Text(label, style: AppText.ui(c.primary, 17)),
          const Spacer(),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

/// Standard empty state (v7 EmptyStateWidget anatomy, brief copy).
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String? buttonLabel;
  final VoidCallback? onButton;
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.buttonLabel,
    this.onButton,
  });

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColorsExt>()!.colors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: c.primary.withValues(alpha: 0.12),
              ),
              child: Icon(icon, size: 54, color: c.primary),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppText.urdu(c.text, 18, height: 1.7),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: AppText.urdu(c.secondary, 13, height: 1.8),
            ),
            if (buttonLabel != null) ...[
              const SizedBox(height: 20),
              FilledButton(
                onPressed: onButton,
                style: FilledButton.styleFrom(
                  backgroundColor: c.primary,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(48, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text(buttonLabel!, style: AppText.ui(Colors.white, 13)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Typographic book cover — the binding fallback when no thumbnail exists.
/// Green cloth, gold hairline frame, title in large Nastaleeq, qist label
/// in gold, verified count (only when verified) or state text. Never a
/// grey box or broken-image icon.
class TypographicCover extends StatelessWidget {
  final Qist qist;
  final double width;
  final double height;
  const TypographicCover({
    super.key,
    required this.qist,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColorsExt>()!.colors;
    final isLocked = qist.locked;
    final cloth = isLocked ? c.surfaceSubtle : c.primary;
    final ink = isLocked ? c.muted : Colors.white;
    final sub = isLocked ? c.muted : c.gold;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: cloth,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.gold, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 10,
            offset: const Offset(2, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Spine shadow (right edge in RTL).
          Positioned(
            right: 0,
            top: 8,
            bottom: 8,
            width: 8,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.25),
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(12),
                  bottomRight: Radius.circular(12),
                ),
              ),
            ),
          ),
          // Gold foil frame.
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.all(7),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: c.gold, width: 1.2),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 14, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const GoldStar(size: 10),
                const SizedBox(height: 6),
                Expanded(
                  child: Center(
                    child: Text(
                      qist.title,
                      textAlign: TextAlign.center,
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.urdu(ink, 15, height: 1.9),
                    ),
                  ),
                ),
                Text(
                  'دیوانِ آصف',
                  style: AppText.ui(sub, 10),
                ),
                const SizedBox(height: 4),
                _CountPill(qist: qist),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CountPill extends StatelessWidget {
  final Qist qist;
  const _CountPill({required this.qist});

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColorsExt>()!.colors;
    final text = qist.locked
        ? 'جلد آ رہا ہے'
        : (qist.kalamCount != null ? '${qist.kalamCount} کلام' : 'تصدیق جاری ہے');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.gold.withValues(alpha: 0.8), width: 0.8),
      ),
      child: Text(text, style: AppText.ui(c.gold, 10)),
    );
  }
}

/// Kalam list row: title + opening misra + meta (qist · badge) + favourite.
class KalamRow extends StatelessWidget {
  final Kalam kalam;
  final String qistTitle;
  final bool isFavourite;
  final VoidCallback onTap;
  final VoidCallback onFavourite;
  const KalamRow({
    super.key,
    required this.kalam,
    required this.qistTitle,
    required this.isFavourite,
    required this.onTap,
    required this.onFavourite,
  });

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<AppColorsExt>()!.colors;
    final locked = kalam.locked;
    return Opacity(
      opacity: locked ? 0.75 : 1.0,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            kalam.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.urdu(c.text, 18, height: 1.7),
                          ),
                        ),
                        const SizedBox(width: 8),
                        VerificationBadge(status: kalam.status),
                      ],
                    ),
                    if (!locked && kalam.openingVerse != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        kalam.openingVerse!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.urdu(c.secondary, 13, height: 1.8),
                      ),
                    ],
                    if (kalam.language == 'pa') ...[
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 1),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: c.border),
                        ),
                        child: Text('پنجابی', style: AppText.ui(c.secondary, 10)),
                      ),
                    ],
                    const SizedBox(height: 2),
                    Text(
                      qistTitle,
                      style: AppText.ui(c.muted, 11),
                    ),
                  ],
                ),
              ),
              if (!locked)
                IconButton(
                  onPressed: onFavourite,
                  icon: Icon(
                    isFavourite ? Icons.favorite : Icons.favorite_border,
                    color: isFavourite ? Colors.red : c.secondary,
                    size: 22,
                  ),
                  tooltip: isFavourite
                      ? 'پسندیدہ سے ہٹائیں'
                      : 'پسندیدہ میں شامل کریں',
                )
              else
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Icon(Icons.lock_outline, size: 20),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
