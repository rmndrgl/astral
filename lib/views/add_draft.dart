import 'package:material_ui/material_ui.dart';

import 'package:overlay_support/overlay_support.dart';

import 'package:uuid/uuid.dart';

import 'package:astral/models/draft_model.dart';

import 'package:astral/entities/draft_entity.dart';

class AddDraft extends StatefulWidget {
	const AddDraft({
		super.key
	});

	@override
	State<AddDraft> createState() => AddDraftView();
}

class AddDraftView extends State<AddDraft> {

	DraftModel draftModel = DraftModel();

	var uuid = const Uuid();

	final formDraft = GlobalKey<FormState>();

	final txtDraft = TextEditingController();
	final horizontalScrollController = ScrollController();

	@override
	void dispose() {
		txtDraft.dispose();
		horizontalScrollController.dispose();
		super.dispose();
	}

	@override
	Widget build(BuildContext context) {
		return Scaffold(
			appBar: AppBar(
				title: const Text('Agregar'),
			),
			body: Card(
				child: Padding(
					padding: const EdgeInsets.all(16.0),
					child: Form(
						key: formDraft,
						child: ListView(
							shrinkWrap: true,
							physics: const ClampingScrollPhysics(),
							children: [
								LayoutBuilder(
									builder: (context, constraints) {
										return Scrollbar(
											controller: horizontalScrollController,
											thumbVisibility: true,
											child: SingleChildScrollView(
												controller: horizontalScrollController,
												scrollDirection: Axis.horizontal,
												padding: const EdgeInsets.only(bottom: 12.0),
												child: ConstrainedBox(
													constraints: BoxConstraints(
														minWidth: constraints.maxWidth,
													),
													child: IntrinsicWidth(
														child: TextFormField(
															controller: txtDraft,
															decoration: const InputDecoration(
																labelText: '¿Qué recuerdas?',
																border: InputBorder.none,
															),
															style: const TextStyle(
																fontStyle: FontStyle.normal,
																fontWeight: FontWeight.bold,
																fontSize: 18,
															),
															maxLines: null,
															keyboardType: TextInputType.multiline,
															validator: (value) {
																if (value == null || value.isEmpty) {
																	return '¿No vas a redactar nada?';
																}
																return null;
															},
														),
													),
												),
											),
										);
									},
								),
								const SizedBox(height: 20),
								ElevatedButton(
									onPressed: () async {
										if (formDraft.currentState!.validate()) {
											saveDraftAndGoHome();
										}
									},
									child: const Icon(Icons.save),
								),
							],
						),
					),
				),
			),
		);
	}

	Future<void> saveDraftAndGoHome() async {

		DraftEntity draftEntity = DraftEntity(
			uuid:   uuid.v4(),
			draft:  txtDraft.text,
			dejavu: '',
			saved:  DateTime.now().toString(),
		);

		int response = await draftModel.insertDraft(draftEntity);

		if (response > 0) {
			Navigator.pop(context, true);

			showSimpleNotification(
				const Text('Sueño astral guardado con éxito!'),
				background: Colors.green,
				position: NotificationPosition.top,
			);
		} else {
			Navigator.pop(context, true);

			showSimpleNotification(
				const Text('Algo paso al guardar el sueño astral!'),
				background: Colors.orange,
				position: NotificationPosition.top,
			);
		}

	}

}
