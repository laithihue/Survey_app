import 'package:survey_app/app/service/database/db_respository.dart';

import '/app/controllers/controller.dart';
import 'package:flutter/widgets.dart';

class SurveyResultController extends Controller {
  final DatabaseRepository _databasRepository = DatabaseRepository();
  List<Map<String, dynamic>> listSurvey = [];

  @override
  construct(BuildContext context) async {
    super.construct(context);
  }

  Future<void> loadData(int doiTuongId) async {
    listSurvey = await _databasRepository.getSurveyListByObject(doiTuongId);
  }
}
