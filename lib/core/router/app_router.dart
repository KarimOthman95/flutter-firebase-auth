import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_application_1/core/di/injection.dart';
import 'package:flutter_application_1/features/auth/domain/entities/app_user.dart';
import 'package:flutter_application_1/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_application_1/features/auth/domain/usecases/watch_auth_state.dart';
import 'package:flutter_application_1/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:flutter_application_1/features/auth/presentation/pages/login_page.dart';
import 'package:flutter_application_1/features/auth/presentation/pages/profile_page.dart';
import 'package:flutter_application_1/features/auth/presentation/pages/register_page.dart';
import 'package:flutter_application_1/features/notes/presentation/pages/note_editor_page.dart';
import 'package:flutter_application_1/features/notes/presentation/pages/subject_notes_page.dart';
import 'package:flutter_application_1/features/study_tools/presentation/pages/study_hub_page.dart';
import 'package:flutter_application_1/features/subjects/presentation/pages/subjects_page.dart';
import 'package:go_router/go_router.dart';

const Set<String> _publicRoutes = <String>{
  '/login',
  '/register',
  '/forgot-password',
};

/// Listens to [WatchAuthState] and triggers [GoRouter] redirects on changes.
class _AuthRefreshNotifier extends ChangeNotifier {
  _AuthRefreshNotifier(
    WatchAuthState watchAuthState,
    AuthRepository authRepository,
  ) : _isSignedIn = authRepository.currentUser != null {
    _subscription = watchAuthState().listen((AppUser? user) {
      final next = user != null;
      if (next != _isSignedIn) {
        _isSignedIn = next;
        notifyListeners();
      }
    });
  }

  late final StreamSubscription<AppUser?> _subscription;
  bool _isSignedIn;

  bool get isSignedIn => _isSignedIn;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

/// App router with auth redirect and refreshListenable (docs/architecture.md § 7).
final GoRouter appRouter = _buildRouter();

GoRouter _buildRouter() {
  final refreshNotifier = _AuthRefreshNotifier(
    sl<WatchAuthState>(),
    sl<AuthRepository>(),
  );

  return GoRouter(
    initialLocation: '/subjects',
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final isSignedIn = refreshNotifier.isSignedIn;
      final isPublic = _publicRoutes.contains(state.matchedLocation);

      if (!isSignedIn && !isPublic) return '/login';
      if (isSignedIn && isPublic) return '/subjects';
      return null;
    },
    routes: <GoRoute>[
      GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => const ForgotPasswordPage(),
      ),
      GoRoute(
        path: '/subjects',
        builder: (context, state) => const SubjectsPage(),
      ),
      GoRoute(
        path: '/subjects/:subjectId',
        builder: (context, state) => SubjectNotesPage(
          subjectId: state.pathParameters['subjectId']!,
          subjectName: state.extra as String?,
        ),
      ),
      GoRoute(
        path: '/subjects/:subjectId/notes/new',
        builder: (context, state) =>
            NoteEditorPage(subjectId: state.pathParameters['subjectId']!),
      ),
      GoRoute(
        path: '/subjects/:subjectId/notes/:noteId',
        builder: (context, state) => NoteEditorPage(
          subjectId: state.pathParameters['subjectId']!,
          noteId: state.pathParameters['noteId']!,
        ),
      ),
      GoRoute(
        path: '/subjects/:subjectId/notes/:noteId/study',
        builder: (context, state) => StudyHubPage(
          subjectId: state.pathParameters['subjectId']!,
          noteId: state.pathParameters['noteId']!,
        ),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfilePage(),
      ),
    ],
  );
}
