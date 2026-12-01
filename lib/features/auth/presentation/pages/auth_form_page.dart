import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:runmares/app/router/app_routes.dart';
import 'package:runmares/app/theme/app_colors.dart';
import 'package:runmares/core/constants/app_spacing.dart';
import 'package:runmares/features/auth/data/auth_repository_provider.dart';
import 'package:runmares/features/auth/domain/auth_failure.dart';
import 'package:runmares/features/auth/presentation/auth_failure_message.dart';
import 'package:runmares/features/auth/presentation/auth_form_mode.dart';
import 'package:runmares/features/auth/presentation/auth_validators.dart';

class AuthFormPage extends ConsumerStatefulWidget {
  const AuthFormPage({required this.mode, super.key});

  final AuthFormMode mode;

  @override
  ConsumerState<AuthFormPage> createState() => _AuthFormPageState();
}

class _AuthFormPageState extends ConsumerState<AuthFormPage> {
  static const double _formMaxWidth = 420;
  static const double _loadingSize = 20;
  static const double _loadingStrokeWidth = 2;

  static const List<String> _carouselImages = [
    'https://images.unsplash.com/photo-1452626038306-9aae5e071dd3?q=80&w=1000&auto=format&fit=crop',
    'https://images.unsplash.com/photo-1513593771513-7b58b6c4af38?q=80&w=1000&auto=format&fit=crop',
    'https://images.unsplash.com/photo-1476480862126-209bfaa8edc8?q=80&w=1000&auto=format&fit=crop',
  ];

  static bool _hasShownSplash = false;

  Timer? _carouselTimer;
  int _currentImageIndex = 0;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmationController = TextEditingController();

  bool _obscurePassword = true;
  bool _isSubmitting = false;
  AuthFailure? _failure;

  bool get _isSignUp => widget.mode == AuthFormMode.signUp;
  bool get _isTestEnv =>
      WidgetsBinding.instance.runtimeType.toString().contains('Test');
  bool get _shouldShowSplash => !_hasShownSplash && !_isTestEnv;

  @override
  void initState() {
    super.initState();
    if (!_isTestEnv) {
      _carouselTimer = Timer.periodic(const Duration(seconds: 4), (_) {
        if (mounted) {
          setState(() {
            _currentImageIndex =
                (_currentImageIndex + 1) % _carouselImages.length;
          });
        }
      });
    }
  }

