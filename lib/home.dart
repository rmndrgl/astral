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

              return Card(
                child: Column(
                  mainAxisSize: .min,
                  children: <Widget>[
                    ListTile(
                      title: Text(
                        draftEntity.draft,
                        style: TextStyle(
                          fontStyle: FontStyle.normal,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      subtitle: Text(
                        draftEntity.saved,
                        style: TextStyle(
                          fontStyle: FontStyle.italic,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    ListTile(
                      title: Text(
                        draftEntity.dejavu,
                        style: TextStyle(
                          fontStyle: FontStyle.italic,
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                        ),
                      ),
                    ),
                    Row(
                      mainAxisAlignment: .end,
                      children: <Widget>[
                        TextButton.icon(
                          icon: const Icon(Icons.edit),
                          label: const Text('Editar'),
                          onPressed: () {
                            goUpdateDraft(draftEntity.uuid);
                          },
                        ),
                        const SizedBox(width: 8),
                        TextButton.icon(
                          icon: const Icon(Icons.delete),
                          label: const Text('Borrar'),
                          onPressed: () {
                            deleteDraft(draftEntity.uuid);
                          },
                        ),
                        const SizedBox(width: 8),
                      ],
                    ),
                  ],
                ),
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
