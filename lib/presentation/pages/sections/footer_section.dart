import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/constants.dart';
import '../../../core/motion.dart';
import '../../../core/theme.dart';
import '../../widgets/scroll_visibility_detector.dart';
import '../../widgets/tap_target.dart';

class FooterSection extends StatefulWidget {
  final Function(String)? onNavigate;
  final bool animate;

  const FooterSection({super.key, this.onNavigate, this.animate = true});

  @override
  State<FooterSection> createState() => _FooterSectionState();
}

class _FooterSectionState extends State<FooterSection> {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: Theme.of(context).brightness == Brightness.dark
          ? Theme.of(context).colorScheme.surface
          : AppTheme.primaryColor,
      padding: const EdgeInsets.only(top: 80, bottom: 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppConstants.desktopMaxWidth,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                ScrollVisibilityDetector(
                  detectorKey: const Key('footer-content-detector'),
                  builder: (context, isVisible, child) {
                    return ResponsiveBuilder(
                      builder: (context, sizingInformation) {
                        if (sizingInformation.isDesktop) {
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                flex: 2,
                                child: _buildCompanyInfo(
                                  context,
                                ).riseFade(isVisible: isVisible),
                              ),
                              const SizedBox(width: 48),
                              Expanded(
                                child: _buildQuickLinks(
                                  context,
                                ).riseFade(isVisible: isVisible, delay: AppMotion.stagger(1)),
                              ),
                              const SizedBox(width: 48),
                              Expanded(
                                child: _buildContactInfo(
                                  context,
                                ).riseFade(isVisible: isVisible, delay: AppMotion.stagger(2)),
                              ),
                            ],
                          );
                        }
                        if (sizingInformation.isTablet) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildCompanyInfo(
                                context,
                              ).riseFade(isVisible: isVisible),
                              const SizedBox(height: 48),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: _buildQuickLinks(context).riseFade(
                                      isVisible: isVisible,
                                      delay: AppMotion.stagger(1),
                                    ),
                                  ),
                                  const SizedBox(width: 48),
                                  Expanded(
                                    child: _buildContactInfo(context).riseFade(
                                      isVisible: isVisible,
                                      delay: AppMotion.stagger(2),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          );
                        }
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildCompanyInfo(
                              context,
                            ).riseFade(isVisible: isVisible),
                            const SizedBox(height: 48),
                            _buildQuickLinks(
                              context,
                            ).riseFade(isVisible: isVisible, delay: AppMotion.stagger(1)),
                            const SizedBox(height: 48),
                            _buildContactInfo(
                              context,
                            ).riseFade(isVisible: isVisible, delay: AppMotion.stagger(2)),
                          ],
                        );
                      },
                    );
                  },
                ),
                const SizedBox(height: 64),
                const Divider(color: Colors.white24),
                const SizedBox(height: 24),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 24,
                  runSpacing: 12,
                  children: [
                    const Text(
                      '© 2021–2026 Taxverse Business Consultancy. All Rights Reserved.',
                      style: TextStyle(color: Colors.white70),
                    ),
                    Wrap(
                      spacing: 24,
                      runSpacing: 12,
                      children: [
                        TapTarget(
                          onTap: () => context.go('/privacy'),
                          isLink: true,
                          focusColor: Colors.white,
                          child: const Padding(
                            padding: EdgeInsets.symmetric(vertical: 4),
                            child: Text(
                              'Privacy Policy',
                              style: TextStyle(color: Colors.white70),
                            ),
                          ),
                        ),
                        TapTarget(
                          onTap: () => context.go('/terms'),
                          isLink: true,
                          focusColor: Colors.white,
                          child: const Padding(
                            padding: EdgeInsets.symmetric(vertical: 4),
                            child: Text(
                              'Terms & Conditions',
                              style: TextStyle(color: Colors.white70),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCompanyInfo(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            'Taxverse Business Consultancy',
            maxLines: 1,
            softWrap: false,
            style: Theme.of(context).textTheme.headlineLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.2,
            ),
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          'Your trusted partner for tax, accounting, compliance, and financial advisory services, delivering reliable solutions that help your business grow with confidence.',
          style: TextStyle(color: Colors.white70, height: 1.6),
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildSocialIcon(
              'assets/icons/instagram.svg',
              'Taxverse on Instagram',
              AppConstants.instagramUrl,
            ),
            _buildSocialIcon(
              'assets/icons/facebook-f.svg',
              'Taxverse on Facebook',
              AppConstants.facebookUrl,
            ),
            _buildSocialIcon(
              'assets/icons/linkedin-in.svg',
              'Taxverse on LinkedIn',
              AppConstants.linkedinUrl,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSocialIcon(String iconAsset, String label, String url) {
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: IconButton(
        onPressed: () => _launchUrl(url, newTab: true),
        tooltip: label,
        icon: SvgPicture.asset(
          iconAsset,
          width: 18,
          height: 18,
          excludeFromSemantics: true,
          colorFilter: const ColorFilter.mode(
            AppTheme.highlightColor,
            BlendMode.srcIn,
          ),
        ),
        color: AppTheme.highlightColor,
        style: IconButton.styleFrom(
          side: const BorderSide(color: Colors.white24),
          hoverColor: Colors.white10,
        ),
      ),
    );
  }

  Widget _buildQuickLinks(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Quick Links',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 24),
        _buildLinkItem('HOME'),
        _buildLinkItem('ABOUT US'),
        _buildLinkItem('SERVICES'),
        // _buildLinkItem('CAREERS'),
        _buildLinkItem('CONTACT US'),
      ],
    );
  }

  Widget _buildLinkItem(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: TapTarget(
        onTap: widget.onNavigate != null
            ? () => widget.onNavigate!(title)
            : null,
        isLink: true,
        focusColor: Colors.white,
        child: Text(title, style: const TextStyle(color: Colors.white70)),
      ),
    );
  }

  Widget _buildContactInfo(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Contact Info',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 24),
        _buildContactItem(Icons.location_on, AppConstants.address),
        _buildContactItem(
          Icons.phone,
          AppConstants.contactPhone,
          url: 'tel:${AppConstants.contactPhone.replaceAll(' ', '')}',
        ),
        _buildContactItem(
          Icons.email,
          AppConstants.contactEmail,
          url: 'mailto:${AppConstants.contactEmail}',
        ),
      ],
    );
  }

  Widget _buildContactItem(IconData icon, String text, {String? url}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: InkWell(
        onTap: url != null ? () => _launchUrl(url) : null,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppTheme.highlightColor, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  color: url != null ? Colors.white : Colors.white70,
                  height: 1.4,
                  decoration: url != null
                      ? TextDecoration.underline
                      : TextDecoration.none,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _launchUrl(String url, {bool newTab = false}) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, webOnlyWindowName: newTab ? '_blank' : null)) {
      debugPrint('Could not launch $url');
    }
  }
}
