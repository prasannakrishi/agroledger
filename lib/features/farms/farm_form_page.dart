import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../shared/widgets/content_constraint.dart';
import 'farm_form_controller.dart';

/// Create (`/farms/new`) or edit (`/farms/:id/edit`) a farm.
class FarmFormPage extends StatefulWidget {
  const FarmFormPage({super.key});

  @override
  State<FarmFormPage> createState() => _FarmFormPageState();
}

class _FarmFormPageState extends State<FarmFormPage> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _location = TextEditingController();
  final TextEditingController _description = TextEditingController();
  late final FarmFormController _controller = Get.find<FarmFormController>();

  @override
  void initState() {
    super.initState();
    _prefill();
  }

  Future<void> _prefill() async {
    final farm = await _controller.loadExisting();
    if (!mounted || farm == null) {
      return;
    }
    setState(() {
      _name.text = farm.name;
      _location.text = farm.location ?? '';
      _description.text = farm.description ?? '';
    });
  }

  Future<void> _save() async {
    final saved = await _controller.submit(
      name: _name.text,
      location: _location.text,
      description: _description.text,
    );
    if (saved && mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _location.dispose();
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _controller.isEditing ? 'farm.edit'.tr : 'farm.new_title'.tr,
        ),
      ),
      body: ContentConstraint(
        maxWidth: 640,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Obx(() {
              final error = _controller.formError.value;
              if (error == null) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  error,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              );
            }),
            Obx(
              () => TextField(
                controller: _name,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: 'farm.field.name'.tr,
                  errorText: _controller.fieldErrors['name'],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Obx(
              () => TextField(
                controller: _location,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: 'farm.field.location'.tr,
                  errorText: _controller.fieldErrors['location'],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Obx(
              () => TextField(
                controller: _description,
                minLines: 3,
                maxLines: 5,
                decoration: InputDecoration(
                  labelText: 'farm.field.description'.tr,
                  alignLabelWithHint: true,
                  errorText: _controller.fieldErrors['description'],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Obx(
              () => FilledButton(
                onPressed: _controller.isSaving.value ||
                        _controller.isLoading.value
                    ? null
                    : _save,
                child: Text('common.save'.tr),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
