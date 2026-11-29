import '../../../core/localization/app_strings.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../domain/sign_up_request.dart';
import '../../../shared/widgets/auth_page.dart';
import '../../../core/network/api_exception.dart';
import '../application/auth_notifier.dart';

class ForgotPasswordView extends ConsumerStatefulWidget {
  const ForgotPasswordView({super.key});

  @override
  ConsumerState<ForgotPasswordView> createState() => _ForgotPasswordViewState();
}

class _ForgotPasswordViewState extends ConsumerState<ForgotPasswordView> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  String? _error;
  bool _submitting = false;
  bool _sent = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      await ref
          .read(authNotifierProvider.notifier)
          .requestPasswordReset(_emailController.text.trim());
      if (mounted) setState(() => _sent = true);
    } catch (e) {
      if (mounted) setState(() => _error = describeDioError(e));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthPage(
      title: 'Recupera tu contraseña',
      subtitle:
          'Indica el correo asociado a tu cuenta para recibir un '
          'enlace de recuperación.',
      onBack: () => context.go('/sign-in'),
      child: _sent ? _buildSentState(context) : _buildForm(context),
    );
  }

  Widget _buildSentState(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        context.tr('Solicitud enviada'),
        style: Theme.of(context).textTheme.titleMedium
            ?.copyWith(fontWeight: FontWeight.bold),
      ),
      SizedBox(height: 8),
      Text(
        context.tr(
          'Si el correo coincide con una cuenta, recibirás un enlace '
          'para cambiar tu contraseña. Revisa tu bandeja de entrada y spam.',
        ),
      ),
      SizedBox(height: 20),
      FilledButton(
        onPressed: () => context.go('/sign-in'),
        child: Text(context.tr('Ingresar')),
      ),
    ],
  );

  Widget _buildForm(BuildContext context) => Form(
    key: _formKey,
    autovalidateMode: AutovalidateMode.onUserInteraction,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFormField(
          controller: _emailController,
          enabled: !_submitting,
          maxLength: 254,
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(
            labelText: context.tr('Correo electrónico'),
            counterText: '',
            prefixIcon: Icon(Icons.mail_outline),
          ),
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (_) => _submit(),
          validator: (value) =>
              context.validation(RegistrationValidators.email(value)),
        ),
        if (_error != null) ...[
          SizedBox(height: 12),
          Text(
            context.tr(_error!),
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ],
        SizedBox(height: 20),
        FilledButton(
          onPressed: _submitting ? null : _submit,
          child: _submitting
              ? SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(context.tr('Enviar enlace')),
        ),
      ],
    ),
  );
}
