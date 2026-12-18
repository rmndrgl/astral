import 'package:material_ui/material_ui.dart';

import 'package:overlay_support/overlay_support.dart';

import 'package:astral/models/draft_model.dart';

import 'package:astral/entities/draft_entity.dart';

class EditDraft extends StatefulWidget {
	const EditDraft({
		super.key,

		required this.uuid,
	});

	final String uuid;

	@override
	State<EditDraft> createState() => EditDraftView();
}

class EditDraftView extends State<EditDraft> {

	DraftModel draftModel = DraftModel();

	final formDraft = GlobalKey<FormState>();

	final txtUuid   = TextEditingController();
	final txtDraft  = TextEditingController();
	final txtDejavu = TextEditingController();
	final txtSaved  = TextEditingController();

	final draftHorizontalScrollController  = ScrollController();
	final dejavuHorizontalScrollController = ScrollController();

	@override
	void dispose() {
		txtUuid.dispose();
		txtDraft.dispose();
		txtDejavu.dispose();
		txtSaved.dispose();
		draftHorizontalScrollController.dispose();
		dejavuHorizontalScrollController.dispose();
		super.dispose();
	}

	@override
	Widget build(BuildContext context) {
		return Scaffold(
			appBar: AppBar(
				title: Text('Modificar')
			),
			body: FutureBuilder<List<DraftEntity>>(future: draftModel.getDraftByUid(widget.uuid), builder: (context, snapshot) {

				if(snapshot.connectionState == ConnectionState.waiting) {
					return const CircularProgressIndicator();
				} else if(snapshot.hasError) {
					return Center(
						child: Text(
							'Error getting draft by uuid:\n ${snapshot.error}',
							style: TextStyle(fontSize: 18)
						),
					);
				} else if(!snapshot.hasData || snapshot.data!.isEmpty) {
					return Center(
						child: Text(
							'Sin coincidencias!',
							style: TextStyle(fontSize: 24)
						),
					);
				}

				final List<DraftEntity> draftEntities = snapshot.data!;

				txtUuid.text   = draftEntities.first.uuid;
				txtDraft.text  = draftEntities.first.draft;
				txtDejavu.text = draftEntities.first.dejavu;
				txtSaved.text  = draftEntities.first.saved;

				return Card(
					child: Padding(
						padding: const EdgeInsets.all(16.0),
						child: Form(
							key: formDraft,
							child: ListView(
								shrinkWrap: true,
								physics: const ClampingScrollPhysics(),
								children: [
									TextFormField(
										controller: txtUuid,
										decoration: InputDecoration(border: InputBorder.none),
										readOnly: true,
									),
									_buildHorizontalScrollField(
										scrollController: draftHorizontalScrollController,
										child: TextFormField(
											controller: txtDraft,
											decoration: InputDecoration(
												labelText: 'Astral',
												border: InputBorder.none
											),
											style: const TextStyle(
												fontStyle: FontStyle.normal,
												fontWeight: FontWeight.bold,
												fontSize: 18,
											),
											maxLines: null,
											keyboardType: TextInputType.multiline,
										),
									),
									_buildHorizontalScrollField(
										scrollController: dejavuHorizontalScrollController,
										child: TextFormField(
											controller: txtDejavu,
											decoration: InputDecoration(
												labelText: 'Dejavu',
												border: InputBorder.none
											),
											style: const TextStyle(
												fontStyle: FontStyle.italic,
												fontWeight: FontWeight.bold,
												fontSize: 17,
											),
											maxLines: null,
											keyboardType: TextInputType.multiline,
										),
									),
									TextFormField(
										controller: txtSaved,
										decoration: InputDecoration(border: InputBorder.none),
										readOnly: true,
										style: const TextStyle(
											fontStyle: FontStyle.italic,
											fontSize: 16,
										),
									),
									const SizedBox(height: 20),
									ElevatedButton(
										onPressed: () async {
											if(formDraft.currentState!.validate()) {
												saveDraftAndGoHome();
											}
										},
										child: const Icon(Icons.edit),
									),
								],
							),
						),
					),
				);
			})
		);
	}

	Widget _buildHorizontalScrollField({
		required ScrollController scrollController,
		required Widget child,
	}) {
		return LayoutBuilder(
			builder: (context, constraints) {
				return Scrollbar(
					controller: scrollController,
					thumbVisibility: true,
					child: SingleChildScrollView(
						controller: scrollController,
						scrollDirection: Axis.horizontal,
						padding: const EdgeInsets.only(bottom: 12.0),
						child: ConstrainedBox(
							constraints: BoxConstraints(
								minWidth: constraints.maxWidth,
							),
							child: IntrinsicWidth(
								child: child,
							),
						),
					),
				);
			},
		);
	}

	Future<void> saveDraftAndGoHome() async {

		DraftEntity draftEntity = DraftEntity(
			uuid:   txtUuid.text,
			draft:  txtDraft.text,
			dejavu: txtDejavu.text,
			saved:  txtSaved.text,
		);

		int response = await draftModel.updateDraftByUid(draftEntity);

		if(response > 0) {
			Navigator.pop(context, true);

			showSimpleNotification(
				const Text('Sueño astral modificado con éxito!'),
				background: Colors.green,
				position: NotificationPosition.top,
			);
		} else {
			Navigator.pop(context, true);

			showSimpleNotification(
				const Text('Algo paso al modificar el sueño astral!'),
				background: Colors.orange,
				position: NotificationPosition.top,
			);
		}
	}

}
