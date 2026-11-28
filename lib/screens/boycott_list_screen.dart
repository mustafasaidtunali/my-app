import 'package:flutter/material.dart';

import '../services/boycott_store.dart';

/// Boykot listesi: linkler "Ekle" tuşuyla, nedenleriyle birlikte eklenir.
class BoycottListScreen extends StatelessWidget {
  const BoycottListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = BoycottStore.instance;

    return Scaffold(
      appBar: AppBar(title: const Text('Boykot listesi')),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final sites = store.sites;

          if (sites.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Henüz site eklenmedi.\nEklemek için aşağıdaki "Ekle" tuşuna basın.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.black54),
                ),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.only(bottom: 96),
            itemCount: sites.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final site = sites[index];
              return ListTile(
                leading: const Icon(Icons.block),
                title: Text(site.host),
                subtitle: Text(
                  site.reason.isEmpty ? 'Neden belirtilmedi' : site.reason,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  tooltip: 'Listeden çıkar',
                  onPressed: () => store.remove(site),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showDialog<void>(
          context: context,
          builder: (_) => const _AddSiteDialog(),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Ekle'),
      ),
    );
  }
}

/// Link ve neden girilen ekleme penceresi.
class _AddSiteDialog extends StatefulWidget {
  const _AddSiteDialog();

  @override
  State<_AddSiteDialog> createState() => _AddSiteDialogState();
}

class _AddSiteDialogState extends State<_AddSiteDialog> {
  final _formKey = GlobalKey<FormState>();
  final _urlController = TextEditingController();
  final _reasonController = TextEditingController();

  @override
  void dispose() {
    _urlController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final uri = BoycottStore.parseUrl(_urlController.text)!;
    await BoycottStore.instance.add(uri, _reasonController.text);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Siteyi ekle'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _urlController,
                keyboardType: TextInputType.url,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'Link',
                  hintText: 'ornek.com',
                ),
                validator: (value) {
                  final uri = BoycottStore.parseUrl(value ?? '');
                  if (uri == null) return 'Geçerli bir link girin (örn. ornek.com)';
                  if (BoycottStore.instance.containsHost(uri.host)) {
                    return 'Bu site zaten listede.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _reasonController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Neden (isteğe bağlı)',
                  hintText: 'Kullanıcı merak ederse burada görecek',
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('İptal'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Ekle')),
      ],
    );
  }
}
