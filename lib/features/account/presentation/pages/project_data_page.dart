import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:naseh_digital/core/di/injection_container.dart';
import 'package:naseh_digital/core/entities/reference_options.dart';
import 'package:naseh_digital/core/services/location_lookup_service.dart';
import 'package:naseh_digital/core/state/submit_state.dart';
import 'package:naseh_digital/core/storage/session_manager.dart';
import 'package:naseh_digital/core/utils/toast_service.dart';
import 'package:naseh_digital/core/utils/validators.dart';
import 'package:naseh_digital/features/account/presentation/cubits/project_data_cubit.dart';
import 'package:naseh_digital/features/account/presentation/cubits/project_data_state.dart';
import 'package:naseh_digital/features/account/presentation/widgets/account_widgets.dart';
import 'package:naseh_digital/core/theme/app_images.dart';
import 'package:naseh_digital/core/widgets/inputs/select_field.dart';
import 'package:naseh_digital/core/widgets/my_button.dart';
import 'package:naseh_digital/core/widgets/inputs/text_fields.dart';

class ProjectDataPage extends StatefulWidget {
  const ProjectDataPage({super.key});

  @override
  State<ProjectDataPage> createState() => _ProjectDataPageState();
}

class _ProjectDataPageState extends State<ProjectDataPage> {
  final _formKey = GlobalKey<FormState>();
  final _lookup = sl<LocationLookupService>();
  late final ProjectDataCubit _cubit;
  late final TextEditingController _ownerController;
  late final TextEditingController _nameController;
  late final TextEditingController _ideaController;
  late final TextEditingController _locationController;
  late final TextEditingController _typeController;
  late final TextEditingController _ageController;
  late final TextEditingController _cityController;
  late final TextEditingController _directorateController;

  @override
  void initState() {
    super.initState();
    final project = sl<SessionManager>().currentUser?.project;
    _cubit = sl<ProjectDataCubit>();
    final s = _cubit.state;
    _ownerController = TextEditingController(text: project?.ownerName ?? '');
    _nameController = TextEditingController(text: project?.name ?? '');
    _ideaController = TextEditingController(text: project?.idea ?? '');
    _locationController = TextEditingController(text: s.location?.name ?? '');
    _typeController = TextEditingController(text: s.type?.name ?? '');
    _ageController = TextEditingController(text: s.age?.name ?? '');
    _cityController = TextEditingController(text: s.city?.name ?? '');
    _directorateController =
        TextEditingController(text: s.directorate?.name ?? '');
  }

  @override
  void dispose() {
    for (final c in [
      _ownerController,
      _nameController,
      _ideaController,
      _locationController,
      _typeController,
      _ageController,
      _cityController,
      _directorateController,
    ]) {
      c.dispose();
    }
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child: BlocConsumer<ProjectDataCubit, ProjectDataState>(
        listenWhen: (p, c) => p.submit.status != c.submit.status,
        listener: _onStateChanged,
        builder: (context, state) => Scaffold(
          appBar: buildAccountAppBar(context, 'بيانات المشروع'),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(key: _formKey, child: _buildForm(state)),
          ),
        ),
      ),
    );
  }

  void _onStateChanged(BuildContext context, ProjectDataState state) {
    final toast = sl<ToastService>();
    if (state.submit.status == SubmitStatus.failure) {
      toast.showMessage(state.submit.failure!.message);
    } else if (state.submit.status == SubmitStatus.success) {
      toast.showMessage('تم التعديل بنجاح');
      context.pop();
    }
  }

  Widget _buildForm(ProjectDataState state) {
    return Column(
      children: [
        const SizedBox(height: 20),
        FormHeaderIcon(
          child: SvgPicture.asset(AppImages.projectData, width: 20, height: 25),
        ),
        const SizedBox(height: 40),
        _text(_ownerController, Validators.ownerName, 'اسمك'),
        const SizedBox(height: 20),
        _text(_nameController, Validators.projectName, 'اسم المشروع'),
        const SizedBox(height: 20),
        _text(_ideaController, Validators.projectIdea, 'فكرة المشروع'),
        const SizedBox(height: 20),
        _dropdown(_locationController, 'مكان المحل', _lookup.locations,
            state.location, Validators.location, _cubit.selectLocation),
        const SizedBox(height: 20),
        _pair(
          _dropdown(_typeController, 'نوع المشروع', _lookup.projectTypes,
              state.type, Validators.projectType, _cubit.selectProjectType),
          _dropdown(_ageController, 'عمر المشروع', _lookup.projectAges,
              state.age, Validators.projectAge, _cubit.selectProjectAge),
        ),
        const SizedBox(height: 20),
        _pair(
          _dropdown(_cityController, 'المحافظة', _lookup.cities, state.city,
              Validators.city, _onCitySelected),
          _dropdown(_directorateController, 'المديرية', state.directorates,
              state.directorate, Validators.directorate,
              _cubit.selectDirectorate),
        ),
        const SizedBox(height: 20),
        MyButton(
          loading: state.submit.isSubmitting,
          title: 'تعديل البيانات',
          onTap: _submit,
        ),
      ],
    );
  }

  void _onCitySelected(String name) {
    _directorateController.clear();
    _cubit.selectCity(name);
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    _cubit.submit(
      ownerName: _ownerController.text,
      projectName: _nameController.text,
      projectIdea: _ideaController.text,
    );
  }

  Widget _text(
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

  Widget _pair(Widget first, Widget second) {
    return Row(
      children: [
        Expanded(child: first),
        const SizedBox(width: 20),
        Expanded(child: second),
      ],
    );
  }

  Widget _dropdown(
    TextEditingController controller,
    String placeholder,
    List<ReferenceOption> options,
    ReferenceOption? selected,
    FormFieldValidator<String> validator,
    void Function(String) onSelected,
  ) {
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
