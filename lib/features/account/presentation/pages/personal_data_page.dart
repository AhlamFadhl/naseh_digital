import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:naseh_digital/core/di/injection_container.dart';
import 'package:naseh_digital/core/state/submit_state.dart';
import 'package:naseh_digital/core/storage/session_manager.dart';
import 'package:naseh_digital/core/utils/toast_service.dart';
import 'package:naseh_digital/core/utils/validators.dart';
import 'package:naseh_digital/features/account/presentation/cubits/personal_data_cubit.dart';
import 'package:naseh_digital/features/account/presentation/widgets/account_widgets.dart';
import 'package:naseh_digital/core/theme/app_images.dart';
import 'package:naseh_digital/core/widgets/my_button.dart';
import 'package:naseh_digital/core/widgets/inputs/text_fields.dart';
import 'package:naseh_digital/core/widgets/phone_number_field.dart';

class PersonalDataPage extends StatefulWidget {
  const PersonalDataPage({super.key});

  @override
  State<PersonalDataPage> createState() => _PersonalDataPageState();
}

class _PersonalDataPageState extends State<PersonalDataPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  String _dialCode = PersonalDataCubit.defaultDialCode;

  @override
  void initState() {
    super.initState();
    final user = sl<SessionManager>().currentUser;
    _emailController = TextEditingController(text: user?.email ?? '');
    _nameController = TextEditingController(text: user?.name ?? '');
    _phoneController = TextEditingController(text: user?.phone ?? '');
  }

  @override
  void dispose() {
    _emailController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<PersonalDataCubit>(),
      child: BlocConsumer<PersonalDataCubit, SubmitState>(
        listenWhen: (p, c) => p.status != c.status,
        listener: _onStateChanged,
        builder: (context, state) => Scaffold(
          appBar: buildAccountAppBar(context, 'بياناتي الشخصية'),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(key: _formKey, child: _buildForm(context, state)),
          ),
        ),
      ),
    );
  }

  void _onStateChanged(BuildContext context, SubmitState state) {
    final toast = sl<ToastService>();
    if (state.status == SubmitStatus.failure) {
      toast.showMessage(state.failure!.message);
    } else if (state.status == SubmitStatus.success) {
      toast.showMessage('تم التعديل بنجاح');
      context.pop();
    }
  }

  Widget _buildForm(BuildContext context, SubmitState state) {
    return Column(
      children: [
        const SizedBox(height: 40),
        FormHeaderIcon(child: SvgPicture.asset(AppImages.personalData)),
        const SizedBox(height: 30),
        MyTextFormField(
          controller: _emailController,
          validator: Validators.email,
          placeHolder: 'your@email.com',
          keyboardType: TextInputType.emailAddress,
          prefexIcon: SvgPicture.asset(
            AppImages.email,
            width: 10,
            height: 10,
            fit: BoxFit.scaleDown,
          ),
        ),
        const SizedBox(height: 20),
        PhoneNumberField(
          controller: _phoneController,
          validator: (_) => null,
          initialDialCode: PersonalDataCubit.defaultDialCode,
          onDialCodeChanged: (code) => _dialCode = code,
        ),
        const SizedBox(height: 20),
        MyTextFormField(
          controller: _nameController,
          validator: Validators.ownerName,
          placeHolder: 'اسمك',
          prefexIcon: SvgPicture.asset(AppImages.user, fit: BoxFit.scaleDown),
        ),
        const SizedBox(height: 30),
        MyButton(
          loading: state.isSubmitting,
          title: 'تعديل البيانات',
          onTap: () => _submit(context),
        ),
      ],
    );
  }

  void _submit(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;
    context.read<PersonalDataCubit>().submit(
          name: _nameController.text,
          email: _emailController.text,
          phone: _phoneController.text,
          dialCode: _dialCode,
        );
  }
}
