import 'dart:typed_data';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../models/product.dart';

class GeminiService {
  static const String _apiKey = 'AIzaSyAf1moAFN1M8XOSs2mMsJGQtjoKeDxDZfk';
  final GenerativeModel _model;
  final GenerativeModel _visionModel;

  GeminiService()
      : _model = GenerativeModel(
          model: 'gemini-2.5-flash', // ใช้รุ่นที่เสถียรและรองรับ Multimodal
          apiKey: _apiKey,
        ),
        _visionModel = GenerativeModel(
          model: 'gemini-2.5-flash',
          apiKey: _apiKey,
        );

  Future<String> getPriceRecommendation(String name, String description, {Uint8List? imageBytes}) async {
    if (_apiKey.startsWith('YOUR_')) return "กรุณาตั้งค่า API Key";
    
    // Prompt แบบ Fix Format พร้อมบังคับเช็คราคาตลาด
    final String instruction = """
คุณคือผู้เชี่ยวชาญด้านราคาสินค้ามือสองในไทย หน้าที่ของคุณคือวิเคราะห์ราคาตลาดปัจจุบัน (Market Price) จากฐานข้อมูลและเทรนด์ล่าสุด
จากนั้นให้ประเมินราคาสินค้าที่ผู้ใช้ส่งมา โดยต้องตอบกลับในรูปแบบ (Format) นี้เท่านั้น ห้ามมีคำนำหรือคำตาม:

ราคาตลาดตอนนี้: [ระบุช่วงราคาตลาด เช่น 1,200 - 1,800] บาท
ราคาแนะนำสำหรับชิ้นนี้: [ระบุตัวเลขเดียว] บาท
วิเคราะห์จาก AI: [เปรียบเทียบสภาพสินค้าในรูปกับราคาตลาด และบอกเหตุผลสั้นๆ 1 ประโยค]

หากข้อมูลไม่เพียงพอหรือรูปภาพไม่ชัดเจนให้ตอบว่า:
ราคาตลาดตอนนี้: ไม่ทราบ
ราคาแนะนำสำหรับชิ้นนี้: 0 บาท
วิเคราะห์จาก AI: ข้อมูลไม่เพียงพอต่อการประเมินราคาตลาด
""";

    try {
      if (imageBytes != null) {
        final prompt = TextPart("$instruction\nสินค้าคือ: $name, รายละเอียด: $description\n(โปรดดูสภาพสินค้าจากรูปภาพประกอบการค้นหาราคาตลาด)");
        final imagePart = DataPart('image/jpeg', imageBytes);
        final response = await _visionModel.generateContent([
          Content.multi([prompt, imagePart])
        ]);
        return response.text ?? "ไม่สามารถประเมินได้";
      } else {
        final prompt = "$instruction\nสินค้าคือ: $name, รายละเอียด: $description";
        final response = await _model.generateContent([Content.text(prompt)]);
        return response.text ?? "ไม่สามารถประเมินได้";
      }
    } catch (e) {
      return "เกิดข้อผิดพลาดในการวิเคราะห์: $e";
    }
  }

  Future<List<Product>> searchProducts(String query, List<Product> allProducts) async {
    if (_apiKey.startsWith('YOUR_')) {
       return allProducts.where((p) => p.name.toLowerCase().contains(query.toLowerCase())).toList();
    }

    try {
      final productListString = allProducts.map((p) => "ID: ${p.id}, Name: ${p.name}, Desc: ${p.description}").join("\n");
      
      final prompt = """
ในฐานะ Search Engine จงวิเคราะห์คำค้นหา: "$query"
เปรียบเทียบกับรายการสินค้าด้านล่างนี้:
$productListString

คำสั่ง: คืนค่าเป็น "ID เท่านั้น" คั่นด้วยเครื่องหมายจุลภาค (เช่น 1,2,3) 
หากไม่พบเลยให้ตอบว่า "none" ห้ามมีคำบรรยายอื่นแทรก
""";
      
      final content = [Content.text(prompt)];
      final response = await _model.generateContent(content);
      final text = response.text?.toLowerCase().trim() ?? "";
      
      if (text == 'none' || text.isEmpty) return [];
      
      final resultIds = text.split(',');
      return allProducts.where((p) => resultIds.any((id) => id.trim().replaceAll('.', '') == p.id)).toList();
    } catch (e) {
      return [];
    }
  }
}
