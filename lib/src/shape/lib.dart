library;

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:vector_math/vector_math.dart' as vm;

/// # Layer: Shape (uses Core Layer)
/// contains helpers for creating **GeometryBuilder**
/// objects for basic shapes like cubes and cylinders.
/// Higher layers contain wrappers that generate the corresponding
/// MeshData objects from them.

import '../core/geometry_builder.dart';
import '../core/shader_object.dart';

part 'cube.dart';
part 'cylinder.dart';
part 'icosahedron.dart';
part 'plane.dart';
part 'torusknot.dart';
part 'tube.dart';
