import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:go_router/go_router.dart';

import 'package:paper_pen_publishing_house/data/services/external_launcher_service.dart';
import 'package:paper_pen_publishing_house/domain/models/book.dart';
import 'package:paper_pen_publishing_house/domain/models/site_config.dart';
import 'package:paper_pen_publishing_house/ui/core/state/enquiry_bag_controller.dart';
import 'package:paper_pen_publishing_house/ui/core/theme/app_colors.dart';
import 'package:paper_pen_publishing_house/ui/core/widgets/paper_pen_emblem.dart';
import 'package:paper_pen_publishing_house/ui/core/widgets/responsive_layout.dart';

/// Shared application navigation bar, semantic landmarks, enquiry bag drawer, and footer.
class SiteShell extends StatelessWidget {
  /// Creates a [SiteShell].
  const SiteShell({
    super.key,
    required this.currentPath,
    required this.siteConfig,
    required this.enquiryBag,
    required this.launcher,
    required this.body,
  });

  final String currentPath;
  final SiteConfig siteConfig;
  final EnquiryBagController enquiryBag;
  final ExternalLauncherService launcher;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isDesktopNav = width >= AppBreakpoints.desktop;

    return Scaffold(
      backgroundColor: AppColors.warmIvory,
      endDrawer: !isDesktopNav
          ? _MobileNavigationDrawer(
              currentPath: currentPath,
              enquiryBag: enquiryBag,
              onOpenBag: () => showEnquiryBagDialog(
                context: context,
                bag: enquiryBag,
                siteConfig: siteConfig,
                launcher: launcher,
              ),
            )
          : null,
      body: Column(
        children: [
          Semantics(
            container: true,
            role: SemanticsRole.navigation,
            label: 'Primary navigation',
            child: FocusTraversalGroup(
              child: _StickyHeaderBar(
                currentPath: currentPath,
                isDesktopNav: isDesktopNav,
                enquiryBag: enquiryBag,
                onOpenBag: () => showEnquiryBagDialog(
                  context: context,
                  bag: enquiryBag,
                  siteConfig: siteConfig,
                  launcher: launcher,
                ),
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    container: true,
                    role: SemanticsRole.main,
                    child: FocusTraversalGroup(child: body),
                  ),
                  Semantics(
                    container: true,
                    role: SemanticsRole.contentInfo,
                    child: FocusTraversalGroup(
                      child: SiteFooter(
                        siteConfig: siteConfig,
                        launcher: launcher,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StickyHeaderBar extends StatelessWidget {
  const _StickyHeaderBar({
    required this.currentPath,
    required this.isDesktopNav,
    required this.enquiryBag,
    required this.onOpenBag,
  });

  final String currentPath;
  final bool isDesktopNav;
  final EnquiryBagController enquiryBag;
  final VoidCallback onOpenBag;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isUltraCompact = width < 420;
    final isCompact = width < AppBreakpoints.tablet;

    return Material(
      color: AppColors.paperWhite.withValues(alpha: 0.96),
      child: Container(
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.borderSand)),
        ),
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: ResponsiveContainer(
          child: Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Semantics(
                    link: true,
                    label: 'Paper Pen Publishing House home',
                    excludeSemantics: true,
                    child: InkWell(
                      onTap: () => context.go('/'),
                      borderRadius: BorderRadius.circular(8),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 44),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: BrandWordmark(
                            showSubtitle: false,
                            emblemSize: isUltraCompact
                                ? 28
                                : isCompact
                                ? 32
                                : 38,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              if (isDesktopNav) ...[
                _NavLink(
                  label: 'Home',
                  active: currentPath == '/',
                  onTap: () => context.go('/'),
                ),
                _NavLink(
                  label: 'Explore Books',
                  active: currentPath.startsWith('/books'),
                  onTap: () => context.go('/books'),
                ),
                _NavLink(
                  label: 'Book Fairs',
                  active: currentPath == '/fairs',
                  onTap: () => context.go('/fairs'),
                ),
                _NavLink(
                  label: 'Our Story',
                  active: currentPath == '/story',
                  onTap: () => context.go('/story'),
                ),
                _NavLink(
                  label: 'Contact',
                  active: currentPath == '/contact',
                  onTap: () => context.go('/contact'),
                ),
                const SizedBox(width: 10),
              ],
              ListenableBuilder(
                listenable: enquiryBag,
                builder: (context, _) {
                  final count = enquiryBag.totalCount;
                  final buttonLabel = isUltraCompact
                      ? (count > 0 ? '$count' : '')
                      : isCompact
                      ? (count > 0 ? '$count' : 'List')
                      : (count > 0 ? 'Enquiry List ($count)' : 'Enquiry List');
                  return Semantics(
                    button: true,
                    liveRegion: true,
                    label: count > 0
                        ? 'Open Book Enquiry List, $count books selected'
                        : 'Open Book Enquiry List, empty',
                    excludeSemantics: true,
                    child: Tooltip(
                      message: 'Open Book Enquiry List',
                      child: OutlinedButton(
                        onPressed: onOpenBag,
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.symmetric(
                            horizontal: isUltraCompact
                                ? 10
                                : isCompact
                                ? 12
                                : 14,
                            vertical: 10,
                          ),
                          minimumSize: const Size(44, 44),
                          side: BorderSide(
                            color: count > 0
                                ? AppColors.deepBurgundy
                                : AppColors.borderInteractive,
                          ),
                          backgroundColor: count > 0
                              ? AppColors.mutedRoseSoft
                              : AppColors.warmIvory,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.menu_book_rounded, size: 16),
                            if (buttonLabel.isNotEmpty) ...[
                              const SizedBox(width: 6),
                              Text(
                                buttonLabel,
                                style: const TextStyle(fontSize: 13),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
              if (!isDesktopNav) ...[
                const SizedBox(width: 6),
                Builder(
                  builder: (scaffoldContext) => IconButton(
                    tooltip: 'Open navigation menu',
                    onPressed: () =>
                        Scaffold.of(scaffoldContext).openEndDrawer(),
                    icon: const Icon(
                      Icons.menu_rounded,
                      color: AppColors.charcoal,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _NavLink extends StatelessWidget {
  const _NavLink({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Semantics(
        selected: active,
        link: true,
        child: TextButton(
          onPressed: onTap,
          style: TextButton.styleFrom(
            foregroundColor:
                active ? AppColors.deepBurgundy : AppColors.charcoal,
            minimumSize: const Size(44, 44),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            backgroundColor:
                active ? AppColors.mutedRoseSoft : Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
              side: active
                  ? BorderSide(
                      color: AppColors.deepBurgundy.withValues(alpha: 0.35),
                    )
                  : BorderSide.none,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class _MobileNavigationDrawer extends StatelessWidget {
  const _MobileNavigationDrawer({
    required this.currentPath,
    required this.enquiryBag,
    required this.onOpenBag,
  });

  final String currentPath;
  final EnquiryBagController enquiryBag;
  final VoidCallback onOpenBag;

  @override
  Widget build(BuildContext context) {
    void goTo(String path) {
      Navigator.of(context).pop();
      context.go(path);
    }

    return Drawer(
      backgroundColor: AppColors.warmIvory,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const BrandWordmark(
                emblemSize: 36,
                allowMultiLine: true,
              ),
              const SizedBox(height: 20),
              const Divider(),
              const SizedBox(height: 12),
              _DrawerNavTile(
                icon: Icons.home_outlined,
                label: 'Home',
                active: currentPath == '/',
                onTap: () => goTo('/'),
              ),
              _DrawerNavTile(
                icon: Icons.auto_stories_outlined,
                label: 'Explore Books',
                active: currentPath.startsWith('/books'),
                onTap: () => goTo('/books'),
              ),
              _DrawerNavTile(
                icon: Icons.storefront_outlined,
                label: 'Book Fairs',
                active: currentPath == '/fairs',
                onTap: () => goTo('/fairs'),
              ),
              _DrawerNavTile(
                icon: Icons.favorite_border_rounded,
                label: 'Our Story',
                active: currentPath == '/story',
                onTap: () => goTo('/story'),
              ),
              _DrawerNavTile(
                icon: Icons.mail_outline_rounded,
                label: 'Contact & FAQ',
                active: currentPath == '/contact',
                onTap: () => goTo('/contact'),
              ),
              const Spacer(),
              ListenableBuilder(
                listenable: enquiryBag,
                builder: (context, _) => SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      Navigator.of(context).pop();
                      onOpenBag();
                    },
                    icon: const Icon(
                      Icons.chat_bubble_outline_rounded,
                      size: 18,
                    ),
                    label: Text(
                      'WhatsApp Enquiry List (${enquiryBag.totalCount})',
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DrawerNavTile extends StatelessWidget {
  const _DrawerNavTile({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: active,
      link: true,
      child: ListTile(
        selected: active,
        selectedTileColor: AppColors.mutedRoseSoft,
        selectedColor: AppColors.deepBurgundy,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        leading: Icon(icon),
        title: Text(
          label,
          style: TextStyle(
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        onTap: onTap,
      ),
    );
  }
}

/// Opens a future-ready WhatsApp Enquiry List sheet (the precursor to online cart).
Future<void> showEnquiryBagDialog({
  required BuildContext context,
  required EnquiryBagController bag,
  required SiteConfig siteConfig,
  required ExternalLauncherService launcher,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.paperWhite,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetContext) {
      return Semantics(
        scopesRoute: true,
        explicitChildNodes: true,
        namesRoute: true,
        role: SemanticsRole.dialog,
        label: 'Your Book Enquiry List',
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.82,
              ),
              child: ListenableBuilder(
                listenable: bag,
                builder: (context, _) {
                  final textTheme = Theme.of(context).textTheme;
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Semantics(
                              header: true,
                              headingLevel: 2,
                              child: Text(
                                'Your Book Enquiry List',
                                style: textTheme.headlineMedium?.copyWith(
                                  fontSize: 22,
                                ),
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Close enquiry list',
                            onPressed: () => Navigator.of(sheetContext).pop(),
                            icon: const Icon(Icons.close_rounded),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Direct online checkout is planned for a future update. Send your selected titles on WhatsApp to confirm live stock and book fair pricing.',
                        style: textTheme.bodySmall,
                      ),
                      const SizedBox(height: 16),
                      if (bag.items.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: AppColors.warmIvory,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.borderSand),
                          ),
                          child: Column(
                            children: [
                              const ExcludeSemantics(
                                child: Icon(
                                  Icons.menu_book_outlined,
                                  size: 32,
                                  color: AppColors.warmBrown,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'No books added yet',
                                style: textTheme.titleMedium,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Tap the bookmark icon on any book to build a reading list, or message us directly with the book title you are searching for.',
                                textAlign: TextAlign.center,
                                style: textTheme.bodySmall,
                              ),
                            ],
                          ),
                        )
                      else
                        Flexible(
                          child: ListView.separated(
                            shrinkWrap: true,
                            itemCount: bag.items.length,
                            separatorBuilder: (_, _) =>
                                const Divider(height: 16),
                            itemBuilder: (_, index) {
                              final item = bag.items[index];
                              return Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.book.title,
                                          style: textTheme.titleMedium
                                              ?.copyWith(fontSize: 15),
                                        ),
                                        Text(
                                          item.book.author ??
                                              item.book.primaryGenre.label,
                                          style: textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    tooltip:
                                        'Decrease quantity for ${item.book.title}',
                                    onPressed: () => bag.decrement(item.book.id),
                                    icon: const Icon(
                                      Icons.remove_circle_outline_rounded,
                                      size: 20,
                                    ),
                                  ),
                                  Semantics(
                                    container: true,
                                    liveRegion: true,
                                    excludeSemantics: true,
                                    label:
                                        'Quantity ${item.quantity} for ${item.book.title}',
                                    child: Text(
                                      '${item.quantity}',
                                      style: textTheme.labelLarge,
                                    ),
                                  ),
                                  IconButton(
                                    tooltip:
                                        'Increase quantity for ${item.book.title}',
                                    onPressed: () => bag.increment(item.book.id),
                                    icon: const Icon(
                                      Icons.add_circle_outline_rounded,
                                      size: 20,
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          if (bag.items.isNotEmpty) ...[
                            TextButton(
                              onPressed: bag.clear,
                              child: const Text('Clear All'),
                            ),
                            const SizedBox(width: 8),
                          ],
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: () {
                                final msg = bag.buildCombinedWhatsappMessage();
                                launcher.openUri(
                                  siteConfig.buildWhatsappUri(msg),
                                );
                              },
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.whatsappGreen,
                              ),
                              icon: const Icon(
                                Icons.chat_bubble_outline_rounded,
                                size: 18,
                              ),
                              label: Text(
                                bag.items.isEmpty
                                    ? 'Message on WhatsApp'
                                    : 'Send List on WhatsApp',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// Complete Section 11 Footer with brand mission, navigation, categories, contact & legal links.
class SiteFooter extends StatelessWidget {
  /// Creates a [SiteFooter].
  const SiteFooter({
    super.key,
    required this.siteConfig,
    required this.launcher,
  });

  final SiteConfig siteConfig;
  final ExternalLauncherService launcher;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= AppBreakpoints.desktop;
    final isMedium = width >= AppBreakpoints.tablet;

    return Container(
      width: double.infinity,
      color: AppColors.charcoal,
      padding: EdgeInsets.symmetric(vertical: isMedium ? 56 : 40),
      child: ResponsiveContainer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isWide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 4,
                    child: FocusTraversalGroup(
                      child: _buildMissionColumn(textTheme),
                    ),
                  ),
                  const SizedBox(width: 36),
                  Expanded(
                    flex: 2,
                    child: FocusTraversalGroup(
                      child: _buildNavigationColumn(context, textTheme),
                    ),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    flex: 3,
                    child: FocusTraversalGroup(
                      child: _buildCategoriesColumn(context, textTheme),
                    ),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    flex: 3,
                    child: FocusTraversalGroup(
                      child: _buildContactColumn(textTheme),
                    ),
                  ),
                ],
              )
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildMissionColumn(textTheme),
                  const SizedBox(height: 32),
                  Wrap(
                    spacing: 32,
                    runSpacing: 28,
                    children: [
                      ConstrainedBox(
                        constraints: const BoxConstraints(
                          minWidth: 170,
                          maxWidth: 230,
                        ),
                        child: _buildNavigationColumn(context, textTheme),
                      ),
                      ConstrainedBox(
                        constraints: const BoxConstraints(
                          minWidth: 200,
                          maxWidth: 280,
                        ),
                        child: _buildCategoriesColumn(context, textTheme),
                      ),
                      ConstrainedBox(
                        constraints: const BoxConstraints(
                          minWidth: 220,
                          maxWidth: 320,
                        ),
                        child: _buildContactColumn(textTheme),
                      ),
                    ],
                  ),
                ],
              ),
            const SizedBox(height: 36),
            Divider(color: AppColors.paperWhite.withValues(alpha: 0.2)),
            const SizedBox(height: 20),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              runSpacing: 12,
              spacing: 24,
              children: [
                Text(
                  '© ${siteConfig.establishedYear}–2026 ${siteConfig.brandName}. Founded by ${siteConfig.founder} & ${siteConfig.coFounder}.',
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.softCream.withValues(alpha: 0.84),
                  ),
                ),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    _FooterTextLink(
                      label: 'Privacy Policy',
                      onTap: () => context.go('/privacy'),
                    ),
                    ExcludeSemantics(
                      child: Text(
                        '•',
                        style: TextStyle(
                          color: AppColors.softCream.withValues(alpha: 0.55),
                        ),
                      ),
                    ),
                    _FooterTextLink(
                      label: 'Terms and Conditions',
                      onTap: () => context.go('/terms'),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMissionColumn(TextTheme textTheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const BrandWordmark(
          lightText: true,
          showSubtitle: true,
          emblemSize: 40,
          allowMultiLine: true,
        ),
        const SizedBox(height: 16),
        Text(
          'Good books shouldn\'t be a luxury. Bringing stories, self-help, psychology, and Bengali literature closer to every reader across North Bengal book fairs since ${siteConfig.establishedYear}.',
          style: textTheme.bodyMedium?.copyWith(
            color: AppColors.softCream.withValues(alpha: 0.88),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'Operating via book fair stalls across ${siteConfig.primaryFairs.join(", ")} • Online store & permanent shop planned for the future.',
          style: textTheme.bodySmall?.copyWith(
            color: AppColors.softCream.withValues(alpha: 0.78),
          ),
        ),
      ],
    );
  }

  Widget _buildNavigationColumn(BuildContext context, TextTheme textTheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _footerHeading(textTheme, 'Explore'),
        const SizedBox(height: 8),
        _FooterTextLink(label: 'Homepage', onTap: () => context.go('/')),
        _FooterTextLink(
          label: 'Book Catalogue',
          onTap: () => context.go('/books'),
        ),
        _FooterTextLink(
          label: 'Book Fair Experience',
          onTap: () => context.go('/fairs'),
        ),
        _FooterTextLink(
          label: 'Our Story & Mission',
          onTap: () => context.go('/story'),
        ),
        _FooterTextLink(
          label: 'Contact & FAQ',
          onTap: () => context.go('/contact'),
        ),
        _FooterTextLink(
          label: 'Author & Publishing Support',
          onTap: () => context.go('/publishing'),
        ),
      ],
    );
  }

  Widget _buildCategoriesColumn(BuildContext context, TextTheme textTheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _footerHeading(textTheme, 'Book Categories'),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: BookGenre.values
              .map(
                (genre) => Semantics(
                  link: true,
                  label: 'Browse ${genre.label} books',
                  excludeSemantics: true,
                  child: InkWell(
                    onTap: () => context.go(
                      '/books?genre=${Uri.encodeQueryComponent(genre.label)}',
                    ),
                    focusColor: AppColors.paperWhite.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(8),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: 44,
                        minWidth: 44,
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.paperWhite.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppColors.paperWhite.withValues(alpha: 0.45),
                          ),
                        ),
                        child: Center(
                          widthFactor: 1.0,
                          heightFactor: 1.0,
                          child: Text(
                            genre.label,
                            style: textTheme.bodySmall?.copyWith(
                              color: AppColors.softCream,
                              fontSize: 12.5,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
        ),
      ],
    );
  }

  Widget _buildContactColumn(TextTheme textTheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _footerHeading(textTheme, 'Connect With Us'),
        const SizedBox(height: 8),
        _FooterTextLink(
          label: 'WhatsApp / Phone: ${siteConfig.phoneDisplay}',
          onTap: () => launcher.openUri(siteConfig.buildWhatsappUri()),
        ),
        _FooterTextLink(
          label: 'Email: ${siteConfig.email}',
          onTap: () => launcher.openUri(
            siteConfig.buildEmailUri(
              subject: 'Book Enquiry — Paper Pen Publishing House',
            ),
          ),
        ),
        const SizedBox(height: 8),
        if (siteConfig.hasConfirmedInstagram)
          _FooterTextLink(
            label:
                'Instagram: ${siteConfig.instagramHandle ?? "@paper_pen_publishing_house"}',
            onTap: () => launcher.openUri(Uri.parse(siteConfig.instagramUrl!)),
          ),
        if (siteConfig.hasConfirmedFounderInstagram)
          _FooterTextLink(
            label:
                'Founder (${siteConfig.founder}): ${siteConfig.founderInstagramHandle ?? "@sayanbanikauthor"}',
            onTap: () =>
                launcher.openUri(Uri.parse(siteConfig.founderInstagramUrl!)),
          ),
        Text(
          siteConfig.operatingRegion,
          style: textTheme.bodySmall?.copyWith(
            color: AppColors.softCream.withValues(alpha: 0.84),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          siteConfig.hasConfirmedFacebook
              ? 'Facebook: ${siteConfig.facebookPageName ?? siteConfig.facebookUrl}'
              : 'Facebook: Official page added upon confirmation',
          style: textTheme.bodySmall?.copyWith(
            color: AppColors.mutedRoseLightOnDark,
            fontSize: 12.5,
          ),
        ),
      ],
    );
  }

  Widget _footerHeading(TextTheme textTheme, String title) {
    return Semantics(
      header: true,
      headingLevel: 2,
      child: Text(
        title.toUpperCase(),
        style: textTheme.labelMedium?.copyWith(
          color: AppColors.mutedRoseLightOnDark,
          letterSpacing: 1.0,
          fontSize: 11.5,
        ),
      ),
    );
  }
}

class _FooterTextLink extends StatelessWidget {
  const _FooterTextLink({
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      link: true,
      child: InkWell(
        onTap: onTap,
        focusColor: AppColors.paperWhite.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(6),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
          child: Align(
            alignment: Alignment.centerLeft,
            widthFactor: 1,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
              child: Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.softCream.withValues(alpha: 0.92),
                      fontSize: 13.5,
                    ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
