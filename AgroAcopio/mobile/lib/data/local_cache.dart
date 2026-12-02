import 'dart:convert';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'models.dart';
import 'snapshot.dart';

/// Caché local SQLite: última copia conocida de los datos del productor.
///
/// No sustituye al servidor. Solo se usa para abrir la app sin conexión y
/// mostrar la información con un aviso de que puede estar desactualizada.
class LocalCache {
  Database? _db;

  Future<Database> get _database async {
    if (_db != null) return _db!;
    final ruta = p.join(await getDatabasesPath(), 'agroacopio.db');
    _db = await openDatabase(
      ruta,
      version: 1,
      onCreate: (db, version) async {
        await db.execute(
          'CREATE TABLE ajustes (clave TEXT PRIMARY KEY, valor TEXT NOT NULL)',
        );
        await db.execute(
          'CREATE TABLE productores (id TEXT PRIMARY KEY, codigo TEXT NOT NULL UNIQUE, datos TEXT NOT NULL)',
        );
        await db.execute(
          'CREATE TABLE lotes (id TEXT PRIMARY KEY, productor TEXT NOT NULL, datos TEXT NOT NULL)',
        );
        await db.execute(
          'CREATE TABLE eventos (id TEXT PRIMARY KEY, lote TEXT NOT NULL, productor TEXT NOT NULL, datos TEXT NOT NULL)',
        );
        await db.execute(
          'CREATE TABLE pagos (id TEXT PRIMARY KEY, productor TEXT NOT NULL, datos TEXT NOT NULL)',
        );
        await db.execute(
          'CREATE TABLE productos (id TEXT PRIMARY KEY, datos TEXT NOT NULL)',
        );
        await db.execute(
          'CREATE INDEX idx_lotes_productor ON lotes (productor)',
        );
        await db.execute('CREATE INDEX idx_eventos_lote ON eventos (lote)');
        await db.execute(
          'CREATE INDEX idx_eventos_productor ON eventos (productor)',
        );
        await db.execute(
          'CREATE INDEX idx_pagos_productor ON pagos (productor)',
        );
      },
    );
    return _db!;
  }

  Future<void> init() async {
    await _database;
  }

  Future<void> cerrar() async {
    await _db?.close();
    _db = null;
  }

  Future<String?> _ajuste(String clave) async {
    final db = await _database;
    final filas = await db.query(
      'ajustes',
      columns: ['valor'],
      where: 'clave = ?',
      whereArgs: [clave],
      limit: 1,
    );
    if (filas.isEmpty) return null;
    return filas.first['valor'] as String?;
  }

