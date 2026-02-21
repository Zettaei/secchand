import 'package:flutter/foundation.dart'; // Add this for kIsWeb
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/gemini_service.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final GeminiService _geminiService = GeminiService();
  
  XFile? _imageFile; // Change File to XFile for web compatibility
  Uint8List? _webImage; // Store image bytes for web display
  final ImagePicker _picker = ImagePicker();
  bool _isAnalyzing = false;
  String _aiAdvice = "";

  Future<void> _pickImage() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
      );
      
      if (pickedFile != null) {
        if (kIsWeb) {
          final bytes = await pickedFile.readAsBytes();
          setState(() {
            _webImage = bytes;
            _imageFile = pickedFile;
            _aiAdvice = "";
          });
        } else {
          setState(() {
            _imageFile = pickedFile;
            _aiAdvice = "";
          });
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to pick image: $e')),
      );
    }
  }

  void _getAiAdvice() async {
    if (_nameController.text.isEmpty && _imageFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add a photo or product name for AI to analyze.')),
      );
      return;
    }

    setState(() {
      _isAnalyzing = true;
      _aiAdvice = "Gemini is analyzing your item...";
    });

    try {
      Uint8List? imageBytes;
      if (_imageFile != null) {
        imageBytes = await _imageFile!.readAsBytes();
      }

      final advice = await _geminiService.getPriceRecommendation(
        _nameController.text.isEmpty ? "Unknown Item" : _nameController.text,
        _descController.text,
        imageBytes: imageBytes,
      );

      setState(() {
        _aiAdvice = advice;
        _isAnalyzing = false;
      });
    } catch (e) {
      setState(() {
        _aiAdvice = "Analysis failed. Please check your internet or API Key.";
        _isAnalyzing = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sell / Trade Your Item')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Add Product Details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              
              // Image Picker UI - Fixed for Web
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 200,
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: Colors.grey[300]!, width: 2),
                  ),
                  child: _imageFile != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(15),
                          child: Stack(
                            children: [
                              kIsWeb 
                                ? Image.memory(_webImage!, fit: BoxFit.cover, width: double.infinity, height: double.infinity)
                                : Image.network(_imageFile!.path, fit: BoxFit.cover, width: double.infinity, height: double.infinity),
                              Positioned(
                                right: 8, top: 8,
                                child: CircleAvatar(
                                  backgroundColor: Colors.black54,
                                  child: IconButton(
                                    icon: const Icon(Icons.edit, color: Colors.white),
                                    onPressed: _pickImage,
                                  ),
                                ),
                              )
                            ],
                          ),
                        )
                      : const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_a_photo, size: 50, color: Colors.deepPurple),
                            SizedBox(height: 8),
                            Text('Add Photo for AI Price Estimation', style: TextStyle(color: Colors.deepPurple)),
                          ],
                        ),
                ),
              ),
              
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Product Name', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descController,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Brief Description', border: OutlineInputBorder()),
              ),
              
              const SizedBox(height: 20),
              
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.deepPurple[50],
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.deepPurple[200]!),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.auto_awesome, color: Colors.deepPurple),
                        const SizedBox(width: 8),
                        const Text('Gemini Price Advisor', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.deepPurple)),
                        const Spacer(),
                        ElevatedButton.icon(
                          onPressed: _isAnalyzing ? null : _getAiAdvice,
                          icon: _isAnalyzing 
                            ? const SizedBox(width: 15, height: 15, child: CircularProgressIndicator(strokeWidth: 2))
                            : const Icon(Icons.psychology),
                          label: const Text('Ask AI'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.deepPurple,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    if (_aiAdvice.isNotEmpty) ...[
                      const Divider(),
                      Text(_aiAdvice, style: const TextStyle(fontSize: 13, height: 1.4)),
                    ]
                  ],
                ),
              ),
              
              const SizedBox(height: 20),
              TextFormField(
                controller: _priceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Your Selling Price (฿)',
                  prefixText: '฿ ',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green[700],
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Product listed successfully!')),
                  );
                  Navigator.pop(context);
                },
                child: const Text('Post to Marketplace', style: TextStyle(fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
