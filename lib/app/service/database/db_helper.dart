import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null)
      return _database!; //dùng lại kết nối đã mở trc đó, tránh mở file nhiều lần
    _database = await _initDB('survey_v5.db'); //mở, tạo file dl
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath(); //lấy đg dẫn
    final path = join(dbPath, filePath); //ghép đg dẫn với tên tệp
    //await deleteDatabase(path);
    return await openDatabase(
      path,
      version: 3,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    ); //mở file
  }

  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Nếu phiên bản cũ nhỏ hơn 2, tiến hành tạo thêm bảng thứ 4
    if (oldVersion < 3) {
      try {
        // Câu lệnh SQL thêm cột vào bảng đang có sẵn
        await db.execute('''
          ALTER TABLE survey_result 
          ADD COLUMN is_synced INTEGER DEFAULT 0
        ''');
        print(
          "Đã nâng cấp DB lên version $newVersion: Thêm cột is_synced thành công!",
        );
      } catch (e) {
        print("Lỗi khi nâng cấp thêm cột is_synced: $e");
      }
    }
  }

  // Tạo bảng khớp với các trường trong file JSON của bạn
  Future _createDB(Database db, int version) async {
    //bảng đối tượng kế hoạch
    await db.execute('''
    CREATE TABLE survey_result (
        phieu_id INTEGER PRIMARY KEY,
        doi_tuong_id INTEGER ,
        info_data TEXT,
        coordinates TEXT,
        loai_id TEXT,
        images_path TEXT,
        updated_at TEXT,
        is_synced INTEGER DEFAULT 0
    )     ''');
  }
}
