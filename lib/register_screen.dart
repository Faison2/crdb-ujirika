// ignore_for_file: prefer_const_constructors
import 'package:egm/model/register_model.dart';
import 'package:egm/services/services.dart';
import 'package:egm/widgets/confirm_registration.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:loader_overlay/loader_overlay.dart';

class Register extends StatefulWidget {
  const Register({Key? key}) : super(key: key);

  @override
  _RegisterState createState() => _RegisterState();
}

class _RegisterState extends State<Register> with SingleTickerProviderStateMixin {
  // ── UJE Brand Colors ──
  static const Color ujeBlue = Color(0xFF1B5AA8);
  static const Color ujeGold = Color(0xFFC9A227);
  static const Color ujeDark = Color(0xFF1A1A2E);

  final GlobalKey<FormState> registrationKey = GlobalKey<FormState>();
  final GlobalKey<FormState> registrationKey2 = GlobalKey<FormState>();
  late TextEditingController cdsNumberController;
  late TextEditingController tinNumberController;
  late TextEditingController bankController;
  late TextEditingController accountNumberController;
  late TextEditingController mobileNumberController;

  // Non-shareholder controllers
  late TextEditingController nhNameController;
  late TextEditingController nhEmailController;
  late TextEditingController nhIdController;

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  bool hasSearched = false;
  bool isShown = true;

  // New: whether registering as shareholder or not
  bool isShareholder = true;

