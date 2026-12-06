import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:naseh_digital/features/advisors/domain/entities/consultant.dart';
import 'package:naseh_digital/features/advisors/presentation/cubits/advisors_cubit.dart';
import 'package:naseh_digital/features/advisors/presentation/cubits/advisors_state.dart';
import 'package:naseh_digital/features/advisors/presentation/widgets/advisor_cards.dart';
import 'package:naseh_digital/core/theme/app_images.dart';
import 'package:naseh_digital/core/theme/app_colors.dart';

class AdvisorsPage extends StatelessWidget {
  const AdvisorsPage({super.key, required this.consultants});

  final List<Consultant> consultants;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AdvisorsCubit(consultants: consultants),
      child: Scaffold(
        appBar: _buildAppBar(context),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const _SearchField(),
              const SizedBox(height: 18),
              const Expanded(child: _AdvisorsGrid()),
            ],
          ),
        ),
      ),
    );
  }

  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      title: const Text('المستشارين'),
      automaticallyImplyLeading: false,
      titleSpacing: 20,
      backgroundColor: appColor,
      actions: [
        Padding(
          padding: const EdgeInsetsDirectional.only(end: 10),
          child: IconButton(
            onPressed: context.pop,
            icon: SvgPicture.asset(AppImages.left),
          ),
        ),
      ],
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: seachColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: TextFormField(
        decoration: const InputDecoration(
          suffixIcon: Icon(Icons.search, color: Color(0xffA4ACB9)),
          border: InputBorder.none,
          hintText: 'ابحث هنا..',
          hintStyle: TextStyle(
            color: Color(0xff818898),
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
        style: const TextStyle(fontSize: 14, color: Colors.black),
        onChanged: context.read<AdvisorsCubit>().search,
      ),
    );
  }
}

class _AdvisorsGrid extends StatelessWidget {
  const _AdvisorsGrid();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AdvisorsCubit, AdvisorsState>(
      builder: (context, state) => GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 18,
          crossAxisSpacing: 18,
          childAspectRatio: 0.9,
        ),
        itemCount: state.visible.length,
        itemBuilder: (_, index) =>
            AdvisorCard(consultant: state.visible[index], isGrid: true),
      ),
    );
  }
}
