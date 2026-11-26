// ignore_for_file: depend_on_referenced_packages

import 'dart:developer';

import 'package:admin_panel/app/constant/collection_name.dart';
import 'package:admin_panel/app/models/email_template_model.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:html_editor_enhanced/html_editor.dart';

class EmailTemplateController extends GetxController {
  GlobalKey<ScaffoldState> scaffoldKeyDrawer = GlobalKey<ScaffoldState>();
  RxBool isLoading = true.obs;
  RxString title = "Email Templates".tr.obs;
  RxString initialBody = ''.obs;
  Rx<HtmlEditorController> htmlEditorController = HtmlEditorController().obs;
  Rx<TextEditingController> subjectController = TextEditingController().obs;

  RxList<EmailTemplateModel> emailTemplatesList = <EmailTemplateModel>[].obs;

  @override
  void onInit() {
    getData();

    super.onInit();
  }

  Future<void> getData() async {
    try {
      List<EmailTemplateModel> data = await FireStoreUtils.getEmailTemplate();

      if (data.isNotEmpty) {
        emailTemplatesList.value = data;
      } else {
        await addDefaultTemplate();
        emailTemplatesList.value = _defaultTemplates;
      }
    } catch (e) {
      log("❌ Error in get Email template : $e");
      // If Firestore fails, still show default list
      emailTemplatesList.value = _defaultTemplates;
    }
    isLoading.value = false;
  }

  // -------------------------------------------------------------------
  //  DEFAULT  TEMPLATES
  // -------------------------------------------------------------------
  //
  // All templates share a single branded HTML chrome (header + body
  // card + footer) so the entire admin emails feel consistent. The
  // per-template `_branded(...)` helper wraps the body content.
  //
  // Variables surfaced as `{{placeholder}}` are listed in
  // `_typeMeta(...)` (in `email_template_view.dart`) and substituted
  // wherever the back-end / cloud function builds an outgoing email.
  // -------------------------------------------------------------------

