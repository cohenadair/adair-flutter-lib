import 'package:adair_flutter_lib/res/theme.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quiver/strings.dart';

/// An actionable widget meant to be used to ask the user a question, and give
/// them an action to take. For example, "Already have an account? Sign up.",
/// where "Sign up." is styled as a hyperlink and is clickable.
class QuestionAnswerLink extends StatelessWidget {
  final String question;
  final String actionText;
  final TextAlign textAlign;
  final VoidCallback? action;

  QuestionAnswerLink({
    required this.question,
    required this.actionText,
    this.textAlign = TextAlign.start,
    this.action,
  }) : assert(isNotEmpty(question)),
       assert(isNotEmpty(actionText));

  @override
  Widget build(BuildContext context) {
    return RichText(
      textAlign: textAlign,
      text: TextSpan(
        children: [
          TextSpan(
            text: question,
            style: context.stylePrimary.copyWith(
              color: Theme.of(context).textTheme.bodyMedium!.color,
            ),
          ),
          const TextSpan(text: " "),
          TextSpan(
            text: actionText,
            style: context.styleHyperlink,
            recognizer: TapGestureRecognizer()..onTap = action,
          ),
        ],
      ),
    );
  }
}
