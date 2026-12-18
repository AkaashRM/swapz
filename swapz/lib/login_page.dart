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
    final double width = media.width > 430 ? 430 : media.width;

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
                        const SizedBox(height: 8),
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
                        const SizedBox(height: 22),
                        OptionButton(
                          leading: Image.asset('assets/google.png', width: 30),
                          text: 'Continue with Google',
                          onTap: () => _goHome(context),
                        ),
                        OptionButton(
                          leading: Image.asset('assets/facebook.png', width: 30),
                          text: 'Continue with Facebook',
                          onTap: () => _goHome(context),
                        ),
                        OptionButton(
                          leading: const Icon(Icons.smartphone_outlined,
                              color: kPurple, size: 30),
                          text: 'Continue with Phone Number',
                          onTap: () => _goHome(context),
                        ),
                        OptionButton(
                          leading: const Icon(Icons.mail_outline,
                              color: kPurple, size: 30),
                          text: 'Continue with Email',
                          onTap: () => _openSignIn(context),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: const [
                            Expanded(child: Divider(color: Color(0xFFB8B3C9))),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 14),
                              child: Text('or',
                                  style: TextStyle(
                                      fontSize: 16, color: Color(0xFF444444))),
                            ),
                            Expanded(child: Divider(color: Color(0xFFB8B3C9))),
                          ],
                        ),
                        const SizedBox(height: 16),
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
                                Icon(Icons.person, color: Colors.white, size: 28),
                                SizedBox(width: 12),
                                Text('Sign In',
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 20,
                                        fontWeight: FontWeight.w600)),
                                SizedBox(width: 12),
                                Icon(Icons.arrow_forward,
                                    color: Colors.white, size: 24),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        // Create Account
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const SignUpPage()),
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
                                Icon(Icons.edit_square, color: kGreen, size: 26),
                                SizedBox(width: 12),
                                Text('Create Account (Sign Up)',
                                    style: TextStyle(
                                        color: kGreen,
                                        fontSize: 19,
                                        fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        GestureDetector(
                          onTap: () => _goHome(context),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text('Skip for now',
                                  style: TextStyle(
                                      color: kPurple,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600)),
                              SizedBox(width: 6),
                              Icon(Icons.arrow_forward,
                                  color: kPurple, size: 20),
                            ],
                          ),
                        ),
                        const SizedBox(height: 70),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// White pill button used for Google / Facebook / Phone / Email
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
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        height: 58,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: const Color(0xFFEFEDF5)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x1A000000),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            SizedBox(width: 34, child: Center(child: leading)),
            Expanded(
              child: Center(
                child: Text(
                  text,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1A1A2E),
                  ),
                ),
              ),
            ),
            const Icon(Icons.chevron_right, size: 30, color: Color(0xFF1A1A2E)),
          ],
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

    Path p(void Function(Path path, double Function(double) x, double Function(double) y) build) {
      final path = Path();
      build(path, (v) => v * w, (v) => v * h);
      return path;
    }

    Paint paint(Color c) => Paint()..color = c;

    // ---- Top-left ----
    canvas.drawPath(
      p((path, x, y) {
        path.moveTo(x(0), y(0));
        path.lineTo(x(345), y(0));
        path.cubicTo(x(340), y(80), x(260), y(120), x(170), y(150));
        path.cubicTo(x(100), y(172), x(40), y(230), x(0), y(300));
        path.close();
      }),
      paint(kLime),
    );
    canvas.drawPath(
      p((path, x, y) {
        path.moveTo(x(0), y(0));
        path.lineTo(x(200), y(0));
        path.cubicTo(x(215), y(60), x(165), y(115), x(95), y(172));
        path.cubicTo(x(55), y(205), x(20), y(235), x(0), y(255));
        path.close();
      }),
      paint(kPurple),
    );
    canvas.drawPath(
      p((path, x, y) {
        path.moveTo(x(0), y(250));
        path.cubicTo(x(40), y(215), x(70), y(190), x(95), y(172));
        path.cubicTo(x(75), y(235), x(40), y(295), x(0), y(330));
        path.close();
      }),
      paint(kOrange),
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
