import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_portfolio_web_app/config/app_config.dart';
import 'package:my_portfolio_web_app/data/theme/app_colors.dart';
import 'package:my_portfolio_web_app/data/theme/app_theme.dart';
import 'package:my_portfolio_web_app/data/values/strings_constants.dart';
import 'package:my_portfolio_web_app/data/values/textstyles.dart';
import 'package:my_portfolio_web_app/modules/home/bloc/home_cubit.dart';
import 'package:my_portfolio_web_app/modules/home/widgets/contact_form_field.dart';
import 'package:my_portfolio_web_app/modules/home/widgets/dot_field.dart';
import 'package:my_portfolio_web_app/modules/home/widgets/reveal.dart';
import 'package:my_portfolio_web_app/modules/home/widgets/section.dart';

class ContactSection extends StatelessWidget {
  const ContactSection({super.key});

  @override
  Widget build(BuildContext context) {
    final mobile = AppConfig.isMobile(context);
    final desktop = AppConfig.isDesktop(context);
    final invitation = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            Strings.contactUsHeading,
            style: context.textStyles.display(mobile
                ? 42
                : desktop
                    ? 68
                    : 56),
          ),
        ),
        const SizedBox(height: 24),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Text(
            Strings.contactUsSubHeading,
            style: context.textStyles.lead.copyWith(fontSize: mobile ? 16 : 18),
          ),
        ),
        const SizedBox(height: 28),
        const _EmailRow(),
        SizedBox(height: mobile ? 32 : 56),
        Text(
          Strings.sanskritPhrase,
          style: context.textStyles.title.copyWith(fontSize: 20, height: 1.5),
        ),
        const SizedBox(height: 4),
        Text(Strings.englishPhrase, style: context.textStyles.body),
      ],
    );
    return Column(
      children: [
        const Divider(),
        DotField(
          child: PageWidth(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: mobile ? 64 : 120),
              child: desktop
                  ? Row(
                      children: [
                        Expanded(child: Reveal(child: invitation)),
                        const SizedBox(width: 72),
                        const Expanded(child: Reveal(child: _ContactForm())),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Reveal(child: invitation),
                        const SizedBox(height: 48),
                        const Reveal(child: _ContactForm()),
                      ],
                    ),
            ),
          ),
        ),
      ],
    );
  }
}

class _EmailRow extends StatefulWidget {
  const _EmailRow();

  @override
  State<_EmailRow> createState() => _EmailRowState();
}

class _EmailRowState extends State<_EmailRow> {
  bool _copied = false;

  Future<void> _copy() async {
    await Clipboard.setData(const ClipboardData(text: Strings.emaiId));
    if (mounted) setState(() => _copied = true);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.colors.surface,
        border: Border.all(color: context.colors.border),
        borderRadius: AppTheme.radius,
      ),
      padding: const EdgeInsets.fromLTRB(18, 4, 4, 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: TextButton(
              onPressed: () => context
                  .read<HomeCubit>()
                  .openWebUrls('mailto:${Strings.emaiId}'),
              style: ButtonStyle(
                padding: const WidgetStatePropertyAll(EdgeInsets.zero),
                textStyle: WidgetStatePropertyAll(
                    context.textStyles.meta.copyWith(fontSize: 14)),
              ),
              child: const Text(Strings.emaiId),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            tooltip: _copied ? Strings.emailCopied : Strings.copyEmail,
            onPressed: _copy,
            color: _copied ? context.colors.success : context.colors.textMuted,
            icon: Icon(_copied ? Icons.check : Icons.copy, size: 18),
          ),
        ],
      ),
    );
  }
}

class _ContactForm extends StatefulWidget {
  const _ContactForm();

  @override
  State<_ContactForm> createState() => _ContactFormState();
}

class _ContactFormState extends State<_ContactForm> {
  final _formKey = GlobalKey<FormState>();
  bool? _sent;

  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return Strings.emailRequired;
    return _emailPattern.hasMatch(email) ? null : Strings.emailInvalid;
  }

  Future<void> _submit() async {
    setState(() => _sent = null);
    if (!_formKey.currentState!.validate()) return;
    final sent = await context.read<HomeCubit>().submitUserResponseData();
    if (mounted) setState(() => _sent = sent);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HomeCubit>();
    final sending = context.select((HomeCubit cubit) => cubit.state.isLoading);
    final mobile = AppConfig.isMobile(context);
    final name = ContactFormField(
      label: Strings.nameText,
      textEditingController: cubit.nameTextController,
    );
    final email = ContactFormField(
      label: Strings.emailSubText,
      hintText: 'name@example.com',
      keyboardType: TextInputType.emailAddress,
      textEditingController: cubit.emailTextController,
      validator: _validateEmail,
    );
    return Container(
      padding: EdgeInsets.all(mobile ? 20 : 32),
      decoration: BoxDecoration(
        color: context.colors.surface,
        border: Border.all(color: context.colors.border),
        borderRadius: AppTheme.radius,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(Strings.topicQuestion, style: context.textStyles.label),
            const SizedBox(height: 12),
            _TopicPicker(subject: cubit.subjectTextController),
            const SizedBox(height: 24),
            if (mobile) ...[
              name,
              const SizedBox(height: 20),
              email,
            ] else
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: name),
                  const SizedBox(width: 20),
                  Expanded(child: email),
                ],
              ),
            const SizedBox(height: 20),
            ContactFormField(
              label: Strings.messageText,
              maxLines: 5,
              textEditingController: cubit.messageTextController,
              validator: (value) => (value?.trim().isEmpty ?? true)
                  ? Strings.messageRequired
                  : null,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: sending ? null : _submit,
              iconAlignment: IconAlignment.end,
              icon: const Icon(Icons.arrow_forward, size: 17),
              label: Text(sending ? Strings.sending : Strings.sendMessage),
            ),
            if (_sent != null) ...[
              const SizedBox(height: 16),
              Semantics(
                liveRegion: true,
                child: Text(
                  _sent! ? Strings.sendSuccess : Strings.sendFailure,
                  style: context.textStyles.body.copyWith(
                    color: _sent! ? context.colors.success : context.colors.error,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Optional one-tap subject; tapping the chosen topic again clears it.
class _TopicPicker extends StatelessWidget {
  final TextEditingController subject;

  const _TopicPicker({required this.subject});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: subject,
      builder: (context, value, _) => Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final topic in Strings.contactTopics)
            Semantics(
              selected: value.text == topic,
              child: OutlinedButton(
                onPressed: () =>
                    subject.text = value.text == topic ? '' : topic,
                style: OutlinedButton.styleFrom(
                  foregroundColor: value.text == topic
                      ? context.colors.onAccent
                      : context.colors.text,
                  backgroundColor:
                      value.text == topic ? context.colors.accent : null,
                  side: BorderSide(
                    color: value.text == topic
                        ? context.colors.accent
                        : context.colors.borderStrong,
                  ),
                  shape: RoundedRectangleBorder(
                      borderRadius: AppTheme.radius),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  minimumSize: Size.zero,
                  textStyle: context.textStyles.label.copyWith(fontSize: 14),
                ),
                child: Text(topic),
              ),
            ),
        ],
      ),
    );
  }
}
