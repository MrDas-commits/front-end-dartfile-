import 'package:flutter/material.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

// FIX: converted from StatelessWidget to StatefulWidget so payment method
// selection state is properly managed (was hardcoded groupValue: 1 before)
class _CheckoutPageState extends State<CheckoutPage> {
  int _selectedPaymentMethod = 1; // 1 = Card, 2 = PayPal

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Secure Checkout',
            style: TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.bold,
                fontSize: 18)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildOrderSummary(),
            const SizedBox(height: 24),
            _buildPromoCode(),
            const SizedBox(height: 24),
            _buildPaymentMethods(context),
            const SizedBox(height: 32),
            _buildCheckoutButton(context),
            const SizedBox(height: 16),
            _buildTrustBadge(),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderSummary() {
    return Container(
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 15,
              offset: const Offset(0, 5))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Order Summary',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.video_library, color: Colors.indigo, size: 24),
              SizedBox(width: 12),
              Expanded(
                  child: Text(
                      'Complete Web Design: from Figma to Webflow to Freelancing',
                      style: TextStyle(
                          fontWeight: FontWeight.w600, height: 1.3))),
              Text('\$89.99',
                  style: TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20.0),
            child: Divider(height: 1),
          ),
          _summaryRow('Subtotal', '\$89.99'),
          const SizedBox(height: 12),
          _summaryRow('Discount (50% Off)', '-\$40.00', isDiscount: true),
          const SizedBox(height: 12),
          _summaryRow('Taxes', '\$0.00'),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20.0),
            child: Divider(height: 1),
          ),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Text('\$49.99',
                  style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      color: Colors.green)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(String title, String amount, {bool isDiscount = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title,
            style: TextStyle(color: Colors.grey[600], fontSize: 15)),
        Text(amount,
            style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 15,
                color: isDiscount ? Colors.green : Colors.black87)),
      ],
    );
  }

  Widget _buildPromoCode() {
    return Row(
      children: [
        Expanded(
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Enter Promo Code',
              hintStyle: TextStyle(color: Colors.grey[400]),
              prefixIcon:
              Icon(Icons.local_offer_outlined, color: Colors.grey[500]),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none),
              contentPadding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),
        const SizedBox(width: 12),
        ElevatedButton(
          onPressed: () {},
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.black87,
            padding:
            const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16)),
            elevation: 0,
          ),
          child: const Text('Apply',
              style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16)),
        )
      ],
    );
  }

  Widget _buildPaymentMethods(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Payment Method',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.grey[200]!)),
          child: Column(
            children: [
              // FIX: groupValue now uses _selectedPaymentMethod from state
              RadioListTile(
                value: 1,
                groupValue: _selectedPaymentMethod,
                onChanged: (val) =>
                    setState(() => _selectedPaymentMethod = val!),
                title: const Row(
                  children: [
                    Icon(Icons.credit_card, color: Colors.indigo, size: 28),
                    SizedBox(width: 12),
                    Text('Credit/Debit Card',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                  ],
                ),
                activeColor: Theme.of(context).primaryColor,
                contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              ),
              const Divider(height: 0, indent: 64),
              RadioListTile(
                value: 2,
                groupValue: _selectedPaymentMethod,
                onChanged: (val) =>
                    setState(() => _selectedPaymentMethod = val!),
                title: Row(
                  children: [
                    Icon(Icons.account_balance_wallet,
                        color: Colors.blue[600], size: 28),
                    const SizedBox(width: 12),
                    const Text('PayPal',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                  ],
                ),
                activeColor: Theme.of(context).primaryColor,
                contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              ),
            ],
          ),
        )
      ],
    );
  }

  Widget _buildCheckoutButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: ElevatedButton(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              content: Text('Payment Successful! Course Added.',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              backgroundColor: Colors.green,
              behavior: SnackBarBehavior.floating));
          Navigator.popUntil(context, (route) => route.isFirst);
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Theme.of(context).primaryColor,
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 5,
          shadowColor: Theme.of(context).primaryColor.withOpacity(0.5),
        ),
        child: const Text('Complete Payment (\$49.99)',
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white)),
      ),
    );
  }

  Widget _buildTrustBadge() {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.security, color: Colors.green, size: 18),
        SizedBox(width: 8),
        Text('Secure Checkout • 256-bit SSL Certified',
            style: TextStyle(
                color: Colors.grey,
                fontSize: 13,
                fontWeight: FontWeight.w600)),
      ],
    );
  }
}