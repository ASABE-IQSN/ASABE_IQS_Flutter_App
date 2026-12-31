import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'core/config.dart';
import 'widgets/common.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('About')),
        body: ListView(padding: const EdgeInsets.symmetric(vertical: 16), children: [
          RowsCard(children: [
            for (final (title, url) in const [
              ('What the competition is', 'https://asabe.org/iqs'),
              ('IQS Connect website', Config.siteUrl),
              ('Privacy policy', '${Config.siteUrl}/privacy/'),
            ])
              ListTile(
                title: Text(title),
                trailing: const Icon(Icons.open_in_new, size: 18),
                onTap: () => launchUrl(Uri.parse(url)),
              ),
            ListTile(
              title: const Text('Licenses'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => showLicensePage(context: context, applicationName: 'IQS Connect'),
            ),
          ]),
        ]),
      );
}
