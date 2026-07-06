import 'package:flutter/material.dart';
import 'package:petpal_app/core/theme/app_colors.dart';
import 'package:petpal_app/core/theme/app_text_styles.dart';
import 'package:petpal_app/data/models/article_model.dart';
import 'package:petpal_app/presentation/features/petpalpedia/providers/petpalpedia_provider.dart';
import 'package:petpal_app/presentation/widgets/common/app_appbar.dart';
import 'package:petpal_app/presentation/widgets/common/image_picker_widget.dart';
import 'package:provider/provider.dart';


class AdminArticleFormScreen extends StatefulWidget {
  final Article? article;
  const AdminArticleFormScreen({super.key, this.article});
  @override
  State<AdminArticleFormScreen> createState() => _AdminArticleFormScreenState();
}

class _AdminArticleFormScreenState extends State<AdminArticleFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _subtitleCtrl;
  late final TextEditingController _contentCtrl;
  String? _selectedAnimalTypeId;
  String? _previewImageUrl;
  bool _loading = true;

  bool get isEditing => widget.article != null;
  static const String obligatoryField = 'Campo obligatorio';

  @override
  void initState() {
    super.initState();
    final a = widget.article;
    _titleCtrl = TextEditingController(text: a?.title ?? '');
    _subtitleCtrl = TextEditingController(text: a?.subtitle ?? '');
    _contentCtrl = TextEditingController(text: '');
    _selectedAnimalTypeId = a?.animalTypeId;
    _previewImageUrl = a?.image;
    if (isEditing) {
      _loadFullArticle();
    } else {
      _loading = false;
    }
  }

  Future<void> _loadFullArticle() async {
    try {
      final full = await context
          .read<PetPalPediaProvider>()
          .repository
          .getArticleById(widget.article!.id);
      if (mounted) {
        setState(() {
          _contentCtrl.text = full.content;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _subtitleCtrl.dispose();
    _contentCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final provider = context.read<PetPalPediaProvider>();
    final article = Article(
      id: isEditing ? widget.article!.id : '',
      title: _titleCtrl.text.trim(),
      subtitle: _subtitleCtrl.text.trim(),
      content: _contentCtrl.text.trim(),
      image: _previewImageUrl,
      animalTypeId: _selectedAnimalTypeId,
    );
    final ok = isEditing
        ? await provider.updateArticle(article)
        : await provider.addArticle(article);
    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEditing ? 'Artículo actualizado' : 'Artículo añadido',
          ),
        ),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.error ?? 'Error al guardar'),
          backgroundColor: AppColors.error300,
        ),
      );
    }
  }

  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Eliminar artículo'),
        content: const Text('¿Estás seguro? Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              final navigator = Navigator.of(context);
              navigator.pop();
              await context.read<PetPalPediaProvider>().deleteArticle(
                widget.article!.id,
              );
              navigator.pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error300,
            ),
            child: const Text(
              'Eliminar',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PetPalPediaProvider>();
    final animalTypes = provider.animalTypes;

    if (_loading) {
      return Scaffold(
        backgroundColor: AppColors.white,
        appBar: PetPalAppBar(
          title: isEditing ? 'Editar Artículo' : 'Añadir Artículo',
          showBack: true,
        ),
        body: const Center(
          child: CircularProgressIndicator(color: AppColors.primaryMain),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: PetPalAppBar(
        title: isEditing ? 'Editar Artículo' : 'Añadir Artículo',
        showBack: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _label('Título'),
                    _field(
                      controller: _titleCtrl,
                      hint: 'Ej: Alimentación saludable para tu perro',
                      validator: (v) =>
                          (v == null || v.isEmpty) ? obligatoryField : null,
                    ),
                    const SizedBox(height: 16),
                    _label('Tipo de animal'),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: AppColors.gray100,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedAnimalTypeId,
                          isExpanded: true,
                          hint: Text(
                            'Seleccionar tipo',
                            style: AppTextStyles.body.copyWith(
                              color: AppColors.gray400,
                            ),
                          ),
                          style: AppTextStyles.body.copyWith(
                            color: AppColors.dark,
                          ),
                          borderRadius: BorderRadius.circular(12),
                          items: animalTypes
                              .map(
                                (t) => DropdownMenuItem(
                                  value: t.id,
                                  child: Text(t.typeName),
                                ),
                              )
                              .toList(),
                          onChanged: (v) =>
                              setState(() => _selectedAnimalTypeId = v),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _label('Subtítulo'),
                    _field(
                      controller: _subtitleCtrl,
                      hint: 'Breve descripción introductoria...',
                      maxLines: 2,
                      validator: (v) =>
                          (v == null || v.isEmpty) ? obligatoryField : null,
                    ),
                    const SizedBox(height: 16),
                    _label('Contenido'),
                    _field(
                      controller: _contentCtrl,
                      hint: 'Texto completo del artículo...',
                      maxLines: 8,
                      validator: (v) =>
                          (v == null || v.isEmpty) ? obligatoryField : null,
                    ),
                    const SizedBox(height: 16),
                    _label('Imagen'),
                    ImagePickerWidget(
                      initialUrl: _previewImageUrl,
                      folder: 'articles',
                      placeholder: _imgPlaceholder(context),
                      onChanged: (url) =>
                          setState(() => _previewImageUrl = url),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _submit,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: AppColors.primaryMain,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        isEditing ? 'Guardar cambios' : 'Publicar artículo',
                        style: AppTextStyles.oneLinerSemibold.copyWith(
                          color: AppColors.white,
                        ),
                      ),
                    ),
                  ),
                  if (isEditing) ...[
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: _confirmDelete,
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          side: const BorderSide(
                            color: AppColors.error300,
                            width: 1.2,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'Eliminar artículo',
                          style: AppTextStyles.oneLinerSemibold.copyWith(
                            color: AppColors.error300,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _imgPlaceholder(BuildContext context) => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Icon(
        Icons.add_photo_alternate_outlined,
        size: 36,
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.6),
      ),
      const SizedBox(height: 6),
      Text(
        'Añadir imagen',
        style: AppTextStyles.smallSemibold.copyWith(
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    ],
  );

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(
      text,
      style: AppTextStyles.sectionInnerTitle.copyWith(color: AppColors.dark),
    ),
  );

  Widget _field({
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) => TextFormField(
    controller: controller,
    maxLines: maxLines,
    validator: validator,
    style: AppTextStyles.body.copyWith(color: AppColors.dark),
    decoration: InputDecoration(
      hintText: hint,
      hintStyle: AppTextStyles.body.copyWith(color: AppColors.gray400),
      filled: true,
      fillColor: AppColors.gray100,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primaryMain, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.error300, width: 1.2),
      ),
    ),
  );
}
