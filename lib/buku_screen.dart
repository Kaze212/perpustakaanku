import 'package:flutter/material.dart';
import 'app_database.dart';
import '../main.dart';

class BukuScreen extends StatefulWidget {
  const BukuScreen({super.key});

  @override
  State<BukuScreen> createState() => _BukuScreenState();
}

class _BukuScreenState extends State<BukuScreen> {
  final _formKey = GlobalKey<FormState>();
  final _judulCtrl = TextEditingController();
  final _pengarangCtrl = TextEditingController();
  final _tahunCtrl = TextEditingController();
  final _genreCtrl = TextEditingController();

  List<Buku> _list = [];
  bool _isSaving = false;
  Buku? _editingItem;
  final _editJudulCtrl = TextEditingController();
  final _editPengarangCtrl = TextEditingController();
  final _editTahunCtrl = TextEditingController();
  final _editGenreCtrl = TextEditingController();

  static const Color kPrimary = Color(0xFF1A5276);
  static const Color kAccent = Color(0xFF2E86C1);

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _judulCtrl.dispose();
    _pengarangCtrl.dispose();
    _tahunCtrl.dispose();
    _genreCtrl.dispose();
    _editJudulCtrl.dispose();
    _editPengarangCtrl.dispose();
    _editTahunCtrl.dispose();
    _editGenreCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final list = await db.getAllBuku();
    setState(() => _list = list);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    await db.insertBuku(Buku(
      judul: _judulCtrl.text.trim(),
      pengarang: _pengarangCtrl.text.trim(),
      tahun: _tahunCtrl.text.trim(),
      genre: _genreCtrl.text.trim(),
    ));

    _judulCtrl.clear();
    _pengarangCtrl.clear();
    _tahunCtrl.clear();
    _genreCtrl.clear();
    setState(() => _isSaving = false);
    await _load();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Buku berhasil ditambahkan!'),
        backgroundColor: Color(0xFF1A5276),
      ));
    }
  }

  void _startEdit(Buku b) {
    setState(() {
      _editingItem = b;
      _editJudulCtrl.text = b.judul;
      _editPengarangCtrl.text = b.pengarang;
      _editTahunCtrl.text = b.tahun;
      _editGenreCtrl.text = b.genre;
    });
  }

  Future<void> _saveEdit() async {
    if (_editingItem == null) return;
    await db.updateBuku(Buku(
      id: _editingItem!.id,
      judul: _editJudulCtrl.text.trim(),
      pengarang: _editPengarangCtrl.text.trim(),
      tahun: _editTahunCtrl.text.trim(),
      genre: _editGenreCtrl.text.trim(),
    ));
    setState(() => _editingItem = null);
    await _load();
  }

  Future<void> _delete(Buku b) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Buku'),
        content: Text('Hapus buku "${b.judul}"?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child:
                  const Text('Hapus', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (confirm == true) {
      if (b.id == null) return;
      await db.deleteBuku(b.id!);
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
        title: const Text('Data Buku',
            style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // ── Form Card ──────────────────────────────────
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
                    Icon(Icons.library_add_outlined, color: kPrimary),
                    const SizedBox(width: 8),
                    Text('Tambah Buku',
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: kPrimary)),
                  ]),
                  const Divider(height: 24),
                  _field(
                      label: 'Judul Buku',
                      ctrl: _judulCtrl,
                      icon: Icons.book_outlined,
                      validator: (v) => v == null || v.isEmpty
                          ? 'Judul wajib diisi'
                          : null),
                  const SizedBox(height: 12),
                  _field(
                      label: 'Pengarang',
                      ctrl: _pengarangCtrl,
                      icon: Icons.person_outline),
                  const SizedBox(height: 12),
                  _field(
                      label: 'Tahun Terbit',
                      ctrl: _tahunCtrl,
                      icon: Icons.calendar_today_outlined,
                      keyboardType: TextInputType.number),
                  const SizedBox(height: 12),
                  _field(
                      label: 'Genre',
                      ctrl: _genreCtrl,
                      icon: Icons.label_outline),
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

          // ── Tabel ──────────────────────────────────────
          Text('Daftar Buku',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: kPrimary)),
          const SizedBox(height: 12),

          if (_list.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(30),
                child: Text('Belum ada data buku',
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
                child: Column(
                  children: [
                    SingleChildScrollView(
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
                          DataColumn(label: Text('Judul')),
                          DataColumn(label: Text('Pengarang')),
                          DataColumn(label: Text('Tahun')),
                          DataColumn(label: Text('Genre')),
                          DataColumn(label: Text('Aksi')),
                        ],
                        rows: _list.asMap().entries.map((entry) {
                          final i = entry.key;
                          final b = entry.value;
                          final isEditing = _editingItem?.id == b.id;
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
                                    DataCell(
                                        _inlineField(_editJudulCtrl, 100)),
                                    DataCell(_inlineField(
                                        _editPengarangCtrl, 100)),
                                    DataCell(
                                        _inlineField(_editTahunCtrl, 60)),
                                    DataCell(
                                        _inlineField(_editGenreCtrl, 80)),
                                    DataCell(Row(children: [
                                      IconButton(
                                          icon: const Icon(Icons.check,
                                              color: Colors.green, size: 20),
                                          onPressed: _saveEdit),
                                      IconButton(
                                          icon: const Icon(Icons.close,
                                              color: Colors.grey, size: 20),
                                          onPressed: () => setState(
                                              () => _editingItem = null)),
                                    ])),
                                  ]
                                : [
                                    DataCell(Text('${i + 1}',
                                        style: TextStyle(
                                            color: kAccent,
                                            fontWeight: FontWeight.bold))),
                                    DataCell(SizedBox(
                                        width: 100,
                                        child: Text(b.judul,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                                fontWeight:
                                                    FontWeight.w500)))),
                                    DataCell(SizedBox(
                                        width: 100,
                                        child: Text(
                                            b.pengarang.isNotEmpty
                                                ? b.pengarang
                                                : '-',
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                                color: Colors.grey[700])))),
                                    DataCell(SizedBox(
                                        width: 60,
                                        child: Text(
                                            b.tahun.isNotEmpty
                                                ? b.tahun
                                                : '-',
                                            style: TextStyle(
                                                color: Colors.grey[700])))),
                                    DataCell(SizedBox(
                                        width: 80,
                                        child: Text(
                                            b.genre.isNotEmpty
                                                ? b.genre
                                                : '-',
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                                color: Colors.grey[700])))),
                                    DataCell(Row(children: [
                                      IconButton(
                                          icon: Icon(Icons.edit_outlined,
                                              color: kAccent, size: 18),
                                          onPressed: () => _startEdit(b)),
                                      IconButton(
                                          icon: const Icon(
                                              Icons.delete_outline,
                                              color: Colors.redAccent,
                                              size: 18),
                                          onPressed: () => _delete(b)),
                                    ])),
                                  ],
                          );
                        }).toList(),
                      ),
                    ),
                    // ── Total Record ──────────────────────
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                      decoration: const BoxDecoration(
                        color: Color(0xFFF0F4F8),
                        borderRadius: BorderRadius.only(
                          bottomLeft: Radius.circular(12),
                          bottomRight: Radius.circular(12),
                        ),
                      ),
                      child: Text(
                        'Total Record: ${_list.length}',
                        style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: kPrimary),
                      ),
                    ),
                  ],
                ),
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
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: ctrl,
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
