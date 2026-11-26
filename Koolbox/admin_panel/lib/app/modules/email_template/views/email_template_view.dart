// ignore_for_file: must_be_immutable, deprecated_member_use, use_build_context_synchronously, avoid_web_libraries_in_flutter

// dart:html + dart:ui_web are web-only (this admin panel runs on
// Flutter Web). They power the live HTML preview iframe inside the
// edit dialog.
import 'dart:html' as html;
import 'dart:ui_web' as ui_web;

import 'package:admin_panel/app/components/custom_button.dart';
import 'package:admin_panel/app/components/custom_text_form_field.dart';
import 'package:admin_panel/app/components/dialog_box.dart';
import 'package:admin_panel/app/components/menu_widget.dart';
import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/constant/show_toast.dart';
import 'package:admin_panel/app/models/email_template_model.dart';
import 'package:admin_panel/app/utils/app_colors.dart';
import 'package:admin_panel/app/utils/app_them_data.dart';
import 'package:admin_panel/app/utils/dark_theme_provider.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';
import 'package:admin_panel/app/utils/responsive.dart';
import 'package:admin_panel/widget/common_ui.dart';
import 'package:admin_panel/widget/empty_state.dart';
import 'package:admin_panel/widget/global_widgets.dart';
import 'package:admin_panel/widget/screen_header_card.dart';
import 'package:admin_panel/widget/text_widget.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import '../controllers/email_template_controller.dart';

/// Email Templates — fully responsive admin screen.
///
/// Layout:
///   1. Breadcrumb header (Dashboard / Email Templates)
///   2. Responsive grid of template cards — each card surfaces type
///      icon, type label, subject preview, status pill + toggle, and
///      a clear "Edit" action.
///
/// Breakpoints:
///   mobile  (< 700)         → 1-col grid
///   tablet  (700–1099)      → 2-col grid
///   desktop (≥ 1100)        → 3-col grid
class EmailTemplateView extends GetView<EmailTemplateController> {
  const EmailTemplateView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    final isDark = themeChange.isDarkTheme();

