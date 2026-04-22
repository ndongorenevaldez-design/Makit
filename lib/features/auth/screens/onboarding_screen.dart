import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart'; // Import for SharedPreferences
import 'package:go_router/go_router.dart'; // Import for navigation

class OnboardingScreen extends StatefulWidget {
  static const routeName = '/onboarding';

  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _currentIndex = 0;

  // Your onboarding pages data, images, titles, and descriptions
  final List<Map<String, String>> onboardingPages = [
    {
      "image": "assets/images/slide1.jpg",
      "title": "Welcome to Makit",
      "desc":
          "Invest in agriculture, support local farmers, and grow your wealth sustainably.",
    },
    {
      "image": "assets/images/slide2.jpg",
      "title": "Shop for fresh produce",
      "desc":
          "Browse our marketplace for the freshest produce from local farmers. Add items to your cart and checkout with ease.",
    },
    {
      "image": "assets/images/slide3.jpg",
      "title": "Invest in Agriculture",
      "desc":
          "Invest in farms and earn returns on your investment. Track your portfolio and see your investments grow.",
    },
    {
      "image": "assets/images/slide4.jpg",
      "title": "We're here to support farmers",
      "desc":
          "We provide farmers with the resources they need to succeed, from financing to market access.",
    },
    {
      "image": "assets/images/slide5.jpg",
      "title": "Security and Transparency",
      "desc":
          "We ensure the highest standards of security and transparency through KYC verification, certifications, and secure payment methods.",
    },
  ];

  @override
  Widget build(BuildContext context) {
    final isLastPage = _currentIndex == onboardingPages.length - 1;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: onboardingPages.length,
                onPageChanged: (idx) => setState(() => _currentIndex = idx),
                itemBuilder: (context, idx) {
                  final page = onboardingPages[idx];
                  return SingleChildScrollView(
                    child: Column(
                      children: [
                        SizedBox(
                          height: 260,
                          width: double.infinity,
                          child: Image.asset(page["image"]!, fit: BoxFit.cover),
                        ),
                        const SizedBox(height: 32),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: Column(
                            children: [
                              Text(
                                page["title"]!,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                              ),
                              const SizedBox(height: 18),
                              Text(
                                page["desc"]!,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 32),
                        if (idx == 2) ...[
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "Investment Returns",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: const [
                                    Text(
                                      "+15%",
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 24,
                                        color: Color(0xFF2E7D32),
                                      ),
                                    ),
                                    SizedBox(width: 10),
                                    Text(
                                      "Last 12 Months ",
                                      style: TextStyle(
                                        fontSize: 15,
                                        color: Colors.black87,
                                      ),
                                    ),
                                    Text(
                                      "+15%",
                                      style: TextStyle(
                                        fontSize: 15,
                                        color: Color(0xFF2E7D32),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                SizedBox(
                                  height: 62,
                                  width: double.infinity,
                                  child: CustomPaint(
                                    painter: _InvestmentChartPainter(),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: List.generate(12, (i) {
                                    return Text(
                                      [
                                        "Jan",
                                        "Feb",
                                        "Mar",
                                        "Apr",
                                        "May",
                                        "Jun",
                                        "Jul",
                                        "Aug",
                                        "Sep",
                                        "Oct",
                                        "Nov",
                                        "Dec",
                                      ][i],
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF2E7D32),
                                      ),
                                    );
                                  }),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                onboardingPages.length,
                (idx) => AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 5),
                  width: _currentIndex == idx ? 16 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: _currentIndex == idx
                        ? const Color(0xFF2E7D32)
                        : Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF57DD4A),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 18),
                  ),
                  onPressed: () async {
                    if (isLastPage) {
                      // On last page, mark onboarding complete in prefs and navigate to login screen
                      final prefs = await SharedPreferences.getInstance();
                      await prefs.setBool('hasOnboarded', true);
                      if (!mounted) return;
                      // ignore: use_build_context_synchronously
                      context.go('/login');
                    } else {
                      // Otherwise, move to next onboarding page
                      _controller.nextPage(
                        duration: const Duration(milliseconds: 350),
                        curve: Curves.ease,
                      );
                    }
                  },
                  child: Text(
                    isLastPage ? "Get Started" : "Next",
                    style: const TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.w600,
                      fontSize: 18,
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

class _InvestmentChartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path();
    final paint = Paint()
      ..color = const Color(0xFF388E3C)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    final points = [
      Offset(0, size.height * 0.6),
      Offset(size.width * 0.12, size.height * 0.5),
      Offset(size.width * 0.25, size.height * 0.75),
      Offset(size.width * 0.38, size.height * 0.3),
      Offset(size.width * 0.5, size.height * 0.7),
      Offset(size.width * 0.62, size.height * 0.35),
      Offset(size.width * 0.75, size.height * 0.65),
      Offset(size.width * 0.88, size.height * 0.4),
      Offset(size.width, size.height * 0.6),
    ];

    path.moveTo(points[0].dx, points[0].dy);
    for (var point in points) {
      path.lineTo(point.dx, point.dy);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
