// ignore_for_file: deprecated_member_use, depend_on_referenced_packages

import 'package:admin_panel/app/components/network_image_widget.dart';
import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/models/review_model.dart';
import 'package:admin_panel/app/models/user_model.dart';
import 'package:admin_panel/app/modules/restaurant_details/controllers/restaurant_review_controller.dart';
import 'package:admin_panel/app/utils/app_them_data.dart';
import 'package:admin_panel/app/utils/dark_theme_provider.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';
import 'package:admin_panel/app/utils/responsive.dart';
import 'package:admin_panel/widget/empty_state.dart';
import 'package:admin_panel/widget/text_widget.dart';
import 'package:admin_panel/widget/web_pagination.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../../utils/app_colors.dart';

/// Restaurant — Reviews section.
///
/// Renders reviews as a responsive card grid (left) with a polished
/// rating-summary panel (right) instead of the old DataTable + bars.
/// Lives inside `RestaurantDetailsView`'s IndexedStack at index 2.
class RestaurantReviewScreen extends StatelessWidget {
  const RestaurantReviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    final isDark = themeChange.isDarkTheme();
    final isWide = !ResponsiveWidget.isMobile(context);

    return GetX<RestaurantReviewController>(
      init: RestaurantReviewController(),
      builder: (controller) {
        if (controller.isLoading.value) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 56),
            child: Constant.loader(),
          );
        }

        // Materialise the reactive list inside the GetX builder so this
        // widget re-builds when `setPagination` populates it. (Reading
        // `currentPageRestaurantReview` inside a child widget would
        // subscribe the child, not this builder, and the cards never
        // appeared on a fresh open of the tab.)
        final List<ReviewModel> reviews = controller.currentPageRestaurantReview.toList();
        final int totalCount = Constant.restaurantReviewLength ?? 0;

        if (totalCount == 0 && reviews.isEmpty) {
          return EmptyStateView(
            icon: Icons.reviews_rounded,
            title: "No Reviews Yet".tr,
            subtitle:
                "This restaurant hasn't received any customer reviews yet. As soon as a diner rates an order, the review will appear here with their stars and comment.".tr,
            tone: const Color(0xffE6A700),
          );
        }

        final summary = _RatingSummary(
          rating: controller.rating.value,
          totalCount: totalCount,
          buckets: [
            controller.total5Length,
            controller.total4Length,
            controller.total3Length,
            controller.total2Length,
            controller.total1Length,
          ],
          isDark: isDark,
        );

        final reviewList = _ReviewList(
          reviews: reviews,
          isDark: isDark,
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: isWide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 3, child: reviewList),
                          const SizedBox(width: 16),
                          SizedBox(width: 320, child: summary),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          summary,
                          const SizedBox(height: 16),
                          reviewList,
                        ],
                      ),
              ),
            ),
            // Pagination footer.
            Visibility(
              visible: controller.totalPage.value > 1,
              child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: WebPagination(
                      currentPage: controller.currentPage.value,
                      totalPage: controller.totalPage.value,
                      displayItemCount: controller.pageValue("5"),
                      onPageChanged: (page) {
                        controller.currentPage.value = page;
                        controller.setPagination(controller.totalItemPerPage.value);
                      },
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

// =====================================================================
//  RATING SUMMARY PANEL  (right rail / top on mobile)
// =====================================================================
class _RatingSummary extends StatelessWidget {
  final double rating;
  final int totalCount;
  // 5 → 1 stars in that order.
  final List<int> buckets;
  final bool isDark;

  const _RatingSummary({
    required this.rating,
    required this.totalCount,
    required this.buckets,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppThemeData.lynch900 : const Color(0xFFFFF8EE),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xffE6A700).withOpacity(0.25),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Big rating number + stars.
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              TextCustom(
                title: rating.toStringAsFixed(1),
                fontSize: 48,
                fontFamily: FontFamily.bold,
                color: isDark ? AppThemeData.lynch25 : AppThemeData.lynch950,
              ),
              const SizedBox(width: 4),
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: TextCustom(
                  title: "/ 5",
                  fontSize: 16,
                  fontFamily: FontFamily.medium,
                  color: isDark ? AppThemeData.lynch400 : AppThemeData.lynch500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          _starRow(rating: rating, size: 22),
          const SizedBox(height: 8),
          TextCustom(
            title: "$totalCount ${totalCount == 1 ? 'review'.tr : 'reviews'.tr}",
            fontSize: 12,
            fontFamily: FontFamily.medium,
            color: isDark ? AppThemeData.lynch400 : AppThemeData.lynch500,
          ),
          const SizedBox(height: 20),
          // Distribution bars.
          for (int i = 0; i < 5; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _distributionRow(
                star: 5 - i,
                count: buckets[i],
                total: totalCount,
              ),
            ),
        ],
      ),
    );
  }

  Widget _distributionRow({required int star, required int count, required int total}) {
    final double pct = total == 0 ? 0 : count / total;
    return Row(
      children: [
        // Star number + icon.
        SizedBox(
          width: 28,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextCustom(
                title: "$star",
                fontSize: 13,
                fontFamily: FontFamily.bold,
                color: isDark ? AppThemeData.lynch200 : AppThemeData.lynch700,
              ),
              const SizedBox(width: 2),
              const Icon(Icons.star_rounded, size: 13, color: Color(0xffE6A700)),
            ],
          ),
        ),
        const SizedBox(width: 8),
        // Bar.
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Stack(
              children: [
                Container(
                  height: 8,
                  color: isDark ? AppThemeData.lynch800 : const Color(0xffEFE3C5),
                ),
                FractionallySizedBox(
                  widthFactor: pct,
                  child: Container(
                    height: 8,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xffFFB800), Color(0xffE6A700)],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        // Count label.
        SizedBox(
          width: 32,
          child: TextCustom(
            title: "$count",
            fontSize: 12,
            fontFamily: FontFamily.medium,
            color: isDark ? AppThemeData.lynch400 : AppThemeData.lynch500,
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }
}

// =====================================================================
//  REVIEW CARD LIST  (left / below summary on mobile)
// =====================================================================
class _ReviewList extends StatelessWidget {
  final List<ReviewModel> reviews;
  final bool isDark;

  const _ReviewList({required this.reviews, required this.isDark});

  @override
  Widget build(BuildContext context) {
    if (reviews.isEmpty) {
      // Total count says > 0 but the current page is empty — likely a
      // pagination edge case; just leave the slot empty rather than
      // showing the full empty state and confusing the user.
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final r in reviews)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _ReviewCard(review: r, isDark: isDark),
          ),
      ],
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final ReviewModel review;
  final bool isDark;

  const _ReviewCard({required this.review, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final double rating = double.tryParse(review.rating ?? "0") ?? 0;
    final String comment = (review.comment ?? "").trim();
    final String orderShort = (review.orderId ?? "").length >= 4
        ? "#${review.orderId!.substring(0, 4)}"
        : "—";
    final String dateLabel = review.date == null
        ? "—"
        : DateFormat('dd MMM yyyy, hh:mm a').format(review.date!.toDate());

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppThemeData.primaryBlack : AppThemeData.primaryWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppThemeData.lynch800 : AppThemeData.lynch100,
          width: 1,
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Customer avatar — falls back to initials when there's
              // no profile image, so the cards always feel "human".
              FutureBuilder<UserModel?>(
                future: FireStoreUtils.getCustomerByCustomerID(review.customerId.toString()),
                builder: (context, snapshot) {
                  final UserModel? user = snapshot.data;
                  return _CustomerAvatar(user: user, isDark: isDark);
                },
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FutureBuilder<UserModel?>(
                      future: FireStoreUtils.getCustomerByCustomerID(review.customerId.toString()),
                      builder: (context, snapshot) {
                        final user = snapshot.data;
                        final name = (user?.firstName ?? "").isEmpty
                            ? "Anonymous".tr
                            : ("${user!.firstName ?? ''} ${user.lastName ?? ''}").trim();
                        return TextCustom(
                          title: name,
                          fontSize: 14,
                          fontFamily: FontFamily.bold,
                          color: isDark ? AppThemeData.lynch25 : AppThemeData.lynch950,
                          maxLine: 1,
                          textOverflow: TextOverflow.ellipsis,
                        );
                      },
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        _starRow(rating: rating, size: 14),
                        TextCustom(
                          title: rating.toStringAsFixed(1),
                          fontSize: 12,
                          fontFamily: FontFamily.bold,
                          color: const Color(0xffE6A700),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: isDark ? AppThemeData.lynch800 : AppThemeData.lynch100,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: TextCustom(
                            title: orderShort,
                            fontSize: 11,
                            fontFamily: FontFamily.bold,
                            color: isDark ? AppThemeData.lynch200 : AppThemeData.lynch700,
                          ),
                        ),
                        TextCustom(
                          title: "•",
                          fontSize: 11,
                          color: isDark ? AppThemeData.lynch500 : AppThemeData.lynch400,
                        ),
                        TextCustom(
                          title: dateLabel,
                          fontSize: 11,
                          fontFamily: FontFamily.medium,
                          color: isDark ? AppThemeData.lynch400 : AppThemeData.lynch500,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (comment.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark ? AppThemeData.lynch900 : AppThemeData.lynch50,
                borderRadius: BorderRadius.circular(10),
                border: Border(
                  left: BorderSide(
                    color: AppThemeData.primary500.withOpacity(0.55),
                    width: 3,
                  ),
                ),
              ),
              child: TextCustom(
                title: comment,
                fontSize: 13,
                fontFamily: FontFamily.regular,
                color: isDark ? AppThemeData.lynch100 : AppThemeData.lynch800,
                maxLine: 5,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CustomerAvatar extends StatelessWidget {
  final UserModel? user;
  final bool isDark;

  const _CustomerAvatar({required this.user, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final image = user?.profilePic ?? "";
    final initials = _initialsFor(user);
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: AppThemeData.primary500.withOpacity(isDark ? 0.30 : 0.18),
        shape: BoxShape.circle,
      ),
      clipBehavior: Clip.antiAlias,
      child: image.isNotEmpty
          ? NetworkImageWidget(
              imageUrl: image,
              height: 44,
              width: 44,
              fit: BoxFit.cover,
            )
          : Center(
              child: TextCustom(
                title: initials,
                fontSize: 16,
                fontFamily: FontFamily.bold,
                color: AppThemeData.primary500,
              ),
            ),
    );
  }

  String _initialsFor(UserModel? user) {
    if (user == null) return "?";
    final first = (user.firstName ?? "").trim();
    final last = (user.lastName ?? "").trim();
    if (first.isEmpty && last.isEmpty) return "?";
    final f = first.isNotEmpty ? first[0] : '';
    final l = last.isNotEmpty ? last[0] : '';
    return (f + l).toUpperCase();
  }
}

// =====================================================================
//  Helper — coloured stars given a rating value (e.g. 4.3 → 4 full + 1 half).
// =====================================================================
Widget _starRow({required double rating, double size = 16}) {
  const Color tone = Color(0xffE6A700);
  final List<Widget> stars = [];
  for (int i = 1; i <= 5; i++) {
    IconData icon;
    if (rating >= i) {
      icon = Icons.star_rounded;
    } else if (rating >= i - 0.5) {
      icon = Icons.star_half_rounded;
    } else {
      icon = Icons.star_outline_rounded;
    }
    stars.add(Icon(icon, color: tone, size: size));
  }
  return Row(mainAxisSize: MainAxisSize.min, children: stars);
}
