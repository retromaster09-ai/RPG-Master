import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'campaign_access.dart';
import 'cover_picker.dart';

const _mapBucket = 'rpg-campaign-maps';
const _mapMaxBytes = 10 * 1024 * 1024;

typedef _CampaignMap = ({String id, String title, String path, bool published});

class CampaignMapsScreen extends StatefulWidget {
  const CampaignMapsScreen({
    super.key,
    required this.client,
    required this.campaignId,
    required this.isOwner,
    required this.onBack,
  });

  final SupabaseClient client;
  final String campaignId;
  final bool isOwner;
  final VoidCallback onBack;

  @override
  State<CampaignMapsScreen> createState() => _CampaignMapsScreenState();
}

class _CampaignMapsScreenState extends State<CampaignMapsScreen> {
  late Future<List<_CampaignMap>> _maps = _load();
  _CampaignMap? _open;
  Future<Uint8List?>? _image;
  bool _saving = false;

  SupabaseQueryBuilder get _table => widget.client.from('rpg_campaign_maps');
  StorageFileApi get _files => widget.client.storage.from(_mapBucket);

  Future<List<_CampaignMap>> _load() async {
    final rows = await _table
        .select('id,title,image_path,published')
        .eq('campaign_id', widget.campaignId)
        .order('created_at');
    return rows.map(_readRow).toList(growable: false);
  }

  _CampaignMap _readRow(Map<String, dynamic> row) => (
    id: row['id'] as String,
    title: row['title'] as String,
    path: row['image_path'] as String,
    published: row['published'] as bool,
  );

  Future<Uint8List?> _download(_CampaignMap map) async {
    if (widget.isOwner && !map.published && !await _files.exists(map.path)) {
      return null;
    }
    return _files.download(map.path);
  }

  void _showMap(_CampaignMap map) => setState(() {
    _open = map;
    _image = _download(map);
  });

  void _goBack() {
    if (_open == null) {
      widget.onBack();
    } else {
      setState(() {
        _open = null;
        _image = null;
        _maps = _load();
      });
    }
  }

  Future<void> _create() async {
    _CampaignMap? created;
    await askCampaignText(
      context,
      title: 'Novo mapa',
      label: 'Nome do mapa',
      action: 'Criar rascunho',
      validate: (title) => title.isEmpty || title.runes.length > 100
          ? 'Use de 1 a 100 caracteres.'
          : null,
      submit: (title) async {
        final row = await _table
            .insert({'campaign_id': widget.campaignId, 'title': title})
            .select('id,title,image_path,published')
            .single();
        created = _readRow(row);
      },
    );
    if (mounted && created != null) _showMap(created!);
  }

  Future<void> _upload(_CampaignMap map) => _save(() async {
    final bytes = await pickCoverImage(
      maxPngBytes: _mapMaxBytes,
      maxSide: 3200,
    );
    if (!mounted || bytes == null) return;
    await _files.uploadBinary(
      map.path,
      bytes,
      fileOptions: const FileOptions(
        contentType: 'image/png',
        cacheControl: '0',
      ),
    );
    if (mounted) setState(() => _image = _download(map));
  }, 'Não foi possível enviar. Use uma imagem PNG ou JPEG de até 25 MB.');

  Future<void> _publish(_CampaignMap map) => _save(() async {
    final row = await _table
        .update({'published': !map.published})
        .eq('campaign_id', widget.campaignId)
        .eq('id', map.id)
        .select('id,title,image_path,published')
        .single();
    if (mounted) setState(() => _open = _readRow(row));
  }, 'Não foi possível alterar a publicação do mapa.');

  Future<void> _save(Future<void> Function() action, String failure) async {
    setState(() => _saving = true);
    try {
      await action();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(failure)));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final map = _open;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (popped, _) {
        if (!popped && !_saving) _goBack();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(map?.title ?? 'Mapas'),
          leading: _saving
              ? const SizedBox.shrink()
              : BackButton(onPressed: _goBack),
          actions: [
            IconButton(
              tooltip: 'Atualizar',
              onPressed: _saving
                  ? null
                  : () => setState(() {
                      if (map == null) {
                        _maps = _load();
                      } else {
                        _image = _download(map);
                      }
                    }),
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        body: SafeArea(child: map == null ? _mapList() : _mapView(map)),
      ),
    );
  }

  Widget _mapList() => FutureBuilder(
    future: _maps,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Center(child: CircularProgressIndicator());
      }
      if (snapshot.hasError) {
        return const Center(child: Text('Não foi possível carregar os mapas.'));
      }
      final maps = snapshot.requireData;
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (widget.isOwner)
                Align(
                  alignment: Alignment.centerLeft,
                  child: FilledButton.icon(
                    onPressed: _create,
                    icon: const Icon(Icons.add),
                    label: const Text('Novo mapa'),
                  ),
                ),
              if (maps.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Text(
                    widget.isOwner
                        ? 'Nenhum mapa criado.'
                        : 'Nenhum mapa publicado.',
                  ),
                ),
              for (final map in maps)
                Card(
                  child: ListTile(
                    title: Text(map.title),
                    subtitle: widget.isOwner
                        ? Text(map.published ? 'Publicado' : 'Rascunho')
                        : null,
                    leading: const Icon(Icons.map_outlined),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showMap(map),
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );

  Widget _mapView(_CampaignMap map) => FutureBuilder(
    future: _image,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Center(child: CircularProgressIndicator());
      }
      if (snapshot.hasError) {
        return const Center(child: Text('Não foi possível abrir este mapa.'));
      }
      final bytes = snapshot.data;
      if (bytes == null) {
        return Center(
          child: FilledButton.icon(
            onPressed: _saving ? null : () => _upload(map),
            icon: const Icon(Icons.upload_file_outlined),
            label: Text(_saving ? 'Enviando imagem…' : 'Enviar imagem'),
          ),
        );
      }
      return Column(
        children: [
          if (widget.isOwner)
            Padding(
              padding: const EdgeInsets.all(12),
              child: FilledButton(
                onPressed: _saving ? null : () => _publish(map),
                child: Text(
                  map.published
                      ? 'Retirar da publicação'
                      : 'Publicar para o grupo',
                ),
              ),
            ),
          Expanded(
            child: ColoredBox(
              color: const Color(0xff101524),
              child: InteractiveViewer(
                maxScale: 8,
                child: SizedBox.expand(
                  child: Image.memory(
                    bytes,
                    fit: BoxFit.contain,
                    semanticLabel: map.title,
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    },
  );
}