    return GetX<EmailTemplateController>(
      init: EmailTemplateController(),
      builder: (controller) {
        return Scaffold(
          backgroundColor: isDark ? AppThemeData.lynch950 : AppThemeData.lynch50,
          appBar: CommonUI.appBarCustom(
            themeChange: themeChange,
            scaffoldKey: controller.scaffoldKeyDrawer,
            context: context,
          ),
          drawer: Drawer(
            width: 270,
            backgroundColor: isDark ? AppThemeData.primaryBlack : AppThemeData.primaryWhite,
            child: const MenuWidget(isDrawer: true),
          ),
          body: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (ResponsiveWidget.isDesktop(context)) const MenuWidget(),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ScreenHeaderCard(
                        title: controller.title.value,
                        icon: Icons.mail_outline_rounded,
                      ),
                      spaceH(height: 16),
                      if (controller.isLoading.value)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 64),
                          child: Constant.loader(),
                        )
                      else if (controller.emailTemplatesList.isEmpty)
                        EmptyStateView(
                          icon: Icons.mark_email_unread_rounded,
                          title: "No Email Templates Yet".tr,
                          subtitle:
                              "Default templates are seeded automatically the first time you visit this screen. If none have appeared, try refreshing — or check the email-templates Firestore collection."
                                  .tr,
                          tone: AppThemeData.primary500,
                        )
                      else
                        _grid(context, themeChange, controller),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ====================================================================
  //  RESPONSIVE  GRID
  // ====================================================================
  Widget _grid(
    BuildContext context,
    DarkThemeProvider themeChange,
    EmailTemplateController controller,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // 1 col under 700, 2 cols under 1100, 3 cols above.
        final int cols = constraints.maxWidth < 700
            ? 1
            : constraints.maxWidth < 1100
                ? 2
                : 3;
        const double gap = 16;
        final double cardWidth = (constraints.maxWidth - gap * (cols - 1)) / cols;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: controller.emailTemplatesList
              .map((template) => SizedBox(
                    width: cardWidth,
                    child: _templateCard(context, themeChange, controller, template),
                  ))
              .toList(),
        );
      },
    );
  }

  Widget _templateCard(
    BuildContext context,
    DarkThemeProvider themeChange,
    EmailTemplateController controller,
    EmailTemplateModel template,
  ) {
    final isDark = themeChange.isDarkTheme();
    final meta = _typeMeta(template.type);
    final canEdit = Constant.checkPermission("Email Templates", "isUpdate");
    final isActive = template.status ?? false;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppThemeData.primaryBlack : AppThemeData.primaryWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppThemeData.lynch800 : AppThemeData.lynch100,
          width: 1,
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Soft tinted top strip with icon + status pill so each card
          // can be identified at a glance.
          Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  meta.tone.withOpacity(isDark ? 0.25 : 0.14),
                  meta.tone.withOpacity(isDark ? 0.10 : 0.04),
                ],
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: meta.tone.withOpacity(isDark ? 0.32 : 0.18),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Icon(meta.icon, size: 22, color: meta.tone),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextCustom(
                        title: meta.label,
                        fontSize: 15,
                        fontFamily: FontFamily.bold,
                        color: isDark ? AppThemeData.lynch25 : AppThemeData.lynch950,
                        maxLine: 1,
                        textOverflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      TextCustom(
                        title: template.type ?? "",
                        fontSize: 11,
                        fontFamily: FontFamily.medium,
                        color: isDark ? AppThemeData.lynch400 : AppThemeData.lynch500,
                        maxLine: 1,
                      ),
                    ],
                  ),
                ),
                _statusPill(isActive: isActive),
              ],
            ),
          ),
          // Body — subject preview + a small variable hint row.
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                TextCustom(
                  title: "Subject".tr,
                  fontSize: 11,
                  fontFamily: FontFamily.medium,
                  color: isDark ? AppThemeData.lynch400 : AppThemeData.lynch500,
                ),
                const SizedBox(height: 4),
                TextCustom(
                  title: (template.subject ?? "").isEmpty ? "—" : template.subject!,
                  fontSize: 14,
                  fontFamily: FontFamily.medium,
                  color: isDark ? AppThemeData.lynch100 : AppThemeData.lynch800,
                  maxLine: 2,
                  textOverflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),
                if (meta.placeholders.isNotEmpty) ...[
                  TextCustom(
                    title: "Variables".tr,
                    fontSize: 11,
                    fontFamily: FontFamily.medium,
                    color: isDark ? AppThemeData.lynch400 : AppThemeData.lynch500,
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: meta.placeholders.take(4).map((p) => _variableChip(name: p, isDark: isDark)).toList(),
                  ),
                ],
              ],
            ),
          ),
          // Divider + footer with status toggle and Edit button.
          Container(
            height: 1,
            color: isDark ? AppThemeData.lynch800 : AppThemeData.lynch100,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
            child: Row(
              children: [
                Transform.scale(
                  scale: 0.85,
                  child: CupertinoSwitch(
                    activeTrackColor: AppThemeData.primary500,
                    value: isActive,
                    onChanged: (value) async {
                      if (Constant.isDemo) {
                        DialogBox.demoDialogBox();
                        return;
                      }
                      if (!canEdit) {
                        ShowToastDialog.errorToast("You don't have permission to perform this action".tr);
                        return;
                      }
                      template.status = value;
                      await FireStoreUtils.updateEmailTemplate(template);
                      controller.getData();
                    },
                  ),
                ),
                const SizedBox(width: 4),
                TextCustom(
                  title: isActive ? "Active".tr : "Inactive".tr,
                  fontSize: 12,
                  fontFamily: FontFamily.medium,
                  color: isActive ? const Color(0xff2CA344) : (isDark ? AppThemeData.lynch400 : AppThemeData.lynch500),
                ),
                const Spacer(),
                if (canEdit)
                  Material(
                    color: meta.tone.withOpacity(isDark ? 0.22 : 0.12),
                    borderRadius: BorderRadius.circular(10),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () {
                        controller.subjectController.value.text = template.subject ?? '';
                        controller.htmlEditorController.value.setText(template.body ?? '');
                        showDialog(
                          context: context,
                          builder: (context) => EmailTemplateDialog(template: template),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.edit_rounded, size: 14, color: meta.tone),
                            const SizedBox(width: 6),
                            TextCustom(
                              title: "Edit".tr,
                              fontSize: 12,
                              fontFamily: FontFamily.bold,
                              color: meta.tone,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusPill({required bool isActive}) {
    final tone = isActive ? const Color(0xff2CA344) : const Color(0xff8695AA);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: tone.withOpacity(0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: tone.withOpacity(0.30), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: tone, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          TextCustom(
            title: isActive ? "Active".tr : "Inactive".tr,
            fontSize: 11,
            fontFamily: FontFamily.bold,
            color: tone,
          ),
        ],
      ),
    );
  }

  Widget _variableChip({required String name, required bool isDark}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppThemeData.primary500.withOpacity(0.08),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppThemeData.primary500.withOpacity(0.18), width: 1),
      ),
      child: TextCustom(
        title: "{{$name}}",
        fontSize: 11,
        fontFamily: FontFamily.medium,
        color: AppThemeData.primary500,
      ),
    );
  }
}

