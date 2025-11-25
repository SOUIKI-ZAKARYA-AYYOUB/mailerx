import 'package:flutter/material.dart';
import 'package:mailerx/screens/auth_page.dart';
import 'package:mailerx/widgets/header_widget.dart';
import 'package:mailerx/services/auth_service.dart';
import 'package:mailerx/services/backend_service.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

class ProfilePage extends StatefulWidget {
  final String username;
  final String email;
  final String imgPath;

  const ProfilePage({
    super.key,
    required this.username,
    required this.email,
    this.imgPath = "assets/images/profile.png",
  });

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _loadingProfile = true;
  String? _error;
  Map<String, dynamic>? _profile;
  List<dynamic> _plans = [];

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _loadProfile() async {
    final auth = context.read<AuthService>();
    final token = auth.backendToken;
    if (token == null || token.isEmpty) {
      setState(() {
        _loadingProfile = false;
        _error = 'Not connected to backend';
      });
      return;
    }
    try {
      final profile = await BackendService.instance.fetchProfile(token);
      final plans = await BackendService.instance.fetchSubscriptions(token);
      setState(() {
        _profile = profile;
        _plans = plans;
        _loadingProfile = false;
      });
    } catch (e) {
      setState(() {
        _loadingProfile = false;
        _error = 'Failed to load profile: $e';
      });
    }
  }

  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cannot open link')),
      );
    }
  }

  void _showPlansSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) {
        if (_plans.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Text('No plans available right now.'),
          );
        }
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.grey[400],
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const Text(
                'Choose a subscription',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              const SizedBox(height: 12),
              ..._plans.map((plan) {
                final name = (plan['name'] ?? '').toString();
                final limit = plan['monthlyLimit']?.toString() ?? '';
                final upgradeUrl = (plan['upgradeUrl'] ?? '').toString();
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  child: ListTile(
                    title: Text(
                      name.toUpperCase(),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text('AI limit: $limit / month'),
                    trailing: ElevatedButton(
                      onPressed: upgradeUrl.isEmpty ? null : () => _openUrl(upgradeUrl),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1E2A36),
                      ),
                      child: const Text('Subscribe'),
                    ),
                  ),
                );
              }),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      body: SafeArea(
        child: Column(
          children: [
            buildHeader(context: context, showBackArrow: true),

            Expanded(
              child: _loadingProfile
                  ? const Center(child: CircularProgressIndicator())
                  : ListView(
                      padding: const EdgeInsets.all(24),
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            CircleAvatar(
                              radius: 45,
                              backgroundImage: widget.imgPath.startsWith('http')
                                  ? NetworkImage(widget.imgPath)
                                  : AssetImage(widget.imgPath),
                              backgroundColor: Colors.grey[200],
                            ),
                            const SizedBox(width: 20),

                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.username,
                                    style: const TextStyle(
                                      fontSize: 26,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF1E2A36),
                                    ),
                                    maxLines: 3,
                                    softWrap: true,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    widget.email,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      color: Colors.grey,
                                    ),
                                    softWrap: true,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),
                        if (_error != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Text(
                              _error!,
                              style: const TextStyle(color: Colors.redAccent),
                            ),
                          ),
                        if (_profile != null) ...[
                          Card(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Subscription',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Plan: ${_profile!['subscriptionTier'] ?? 'free'}',
                                    style: const TextStyle(fontSize: 16),
                                  ),
                                  const SizedBox(height: 12),
                                  LinearProgressIndicator(
                                    value: (_profile!['usageLimit'] ?? 1) == 0
                                        ? 0
                                        : (_profile!['usageCount'] ?? 0) /
                                            (_profile!['usageLimit'] ?? 1),
                                    backgroundColor: Colors.grey[200],
                                    color: const Color(0xFF1E2A36),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'AI usage: ${_profile!['usageCount'] ?? 0} / ${_profile!['usageLimit'] ?? 0}',
                                    style: const TextStyle(fontSize: 14),
                                  ),
                                  const SizedBox(height: 12),
                                  SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton(
                                      onPressed: _plans.isEmpty ? null : _showPlansSheet,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(0xFF1E2A36),
                                      ),
                                      child: const Text('Upgrade'),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
            ),

            Padding(
              padding: const EdgeInsets.all(16.0),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    await context.read<AuthService>().signOut();
                    if (!mounted) return;
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (context) => const AuthPage()),
                      (route) => false,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1E2A36),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.logout, color: Colors.white, size: 32),
                  label: const Text(
                    "Logout",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
