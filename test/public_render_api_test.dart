@TestOn('chrome')
library;

import 'package:chronosgl/chronosgl.dart';
import 'package:test/test.dart';
import 'package:vector_math/vector_math.dart' as vm;
import 'package:web/web.dart' as web;

void main() {
  test('The public library renders a camera scene with typed uniforms and diagnostics', () {
    final canvas = web.HTMLCanvasElement()
      ..width = 8
      ..height = 8;
    final context = ChronosGL.fromCanvas(canvas, antialiasing: false);
    addTearDown(() {
      (context.getExtension('WEBGL_lose_context') as web.WEBGL_lose_context?)
          ?.loseContext();
    });
    final vertex =
        ShaderObject.create(name: 'public-vertex', stage: ShaderStage.vertex)
          ..addAttributeVars([aPosition])
          ..addUniformVars([uPerspectiveViewMatrix, uModelMatrix])
          ..setBodyWithMain([
            'gl_Position = $uPerspectiveViewMatrix * $uModelMatrix * vec4($aPosition, 1.0);',
          ]);
    final fragment = ShaderObject.fragment('public-fragment')
      ..addUniformVars([uColor])
      ..setBodyWithMain(['$oFragColor = vec4($uColor, 1.0);']);
    final program = RenderProgram.create(
      name: 'public-program',
      context: context,
      vertexShader: vertex,
      fragmentShader: fragment,
    );
    addTearDown(program.dispose);
    final mesh = uploadGeometry('cube', program, cubeGeometry());
    addTearDown(mesh.dispose);
    final material = Material('red')
      ..set(UniformKeys.color, vm.Vector3(1, 0, 0));
    final view = PerspectiveCamera(near: 0.1, far: 20)..setPosition(0, 0, 5);
    final batch = RenderBatch.named(
      name: 'objects',
      program: program,
      uniforms: [CameraUniforms(view)],
    )..add(MeshNode('cube', mesh, material));
    final pass = RenderPass.named(name: 'main', context: context)
      ..viewPortW = 8
      ..viewPortH = 8
      ..add(batch);
    pass.draw();
    expect(pass.framebuffer.extractByteData(null, 4, 4, 1, 1), [
      255,
      0,
      0,
      255,
    ]);
    expect(context.getError(), glNoError);

    final root = web.HTMLDivElement();
    final panel = FpsPanel.attach(root: root);
    panel.updateFrameCount(1000);
    expect(root.childElementCount, 1);
    panel.dispose();
    expect(root.childElementCount, 0);
    mesh.dispose();
    expect(() => pass.draw(), throwsStateError);
  });

  test(
    'Typed browser entrypoints share event targets and dispose cleanly',
    () async {
      final canvas = web.HTMLCanvasElement()
        ..width = 8
        ..height = 8
        ..style.width = '8px'
        ..style.height = '8px';
      web.document.body!.appendChild(canvas);
      addTearDown(() => canvas.remove());
      final context = ChronosGL.fromCanvas(canvas, antialiasing: false);
      addTearDown(() {
        (context.getExtension('WEBGL_lose_context') as web.WEBGL_lose_context?)
            ?.loseContext();
      });
      final keyboard = Keyboard.forTarget(canvas);
      final mouse = Mouse.forTarget(canvas);
      addTearDown(keyboard.dispose);
      addTearDown(mouse.dispose);
      canvas.dispatchEvent(
        web.KeyboardEvent(
          'keydown',
          web.KeyboardEventInit(which: Keyboard.left, keyCode: Keyboard.left),
        ),
      );
      canvas.dispatchEvent(web.MouseEvent('mousedown'));
      expect(keyboard.currentlyPressedKey(Keyboard.left), isTrue);
      expect(mouse.currentlyPressedButton(Mouse.left), isTrue);
      final view = PerspectiveCamera(near: 0.1, far: 20);
      final controls = OrbitControls.forCamera(
        camera: view,
        eventTarget: canvas,
        radius: 5,
      );
      addTearDown(controls.dispose);
      controls.update(0);
      expect(view.worldPosition.length, closeTo(5, 0.00001));
      final viewport = CanvasViewport.forCanvas(
        cgl: context,
        canvas: canvas,
        camera: view,
        pixelRatio: 1,
      );
      addTearDown(viewport.dispose);
      expect(viewport.pixelRatio, 1);
      expect(
        () => OrbitControls.forCamera(
          camera: view,
          eventTarget: canvas,
          radius: 0,
        ),
        throwsArgumentError,
      );
      await keyboard.dispose();
      await mouse.dispose();
      canvas.dispatchEvent(web.KeyboardEvent('keydown'));
      canvas.dispatchEvent(web.MouseEvent('mousedown'));
      expect(keyboard.currentlyPressedKey(Keyboard.left), isFalse);
      expect(mouse.currentlyPressedButton(Mouse.left), isFalse);
    },
  );
}
