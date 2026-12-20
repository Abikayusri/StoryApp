import 'dart:io';

import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:story_app/l10n/app_localizations.dart';
import 'package:story_app/presentation/provider/add_story_provider.dart';

class AddStoryPage extends StatefulWidget {
  final LatLng? location;
  // Null hides the location card, as in the free version.
  final VoidCallback? onPickLocation;
  final VoidCallback onRemoveLocation;
  final VoidCallback onUploaded;

  const AddStoryPage({
    super.key,
    required this.location,
    required this.onPickLocation,
    required this.onRemoveLocation,
    required this.onUploaded,
  });

  @override
  State<AddStoryPage> createState() => _AddStoryPageState();
}

class _AddStoryPageState extends State<AddStoryPage> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final image = await ImagePicker().pickImage(source: source);
    if (image != null && mounted) {
      context.read<AddStoryProvider>().setImage(image);
    }
  }

  Future<void> _upload() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final provider = context.read<AddStoryProvider>();

    if (provider.image == null) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.pickPhotoFirst)));
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    final error = await provider.upload(
      _descriptionController.text.trim(),
      lat: widget.location?.latitude,
      lon: widget.location?.longitude,
    );
    if (!mounted) return;

    messenger.showSnackBar(
      SnackBar(content: Text(error ?? l10n.uploadSuccess)),
    );
    if (error == null) widget.onUploaded();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final provider = context.watch<AddStoryProvider>();
    final image = provider.image;
    final location = widget.location;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.addStoryTitle)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AspectRatio(
                  aspectRatio: 1,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Theme.of(context)
                          .colorScheme
                          .surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: image == null
                        ? Center(child: Text(l10n.noPhoto))
                        : ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.file(
                              File(image.path),
                              fit: BoxFit.cover,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: provider.isUploading
                            ? null
                            : () => _pickImage(ImageSource.gallery),
                        icon: const Icon(Icons.photo_library_outlined),
                        label: Text(l10n.gallery),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: provider.isUploading
                            ? null
                            : () => _pickImage(ImageSource.camera),
                        icon: const Icon(Icons.camera_alt_outlined),
                        label: Text(l10n.camera),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _descriptionController,
                  minLines: 3,
                  maxLines: 6,
                  decoration: InputDecoration(
                    labelText: l10n.descriptionLabel,
                    alignLabelWithHint: true,
                    border: const OutlineInputBorder(),
                  ),
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? l10n.fieldRequired
                      : null,
                ),
                if (widget.onPickLocation != null) ...[
                  const SizedBox(height: 16),
                  Card.outlined(
                    margin: EdgeInsets.zero,
                    clipBehavior: Clip.antiAlias,
                    child: ListTile(
                      enabled: !provider.isUploading,
                      onTap: widget.onPickLocation,
                      leading: const Icon(Icons.add_location_alt_outlined),
                      title: Text(
                        location == null
                            ? l10n.addLocation
                            : l10n.locationAdded,
                      ),
                      subtitle: location == null
                          ? null
                          : Text(
                              '${location.latitude.toStringAsFixed(5)}, '
                              '${location.longitude.toStringAsFixed(5)}',
                            ),
                      trailing: location == null
                          ? const Icon(Icons.chevron_right)
                          : IconButton(
                              tooltip: l10n.removeLocation,
                              onPressed: provider.isUploading
                                  ? null
                                  : widget.onRemoveLocation,
                              icon: const Icon(Icons.close),
                            ),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: provider.isUploading ? null : _upload,
                  child: provider.isUploading
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(l10n.uploadButton),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
