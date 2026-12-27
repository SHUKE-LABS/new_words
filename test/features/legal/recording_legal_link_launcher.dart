import 'package:new_words/services/legal_link_launcher.dart';

class RecordingLegalLinkLauncher implements LegalLinkLauncher {
  RecordingLegalLinkLauncher({this.succeeds = true});

  final bool succeeds;
  final List<Uri> opened = [];

  @override
  Future<bool> open(Uri uri) async {
    opened.add(uri);
    return succeeds;
  }
}
