import 'package:material_ui/material_ui.dart';

import 'package:overlay_support/overlay_support.dart';

import 'package:astral/themes/theme_controller.dart';

import 'package:astral/models/draft_model.dart';

import 'package:astral/entities/draft_entity.dart';

import 'package:astral/views/add_draft.dart';
import 'package:astral/views/edit_draft.dart';

import 'package:astral/settings/settings.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => View();
}

class View extends State<Home> {
  DraftModel draftModel = DraftModel();

  late Future<List<DraftEntity>> updateView;

  @override
  void initState() {
    super.initState();

    updateView = draftModel.getDrafts();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text('Sueños'),
        actions: [
          IconButton(
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            tooltip: isDark ? 'Modo claro' : 'Modo oscuro',
            onPressed: () => themeNotifier.toggleTheme(isDark),
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Settings',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const Settings()),
              );
            },
          ),
        ],
      ),

      body: FutureBuilder<List<DraftEntity>>(
        future: updateView,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const CircularProgressIndicator();
          } else if (snapshot.hasError) {
            return Center(
              child: Text(
                'Error: ${snapshot.error}',
                style: const TextStyle(
                  fontStyle: FontStyle.italic,
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
            );
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Text(
                'Aún no hay sueños guardados!',
                style: const TextStyle(
                  fontStyle: FontStyle.italic,
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
            );
          }

          final List<DraftEntity> draftEntities = snapshot.data!;

          return ListView.builder(
            itemCount: draftEntities.length,
            itemBuilder: (context, index) {
              final DraftEntity draftEntity = draftEntities[index];

              return _RippedDreamCard(
                key: ValueKey(draftEntity.uuid),
                draftEntity: draftEntity,
                onEdit: () => goUpdateDraft(draftEntity.uuid),
                onDelete: () => deleteDraft(draftEntity.uuid),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: goInsertDraft,
        tooltip: 'Añadir',
        child: const Icon(Icons.add),
      ),
    );
  }

  void goInsertDraft() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => AddDraft()),
    );
  }

  void goUpdateDraft(String uuid) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => EditDraft(uuid: uuid)),
    );
  }

  Future<void> deleteDraft(String uuid) async {
    int response = await draftModel.deleteDraftByUid(uuid);

    if (response > 0) {
      setState(() {
        updateView = draftModel.getDrafts();
      });

      showSimpleNotification(
        const Text('Sueño astral eliminado!'),
        background: Colors.yellow,
        position: NotificationPosition.top,
      );
    } else {
      showSimpleNotification(
        const Text('Algo paso al borrar el sueño astral!'),
        background: Colors.red,
        position: NotificationPosition.top,
      );
    }
  }
}

class _RippedDreamCard extends StatefulWidget {
  const _RippedDreamCard({
    super.key,
    required this.draftEntity,
    required this.onEdit,
    required this.onDelete,
  });

  final DraftEntity draftEntity;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  State<_RippedDreamCard> createState() => _RippedDreamCardState();
}

class _RippedDreamCardState extends State<_RippedDreamCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: ClipPath(
        clipper: _TornPaperClipper(isRipped: !_isExpanded),
        child: Card(
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(
              top: const Radius.circular(12),
              bottom: Radius.circular(_isExpanded ? 12 : 0),
            ),
          ),
          child: InkWell(
            onTap: () {
              setState(() {
                _isExpanded = !_isExpanded;
              });
            },
            child: AnimatedSize(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              alignment: Alignment.topCenter,
              child: Padding(
                padding: EdgeInsets.only(bottom: _isExpanded ? 4 : 14),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    ListTile(
                      title: Text(
                        widget.draftEntity.draft,
                        maxLines: _isExpanded ? null : 2,
                        overflow: _isExpanded
                            ? TextOverflow.visible
                            : TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontStyle: FontStyle.normal,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      subtitle: Text(
                        widget.draftEntity.saved,
                        style: const TextStyle(
                          fontStyle: FontStyle.italic,
                          fontSize: 16,
                        ),
                      ),
                      trailing: AnimatedRotation(
                        turns: _isExpanded ? 0.5 : 0.0,
                        duration: const Duration(milliseconds: 300),
                        child: const Icon(Icons.expand_more),
                      ),
                    ),
                    if (widget.draftEntity.dejavu.isNotEmpty)
                      ListTile(
                        title: Text(
                          widget.draftEntity.dejavu,
                          maxLines: _isExpanded ? null : 2,
                          overflow: _isExpanded
                              ? TextOverflow.visible
                              : TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontStyle: FontStyle.italic,
                            fontWeight: FontWeight.bold,
                            fontSize: 17,
                          ),
                        ),
                      ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: <Widget>[
                        TextButton.icon(
                          icon: const Icon(Icons.edit),
                          label: const Text('Editar'),
                          onPressed: widget.onEdit,
                        ),
                        const SizedBox(width: 8),
                        TextButton.icon(
                          icon: const Icon(Icons.delete),
                          label: const Text('Borrar'),
                          onPressed: widget.onDelete,
                        ),
                        const SizedBox(width: 8),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TornPaperClipper extends CustomClipper<Path> {
  const _TornPaperClipper({
    required this.isRipped,
  });

  static const double _toothHeight = 10.0;
  final bool isRipped;

  @override
  Path getClip(Size size) {
    final path = Path();

    if (!isRipped) {
      path.addRect(Rect.fromLTWH(0, 0, size.width, size.height));
      return path;
    }

    path.lineTo(0, size.height - _toothHeight);

    final int teethCount = (size.width / 16).round().clamp(4, 60);
    final double step = size.width / teethCount;

    for (int i = 0; i < teethCount; i++) {
      final double xMid = (i + 0.5) * step;
      final double xEnd = (i + 1) * step;
      path.lineTo(xMid, size.height);
      path.lineTo(xEnd, size.height - _toothHeight);
    }

    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant _TornPaperClipper oldClipper) {
    return oldClipper.isRipped != isRipped;
  }
}
