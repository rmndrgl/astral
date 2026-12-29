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

	final TextEditingController _searchController = TextEditingController();
	bool _isSearching = false;
	String _searchQuery = '';

	@override
	void initState() {
		super.initState();

		updateView = draftModel.getDrafts();
	}

	@override
	void dispose() {
		_searchController.dispose();
		super.dispose();
	}

	@override
	Widget build(BuildContext context) {
		final isDark = Theme.of(context).brightness == Brightness.dark;

		return Scaffold(
			appBar: AppBar(
				title: _isSearching
					? TextField(
						controller: _searchController,
						autofocus: true,
						style: const TextStyle(color: Colors.white),
						cursorColor: Colors.white,
						decoration: const InputDecoration(
							hintText: 'Buscar...',
							hintStyle: TextStyle(color: Colors.white70),
							border: InputBorder.none,
						),
						onChanged: (value) {
							setState(() {
								_searchQuery = value;
							});
						},
					)
					: const Text('Sueños'),
				actions: [
					if (_isSearching)
						IconButton(
							icon: const Icon(Icons.close),
							tooltip: 'Cerrar búsqueda',
							onPressed: () {
								setState(() {
									_searchController.clear();
									_searchQuery = '';
									_isSearching = false;
								});
							},
						)
					else ...[
						IconButton(
							icon: const Icon(Icons.search),
							tooltip: 'Buscar',
							onPressed: () {
								setState(() {
									_isSearching = true;
								});
							},
						),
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
				],
			),

			body: FutureBuilder<List<DraftEntity>>(
				future: updateView,
				builder: (context, snapshot) {
					if (snapshot.connectionState == ConnectionState.waiting) {
						return const CircularProgressIndicator();
					} else if(snapshot.hasError) {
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
					} else if(!snapshot.hasData || snapshot.data!.isEmpty) {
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

					final String query = _searchQuery.trim().toLowerCase();
					final List<DraftEntity> draftEntities = query.isEmpty
						? snapshot.data!
						: snapshot.data!.where((draft) {
							return draft.draft.toLowerCase().contains(query) ||
								draft.dejavu.toLowerCase().contains(query) ||
								draft.saved.toLowerCase().contains(query);
						}).toList();

					if (draftEntities.isEmpty) {
						return Center(
							child: Text(
								'No se encontraron sueños para "$_searchQuery".',
								textAlign: TextAlign.center,
								style: const TextStyle(
									fontStyle: FontStyle.italic,
									fontWeight: FontWeight.bold,
									fontSize: 20,
								),
							),
						);
					}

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
		Navigator.push(context,	MaterialPageRoute(builder: (context) => AddDraft()),)
			.then((_) {
				setState(() {
					updateView = draftModel.getDrafts();
				});
			});
	}

	void goUpdateDraft(String uuid) {
		Navigator.push(context, MaterialPageRoute(builder: (context) => EditDraft(uuid: uuid)),)
			.then((_) {
				setState(() {
					updateView = draftModel.getDrafts();
				});
		});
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

	final DraftEntity  draftEntity;
	final VoidCallback onEdit;
	final VoidCallback onDelete;

	@override
	State<_RippedDreamCard> createState() => _RippedDreamCardState();
}

class _RippedDreamCardState extends State<_RippedDreamCard> {
	bool _isExpanded = false;

	final ScrollController _draftHorizontalScrollController  = ScrollController();
	final ScrollController _dejavuHorizontalScrollController = ScrollController();

	@override
	void dispose() {
		_draftHorizontalScrollController.dispose();
		_dejavuHorizontalScrollController.dispose();
		super.dispose();
	}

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
											title: _buildHorizontalScrollText(
												scrollController: _draftHorizontalScrollController,
												child: Text(
													widget.draftEntity.draft,
													softWrap: false,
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
											),
											subtitle: Text(
												widget.draftEntity.saved,
												style: const TextStyle(
													fontStyle: FontStyle.italic,
													fontSize: 16,
												),
											),
										),
										if (widget.draftEntity.dejavu.isNotEmpty)
											ListTile(
												title: _buildHorizontalScrollText(
													scrollController: _dejavuHorizontalScrollController,
													child: Text(
														widget.draftEntity.dejavu,
														softWrap: false,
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

	Widget _buildHorizontalScrollText({
		required ScrollController scrollController,
		required Widget child,
	}) {
		return Scrollbar(
			controller: scrollController,
			thumbVisibility: true,
			child: SingleChildScrollView(
				controller: scrollController,
				scrollDirection: Axis.horizontal,
				padding: const EdgeInsets.only(bottom: 10.0),
				child: child,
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

		if(!isRipped) {
			path.addRect(Rect.fromLTWH(0, 0, size.width, size.height));
			return path;
		}

		path.lineTo(0, size.height - _toothHeight);

		final int teethCount = (size.width / 16).round().clamp(4, 60);
		final double step    = size.width / teethCount;

		for(int i = 0; i < teethCount; i++) {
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
