class PostModel {
  String? itemId;
  String? itemTitle;
  String? itemCategory;
  String? itemDescription;
  String? itemPhoto;
  String? campusBuilding;
  String? specificLocation;
  String? date;
  String? uid;
  String? postType;

  PostModel(
      {this.itemId,
        this.itemTitle,
        this.itemCategory,
        this.itemDescription,
        this.itemPhoto,
        this.campusBuilding,
        this.specificLocation,
        this.date,
        this.uid,
        this.postType});

  PostModel.fromJson(Map<String, dynamic> json) {
    itemId = json['item_id'];
    itemTitle = json['item_title'];
    itemCategory = json['item_category'];
    itemDescription = json['item_description'];
    itemPhoto = json['item_photo'];
    campusBuilding = json['campus_building'];
    specificLocation = json['specific_location'];
    date = json['date'];
    uid = json['uid'];
    postType = json['post_type'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['item_id'] = itemId;
    data['item_title'] = itemTitle;
    data['item_category'] = itemCategory;
    data['item_description'] = itemDescription;
    data['item_photo'] = itemPhoto;
    data['campus_building'] = campusBuilding;
    data['specific_location'] = specificLocation;
    data['date'] = date;
    data['uid'] = uid;
    data['post_type'] = postType;
    return data;
  }
}
