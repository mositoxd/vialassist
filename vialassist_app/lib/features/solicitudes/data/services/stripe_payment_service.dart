import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:http/http.dart' as http;

class StripePaymentResult {
  final String paymentIntentId;
  final String? clientSecret;

  StripePaymentResult({
    required this.paymentIntentId,
    this.clientSecret,
  });
}

class StripePaymentService {
  Future<Map<String, dynamic>> createPaymentIntentOnClient({
    required int amountMinor,
    required String currency,
  }) async {
    final secretKey = dotenv.env['STRIPE_SECRET_KEY'] ?? '';

    debugPrint('🔐 STRIPE_SECRET_KEY exists: ${secretKey.isNotEmpty}');
    debugPrint('💱 Stripe currency: $currency');
    debugPrint('💰 Stripe amountMinor: $amountMinor');

    if (secretKey.isEmpty) {
      throw Exception(
        'Falta STRIPE_SECRET_KEY en .env. Solo para pruebas locales.',
      );
    }

    final body = <String, String>{
      'amount': amountMinor.toString(),
      'currency': currency.toLowerCase(),
      'automatic_payment_methods[enabled]': 'true',
    };

    final response = await _postForm(
      url: 'https://api.stripe.com/v1/payment_intents',
      body: body,
      headers: {
        'Authorization': 'Bearer $secretKey',
        'Content-Type': 'application/x-www-form-urlencoded',
      },
    );

    debugPrint('📡 Stripe PI status: ${response.statusCode}');
    debugPrint('📡 Stripe PI body: ${response.body}');

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        'Error creando PaymentIntent: ${response.statusCode} ${response.body}',
      );
    }

    final decoded = json.decode(response.body) as Map<String, dynamic>;
    return decoded;
  }

  Future<StripePaymentResult> pagarConPaymentSheet({
    required double amount,
    String currency = 'usd',
  }) async {
    try {
      final amountMinor = (amount * 100).round();

      debugPrint('💳 pagarConPaymentSheet()');
      debugPrint('💰 amount: $amount');
      debugPrint('💰 amountMinor: $amountMinor');
      debugPrint('💱 currency: $currency');
      debugPrint(
        '🔑 publishableKey: ${dotenv.env['STRIPE_PUBLISHABLE_KEY']}',
      );
      debugPrint(
        '🏷 merchantName: ${dotenv.env['STRIPE_MERCHANT_NAME'] ?? 'GruaNow'}',
      );

      final pi = await createPaymentIntentOnClient(
        amountMinor: amountMinor,
        currency: currency,
      );

      final clientSecret = pi['client_secret'] as String?;
      final paymentIntentId = pi['id'] as String?;

      debugPrint('🧾 PI id: $paymentIntentId');
      debugPrint('🧾 PI clientSecret exists: ${clientSecret != null}');

      if (clientSecret == null || paymentIntentId == null) {
        throw Exception('Stripe no devolvió datos válidos del PaymentIntent');
      }

      debugPrint('🛠 initPaymentSheet()...');
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: clientSecret,
          merchantDisplayName:
              dotenv.env['STRIPE_MERCHANT_NAME'] ?? 'GruaNow',
          style: ThemeMode.light,
          allowsDelayedPaymentMethods: true,
        ),
      );
      debugPrint('✅ initPaymentSheet OK');

      debugPrint('📲 presentPaymentSheet()...');
      await Stripe.instance.presentPaymentSheet();
      debugPrint('✅ presentPaymentSheet OK');

      return StripePaymentResult(
        paymentIntentId: paymentIntentId,
        clientSecret: clientSecret,
      );
    } on StripeException catch (e, stack) {
      debugPrint('💥 StripeException localizedMessage: ${e.error.localizedMessage}');
      debugPrint('💥 StripeException message: ${e.error.message}');
      debugPrint('💥 StripeException code: ${e.error.code}');
      debugPrint('📍 StripeException stack: $stack');

      if (e.error.code == FailureCode.Canceled) {
        throw Exception('El usuario canceló el pago');
      }

      throw Exception(
        e.error.localizedMessage ??
            e.error.message ??
            'Error en Stripe',
      );
    } catch (e, stack) {
      debugPrint('🔥 Error general StripePaymentService: $e');
      debugPrint('📍 Stack StripePaymentService: $stack');
      throw Exception('No se pudo abrir Stripe: $e');
    }
  }

  Future<http.Response> _postForm({
    required String url,
    required Map<String, String> body,
    required Map<String, String> headers,
  }) async {
    final client = await HttpClient().postUrl(Uri.parse(url));
    headers.forEach((k, v) => client.headers.set(k, v));
    client.write(Uri(queryParameters: body).query);

    final resp = await client.close();
    final text = await resp.transform(const Utf8Decoder()).join();

    return http.Response(text, resp.statusCode);
  }
}