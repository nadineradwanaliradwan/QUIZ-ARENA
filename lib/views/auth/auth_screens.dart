import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../home/home_screen.dart';

// Login, Register and Forgot password: layout only for now. Each form keeps
// its text in controllers owned by the screen's State, so typed text survives
// rotation. Validators and sign-in logic plug into the Form/TextFormField
// widgets later.

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  static const routeName = '/';

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return _AuthScaffold(
      formKey: _formKey,
      children: [
        Icon(
          Icons.quiz,
          size: 72,
          color: Theme.of(context).colorScheme.primary,
        ),
        Text('Quiz Arena', style: text.headlineMedium, textAlign: .center),
        const SizedBox(height: AppSpacing.lg),
        _EmailField(controller: _email),
        _PasswordField(
          controller: _password,
          label: 'Password',
          action: TextInputAction.done,
        ),
        Align(
          alignment: .centerRight,
          child: TextButton(
            onPressed: () => context.push(ForgotPasswordScreen.routeName),
            child: const Text('Forgot password?'),
          ),
        ),
        FilledButton(
          onPressed: () => _formKey.currentState!.validate(),
          child: const Text('Login'),
        ),
        OutlinedButton(
          // ponytail: guest goes straight to Home; real guest sign-in comes
          // with Firebase Auth. go replaces the stack, so Back can't return
          // to Login.
          onPressed: () => context.go(HomeScreen.routeName),
          child: const Text('Continue as guest'),
        ),
        // Wrap, not Row: drops "Register" to a new line on narrow screens.
        Wrap(
          alignment: .center,
          crossAxisAlignment: .center,
          children: [
            const Text("Don't have an account?"),
            TextButton(
              onPressed: () => context.push(RegisterScreen.routeName),
              child: const Text('Register'),
            ),
          ],
        ),
      ],
    );
  }
}

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  static const routeName = '/register';

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nickname = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    for (final c in [_nickname, _email, _password, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _AuthScaffold(
      title: 'Create account',
      formKey: _formKey,
      children: [
        TextFormField(
          controller: _nickname,
          decoration: const InputDecoration(
            labelText: 'Nickname',
            prefixIcon: Icon(Icons.person_outline),
          ),
          autofillHints: const [AutofillHints.nickname],
          textInputAction: TextInputAction.next,
        ),
        _EmailField(controller: _email),
        _PasswordField(controller: _password, label: 'Password'),
        _PasswordField(
          controller: _confirm,
          label: 'Confirm password',
          action: TextInputAction.done,
        ),
        FilledButton(
          onPressed: () => _formKey.currentState!.validate(),
          child: const Text('Create account'),
        ),
      ],
    );
  }
}

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  static const routeName = '/forgot-password';

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _AuthScaffold(
      title: 'Reset password',
      formKey: _formKey,
      children: [
        Text(
          "Enter your account's email and we'll send you a link to reset "
          'your password.',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        _EmailField(controller: _email, action: TextInputAction.done),
        FilledButton(
          onPressed: () => _formKey.currentState!.validate(),
          child: const Text('Send reset link'),
        ),
      ],
    );
  }
}

/// Shared frame: scrolls on short screens (landscape, open keyboard) and caps
/// the form width so it doesn't stretch across tablets.
class _AuthScaffold extends StatelessWidget {
  const _AuthScaffold({
    required this.formKey,
    required this.children,
    this.title,
  });

  final GlobalKey<FormState> formKey;
  final List<Widget> children;
  final String? title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: title == null ? null : AppBar(title: Text(title!)),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Form(
                key: formKey,
                child: AutofillGroup(
                  child: Column(
                    crossAxisAlignment: .stretch,
                    spacing: AppSpacing.md,
                    children: children,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmailField extends StatelessWidget {
  const _EmailField({
    required this.controller,
    this.action = TextInputAction.next,
  });

  final TextEditingController controller;
  final TextInputAction action;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    decoration: const InputDecoration(
      labelText: 'Email',
      prefixIcon: Icon(Icons.email_outlined),
    ),
    keyboardType: TextInputType.emailAddress,
    autofillHints: const [AutofillHints.email],
    textInputAction: action,
  );
}

/// Password field with a show/hide toggle.
class _PasswordField extends StatefulWidget {
  const _PasswordField({
    required this.controller,
    required this.label,
    this.action = TextInputAction.next,
  });

  final TextEditingController controller;
  final String label;
  final TextInputAction action;

  @override
  State<_PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<_PasswordField> {
  var _hidden = true;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: widget.controller,
    obscureText: _hidden,
    decoration: InputDecoration(
      labelText: widget.label,
      prefixIcon: const Icon(Icons.lock_outline),
      suffixIcon: IconButton(
        tooltip: _hidden ? 'Show password' : 'Hide password',
        icon: Icon(_hidden ? Icons.visibility : Icons.visibility_off),
        onPressed: () => setState(() => _hidden = !_hidden),
      ),
    ),
    autofillHints: const [AutofillHints.password],
    textInputAction: widget.action,
  );
}
