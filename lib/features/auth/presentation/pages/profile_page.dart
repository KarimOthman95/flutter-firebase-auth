import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/di/injection.dart';
import 'package:flutter_application_1/features/auth/domain/validation/auth_validators.dart';
import 'package:flutter_application_1/features/auth/presentation/cubit/profile_cubit.dart';
import 'package:flutter_application_1/features/auth/presentation/cubit/profile_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// User profile screen (`/profile`) for F1.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ProfileCubit>()..start(),
      child: const _ProfileView(),
    );
  }
}

class _ProfileView extends StatefulWidget {
  const _ProfileView();

  @override
  State<_ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<_ProfileView> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  bool _initialized = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: BlocConsumer<ProfileCubit, ProfileState>(
        listener: (context, state) {
          if (!_initialized && state.user != null) {
            _initialized = true;
            _nameController.text = state.user!.displayName;
          }
          if (state.status == ProfileStatus.saved) {
            ScaffoldMessenger.of(context)
                .showSnackBar(const SnackBar(content: Text('Profile updated')));
          } else if (state.status == ProfileStatus.signedOut) {
            context.go('/login');
          } else if (state.status == ProfileStatus.failure &&
              state.errorMessage != null) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.errorMessage!)));
          }
        },
        builder: (context, state) {
          final user = state.user;
          if (state.status == ProfileStatus.initial ||
              (state.status == ProfileStatus.loading && user == null)) {
            return const Center(child: CircularProgressIndicator());
          }
          if (user == null) {
            return const Center(child: Text('Could not load profile.'));
          }

          final isSaving = state.status == ProfileStatus.saving;
          final initialSource = user.displayName.trim().isNotEmpty
              ? user.displayName.trim()
              : user.email;
          final avatarInitial = initialSource.isNotEmpty
              ? initialSource[0].toUpperCase()
              : '?';

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: CircleAvatar(
                      radius: 36,
                      child: Text(
                        avatarInitial,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Display name',
                      border: OutlineInputBorder(),
                    ),
                    validator: AuthValidators.validateDisplayName,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    initialValue: user.email,
                    readOnly: true,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: isSaving
                        ? null
                        : () {
                            if (!_formKey.currentState!.validate()) return;
                            context.read<ProfileCubit>().saveDisplayName(
                              _nameController.text,
                            );
                          },
                    child: const Text('Save'),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: isSaving
                        ? null
                        : () => context.read<ProfileCubit>().signOut(),
                    child: const Text('Sign out'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