  List<EmailTemplateModel> get _defaultTemplates => [
        EmailTemplateModel(
          id: 'signup',
          type: 'signup',
          status: true,
          subject: 'Welcome to {{app_name}}, {{name}}! 🎉',
          body: _branded(
            preheader: 'Your tasty journey starts now.',
            accentEmoji: '🎉',
            heading: 'Welcome aboard, {{name}}!',
            content: '''
              <p style="margin:0 0 14px;">Thanks for joining <strong>{{app_name}}</strong> &mdash; the fastest food-delivery service in town.</p>
              <p style="margin:0 0 14px;">From street-food classics to chef specials, top restaurants near you are just a tap away.</p>
              <p style="margin:0;">We can't wait to serve up something delicious. 🍴</p>
            ''',
          ),
        ),
        EmailTemplateModel(
          id: 'wallet_topup',
          type: 'wallet_topup',
          status: true,
          subject: 'Wallet Top-Up Successful — {{amount}} added 💰',
          body: _branded(
            preheader: 'Your wallet just got fatter.',
            accentEmoji: '💰',
            heading: 'Top-Up Successful',
            content: '''
              <p style="margin:0 0 14px;">Hi <strong>{{name}}</strong>,</p>
              <p style="margin:0 0 18px;">Your wallet has been topped up with <strong style="color:#F25812;">{{amount}}</strong>.</p>
              ${_metricRow(label: 'New balance', value: '{{balance}}')}
              <p style="margin:18px 0 0;">Use it for faster checkouts on your next order!</p>
            ''',
          ),
        ),
        EmailTemplateModel(
          id: 'order_delivered',
          type: 'order_delivered',
          status: true,
          subject: 'Delivered! Enjoy your meal, {{name}} 🚚',
          body: _branded(
            preheader: 'Bon appétit!',
            accentEmoji: '🚚',
            heading: 'Order Delivered',
            content: '''
              <p style="margin:0 0 14px;">Hi <strong>{{name}}</strong>,</p>
              <p style="margin:0 0 18px;">Your order <strong>#{{order_id}}</strong> from <strong>{{restaurant_name}}</strong> has been delivered.</p>
              ${_metricRow(label: 'Total', value: '{{total_amount}}')}
              ${_metricRow(label: 'Delivered to', value: '{{delivery_address}}')}
              <p style="margin:18px 0 0;">Hope you enjoy every bite. 🍽️</p>
            ''',
            cta: _ctaButton('Rate your order', '#'),
          ),
        ),
        EmailTemplateModel(
          id: 'withdraw_request',
          type: 'withdraw_request',
          status: true,
          subject: 'Withdrawal request received — {{amount}}',
          body: _branded(
            preheader: 'We\'ve got it. Sit tight.',
            accentEmoji: '💸',
            heading: 'Withdrawal Request Received',
            content: '''
              <p style="margin:0 0 14px;">Hi <strong>{{name}}</strong>,</p>
              <p style="margin:0 0 18px;">Your withdrawal request of <strong style="color:#F25812;">{{amount}}</strong> has been received.</p>
              <p style="margin:0;">We'll review and process it shortly. You'll get another email the moment the transfer is complete.</p>
            ''',
          ),
        ),
        EmailTemplateModel(
          id: 'withdraw_request_admin',
          type: 'withdraw_request_admin',
          status: true,
          subject: 'New withdrawal request from {{name}} — {{amount}}',
          body: _branded(
            preheader: 'A {{user_type}} just raised a payout request.',
            accentEmoji: '💼',
            heading: 'New Withdrawal Request',
            content: '''
              <p style="margin:0 0 14px;">Hello <strong>Admin</strong>,</p>
              <p style="margin:0 0 18px;">The {{user_type}} <strong>{{name}}</strong> has submitted a new withdrawal request.</p>
              ${_metricRow(label: 'Requested amount', value: '{{amount}}')}
              ${_metricRow(label: 'Account name', value: '{{user_name}}')}
              ${_metricRow(label: 'Submitted at', value: '{{request_date}}')}
              <p style="margin:18px 0 0;">Please review and process it from the admin panel.</p>
            ''',
            cta: _ctaButton('Review in admin', '#'),
          ),
        ),
        EmailTemplateModel(
          id: 'withdraw_complete',
          type: 'withdraw_complete',
          status: true,
          subject: 'Withdrawal completed — {{amount}} ✅',
          body: _branded(
            preheader: 'The transfer is on its way.',
            accentEmoji: '✅',
            heading: 'Withdrawal Completed',
            content: '''
              <p style="margin:0 0 14px;">Hi <strong>{{name}}</strong>,</p>
              <p style="margin:0 0 18px;">Your withdrawal of <strong style="color:#2CA344;">{{amount}}</strong> has been successfully processed and transferred to your linked account.</p>
              <p style="margin:0;">It may take a short while to reflect in your bank — that's normal.</p>
            ''',
          ),
        ),
        EmailTemplateModel(
          id: 'refer_and_earn',
          type: 'refer_and_earn',
          status: true,
          subject: 'You earned {{amount}} from a referral 🎁',
          body: _branded(
            preheader: 'Sharing really is rewarding.',
            accentEmoji: '🎁',
            heading: 'You Earned Rewards!',
            content: '''
              <p style="margin:0 0 14px;">Hi <strong>{{name}}</strong>,</p>
              <p style="margin:0 0 18px;">Congrats! You referred <strong>{{referral_name}}</strong> and earned <strong style="color:#F25812;">{{amount}}</strong> in rewards.</p>
              <p style="margin:0;">Keep sharing the love &mdash; the more friends join, the more you earn.</p>
            ''',
            cta: _ctaButton('Share again', '#'),
          ),
        ),
        EmailTemplateModel(
          id: 'order_confirmed',
          type: 'order_confirmed',
          status: true,
          subject: 'Order confirmed! Your feast #{{order_id}} is being prepared',
          body: _branded(
            preheader: 'We\'re cooking. ETA inside.',
            accentEmoji: '🍴',
            heading: 'Order Confirmation',
            content: '''
              <p style="margin:0 0 12px;">Hi <strong>{{name}}</strong>,</p>
              <p style="margin:0 0 22px;">Your order <strong>#{{order_id}}</strong> from <strong>{{restaurant_name}}</strong> has been received successfully.</p>

              <p style="margin:0 0 8px; font-weight:700; color:#0f172a; font-size:14px; letter-spacing:0.4px; text-transform:uppercase;">🛍️  Order items</p>
              <table width="100%" cellspacing="0" cellpadding="0" style="border-collapse:collapse; margin:0 0 22px; border:1px solid #eef0f4; border-radius:10px; overflow:hidden;">
                <thead>
                  <tr style="background:#f6f7f9;">
                    <th align="left"   style="padding:12px 14px; font-size:12px; color:#64748B; font-weight:600; letter-spacing:0.3px; text-transform:uppercase;">Item</th>
                    <th align="center" style="padding:12px 8px;  font-size:12px; color:#64748B; font-weight:600; letter-spacing:0.3px; text-transform:uppercase; width:80px;">Qty</th>
                    <th align="right"  style="padding:12px 14px; font-size:12px; color:#64748B; font-weight:600; letter-spacing:0.3px; text-transform:uppercase; width:110px;">Price</th>
                  </tr>
                </thead>
                <tbody>
                  {{items}}
                </tbody>
              </table>

              <p style="margin:0 0 8px; font-weight:700; color:#0f172a; font-size:14px; letter-spacing:0.4px; text-transform:uppercase;">📊  Order summary</p>
              <table width="100%" cellspacing="0" cellpadding="0" style="border-collapse:collapse; margin:0 0 22px;">
                <tbody>
                  ${_summaryRow('Subtotal', '₹{{sub_total}}')}
                  ${_summaryRow('Discount', '₹{{discount}}')}
                  {{tax_list}}
                  ${_summaryRow('Delivery charge', '₹{{delivery_charge}}')}
                  <tr>
                    <td align="right" style="padding:14px 0 0; font-size:16px; color:#F25812; font-weight:800; border-top:2px solid #F25812;">Total</td>
                    <td align="right" style="padding:14px 0 0; font-size:16px; color:#F25812; font-weight:800; border-top:2px solid #F25812;">₹{{total_amount}}</td>
                  </tr>
                </tbody>
              </table>

              <p style="margin:0 0 8px; font-weight:700; color:#0f172a; font-size:14px; letter-spacing:0.4px; text-transform:uppercase;">🚚  Delivery</p>
              ${_metricRow(label: 'Type', value: '{{delivery_type}}')}
              ${_metricRow(label: 'Address', value: '{{delivery_address}}')}
              ${_metricRow(label: 'Instructions', value: '{{delivery_instruction}}')}

              <p style="margin:18px 0 8px; font-weight:700; color:#0f172a; font-size:14px; letter-spacing:0.4px; text-transform:uppercase;">💳  Payment</p>
              ${_metricRow(label: 'Type', value: '{{payment_type}}')}
              ${_metricRow(label: 'Status', value: '{{payment_status}}')}
              ${_metricRow(label: 'Transaction ID', value: '{{transaction_id}}')}

              <p style="margin:18px 0 8px; font-weight:700; color:#0f172a; font-size:14px; letter-spacing:0.4px; text-transform:uppercase;">📅  Order info</p>
              ${_metricRow(label: 'Date', value: '{{order_date}}')}
              ${_metricRow(label: 'Status', value: '{{order_status}}')}
            ''',
            cta: _ctaButton('Track order', '#'),
          ),
        ),
        EmailTemplateModel(
          id: 'restaurant_added',
          type: 'restaurant_added',
          status: true,
          subject: 'Welcome to {{app_name}}, {{restaurant_name}}!',
          body: _branded(
            preheader: 'Your restaurant is on the platform.',
            accentEmoji: '🏪',
            heading: 'Congratulations, {{name}}!',
            content: '''
              <p style="margin:0 0 14px;">Your restaurant <strong>{{restaurant_name}}</strong> has been successfully added to <strong>{{app_name}}</strong>.</p>
              <p style="margin:0 0 18px;">Our team will review your details and verify your restaurant shortly. Once approved, customers will be able to discover and place orders from your restaurant on the platform.</p>
              ${_metricRow(label: '📍 Address', value: '{{restaurant_address}}')}
              ${_metricRow(label: '☎️ Contact', value: '{{restaurant_phone}}')}
              ${_metricRow(label: '🕒 Hours', value: '{{opening_hours}}')}
              <p style="margin:18px 0 0;">You can manage your restaurant, add menus, update timings, and track orders directly from your <strong>{{app_name}}</strong> dashboard.</p>
            ''',
            cta: _ctaButton('Open dashboard', '#'),
          ),
        ),
      ];

