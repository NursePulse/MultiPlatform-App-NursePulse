import '../../../core/localization/app_strings.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../domain/sign_up_request.dart';
import '../../../shared/widgets/auth_page.dart';
import '../../../core/network/api_exception.dart';
import '../application/auth_notifier.dart';

class ResetPasswordView extends ConsumerStatefulWidget {
  const ResetPasswordView({super.key, required this.token});

  final String token;

  @override
  ConsumerState<ResetPasswordView> createState() => _ResetPasswordViewState();
}

class _ResetPasswordViewState extends ConsumerState<ResetPasswordView> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  String? _error;
  bool _submitting = false;
  bool _showPassword = false;
  bool _showConfirm = false;
  bool _done = false;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) return;
    if (widget.token.trim().isEmpty) {
      setState(() => _error = 'El enlace de recuperación es inválido.');
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      await ref
          .read(authNotifierProvider.notifier)
          .resetPassword(
            token: widget.token.trim(),
            newPassword: _passwordController.text,
          );
      if (mounted) setState(() => _done = true);
    } catch (e) {
      if (mounted) setState(() => _error = describeResetPasswordError(e));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthPage(
      title: 'Elige una nueva contraseña',
      subtitle: 'Define la nueva contraseña para tu cuenta de NursePulse.',
      onBack: () => context.go('/sign-in'),
      child: _done ? _buildDoneState(context) : _buildForm(context),
    );
  }

  Widget _buildDoneState(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        context.tr('Contraseña actualizada'),
        style: Theme.of(context).textTheme.titleMedium
            ?.copyWith(fontWeight: FontWeight.bold),
      ),
      SizedBox(height: 8),
      Text(
        context.tr(
          'Tu contraseña fue cambiada con éxito. Ya puedes iniciar sesión '
          'con tus nuevas credenciales.',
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
          controller: _passwordController,
          enabled: !_submitting,
          maxLength: 20,
          enableSuggestions: false,
          autocorrect: false,
          decoration: InputDecoration(
            labelText: context.tr('Nueva contraseña'),
            counterText: '',
            prefixIcon: Icon(Icons.lock_outline),
            suffixIcon: IconButton(
              tooltip: context.tr(
                _showPassword ? 'Ocultar contraseña' : 'Mostrar contraseña',
              ),
              onPressed: _submitting
                  ? null
                  : () => setState(() => _showPassword = !_showPassword),
              icon: Icon(
                _showPassword ? Icons.visibility_off : Icons.visibility,
              ),
            ),
          ),
          textInputAction: TextInputAction.next,
          obscureText: !_showPassword,
          validator: (value) =>
              context.validation(RegistrationValidators.password(value)),
        ),
        SizedBox(height: 12),
        TextFormField(
          controller: _confirmController,
          enabled: !_submitting,
          maxLength: 20,
          enableSuggestions: false,
          autocorrect: false,
          decoration: InputDecoration(
            labelText: context.tr('Confirmar contraseña'),
            counterText: '',
            prefixIcon: Icon(Icons.lock_outline),
            suffixIcon: IconButton(
              tooltip: context.tr(
                _showConfirm ? 'Ocultar contraseña' : 'Mostrar contraseña',
              ),
              onPressed: _submitting
                  ? null
                  : () => setState(() => _showConfirm = !_showConfirm),
              icon: Icon(
                _showConfirm ? Icons.visibility_off : Icons.visibility,
              ),
            ),
          ),
          textInputAction: TextInputAction.done,
          obscureText: !_showConfirm,
          onFieldSubmitted: (_) => _submit(),
          validator: (value) => context.validation(
            RegistrationValidators.confirmPassword(
              value,
              _passwordController.text,
            ),
          ),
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
              : Text(context.tr('Guardar nueva contraseña')),
        ),
      ],
    ),
  );
}
