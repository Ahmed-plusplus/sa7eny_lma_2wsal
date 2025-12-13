import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sa7eny_lma_2wsal/cubit/alarm_time_cubit/alarm_time_cubit.dart';
import 'package:sa7eny_lma_2wsal/shared/extensions/color_extension.dart';
import 'package:sa7eny_lma_2wsal/shared/statics/custom_utils.dart';
import 'package:sa7eny_lma_2wsal/shared/transportation_type.dart';

class SettingsScreen extends StatelessWidget {
  SettingsScreen({super.key});

  late AlarmTimeCubit _cubit;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _appBar(context),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _alarmTime(context),
            // _transportationType(context),
          ],
        ),
      ),
    );
  }

  AppBar _appBar(context) => AppBar(
        title: Text(
          'صحينى لما اوصل',
          style: TextStyle(color: Colors.orangeAccent.shade100.invertColor()),
        ),
        backgroundColor: Colors.orangeAccent.shade100,
        leading: IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: Icon(Icons.arrow_back)),
      );

  _alarmTime(BuildContext context) => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            onPressed: () => _cubit.increaseTime(),
            icon: Icon(Icons.add),
          ),
          BlocConsumer(
            listener: (context, state) {},
            builder: (context, state) {
              _cubit = AlarmTimeCubit.get(context);
              return Text('${_cubit.time} minutes');
            },
          ),
          IconButton(
            onPressed: () => _cubit.decreaseTime()
                ? null
                : CustomUtils.showToast(
                    context: context,
                    text: 'لا يمكن تقليل الوقت اقل من دقيقة',
                  ),
            icon: Icon(Icons.remove),
          ),
        ],
      );

  // _transportationType(BuildContext context) => ListView.builder(
  //   physics: const NeverScrollableScrollPhysics(),
  //   itemBuilder: (context, index) {
  //     return GestureDetector(
  //       onTap: () => cubit.onChangeRadio(index),
  //       child: Row(
  //         mainAxisAlignment: MainAxisAlignment.end,
  //         mainAxisSize: MainAxisSize.min,
  //         children: [
  //           Text(transport[index].toString(), textAlign: TextAlign.end,),
  //           Radio<String>(
  //             value: transport[index],
  //             groupValue: transport[cubit.currentSelection],
  //             onChanged: (value) {
  //               callBack(value);
  //               cubit.onChangeRadio(index);
  //             },
  //             visualDensity: const VisualDensity(
  //                 horizontal: VisualDensity.minimumDensity,
  //                 vertical: VisualDensity.minimumDensity),
  //             materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
  //           ),
  //         ],
  //       ),
  //     );
  //   },
  //   shrinkWrap: true,
  //   itemCount: transport.length,
  // );
}
