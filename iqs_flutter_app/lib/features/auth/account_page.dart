import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/auth/auth_provider.dart';

class AccountPage extends ConsumerWidget {
  const AccountPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);

    if (!auth.isLoggedIn) {
      return Scaffold(
        appBar: AppBar(title: const Text('Account')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.person_outline, size: 64),
              const SizedBox(height: 16),
              const Text('Sign in to manage your team'),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () => context.push('/login'),
                child: const Text('Login'),
              ),
            ],
          ),
        ),
      );
    }

    final teams = auth.teams;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Account'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authProvider.notifier).logout(),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(auth.displayName,
                      style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 4),
                  Text(auth.email),
                ],
              ),
            ),
          ),
          if (teams.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Text('Your Teams',
                  style: Theme.of(context).textTheme.titleMedium),
            ),
            ...teams.map((t) {
              final m = t as Map<String, dynamic>;
              return Card(
                child: ListTile(
                  title: Text(m['team_name'] ?? ''),
                  subtitle: Text(m['is_admin'] == true ? 'Admin' : 'Member'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/teams/${m['team_id']}'),
                ),
              );
            }),
          ] else
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('You are not a member of any teams yet.'),
              ),
            ),
        ],
      ),
    );
  }
}
