import React, { useEffect, useRef, useState } from "react";
import * as THREE from "three";
import { OrbitControls } from "three/examples/jsm/controls/OrbitControls.js";
import { Box, RotateCcw } from "lucide-react";

export default function Scene3DViewer({ scene3d }) {
  const mountRef = useRef(null);
  const controlsRef = useRef(null);
  const cameraRef = useRef(null);
  const [viewPreset, setViewPreset] = useState("iso");

  const entities = scene3d?.entities || [];
  const trajectory = scene3d?.motion_trajectory || [];

  const applyCameraPreset = (preset) => {
    setViewPreset(preset);
    const cam = cameraRef.current;
    const ctrl = controlsRef.current;
    if (!cam || !ctrl) return;
    if (preset === "top") {
      cam.position.set(0, 12, 0.01);
    } else if (preset === "front") {
      cam.position.set(0, 3.2, 10.5);
    } else {
      cam.position.set(7.5, 6.2, 8.5);
    }
    ctrl.target.set(0, 0.6, 0);
    ctrl.update();
  };

  useEffect(() => {
    const container = mountRef.current;
    if (!container) return;

    const width = container.clientWidth || 640;
    const height = 380;

    const scene = new THREE.Scene();
    scene.background = new THREE.Color(0x070b14);
    scene.fog = new THREE.FogExp2(0x070b14, 0.035);

    const camera = new THREE.PerspectiveCamera(50, width / height, 0.1, 100);
    camera.position.set(7.5, 6.2, 8.5);
    cameraRef.current = camera;

    const renderer = new THREE.WebGLRenderer({ antialias: true });
    renderer.setSize(width, height);
    renderer.setPixelRatio(Math.min(window.devicePixelRatio, 2));
    container.innerHTML = "";
    container.appendChild(renderer.domElement);

    const controls = new OrbitControls(camera, renderer.domElement);
    controls.enableDamping = true;
    controls.dampingFactor = 0.07;
    controls.target.set(0, 0.6, 0);
    controlsRef.current = controls;

    // Lighting
    const ambient = new THREE.AmbientLight(0x94a3b8, 0.85);
    scene.add(ambient);
    const dirLight = new THREE.DirectionalLight(0xe2e8f0, 1.15);
    dirLight.position.set(6, 10, 6);
    scene.add(dirLight);

    // Forensic floor grid
    const grid = new THREE.GridHelper(14, 14, 0x3b82f6, 0x1e293b);
    scene.add(grid);

    // Room floor plane
    const floorGeo = new THREE.PlaneGeometry(12, 10);
    const floorMat = new THREE.MeshStandardMaterial({
      color: 0x0f172a,
      roughness: 0.9,
      metalness: 0.1,
      transparent: true,
      opacity: 0.75,
    });
    const floor = new THREE.Mesh(floorGeo, floorMat);
    floor.rotation.x = -Math.PI / 2;
    floor.position.y = -0.01;
    scene.add(floor);

    // Surveillance camera origin frustum marker
    const camMarker = new THREE.Mesh(
      new THREE.ConeGeometry(0.35, 0.7, 4),
      new THREE.MeshStandardMaterial({ color: 0x38bdf8, wireframe: true })
    );
    camMarker.position.set(0, 2.8, 5.2);
    camMarker.rotation.x = Math.PI / 2.4;
    scene.add(camMarker);

    const pulsingMeshes = [];

    // Render detected 3D entities
    entities.forEach((ent) => {
      const [x, y, z] = ent.position || [0, 0.5, 0];
      const [dx, dy, dz] = ent.dimensions || [0.5, 1.0, 0.5];
      const cat = ent.category || "Object";

      if (cat === "Human") {
        const group = new THREE.Group();
        const body = new THREE.Mesh(
          new THREE.CylinderGeometry(0.24, 0.28, Math.max(0.9, dy - 0.35), 14),
          new THREE.MeshStandardMaterial({ color: 0x38bdf8, roughness: 0.4 })
        );
        body.position.y = (dy - 0.35) / 2;
        const head = new THREE.Mesh(
          new THREE.SphereGeometry(0.18, 14, 14),
          new THREE.MeshStandardMaterial({ color: 0xbae6fd, roughness: 0.3 })
        );
        head.position.y = dy - 0.18;
        group.add(body);
        group.add(head);
        group.position.set(x, 0, z);
        scene.add(group);
      } else if (cat === "Weapon") {
        const weaponMesh = new THREE.Mesh(
          new THREE.BoxGeometry(Math.max(0.35, dx), Math.max(0.2, dy), Math.max(0.35, dz)),
          new THREE.MeshStandardMaterial({ color: 0xef4444, emissive: 0x7f1d1d, roughness: 0.3 })
        );
        weaponMesh.position.set(x, y, z);
        scene.add(weaponMesh);

        const ring = new THREE.Mesh(
          new THREE.RingGeometry(0.45, 0.58, 24),
          new THREE.MeshBasicMaterial({ color: 0xef4444, side: THREE.DoubleSide })
        );
        ring.rotation.x = -Math.PI / 2;
        ring.position.set(x, 0.03, z);
        scene.add(ring);
        pulsingMeshes.push(ring);
      } else {
        const objMesh = new THREE.Mesh(
          new THREE.BoxGeometry(dx, dy, dz),
          new THREE.MeshStandardMaterial({
            color: cat === "Vehicle" ? 0xf59e0b : 0x10b981,
            roughness: 0.6,
          })
        );
        objMesh.position.set(x, y, z);
        scene.add(objMesh);
      }
    });

    // Render video motion trajectory path
    if (trajectory.length >= 2) {
      const pts = trajectory.map((p) => new THREE.Vector3(p[0], p[1] || 0.15, p[2]));
      const lineGeo = new THREE.BufferGeometry().setFromPoints(pts);
      const lineMat = new THREE.LineBasicMaterial({ color: 0x06b6d4 });
      const line = new THREE.Line(lineGeo, lineMat);
      scene.add(line);
    }

    let animId = 0;
    const clock = new THREE.Clock();
    const animate = () => {
      animId = requestAnimationFrame(animate);
      const t = clock.getElapsedTime();
      pulsingMeshes.forEach((m) => {
        const s = 1 + 0.18 * Math.sin(t * 4.0);
        m.scale.set(s, s, 1);
      });
      controls.update();
      renderer.render(scene, camera);
    };
    animate();

    const handleResize = () => {
      if (!container) return;
      const w = container.clientWidth || 640;
      camera.aspect = w / height;
      camera.updateProjectionMatrix();
      renderer.setSize(w, height);
    };
    window.addEventListener("resize", handleResize);

    return () => {
      window.removeEventListener("resize", handleResize);
      cancelAnimationFrame(animId);
      controls.dispose();
      renderer.dispose();
    };
  }, [scene3d]);

  if (!scene3d) {
    return (
      <div className="card muted">
        Run multimodal forensic reconstruction to generate the Three.js 3D scene layout.
      </div>
    );
  }

  return (
    <div style={{ display: "flex", flexDirection: "column", gap: "0.75rem" }}>
      <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center", flexWrap: "wrap", gap: "0.5rem" }}>
        <div style={{ fontWeight: 600, display: "flex", alignItems: "center", gap: "0.45rem" }}>
          <Box size={16} color="#38bdf8" /> 3D Crime Scene Reconstruction ({scene3d.scene_environment})
        </div>
        <div className="tabs">
          <button className={`tab-btn ${viewPreset === "iso" ? "active" : ""}`} onClick={() => applyCameraPreset("iso")}>
            Isometric
          </button>
          <button className={`tab-btn ${viewPreset === "top" ? "active" : ""}`} onClick={() => applyCameraPreset("top")}>
            Top-Down
          </button>
          <button className={`tab-btn ${viewPreset === "front" ? "active" : ""}`} onClick={() => applyCameraPreset("front")}>
            Camera View
          </button>
          <button className="btn" onClick={() => applyCameraPreset("iso")} title="Reset camera">
            <RotateCcw size={13} />
          </button>
        </div>
      </div>

      <div
        ref={mountRef}
        style={{
          width: "100%",
          height: "380px",
          borderRadius: "10px",
          overflow: "hidden",
          border: "1px solid var(--border)",
        }}
      />

      <div className="card" style={{ display: "flex", flexWrap: "wrap", gap: "0.85rem", fontSize: "0.78rem" }}>
        <span><strong style={{ color: "#38bdf8" }}>●</strong> Human Subject</span>
        <span><strong style={{ color: "#ef4444" }}>●</strong> Weapon Indicator</span>
        <span><strong style={{ color: "#10b981" }}>●</strong> Evidence Object</span>
        <span><strong style={{ color: "#f59e0b" }}>●</strong> Vehicle</span>
        <span><strong style={{ color: "#06b6d4" }}>―</strong> Video Motion Trajectory ({trajectory.length} pts)</span>
        <span className="muted">Drag to orbit · Scroll to zoom</span>
      </div>

      {entities.length > 0 && (
        <div className="card">
          <div style={{ fontWeight: 600, fontSize: "0.84rem", marginBottom: "0.45rem" }}>
            Spatial Entity Coordinates ({entities.length})
          </div>
          <div style={{ display: "grid", gridTemplateColumns: "repeat(auto-fill, minmax(200px, 1fr))", gap: "0.45rem" }}>
            {entities.map((e, i) => (
              <div key={i} style={{ background: "#0f172a", padding: "0.45rem 0.6rem", borderRadius: "6px", fontSize: "0.76rem" }}>
                <strong>{e.label}</strong> ({e.category})
                <div className="muted" style={{ fontFamily: "monospace", fontSize: "0.71rem" }}>
                  XYZ: [{e.position.join(", ")}] · {Math.round(e.confidence * 100)}%
                </div>
              </div>
            ))}
          </div>
        </div>
      )}
    </div>
  );
}
