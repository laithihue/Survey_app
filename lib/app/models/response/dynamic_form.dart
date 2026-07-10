class DynamicFormResponse {
  int? id;
  String? code;
  String? name;
  String? description;
  FormColumn? formColumn;
  FormColumn? labelColumn;
  List<FormFieldGroups>? formFieldGroups;
  List<FormFields>? formFields;

  DynamicFormResponse({
    this.id,
    this.code,
    this.name,
    this.description,
    this.formColumn,
    this.labelColumn,
    this.formFieldGroups,
    this.formFields,
  });

  DynamicFormResponse.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    code = json['code'];
    name = json['name'];
    description = json['description'];
    formColumn = json['identity_column'] != null
        ? new FormColumn.fromJson(json['identity_column'])
        : null;
    labelColumn = json['label_column'] != null
        ? new FormColumn.fromJson(json['label_column'])
        : null;
    if (json['form_field_groups'] != null) {
      formFieldGroups = <FormFieldGroups>[];
      json['form_field_groups'].forEach((v) {
        formFieldGroups!.add(new FormFieldGroups.fromJson(v));
      });
    }
    if (json['form_fields'] != null) {
      formFields = <FormFields>[];
      json['form_fields'].forEach((v) {
        formFields!.add(new FormFields.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['code'] = this.code;
    data['name'] = this.name;
    data['description'] = this.description;
    if (this.formColumn != null) {
      data['identity_column'] = this.formColumn!.toJson();
    }
    if (this.labelColumn != null) {
      data['label_column'] = this.labelColumn!.toJson();
    }
    if (this.formFieldGroups != null) {
      data['form_field_groups'] = this.formFieldGroups!
          .map((v) => v.toJson())
          .toList();
    }
    if (this.formFields != null) {
      data['form_fields'] = this.formFields!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class FormColumn {
  int? id;
  String? nameEn;
  String? nameVn;
  int? tableId;
  bool? require;
  String? columnName;
  String? dataType;
  int? characterMaxLength;
  bool? visible;
  bool? isIdentity;
  bool? isLabel;
  bool? isNullable;
  bool? permanent;
  int? thuTu;
  bool? hasCategory;
  bool? isSearchable;
  bool? readonly;
  int? lessColId;
  int? dataInRadiusOfLayer;
  int? lookupTableId;
  String? lookupData;
  String? typeData;

  FormColumn({
    required this.id,
    required this.nameEn,
    required this.nameVn,
    required this.tableId,
    required this.require,
    required this.columnName,
    required this.dataType,
    this.characterMaxLength,
    this.visible,
    this.isIdentity,
    this.isLabel,
    this.isNullable,
    this.permanent,
    this.thuTu,
    this.hasCategory,
    this.isSearchable,
    this.readonly,
    this.lessColId,
    this.dataInRadiusOfLayer,
    this.lookupTableId,
    this.lookupData,
    this.typeData,
  });

  FormColumn.fromJson(Map<String, dynamic> json) {
    id = json['id'] as int;
    nameEn = json['name_en'] as String? ?? '';
    nameVn = json['name_vn'] as String? ?? '';
    tableId = json['table_id'];
    require = json['require'];
    columnName = json['column_name'];
    dataType = json['data_type'];
    characterMaxLength = json['character_max_length'];
    visible = json['visible'];
    isIdentity = json['is_identity'];
    isLabel = json['is_label'];
    isNullable = json['is_nullable'];
    permanent = json['permanent'];
    thuTu = json['thu_tu'];
    hasCategory = json['has_category'];
    isSearchable = json['is_searchable'];
    readonly = json['readonly'];
    lessColId = json['less_col_id'];
    dataInRadiusOfLayer = json['data_in_radius_of_layer'];
    lookupTableId = json['lookup_table_id'];
    lookupData = json['lookup_data'];
    typeData = json['type_data'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name_en'] = this.nameEn;
    data['name_vn'] = this.nameVn;
    data['table_id'] = this.tableId;
    data['require'] = this.require;
    data['column_name'] = this.columnName;
    data['data_type'] = this.dataType;
    data['character_max_length'] = this.characterMaxLength;
    data['visible'] = this.visible;
    data['is_identity'] = this.isIdentity;
    data['is_label'] = this.isLabel;
    data['is_nullable'] = this.isNullable;
    data['permanent'] = this.permanent;
    data['thu_tu'] = this.thuTu;
    data['has_category'] = this.hasCategory;
    data['is_searchable'] = this.isSearchable;
    data['readonly'] = this.readonly;
    data['less_col_id'] = this.lessColId;
    data['data_in_radius_of_layer'] = this.dataInRadiusOfLayer;
    data['lookup_table_id'] = this.lookupTableId;
    data['lookup_data'] = this.lookupData;
    data['type_data'] = this.typeData;
    return data;
  }
}

class FormFieldGroups {
  String? name;
  int? orderId;
  List<FormFields>? fields;

  FormFieldGroups({this.name, this.orderId, this.fields});

  FormFieldGroups.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    orderId = json['order_id'];
    if (json['fields'] != null) {
      fields = <FormFields>[];
      json['fields'].forEach((v) {
        fields!.add(new FormFields.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['name'] = this.name;
    data['order_id'] = this.orderId;
    if (this.fields != null) {
      data['fields'] = this.fields!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class FormFields {
  String? label;
  int? order;
  FormColumn? column;

  FormFields({this.label, this.order, this.column});

  FormFields.fromJson(Map<String, dynamic> json) {
    label = json['label'];
    order = json['order'];
    column = json['column'] != null
        ? new FormColumn.fromJson(json['column'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['label'] = this.label;
    data['order'] = this.order;
    if (this.column != null) {
      data['column'] = this.column!.toJson();
    }
    return data;
  }
}
