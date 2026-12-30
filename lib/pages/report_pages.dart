
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/app_provider.dart';
import '../widgets/common.dart';

class ReportListPage extends StatefulWidget {
  const ReportListPage({super.key});

  @override
  State<ReportListPage> createState() => _ReportListPageState();
}

class _ReportListPageState extends State<ReportListPage> {
  Future<void> load() async {
    try {
      await context.read<AppProvider>().loadReports();
    } catch (e) {
      if (!mounted) return;
      message(context, e.toString(), error: true);
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => load());
  }

  @override
  Widget build(BuildContext context) {
    final a = context.watch<AppProvider>();

    final list = a.isAdmin
        ? a.reportsList
        : a.reportsList.where((r) => r.userId == a.user?.id).toList();

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: load,
        child: list.isEmpty
            ? ListView(
                children: const [
                  SizedBox(height: 180),
                  Center(child: Text('Belum ada laporan')),
                ],
              )
            : ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: list.length,
                itemBuilder: (c, i) {
                  final r = list[i];

                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            r.sensor?.namaSensor ?? 'Sensor #${r.sensorId}',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          Text(r.deskripsiLaporan),
                          Text(
                            r.createdAt,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          if (a.isAdmin && r.user != null)
                            Text('Petani: ${r.user!.name}'),
                          Wrap(
                            spacing: 8,
                            children: [
                              if (r.fileUrl != null &&
                                  r.fileUrl!.isNotEmpty)
                                OutlinedButton.icon(
                                  onPressed: () async {
                                    final u = Uri.tryParse(r.fileUrl!);
                                    if (u != null) {
                                      await launchUrl(
                                        u,
                                        mode: LaunchMode.externalApplication,
                                      );
                                    }
                                  },
                                  icon: const Icon(Icons.attach_file),
                                  label: const Text('Lihat Bukti'),
                                ),
                              if (a.isAdmin || r.userId == a.user?.id)
                                TextButton.icon(
                                  onPressed: () async {
                                    if (!a.online) {
                                      message(
                                        context,
                                        'Perubahan hanya dapat dilakukan saat online.',
                                        error: true,
                                      );
                                      return;
                                    }

                                    try {
                                      await a.removeReport(r.id);

                                      if (!mounted) return;
                                    } catch (e) {
                                      if (!mounted) return;
                                      message(
                                        context,
                                        e.toString(),
                                        error: true,
                                      );
                                    }
                                  },
                                  icon: const Icon(Icons.delete),
                                  label: const Text('Hapus'),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
      floatingActionButton: !a.isAdmin
          ? FloatingActionButton.extended(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ReportFormPage(),
                  ),
                );
              },
              icon: const Icon(Icons.add),
              label: const Text('Kirim Laporan'),
            )
          : null,
    );
  }
}

class ReportFormPage extends StatefulWidget {
  const ReportFormPage({super.key});

  @override
  State<ReportFormPage> createState() => _ReportFormPageState();
}

class _ReportFormPageState extends State<ReportFormPage> {
  final desc = TextEditingController();
  int? sensorId;
  PlatformFile? picked;
  bool busy = false;

  Future<void> choose() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
      withData: false,
    );

    if (!mounted || result == null) return;

    final f = result.files.single;

    if (f.size > 2 * 1024 * 1024) {
      message(context, 'Ukuran file maksimal 2 MB.', error: true);
      return;
    }

    setState(() => picked = f);
  }

  Future<void> send() async {
    final a = context.read<AppProvider>();

    if (!a.online) {
      message(
        context,
        'Perubahan hanya dapat dilakukan saat online.',
        error: true,
      );
      return;
    }

    if (sensorId == null ||
        desc.text.trim().isEmpty ||
        picked?.path == null) {
      message(
        context,
        'Pilih sensor, isi deskripsi, dan lampirkan bukti.',
        error: true,
      );
      return;
    }

    setState(() => busy = true);

    try {
      await a.api.submitReport(
        sensorId!,
        desc.text.trim(),
        File(picked!.path!),
      );

      await a.loadReports();

      if (!mounted) return;

      message(context, 'Laporan berhasil dikirim.');
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      message(context, e.toString(), error: true);
    } finally {
      if (mounted) {
        setState(() => busy = false);
      }
    }
  }

  @override
  void dispose() {
    desc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = context.watch<AppProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kirim Laporan'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          DropdownButtonFormField<int>(
            initialValue: sensorId,
            decoration: const InputDecoration(
              labelText: 'Pilih sensor',
              border: OutlineInputBorder(),
            ),
            items: a.sensorsList.map((s) {
              return DropdownMenuItem<int>(
                value: s.id,
                child: Text(s.namaSensor),
              );
            }).toList(),
            onChanged: (v) {
              setState(() => sensorId = v);
            },
          ),
          const SizedBox(height: 12),
          TextField(
            controller: desc,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'Deskripsi kondisi sensor',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: choose,
            icon: const Icon(Icons.upload_file),
            label: Text(
              picked?.name ??
                  'Pilih bukti (JPG, PNG, PDF; maks. 2 MB)',
            ),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: busy ? null : send,
            child: busy
                ? const CircularProgressIndicator()
                : const Text('Kirim Laporan'),
          ),
        ],
      ),
    );
  }
}
