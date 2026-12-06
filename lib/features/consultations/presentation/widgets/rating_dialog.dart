import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:naseh_digital/features/consultations/presentation/cubits/chat_details_cubit.dart';
import 'package:naseh_digital/features/consultations/presentation/cubits/chat_details_state.dart';
import 'package:naseh_digital/core/theme/app_images.dart';
import 'package:naseh_digital/core/widgets/my_button.dart';
import 'package:naseh_digital/core/widgets/my_text.dart';
import 'package:naseh_digital/core/theme/app_colors.dart';

/// Star-rating dialog for a finished consultation.
class RatingDialog extends StatefulWidget {
  const RatingDialog({super.key, required this.initialRating});

  final int initialRating;

  @override
  State<RatingDialog> createState() => _RatingDialogState();
}

class _RatingDialogState extends State<RatingDialog> {
  late int _rating = widget.initialRating;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 36),
          MyText(
            'كيف تقيّم تجربتك مع هذه الاستشارة؟',
            fontWeight: FontWeight.normal,
            fontSize: 16,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 36),
          _stars(),
          const SizedBox(height: 36),
          _submitButton(),
          const SizedBox(height: 10),
          _laterButton(context),
        ],
      ),
    );
  }

  Widget _stars() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < 5; i++)
          IconButton(
            icon: Image.asset(
              i < _rating ? AppImages.starYellow : AppImages.starGray,
              fit: BoxFit.scaleDown,
              width: 28,
              height: 28,
            ),
            onPressed: () => setState(() => _rating = i + 1),
          ),
      ],
    );
  }

  Widget _submitButton() {
    return BlocBuilder<ChatDetailsCubit, ChatDetailsState>(
      buildWhen: (a, b) => a.isReviewing != b.isReviewing,
      builder: (context, state) => MyButton(
        loading: state.isReviewing,
        title: 'تقييم',
        height: 46,
        width: 200,
        color: textColor,
        onTap: () => context.read<ChatDetailsCubit>().submitReview(_rating),
      ),
    );
  }

  Widget _laterButton(BuildContext context) {
    return InkWell(
      customBorder: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      onTap: () => Navigator.of(context).pop(true),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 20),
        child: MyText('التقييم لاحقاً', color: grayRateColor),
      ),
    );
  }
}
