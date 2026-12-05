import 'dart:io';
import '../../domain/repositories/imagen_repository.dart';
import '../datasources/cloudinary_datasource.dart';

class ImagenRepositoryImpl implements ImagenRepository {
  final CloudinaryDatasource _datasource;

  ImagenRepositoryImpl(this._datasource);

  @override
  Future<String> subirImagenProducto(File archivoImagen) {
    return _datasource.subirImagen(archivoImagen);
  }
}
