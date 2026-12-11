import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_translate/flutter_translate.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:weather_fit/privacy_policy/email_text.dart';
import 'package:weather_fit/res/constants/constants.dart' as constants;
import 'package:weather_fit/res/widgets/leading_widget.dart';
import 'package:weather_fit/settings/bloc/settings_bloc.dart';
import 'package:weather_fit/utils/date_util.dart';
import 'package:weather_fit/widgets/language_selector.dart';

class PrivacyPolicyAndroidPage extends StatefulWidget {
  const PrivacyPolicyAndroidPage({super.key});

  @override
  State<PrivacyPolicyAndroidPage> createState() =>
      _PrivacyPolicyAndroidPageState();
}

class _PrivacyPolicyAndroidPageState extends State<PrivacyPolicyAndroidPage> {
  @override
  Widget build(BuildContext context) {
    final int age = 6;
    final ThemeData themeData = Theme.of(context);
    final TextTheme textTheme = themeData.textTheme;
    final double? titleSize = textTheme.titleLarge?.fontSize;
    final double? bodySize = textTheme.bodyLarge?.fontSize;

    return Scaffold(
      appBar: AppBar(
        leading: kIsWeb ? const LeadingWidget() : null,
        title: LayoutBuilder(
          builder: (BuildContext _, BoxConstraints constraints) {
            return ConstrainedBox(
              constraints: BoxConstraints(maxWidth: constraints.maxWidth),
              child: Text(
                '${translate('privacy_policy')} '
                '${kIsWeb ? '${translate('for')} «${translate('title')}» '
                          '${translate('android_app')}' : ''}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                softWrap: true,
              ),
            );
          },
        ),

        actions: <Widget>[
          LanguageSelector(
            // Update state of the whole page to show text from another
            // language.
            onLanguageSelected: () => setState(() {}),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          spacing: 10,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            BlocBuilder<SettingsBloc, SettingsState>(
              builder: (BuildContext _, SettingsState state) {
                final String privacyLastUpdatedDate = getPrivacyLastUpdatedDate(
                  state.languageIsoCode,
                );
                return Text(
                  '${translate('last_update')}: $privacyLastUpdatedDate',
                  style: TextStyle(fontSize: bodySize),
                );
              },
            ),
            const SizedBox(height: 10),
            Text(
              translate(
                'privacy.policy_intro',
                args: <String, Object?>{'appName': translate('title')},
              ),
              style: TextStyle(fontSize: bodySize),
            ),
            const SizedBox(height: 10),
            Text(
              translate('privacy.information_we_collect'),
              style: TextStyle(
                fontSize: titleSize,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              translate('privacy.no_personal_data_collection'),
              style: TextStyle(fontSize: bodySize),
            ),
            const SizedBox(height: 10),
            Text(
              translate('location'),
              style: TextStyle(
                fontSize: titleSize,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              translate(
                'privacy.location_access_request',
                args: <String, Object?>{'appName': translate('title')},
              ),
              style: TextStyle(fontSize: bodySize),
            ),
            Text(
              translate('privacy.location_data_usage'),
              style: TextStyle(fontSize: bodySize),
            ),
            const SizedBox(height: 10),
            Text(
              translate('third_party'),
              style: TextStyle(
                fontSize: titleSize,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              translate(
                'privacy.third_party_services_info',
                args: <String, Object?>{'appName': translate('title')},
              ),
              style: TextStyle(fontSize: bodySize),
            ),
            const SizedBox(height: 10),
            Text(
              translate('consent'),
              style: TextStyle(
                fontSize: titleSize,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              translate('privacy.consent_agreement'),
              style: TextStyle(fontSize: bodySize),
            ),
            const SizedBox(height: 10),
            Text(
              translate('privacy.security_measures'),
              style: TextStyle(
                fontSize: titleSize,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              translate('privacy.security_measures_description'),
              style: TextStyle(fontSize: bodySize),
            ),
            const SizedBox(height: 10),
            Text(
              translate('children_privacy'),
              style: TextStyle(
                fontSize: titleSize,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              translate(
                'privacy.children_description',
                args: <String, Object?>{'age': age},
              ),
              style: TextStyle(fontSize: bodySize),
            ),
            const SizedBox(height: 10),
            Text(
              translate('crashlytics'),
              style: TextStyle(
                fontSize: titleSize,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              translate(
                'privacy.crashlytics_description',
                args: <String, Object?>{'appName': translate('title')},
              ),
              style: TextStyle(fontSize: bodySize),
            ),
            const SizedBox(height: 10),
            Text(
              translate('ai_content'),
              style: TextStyle(
                fontSize: titleSize,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              translate(
                'privacy.ai_content_description',
                args: <String, Object?>{'appName': translate('title')},
              ),
              style: TextStyle(fontSize: bodySize),
            ),
            RichText(
              text: TextSpan(
                style: TextStyle(
                  fontSize: bodySize,
                  color: themeData.colorScheme.onSurface,
                ),
                children: <TextSpan>[
                  TextSpan(
                    text:
                        '${translate('privacy.'
                        'outfit_illustrations_created_by')} ',
                  ),
                  TextSpan(
                    text: translate('anna_turska'),
                    style: TextStyle(
                      decoration: TextDecoration.underline,
                      color: themeData.colorScheme.primary,
                    ),
                    recognizer: TapGestureRecognizer()
                      ..onTap = () =>
                          launchUrl(Uri.parse(constants.kArtistInstagramUrl)),
                  ),
                  TextSpan(text: translate('privacy.artwork_creation_method')),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text(
              translate('updates_and_notifications'),
              style: TextStyle(
                fontSize: titleSize,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              translate('privacy.updates_and_notifications_description'),
              style: TextStyle(fontSize: bodySize),
            ),
            const SizedBox(height: 10),
            Text(
              translate('contact_us'),
              style: TextStyle(
                fontSize: titleSize,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              translate('privacy.contact_us_invitation'),
              style: TextStyle(fontSize: bodySize),
            ),
            const EmailText(constants.kSupportEmail),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
