import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_form_section.dart';
import '../../shared/widgets/content_constraint.dart';
import '../../shared/widgets/fields/app_multiline_field.dart';
import '../../shared/widgets/fields/app_text_field.dart';
import 'farm_form_controller.dart';

/// Create (`/farms/new`) or edit (`/farms/:id/edit`) a farm using universal custom fields.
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
          padding: const EdgeInsets.all(20),
          children: [
            Obx(() {
              final error = _controller.formError.value;
              if (error == null) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.error.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    error,
                    style: TextStyle(color: theme.colorScheme.error, fontWeight: FontWeight.w600),
                  ),
                ),
              );
            }),
            AppFormSection(
              title: 'Farm Information',
              subtitle: 'Enter the details of your agricultural farm or site.',
              children: [
                Obx(
                  () => AppTextField(
                    controller: _name,
                    label: 'farm.field.name'.tr,
                    hint: 'e.g. Green Valley Farm',
                    prefixIcon: Icons.agriculture_outlined,
                    textInputAction: TextInputAction.next,
                    errorText: _controller.fieldErrors['name'],
                  ),
                ),
                const SizedBox(height: 16),
                Obx(
                  () => AppTextField(
                    controller: _location,
                    label: 'farm.field.location'.tr,
                    hint: 'e.g. Kathmandu Valley',
                    prefixIcon: Icons.place_outlined,
                    textInputAction: TextInputAction.next,
                    errorText: _controller.fieldErrors['location'],
                  ),
                ),
                const SizedBox(height: 16),
                Obx(
                  () => AppMultilineField(
                    controller: _description,
                    label: 'farm.field.description'.tr,
                    hint: 'Optional notes or description about this farm...',
                    errorText: _controller.fieldErrors['description'],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Obx(
              () => AppButton(
                label: 'common.save'.tr,
                icon: Icons.check,
                isLoading: _controller.isSaving.value || _controller.isLoading.value,
                onPressed: _save,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
