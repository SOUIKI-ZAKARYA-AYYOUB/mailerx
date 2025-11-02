// ignore_for_file: must_be_immutable

import 'package:flutter/material.dart';
import 'package:mailerx/screens/auth_page.dart';
import 'package:mailerx/utils/json_loader.dart';

class LandingPage extends StatefulWidget {
  final int index;
  const LandingPage({super.key, this.index = 0});

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> {
  late int _currentPage;
  late PageController _pageController;
  List<Map<String, String>> _pages = [];

  @override
  void initState() {
    super.initState();
    _currentPage = widget.index;
    _pageController = PageController(initialPage: _currentPage);
    _loadLandingPageData();
  }

  // Load JSON data using utils/json_loader.dart
  Future<void> _loadLandingPageData() async {
    final List<dynamic> data = await loadJsonFile(
      'assets/data/landing_pages.json',
    );

    setState(() {
      _pages = data.map((item) {
        return {
          'title': item['title'] as String,
          'image': item['image'] as String,
          'description': item['description'] as String,
        };
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E2A36),
      body: SafeArea(
        child: _pages.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const SizedBox(height: 20),
                  Expanded(child: _buildPageView()),
                  _buildBottomControls(context),
                ],
              ),
      ),
    );
  }

  //Build PageView
  Widget _buildPageView() {
    return PageView.builder(
      controller: _pageController,
      onPageChanged: (page) => setState(() => _currentPage = page),
      itemCount: _pages.length,
      itemBuilder: (context, index) => _buildPageContent(_pages[_currentPage]),
    );
  }

  //Build content for each page
  Widget _buildPageContent(Map<String, String> page) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(page['image']!, height: 300),
          const SizedBox(height: 40),
          Text(
            page['title']!,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            page['description']!,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              color: Colors.white70,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  //Build bottom controls
  Widget _buildBottomControls(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        children: [
          _buildDots(),
          const SizedBox(height: 20),
          _buildNextButton(context),
        ],
      ),
    );
  }

  //Build page indicator dots
  Widget _buildDots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        _pages.length,
        (index) => Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _currentPage == index
                ? const Color(0xFF4BC8FB)
                : Colors.white,
          ),
        ),
      ),
    );
  }

  // Build "Next" button
  Widget _buildNextButton(BuildContext context) {
    return SizedBox(
      width: 250,
      height: 60,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF4BC8FB),
          foregroundColor: Colors.black,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 26),
        ),
        onPressed: () {
          if (_currentPage < _pages.length - 1) {
            _pageController.nextPage(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
            );
          } else {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const AuthPage()),
            );
          }
        },
        child: Text(_currentPage == _pages.length - 1 ? "Get Started" : "Next"),
      ),
    );
  }
}