  @override
  void initState() {
    super.initState();
    cdsNumberController = TextEditingController();
    bankController = TextEditingController();
    accountNumberController = TextEditingController();
    tinNumberController = TextEditingController();
    mobileNumberController = TextEditingController();

    // non-shareholder controllers
    nhNameController = TextEditingController();
    nhEmailController = TextEditingController();
    nhIdController = TextEditingController();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    cdsNumberController.dispose();
    tinNumberController.dispose();
    bankController.dispose();
    accountNumberController.dispose();
    mobileNumberController.dispose();
    nhNameController.dispose();
    nhEmailController.dispose();
    nhIdController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _onSearch() {
    if (registrationKey.currentState!.validate()) {
      context.loaderOverlay.show();
      setState(() => hasSearched = true);
      _animationController.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final contentWidth = screenWidth > 600 ? 560.0 : double.infinity;
    final isTablet = screenWidth > 600;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: ujeBlue,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "UJE EGM",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
            letterSpacing: 2.0,
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: contentWidth),
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: isTablet ? 40.0 : 24.0,
                vertical: 24.0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // ── Logo Card ──
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.07),
                          blurRadius: 20,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Image.asset(
                      'assets/images/logo.PNG',
                      height: isTablet ? 140 : 100,
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ── Company name + tagline ──
                  const Text(
                    "Ushirika Joint Enterprises",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: ujeBlue,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    "Together for Sustainable Opportunities",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                      color: ujeGold,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ── Page Title ──
                  Text(
                    isShareholder ? "Shareholder Registration" : "Non-Shareholder Registration",
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: ujeDark,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    isShareholder ? "Enter your CDS number to get started" : "Fill the details to register as a non-shareholder",
                    style: const TextStyle(fontSize: 14, color: Colors.grey),
                  ),

                  const SizedBox(height: 12),

                  // Toggle
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ChoiceChip(
                        label: const Text('Shareholder'),
                        selected: isShareholder,
                        onSelected: (v) => setState(() => isShareholder = true),
                      ),
                      const SizedBox(width: 12),
                      ChoiceChip(
                        label: const Text('Non-Shareholder'),
                        selected: !isShareholder,
                        onSelected: (v) => setState(() => isShareholder = false),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // If shareholder show existing flow
                  if (isShareholder) ...[
                    const SizedBox(height: 16),

                    // ── Step 1: CDS Search Card ──
                    _sectionCard(
                      title: "Step 1 — Find Your Account",
                      icon: Icons.search_rounded,
                      child: Column(
                        children: [
                          Form(
                            key: registrationKey,
                            child: _styledField(
                              controller: cdsNumberController,
                              label: "CDS Number",
                              hint: "e.g. 1234567890",
                              icon: Icons.badge_outlined,
                              validator: (val) => (val == null || val.isEmpty)
                                  ? "Please enter a CDS Number"
                                  : null,
                            ),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton.icon(
                              onPressed: _onSearch,
                              icon: const Icon(Icons.search, color: Colors.white),
                              label: const Text(
                                "SEARCH",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.4,
                                  color: Colors.white,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: ujeBlue,
                                elevation: 3,
                                shadowColor: ujeBlue.withValues(alpha: 0.4),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // ── Search Result Name ──
                    if (hasSearched) ...[
                      const SizedBox(height: 16),
                      FutureBuilder(
                        future: confirmName(context, cdsNumberController.text),
                        builder: (context, AsyncSnapshot<String> snapshot) {
                          if (snapshot.connectionState == ConnectionState.done &&
                              snapshot.data != null) {
                            return Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 14),
                              decoration: BoxDecoration(
                                color: ujeBlue.withValues(alpha: 0.08),
                                border: Border.all(color: ujeBlue),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.check_circle, color: ujeBlue),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      snapshot.data!,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: ujeDark,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }
                          return const SizedBox();
                        },
                      ),
                    ],

                    // ── Step 2: Registration Details ──
                    if (hasSearched) ...[
                      const SizedBox(height: 16),
                      FadeTransition(
                        opacity: _fadeAnimation,
                        child: _sectionCard(
                          title: "Step 2 — Complete Your Details",
                          icon: Icons.edit_note_rounded,
                          child: Form(
                            key: registrationKey2,
                            child: Column(
                              children: [
                                _styledField(
                                  controller: tinNumberController,
                                  label: "TIN Number",
                                  hint: "Enter your TIN",
                                  icon: Icons.numbers_outlined,
                                  validator: (val) =>
                                      (val == null || val.isEmpty)
                                          ? "Please enter a TIN Number"
                                          : null,
                                ),
                                const SizedBox(height: 14),

                                isTablet
                                    ? Row(
                                  children: [
                                    Expanded(
                                      child: _styledField(
                                        controller: bankController,
                                        label: "Bank",
                                        hint: "e.g. CRDB",
                                        icon: Icons.account_balance_outlined,
                                        validator: (val) =>
                                            (val == null || val.isEmpty)
                                                ? "Required"
                                                : null,
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: _styledField(
                                        controller: accountNumberController,
                                        label: "Account Number",
                                        hint: "Enter account no.",
                                        icon: Icons.credit_card_outlined,
                                        validator: (val) =>
                                            (val == null || val.isEmpty)
                                                ? "Required"
                                                : null,
                                      ),
                                    ),
                                  ],
                                )
                                    : Column(
                                  children: [
                                    _styledField(
                                      controller: bankController,
                                      label: "Bank",
                                      hint: "e.g. CRDB",
                                      icon: Icons.account_balance_outlined,
                                      validator: (val) =>
                                          (val == null || val.isEmpty)
                                              ? "Please enter a Bank"
                                              : null,
                                    ),
                                    const SizedBox(height: 14),
                                    _styledField(
                                      controller: accountNumberController,
                                      label: "Account Number",
                                      hint: "Enter account no.",
                                      icon: Icons.credit_card_outlined,
                                      validator: (val) =>
                                          (val == null || val.isEmpty)
                                              ? "Please enter an Account Number"
                                              : null,
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 14),
                                _styledField(
                                  controller: mobileNumberController,
                                  label: "Mobile Number",
                                  hint: "e.g. 0712 345 678",
                                  icon: Icons.phone_android_outlined,
                                  keyboardType: TextInputType.phone,
                                  validator: (val) =>
                                      (val == null || val.isEmpty)
                                          ? "Please enter a Mobile Number"
                                          : null,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 24),

                    // ── Register Button ──
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton.icon(
                        onPressed: isShown
                            ? () {
                          RegisterModel model = RegisterModel(
                            shareholderNumber: cdsNumberController.text,
                            mobileNumber: mobileNumberController.text,
                            tin: tinNumberController.text,
                            bank: bankController.text,
                            accountNumber: accountNumberController.text,
                          );
                          showMyDialog(context, model);
                        }
                            : null,
                        icon: const Icon(Icons.how_to_reg_rounded,
                            color: Colors.white),
                        label: const Text(
                          "REGISTER",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.5,
                            color: Colors.white,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: ujeGold,
                          disabledBackgroundColor: Colors.grey.shade300,
                          elevation: 4,
                          shadowColor: ujeGold.withValues(alpha: 0.4),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 32),
                  ] else ...[
                    // Non-shareholder flow
                    const SizedBox(height: 16),
                    _sectionCard(
                      title: "Non-Shareholder Details",
                      icon: Icons.person_add_alt_1_rounded,
                      child: Form(
                        key: registrationKey2,
                        child: Column(
                          children: [
                            _styledField(
                              controller: nhNameController,
                              label: "Full Name",
                              hint: "Enter your full name",
                              icon: Icons.person_outline,
                              validator: (val) => (val == null || val.isEmpty) ? "Please enter your name" : null,
                            ),
                            const SizedBox(height: 12),
                            _styledField(
                              controller: nhEmailController,
                              label: "Email",
                              hint: "you@example.com",
                              icon: Icons.email_outlined,
                              keyboardType: TextInputType.emailAddress,
                              validator: (val) => (val == null || val.isEmpty) ? "Please enter your email" : null,
                            ),
                            const SizedBox(height: 12),
                            _styledField(
                              controller: nhIdController,
                              label: "ID / Passport No.",
                              hint: "Enter ID or passport number",
                              icon: Icons.badge_outlined,
                              validator: (val) => (val == null || val.isEmpty) ? "Please enter an ID number" : null,
                            ),
                            const SizedBox(height: 12),
                            _styledField(
                              controller: mobileNumberController,
                              label: "Mobile Number",
                              hint: "e.g. 0712 345 678",
                              icon: Icons.phone_android_outlined,
                              keyboardType: TextInputType.phone,
                              validator: (val) => (val == null || val.isEmpty) ? "Please enter a Mobile Number" : null,
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          if (registrationKey2.currentState?.validate() ?? false) {
                            // assemble payload for non-shareholder
                            final data = {
                              'FullName': nhNameController.text.trim(),
                              'Email': nhEmailController.text.trim(),
                              'IDNumber': nhIdController.text.trim(),
                              'MobileNumber': mobileNumberController.text.trim(),
                            };
                            context.loaderOverlay.show();
                            await registerNonShareholder(context, data);
                          }
                        },
                        icon: const Icon(Icons.person_add, color: Colors.white),
                        label: const Text(
                          "REGISTER NON-SHAREHOLDER",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.0,
                            color: Colors.white,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: ujeBlue,
                          elevation: 4,
                          shadowColor: ujeBlue.withValues(alpha: 0.4),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 32),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Reusable section card ──
  Widget _sectionCard({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: ujeBlue.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: ujeBlue),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: ujeDark),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  // ── Reusable styled text field ──
  Widget _styledField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: ujeBlue),
        filled: true,
        fillColor: const Color(0xFFF9FAFB),
        labelStyle: const TextStyle(color: Colors.grey),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: ujeBlue, width: 2),
        ),
      ),
    );
  }

}
