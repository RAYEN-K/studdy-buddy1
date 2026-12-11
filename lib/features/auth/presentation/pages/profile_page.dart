import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/validators/auth_validators.dart';
import '../cubit/profile_cubit.dart';
import '../cubit/profile_state.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ProfileCubit>()..loadProfile(),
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
  String? _syncedUserId;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _syncNameController(AppUser? user) {
    if (user != null && _syncedUserId != user.id) {
      _syncedUserId = user.id;
      _nameController.text = user.displayName;
    }
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    context.read<ProfileCubit>().saveDisplayName(_nameController.text);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: BlocConsumer<ProfileCubit, ProfileState>(
        listener: (context, state) {
          _syncNameController(state.user);
          if (state.status == ProfileStatus.saved) {
            ScaffoldMessenger.of(context)
                .showSnackBar(const SnackBar(content: Text('Profile updated')));
          } else if (state.status == ProfileStatus.failure &&
              state.user != null &&
              state.errorMessage != null) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.errorMessage!)));
          } else if (state.status == ProfileStatus.signedOut) {
            context.go(AppRoutes.login);
          }
        },
        builder: (context, state) {
          _syncNameController(state.user);
          return _buildBody(context, state);
        },
      ),
    );
  }

  Widget _buildBody(BuildContext context, ProfileState state) {
    if (state.status == ProfileStatus.initial ||
        state.status == ProfileStatus.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    final user = state.user;
    if (state.status == ProfileStatus.failure && user == null) {
      return _ProfileErrorState(
        message: state.errorMessage ?? 'Could not load profile.',
        onRetry: () => context.read<ProfileCubit>().loadProfile(),
      );
    }

    if (user == null) {
      return _ProfileEmptyState(onSignIn: () => context.go(AppRoutes.login));
    }

    return _ProfileForm(
      formKey: _formKey,
      nameController: _nameController,
      user: user,
      isSaving: state.status == ProfileStatus.saving,
      onSave: _save,
      onSignOut: () => context.read<ProfileCubit>().signOut(),
    );
  }
}

class _ProfileErrorState extends StatelessWidget {
  const _ProfileErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}

class _ProfileEmptyState extends StatelessWidget {
  const _ProfileEmptyState({required this.onSignIn});

  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('No signed-in user found.'),
            const SizedBox(height: 16),
            FilledButton(onPressed: onSignIn, child: const Text('Sign in')),
          ],
        ),
      ),
    );
  }
}

class _ProfileForm extends StatelessWidget {
  const _ProfileForm({
    required this.formKey,
    required this.nameController,
    required this.user,
    required this.isSaving,
    required this.onSave,
    required this.onSignOut,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController nameController;
  final AppUser user;
  final bool isSaving;
  final VoidCallback onSave;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final initial = user.displayName.trim().isNotEmpty
        ? user.displayName.trim()[0].toUpperCase()
        : '?';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: CircleAvatar(
                radius: 36,
                child: Text(
                  initial,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: nameController,
              enabled: !isSaving,
              validator: AuthValidators.validateDisplayName,
              decoration: const InputDecoration(
                labelText: 'Display name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            InputDecorator(
              decoration: const InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(),
              ),
              child: Text(user.email),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: isSaving ? null : onSave,
              child: isSaving
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Save'),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: isSaving ? null : onSignOut,
              child: const Text('Sign out'),
            ),
          ],
        ),
      ),
    );
  }
}
