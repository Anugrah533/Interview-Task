import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';

import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:totalx_task/controller/user_provider.dart';
import 'package:totalx_task/model/user_model.dart';
import 'package:uuid/uuid.dart';

class AddUserScreen extends StatefulWidget {
  @override
  State<AddUserScreen> createState() => _AddUserScreenState();
}

class _AddUserScreenState extends State<AddUserScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _ageController = TextEditingController();
  File? _image;

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) setState(() => _image = File(picked.path));
  }

  Future<String?> _uploadImage(String userId) async {
    if (_image == null) return null;
    final ref = FirebaseStorage.instance.ref().child('user_images/$userId.jpg');
    await ref.putFile(_image!);
    return await ref.getDownloadURL();
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);

    return Scaffold(
      appBar: AppBar(title: Text('Add a New User')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: _nameController, decoration: InputDecoration(labelText: 'Name')),
            TextField(controller: _phoneController, decoration: InputDecoration(labelText: 'Phone')),
            TextField(controller: _ageController, decoration: InputDecoration(labelText: 'Age'), keyboardType: TextInputType.number),
            SizedBox(height: 10),
            GestureDetector(
              onTap: _pickImage,
              child: _image == null
                  ? Container(height: 100, width: 100, color: Colors.grey, child: Icon(Icons.camera_alt))
                  : Image.file(_image!, height: 100, width: 100),
            ),
            SizedBox(height: 20),
            ElevatedButton(
                onPressed: () async {
                  final id = Uuid().v4();
                  final imageUrl = await _uploadImage(id);
                  final user = UserModel(
                    id: id,
                    name: _nameController.text.trim(),
                    phone: _phoneController.text.trim(),
                    age: int.parse(_ageController.text.trim()),
                    imageUrl: imageUrl,
                  );
                  await userProvider.addUser(user);
                  Navigator.pop(context);
                },
                child: Text('Add User')),
          ],
        ),
      ),
    );
  }
}
