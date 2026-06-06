import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_strings.dart';
import '../services/auth_service.dart';
import '../services/api_client.dart';
import '../widgets/modc_logo.dart';
import '../widgets/modc_screen_wrapper.dart';
import '../providers/auth_provider.dart';
import 'guidelines_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _authService = AuthService();
  final _rollNumberController = TextEditingController();
  final _fullNameController = TextEditingController();

  List<String> _districts = [];
  String? _selectedDistrict;
  bool _loadingDistricts = true;
  String? _districtsError;

  @override
  void initState() {
    super.initState();
    _loadDistricts();
  }

  @override
  void dispose() {
    _rollNumberController.dispose();
    _fullNameController.dispose();
    super.dispose();
  }

  Future<void> _loadDistricts() async {
    setState(() {
      _loadingDistricts = true;
      _districtsError = null;
    });

    try {
      final districts = await _authService.fetchDistricts();
      if (!mounted) return;

      setState(() {
        _districts = districts;
        _selectedDistrict = districts.contains('DHAKA')
            ? 'DHAKA'
            : (districts.isNotEmpty ? districts.first : null);
        _loadingDistricts = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _districtsError = e.message;
        _loadingDistricts = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _districtsError = AppStrings.districtsLoadFailed;
        _loadingDistricts = false;
      });
    }
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDistrict == null) return;

    final auth = context.read<AuthProvider>();
    final success = await auth.login(
      district: _selectedDistrict!,
      rollNumber: _rollNumberController.text,
      fullName: _fullNameController.text,
    );

    if (!mounted) return;

    if (success && auth.candidate != null) {
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => GuidelinesScreen(candidate: auth.candidate!),
        ),
      );
    }
  }

  Widget _buildDistrictField() {
    if (_loadingDistricts) {
      return InputDecorator(
        decoration: const InputDecoration(
          labelText: AppStrings.district,
          prefixIcon: Icon(Icons.location_city_outlined),
        ),
        child: Row(
          children: [
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 12),
            Text(
              AppStrings.loadingDistricts,
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ],
        ),
      );
    }

    if (_districtsError != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.orange.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.orange.shade200),
            ),
            child: Text(
              _districtsError!,
              style: TextStyle(color: Colors.orange.shade900),
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _loadDistricts,
            icon: const Icon(Icons.refresh),
            label: const Text(AppStrings.retry),
          ),
        ],
      );
    }

    return DropdownButtonFormField<String>(
      initialValue: _selectedDistrict,
      isExpanded: true,
      decoration: const InputDecoration(
        labelText: AppStrings.district,
        prefixIcon: Icon(Icons.location_city_outlined),
      ),
      hint: const Text(AppStrings.selectDistrict),
      items: _districts
          .map(
            (district) => DropdownMenuItem<String>(
              value: district,
              child: Text(
                district,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          )
          .toList(),
      onChanged: (value) => setState(() => _selectedDistrict = value),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return AppStrings.districtRequired;
        }
        return null;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final theme = Theme.of(context);
    final canLogin = !auth.isLoading && !_loadingDistricts && _districts.isNotEmpty;

    return Scaffold(
      body: ModcScreenWrapper(
        body: Center(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const ModcLogo(size: 110),
                    const SizedBox(height: 16),
                    const ModcAppTitle(),
                    const SizedBox(height: 8),
                    Text(
                      AppStrings.loginSubtitle,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.grey.shade600,
                      ),
                    ),
                    if (auth.errorMessage != null) ...[
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.red.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.red.shade200),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.error_outline,
                                color: Colors.red.shade700, size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                auth.errorMessage!,
                                style: TextStyle(
                                  color: Colors.red.shade800,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    _buildDistrictField(),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _rollNumberController,
                      decoration: const InputDecoration(
                        labelText: AppStrings.rollNumber,
                        prefixIcon: Icon(Icons.badge_outlined),
                      ),
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.next,
                      enabled: canLogin,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return AppStrings.rollRequired;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _fullNameController,
                      decoration: const InputDecoration(
                        labelText: AppStrings.fullName,
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                      textInputAction: TextInputAction.done,
                      enabled: canLogin,
                      onFieldSubmitted: (_) {
                        if (canLogin) _handleLogin();
                      },
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return AppStrings.nameRequired;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 28),
                    FilledButton(
                      onPressed: canLogin ? _handleLogin : null,
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: auth.isLoading
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              AppStrings.loginButton,
                              style: TextStyle(fontSize: 16),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
