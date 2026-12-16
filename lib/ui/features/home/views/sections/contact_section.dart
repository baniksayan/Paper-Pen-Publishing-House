import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:paper_pen_publishing_house/data/services/external_launcher_service.dart';
import 'package:paper_pen_publishing_house/domain/models/site_config.dart';
import 'package:paper_pen_publishing_house/ui/core/theme/app_colors.dart';
import 'package:paper_pen_publishing_house/ui/core/widgets/responsive_layout.dart';

/// Section 10 — "Let's Talk Books." Contact, WhatsApp Enquiry Composer & Social Status.
class ContactSection extends StatefulWidget {
  /// Creates a [ContactSection].
  const ContactSection({
    super.key,
    required this.siteConfig,
    required this.launcher,
    this.useCreamBackground = true,
  });

  final SiteConfig siteConfig;
  final ExternalLauncherService launcher;
  final bool useCreamBackground;

  @override
  State<ContactSection> createState() => _ContactSectionState();
}

class _ContactSectionState extends State<ContactSection> {
  final _nameController = TextEditingController();
  final _cityController = TextEditingController();
  final _bookController = TextEditingController();
  final _notesController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _cityController.dispose();
    _bookController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  String _composeMessage() {
    final name = _nameController.text.trim();
    final city = _cityController.text.trim();
    final book = _bookController.text.trim();
    final notes = _notesController.text.trim();

    final buffer = StringBuffer('Hello Paper Pen Publishing House!');
    if (name.isNotEmpty) {
      buffer.write(' My name is $name');
      if (city.isNotEmpty) buffer.write(' from $city');
      buffer.write('.');
    } else if (city.isNotEmpty) {
      buffer.write(' Reaching out from $city.');
    }
    if (book.isNotEmpty) {
      buffer.write('\n\nBook / Topic of interest: $book');
    }
    if (notes.isNotEmpty) {
      buffer.write('\nMessage: $notes');
    } else {
      buffer.write(
        '\n\nI would like to enquire about book availability and upcoming stalls.',
      );
    }
    return buffer.toString();
  }

