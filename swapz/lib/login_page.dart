import 'package:flutter/material.dart';

import 'signup_page.dart';
import 'home_page.dart';
import 'sign_in_page.dart';

const kPurple = Color(0xFF5B0EA6);
const kDarkPurple = Color(0xFF4F0099);
const kOrange = Color(0xFFFF8A00);
const kLime = Color(0xFFB5E01F);
const kGreen = Color(0xFF7CB518);
const kGrey = Color(0xFF6B6B7B);

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  // Opens the Home page (temporary: real login with Firebase comes later)
  void _goHome(BuildContext context) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const HomePage()),
    );
  }

  void _openSignIn(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SignInPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context).size;
    final double contentWidth = media.width > 430 ? 430 : media.width;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: SizedBox(
          width: width,
          height: media.height,
          child: Container(
            color: Colors.white,
            child: Stack(
              children: [
                // Curvy background shapes
                Positioned.fill(
                  child: CustomPaint(painter: BlobPainter()),
                ),
                // Page content
                SafeArea(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    child: Column(
                      children: [
                        const SizedBox(height: 28),
                        Image.asset(
                          'assets/logo.png',
                          width: width * 0.62,
                        ),
                        const SizedBox(height: 18),
                        RichText(
                          text: const TextSpan(
      body: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: IgnorePointer(child: CustomPaint(painter: BlobPainter())),
          ),
          Center(
            child: SizedBox(
              width: contentWidth,
              height: media.height,
              child: SafeArea(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final isCompact = constraints.maxHeight < 740;
                    final isVeryCompact = constraints.maxHeight < 560;
                    final maxLogoWidth =
                        constraints.maxHeight *
                        (isVeryCompact
                            ? 0.2
                            : isCompact
                            ? 0.32
                            : 0.38);
                    final preferredLogoWidth = contentWidth * 0.72;
                    final logoWidth = preferredLogoWidth < maxLogoWidth
                        ? preferredLogoWidth
                        : maxLogoWidth;

                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 22),
                      child: Column(
                        children: [
                          SizedBox(
                            height: isVeryCompact
                                ? 8
                                : isCompact
                                ? 12
                                : 28,
                          ),
                          Image.asset('assets/logo.png', width: logoWidth),
                          SizedBox(
                            height: isVeryCompact
                                ? 6
                                : isCompact
                                ? 8
                                : 18,
                          ),
                          RichText(
                            text: const TextSpan(
                              style: TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.w800,
                                color: kPurple,
                              ),
                              children: [
                                TextSpan(text: 'Welcome to '),
                                TextSpan(
                                  text: 'Swapz!',
                                  style: TextStyle(color: kOrange),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            height: isVeryCompact
                                ? 4
                                : isCompact
                                ? 6
                                : 8,
                          ),
                          const Text(
                            'Your local marketplace\nfor pre-loved products',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 18,
                              height: 1.3,
                              fontWeight: FontWeight.w500,
                              color: kGrey,
                            ),
                          ),
                          SizedBox(
                            height: isVeryCompact
                                ? 8
                                : isCompact
                                ? 12
                                : 22,
                          ),
                          const Text(
                            'Continue with',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 14, color: kGrey),
                          ),
                          SizedBox(
                            height: isVeryCompact
                                ? 6
                                : isCompact
                                ? 8
                                : 10,
                          ),
                          ProviderOptionsRow(
                            options: [
                              OptionButton(
                                leading: Image.asset(
                                  'assets/google.png',
                                  width: 30,
                                  height: 30,
                                ),
                                text: 'Continue with Google',
                                onTap: () => _goHome(context),
                              ),
                              OptionButton(
                                leading: Image.asset(
                                  'assets/facebook.png',
                                  width: 30,
                                  height: 30,
                                ),
                                text: 'Continue with Facebook',
                                onTap: () => _goHome(context),
                              ),
                              OptionButton(
                                leading: const Icon(
                                  Icons.smartphone_outlined,
                                  color: kPurple,
                                  size: 30,
                                ),
                                text: 'Continue with Phone Number',
                                onTap: () => _goHome(context),
                              ),
                              OptionButton(
                                leading: const Icon(
                                  Icons.mail_outline,
                                  color: kPurple,
                                  size: 30,
                                ),
                                text: 'Continue with Email',
                                onTap: () => _openSignIn(context),
                              ),
                            ],
                          ),
                          SizedBox(
                            height: isVeryCompact
                                ? 8
                                : isCompact
                                ? 12
                                : 20,
                          ),
                          Row(
                            children: const [
                              Expanded(
                                child: Divider(color: Color(0xFFB8B3C9)),
                              ),
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 14),
                                child: Text(
                                  'or',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Color(0xFF444444),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Divider(color: Color(0xFFB8B3C9)),
                              ),
                            ],
                          ),
                          SizedBox(
                            height: isVeryCompact
                                ? 8
                                : isCompact
                                ? 10
                                : 16,
                          ),
                          // Sign In
                          GestureDetector(
                            onTap: () => _openSignIn(context),
                            child: Container(
                              width: double.infinity,
                              height: 56,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [kPurple, kDarkPurple],
                                ),
                                borderRadius: BorderRadius.circular(30),
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.person,
                                    color: Colors.white,
                                    size: 28,
                                  ),
                                  SizedBox(width: 12),
                                  Text(
                                    'Sign In',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  SizedBox(width: 12),
                                  Icon(
                                    Icons.arrow_forward,
                                    color: Colors.white,
                                    size: 24,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(
                            height: isVeryCompact
                                ? 8
                                : isCompact
                                ? 10
                                : 14,
                          ),
                          // Create Account
                          GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const SignUpPage(),
                                ),
                              );
                            },
                            child: Container(
                              width: double.infinity,
                              height: 56,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                border: Border.all(color: kGreen, width: 2),
                                borderRadius: BorderRadius.circular(30),
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.edit_square,
                                    color: kGreen,
                                    size: 26,
                                  ),
                                  SizedBox(width: 12),
                                  Text(
                                    'Create Account (Sign Up)',
                                    style: TextStyle(
                                      color: kGreen,
                                      fontSize: 19,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(
                            height: isVeryCompact
                                ? 10
                                : isCompact
                                ? 12
                                : 18,
                          ),
                          GestureDetector(
                            onTap: () => _goHome(context),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Skip for now',
                                  style: TextStyle(
                                    color: kPurple,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                SizedBox(width: 6),
                                Icon(
                                  Icons.arrow_forward,
                                  color: kPurple,
                                  size: 20,
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            height: isVeryCompact
                                ? 0
                                : isCompact
                                ? 8
                                : 70,
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ProviderOptionsRow extends StatelessWidget {
  const ProviderOptionsRow({super.key, required this.options});

  final List<Widget> options;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 4 * 56) {
          return Wrap(
            alignment: WrapAlignment.center,
            spacing: 12,
            runSpacing: 12,
            children: options,
          );
        }
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: options,
        );
      },
    );
  }
}

// Compact icon button used for Google / Facebook / Phone / Email.
class OptionButton extends StatelessWidget {
  final Widget leading;
  final String text;
  final VoidCallback onTap;

  const OptionButton({
    super.key,
    required this.leading,
    required this.text,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.all(Radius.circular(18));
    return Semantics(
      label: text,
      button: true,
      child: Tooltip(
        message: text,
        child: SizedBox(
          width: 56,
          height: 56,
          child: Material(
            color: Colors.white,
            elevation: 3,
            shadowColor: const Color(0x1A000000),
            shape: RoundedRectangleBorder(
              borderRadius: radius,
              side: const BorderSide(color: Color(0xFFEFEDF5)),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              borderRadius: radius,
              child: Center(
                child: SizedBox(width: 30, height: 30, child: leading),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Draws the purple / lime / orange blobs in the corners
class BlobPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width / 841;
    final double h = size.height / 1870;

    Path p(
      void Function(
        Path path,
        double Function(double) x,
        double Function(double) y,
      )
      build,
    ) {
      final path = Path();
      build(path, (v) => v * w, (v) => v * h);
      return path;
    }

    Paint paint(Color c) => Paint()..color = c;

    // ---- Top-left ----
    canvas.drawPath(
      p((path, x, y) {
        path.moveTo(x(-40), y(250));
        path.cubicTo(x(8), y(215), x(48), y(192), x(95), y(172));
        path.cubicTo(x(75), y(235), x(40), y(295), x(-40), y(355));
        path.close();
      }),
      paint(kOrange),
    );
    canvas.drawPath(
      p((path, x, y) {
        path.moveTo(x(-40), y(-30));
        path.lineTo(x(345), y(-30));
        path.cubicTo(x(345), y(55), x(300), y(102), x(235), y(132));
        path.cubicTo(x(160), y(166), x(80), y(185), x(28), y(235));
        path.cubicTo(x(22), y(245), x(18), y(255), x(16), y(266));
        path.quadraticBezierTo(x(9), y(280), x(24), y(275));
        path.cubicTo(x(62), y(240), x(98), y(214), x(145), y(192));
        path.cubicTo(x(212), y(163), x(280), y(140), x(325), y(107));
        path.cubicTo(x(355), y(80), x(365), y(35), x(365), y(-30));
        path.close();
      }),
      paint(kLime),
    );
    canvas.drawPath(
      p((path, x, y) {
        path.moveTo(x(-40), y(-30));
        path.lineTo(x(200), y(-30));
        path.cubicTo(x(215), y(60), x(165), y(115), x(95), y(155));
        path.cubicTo(x(45), y(185), x(10), y(220), x(-40), y(270));
        path.close();
      }),
      paint(kPurple),
    );

    // ---- Right side ----
    canvas.drawPath(
      p((path, x, y) {
        path.moveTo(x(841), y(490));
        path.cubicTo(x(790), y(520), x(760), y(580), x(775), y(640));
        path.cubicTo(x(790), y(680), x(820), y(695), x(841), y(695));
        path.close();
      }),
      paint(kOrange),
    );
    canvas.drawPath(
      p((path, x, y) {
        path.moveTo(x(841), y(590));
        path.cubicTo(x(820), y(600), x(815), y(630), x(825), y(652));
        path.cubicTo(x(830), y(665), x(835), y(672), x(841), y(675));
        path.close();
      }),
      paint(kLime),
    );

    // ---- Bottom-left ----
    canvas.drawPath(
      p((path, x, y) {
        path.moveTo(x(0), y(1700));
        path.cubicTo(x(150), y(1700), x(300), y(1790), x(445), y(1870));
        path.lineTo(x(0), y(1870));
        path.close();
      }),
      paint(kLime),
    );
    canvas.drawPath(
      p((path, x, y) {
        path.moveTo(x(0), y(1700));
        path.cubicTo(x(120), y(1710), x(220), y(1775), x(300), y(1870));
        path.lineTo(x(0), y(1870));
        path.close();
      }),
      paint(kPurple),
    );

    // ---- Bottom-right ----
    canvas.drawPath(
      p((path, x, y) {
        path.moveTo(x(841), y(1690));
        path.lineTo(x(841), y(1870));
        path.lineTo(x(600), y(1870));
        path.cubicTo(x(680), y(1800), x(760), y(1730), x(841), y(1690));
        path.close();
      }),
      paint(kOrange),
    );
    canvas.drawPath(
      p((path, x, y) {
        path.moveTo(x(841), y(1790));
        path.lineTo(x(841), y(1870));
        path.lineTo(x(690), y(1870));
        path.cubicTo(x(710), y(1820), x(770), y(1790), x(841), y(1790));
        path.close();
      }),
      paint(kPurple),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
