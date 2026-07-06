import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:petpal_app/core/services/supabase_storage.dart';
import 'package:petpal_app/core/theme/app_colors.dart';
import 'package:petpal_app/core/theme/app_text_styles.dart';
import 'package:petpal_app/presentation/widgets/common/app_network_image.dart';


class ImagePickerWidget extends StatefulWidget {
  final String? initialUrl;
  final String folder;
  final Widget placeholder;
  final void Function(String? url) onChanged;
  final double height;
  final IconData? galleryHintIcon;

  const ImagePickerWidget({
    super.key,
    this.initialUrl,
    required this.folder,
    required this.placeholder,
    required this.onChanged,
    this.height = 140,
    this.galleryHintIcon,
  });

  @override
  State<ImagePickerWidget> createState() => _ImagePickerWidgetState();
}

class _ImagePickerWidgetState extends State<ImagePickerWidget> {
  String? _url;
  bool _uploading = false;
  final _urlCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _url = widget.initialUrl;
    _urlCtrl.text = widget.initialUrl ?? '';
  }

  @override
  void dispose() {
    _urlCtrl.dispose();
    super.dispose();
  }

  void _showSourceSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.gray300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.photo_library_outlined, size: 22),
              ),
              title: const Text('Seleccionar de la galería'),
              subtitle: const Text('Se sube una imagen desde su dispositivo'),
              onTap: () {
                Navigator.pop(context);
                _pickFromGallery();
              },
            ),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.link_rounded, size: 22),
              ),
              title: const Text('Usar URL de imagen'),
              subtitle: const Text('Pegar un enlace directo'),
              onTap: () {
                Navigator.pop(context);
                _showUrlDialog();
              },
            ),
            if (_url != null)
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.error300.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.delete_outline,
                    color: AppColors.error300,
                    size: 22,
                  ),
                ),
                title: const Text(
                  'Eliminar imagen',
                  style: TextStyle(color: AppColors.error300),
                ),
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _url = null);
                  widget.onChanged(null);
                },
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _pickFromGallery() async {
    final picker = ImagePicker();
    final XFile? file = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1200,
      imageQuality: 85,
    );
    if (file == null || !mounted) return;
    setState(() => _uploading = true);
    try {
      final url = await SupabaseStorage.upload(
        File(file.path),
        folder: widget.folder,
      );
      if (mounted) {
        setState(() => _url = url);
        widget.onChanged(url);
      }
    } on SupabaseStorageNotConfiguredException {
      if (mounted) _showConfigError();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No se pudo subir la imagen. Prueba con una URL.'),
            backgroundColor: AppColors.error300,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  void _showConfigError() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Almacenamiento no configurado'),
        content: const Text(
          'Para subir imágenes desde la galería, configura el Service Role Key de Supabase en supabase_storage.dart.\n\nPor ahora puedes usar la opción de URL.',
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _showUrlDialog();
            },
            child: const Text('Usar URL'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
        ],
      ),
    );
  }

  void _showUrlDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('URL de imagen'),
        content: TextField(
          controller: _urlCtrl,
          autofocus: true,
          keyboardType: TextInputType.url,
          decoration: const InputDecoration(
            hintText: 'https://...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              final url = _urlCtrl.text.trim().isEmpty
                  ? null
                  : _urlCtrl.text.trim();
              setState(() => _url = url);
              widget.onChanged(url);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryMain,
            ),
            child: const Text(
              'Confirmar',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final has = _url != null && _url!.isNotEmpty;

    if (_uploading) {
      return Container(
        width: double.infinity,
        height: widget.height,
        decoration: BoxDecoration(
          color: AppColors.gray100,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: cs.primary.withValues(alpha: 0.4),
            width: 1.5,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(
              color: AppColors.primaryMain,
              strokeWidth: 2,
            ),
            const SizedBox(height: 10),
            Text(
              'Subiendo imagen...',
              style: AppTextStyles.extraSmallSemibold.copyWith(
                color: AppColors.gray500,
              ),
            ),
          ],
        ),
      );
    }

    return GestureDetector(
      onTap: _showSourceSheet,
      child: Container(
        width: double.infinity,
        height: widget.height,
        decoration: BoxDecoration(
          color: has ? Colors.transparent : cs.primaryContainer,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: cs.primary.withValues(alpha: 0.4),
            width: 1.5,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: has
            ? Stack(
                fit: StackFit.expand,
                children: [
                  AppNetworkImage(
                    imageUrl: _url,
                    placeholder: widget.placeholder,
                  ),
                  Positioned(
                    bottom: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.edit, color: Colors.white, size: 14),
                          SizedBox(width: 4),
                          Text(
                            'Cambiar',
                            style: TextStyle(color: Colors.white, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    widget.galleryHintIcon ??
                        Icons.add_photo_alternate_outlined,
                    size: 36,
                    color: cs.primary.withValues(alpha: 0.6),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Añadir imagen',
                    style: AppTextStyles.smallSemibold.copyWith(
                      color: cs.primary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Galería o URL',
                    style: AppTextStyles.extraSmallSemibold.copyWith(
                      color: AppColors.gray400,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
