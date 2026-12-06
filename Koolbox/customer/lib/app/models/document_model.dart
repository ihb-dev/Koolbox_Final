class DocumentModel {
  String? id;
  bool? active;
  bool? isTwoSide;
  String? title;
  String? type;

  DocumentModel({
    this.id,
    this.title,
    this.active,
    this.isTwoSide,
    this.type,
  });

  DocumentModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    title = json['title'];
    isTwoSide = json['isTwoSide'];
    active = json['active'];
    type = json['type'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['title'] = title;
    data['active'] = active;
    data['isTwoSide'] = isTwoSide;
    data['type'] = type;
    return data;
  }
}

class OwnerVerifyDocumentModel {
  String? documentId;
  List<dynamic>? documentImage;
  String? status;
  String? rejectedReason;

  OwnerVerifyDocumentModel(
      {this.documentId, this.documentImage, this.status, this.rejectedReason});

  OwnerVerifyDocumentModel.fromJson(Map<String, dynamic> json) {
    documentId = json['documentId'];
    documentImage = json["documentImage"] ?? [];
    status = json['status'];
    rejectedReason = json['rejectedReason'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['documentId'] = documentId;
    data['documentImage'] = documentImage ?? [];
    data['status'] = status;
    data['rejectedReason'] = rejectedReason;
    return data;
  }
}

class DriverVerifyDocumentModel {
  String? documentId;
  List<dynamic>? documentImage;
  bool? isVerify;
  bool? isTwoSide;

  DriverVerifyDocumentModel(
      {this.documentId,
      required this.documentImage,
      this.isVerify,
      this.isTwoSide});

  DriverVerifyDocumentModel.fromJson(Map<String, dynamic> json) {
    documentId = json['documentId'];
    documentImage = json["documentImage"] ?? [];
    isVerify = json['isVerify'];
    isTwoSide = json['isTwoSide'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['documentId'] = documentId;
    data['documentImage'] = documentImage ?? [];
    data['isVerify'] = isVerify;
    data['isTwoSide'] = isTwoSide;
    return data;
  }
}
