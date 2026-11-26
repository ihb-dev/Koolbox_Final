class RolePermissionModel {
  String? id;
  String? roleTitle;
  bool? isEdit;
  List<PermissionModel>? permissions;

  RolePermissionModel({this.id, this.roleTitle, this.permissions});

  RolePermissionModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    roleTitle = json['role_title'];
    isEdit = json['isEdit'] ?? true;
    if (json['permissions'] != null) {
      permissions = <PermissionModel>[];
      json['permissions'].forEach((v) {
        permissions!.add(PermissionModel.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['role_title'] = roleTitle;
    data['isEdit'] = isEdit ?? true;
    if (permissions != null) {
      data['permissions'] = permissions!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class PermissionModel {
  bool? isUpdate;
  bool? isCreate;
  bool? isDelete;
  bool? isView;
  String? title;

  PermissionModel({this.isUpdate, this.isCreate, this.isDelete, this.isView, this.title});

  PermissionModel.fromJson(Map<String, dynamic> json) {
    isUpdate = json['isUpdate'] ?? false;
    isCreate = json['isCreate'] ?? false;
    isDelete = json['isDelete'] ?? false;
    isView = json['isView'] ?? false;
    title = json['title'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['isUpdate'] = isUpdate ?? false;
    data['isCreate'] = isCreate ?? false;
    data['isDelete'] = isDelete ?? false;
    data['isView'] = isView ?? false;
    data['title'] = title;
    return data;
  }
}
