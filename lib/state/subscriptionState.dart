import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:therapistapp/model/subscriptionModel.dart';
import 'package:therapistapp/model/user.dart';
import 'package:therapistapp/state/appState.dart';
import 'package:therapistapp/helper/constant.dart'; // Ensure you have a constants.dart file with the serverUrl defined
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_stripe/flutter_stripe.dart';

class SubscriptionState extends AppState {
  SubscriptionModel? subscriptionModel;
  UserModel? userModel;

  Future<String?> sendPaymentRequestOld(
      BuildContext context,
      String token,
      String cardNumber,
      String expiryDate,
      String cvv,
      double price,
      String planName) async {
    final SharedPreferences sp = await SharedPreferences.getInstance();
    final String? token = sp.getString('token');
    final url = Uri.parse('${Constants.serverUrl}/subscriptions/subscribe/old');
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'token': token,
        'cardNumber': cardNumber,
        'expiryDate': expiryDate,
        'cvv': cvv,
        'price': price,
        'planName': planName
      }),
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> subscriptionData = jsonDecode(response.body);
      subscriptionModel = SubscriptionModel.fromJson(subscriptionData);
      notifyListeners(); // Payment successful
      return "payment successful!";
    } else {
      // Payment failed
      return "payment failed!";
    }
  }

  Future<String?> payWithStripeSheet(
    BuildContext context,
    double price,
    String planName,
    Function onSuccess,
    Function(String) onError,
  ) async {
    try {
      final SharedPreferences sp = await SharedPreferences.getInstance();
      final String? token = sp.getString('token');
      if (token == null) {
        onError("Authentication failed!");
        return null;
      }

      // 1. Request PaymentIntent from your backend
      final response = await http.post(
        Uri.parse('${Constants.serverUrl}/subscriptions/create-payment-intent'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'price': (price * 100).toInt(), // cents
          'currency': 'usd',
          'planName': planName,
        }),
      );

      if (response.statusCode != 200) {
        onError("Failed to create payment intent!");
        return null;
      }

      final paymentIntentData = json.decode(response.body);
      final clientSecret = paymentIntentData['clientSecret'];

      // 2. Initialize PaymentSheet
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: clientSecret,
          merchantDisplayName: "Therapist App",
          style: ThemeMode.light,
          googlePay: const PaymentSheetGooglePay(
            merchantCountryCode: "US",
            currencyCode: "USD",
            testEnv: true,
          ),
          // applePay: const PaymentSheetApplePay(
          //   merchantCountryCode: "US",
          // ),
        ),
      );

      // 3. Present PaymentSheet
      await Stripe.instance.presentPaymentSheet();

      // 4. Success callback
      onSuccess();
      return "payment successful!";
    } on StripeException catch (e) {
      if (e.error.localizedMessage.toString() ==
          "The payment flow has been canceled") return null;
      onError("Stripe Error: ${e.error.localizedMessage.toString()}");
      return null;
    } catch (e) {
      onError("Error: ${e.toString()}");
      return null;
    }
  }

  Future<void> getSubscriptionDetails(
      BuildContext context, String userId, String token) async {
    final url = Uri.parse(
        '${Constants.serverUrl}/subscriptions/subscription/$userId?token=$token');
    final response = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> subscriptionData = jsonDecode(response.body);
      subscriptionModel = SubscriptionModel.fromJson(subscriptionData);
      notifyListeners();
    } else {
      // Handle error
    }
  }

  Future<String?> getSubscriptionType(
      BuildContext context, String userId) async {
    // await getSubscriptionDetails(context, userId);
    return subscriptionModel?.planName;
  }
}
