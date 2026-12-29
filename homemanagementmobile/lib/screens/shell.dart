import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../widgets.dart';
import 'delete_account.dart';
import 'home_details.dart';
import 'inspections.dart';
import 'search.dart';

/// The signed-in app: three tabs along the bottom.
class Shell extends StatefulWidget {
  const Shell({super.key, this.initialTab = 0});

  static const inspectionsTab = 2;

  final int initialTab;

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  late int _tab = widget.initialTab;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(const ['My Homes', 'Find a Home', 'Inspections'][_tab]),
        actions: [
          PopupMenuButton<VoidCallback>(
            tooltip: 'Account',
            icon: const Icon(Icons.account_circle_outlined),
            onSelected: (action) => action(),
            itemBuilder: (_) => [
              PopupMenuItem(
                value: state.signOut,
                child: const Text('Sign out'),
              ),
              if (state.hasAccount)
                PopupMenuItem(
                  value: () => confirmDeleteAccount(context),
                  child: Text(
                    'Delete account',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: switch (_tab) {
        0 => _MyHomes(onAdd: () => setState(() => _tab = 1)),
        1 => const SearchView(),
        _ => const InspectionsView(),
      },
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (tab) => setState(() => _tab = tab),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Homes',
          ),
          NavigationDestination(icon: Icon(Icons.search), label: 'Search'),
          NavigationDestination(
            icon: Icon(Icons.event_note_outlined),
            selectedIcon: Icon(Icons.event_note),
            label: 'Inspections',
          ),
        ],
      ),
    );
  }
}

class _MyHomes extends StatelessWidget {
  const _MyHomes({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final homes = AppScope.of(context).homes;
    return PageBody(
      children: [
        if (homes.isEmpty)
          const EmptyMessage(
            icon: Icons.home_outlined,
            text: 'You haven\'t added a home yet.',
          ),
        for (final home in homes) ...[
          PlaceCard(
            title: home.addressLine1,
            subtitle: home.cityLine,
            onTap: () => openHome(context, home),
          ),
          const SizedBox(height: 12),
        ],
        OutlinedButton.icon(
          onPressed: onAdd,
          icon: const Icon(Icons.add),
          label: const Text('Add a home'),
        ),
      ],
    );
  }
}
