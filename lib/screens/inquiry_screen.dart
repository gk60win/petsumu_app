import 'package:flutter/material.dart';

import '../config.dart';
import '../models/fudo.dart';
import '../services/fudo_api.dart';
import '../services/links.dart';

class InquiryScreen extends StatefulWidget {
  const InquiryScreen({super.key, required this.fudo, required this.api});
  final Fudo fudo;
  final FudoApi api;

  @override
  State<InquiryScreen> createState() => _InquiryScreenState();
}

class _InquiryScreenState extends State<InquiryScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _tel = TextEditingController();
  late final _message = TextEditingController(
      text: 'この物件について詳しく知りたいです。\nペット：（犬・猫など、頭数）\n');
  bool _sending = false;

  @override
  void dispose() {
    for (final c in [_name, _email, _tel, _message]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _sending = true);
    bool ok;
    try {
      ok = await widget.api.sendInquiry(
        fudoId: widget.fudo.id,
        fudoTitle: widget.fudo.title,
        name: _name.text.trim(),
        email: _email.text.trim(),
        tel: _tel.text.trim(),
        message: _message.text.trim(),
      );
    } catch (_) {
      ok = false;
    }
    if (!mounted) return;
    setState(() => _sending = false);
    if (ok) {
      await showDialog<void>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('送信しました'),
          content: const Text('担当者からご連絡します。しばらくお待ちください。'),
          actions: [
            TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('OK')),
          ],
        ),
      );
      if (mounted) Navigator.of(context).pop();
    } else {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('送信できませんでした'),
          content: const Text('お手数ですが、Webのお問い合わせフォームか、お電話・LINEでご連絡ください。'),
          actions: [
            TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text('閉じる')),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                openExternal(context, AppConfig.webInquiryUrl(widget.fudo.id));
              },
              child: const Text('Webフォームを開く'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('お問い合わせ')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(widget.fudo.title,
                style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'お名前（必須）'),
              textInputAction: TextInputAction.next,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'お名前を入力してください' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _email,
              decoration: const InputDecoration(labelText: 'メールアドレス（必須）'),
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: (v) {
                final t = v?.trim() ?? '';
                if (t.isEmpty) return 'メールアドレスを入力してください';
                if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(t)) {
                  return 'メールアドレスの形式を確認してください';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _tel,
              decoration: const InputDecoration(labelText: '電話番号（任意）'),
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _message,
              decoration: const InputDecoration(
                  labelText: 'お問い合わせ内容', alignLabelWithHint: true),
              minLines: 5,
              maxLines: 10,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? '内容を入力してください' : null,
            ),
            const SizedBox(height: 12),
            Text(
              '入力いただいた情報は、お問い合わせへの回答のためにペトスムが利用します。',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () =>
                    openExternal(context, AppConfig.privacyPolicyUrl),
                child: const Text('プライバシーポリシー'),
              ),
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: _sending ? null : _submit,
              child: _sending
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('送信する'),
            ),
          ],
        ),
      ),
    );
  }
}
