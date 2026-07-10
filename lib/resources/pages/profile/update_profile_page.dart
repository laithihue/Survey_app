import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:nylo_framework/nylo_framework.dart';

import '../../../app/models/body_params/update_profile_.dart';
import '../../../app/models/response/dynamic_form.dart';
import '../../../app/models/response/infor_user.dart';
import '../../../app/networking/auth_api_service.dart';

class UpdateProfilePage extends NyStatefulWidget {
  static RouteView path = ("/update-profile", (_) => UpdateProfilePage());

  UpdateProfilePage({super.key})
    : super(child: () => _UpdateProfilePageState());
}

class _UpdateProfilePageState extends NyPage<UpdateProfilePage> {
  InforUserResponse? inforData;
  final _formKey = GlobalKey<FormBuilderState>();
  late final FormColumn _emailColumn;
  late final FormColumn _phoneColumn;
  late final FormColumn _fullnameColumn;
  late final FormColumn _addressColumn;
  late final FormColumn _genderColumn;
  late final FormColumn _dobColumn;
  //late final FormColumn _positionColumn;

  get init => () async {
    _initializeFormColumns();
  };

  void _initializeFormColumns() {
    _emailColumn = FormColumn(
      id: 0,
      nameEn: "",
      nameVn: "Email",
      tableId: 0,
      require: true,
      columnName: 'email',
      dataType: 'character varying',
    );
    _phoneColumn = FormColumn(
      id: 1,
      nameEn: "",
      nameVn: "Số điện thoại",
      tableId: 0,
      require: true,
      columnName: 'phone_number',
      dataType: 'character varying',
    );
    _fullnameColumn = FormColumn(
      id: 2,
      nameEn: "",
      nameVn: "Tên",
      tableId: 0,
      require: true,
      columnName: 'full_name',
      dataType: 'character varying',
    );
    _addressColumn = FormColumn(
      id: 3,
      nameEn: "",
      nameVn: "Địa chỉ",
      tableId: 0,
      require: true,
      columnName: 'address',
      dataType: 'character varying',
    );
    _genderColumn = FormColumn(
      id: 4,
      nameEn: "",
      nameVn: "Giới tính",
      tableId: 0,
      require: true,
      columnName: 'gender',
      dataType: 'character varying',
    );
    _dobColumn = FormColumn(
      id: 5,
      nameEn: "",
      nameVn: "Năm sinh",
      tableId: 0,
      require: true,
      columnName: 'date_of_birth',
      dataType: 'integer',
    );
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  bool get stateManaged => false;

  @override
  Widget view(BuildContext context) {
    inforData = data();

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: _buildAppBar(),
      body: SafeArea(
        child: FormBuilder(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 8),

                _buildSection(
                  title: 'Thông tin cá nhân',
                  children: [
                    _buildInputField(
                      _fullnameColumn,
                      inforData?.info?.fullName,
                    ),

                    _buildInputField(_emailColumn, inforData?.email),

                    _buildInputField(_phoneColumn, inforData?.phoneNumber),

                    _buildInputField(_addressColumn, inforData?.info?.address),

                    _buildInputField(_genderColumn, inforData?.info?.gender),

                    _buildInputField(_dobColumn, inforData?.info?.dob),
                  ],
                ),

                const SizedBox(height: 24),

                SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _handleSave,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Lưu thay đổi',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text('Chỉnh sửa hồ sơ'),
      leading: IconButton(
        onPressed: () => Navigator.pop(context),
        icon: const Icon(Icons.close),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 10),
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ),
          Card(
            elevation: 2,
            shadowColor: Colors.black12,
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(children: children),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputField(FormColumn column, dynamic initialValue) {
    final dataType = column.dataType?.toLowerCase() ?? '';

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: FormBuilderTextField(
        name: column.columnName ?? 'field_${column.id}',
        initialValue: dataType == 'integer'
            ? initialValue?.toString()
            : initialValue?.toString(),

        keyboardType: dataType == 'integer'
            ? TextInputType.number
            : TextInputType.text,

        decoration: InputDecoration(
          labelText: column.nameVn,
          hintText: 'Nhập ${column.nameVn?.toLowerCase() ?? ''}',

          filled: true,
          fillColor: Colors.grey.shade50,

          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),

          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),

          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),

          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.blue, width: 1.5),
          ),
        ),

        validator: FormBuilderValidators.compose([
          if (column.require == true)
            FormBuilderValidators.required(
              errorText: 'Không được để trống ${column.nameVn?.toLowerCase()}',
            ),

          if (column.columnName == 'email')
            FormBuilderValidators.email(
              errorText: 'Email không đúng định dạng',
            ),
        ]),
      ),
    );
  }

  void _handleSave() async {
    _formKey.currentState?.save();
    if (_formKey.currentState?.validate() == true) {
      Map<String, dynamic> formData = _formKey.currentState!.value;
      try {
        String? userId;
        String? groupId;
        if (inforData?.info?.userId != null) {
          userId = inforData!.info!.userId;
        } else if (inforData?.userGroup?.userId != null) {
          userId = inforData!.userGroup!.userId;
        }

        if (inforData?.userGroup?.groupId != null) {
          groupId = inforData!.userGroup!.groupId;
        }
        var req = UpdateProfileRequest(
          id: userId,
          username: inforData?.userName,
          fullName: formData['full_name']?.toString() ?? '',
          email: formData['email']?.toString() ?? '',
          phoneNumber: formData['phone_number']?.toString() ?? '',
          address: formData['address']?.toString() ?? '',
          dob: formData['date_of_birth'] != null
              ? int.tryParse(formData['date_of_birth'].toString())
              : null,
          gender: formData['gender']?.toString() ?? '',
          avatarPath: inforData?.avatarPath,
          groupId: groupId,
          lockoutEnabled: inforData?.lockoutEnabled,
        );
        //RestData<UpdateUserResponse>? response =
        await api<AuthApiService>((request) => request.updateUser(req));
        showToastSuccess(title: "Cập nhật hồ sơ thành công");
        if (mounted) {
          Navigator.pop(context, true);
        }
      } catch (e) {
        showToastDanger(title: "Đã có lỗi xảy ra: $e");
      }
    } else {
      showToastWarning(title: "Vui lòng kiểm tra lại các thông tin nhập liệu!");
    }
  }
}
