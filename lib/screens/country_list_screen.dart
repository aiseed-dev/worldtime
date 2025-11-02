import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'country_detail_screen.dart';

/// 国別検索画面
class CountryListScreen extends StatefulWidget {
  const CountryListScreen({super.key});

  @override
  State<CountryListScreen> createState() => _CountryListScreenState();
}

class _CountryListScreenState extends State<CountryListScreen> {
  List<dynamic> _countries = [];
  List<dynamic> _filteredCountries = [];
  String _searchQuery = '';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCountries();
  }

  Future<void> _loadCountries() async {
    final String jsonString = await rootBundle.loadString(
      'assets/country/countries_list.json',
    );
    final List<dynamic> countries = json.decode(jsonString);

    setState(() {
      _countries = countries;
      _filteredCountries = countries;
      _isLoading = false;
    });
  }

  void _filterCountries(String query) {
    setState(() {
      _searchQuery = query.toLowerCase();
      _filteredCountries = _countries.where((country) {
        final nameEn = country['name_en'].toString().toLowerCase();
        final nameJa = country['name_ja'].toString().toLowerCase();
        final code = country['country_code'].toString().toLowerCase();
        return nameEn.contains(_searchQuery) ||
            nameJa.contains(_searchQuery) ||
            code.contains(_searchQuery);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('国別タイムゾーン検索'),
      ),
      body: Column(
        children: [
          // 検索バー
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: const InputDecoration(
                hintText: '国名またはコードで検索',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: _filterCountries,
            ),
          ),
          // 国リスト
          Expanded(
            child: ListView.builder(
              itemCount: _filteredCountries.length,
              itemBuilder: (context, index) {
                final country = _filteredCountries[index];
                return ListTile(
                  leading: SizedBox(
                    width: 40,
                    height: 40,
                    child: SvgPicture.asset(
                      'assets/images/flags/${country['country_code']}.svg',
                      fit: BoxFit.contain,
                      placeholderBuilder: (context) => const Icon(Icons.flag),
                    ),
                  ),
                  title: Text(country['name_en']),
                  subtitle: country['name_ja'].toString().isNotEmpty
                      ? Text(country['name_ja'])
                      : null,
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    Navigator.push(
                      context,
                      PageRouteBuilder(
                        pageBuilder: (context, animation, secondaryAnimation) =>
                            CountryDetailScreen(
                              countryCode: country['country_code'],
                            ),
                        transitionsBuilder: (context, animation, secondaryAnimation, child) {
                          const begin = Offset(1.0, 0.0);  // 右から
                          const end = Offset.zero;
                          const curve = Curves.easeInOut;

                          var tween = Tween(begin: begin, end: end).chain(
                            CurveTween(curve: curve),
                          );
                          return SlideTransition(
                            position: animation.drive(tween),
                            child: child,
                          );
                        },
                      ),
                    );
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