import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:volvo/business/auth/auth_selectors.dart';
import 'package:volvo/data/injector.dart';
import 'package:volvo/data/utils/api_errors.dart';
import 'package:volvo/ui/config/localization/app_localization.dart';
import 'package:volvo/ui/screens/auth_screens/login_screen/login_screen.dart';

class CustomerPage extends HookWidget {
  final String section;
  const CustomerPage(this.section, {super.key});
  @override
  Widget build(BuildContext context) {
    final user = useCurrentUser();
    final rtl = Directionality.of(context) == TextDirection.rtl;
    String tr(String en, String ar) => rtl ? ar : en;
    final feedback = section == 'Feedback_menu';
    final about = section == 'About_Us_menu';
    final retry = useState(0);
    final sending = useState(false);
    final name = useTextEditingController(
        text: user == null || user.firstName == 'User'
            ? ''
            : '${user.firstName} ${user.lastName}'.trim());
    final phone = useTextEditingController(text: user?.mobile);
    final note = useTextEditingController();
    final dio = locator<Dio>();
    final request = useMemoized(
        () => feedback
            ? null
            : dio.get(about ? '/list_aboutus' : '/list_services'),
        [retry.value, section]);
    final result = useFuture(request, preserveState: false);
    final error =
        tr('Something went wrong. Please retry.', 'حدث خطأ. حاول مرة أخرى.');
    Future<void> submit() async {
      if (sending.value) return;
      void notify(String message) => ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
      if (name.text.trim().isEmpty ||
          note.text.trim().isEmpty ||
          phone.text.replaceAll(RegExp(r'\D'), '').length < 7) {
        notify(tr('Enter your name, phone number and feedback.',
            'أدخل اسمك ورقم هاتفك وملاحظاتك.'));
        return;
      }
      sending.value = true;
      try {
        final response = await dio.post('/feedback', data: {
          'fullname': name.text.trim(),
          'phone_number': phone.text.trim(),
          'feedback_subject': 'Mobile app',
          'feedback_details': note.text.trim()
        });
        if (!context.mounted) return;
        if (response.statusCode != 200 && response.statusCode != 201) {
          notify(error);
          return;
        }
        note.clear();
        notify(tr('Thank you for your feedback.', 'شكراً لملاحظاتك.'));
      } catch (_) {
        if (context.mounted) notify(error);
      } finally {
        if (context.mounted) sending.value = false;
      }
    }

    Widget body() {
      if (feedback)
        return ListView(padding: const EdgeInsets.all(20), children: [
          TextField(
              controller: name,
              maxLength: 255,
              decoration: InputDecoration(
                  labelText: tr('Full name', 'الاسم بالكامل'),
                  border: const OutlineInputBorder())),
          TextField(
              controller: phone,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                  labelText: tr('Phone number', 'رقم الهاتف'),
                  border: const OutlineInputBorder())),
          const SizedBox(height: 20),
          TextField(
              controller: note,
              maxLines: 6,
              decoration: InputDecoration(
                  labelText: tr('Your feedback', 'ملاحظاتك'),
                  border: const OutlineInputBorder())),
          const SizedBox(height: 20),
          FilledButton(
              onPressed: sending.value ? null : submit,
              child: Text(tr('Send feedback', 'إرسال الملاحظات')))
        ]);
      if (result.connectionState != ConnectionState.done)
        return const Center(child: CircularProgressIndicator());
      final response = result.data;
      if ([401, 403].contains(response?.statusCode) && user == null)
        return Center(
            child: FilledButton(
                onPressed: () => Navigator.push(
                    context, MaterialPageRoute(builder: (_) => LoginScreen())),
                child: Text(tr('Sign in', 'تسجيل الدخول'))));
      final rows = response?.statusCode == 200
          ? parseVolvoDataArray(response?.data)
          : null;
      if (rows == null)
        return Center(
            child:
                TextButton(onPressed: () => retry.value++, child: Text(error)));
      final items = rows
          .whereType<Map>()
          .map((r) => about
              ? r['about']
              : (rtl && r['name_ar']?.toString().trim().isNotEmpty == true
                  ? r['name_ar']
                  : r['name']))
          .whereType<String>()
          .where((s) => s.trim().isNotEmpty)
          .toList();
      if (items.isEmpty)
        return Center(
            child: Text(tr(
                'No information available yet.', 'لا توجد معلومات حالياً.')));
      return ListView.separated(
          padding: const EdgeInsets.all(20),
          itemCount: items.length,
          separatorBuilder: (_, __) => const Divider(height: 28),
          itemBuilder: (_, i) => about
              ? SelectableText(items[i],
                  style: const TextStyle(height: 1.7, fontSize: 16))
              : ListTile(
                  leading: const Icon(Icons.build_outlined),
                  title: Text(items[i])));
    }

    return Scaffold(
        appBar: AppBar(title: Text(translate(context, section))),
        body: SafeArea(child: body()));
  }
}
