// Rysuje pokój 3D. Wymiary są w metrach. Y z planu to Z w 3D.

// Która część modelu zmienia kolor.
const editableMaterial = {
  bed: 'fabricGrey', desk: 'oak', wardrobe: 'carcass', chair: 'oak',
  sofa: 'fabricGrey', table: 'oak', lamp: 'linen', shelf: 'oak',
};

// Materiał: kolor i przezroczystość.
function surface(color, opacity = 1) {
  return new THREE.MeshStandardMaterial({
    color,
    // Widać z obu stron.
    side: THREE.DoubleSide,
    transparent: opacity < 1,
    opacity,
    // Przezroczyste ściany nie zasłaniają mebli.
    depthWrite: opacity === 1,
  });
}

// Dodaj podłogę.
function addFloor(scene, room) {
  const floor = new THREE.Mesh(
    new THREE.PlaneGeometry(room.width, room.depth), surface(0xc9b79e));
  // Połóż ją płasko.
  floor.rotation.x = -Math.PI / 2;
  // Przesuń na środek pokoju.
  floor.position.set(room.width / 2, 0, room.depth / 2);
  scene.add(floor);
}

// Dodaj ścianę.
function addWall(scene, length, height, x, z, angle) {
  const geometry = new THREE.PlaneGeometry(length, height);
  // Prawie przezroczysta, żeby widzieć środek.
  const wall = new THREE.Mesh(geometry, surface(0xf2f0eb, .32));
  // Cienka linia na krawędziach.
  wall.add(new THREE.LineSegments(new THREE.EdgesGeometry(geometry),
    new THREE.LineBasicMaterial({ color: 0xb7c1bc })));
  // Ustaw i obróć ścianę.
  wall.position.set(x, height / 2, z);
  wall.rotation.y = angle;
  scene.add(wall);
}

// Dodaj mebel.
function addFurniture(scene, item, model) {
  const furniture = new THREE.Group();
  // Kopia, bo mogą być dwa takie same meble.
  const mesh = model.clone();
  // Zmierz model.
  const bounds = new THREE.Box3().setFromObject(mesh, true);
  const size = bounds.getSize(new THREE.Vector3());
  const center = bounds.getCenter(new THREE.Vector3());
  // Postaw go na podłodze, na środku.
  mesh.position.sub(new THREE.Vector3(center.x, bounds.min.y, center.z));

  // Przejdź po częściach modelu.
  mesh.traverse(part => {
    if (!part.isMesh) return;
    part.material.side = THREE.DoubleSide;
    // Zmień kolor wybranej części.
    if (part.material.name === editableMaterial[item.kind]) {
      part.material = part.material.clone();
      part.material.color.setHex(item.color & 0xffffff);
      part.material.metalness = item.material === 'Metal' ? .5 : 0;
    }
  });
  furniture.add(mesh);
  // Dopasuj do wymiarów z planu.
  furniture.scale.set(item.width / size.x, item.height / size.y, item.depth / size.z);
  // Obróć i ustaw jak na planie.
  furniture.rotation.y = -item.rotation;
  furniture.position.set(item.x, 0, item.y);
  scene.add(furniture);
}

// Kamera i sterowanie palcem.
function setupCamera(scene, room) {
  // To rysuje obraz.
  const renderer = new THREE.WebGLRenderer({ antialias: true });
  renderer.setPixelRatio(Math.min(window.devicePixelRatio, 2));
  document.body.appendChild(renderer.domElement);
  // Kamera.
  const camera = new THREE.PerspectiveCamera(42, 1, .01, 2000);
  // Obracanie i przybliżanie palcem.
  const controls = new THREE.OrbitControls(camera, renderer.domElement);
  // Patrz na środek pokoju.
  controls.target.set(room.width / 2, room.height / 3, room.depth / 2);
  // Nie wchodź kamerą pod podłogę.
  controls.maxPolarAngle = Math.PI / 2 - .03;
  // Wielkość pokoju. Od niej zależy odległość kamery.
  const radius = Math.hypot(room.width, room.height, room.depth) / 2;
  // Narysuj obraz.
  const draw = () => renderer.render(scene, camera);
  // Dopasuj do ekranu, np. po obrocie telefonu.
  function resize() {
    renderer.setSize(innerWidth, innerHeight);
    camera.aspect = innerWidth / innerHeight;
    camera.updateProjectionMatrix();
    draw();
  }
  resize();
  // Ustaw kamerę z boku i z góry.
  camera.position.set(-.6, 1, .9).setLength(2.6 * radius / Math.min(1, camera.aspect));
  camera.position.add(controls.target);
  controls.update();
  // Rysuj tylko, gdy coś się zmieni.
  controls.addEventListener('change', draw);
  window.addEventListener('resize', resize);
  // Wywołuje to Flutter, gdy ruszasz telefonem.
  window.turnCamera = (yaw, tilt) => {
    // Obrót w bok.
    controls.rotateLeft(yaw);
    // Pochylenie, powoli, żeby nie skakało.
    controls.rotateUp((controls.getPolarAngle() - tilt) * .06);
  };
  draw();
}

// Start: Flutter podaje pokój i modele.
async function showRoom(room, files) {
  try {
    // Pusta scena z jasnym tłem.
    const scene = new THREE.Scene();
    scene.background = new THREE.Color(0xf6f8f6);
    // Miękkie światło z każdej strony.
    scene.add(new THREE.HemisphereLight(0xffffff, 0xd9d3ca, 2));
    // Słońce.
    const sun = new THREE.DirectionalLight(0xffffff, 1.8);
    sun.position.set(4, 8, 3);
    scene.add(sun);

    // Podłoga i cztery ściany.
    const { width, depth, height } = room;
    addFloor(scene, room);
    addWall(scene, width, height, width / 2, 0, 0);
    addWall(scene, width, height, width / 2, depth, 0);
    addWall(scene, depth, height, 0, depth / 2, Math.PI / 2);
    addWall(scene, depth, height, width, depth / 2, Math.PI / 2);

    // Wczytaj modele mebli.
    const loader = new THREE.GLTFLoader();
    const models = new Map();
    for (const [kind, data] of Object.entries(files)) {
      const gltf = await loader.loadAsync('data:model/gltf-binary;base64,' + data);
      models.set(kind, gltf.scene);
    }
    // Wstaw każdy mebel.
    for (const item of room.furniture) addFurniture(scene, item, models.get(item.kind));
    setupCamera(scene, room);
    // Powiedz Flutterowi: gotowe.
    Preview.postMessage('ready');
  } catch (error) {
    // Wyślij błąd do Fluttera.
    Preview.postMessage(String(error));
  }
}
