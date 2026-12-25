import 'dart:async';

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

  Timer? _debounce;
  String _query = '';
  List<Address> _results = const [];
  bool _searching = false;
  bool _failed = false;
  bool _opening = false;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onChanged(String text) {
    _debounce?.cancel();
    final query = text.trim();
    final longEnough = query.length >= _minLength;
    setState(() {
      _query = query;
      _failed = false;
      _searching = longEnough;
      if (!longEnough) _results = const [];
    });
    if (longEnough) {
      _debounce = Timer(const Duration(milliseconds: 300), () => _run(query));
    }
  }

  Future<void> _run(String query) async {
    List<Address>? results;
    try {
      results = await AppScope.of(context).searchAddresses(query);
    } catch (_) {
      results = null;
    }
    // Ignore the answer if the user has typed more since
    if (!mounted || _query != query) return;
    setState(() {
      _searching = false;
      _failed = results == null;
      _results = results ?? const [];
    });
  }

  Future<void> _open(Address address) async {
    // Each lookup counts against the RentCast plan, so ignore repeated taps
    if (_opening) return;
    setState(() => _opening = true);
    Home? home;
    String? problem;
    try {
      home = await AppScope.of(context).findHome(address);
      if (home == null) {
        problem = 'We couldn\'t find details for this address.';
      }
    } catch (_) {
      problem = 'Something went wrong. Please try again.';
    }
    if (!mounted) return;
    setState(() => _opening = false);
    if (home != null) {
      openHome(context, home);
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(problem!)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return PageBody(
      children: [
        TextField(
          onChanged: _onChanged,
          textInputAction: TextInputAction.search,
          autocorrect: false,
          decoration: const InputDecoration(
            labelText: 'Search for your address',
            hintText: 'Start typing a US address',
            prefixIcon: Icon(Icons.search),
          ),
        ),
        const SizedBox(height: 8),
        // Keeps its space, so the list doesn't jump when loading starts
        SizedBox(
          height: 4,
          child: _searching || _opening
              ? const LinearProgressIndicator()
              : null,
        ),
        const SizedBox(height: 8),
        if (_failed)
          const EmptyMessage(
            icon: Icons.cloud_off,
            text:
                'Address search isn\'t available right now. Please try again.',
          )
        else if (_results.isEmpty && !_searching)
          EmptyMessage(
            icon: Icons.location_on_outlined,
            text: _query.length < _minLength
                ? 'Type at least $_minLength letters to search.'
                : 'No addresses found. Check the spelling and try again.',
          ),
        for (final address in _results) ...[
          PlaceCard(
            title: address.streetLine,
            subtitle: address.cityLine,
            onTap: () => _open(address),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}
