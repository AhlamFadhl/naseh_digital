import 'package:expandable/expandable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:naseh_digital/core/theme/app_images.dart';
import 'package:naseh_digital/core/widgets/my_text.dart';
import 'package:naseh_digital/core/theme/app_colors.dart';

class FAQPage extends StatelessWidget {
  const FAQPage({super.key});

  @override
  Widget build(BuildContext context) {
      return Scaffold(
      appBar: AppBar(
        backgroundColor: appColor,
        title: const Text('الأسئلة الشائعة'),
       automaticallyImplyLeading: false,
       titleSpacing: 20,
        actions: [
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 10),
                child: IconButton(
                  onPressed: () {
                    context.pop();
                  },
                  icon: SvgPicture.asset(AppImages.left),
                ),
              ),
        ],
      ),
      body: SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              buildCarAsk(
                'ما هي شروط الحصول على الخدمة؟',
                '''
      - ان يكون المشروع من فئة المشاريع الصغيرة او الريادية.
      - موقع المشروع في اليمن.
      ''',
              ),
              const SizedBox(
                height: 12,
              ),
              buildCarAsk(
                'كم عدد الاستشارات الممكن تسجيلها؟',
                '''
     لا يوجد عدد محدد، ممكن رفع أي عدد وفي أي مجال.
      ''',
              ),
        
              const SizedBox(
                height: 12,
              ),
              buildCarAsk(
                'خلال كم من الوقت سيتم الرد على الاستشارة ؟',
                '''
      سيتم الرد على الاستشارة الواحدة خلال 24 ساعة كحد أقصى.
      ''',
              ),
              const SizedBox(
                height: 12,
              ),
              buildCarAsk(
                'هل هناك رسوم مقابل الخدمة؟',
                '''
  الخدمات مجانية 100% 
      ''',
              ),
              const SizedBox(
                height: 12,
              ),
              buildCarAsk(
                'ما اللغة التي تقدم بها الخدمة؟',
                '''
      كل الخدمات تقدم باللغة العربية.
      ''',
              ),
            ],
          ),
        ),
      ),
    );
 
  }

    Widget buildCarAsk(String qst, String ansr) => Container(
        padding: const EdgeInsets.all(10),
      //  height: 85,
        decoration: BoxDecoration(

          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
           BoxShadow(
                color: Color(0xff1B1956).withValues(alpha:  0.06),
                blurRadius: 40,
                offset: const Offset(1, 13),
                spreadRadius: 0),
          ],
        ),
        child: ExpandablePanel(
          header: Row(
            children: [
              Container(
                  padding: const EdgeInsets.all(12),
             
                  child:  SvgPicture.asset(
                    AppImages.question,
                   
                  )),
              const SizedBox(
                width: 10,
              ),
              Expanded(
                child: MyText(
                  qst,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          expanded: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Divider(
                color: dividerColor,
              ),
              MyText(
                ansr,
                color: grayTextColor3,
              ),
            ],
          ),
          collapsed: Container(),
        ),
      );
}