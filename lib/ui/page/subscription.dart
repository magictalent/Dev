import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:therapistapp/state/subscriptionState.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:therapistapp/l10n/app_localizations.dart';

class _CardNumberInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    final newText = newValue.text.replaceAll(RegExp(r'\D'), '');
    final newTextLength = newText.length;
    int selectionIndex = newValue.selection.end;

    final buffer = StringBuffer();
    for (int i = 0; i < newTextLength; i++) {
      if (i % 4 == 0 && i != 0) {
        buffer.write(' ');
        if (i <= selectionIndex) selectionIndex++;
      }
      buffer.write(newText[i]);
    }

    final formattedText = buffer.toString();
    return TextEditingValue(
      text: formattedText,
      selection: TextSelection.collapsed(offset: selectionIndex),
    );
  }
}

class SubscriptionPage extends StatefulWidget {
  final String planName;
  final double price;

  SubscriptionPage({required this.planName, required this.price});

  @override
  _SubscriptionPageState createState() => _SubscriptionPageState();
}

class _SubscriptionPageState extends State<SubscriptionPage> {
  final _cardNumberController = TextEditingController();
  final _expiryDateController = TextEditingController();
  final _cvvController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.planName),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Center(
              child: Image.asset(
                'assets/images/card.webp',
                width: 300,
                height: 200,
              ),
            ),
            SizedBox(height: 20),
            Card(
              elevation: 5,
              child: ListTile(
                title: Text(
                  widget.planName,
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  AppLocalizations.of(context).price +
                      widget.price.toStringAsFixed(2) +
                      AppLocalizations.of(context).month,
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
                trailing: Icon(Icons.payment),
              ),
            ),
            SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Text(
                AppLocalizations.of(context).enter_card_detail,
                style: TextStyle(fontSize: 16, color: Colors.black54),
              ),
            ),
            SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: TextField(
                controller: _cardNumberController,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context).card_number,
                  prefixIcon: Icon(Icons.credit_card),
                  hintText: '1234 5678 9101 1121',
                  hintStyle: TextStyle(color: Colors.grey),
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(19), // Card number length
                  FilteringTextInputFormatter.digitsOnly, // Only allow digits
                  _CardNumberInputFormatter(), // Custom input formatter for spacing
                ],
              ),
            ),
            SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: TextField(
                      controller: _expiryDateController,
                      decoration: InputDecoration(
                        labelText: AppLocalizations.of(context).expire_date,
                        prefixIcon: Icon(Icons.date_range),
                        hintText: 'MM/YY',
                        hintStyle: TextStyle(color: Colors.grey),
                      ),
                      readOnly: true,
                      onTap: () async {
                        DateTime? pickedDate = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime.now(),
                          lastDate: DateTime(DateTime.now().year + 10),
                          builder: (BuildContext context, Widget? child) {
                            return Theme(
                              data: ThemeData.light().copyWith(
                                colorScheme: ColorScheme.light(
                                  primary: Colors.blue,
                                  onPrimary: Colors.black,
                                  surface: Colors.white,
                                  onSurface: Colors.black,
                                ),
                                dialogTheme: DialogThemeData(
                                    backgroundColor: Colors.white),
                              ),
                              child: child!,
                            );
                          },
                        );

                        if (pickedDate != null) {
                          String formattedDate =
                              "${pickedDate.month.toString().padLeft(2, '0')}/${pickedDate.year.toString().substring(2)}";
                          _expiryDateController.text = formattedDate;
                        }
                      },
                    ),
                  ),
                  SizedBox(width: 20),
                  Expanded(
                    child: TextField(
                      controller: _cvvController,
                      decoration: InputDecoration(
                        labelText: 'CVV',
                        prefixIcon: Icon(Icons.security),
                        hintText: '123',
                        hintStyle: TextStyle(color: Colors.grey),
                      ),
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        LengthLimitingTextInputFormatter(3), // CVV length
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Spacer(),
            Center(
              child: ElevatedButton(
                onPressed: () async {
                  // Check if the card fields are valid before proceeding
                  if (_cardNumberController.text.isEmpty ||
                      _expiryDateController.text.isEmpty ||
                      _cvvController.text.isEmpty) {
                    // Show error if any field is empty
                    showErrorDialog(context,
                        AppLocalizations.of(context).please_fill_details);
                  } else {
                    // Proceed to payment processing
                    showPaymentDialog(
                        context,
                        _cardNumberController.text,
                        _expiryDateController.text,
                        _cvvController.text,
                        widget.price,
                        widget.planName);
                  }
                },
                child: Text(
                  AppLocalizations.of(context).payment_proceed,
                  style: TextStyle(color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(double.infinity, 50),
                  backgroundColor: Colors.blue,
                  textStyle:
                      TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            SizedBox(
              height: 50,
            )
          ],
        ),
      ),
    );
  }

  void showErrorDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.0),
          ),
          title: Row(
            children: [
              Icon(Icons.error_outline, color: Colors.red),
              SizedBox(width: 8.0),
              Text(
                AppLocalizations.of(context).error,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18.0,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Divider(color: Colors.grey.shade300),
              SizedBox(height: 10.0),
              Text(
                message,
                style: TextStyle(
                  fontSize: 14.0,
                  color: Colors.black87,
                  height: 1.5,
                ),
              ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text(
                AppLocalizations.of(context).ok,
                style: TextStyle(
                  color: Colors.blue,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void showPaymentDialog(BuildContext context, String cardNumber,
      String expiryDate, String cvv, double price, String planName) {
    final subscriptionState =
        Provider.of<SubscriptionState>(context, listen: false);

    // Capture the current context
    final currentContext = context;

    showDialog(
      context: currentContext,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.0),
          ),
          title: Row(
            children: [
              Icon(Icons.payment, color: Colors.blue),
              SizedBox(width: 8.0),
              Text(
                AppLocalizations.of(currentContext).payment_confirmation,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18.0,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Divider(color: Colors.grey.shade300),
              SizedBox(height: 10.0),
              Text(
                AppLocalizations.of(currentContext)
                        .payment_confirmation_desc_former +
                    price.toStringAsFixed(2) +
                    AppLocalizations.of(currentContext)
                        .payment_confirmation_desc_later,
                style: TextStyle(
                  fontSize: 14.0,
                  color: Colors.black87,
                  height: 1.5,
                ),
              ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.pop(currentContext);
              },
              child: Text(
                AppLocalizations.of(currentContext).cancel,
                style: TextStyle(
                  color: Colors.blue,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(currentContext);

                SharedPreferences prefs = await SharedPreferences.getInstance();
                String? token = prefs.getString('token');

                if (token != null) {
                  var message = await subscriptionState.sendPaymentRequestOld(
                      currentContext,
                      token,
                      cardNumber,
                      expiryDate,
                      cvv,
                      price,
                      planName);
                  if (message == "payment successful!")
                    showPaymentSuccessDialog(currentContext);
                  else
                    showErrorDialog(currentContext,
                        message ?? AppLocalizations.of(currentContext).error);
                } else {
                  showErrorDialog(currentContext,
                      AppLocalizations.of(currentContext).error);
                }
              },
              child: Text(
                AppLocalizations.of(currentContext).confirm_payment,
                style: TextStyle(
                  color: Colors.blue,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void showPaymentSuccessDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.0),
          ),
          title: Row(
            children: [
              Icon(Icons.check_circle_outline, color: Colors.green),
              SizedBox(width: 8.0),
              Text(
                AppLocalizations.of(context).payment_successful,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18.0,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Divider(color: Colors.grey.shade300),
              SizedBox(height: 10.0),
              Text(
                AppLocalizations.of(context).payment_successful_desc_former +
                    widget.planName +
                    AppLocalizations.of(context).payment_successful_desc_later,
                style: TextStyle(
                  fontSize: 14.0,
                  color: Colors.black87,
                  height: 1.5,
                ),
              ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.of(context).pop(); // Go back to the previous page
              },
              child: Text(
                AppLocalizations.of(context).ok,
                style: TextStyle(
                  color: Colors.blue,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
