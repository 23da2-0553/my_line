import 'package:flutter/material.dart';
import '../widgets/custom_widgets.dart';

class PaymentMethodScreen extends StatefulWidget {
  const PaymentMethodScreen({super.key});

  @override
  State<PaymentMethodScreen> createState() => _PaymentMethodScreenState();
}

class _PaymentMethodScreenState extends State<PaymentMethodScreen> {
  String _selectedMethod = "card_1";

  final List<Map<String, String>> _savedCards = [
    {
      "id": "card_1",
      "type": "Visa",
      "number": "**** **** **** 1234",
      "expiry": "12/29",
      "name": "Moh Musni",
    }
  ];

  String _getCardBrand(String number) {
    String cleanNumber = number.replaceAll(' ', '');
    if (cleanNumber.startsWith('4')) {
      return 'Visa';
    } else if (cleanNumber.startsWith('5')) {
      return 'Mastercard';
    } else if (cleanNumber.startsWith('37') || cleanNumber.startsWith('34')) {
      return 'Amex';
    }
    return 'Card';
  }

  void _showAddCardBottomSheet() {
    final nameController = TextEditingController();
    final numberController = TextEditingController();
    final expiryController = TextEditingController();
    final cvvController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            String currentHolder = nameController.text;
            String currentNumber = numberController.text;
            String currentExpiry = expiryController.text;
            String cardBrand = _getCardBrand(currentNumber);

            return Padding(
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                top: 24,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Theme.of(context).dividerColor,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      "Add New Card",
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 20),

                    // Premium Card Live Preview
                    Container(
                      width: double.infinity,
                      height: 190,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        gradient: LinearGradient(
                          colors: Theme.of(context).brightness == Brightness.dark
                              ? [const Color(0xFF8E2DE2), const Color(0xFF4A00E0)]
                              : [const Color(0xFF2C3E50), const Color(0xFF000000)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.15),
                            blurRadius: 15,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                "MY.LINE",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                  letterSpacing: 2.0,
                                ),
                              ),
                              Text(
                                cardBrand.toUpperCase(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 18,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          Text(
                            currentNumber.isEmpty ? "•••• •••• •••• ••••" : currentNumber,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 2.0,
                            ),
                          ),
                          const Spacer(),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    "CARDHOLDER",
                                    style: TextStyle(color: Colors.white54, fontSize: 9, letterSpacing: 1.0),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    currentHolder.isEmpty ? "CARDHOLDER NAME" : currentHolder.toUpperCase(),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 1.0,
                                    ),
                                  ),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    "EXPIRES",
                                    style: TextStyle(color: Colors.white54, fontSize: 9, letterSpacing: 1.0),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    currentExpiry.isEmpty ? "MM/YY" : currentExpiry,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 1.0,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Card Fields Form
                    TextField(
                      controller: nameController,
                      textCapitalization: TextCapitalization.words,
                      onChanged: (val) => setSheetState(() {}),
                      decoration: InputDecoration(
                        labelText: "Cardholder Name",
                        prefixIcon: const Icon(Icons.person_outline_rounded),
                        filled: true,
                        fillColor: Theme.of(context).scaffoldBackgroundColor,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Theme.of(context).dividerColor)),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Theme.of(context).dividerColor)),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Theme.of(context).primaryColor)),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: numberController,
                      keyboardType: TextInputType.number,
                      maxLength: 19,
                      onChanged: (val) {
                        String clean = val.replaceAll(' ', '');
                        String formatted = '';
                        for (int i = 0; i < clean.length; i++) {
                          if (i > 0 && i % 4 == 0) {
                            formatted += ' ';
                          }
                          formatted += clean[i];
                        }
                        if (formatted != val) {
                          numberController.text = formatted;
                          numberController.selection = TextSelection.fromPosition(TextPosition(offset: formatted.length));
                        }
                        setSheetState(() {});
                      },
                      decoration: InputDecoration(
                        labelText: "Card Number",
                        prefixIcon: const Icon(Icons.credit_card_rounded),
                        counterText: "",
                        filled: true,
                        fillColor: Theme.of(context).scaffoldBackgroundColor,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Theme.of(context).dividerColor)),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Theme.of(context).dividerColor)),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Theme.of(context).primaryColor)),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: expiryController,
                            keyboardType: TextInputType.number,
                            maxLength: 5,
                            onChanged: (val) {
                              String clean = val.replaceAll('/', '');
                              String formatted = '';
                              for (int i = 0; i < clean.length; i++) {
                                if (i == 2) {
                                  formatted += '/';
                                }
                                formatted += clean[i];
                              }
                              if (formatted != val) {
                                expiryController.text = formatted;
                                expiryController.selection = TextSelection.fromPosition(TextPosition(offset: formatted.length));
                              }
                              setSheetState(() {});
                            },
                            decoration: InputDecoration(
                              labelText: "Expiry Date",
                              hintText: "MM/YY",
                              prefixIcon: const Icon(Icons.calendar_month_outlined),
                              counterText: "",
                              filled: true,
                              fillColor: Theme.of(context).scaffoldBackgroundColor,
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Theme.of(context).dividerColor)),
                              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Theme.of(context).dividerColor)),
                              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Theme.of(context).primaryColor)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: TextField(
                            controller: cvvController,
                            keyboardType: TextInputType.number,
                            obscureText: true,
                            maxLength: 4,
                            onChanged: (val) => setSheetState(() {}),
                            decoration: InputDecoration(
                              labelText: "CVV",
                              prefixIcon: const Icon(Icons.lock_outline_rounded),
                              counterText: "",
                              filled: true,
                              fillColor: Theme.of(context).scaffoldBackgroundColor,
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Theme.of(context).dividerColor)),
                              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Theme.of(context).dividerColor)),
                              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Theme.of(context).primaryColor)),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Save Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          if (nameController.text.trim().isEmpty ||
                              numberController.text.trim().isEmpty ||
                              expiryController.text.trim().isEmpty ||
                              cvvController.text.trim().isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: const Text("Please fill all card details!"),
                                backgroundColor: Theme.of(context).primaryColor,
                              ),
                            );
                            return;
                          }

                          final newCardId = "card_${DateTime.now().millisecondsSinceEpoch}";
                          final rawNum = numberController.text.trim();
                          final maskedNum = "**** **** **** ${rawNum.substring(rawNum.length - 4)}";

                          setState(() {
                            _savedCards.add({
                              "id": newCardId,
                              "type": cardBrand,
                              "number": maskedNum,
                              "expiry": expiryController.text.trim(),
                              "name": nameController.text.trim(),
                            });
                            _selectedMethod = newCardId;
                          });

                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text("Card saved successfully!"),
                              backgroundColor: Theme.of(context).primaryColor,
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(context).primaryColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        child: const Text("Save Card & Select", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: Theme.of(context).iconTheme.color, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Payment Method",
          style: TextStyle(color: Theme.of(context).textTheme.titleLarge?.color, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader(context, "Credit & Debit Card"),
            const SizedBox(height: 12),

            // Selectable Card List
            ..._savedCards.map((card) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _buildPaymentOptionRow(
                    id: card["id"]!,
                    icon: Icons.credit_card_rounded,
                    title: "${card["type"]} ${card["number"]}",
                    subtitle: "Expires ${card["expiry"]}",
                  ),
                )),

            // Add Card Option Trigger
            _buildAddCardTrigger(),

            const SizedBox(height: 32),
            _buildSectionHeader(context, "More Payment Options"),
            const SizedBox(height: 12),
            _buildPaymentOptionRow(
              id: "Paypal",
              icon: Icons.paypal_rounded,
              title: "Paypal",
            ),
            const SizedBox(height: 12),
            _buildPaymentOptionRow(
              id: "Apple Pay",
              icon: Icons.apple_rounded,
              title: "Apple Pay",
            ),
            const SizedBox(height: 12),
            _buildPaymentOptionRow(
              id: "Google Pay",
              icon: Icons.g_mobiledata_rounded,
              title: "Google Pay",
            ),

            const Spacer(),
            PremiumButton(
              label: "Confirm Payment",
              onTap: () {
                Map<String, String> result = {};
                if (_selectedMethod.startsWith("card_")) {
                  final card = _savedCards.firstWhere((c) => c["id"] == _selectedMethod);
                  result = {
                    "type": "Credit Card",
                    "title": "${card["type"]} Card",
                    "subtitle": card["number"]!,
                  };
                } else if (_selectedMethod == "Paypal") {
                  result = {
                    "type": "Paypal",
                    "title": "Paypal",
                    "subtitle": "paypal@myline.com",
                  };
                } else if (_selectedMethod == "Apple Pay") {
                  result = {
                    "type": "Apple Pay",
                    "title": "Apple Pay",
                    "subtitle": "Apple Pay Wallet",
                  };
                } else if (_selectedMethod == "Google Pay") {
                  result = {
                    "type": "Google Pay",
                    "title": "Google Pay",
                    "subtitle": "Google Pay Wallet",
                  };
                }
                Navigator.pop(context, result);
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.bold,
        color: Theme.of(context).textTheme.bodyMedium?.color,
      ),
    );
  }

  Widget _buildAddCardTrigger() {
    return GestureDetector(
      onTap: _showAddCardBottomSheet,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: Row(
          children: [
            Icon(Icons.add_circle_outline_rounded, color: Theme.of(context).primaryColor, size: 24),
            const SizedBox(width: 16),
            const Expanded(
              child: Text(
                "Add credit or debit card",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Theme.of(context).iconTheme.color),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentOptionRow({
    required String id,
    required IconData icon,
    required String title,
    String? subtitle,
  }) {
    final isSelected = _selectedMethod == id;
    return GestureDetector(
      onTap: () => setState(() => _selectedMethod = id),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? Theme.of(context).primaryColor : Theme.of(context).dividerColor,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: Theme.of(context).iconTheme.color, size: 24),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ],
              ),
            ),
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? Theme.of(context).primaryColor : Colors.grey,
                  width: 2,
                ),
              ),
              child: isSelected
                  ? Center(
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: Theme.of(context).primaryColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
