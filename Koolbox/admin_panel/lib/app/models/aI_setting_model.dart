// ignore_for_file: file_names

class AISettingModel {
  String? id;
  String? maxToken;
  String? gptModel;
  bool? active;

  AISettingModel({this.id, this.maxToken, this.gptModel, this.active});

  AISettingModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    maxToken = json['max_token'];
    gptModel = json['gpt_model'];
    active = json['active'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['max_token'] = maxToken;
    data['gpt_model'] = gptModel;
    data['active'] = active;
    return data;
  }
}