  // -------------------------------------------------------------------
  //  HTML  helpers
  // -------------------------------------------------------------------
  //
  // Centralised so every default template — and any future template —
  // reads with the same brand voice / spacing / colour palette.
  // -------------------------------------------------------------------

  /// Wraps body `content` in the shared brand chrome:
  /// hidden preheader → orange gradient header strip → white body card
  /// → muted footer with a "© {{app_name}}" line.
  String _branded({
    required String preheader,
    required String accentEmoji,
    required String heading,
    required String content,
    String? cta,
  }) {
    return '''
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>{{app_name}}</title>
</head>
<body style="margin:0; padding:0; background:#f4f5f7; font-family:'Segoe UI', Roboto, Arial, sans-serif; color:#1f2937; line-height:1.6;">
  <!-- preheader (hidden, shows in inbox preview) -->
  <div style="display:none; max-height:0; overflow:hidden; opacity:0; visibility:hidden; mso-hide:all;">$preheader</div>

  <table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="background:#f4f5f7; padding:32px 16px;">
    <tr>
      <td align="center">
        <table role="presentation" width="600" cellpadding="0" cellspacing="0" style="max-width:600px; width:100%; background:#ffffff; border-radius:16px; overflow:hidden; box-shadow:0 6px 24px rgba(15,23,42,0.06); border:1px solid #eef0f4;">
          <!-- header strip -->
          <tr>
            <td style="background:linear-gradient(135deg,#F98339 0%,#F25812 100%); padding:24px 28px;">
              <table width="100%" cellpadding="0" cellspacing="0">
                <tr>
                  <td style="font-size:13px; color:rgba(255,255,255,0.92); font-weight:600; letter-spacing:0.6px; text-transform:uppercase;">{{app_name}}</td>
                  <td align="right" style="font-size:24px;">$accentEmoji</td>
                </tr>
              </table>
              <div style="height:14px;"></div>
              <div style="font-size:22px; color:#ffffff; font-weight:800; letter-spacing:0.2px;">$heading</div>
            </td>
          </tr>

          <!-- body -->
          <tr>
            <td style="padding:28px 28px 8px; font-size:15px; color:#334155;">
              $content
              ${cta ?? ''}
            </td>
          </tr>

          <!-- footer -->
          <tr>
            <td style="padding:18px 28px 24px; border-top:1px solid #eef0f4; background:#fafbfc;">
              <p style="margin:0; font-size:12px; color:#64748B; text-align:center;">
                Sent by <strong>{{app_name}}</strong> &middot; Eat fresh. Eat fast.<br>
                You're receiving this because of activity on your {{app_name}} account.
              </p>
            </td>
          </tr>
        </table>
      </td>
    </tr>
  </table>
</body>
</html>
''';
  }

