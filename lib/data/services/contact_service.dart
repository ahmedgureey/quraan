import 'package:flutter/services.dart';

/// What happened after the reader tapped the owner's number or address.
enum ContactOutcome { opened, copied, failed }

/// Opens WhatsApp or the email app at the owner's address. A few lines of
/// native code instead of a package (CLAUDE.md §4). This app sends nothing:
/// the reader writes and sends the message in the other app.
class ContactService {
  const ContactService();

  static const channel = MethodChannel('hanuunkaquraanka/contact');

  /// [phone] is international, digits only. [shown] is copied when WhatsApp
  /// is not installed.
  Future<ContactOutcome> whatsApp(String phone, {required String shown}) =>
      _open('whatsapp', phone, shown);

  /// Gmail if it is installed, else the device's email app.
  Future<ContactOutcome> email(String address) =>
      _open('email', address, address);

  Future<ContactOutcome> _open(String method, String to, String shown) async {
    try {
      await channel.invokeMethod<void>(method, to);
      return ContactOutcome.opened;
    } on MissingPluginException {
      return _copy(shown);
    } on PlatformException {
      return _copy(shown);
    }
  }

  Future<ContactOutcome> _copy(String text) async {
    try {
      await Clipboard.setData(ClipboardData(text: text));
      return ContactOutcome.copied;
    } on Exception {
      return ContactOutcome.failed;
    }
  }
}