/// Per-template metadata — icon + readable label + brand tone +
/// expected `{{placeholder}}` list. Centralised here so both the card
/// surface and the edit dialog stay in sync.
class _TemplateMeta {
  final IconData icon;
  final String label;
  final Color tone;
  final List<String> placeholders;

  const _TemplateMeta({
    required this.icon,
    required this.label,
    required this.tone,
    this.placeholders = const [],
  });
}

_TemplateMeta _typeMeta(String? type) {
  switch (type) {
    case 'signup':
      return _TemplateMeta(
        icon: Icons.person_add_alt_rounded,
        label: "Sign up".tr,
        tone: const Color(0xff7338B3),
        placeholders: const ['name', 'app_name'],
      );
    case 'wallet_topup':
      return _TemplateMeta(
        icon: Icons.account_balance_wallet_rounded,
        label: "Wallet Top-up".tr,
        tone: const Color(0xff0CB9C1),
        placeholders: const ['name', 'amount', 'balance', 'app_name'],
      );
    case 'restaurant_added':
      return _TemplateMeta(
        icon: Icons.storefront_rounded,
        label: "Restaurant Added".tr,
        tone: const Color(0xff14B8A6),
        placeholders: const [
          'name',
          'restaurant_name',
          'restaurant_address',
          'restaurant_phone',
          'opening_hours',
          'app_name',
        ],
      );
    case 'order_delivered':
      return _TemplateMeta(
        icon: Icons.local_shipping_rounded,
        label: "Order Delivered".tr,
        tone: const Color(0xff2CA344),
        placeholders: const [
          'name',
          'order_id',
          'restaurant_name',
          'total_amount',
          'delivery_address',
          'app_name',
        ],
      );
    case 'order_confirmed':
      return _TemplateMeta(
        icon: Icons.receipt_long_rounded,
        label: "Order Confirmed".tr,
        tone: const Color(0xff0479C7),
        placeholders: const [
          'name',
          'order_id',
          'restaurant_name',
          'items',
          'sub_total',
          'discount',
          'tax_list',
          'delivery_charge',
          'total_amount',
          'delivery_type',
          'delivery_address',
          'delivery_instruction',
          'payment_type',
          'payment_status',
          'transaction_id',
          'order_date',
          'order_status',
          'app_name',
        ],
      );
    case 'withdraw_request':
      return _TemplateMeta(
        icon: Icons.payments_rounded,
        label: "Withdrawal Request".tr,
        tone: const Color(0xffE6A700),
        placeholders: const ['name', 'amount', 'app_name'],
      );
    case 'withdraw_request_admin':
      return _TemplateMeta(
        icon: Icons.admin_panel_settings_rounded,
        label: "Withdrawal Request (Admin)".tr,
        tone: const Color(0xffE65A1A),
        placeholders: const ['name', 'user_type', 'user_name', 'amount', 'request_date', 'app_name'],
      );
    case 'withdraw_complete':
      return _TemplateMeta(
        icon: Icons.task_alt_rounded,
        label: "Withdrawal Approved".tr,
        tone: const Color(0xff2CA344),
        placeholders: const ['name', 'amount', 'app_name'],
      );
    case 'refer_and_earn':
      return _TemplateMeta(
        icon: Icons.card_giftcard_rounded,
        label: "Refer & Earn".tr,
        tone: const Color(0xffE65A1A),
        placeholders: const ['name', 'referral_name', 'amount', 'app_name'],
      );
    default:
      return _TemplateMeta(
        icon: Icons.email_rounded,
        label: type ?? "—",
        tone: AppThemeData.primary500,
      );
  }
}

