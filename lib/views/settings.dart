import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../utilities/colors.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  int? _userId;
  int? _activeProfileId;
  String _appVersion = '';
  String _lastName = '';
  String _firstName = '';
  String _generateRandomEmail() {
    const chars = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final random = List.generate(9, (index) => chars[(DateTime.now().millisecondsSinceEpoch + index) % chars.length]).join();
    return '$random@example.com';
  }

  final ApiService _apiService = ApiService();
  bool _profilesExpanded = false;
  List<dynamic> _deviceProfiles = [];

  late TextEditingController _firstNameController;
  late TextEditingController _lastNameController;
  late TextEditingController _emailController;

  @override
  void initState() {
    super.initState();
    _firstNameController = TextEditingController();
    _lastNameController = TextEditingController();
    _emailController = TextEditingController();

    _loadAppVersion();
    _loadUserProfile();
    _loadDeviceProfiles();
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _loadAppVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      setState(() {
        _appVersion = info.version;
      });
    } catch (e) {
      print('Error loading app version: $e');
    }
  }

  Future<void> _loadDeviceProfiles() async {
    final result = await _apiService.getDeviceProfiles();
    if (result['success'] == true) {
      final data = result['data'];
      setState(() {
        if (data is Map && data['profiles'] is List) {
          _deviceProfiles = data['profiles'];
        } else {
          _deviceProfiles = [];
        }
      });
    } else {
      setState(() {
        _deviceProfiles = [];
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['error'] ?? 'Error loading device profiles')),
      );
    }
  }

  Future<void> _loadUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _userId = prefs.getInt('user_id');
      _firstName = prefs.getString('first_name') ?? '';
      _lastName = prefs.getString('last_name') ?? '';
      _activeProfileId = _userId;

      _firstNameController.text = _firstName;
      _lastNameController.text = _lastName;
    });
    print(_firstName);
  }

  Future<void> _saveUserProfile(BuildContext dialogContext) async {
    if (_firstNameController.text.trim().isEmpty || _lastNameController.text.trim().isEmpty) {
      if (mounted && Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tr('profile_message_1'),
            style: GoogleFonts.notoSans(
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          backgroundColor: AppColors.warning.withAlpha(180),
          elevation: 5,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          margin: EdgeInsets.only(bottom: 30, left: 20, right: 20),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    final firstNameTrimmed = _firstNameController.text.trim();
    final lastNameTrimmed = _lastNameController.text.trim();
    final emailGenerated = _generateRandomEmail();

    final result = await _apiService.registerUser(firstNameTrimmed, lastNameTrimmed, emailGenerated);
    print(result);

    if (result['success'] == true) {
      final userId = result['data']?['user']?['id'];
      print(userId);

      if (userId == null) {
        return;
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('user_id', userId);
      await prefs.setString('first_name', firstNameTrimmed);
      await prefs.setString('last_name', lastNameTrimmed);
      await prefs.setString('email', emailGenerated);

      setState(() {
        _userId = userId;
        _firstName = firstNameTrimmed;
        _lastName = lastNameTrimmed;
        _activeProfileId = userId;
      });

      await _loadDeviceProfiles();

      Navigator.of(dialogContext).pop();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              tr('profile_message_2'),
              style: GoogleFonts.notoSans(
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            backgroundColor: AppColors.lightGreen.withAlpha(180),
            elevation: 5,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            margin: EdgeInsets.only(bottom: 30, left: 20, right: 20),
            duration: Duration(seconds: 2),
          ),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(dialogContext).showSnackBar(
          SnackBar(
            content: Text(
              tr('profile_message_3'),
              style: GoogleFonts.notoSans(
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            backgroundColor: AppColors.danger.withAlpha(180),
            elevation: 5,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            margin: EdgeInsets.only(bottom: 30, left: 20, right: 20),
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  }

  void _showAddProfileDialog() {
    _firstNameController.clear();
    _lastNameController.clear();

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(
            tr('add_profile_title'),
            style: GoogleFonts.notoSans(
              fontWeight: FontWeight.bold,
              color: AppColors.earthBrown,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _lastNameController,
                  decoration: InputDecoration(
                    labelText: tr('settings_user_profile_last_name'),
                    labelStyle: TextStyle(color: AppColors.earthBrown),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: AppColors.lightGreen, width: 2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  style: GoogleFonts.notoSans(color: AppColors.earthBrown),
                ),
                SizedBox(height: 16),
                TextFormField(
                  controller: _firstNameController,
                  decoration: InputDecoration(
                    labelText: tr('settings_user_profile_first_name'),
                    labelStyle: TextStyle(color: AppColors.earthBrown),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: AppColors.lightGreen, width: 2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  style: GoogleFonts.notoSans(color: AppColors.earthBrown),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                tr('cancel'),
                style: GoogleFonts.notoSans(color: AppColors.earthBrown),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.forestGreen,
                foregroundColor: Colors.white,
              ),
              onPressed: () => _saveUserProfile(dialogContext),
              child: Text(
                tr('button_save'),
                style: GoogleFonts.notoSans(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      print('Could not launch $url');
    }
  }

  void _changeLanguage(String label, Locale locale) {
    context.setLocale(locale).then((_) {
      if (!mounted) return;

      final translatedMessage = tr('language_selected', args: [label]);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            translatedMessage,
            style: GoogleFonts.notoSans(
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          backgroundColor: AppColors.lightGreen.withAlpha(180),
          elevation: 5,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          margin: EdgeInsets.only(bottom: 30, left: 20, right: 20),
          duration: Duration(seconds: 2),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05, vertical: screenHeight * 0.01),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// Profile
          _buildUserProfileSection(screenWidth),

          Divider(height: screenHeight * 0.05),

          /// Language
          _buildLanguageSelectionSection(),

          Divider(height: screenHeight * 0.05),

          /// About Sections
          _buildSection(
            icon: FontAwesomeIcons.circleInfo,
            title: tr('about_app_version_title'),
            content: Text(
              tr('about_app_version_value').replaceFirst('{}', _appVersion),
              style: _textStyle(screenWidth),
            ),
          ),

          _buildSection(
            icon: FontAwesomeIcons.leaf,
            title: tr('about_app_section_title'),
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tr('about_app_paragraph_1'), style: _textStyle(screenWidth), textAlign: TextAlign.justify),
                SizedBox(height: 8),
                Text(tr('about_app_paragraph_2'), style: _textStyle(screenWidth), textAlign: TextAlign.justify),
                SizedBox(height: 8),
                Text(tr('about_app_paragraph_3'), style: _textStyle(screenWidth), textAlign: TextAlign.justify),
                SizedBox(height: 8),
                Text(tr('about_app_paragraph_4'), style: _textStyle(screenWidth), textAlign: TextAlign.justify),
              ],
            ),
          ),

          _buildSection(
            icon: FontAwesomeIcons.userGroup,
            title: tr('about_developers_title'),
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tr('about_developers_paragraph'), style: _textStyle(screenWidth), textAlign: TextAlign.justify),
                SizedBox(height: 8),
                Text(tr('about_developers_contacts'), style: _textStyle(screenWidth)),
                SizedBox(height: 8),
                Text(tr('about_developers_email'), style: _textStyle(screenWidth)),
                SizedBox(height: 8),
                GestureDetector(
                  onTap: () => _launchUrl('https://fpf-it-services.vercel.app/'),
                  child: Text(
                    tr('about_developers_website'),
                    style: _textStyle(screenWidth, link: true),
                  ),
                ),
              ],
            ),
          ),

          _buildSection(
            icon: FontAwesomeIcons.shieldHalved,
            title: tr('about_privacy_policy_title'),
            content: GestureDetector(
              onTap: () => _launchUrl('https://example.com/privacy-policy'),
              child: Text(tr('about_privacy_policy_text'), style: _textStyle(screenWidth, link: true)),
            ),
          ),

          _buildSection(
            icon: FontAwesomeIcons.scaleBalanced,
            title: tr('about_legal_notices_title'),
            content: GestureDetector(
              onTap: () => _launchUrl('https://example.com/legal-notices'),
              child: Text(tr('about_legal_notices_text'), style: _textStyle(screenWidth, link: true)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection({required IconData icon, required String title, required Widget content}) {
    return Padding(
      padding: EdgeInsets.only(top: 16.0, bottom: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              FaIcon(icon, color: AppColors.forestGreen, size: 20),
              SizedBox(width: 8),
              Text(
                title,
                style: GoogleFonts.notoSans(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.earthBrown),
              ),
            ],
          ),

          SizedBox(height: 8),

          Padding(
            padding: EdgeInsets.only(left: 28.0),
            child: content,
          ),
        ],
      ),
    );
  }

  Widget _buildUserProfileSection(double screenWidth) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  FaIcon(FontAwesomeIcons.user, color: AppColors.forestGreen, size: 20),
                  SizedBox(width: 8),
                  Text(
                    tr('settings_user_profile_title'),
                    style: GoogleFonts.notoSans(
                      fontSize: screenWidth * 0.05,
                      fontWeight: FontWeight.bold,
                      color: AppColors.earthBrown,
                    ),
                  ),
                ],
              ),

              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: Colors.white,
                  backgroundColor: AppColors.forestGreen,
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: _showAddProfileDialog,
                child: Text(
                  tr('add_profile_button'),
                  style: GoogleFonts.notoSans(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),

          SizedBox(height: 12),

          /// Dropdown menu des profils
          _buildDeviceProfilesSection(),
        ],
      ),
    );
  }

  Widget _buildDeviceProfilesSection() {
    final screenWidth = MediaQuery.of(context).size.width;

    return ExpansionTile(
      initiallyExpanded: _profilesExpanded,
      onExpansionChanged: (expanded) {
        setState(() {
          _profilesExpanded = expanded;
        });
        if (expanded) {
          _loadDeviceProfiles();
        }
      },
      title: Text(
        tr('settings_device_profiles_title'),
        style: GoogleFonts.notoSans(
          fontWeight: FontWeight.bold,
          color: AppColors.earthBrown,
        ),
      ),
      iconColor: AppColors.earthBrown,       // couleur quand c’est ouvert
      collapsedIconColor: AppColors.earthBrown, // couleur quand c’est fermé
      children: _deviceProfiles.isEmpty
          ? [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  tr('settings_no_profiles'),
                  style: GoogleFonts.notoSans(color: AppColors.earthBrown),
                ),
              )
            ]
          : _deviceProfiles.map((profile) {
              final isActive = _activeProfileId == profile['user_id'];
              return ListTile(
                leading: FaIcon(
                  FontAwesomeIcons.user,
                  color: AppColors.forestGreen,
                  size: screenWidth * 0.06,
                ),
                title: Text(
                  "${profile['first_name']} ${profile['last_name']}",
                  style: GoogleFonts.notoSans(color: AppColors.earthBrown),
                ),
                trailing: isActive
                    ? FaIcon(
                        FontAwesomeIcons.check,
                        color: AppColors.forestGreen,
                        size: 16,
                      )
                    : null,
                onTap: () async {
                  final prefs = await SharedPreferences.getInstance();

                  // Sauvegarde du profil sélectionné
                  await prefs.setInt('user_id', profile['user_id']);
                  await prefs.setString('first_name', profile['first_name'] ?? '');
                  await prefs.setString('last_name', profile['last_name'] ?? '');
                  await prefs.setString('email', profile['email'] ?? '');

                  setState(() {
                    _userId = profile['user_id'];
                    _firstName = profile['first_name'] ?? '';
                    _lastName = profile['last_name'] ?? '';
                    _activeProfileId = profile['user_id'];
                    _firstNameController.text = _firstName;
                    _lastNameController.text = _lastName;
                  });

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        tr('profile_message_2'),
                        style: GoogleFonts.notoSans(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      backgroundColor: AppColors.lightGreen.withAlpha(180),
                      elevation: 5,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      margin: EdgeInsets.only(bottom: 30, left: 20, right: 20),
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
              );
            }).toList(),
    );
  }

  Widget _buildLanguageSelectionSection() {
    final currentLocale = context.locale.toString();

    return Padding(
      padding: EdgeInsets.only(top: 16.0, bottom: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              FaIcon(FontAwesomeIcons.language, color: AppColors.forestGreen, size: 20),
              SizedBox(width: 8),
              Text(
                tr('settings_language'),
                style: GoogleFonts.notoSans(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.earthBrown,
                ),
              ),
            ],
          ),

          SizedBox(height: 8),

          Padding(
            padding: EdgeInsets.only(left: 28.0),
            child: Column(
              children: [
                _buildLanguageOptionInline('🇫🇷 Français', Locale('fr'), currentLocale),
                _buildLanguageOptionInline('🇺🇸 English', Locale('en'), currentLocale),
                _buildLanguageOptionInline('🇧🇯 Fongbē', Locale('fr', 'FON'), currentLocale),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageOptionInline(String label, Locale locale, String currentLocale) {
    final isSelected = currentLocale == locale.toString();

    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      title: Text(
        label,
        style: GoogleFonts.notoSans(
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          color: isSelected ? AppColors.forestGreen : AppColors.earthBrown,
        ),
      ),
      trailing: isSelected
          ? FaIcon(FontAwesomeIcons.check, color: AppColors.forestGreen, size: 16)
          : null,
      onTap: () => _changeLanguage(label, locale),
    );
  }

  TextStyle _textStyle(double screenWidth, {bool link = false}) {
    return GoogleFonts.notoSans(
      fontSize: screenWidth * 0.04,
      color: link ? AppColors.forestGreen : AppColors.earthBrown,
      decoration: link ? TextDecoration.underline : TextDecoration.none,
    );
  }
}