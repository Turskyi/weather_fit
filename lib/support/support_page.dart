import 'package:flutter/foundation.dart';
import 'package:flutter_translate/flutter_translate.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:weather_fit/res/constants/constants.dart' as constants;
import 'package:weather_fit/res/widgets/leading_widget.dart';
import 'package:weather_fit/widgets/language_selector.dart';
import 'package:weather_repository/weather_repository.dart';

class SupportPage extends StatefulWidget {
  const SupportPage({super.key});

  @override
  State<SupportPage> createState() => _SupportPageState();
}

class _SupportPageState extends State<SupportPage> {
  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;

    final bool isPolish =
        Localizations.localeOf(context).languageCode ==
        Language.pl.isoLanguageCode;

    return Scaffold(
      appBar: AppBar(
        leading: kIsWeb ? const LeadingWidget() : null,
        title: Text(translate('support.title')),
        actions: <Widget>[
          LanguageSelector(
            // Update state of the whole page to show text from another
            // language.
            onLanguageSelected: () => setState(() {}),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16.0, 0.0, 16.0, 16.0),
        child: SelectionArea(
          child: ListView(
            children: <Widget>[
              const SizedBox(height: 8),
              Text(
                '«${translate('title')}» ${translate('support.title')}',
                style: textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Text(translate('support.intro_line'), style: textTheme.bodyLarge),
              const SizedBox(height: 32),
              Text(
                '📌 ${translate('faq')}',
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              RichText(
                text: TextSpan(
                  style: textTheme.bodyMedium,
                  children: <TextSpan>[
                    TextSpan(
                      text: '${translate('support.faq_hourly_forecast_q')}\n  ',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    TextSpan(
                      text: '${translate('support.faq_hourly_forecast_a')}\n',
                    ),
                  ],
                ),
              ),
              RichText(
                text: TextSpan(
                  style: textTheme.bodyMedium,
                  children: <TextSpan>[
                    TextSpan(
                      text: '${translate('support.faq_change_location_q')}\n  ',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    TextSpan(
                      text: '${translate('support.faq_change_location_a')}\n',
                    ),
                  ],
                ),
              ),
              RichText(
                text: TextSpan(
                  style: textTheme.bodyMedium,
                  children: <TextSpan>[
                    TextSpan(
                      text: '${translate('support.faq_theme_change_q')}\n  ',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    TextSpan(
                      text: '${translate('support.faq_theme_change_a')}\n',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              Text(
                '📬 ${translate('contact_support')}',
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                translate('support.contact_intro'),
                style: textTheme.bodyMedium,
              ),
              const SizedBox(height: 8),
              ElevatedButton.icon(
                onPressed: () => _launchEmail(context),
                icon: const Icon(Icons.mail),
                label: Text(translate('support.contact_us_via_email_button')),
              ),
              const SizedBox(height: 8),
              ElevatedButton.icon(
                onPressed: () => launchUrl(
                  Uri.parse(constants.kTelegramUrl),
                  mode: LaunchMode.externalApplication,
                ),
                icon: const Icon(Icons.chat),
                label: Text(translate('support.join_telegram_support_button')),
              ),
              if (isPolish) ...<Widget>[
                const SizedBox(height: 8),
                ElevatedButton.icon(
                  onPressed: () => launchUrl(
                    Uri.parse(constants.kFacebookPlUrl),
                    mode: LaunchMode.externalApplication,
                  ),
                  icon: const Icon(Icons.facebook),
                  label: Text(translate('facebook_page')),
                ),
                const SizedBox(height: 8),
                ElevatedButton.icon(
                  onPressed: () => launchUrl(
                    Uri.parse(constants.kInstagramPlUrl),
                    mode: LaunchMode.externalApplication,
                  ),
                  icon: const Icon(Icons.camera_alt),
                  label: Text(translate('instagram_page')),
                ),
              ],
              const SizedBox(height: 8),
              ElevatedButton.icon(
                onPressed: () => launchUrl(
                  Uri.parse(constants.kDeveloperSupportUrl),
                  mode: LaunchMode.externalApplication,
                ),
                icon: const Icon(Icons.web),
                label: Text(
                  translate('support.visit_developer_support_website_button'),
                ),
              ),
              const SizedBox(height: 32),
              Text(
                translate('legal_and_app_info_title'),
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '${translate('developer')}: ${translate('developer_name')}',
                style: textTheme.bodySmall,
              ),
              InkWell(
                onTap: () => launchUrl(
                  Uri(
                    scheme: constants.kMailToScheme,
                    path: constants.kSupportEmail,
                  ),
                ),
                child: SelectableText(
                  '${translate('email')}: ${constants.kSupportEmail}',
                  style: textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.primary,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  String? _encodeQueryParameters(Map<String, String> params) {
    return params.entries
        .map((MapEntry<String, String> entry) {
          return '${Uri.encodeComponent(entry.key)}='
              '${Uri.encodeComponent(entry.value)}';
        })
        .join('&');
  }

  Future<void> _launchEmail(BuildContext context) async {
    final Uri emailLaunchUri = Uri(
      scheme: constants.kMailToScheme,
      path: constants.kSupportEmail,
      query: _encodeQueryParameters(<String, String>{
        constants.kSubjectParameter:
            '«${translate('title')}» ${translate('support.title')}',
        constants.kBodyParameter: translate('support.email_default_body'),
      }),
    );

    if (await canLaunchUrl(emailLaunchUri)) {
      await launchUrl(emailLaunchUri);
    } else {
      final Uri fallbackUri = Uri.parse(constants.kDeveloperSupportUrl);
      if (await canLaunchUrl(fallbackUri)) {
        await launchUrl(fallbackUri);
      } else if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(translate('error.launch_email_or_support_page')),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }
}
