import 'package:crm_flutter_app/features/opportunity/model/opportunity_model.dart';

class OpportunityStageGroup {
  final String name;
  final int count;
  final List<Opportunity> opportunities;

  OpportunityStageGroup({
    required this.name,
    required this.count,
    required this.opportunities,
  });

  factory OpportunityStageGroup.fromJson(Map<String, dynamic> json) {
    var oppList =
        (json['opportunities'] as List)
            .map((i) => Opportunity.fromJson(i))
            .toList();

    return OpportunityStageGroup(
      name: json['name'],
      count: json['count'],
      opportunities: oppList,
    );
  }
}
