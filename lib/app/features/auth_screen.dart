import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../data/accounts.dart';
import '../theme/theme.dart';
import 'auth_bloc.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen(this.accounts, {required this.register, super.key});
  final Accounts accounts;
  final bool register;
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final form = GlobalKey<FormState>();
  final email = TextEditingController(), password = TextEditingController();
  bool hidden = true;
  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reg = widget.register;
    return BlocProvider<AuthBloc>(
      create: (_) =>
          reg ? RegisterBloc(widget.accounts) : LoginBloc(widget.accounts),
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: BlocConsumer<AuthBloc, AuthState>(
                  listener: (context, state) {
                    if (state is Done) context.go('/');
                  },
                  builder: (context, state) {
                    final busy = state is Busy;
                    void send() {
                      if (!busy && form.currentState!.validate()) {
                        context.read<AuthBloc>().add(
                          Submit(
                            email.text.trim().toLowerCase(),
                            password.text,
                          ),
                        );
                      }
                    }

                    return Form(
                      key: form,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Align(
                            alignment: Alignment.centerLeft,
                            child: CircleAvatar(
                              radius: 30,
                              backgroundColor: navy,
                              child: Icon(
                                Icons.local_shipping_outlined,
                                color: mint,
                                size: 33,
                              ),
                            ),
                          ),
                          const SizedBox(height: 22),
                          Text(
                            reg ? 'Регистрация' : 'Грузовые рейсы',
                            style: const TextStyle(
                              color: navy,
                              fontSize: 30,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            widget.accounts is DemoAccounts
                                ? 'Деморежим. Создайте тестовый аккаунт. Данные хранятся до перезапуска.'
                                : (reg
                                      ? 'Укажите почту и придумайте пароль.'
                                      : 'Войдите, чтобы просмотреть рейсы.'),
                            style: const TextStyle(color: green, height: 1.4),
                          ),
                          const SizedBox(height: 24),
                          TextFormField(
                            key: const Key('email'),
                            controller: email,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'Почта',
                              prefixIcon: Icon(Icons.mail_outline),
                            ),
                            validator: (v) =>
                                RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                                    .hasMatch(v!.trim())
                                ? null
                                : 'Введите адрес почты',
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            key: const Key('password'),
                            controller: password,
                            obscureText: hidden,
                            onFieldSubmitted: (_) => send(),
                            decoration: InputDecoration(
                              labelText: 'Пароль',
                              prefixIcon: const Icon(Icons.lock_outline),
                              suffixIcon: IconButton(
                                onPressed: () =>
                                    setState(() => hidden = !hidden),
                                icon: Icon(
                                  hidden
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                ),
                              ),
                            ),
                            validator: (v) =>
                                v!.length < 6 ? 'Минимум 6 символов' : null,
                          ),
                          if (state is AuthFailure)
                            Padding(
                              padding: const EdgeInsets.only(top: 12),
                              child: Text(
                                state.message,
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.error,
                                ),
                              ),
                            ),
                          const SizedBox(height: 20),
                          FilledButton(
                            key: const Key('submit'),
                            onPressed: busy ? null : send,
                            child: Text(
                              busy
                                  ? 'Подождите…'
                                  : reg
                                  ? 'Зарегистрироваться'
                                  : 'Войти',
                            ),
                          ),
                          TextButton(
                            onPressed: busy
                                ? null
                                : () =>
                                      context.go(reg ? '/login' : '/register'),
                            child: Text(
                              reg ? 'Уже есть аккаунт' : 'Создать аккаунт',
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ExitButton extends StatelessWidget {
  const ExitButton(this.accounts, {super.key});
  final Accounts accounts;
  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => LogoutBloc(accounts),
    child: BlocConsumer<LogoutBloc, AuthState>(
      listener: (context, state) {
        if (state is Done) context.go('/login');
        if (state is AuthFailure) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      builder: (context, state) => IconButton(
        tooltip: 'Выйти',
        onPressed: state is Busy
            ? null
            : () => context.read<LogoutBloc>().add(SignOut()),
        icon: const Icon(Icons.logout),
      ),
    ),
  );
}