  /// Renders a labelled key-value row.
  String _metricRow({required String label, required String value}) {
    return '''
<table width="100%" cellpadding="0" cellspacing="0" style="border-collapse:collapse; margin:0 0 6px;">
  <tr>
    <td style="padding:8px 0; font-size:13px; color:#64748B;">$label</td>
    <td align="right" style="padding:8px 0; font-size:14px; color:#0f172a; font-weight:600;">$value</td>
  </tr>
</table>
''';
  }

  /// Order-summary row used by `order_confirmed`.
  String _summaryRow(String label, String value) {
    return '''
<tr>
  <td align="right" style="padding:10px 0; width:70%; border-bottom:1px solid #eef0f4; font-size:14px; color:#334155;">$label</td>
  <td align="right" style="padding:10px 0; width:30%; border-bottom:1px solid #eef0f4; font-size:14px; color:#0f172a; font-weight:600;">$value</td>
</tr>
''';
  }

  /// Branded primary CTA button (table-based for email-client safety).
  String _ctaButton(String label, String url) {
    return '''
<table cellpadding="0" cellspacing="0" style="margin:24px 0 4px;">
  <tr>
    <td style="border-radius:10px; background:#F25812;">
      <a href="$url" style="display:inline-block; padding:12px 22px; font-size:14px; color:#ffffff; font-weight:700; text-decoration:none; border-radius:10px;">$label</a>
    </td>
  </tr>
</table>
''';
  }

  Future<void> addDefaultTemplate() async {
    try {
      for (var template in _defaultTemplates) {
        await FirebaseFirestore.instance.collection(CollectionName.emailTemplate).doc(template.id).set(template.toJson());
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error saving default templates: $e');
      }
    }
  }

  /// Replaces every `{{key}}` inside `template` with the matching value
  /// from `values`. Unknown keys are left untouched (so they show up as
  /// `{{key}}` in the rendered email — which is intentional, that way
  /// the back-end / cloud function knows it forgot to wire one up).
  ///
  /// This is the single place every send-email path in the app should
  /// route through, so the renderer stays consistent across:
  ///   - Cloud Functions (sign-up, order updates, withdraw flow)
  ///   - In-app SMTP sender (admin-initiated emails)
  ///   - Notification-trigger emails
  ///
  /// Usage:
  /// ```dart
  /// final body = EmailTemplateController.renderTemplate(
  ///   template.body,
  ///   {
  ///     'name': user.firstName,
  ///     'app_name': Constant.appName,
  ///     'amount': Constant.amountShow(amount: txn.amount),
  ///   },
  /// );
  /// ```
  static String renderTemplate(String? template, Map<String, dynamic> values) {
    if (template == null || template.isEmpty) return '';
    var out = template;
    values.forEach((key, value) {
      final v = value?.toString() ?? '';
      out = out.replaceAll('{{$key}}', v);
    });
    return out;
  }
}
