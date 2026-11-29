
import 'package:flutter/material.dart';
import 'package:proven/core/theme/app_palette.dart';

class AddProjectTopBar extends StatelessWidget {
  const AddProjectTopBar({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Row(
      children: [
        const SizedBox(width: 14),
        Text(
          'Add Project',
          style: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w700,
            color: p.text,
          ),
        ),
        const Spacer(),
        OutlinedButton(
          onPressed: () {},
          style: OutlinedButton.styleFrom(
            foregroundColor: p.accent,
            side: BorderSide(color: p.border),
            backgroundColor: p.card,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
          ),
          child: const Text(
            'Creator Mode',
            style: TextStyle(fontSize: 12),
          ),
        ),
      ],
    );
  }
}

class ReviewNotice extends StatelessWidget {
  const ReviewNotice({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
      decoration: BoxDecoration(
        color: p.gold.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: p.gold.withValues(alpha: 0.48)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, color: p.gold, size: 21),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Your project will be reviewed by the admin before it appears.',
              style: TextStyle(
                color: p.gold.withValues(alpha: 0.92),
                height: 1.45,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class FormSectionHeading extends StatelessWidget {
  const FormSectionHeading({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Row(
      children: [
        Text(
          'GENERAL INFORMATION',
          style: TextStyle(
            color: p.muted,
            letterSpacing: 1.5,
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
        ),
        const Spacer(),
        Text(
          '* Required fields',
          style: TextStyle(
            color: p.muted.withValues(alpha: 0.8),
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}

class FormLabel extends StatelessWidget {
  const FormLabel(this.text, {super.key, this.requiredField = false, this.counter});

  final String text;
  final bool requiredField;
  final String? counter;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Row(
      children: [
        Text(
          text,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: p.text,
          ),
        ),
        if (requiredField)
          Text(
            ' *',
            style: TextStyle(color: p.gold),
          ),
        if (counter != null) ...[
          const Spacer(),
          Text(
            counter!,
            style: TextStyle(color: p.muted, fontSize: 11),
          ),
        ],
      ],
    );
  }
}

class CategoryField extends StatelessWidget {
  const CategoryField({super.key, required this.value, required this.onChanged});

  final String value;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return DropdownButtonFormField<String>(
      initialValue: value,
      dropdownColor: p.card,
      icon: Icon(Icons.keyboard_arrow_down_rounded, color: p.muted),
      style: TextStyle(color: p.text),
      items: const ['Healthcare', 'Education', 'Finance', 'Productivity']
          .map((item) => DropdownMenuItem(value: item, child: Text(item)))
          .toList(),
      onChanged: onChanged,
    );
  }
}

class PriceField extends StatelessWidget {
  const PriceField({super.key, required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Container(
      height: 52,
      decoration: BoxDecoration(
        color: p.card.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: p.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          Container(
            width: 61,
            height: double.infinity,
            color: const Color.fromARGB(255, 58, 97, 128),
            alignment: Alignment.center,
            child: Text(
              'EGP',
              style: TextStyle(
                color: p.text,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Container(
            width: 1,
            height: double.infinity,
            color: p.border,
          ),
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              style: TextStyle(color: p.text),
              cursorColor: p.accent,
              decoration: InputDecoration(
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 15,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ProjectImagesHeading extends StatelessWidget {
  const ProjectImagesHeading({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Row(
      children: [
        const FormLabel('Project images', requiredField: true),
        const Spacer(),
        Text(
          'Up to 4 images',
          style: TextStyle(color: p.muted, fontSize: 11),
        ),
      ],
    );
  }
}

class ProjectImageGrid extends StatelessWidget {
  const ProjectImageGrid({
    super.key,
    required this.imageCount,
    required this.onSlotTap,
  });

  final int imageCount;
  final ValueChanged<int> onSlotTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 4,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.45,
      ),
      itemBuilder: (_, index) {
        final hasImage = index < imageCount;

        return GestureDetector(
          onTap: () => onSlotTap(index),
          child: Container(
            decoration: BoxDecoration(
              color: hasImage ? p.headerStart : Colors.transparent,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: p.border,
                style: hasImage ? BorderStyle.solid : BorderStyle.none,
              ),
            ),
            child: hasImage
                ? Stack(
                    children: [
                      Center(
                        child: Icon(
                          Icons.image_outlined,
                          color: p.accent.withValues(alpha: 0.85),
                          size: 30,
                        ),
                      ),
                      if (index == 0)
                        const Positioned(
                          top: 10,
                          left: 10,
                          child: ImageChip('Cover'),
                        ),
                      const Positioned(
                        top: 9,
                        right: 9,
                        child: ImageCloseButton(),
                      ),
                    ],
                  )
                : CustomPaint(
                    painter: DashedBorderPainter(
                      color: p.border.withValues(alpha: 0.9),
                      radius: 15,
                    ),
                    child: Center(
                      child: Icon(
                        Icons.add_photo_alternate_outlined,
                        color: p.muted,
                        size: 26,
                      ),
                    ),
                  ),
          ),
        );
      },
    );
  }
}

class ImageChip extends StatelessWidget {
  const ImageChip(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFF1C6E9C),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    );
  }
}

class ImageCloseButton extends StatelessWidget {
  const ImageCloseButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 28,
      decoration: const BoxDecoration(
        color: Color(0xDD02070C),
        shape: BoxShape.circle,
      ),
      child: const Icon(
        Icons.close_rounded,
        size: 17,
        color: Colors.white,
      ),
    );
  }
}

class VerificationLinks extends StatelessWidget {
  const VerificationLinks({
    super.key,
    required this.demoController,
    required this.githubController,
  });

  final TextEditingController demoController;
  final TextEditingController githubController;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'VERIFICATION LINKS (OPTIONAL)',
          style: TextStyle(
            color: p.muted,
            letterSpacing: 1.25,
            fontWeight: FontWeight.w700,
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 12),
        _LinkField(
          label: 'Demo link (optional)',
          controller: demoController,
          hint: 'https://your-demo-link.com',
        ),
        const SizedBox(height: 12),
        _LinkField(
          label: 'GitHub link (optional)',
          controller: githubController,
          hint: 'https://github.com/username/repository',
        ),
      ],
    );
  }
}

class _LinkField extends StatelessWidget {
  const _LinkField({
    required this.label,
    required this.controller,
    required this.hint,
  });

  final String label;
  final TextEditingController controller;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: p.text,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: TextInputType.url,
          textInputAction: TextInputAction.next,
          style: TextStyle(fontSize: 12, color: p.text),
          cursorColor: p.accent,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(fontSize: 11, color: p.muted),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
          ),
        ),
      ],
    );
  }
}

class SubmitButton extends StatelessWidget {
  const SubmitButton({
    super.key,
    required this.submitted,
    required this.onPressed,
  });

  final bool submitted;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return SizedBox(
      height: 58,
      child: FilledButton.icon(
        onPressed: onPressed,
        icon: Icon(
          submitted ? Icons.check_rounded : Icons.arrow_forward_rounded,
          size: 20,
        ),
        label: Text(
          submitted ? 'Submitted for Review' : 'Submit for Review',
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
        style: FilledButton.styleFrom(
          backgroundColor: const Color(0xFF003153),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
            side: BorderSide(color: p.accent, width: .5),
          ),
        ),
      ),
    );
  }
}

class DashedBorderPainter extends CustomPainter {
  const DashedBorderPainter({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          Radius.circular(radius),
        ),
      );

    for (final metric in path.computeMetrics()) {
      for (double distance = 0; distance < metric.length; distance += 10) {
        canvas.drawPath(metric.extractPath(distance, distance + 5), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}
