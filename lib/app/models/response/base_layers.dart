class BaseLayersResponse {
  String? id;
  String? text;
  bool? expanded;
  String? icon;
  String? type;
  List<Items>? items;

  BaseLayersResponse({
    this.id,
    this.text,
    this.expanded,
    this.icon,
    this.type,
    this.items,
  });

  BaseLayersResponse.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    text = json['text'];
    expanded = json['expanded'];
    icon = json['icon'];
    type = json['type'];
    if (json['items'] != null) {
      items = <Items>[];
      json['items'].forEach((v) {
        items!.add(new Items.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['text'] = this.text;
    data['expanded'] = this.expanded;
    data['icon'] = this.icon;
    data['type'] = this.type;
    if (this.items != null) {
      data['items'] = this.items!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Items {
  String? id;
  String? text;
  Raw? raw;
  String? type;
  bool? selected;

  Items({this.id, this.text, this.raw, this.type, this.selected});

  Items.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    text = json['text'];
    raw = json['raw'] != null ? new Raw.fromJson(json['raw']) : null;
    type = json['type'];
    selected = json['selected'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['text'] = this.text;
    if (this.raw != null) {
      data['raw'] = this.raw!.toJson();
    }
    data['type'] = this.type;
    data['selected'] = this.selected;
    return data;
  }
}

class Raw {
  int? id;
  String? name;
  String? type;
  String? url;
  bool? visible;

  Raw({this.id, this.name, this.type, this.url, this.visible});

  Raw.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    type = json['type'];
    url = json['url'];
    visible = json['visible'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['type'] = this.type;
    data['url'] = this.url;
    data['visible'] = this.visible;
    return data;
  }
}
