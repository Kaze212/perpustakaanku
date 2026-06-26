import 'package:flutter/material.dart';
import 'app_database.dart';
import '../main.dart';

class AnggotaScreen extends StatefulWidget {
  const AnggotaScreen({super.key});

  @override
  State<AnggotaScreen> createState() => _AnggotaScreenState();
}

class _AnggotaScreenState extends State<AnggotaScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaCtrl = TextEditingController();
  final _nimCtrl = TextEditingController();
  final _jurusanCtrl = TextEditingController();
  final _noHpCtrl = TextEditingController();

  List<Anggota> _list = [];
  bool _isSaving = false;
  Anggota? _editingItem;
  final _editNamaCtrl = TextEditingController();
  final _editNimCtrl = TextEditingController();
  final _editJurusanCtrl = TextEditingController();
  final _editNoHpCtrl = TextEditingController();

  static const Color kPrimary = Color(0xFF1A5276);
  static const Color kAccent = Color(0xFF2E86C1);

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _nimCtrl.dispose();
    _jurusanCtrl.dispose();
    _noHpCtrl.dispose();
    _editNamaCtrl.dispose();
    _editNimCtrl.dispose();
    _editJurusanCtrl.dispose();
    _editNoHpCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final list = await db.getAllAnggota();
    setState(() => _list = list);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    await db.insertAnggota(Anggota(
      nama: _namaCtrl.text.trim(),
      nim: _nimCtrl.text.trim(),
      jurusan: _jurusanCtrl.text.trim(),
      noHp: _noHpCtrl.text.trim(),
    ));

    _namaCtrl.clear();
    _nimCtrl.clear();
    _jurusanCtrl.clear();
    _noHpCtrl.clear();
    await _load();
    setState(() => _isSaving = false);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Anggota berhasil ditambahkan!'),
        backgroundColor: Color(0xFF1A5276),
      ));
    }
  }

  void _startEdit(Anggota a) {
    setState(() {
      _editingItem = a;
      _editNamaCtrl.text = a.nama;
      _editNimCtrl.text = a.nim;
      _editJurusanCtrl.text = a.jurusan;
      _editNoHpCtrl.text = a.noHp;
    });
  }

  Future<void> _saveEdit() async {
    if (_editingItem == null) return;
    await db.updateAnggota(Anggota(
      id: _editingItem!.id,
      nama: _editNamaCtrl.text.trim(),
      nim: _editNimCtrl.text.trim(),
      jurusan: _editJurusanCtrl.text.trim(),
      noHp: _editNoHpCtrl.text.trim(),
    ));
    setState(() => _editingItem = null);
    await _load();
  }

  Future<void> _delete(Anggota a) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Anggota'),
        content: Text('Hapus anggota "${a.nama}"?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Hapus', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (confirm == true) {
      if (a.id == null) return;
      await db.deleteAnggota(a.id!);
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        backgroundColor: kPrimary,
        foregroundColor: Colors.white,
        title: const Text('Data Anggota',
            style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // ── Form Card ─────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 10,
                    offset: const Offset(0, 3))
              ],
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Icon(Icons.person_add_outlined, color: kPrimary),
                    const SizedBox(width: 8),
                    Text('Tambah Anggota',
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: kPrimary)),
                  ]),
                  const Divider(height: 24),
                  _field(
                      label: 'Nama',
                      ctrl: _namaCtrl,
                      icon: Icons.person_outline,
                      validator: (v) =>
                          v == null || v.isEmpty ? 'Nama wajib diisi' : null),
                  const SizedBox(height: 12),
                  _field(
                      label: 'NIM',
                      ctrl: _nimCtrl,
                      icon: Icons.badge_outlined,
                      keyboardType: TextInputType.number),
                  const SizedBox(height: 12),
                  _field(
                      label: 'Jurusan',
                      ctrl: _jurusanCtrl,
                      icon: Icons.school_outlined),
                  const SizedBox(height: 12),
                  _field(
                      label: 'No. HP',
                      ctrl: _noHpCtrl,
                      icon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : _save,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kPrimary,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      child: _isSaving
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 2))
                          : const Text('Tambah',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15)),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 28),

          // ── Tabel ─────────────────────────────────────────
          Text('Daftar Anggota',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: kPrimary)),
          const SizedBox(height: 4),
          Text('Total: ${_list.length} anggota',
              style: TextStyle(fontSize: 13, color: Colors.grey[600])),
          const SizedBox(height: 12),

          if (_list.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(30),
                child: Text('Belum ada anggota terdaftar',
                    style: TextStyle(color: Colors.grey[500])),
              ),
            )
          else
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 2))
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    headingRowColor: WidgetStateProperty.all(kPrimary),
                    headingTextStyle: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 13),
                    columnSpacing: 16,
                    columns: const [
                      DataColumn(label: Text('No')),
                      DataColumn(label: Text('Nama')),
                      DataColumn(label: Text('NIM')),
                      DataColumn(label: Text('Jurusan')),
                      DataColumn(label: Text('No. HP')),
                      DataColumn(label: Text('Aksi')),
                    ],
                    rows: _list.asMap().entries.map((entry) {
                      final i = entry.key;
                      final a = entry.value;
                      final isEditing = _editingItem?.id == a.id;
                      return DataRow(
                        color: WidgetStateProperty.resolveWith<Color?>(
                          (s) => i.isOdd
                              ? const Color(0xFFF0F4F8)
                              : Colors.white,
                        ),
                        cells: isEditing
                            ? [
                                DataCell(Text('${i + 1}',
                                    style: TextStyle(
                                        color: kAccent,
                                        fontWeight: FontWeight.bold))),
                                DataCell(_inlineField(_editNamaCtrl, 90)),
                                DataCell(_inlineField(_editNimCtrl, 80)),
                                DataCell(_inlineField(_editJurusanCtrl, 90)),
                                DataCell(_inlineField(_editNoHpCtrl, 90)),
                                DataCell(Row(children: [
                                  IconButton(
                                      icon: const Icon(Icons.check,
                                          color: Colors.green, size: 20),
                                      onPressed: _saveEdit),
                                  IconButton(
                                      icon: const Icon(Icons.close,
                                          color: Colors.grey, size: 20),
                                      onPressed: () =>
                                          setState(() => _editingItem = null)),
                                ])),
                              ]
                            : [
                                DataCell(Text('${i + 1}',
                                    style: TextStyle(
                                        color: kAccent,
                                        fontWeight: FontWeight.bold))),
                                DataCell(SizedBox(
                                    width: 90,
                                    child: Text(a.nama,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w500)))),
                                DataCell(SizedBox(
                                    width: 80,
                                    child: Text(
                                        a.nim.isNotEmpty ? a.nim : '-',
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                            color: Colors.grey[700])))),
                                DataCell(SizedBox(
                                    width: 90,
                                    child: Text(
                                        a.jurusan.isNotEmpty ? a.jurusan : '-',
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                            color: Colors.grey[700])))),
                                DataCell(SizedBox(
                                    width: 90,
                                    child: Text(
                                        a.noHp.isNotEmpty ? a.noHp : '-',
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                            color: Colors.grey[700])))),
                                DataCell(Row(children: [
                                  IconButton(
                                      icon: Icon(Icons.edit_outlined,
                                          color: kAccent, size: 18),
                                      onPressed: () => _startEdit(a)),
                                  IconButton(
                                      icon: const Icon(Icons.delete_outline,
                                          color: Colors.redAccent, size: 18),
                                      onPressed: () => _delete(a)),
                                ])),
                              ],
                      );
                    }).toList(),
                  ),
                ),
              ),
            ),
            // ── Total Record ────────────────────────────
            if (_list.isNotEmpty)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(top: 0),
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0F4F8),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(12),
                    bottomRight: Radius.circular(12),
                  ),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 8,
                        offset: const Offset(0, 2))
                  ],
                ),
                child: Text(
                  'Total Record: ${_list.length}',
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: kPrimary),
                ),
              ),
          const SizedBox(height: 30),
        ]),
      ),
    );
  }

  Widget _field({
    required String label,
    required TextEditingController ctrl,
    required IconData icon,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: ctrl,
      maxLines: maxLines,
      validator: validator,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: kAccent),
        filled: true,
        fillColor: const Color(0xFFF8FAFD),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.grey[300]!)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.grey[300]!)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: kPrimary, width: 2)),
        labelStyle: TextStyle(color: kAccent),
      ),
    );
  }

  Widget _inlineField(TextEditingController ctrl, double width) {
    return SizedBox(
      width: width,
      child: TextField(
        controller: ctrl,
        style: const TextStyle(fontSize: 13),
        decoration: InputDecoration(
          isDense: true,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(6),
              borderSide: BorderSide(color: kAccent)),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(6),
              borderSide: BorderSide(color: kPrimary, width: 2)),
        ),
      ),
    );
  }
}
