class BannerModel {
  String? id;
  String? image;
  bool? isEnable;

  BannerModel({this.id, this.image, this.isEnable});

  BannerModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    image = json['image'];
    isEnable = json['isEnable'] ?? true;
  }

  @override
  String toString() {
    return 'BannerModel{id: $id, image: $image, isEnable: $isEnable}';
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['image'] = image;
    data['isEnable'] = isEnable ?? true;
    return data;
  }
}