  void _copyToClipboard(BuildContext context, String value, String label) {
    Clipboard.setData(ClipboardData(text: value));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$label copied: $value'),
        backgroundColor: AppColors.charcoal,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= AppBreakpoints.desktop;
    final cfg = widget.siteConfig;

    final infoColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          eyebrow: 'Contact & Enquiries',
          title: 'Let\'s Talk Books.',
          subtitle:
              'Looking for a particular novel, Bengali title, or upcoming North Bengal book fair schedule? Message us directly — a real reader on our team will reply.',
        ),
        const SizedBox(height: 22),
        _ContactInfoCard(
          icon: Icons.chat_bubble_outline_rounded,
          title: 'Phone & WhatsApp',
          value: cfg.phoneDisplay,
          subtitle: 'Fastest way to verify book availability and stall pricing',
          actionLabel: 'Copy Number',
          onTap: () => widget.launcher.openUri(cfg.buildWhatsappUri()),
          onSecondaryAction: () =>
              _copyToClipboard(context, cfg.phoneDisplay, 'Phone number'),
        ),
        const SizedBox(height: 12),
        _ContactInfoCard(
          icon: Icons.mail_outline_rounded,
          title: 'Email',
          value: cfg.email,
          subtitle: 'Reader enquiries, author stall requests & fair invitations',
          actionLabel: 'Copy Email',
          onTap: () => widget.launcher.openUri(
            cfg.buildEmailUri(
              subject: 'Enquiry — Paper Pen Publishing House',
            ),
          ),
          onSecondaryAction: () =>
              _copyToClipboard(context, cfg.email, 'Email address'),
        ),
        const SizedBox(height: 12),
        _ContactInfoCard(
          icon: Icons.location_on_outlined,
          title: 'Operating Region',
          value: cfg.operatingRegion,
          subtitle:
              'Book fairs across ${cfg.primaryFairs.join(", ")} (No permanent physical shop yet)',
        ),
        const SizedBox(height: 12),
        if (cfg.hasConfirmedInstagram) ...[
          _ContactInfoCard(
            icon: Icons.camera_alt_outlined,
            title: 'Official Instagram',
            value: cfg.instagramHandle ?? '@paper_pen_publishing_house',
            subtitle:
                'Book fair updates, new arrivals, and reader highlights from Paper Pen Publishing House',
            actionLabel: 'Open Instagram',
            onTap: () => widget.launcher.openUri(Uri.parse(cfg.instagramUrl!)),
            onSecondaryAction: () =>
                widget.launcher.openUri(Uri.parse(cfg.instagramUrl!)),
          ),
          const SizedBox(height: 12),
        ],
        if (cfg.hasConfirmedFounderInstagram) ...[
          _ContactInfoCard(
            icon: Icons.person_outline_rounded,
            title: 'Founder (${cfg.founder} — ${cfg.founderRole})',
            value: cfg.founderInstagramHandle ?? '@sayanbanikauthor',
            subtitle: 'Follow the founder\'s author journey & book fair notes',
            actionLabel: 'Open Profile',
            onTap: () =>
                widget.launcher.openUri(Uri.parse(cfg.founderInstagramUrl!)),
            onSecondaryAction: () =>
                widget.launcher.openUri(Uri.parse(cfg.founderInstagramUrl!)),
          ),
          const SizedBox(height: 12),
        ],
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.paperWhite,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.borderSand),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ExcludeSemantics(
                child: Icon(
                  Icons.public_outlined,
                  size: 18,
                  color: AppColors.warmBrown,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Facebook',
                      style: textTheme.titleMedium?.copyWith(fontSize: 14.5),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      cfg.hasConfirmedFacebook
                          ? 'Official Facebook page: ${cfg.facebookPageName ?? cfg.facebookUrl}'
                          : 'Official Facebook page link will be added once confirmed.',
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );

    final composerCard = Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Send a Book Availability Enquiry',
              style: textTheme.titleLarge,
            ),
            const SizedBox(height: 6),
            Text(
              'Prepare your message here and send it straight to our WhatsApp or Email.',
              style: textTheme.bodySmall,
            ),
            const SizedBox(height: 18),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Your Name (Optional)',
                hintText: 'e.g. Ananya Roy',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _cityController,
              decoration: const InputDecoration(
                labelText: 'Town / Fair (Optional)',
                hintText: 'e.g. Cooch Behar, Dinhata, Alipurduar',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _bookController,
              decoration: const InputDecoration(
                labelText: 'Book Title or Genre',
                hintText: 'e.g. Before the Coffee Gets Cold / Bengali books',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _notesController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Your Question',
                hintText:
                    'Ask about current copies, edition language, or upcoming fair dates...',
              ),
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                FilledButton.icon(
                  onPressed: () => widget.launcher.openUri(
                    cfg.buildWhatsappUri(_composeMessage()),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.whatsappGreen,
                  ),
                  icon: const Icon(
                    Icons.chat_bubble_outline_rounded,
                    size: 18,
                  ),
                  label: const Text('Send via WhatsApp'),
                ),
                OutlinedButton.icon(
                  onPressed: () => widget.launcher.openUri(
                    cfg.buildEmailUri(
                      subject: 'Book Enquiry — Paper Pen Publishing House',
                      body: _composeMessage(),
                    ),
                  ),
                  icon: const Icon(Icons.mail_outline_rounded, size: 18),
                  label: const Text('Send via Email'),
                ),
              ],
            ),
          ],
        ),
      ),
    );

    return SectionSurface(
      useCreamBackground: widget.useCreamBackground,
      child: isWide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 10,
                  child: FocusTraversalGroup(child: infoColumn),
                ),
                const SizedBox(width: 40),
                Expanded(
                  flex: 10,
                  child: FocusTraversalGroup(child: composerCard),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FocusTraversalGroup(child: infoColumn),
                const SizedBox(height: 26),
                FocusTraversalGroup(child: composerCard),
              ],
            ),
    );
  }
}

class _ContactInfoCard extends StatelessWidget {
  const _ContactInfoCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.subtitle,
    this.actionLabel,
    this.onTap,
    this.onSecondaryAction,
  });

  final IconData icon;
  final String title;
  final String value;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onTap;
  final VoidCallback? onSecondaryAction;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scaled = MediaQuery.textScalerOf(context).scale(1.0) >= 1.4;
    final stackActionBelow =
        scaled || MediaQuery.sizeOf(context).width < 520;

    final infoContent = Semantics(
      link: onTap != null,
      label: onTap != null ? '$title: $value' : null,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExcludeSemantics(
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.mutedRoseSoft,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    icon,
                    size: 20,
                    color: AppColors.deepBurgundy,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: textTheme.labelMedium?.copyWith(
                        color: AppColors.warmBrown,
                      ),
                    ),
                    const SizedBox(height: 2),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        value,
                        maxLines: 1,
                        style: textTheme.titleMedium?.copyWith(
                          color: AppColors.charcoal,
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(subtitle, style: textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: stackActionBelow
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  infoContent,
                  if (actionLabel != null && onSecondaryAction != null) ...[
                    const SizedBox(height: 6),
                    TextButton(
                      onPressed: onSecondaryAction,
                      child: Text(actionLabel!),
                    ),
                  ],
                ],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: infoContent),
                  if (actionLabel != null && onSecondaryAction != null) ...[
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: onSecondaryAction,
                      child: Text(actionLabel!),
                    ),
                  ],
                ],
              ),
      ),
    );
  }
}