// =====================================================================
//  EDIT  DIALOG  —  redesigned (side-by-side editor + live preview)
// =====================================================================
class EmailTemplateDialog extends StatefulWidget {
  final EmailTemplateModel template;

  const EmailTemplateDialog({super.key, required this.template});

  @override
  State<EmailTemplateDialog> createState() => _EmailTemplateDialogState();
}

class _EmailTemplateDialogState extends State<EmailTemplateDialog> {
  /// Unique view-type for the embedded preview iframe — generated per
  /// dialog instance so multiple opens don't collide on the registry.
  late final String _previewViewType;

  /// Plain code-view editor for the HTML body. Replaces the previous
  /// WYSIWYG editor — admins now see and tweak raw HTML directly,
  /// while the right pane shows the rendered result.
  late final TextEditingController _bodyController;

  /// Shared ScrollController so the wrapping `Scrollbar` and the
  /// `TextField` agree on which `ScrollPosition` to paint against.
  /// Without it, the Scrollbar tries to use the ambient
  /// `PrimaryScrollController` and throws the "no ScrollPosition
  /// attached" error.
  late final ScrollController _bodyScrollController;

  /// Reference kept so the editor's `onChanged` callback can re-write
  /// the iframe's `srcdoc` without re-registering a new factory on
  /// every keystroke.
  html.IFrameElement? _previewIframe;

  /// Current HTML being previewed. Held in state so the manual refresh
  /// button can re-sync the right pane on demand.
  String _currentPreviewHtml = '';

  @override
  void initState() {
    super.initState();
    _bodyController = TextEditingController(text: widget.template.body ?? '');
    _bodyScrollController = ScrollController();
    _currentPreviewHtml = widget.template.body ?? '';
    _previewViewType = 'email-template-preview-${DateTime.now().microsecondsSinceEpoch}';
    // Register the iframe factory once for this dialog. The factory
    // returns an iframe whose `srcdoc` we update later as the editor
    // content changes.
    // ignore: undefined_prefixed_name, avoid_dynamic_calls
    ui_web.platformViewRegistry.registerViewFactory(_previewViewType, (int viewId) {
      final iframe = html.IFrameElement()
        ..style.border = 'none'
        ..style.width = '100%'
        ..style.height = '100%'
        ..style.background = '#ffffff'
        ..srcdoc = _currentPreviewHtml;
      _previewIframe = iframe;
      return iframe;
    });
  }

  @override
  void dispose() {
    _bodyController.dispose();
    _bodyScrollController.dispose();
    super.dispose();
  }

  /// Sync the iframe preview to whatever's currently in the code editor.
  void _refreshPreview() {
    final body = _bodyController.text;
    if (_previewIframe != null) {
      _previewIframe!.srcdoc = body;
    }
    setState(() => _currentPreviewHtml = body);
  }

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    final isDark = themeChange.isDarkTheme();
    final meta = _typeMeta(widget.template.type);
    final width = MediaQuery.of(context).size.width;
    final dialogWidth = width < 700
        ? width * 0.95
        : width < 1100
            ? width * 0.92
            : width < 1500
                ? 1200.0
                : 1400.0;

