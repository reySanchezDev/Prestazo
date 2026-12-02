import 'package:country_picker/country_picker.dart';
import 'package:flutter/material.dart';
import 'package:prestamos_app/core/localization/locale_provider.dart';
import 'package:prestamos_app/core/theme/app_colors.dart';
import 'package:prestamos_app/core/theme/app_typography.dart';
import 'package:prestamos_app/core/widgets/widgets.dart';

/// Pantalla de selecciÃƒÂ³n de paÃƒÂ­s.
class CountrySelectionScreen extends StatefulWidget {
  /// Crea una instancia de [CountrySelectionScreen].
  const CountrySelectionScreen({super.key});

  @override
  State<CountrySelectionScreen> createState() => _CountrySelectionScreenState();
}

class _CountrySelectionScreenState extends State<CountrySelectionScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Country> _allCountries = [];
  List<Country> _filteredCountries = [];

  @override
  void initState() {
    super.initState();
    _loadCountries();
    _searchController.addListener(_filterCountries);
  }

  void _loadCountries() {
    // CountryService is provided by the package
    _allCountries = CountryService().getAll();
    _filteredCountries = _allCountries;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterCountries() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredCountries = _allCountries.where((country) {
        return country.name.toLowerCase().contains(query) ||
            country.countryCode.toLowerCase().contains(query);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: AppText(
          S.of(context).selectCountryTitle,
          style: AppTypography.titleMedium.copyWith(
            color: AppColors.textOnPrimary,
          ),
        ),
        backgroundColor: AppColors.primary,
        iconTheme: const IconThemeData(color: AppColors.textOnPrimary),
        elevation: 0,
      ),
      body: Column(
        children: [
          Container(
            color: AppColors.primary,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: TextField(
              controller: _searchController,
              style: const TextStyle(color: AppColors.textOnPrimary),
              cursorColor: AppColors.textOnPrimary,
              decoration: InputDecoration(
                hintText: S.of(context).searchCountryHint,
                hintStyle: const TextStyle(color: AppColors.onPrimaryMuted),
                prefixIcon: const Icon(
                  Icons.search,
                  color: AppColors.onPrimarySubtle,
                ),
                filled: true,
                fillColor: AppColors.primaryOverlay,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              ),
            ),
          ),
          Expanded(
            child: ListView.separated(
              itemCount: _filteredCountries.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final country = _filteredCountries[index];

                return ListTile(
                  leading: AppText(
                    country.flagEmoji,
                    style: const TextStyle(fontSize: 24),
                  ),
                  title: AppText(country.name, style: AppTypography.bodyMedium),
                  subtitle: AppText(country.countryCode),
                  onTap: () {
                    // Return the country code
                    Navigator.pop(context, country.countryCode);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
