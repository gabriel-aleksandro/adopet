import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app_colors.dart';
import '../../bloc/auth/auth_bloc.dart';
import '../../bloc/auth/auth_event.dart';
import '../../bloc/auth/auth_state.dart';
import '../../bloc/request/request_bloc.dart';
import '../../bloc/request/request_event.dart';
import '../../data/models/app_user.dart';
import '../../data/providers/request_data_provider.dart';
import 'home_screen.dart';
import 'listing_screen.dart';
import 'login_screen.dart';
import 'my_requests_screen.dart';
import 'protetor_dashboard_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  Future<void> _ensureLoggedIn() async {
    final authBloc = context.read<AuthBloc>();
    if (authBloc.state.status != AuthStatus.authenticated) {
      await Navigator.of(context).push<bool>(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  Future<void> _onTap(int index, AppUser? user) async {
    if (index == 2) {
      if (user == null) {
        await _ensureLoggedIn();
        if (!mounted) return;
        if (context.read<AuthBloc>().state.status == AuthStatus.authenticated) {
          setState(() => _currentIndex = 2);
        }
        return;
      }
      setState(() => _currentIndex = index);
      return;
    }
    setState(() => _currentIndex = index);
  }

  void _logout() {
    context.read<AuthBloc>().add(const AuthLogoutRequested());
    setState(() => _currentIndex = 0);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthBlocState>(
      builder: (context, authState) {
        final user = authState.user;
        final isProtetor = user?.role == UserRole.protetor;

        final tabs = <Widget>[
          const HomeScreen(),
          const ListingScreen(),
          if (user == null)
            const _LoggedOutPlaceholder()
          else if (isProtetor)
            const ProtetorDashboardScreen()
          else
            BlocProvider(
              key: ValueKey(user.uid),
              create: (context) => RequestBloc(
                dataProvider: context.read<RequestDataProvider>(),
                scope: RequestScope.mine,
                ownerId: user.uid,
              )..add(const RequestSubscriptionRequested()),
              child: const MyRequestsScreen(),
            ),
        ];

        final items = <BottomNavigationBarItem>[
          const BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Início'),
          const BottomNavigationBarItem(icon: Icon(Icons.list_rounded), label: 'Listagem'),
          BottomNavigationBarItem(
            icon: Icon(isProtetor ? Icons.dashboard_rounded : Icons.favorite_border_rounded),
            label: isProtetor ? 'Painel' : 'Minhas adoções',
          ),
        ];

        return Scaffold(
          appBar: user != null
              ? AppBar(
                  automaticallyImplyLeading: false,
                  title: Text(user.displayName.isEmpty ? user.email : user.displayName),
                  backgroundColor: AppColors.primary,
                  actions: [
                    IconButton(icon: const Icon(Icons.logout), onPressed: _logout),
                  ],
                )
              : null,
          body: IndexedStack(index: _currentIndex, children: tabs),
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: _currentIndex,
            type: BottomNavigationBarType.fixed,
            selectedItemColor: AppColors.primary,
            unselectedItemColor: Colors.grey,
            onTap: (index) => _onTap(index, user),
            items: items,
          ),
        );
      },
    );
  }
}

class _LoggedOutPlaceholder extends StatelessWidget {
  const _LoggedOutPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator());
  }
}
