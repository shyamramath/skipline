import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../models.dart';
import '../widgets.dart';
import 'home_details.dart';

class SearchView extends StatefulWidget {
  const SearchView({super.key});

  @override
  State<SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<SearchView> {
  static const _minLength = 3;

  String _query = '';
  List<Home> _results = const [];

  Future<void> _search(String query) async {
    _query = query;
    final results = query.trim().length < _minLength
        ? const <Home>[]
        : await AppScope.of(context).search(query);
    // Ignore the answer if the user has typed more since
    if (mounted && _query == query) setState(() => _results = results);
  }

  @override
  Widget build(BuildContext context) {
    return PageBody(
      children: [
        TextField(
          onChanged: _search,
          textInputAction: TextInputAction.search,
          decoration: const InputDecoration(
            labelText: 'Search for your address',
            hintText: 'Try "Sample"',
            prefixIcon: Icon(Icons.search),
          ),
        ),
        const SizedBox(height: 20),
        if (_results.isEmpty)
          EmptyMessage(
            icon: Icons.location_on_outlined,
            text: _query.trim().length < _minLength
                ? 'Type at least $_minLength letters to search.'
                : 'No homes found. Check the address and try again.',
          ),
        for (final home in _results) ...[
          HomeCard(home: home, onTap: () => openHome(context, home)),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}
