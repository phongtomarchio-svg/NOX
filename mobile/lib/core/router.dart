import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/register_screen.dart';
import '../features/chat/add_contact_screen.dart';
import '../features/chat/chat_list_screen.dart';
import '../features/chat/chat_thread_screen.dart';
import '../features/chat/group_screens.dart';
import '../features/chat/person_profile_screen.dart';
import '../features/events/create_event_screen.dart';
import '../features/events/event_detail_screen.dart';
import '../features/home/shell_screen.dart';
import '../features/leaderboard/leaderboard_screen.dart';
import '../features/live/live_feed_screen.dart';
import '../features/notifications/notifications_screen.dart';
import '../features/prive/create_prive_screen.dart';
import '../features/prive/prive_detail_screen.dart';
import '../features/prive/prive_screen.dart';
import '../features/search/search_screen.dart';
import '../features/tickets/checkout_screen.dart';
import '../models/event.dart';
import 'app_state.dart';

/// Routing dell'app. Login → shell (home/mappa/profilo) → dettaglio/checkout.
final appRouter = GoRouter(
  initialLocation: '/login',
  refreshListenable: AppState.I,
  redirect: (context, state) {
    final loggedIn = AppState.I.loggedIn;
    final loc = state.matchedLocation;
    final atAuth = loc == '/login' || loc == '/register';
    if (!loggedIn && !atAuth) return '/login';
    if (loggedIn && atAuth) return '/';
    return null;
  },
  routes: [
    GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
    GoRoute(path: '/register', builder: (_, __) => const RegisterScreen()),
    GoRoute(path: '/', builder: (_, __) => const ShellScreen()),
    GoRoute(
      path: '/event',
      builder: (_, state) {
        final e = state.extra;
        return e is NightEvent ? EventDetailScreen(event: e) : const ShellScreen();
      },
    ),
    GoRoute(
      path: '/checkout',
      builder: (_, state) {
        final e = state.extra;
        return e is NightEvent ? CheckoutScreen(event: e) : const ShellScreen();
      },
    ),
    GoRoute(path: '/live', builder: (_, __) => const LiveFeedScreen()),
    GoRoute(path: '/event/new', builder: (_, __) => const CreateEventScreen()),
    GoRoute(path: '/leaderboard', builder: (_, __) => const LeaderboardScreen()),
    GoRoute(path: '/search', builder: (_, __) => const SearchScreen()),
    GoRoute(path: '/chats', builder: (_, __) => const ChatListScreen()),
    GoRoute(path: '/add-contact', builder: (_, __) => const AddContactScreen()),
    GoRoute(path: '/group/new', builder: (_, __) => const CreateGroupScreen()),
    GoRoute(
      path: '/group',
      builder: (_, state) {
        final id = state.extra;
        return id is String ? GroupChatScreen(groupId: id) : const ShellScreen();
      },
    ),
    GoRoute(path: '/notifications', builder: (_, __) => const NotificationsScreen()),
    GoRoute(
      path: '/person',
      builder: (_, state) {
        final id = state.extra;
        return id is String ? PersonProfileScreen(personId: id) : const ShellScreen();
      },
    ),
    GoRoute(
      path: '/chat',
      builder: (_, state) {
        final id = state.extra;
        return id is String ? ChatThreadScreen(personId: id) : const ShellScreen();
      },
    ),
    GoRoute(
      path: '/prive',
      builder: (_, __) => Scaffold(
        appBar: AppBar(title: const Text('Privé', style: TextStyle(fontWeight: FontWeight.w800))),
        body: const PriveScreen(),
      ),
    ),
    GoRoute(
      path: '/prive/new',
      builder: (_, state) {
        final e = state.extra;
        return CreatePriveScreen(event: e is NightEvent ? e : null);
      },
    ),
    GoRoute(
      path: '/prive/detail',
      builder: (_, state) {
        final id = state.extra;
        return id is String ? PriveDetailScreen(priveId: id) : const ShellScreen();
      },
    ),
  ],
);