  Future<void> _guardarAjuste(
    DatabaseExecutor db,
    String clave,
    String valor,
  ) async {
    await db.insert('ajustes', {
      'clave': clave,
      'valor': valor,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<String?> leerSesion() => _ajuste('sesion');

  /// Dirección del servidor configurada por el usuario (o la última que funcionó).
  Future<String?> leerServidor() => _ajuste('servidor');

  Future<void> guardarServidor(String url) async {
    final db = await _database;
    await _guardarAjuste(db, 'servidor', url);
  }

  Future<void> guardarSnapshot(
    SnapshotDatos snapshot, {
    required String codigo,
  }) async {
    final db = await _database;
    await db.transaction((txn) async {
      await txn.delete('productores');
      await txn.delete('lotes');
      await txn.delete('eventos');
      await txn.delete('pagos');
      await txn.delete('productos');

      await txn.insert('productores', {
        'id': snapshot.productor.id,
        'codigo': snapshot.productor.codigo,
        'datos': jsonEncode(snapshot.productor.datos),
      });

      for (final lote in snapshot.lotes) {
        await txn.insert('lotes', {
          'id': lote.id,
          'productor': lote.productor,
          'datos': jsonEncode(lote.datos),
        });
      }

      for (final producto in snapshot.productos) {
        await txn.insert('productos', {
          'id': producto.id,
          'datos': jsonEncode(producto.datos),
        });
      }

      for (final pago in snapshot.pagos) {
        await txn.insert('pagos', {
          'id': pago.id,
          'productor': pago.productor,
          'datos': jsonEncode(pago.datos),
        });
      }

      for (final lista in snapshot.eventos.values) {
        for (final evento in lista) {
          await txn.insert('eventos', {
            'id': evento.id,
            'lote': evento.lote,
            'productor': evento.productor,
            'datos': jsonEncode(evento.datos),
          });
        }
      }

      await _guardarAjuste(txn, 'sesion', codigo);
      await _guardarAjuste(
        txn,
        'ultima_sincronizacion',
        (snapshot.ultimaSincronizacion ?? DateTime.now()).toIso8601String(),
      );
      await _guardarAjuste(
        txn,
        'configuracion',
        jsonEncode(snapshot.configuracion?.datos ?? const <String, dynamic>{}),
      );
    });
  }

  Future<SnapshotDatos?> leerSnapshot() async {
    final codigo = await leerSesion();
    if (codigo == null || codigo.isEmpty) return null;

    final db = await _database;
    final productores = await db.query(
      'productores',
      where: 'codigo = ?',
      whereArgs: [codigo],
      limit: 1,
    );
    if (productores.isEmpty) return null;

    final productor = Productor.fromJson(
      _json(productores.first['datos'] as String?),
    );

    final filasLotes = await db.query(
      'lotes',
      where: 'productor = ?',
      whereArgs: [productor.id],
    );
    final lotes =
        filasLotes
            .map((fila) => Lote.fromJson(_json(fila['datos'] as String?)))
            .toList()
          ..sort((a, b) => b.created.compareTo(a.created));

    final filasPagos = await db.query(
      'pagos',
      where: 'productor = ?',
      whereArgs: [productor.id],
    );
    final pagos =
        filasPagos
            .map((fila) => Pago.fromJson(_json(fila['datos'] as String?)))
            .toList()
          ..sort((a, b) => b.fecha.compareTo(a.fecha));

    final filasProductos = await db.query('productos');
    final productos =
        filasProductos
            .map((fila) => Producto.fromJson(_json(fila['datos'] as String?)))
            .toList()
          ..sort((a, b) => a.nombre.compareTo(b.nombre));

    final filasEventos = await db.query(
      'eventos',
      where: 'productor = ?',
      whereArgs: [productor.id],
    );
    final eventos = <String, List<Evento>>{};
    for (final fila in filasEventos) {
      final evento = Evento.fromJson(_json(fila['datos'] as String?));
      eventos.putIfAbsent(evento.lote, () => []).add(evento);
    }
    for (final lista in eventos.values) {
      lista.sort((a, b) => a.fecha.compareTo(b.fecha));
    }

    final configuracionJson = _json(await _ajuste('configuracion'));
    final ultima = DateTime.tryParse(
      await _ajuste('ultima_sincronizacion') ?? '',
    );

    return SnapshotDatos(
      productor: productor,
      lotes: lotes,
      pagos: pagos,
      productos: productos,
      configuracion: configuracionJson.isEmpty
          ? null
          : Configuracion.fromJson(configuracionJson),
      eventos: eventos,
      ultimaSincronizacion: ultima,
    );
  }

  /// Guarda un lote recién creado o actualizado antes de la próxima
  /// sincronización completa (por si se pierde la conexión justo después).
  Future<void> guardarLote(Lote lote) async {
    final db = await _database;
    await db.insert('lotes', {
      'id': lote.id,
      'productor': lote.productor,
      'datos': jsonEncode(lote.datos),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> guardarEventos(String loteId, List<Evento> eventos) async {
    final db = await _database;
    await db.transaction((txn) async {
      await txn.delete('eventos', where: 'lote = ?', whereArgs: [loteId]);
      for (final evento in eventos) {
        await txn.insert('eventos', {
          'id': evento.id,
          'lote': evento.lote,
          'productor': evento.productor,
          'datos': jsonEncode(evento.datos),
        });
      }
    });
  }

  Future<void> limpiarTodo() async {
    final servidor = await leerServidor();
    final db = await _database;
    await db.transaction((txn) async {
      for (final tabla in [
        'ajustes',
        'productores',
        'lotes',
        'eventos',
        'pagos',
        'productos',
      ]) {
        await txn.delete(tabla);
      }
      // La dirección del servidor no es dato del productor: se conserva.
      if (servidor != null && servidor.isNotEmpty) {
        await _guardarAjuste(txn, 'servidor', servidor);
      }
    });
  }

  Map<String, dynamic> _json(String? texto) {
    if (texto == null || texto.isEmpty) return <String, dynamic>{};
    final decodificado = jsonDecode(texto);
    if (decodificado is Map) return Map<String, dynamic>.from(decodificado);
    return <String, dynamic>{};
  }
}
