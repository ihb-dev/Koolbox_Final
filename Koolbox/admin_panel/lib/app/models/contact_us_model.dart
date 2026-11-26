class ContactUsModel {
  String? emailSubject;
  String? email;
  String? phoneNumber;
  String? address;
  String? androidURL;
  String? iosURL;

  ContactUsModel({this.emailSubject, this.email, this.phoneNumber, this.address , this.androidURL,this.iosURL});

  ContactUsModel.fromJson(Map<String, dynamic> json) {
    emailSubject = json['emailSubject'];
    email = json['email'];
    phoneNumber = json['phoneNumber'];
    address = json['Address'];
    androidURL = json['androidURL'];
    iosURL = json['iosURL'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['emailSubject'] = emailSubject;
    data['email'] = email;
    data['phoneNumber'] = phoneNumber;
    data['Address'] = address;
    data['androidURL'] = androidURL;
    data['iosURL'] = iosURL;
    return data;
  }
}
