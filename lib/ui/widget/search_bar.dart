import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sasacation/core/apptheme.dart';
import 'package:sasacation/l10n/app_localizations.dart';
import 'package:sasacation/viewmodel/explore/explore_bloc.dart';

/// View: CustomSearchBar
/// Dispatches ExploreSearchChanged to ExploreBloc on text change.
class CustomSearchBar extends StatefulWidget {
  const CustomSearchBar({super.key});

  @override
  State<CustomSearchBar> createState() => _CustomSearchBarState();
}

class _CustomSearchBarState extends State<CustomSearchBar> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingGutter),
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: AppTheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
          boxShadow: AppTheme.elevationSm,
        ),
        child: TextField(
          controller: _controller,
          onChanged: (query) {
            // Dispatch search event ke ExploreBloc (ViewModel)
            context
                .read<ExploreBloc>()
                .add(ExploreSearchChanged(query: query));
          },
          decoration: InputDecoration(
            hintText: l10n.fun_searchHotelHint,
            prefixIcon:
                const Icon(Icons.search, color: AppTheme.textTertiary, size: 20),
            suffixIcon: _controller.text.isNotEmpty
                ? IconButton(
                    icon:
                        const Icon(Icons.clear, color: AppTheme.textTertiary),
                    onPressed: () {
                      _controller.clear();
                      context
                          .read<ExploreBloc>()
                          .add(ExploreSearchChanged(query: ''));
                    },
                  )
                : Container(
                    margin: const EdgeInsets.all(8),
                    width: 32,
                    decoration: BoxDecoration(
                      color: AppTheme.primary,
                      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                    ),
                    child:
                        const Icon(Icons.tune, color: AppTheme.onPrimary, size: 20),
                  ),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),
      ),
    );
  }
}