    return GetX<EmailTemplateController>(
      init: EmailTemplateController(),
      builder: (controller) {
        // Hydrate the subject controller; the body lives in the local
        // `_bodyController` (initialised once in `initState`) so the
        // shared `htmlEditorController` is no longer touched here.
        if ((widget.template.id ?? '').isNotEmpty) {
          controller.subjectController.value.text = widget.template.subject ?? '';
        }
        return Dialog(
          backgroundColor: isDark ? AppThemeData.lynch950 : AppThemeData.lynch50,
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(14.0))),
          alignment: Alignment.center,
          insetPadding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: dialogWidth,
              maxHeight: MediaQuery.of(context).size.height * 0.92,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _dialogHeader(context, themeChange, meta),
                Flexible(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                    child: _dialogBody(context, themeChange, controller, meta),
                  ),
                ),
                _dialogFooter(context, themeChange, controller),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _dialogHeader(BuildContext context, DarkThemeProvider themeChange, _TemplateMeta meta) {
    final isDark = themeChange.isDarkTheme();
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 14, 18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            meta.tone.withOpacity(isDark ? 0.30 : 0.16),
            meta.tone.withOpacity(isDark ? 0.10 : 0.04),
          ],
        ),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(14),
          topRight: Radius.circular(14),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: meta.tone.withOpacity(isDark ? 0.32 : 0.20),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(child: Icon(meta.icon, color: meta.tone, size: 22)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                TextCustom(
                  title: "Edit Template".tr,
                  fontSize: 12,
                  fontFamily: FontFamily.medium,
                  color: isDark ? AppThemeData.lynch300 : AppThemeData.lynch500,
                ),
                const SizedBox(height: 2),
                TextCustom(
                  title: meta.label,
                  fontSize: 18,
                  fontFamily: FontFamily.bold,
                  color: isDark ? AppThemeData.lynch25 : AppThemeData.lynch950,
                  maxLine: 1,
                  textOverflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: "Close".tr,
            onPressed: () => Navigator.pop(context),
            icon: Icon(
              Icons.close_rounded,
              color: isDark ? AppThemeData.lynch200 : AppThemeData.lynch700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _dialogBody(
    BuildContext context,
    DarkThemeProvider themeChange,
    EmailTemplateController controller,
    _TemplateMeta meta,
  ) {
    final isDark = themeChange.isDarkTheme();
    final isWide = MediaQuery.of(context).size.width >= 900;

    final editor = _editorPane(context, themeChange, controller, meta);
    final preview = _previewPane(themeChange, controller);

    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomTextFormField(
            title: "Subject".tr,
            hintText: "Enter Subject".tr,
            controller: controller.subjectController.value,
          ),
          const SizedBox(height: 16),
          if (meta.placeholders.isNotEmpty) _variablesPanel(meta: meta, isDark: isDark),
          if (meta.placeholders.isNotEmpty) const SizedBox(height: 16),
          isWide
              ? IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: editor),
                      const SizedBox(width: 16),
                      Expanded(child: preview),
                    ],
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    editor,
                    const SizedBox(height: 16),
                    preview,
                  ],
                ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _editorPane(
    BuildContext context,
    DarkThemeProvider themeChange,
    EmailTemplateController controller,
    _TemplateMeta meta,
  ) {
    final isDark = themeChange.isDarkTheme();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Plain header — no toolbar buttons. The previous Undo / Reset
        // / Toggle-code-view actions were removed because the editor
        // now is a raw HTML code field, not a WYSIWYG one.
        Row(
          children: [
            Icon(
              Icons.code_rounded,
              size: 16,
              color: isDark ? AppThemeData.lynch200 : AppThemeData.lynch700,
            ),
            const SizedBox(width: 6),
            TextCustom(
              title: "HTML Body".tr,
              fontSize: 14,
              fontFamily: FontFamily.bold,
              color: isDark ? AppThemeData.lynch25 : AppThemeData.lynch950,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          height: 0.55.sh,
          decoration: BoxDecoration(
            color: isDark ? AppThemeData.lynch900 : const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDark ? AppThemeData.lynch800 : AppThemeData.lynch200,
              width: 1,
            ),
          ),
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          // Both the Scrollbar and the TextField share the same
          // ScrollController so the bar has a real ScrollPosition to
          // attach to (otherwise it tries to use the ambient
          // PrimaryScrollController and asserts).
          child: Scrollbar(
            controller: _bodyScrollController,
            thumbVisibility: true,
            child: TextField(
              controller: _bodyController,
              scrollController: _bodyScrollController,
              maxLines: null,
              expands: true,
              keyboardType: TextInputType.multiline,
              textAlignVertical: TextAlignVertical.top,
              style: TextStyle(
                // Code-friendly typography — monospace + tight leading
                // so HTML blocks read like source code.
                fontFamily: 'Courier New',
                fontSize: 13,
                height: 1.5,
                color: isDark ? AppThemeData.lynch100 : AppThemeData.lynch950,
              ),
              decoration: InputDecoration(
                isCollapsed: true,
                border: InputBorder.none,
                hintText: "<!doctype html>\n<html>\n  <body>...</body>\n</html>",
                hintStyle: TextStyle(
                  fontFamily: 'Courier New',
                  fontSize: 13,
                  color: isDark ? AppThemeData.lynch500 : AppThemeData.lynch400,
                ),
              ),
              // Auto-sync the preview pane on each keystroke. Cheap
              // because we're just re-writing the iframe srcdoc.
              onChanged: (changed) {
                if (_previewIframe != null) {
                  _previewIframe!.srcdoc = changed;
                }
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _previewPane(DarkThemeProvider themeChange, EmailTemplateController controller) {
    final isDark = themeChange.isDarkTheme();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Icon(Icons.visibility_rounded, size: 16, color: isDark ? AppThemeData.lynch200 : AppThemeData.lynch700),
            const SizedBox(width: 6),
            TextCustom(
              title: "Live Preview".tr,
              fontSize: 14,
              fontFamily: FontFamily.bold,
              color: isDark ? AppThemeData.lynch25 : AppThemeData.lynch950,
            ),
            const Spacer(),
            _editorActionButton(
              icon: Icons.sync_rounded,
              tooltip: "Refresh preview".tr,
              isDark: isDark,
              onTap: _refreshPreview,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          height: 0.55.sh,
          decoration: BoxDecoration(
            color: AppThemeData.primaryWhite,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDark ? AppThemeData.lynch800 : AppThemeData.lynch200,
              width: 1,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: HtmlElementView(viewType: _previewViewType),
        ),
      ],
    );
  }

  Widget _variablesPanel({required _TemplateMeta meta, required bool isDark}) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: AppThemeData.primary500.withOpacity(isDark ? 0.10 : 0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppThemeData.primary500.withOpacity(0.20),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(Icons.code_rounded, size: 14, color: isDark ? AppThemeData.lynch200 : AppThemeData.lynch700),
              const SizedBox(width: 6),
              TextCustom(
                title: "Available variables".tr,
                fontSize: 12,
                fontFamily: FontFamily.bold,
                color: isDark ? AppThemeData.lynch200 : AppThemeData.lynch700,
              ),
              const SizedBox(width: 8),
              TextCustom(
                title: "(tap to copy)",
                fontSize: 11,
                fontFamily: FontFamily.regular,
                color: isDark ? AppThemeData.lynch400 : AppThemeData.lynch500,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: meta.placeholders.map((p) {
              return InkWell(
                borderRadius: BorderRadius.circular(6),
                onTap: () {
                  Clipboard.setData(ClipboardData(text: "{{$p}}"));
                  ShowToastDialog.successToast("{{$p}} copied");
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppThemeData.primary500.withOpacity(0.10),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: AppThemeData.primary500.withOpacity(0.22),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextCustom(
                        title: "{{$p}}",
                        fontSize: 11,
                        fontFamily: FontFamily.bold,
                        color: AppThemeData.primary500,
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.copy_rounded, size: 11, color: AppThemeData.primary500),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _editorActionButton({
    required IconData icon,
    required String tooltip,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: isDark ? AppThemeData.lynch900 : AppThemeData.lynch100,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Icon(
              icon,
              size: 16,
              color: isDark ? AppThemeData.lynch200 : AppThemeData.lynch700,
            ),
          ),
        ),
      ),
    );
  }

  Widget _dialogFooter(
    BuildContext context,
    DarkThemeProvider themeChange,
    EmailTemplateController controller,
  ) {
    final isDark = themeChange.isDarkTheme();
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 18),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: isDark ? AppThemeData.lynch800 : AppThemeData.lynch100,
            width: 1,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          CustomButtonWidget(
            title: "Cancel".tr,
            buttonColor: isDark ? AppThemeData.lynch700 : AppThemeData.lynch200,
            textColor: isDark ? AppThemeData.lynch25 : AppThemeData.lynch950,
            onPress: () => Navigator.pop(context),
          ),
          spaceW(),
          CustomButtonWidget(
            title: "Save Changes".tr,
            onPress: () async {
              if (Constant.isDemo) {
                DialogBox.demoDialogBox();
                return;
              }
              if (controller.subjectController.value.text.trim().isEmpty) {
                ShowToastDialog.errorToast("Subject cannot be empty".tr);
                return;
              }
              Constant.waitingLoader();
              // Body comes from the local raw-HTML code editor.
              final updatedBody = _bodyController.text;
              widget.template.subject = controller.subjectController.value.text.trim();
              widget.template.body = updatedBody;
              final success = await FireStoreUtils.updateEmailTemplate(widget.template);
              ShowToastDialog.closeLoader();
              if (success) {
                ShowToastDialog.successToast("Template Updated".tr);
                controller.getData();
                if (context.mounted) Navigator.pop(context);
              } else {
                ShowToastDialog.errorToast("Failed to update template".tr);
              }
            },
          ),
        ],
      ),
    );
  }
}