  @override
  void dispose() {
    _carouselTimer?.cancel();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final failure = _failure;
    final screenHeight = MediaQuery.of(context).size.height;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.backgroundDark : Colors.white;

    return Scaffold(
      backgroundColor: bgColor,
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(
                  height: (screenHeight * 0.28).clamp(120.0, 240.0),
                  width: double.infinity,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Container(
                        color: AppColors.primaryStrong,
                        child: _isTestEnv
                            ? const Center(
                                child: Icon(
                                  Icons.directions_run_rounded,
                                  size: 60,
                                  color: Colors.white24,
                                ),
                              )
                            : AnimatedSwitcher(
                                duration: const Duration(milliseconds: 1000),
                                child: Image.network(
                                  _carouselImages[_currentImageIndex],
                                  key: ValueKey<int>(_currentImageIndex),
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                  height: double.infinity,
                                  errorBuilder:
                                      (context, error, stackTrace) =>
                                          const Center(
                                    child: Icon(
                                      Icons.directions_run_rounded,
                                      size: 60,
                                      color: Colors.white24,
                                    ),
                                  ),
                                ),
                              ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.transparent,
                              bgColor.withValues(alpha: 0.8),
                              bgColor,
                            ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            stops: const [0.3, 0.8, 1.0],
                          ),
                        ),
                      ),
                      if (!_isTestEnv)
                        Positioned(
                          bottom: 24,
                          left: 0,
                          right: 0,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(
                              _carouselImages.length,
                              (index) {
                                final isActive = index == _currentImageIndex;
                                return AnimatedContainer(
                                  duration: const Duration(milliseconds: 300),
                                  margin:
                                      const EdgeInsets.symmetric(horizontal: 4),
                                  height: 4,
                                  width: isActive ? 24 : 8,
                                  decoration: BoxDecoration(
                                    color: isActive
                                        ? AppColors.primary
                                        : Colors.white
                                            .withValues(alpha: 0.4),
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.screenPadding,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints:
                          const BoxConstraints(maxWidth: _formMaxWidth),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              _isSignUp ? 'Criar conta' : 'RunMares',
                              textAlign: TextAlign.center,
                              style: textTheme.displaySmall?.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.itemGap),
                            Text(
                              _isSignUp
                                  ? 'Crie sua conta para começar'
                                  : 'Registre cada passo, mesmo sem internet',
                              textAlign: TextAlign.center,
                              style: textTheme.bodyMedium?.copyWith(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.screenPadding),
                            TextFormField(
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              autofillHints: const [AutofillHints.email],
                              autocorrect: false,
                              decoration: const InputDecoration(
                                labelText: 'E-mail',
                                border: OutlineInputBorder(),
                              ),
                              validator: AuthValidators.email,
                            ),
                            const SizedBox(height: AppSpacing.itemGap),
                            TextFormField(
                              controller: _passwordController,
                              obscureText: _obscurePassword,
                              textInputAction: _isSignUp
                                  ? TextInputAction.next
                                  : TextInputAction.done,
                              autofillHints: const [AutofillHints.password],
                              onFieldSubmitted:
                                  _isSignUp ? null : (_) => _submit(),
                              decoration: InputDecoration(
                                labelText: 'Senha',
                                border: const OutlineInputBorder(),
                                suffixIcon: IconButton(
                                  tooltip: _obscurePassword
                                      ? 'Mostrar senha'
                                      : 'Ocultar senha',
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                  ),
                                  onPressed: () => setState(
                                    () =>
                                        _obscurePassword = !_obscurePassword,
                                  ),
                                ),
                              ),
                              validator: _isSignUp
                                  ? AuthValidators.newPassword
                                  : AuthValidators.signInPassword,
                            ),
                            if (_isSignUp) ...[
                              const SizedBox(height: AppSpacing.itemGap),
                              TextFormField(
                                controller: _confirmationController,
                                obscureText: _obscurePassword,
                                textInputAction: TextInputAction.done,
                                onFieldSubmitted: (_) => _submit(),
                                decoration: const InputDecoration(
                                  labelText: 'Confirmar senha',
                                  border: OutlineInputBorder(),
                                ),
                                validator: (value) =>
                                    AuthValidators.passwordConfirmation(
                                      value,
                                      _passwordController.text,
                                    ),
                              ),
                            ],
                            if (failure != null) ...[
                              const SizedBox(height: AppSpacing.itemGap),
                              Text(
                                failure.message,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.error,
                                ),
                              ),
                            ],
                            const SizedBox(height: AppSpacing.screenPadding),
                            SizedBox(
                              height: 52,
                              child: FilledButton(
                                onPressed: _isSubmitting ? null : _submit,
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                child: _isSubmitting
                                    ? const SizedBox(
                                        width: _loadingSize,
                                        height: _loadingSize,
                                        child: CircularProgressIndicator(
                                          strokeWidth: _loadingStrokeWidth,
                                          color: Colors.white,
                                        ),
                                      )
                                    : Text(
                                        _isSignUp ? 'Criar conta' : 'Entrar',
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.itemGap),
                            TextButton(
                              key: const Key('switchAuthModeButton'),
                              onPressed: _isSubmitting
                                  ? null
                                  : () => context.go(
                                      _isSignUp
                                          ? AppRoutes.login
                                          : AppRoutes.register,
                                    ),
                              child: Text(
                                _isSignUp
                                    ? 'Já tenho uma conta'
                                    : 'Ainda não tem conta? Criar conta',
                              ),
                            ),
                            const SizedBox(height: AppSpacing.screenPadding),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_shouldShowSplash)
            _SplashOverlay(
              onFinish: () {
                if (mounted) {
                  setState(() {
                    _hasShownSplash = true;
                  });
                }
              },
            ),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
      _failure = null;
    });

    final repository = ref.read(authRepositoryProvider);
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    AuthFailure? failure;
    try {
      if (_isSignUp) {
        await repository.signUp(email: email, password: password);
      } else {
        await repository.signIn(email: email, password: password);
      }
    } on AuthException catch (error) {
      failure = error.failure;
    }

    if (!mounted) return;
    setState(() {
      _isSubmitting = false;
      _failure = failure;
    });
  }
}

class _SplashOverlay extends StatefulWidget {
  const _SplashOverlay({required this.onFinish});

  final VoidCallback onFinish;

  @override
  State<_SplashOverlay> createState() => _SplashOverlayState();
}

class _SplashOverlayState extends State<_SplashOverlay> {
  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        color: AppColors.backgroundDark,
        alignment: Alignment.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.4),
                    blurRadius: 32,
                    spreadRadius: 8,
                  ),
                ],
              ),
              child: const Icon(
                Icons.directions_run_rounded,
                size: 64,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'RunMares',
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: AppColors.primary,
                    letterSpacing: 1,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'SEU COACH DE CORRIDA',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.textSecondaryDark,
                    letterSpacing: 3,
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ],
        )
            .animate(onComplete: (_) => widget.onFinish())
            .fadeIn(duration: 400.ms)
            .scale(
              begin: const Offset(0.8, 0.8),
              end: const Offset(1.0, 1.0),
              duration: 500.ms,
              curve: Curves.easeOutBack,
            )
            .then(delay: 1000.ms)
            .fadeOut(duration: 700.ms, curve: Curves.easeInOut)
            .scale(
              begin: const Offset(1.0, 1.0),
              end: const Offset(1.15, 1.15),
              duration: 700.ms,
            ),
      ),
    );
  }
}
