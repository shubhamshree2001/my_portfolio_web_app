import 'package:flutter/material.dart';
import 'package:my_portfolio_web_app/data/theme/app_colors.dart';
import 'package:my_portfolio_web_app/data/values/textstyles.dart';

class ContactFormField extends StatelessWidget {
  final String label;
  final String? hintText;
  final TextInputType? keyboardType;
  final int maxLines;
  final TextEditingController textEditingController;
  final FormFieldValidator<String>? validator;

  const ContactFormField({
    super.key,
    required this.textEditingController,
    required this.label,
    this.hintText,
    this.keyboardType,
    this.maxLines = 1,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(child: Text(label, style: context.textStyles.label)),
        const SizedBox(height: 8),
        Semantics(
          label: label,
          child: TextFormField(
            controller: textEditingController,
            keyboardType: keyboardType,
            maxLines: maxLines,
            validator: validator,
            style: context.textStyles.body.copyWith(color: context.colors.text),
            decoration: InputDecoration(hintText: hintText),
          ),
        ),
      ],
    );
  }
}
