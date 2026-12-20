import 'package:go_router/go_router.dart';

import '../screens/sla_report_screen.dart';
import '../screens/ticket_detail_screen.dart';
import '../screens/ticket_form_screen.dart';
import '../screens/ticket_list_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      name: 'home',
      builder: (context, state) => const TicketListScreen(),
    ),
    GoRoute(
      path: '/ticket/new',
      name: 'ticket-new',
      builder: (context, state) => const TicketFormScreen(),
    ),
    GoRoute(
      path: '/ticket/:id',
      name: 'ticket-detail',
      builder: (context, state) {
        final id = int.tryParse(state.pathParameters['id'] ?? '') ?? -1;
        return TicketDetailScreen(ticketId: id);
      },
    ),
    GoRoute(
      path: '/ticket/:id/edit',
      name: 'ticket-edit',
      builder: (context, state) {
        final id = int.tryParse(state.pathParameters['id'] ?? '') ?? -1;
        return TicketFormScreen(ticketId: id);
      },
    ),
    GoRoute(
      path: '/report',
      name: 'sla-report',
      builder: (context, state) => const SlaReportScreen(),
    ),
  ],
);
