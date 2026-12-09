import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:naseh_digital/app/router/route_names.dart';
import 'package:naseh_digital/core/di/injection_container.dart';
import 'package:naseh_digital/core/entities/reference_options.dart';
import 'package:naseh_digital/core/services/location_lookup_service.dart';
import 'package:naseh_digital/core/utils/toast_service.dart';
import 'package:naseh_digital/core/utils/validators.dart';
import 'package:naseh_digital/features/auth/presentation/cubits/register_cubit.dart';
import 'package:naseh_digital/features/auth/presentation/cubits/register_state.dart';
import 'package:naseh_digital/core/widgets/plain_app_bar.dart';
import 'package:naseh_digital/core/theme/app_images.dart';
import 'package:naseh_digital/core/widgets/inputs/select_field.dart';
import 'package:naseh_digital/core/widgets/my_button.dart';
import 'package:naseh_digital/core/widgets/my_header.dart';
import 'package:naseh_digital/core/widgets/inputs/text_fields.dart';

class ProjectSetupPage extends StatefulWidget {
  const ProjectSetupPage({super.key});

  @override
  State<ProjectSetupPage> createState() => _ProjectSetupPageState();
}

class _ProjectSetupPageState extends State<ProjectSetupPage> {
  final _formKey = GlobalKey<FormState>();
  final _ownerController = TextEditingController();
  final _projectNameController = TextEditingController();
  final _projectIdeaController = TextEditingController();
  final _locationController = TextEditingController();
  final _typeController = TextEditingController();
  final _ageController = TextEditingController();
  final _cityController = TextEditingController();
  final _directorateController = TextEditingController();
  final _lookup = sl<LocationLookupService>();

  @override
  void dispose() {
    for (final c in [
      _ownerController,
      _projectNameController,
      _projectIdeaController,
      _locationController,
      _typeController,
      _ageController,
      _cityController,
      _directorateController,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<RegisterCubit, RegisterState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: _onStateChanged,
      builder:
          (context, state) => Scaffold(
            appBar: buildPlainAppBar(),
            body: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  MyHeader(
                    title: 'انشاء حساب جديد',
                    subtitle: 'بيانات مشروعك',
                    image: AppImages.projectData,
                  ),
                  Form(key: _formKey, child: _buildForm(context, state)),
                ],
              ),
            ),
          ),
    );
  }

  void _onStateChanged(BuildContext context, RegisterState state) {
    if (ModalRoute.of(context)?.isCurrent != true) return;
    if (state.status == RegisterStatus.verificationCodeSent) {
      context.pushNamed(RouteNames.registerVerification);
    } else if (state.status == RegisterStatus.success) {
      context.read<RegisterCubit>().reset();
      context.goNamed(RouteNames.evaluation);
    } else if (state.status == RegisterStatus.failure) {
      sl<ToastService>().showMessage(state.failure!.message);
    }
  }

  Widget _buildForm(BuildContext context, RegisterState state) {
    final cubit = context.read<RegisterCubit>();
    return Column(
      children: [
        _textField(_ownerController, Validators.ownerName, 'اسمك'),
        const SizedBox(height: 20),
        _textField(
          _projectNameController,
          Validators.projectName,
          'اسم المشروع',
        ),
        const SizedBox(height: 20),
        _textField(
          _projectIdeaController,
          Validators.projectIdea,
          'فكرة المشروع',
        ),
        const SizedBox(height: 20),
        _dropdown(
          controller: _locationController,
          placeholder: 'مكان المحل',
          options: _lookup.locations,
          selected: state.location,
          validator: Validators.location,
          onSelected: cubit.selectLocation,
        ),
        const SizedBox(height: 20),
        _pairRow(
          _dropdown(
            controller: _typeController,
            placeholder: 'نوع المشروع',
            options: _lookup.projectTypes,
            selected: state.type,
            validator: Validators.projectType,
            onSelected: cubit.selectProjectType,
          ),
          _dropdown(
            controller: _ageController,
            placeholder: 'عمر المشروع',
            options: _lookup.projectAges,
            selected: state.age,
            validator: Validators.projectAge,
            onSelected: cubit.selectProjectAge,
          ),
        ),
        const SizedBox(height: 20),
        _pairRow(
          _dropdown(
            controller: _cityController,
            placeholder: 'المحافظة',
            options: _lookup.cities,
            selected: state.city,
            validator: Validators.city,
            onSelected: (name) => _onCitySelected(cubit, name),
          ),
          _dropdown(
            controller: _directorateController,
            placeholder: 'المديرية',
            options: state.directorates,
            selected: state.directorate,
            validator: Validators.directorate,
            onSelected: cubit.selectDirectorate,
          ),
        ),
        const SizedBox(height: 20),
        MyButton(
          loading: state.isSubmitting,
          title: 'انشاء الحساب',
          onTap: () => _submit(cubit),
        ),
      ],
    );
  }

  void _onCitySelected(RegisterCubit cubit, String name) {
    _directorateController.clear();
    cubit.selectCity(name);
  }

  void _submit(RegisterCubit cubit) {
    if (!_formKey.currentState!.validate()) return;
    cubit.submitProjectStep(
      ownerName: _ownerController.text,
      projectName: _projectNameController.text,
      projectIdea: _projectIdeaController.text,
    );
  }

  Widget _textField(
    TextEditingController controller,
    FormFieldValidator<String> validator,
    String placeHolder,
  ) {
    return MyTextFormField(
      controller: controller,
      validator: validator,
      placeHolder: placeHolder,
      maxLines: 1,
    );
  }

  Widget _pairRow(Widget first, Widget second) {
    return Row(
      children: [
        Expanded(child: first),
        const SizedBox(width: 20),
        Expanded(child: second),
      ],
    );
  }

  Widget _dropdown({
    required TextEditingController controller,
    required String placeholder,
    required List<ReferenceOption> options,
    required ReferenceOption? selected,
    required FormFieldValidator<String> validator,
    required void Function(String) onSelected,
  }) {
    return SelectField(
      onChanged: onSelected,
      values: options.map((e) => e.name).toList(),
      initialValue: selected?.name,
      controller: controller,
      placeholder: placeholder,
      validator: validator,
    );
  }
}
