import React, { Suspense, lazy, useEffect, useState } from "react";
import { Routes, Route, NavLink, Link, useNavigate } from "react-router-dom";
import { Shield, FileDown, Activity, Clock, Eye, Film, Volume2, Box, Mail, ShieldCheck, LogOut } from "lucide-react";
import { api } from "./api";
import EvidenceUploadPanel from "./components/EvidenceUploadPanel";
import AnalysisOverview from "./components/AnalysisOverview";
import TimelinePanel from "./components/TimelinePanel";
import VisualAudioPanel from "./components/VisualAudioPanel";
import ForensicChatPanel from "./components/ForensicChatPanel";
import SeoHead from "./components/SeoHead";
import Breadcrumbs from "./components/Breadcrumbs";
import PrivacyPolicyPage from "./components/PrivacyPolicyPage";
import ContactPage from "./components/ContactPage";
import NotFoundPage from "./components/NotFoundPage";
import AuthPanel from "./components/AuthPanel";

const Scene3DViewer = lazy(() => import("./components/Scene3DViewer"));

const WORKSPACE_ROUTES = [
  {
    path: "/overview",
    index: true,
    label: "Intelligence Overview",
    h1: "Multimodal Forensic Intelligence Overview",
    title: "Intelligence Overview — CrimeVision AI",
    description: "View multimodal crime classification probabilities, cross-modal consistency audits, and AI scenario reconstruction hypotheses.",
    icon: Activity,
  },
  {
    path: "/timeline",
    label: "Unified Timeline",
    h1: "Unified Chronological Forensic Timeline",
    title: "Unified Chronological Timeline — CrimeVision AI",
    description: "Inspect second-by-second synchronized forensic timelines fusing visual detections, video actions, and witness audio timestamps.",
    icon: Clock,
  },
  {
    path: "/images",
    label: "Image Forensics",
    h1: "Image Forensics & Scene Detection",
    title: "Image Forensics & Object Detection — CrimeVision AI",
    description: "Detect people, weapons, and scene context from crime scene imagery with annotated bounding boxes and scenario hypotheses.",
    icon: Eye,
  },
  {
    path: "/video",
    label: "Video Events",
    h1: "Video Event & Action Timeline",
    title: "Video Event & Action Analysis — CrimeVision AI",
    description: "Analyze CCTV footage second-by-second with motion intensity tracking, action labeling, and automated crime classification.",
    icon: Film,
  },
  {
    path: "/audio",
    label: "Audio & Witness",
    h1: "Audio Forensics & Witness Statements",
    title: "Multilingual Audio & Witness Forensics — CrimeVision AI",
    description: "Transcribe and translate witness audio across English, Hindi, Telugu, and French with Who/Where/When intelligence extraction.",
    icon: Volume2,
  },
  {
    path: "/scene3d",
    label: "3D Reconstruction",
    h1: "Interactive 3D Crime Scene Reconstruction",
    title: "3D Crime Scene Reconstruction — CrimeVision AI",
    description: "Explore interactive Three.js 3D spatial layouts of detected subjects, weapon indicators, and suspect motion trajectories.",
    icon: Box,
  },
];

function WorkspaceShell({
  cases,
  activeCaseId,
  bundle,
  busy,
  chatBusy,
  onSelectCase,
  onCreateCase,
  onDeleteCase,
  onCreateDemo,
  onUploadFiles,
  onRunAnalysis,
  onSendChat,
  onClearChat,
  routeMeta,
  children,
}) {
  const isHome = routeMeta.path === "/overview" && window.location.pathname === "/";
  const crumbs = isHome
    ? [{ label: "Home", to: "/" }]
    : [
        { label: "Home", to: "/" },
        { label: routeMeta.label, to: routeMeta.path },
      ];

  return (
    <main className="layout-grid">
      <SeoHead
        title={isHome ? "CrimeVision AI — Multimodal Forensic Analysis Platform" : routeMeta.title}
        description={routeMeta.description}
        path={isHome ? "/" : routeMeta.path}
        breadcrumbs={crumbs}
      />

      <EvidenceUploadPanel
        cases={cases}
        activeCaseId={activeCaseId}
        evidenceList={bundle?.evidence || []}
        busy={busy}
        onSelectCase={onSelectCase}
        onCreateCase={onCreateCase}
        onDeleteCase={onDeleteCase}
        onCreateDemo={onCreateDemo}
        onUploadFiles={onUploadFiles}
        onRunAnalysis={onRunAnalysis}
      />

      <section className="panel">
        <Breadcrumbs items={crumbs} />
        <h1 className="page-h1">{routeMeta.h1}</h1>

        <div className="panel-header">
          <nav aria-label="Analysis Views" className="tabs">
            {WORKSPACE_ROUTES.map((r) => {
              const Icon = r.icon;
              return (
                <NavLink
                  key={r.path}
                  to={r.path}
                  className={({ isActive }) => `tab-btn ${isActive ? "active" : ""}`}
                >
                  <Icon size={14} /> {r.label}
                </NavLink>
              );
            })}
          </nav>
        </div>

        {children}
      </section>

      <ForensicChatPanel
        caseId={activeCaseId}
        history={bundle?.chat_history || []}
        busy={chatBusy}
        onSendMessage={onSendChat}
        onClearChat={onClearChat}
      />
    </main>
  );
}

export default function App() {
  const [authUser, setAuthUser] = useState(null);
  const [authChecked, setAuthChecked] = useState(false);
  const [cases, setCases] = useState([]);
  const [activeCaseId, setActiveCaseId] = useState(null);
  const [bundle, setBundle] = useState(null);
  const [busy, setBusy] = useState(false);
  const [chatBusy, setChatBusy] = useState(false);
  const [error, setError] = useState("");
  const navigate = useNavigate();

  const refreshCases = async (selectId = null) => {
    try {
      const data = await api.listCases();
      setCases(data.cases || []);
      const target = selectId || activeCaseId || data.cases?.[0]?.case_id || null;
      if (target) {
        setActiveCaseId(target);
        const b = await api.getResults(target);
        setBundle(b);
      } else {
        setBundle(null);
      }
    } catch (err) {
      if (err.status !== 401) {
        setError(err.message);
      }
    }
  };

  useEffect(() => {
    api.me()
      .then((res) => {
        setAuthUser(res.user);
        setAuthChecked(true);
        refreshCases();
      })
      .catch(() => {
        setAuthUser(null);
        setAuthChecked(true);
      });
  }, []);

  const handleAuthenticated = (user) => {
    setAuthUser(user);
    setError("");
    refreshCases();
  };

  const handleLogout = async () => {
    await api.logout().catch(() => {});
    setAuthUser(null);
    setCases([]);
    setActiveCaseId(null);
    setBundle(null);
  };

  const handleSelectCase = async (caseId) => {
    setError("");
    setActiveCaseId(caseId);
    try {
      const b = await api.getResults(caseId);
      setBundle(b);
    } catch (err) {
      setError(err.message);
    }
  };

  const handleCreateCase = async (title, description) => {
    setBusy(true);
    setError("");
    try {
      const res = await api.createCase(title, description);
      await refreshCases(res.case.case_id);
    } catch (err) {
      setError(err.message);
    } finally {
      setBusy(false);
    }
  };

  const handleDeleteCase = async (caseId) => {
    setBusy(true);
    setError("");
    try {
      await api.deleteCase(caseId);
      const nextId = activeCaseId === caseId ? null : activeCaseId;
      setActiveCaseId(nextId);
      await refreshCases(nextId);
    } catch (err) {
      setError(err.message);
    } finally {
      setBusy(false);
    }
  };

  const handleCreateDemo = async () => {
    setBusy(true);
    setError("");
    try {
      const res = await api.createDemoCase();
      const cid = res.case.case_id;
      const processed = await api.processCase(cid, "", true);
      setActiveCaseId(cid);
      setBundle(processed.bundle);
      const list = await api.listCases();
      setCases(list.cases || []);
      navigate("/overview");
    } catch (err) {
      setError(err.message);
    } finally {
      setBusy(false);
    }
  };

  const handleUploadFiles = async (files) => {
    setBusy(true);
    setError("");
    try {
      const res = await api.uploadEvidence(activeCaseId, files);
      await refreshCases(res.case_id);
    } catch (err) {
      setError(err.message);
    } finally {
      setBusy(false);
    }
  };

  const handleRunAnalysis = async (witnessNote) => {
    if (!activeCaseId) return;
    setBusy(true);
    setError("");
    try {
      const res = await api.processCase(activeCaseId, witnessNote, false);
      setBundle(res.bundle);
      const list = await api.listCases();
      setCases(list.cases || []);
    } catch (err) {
      setError(err.message);
    } finally {
      setBusy(false);
    }
  };

  const handleSendChat = async (message, mode = "all") => {
    if (!activeCaseId) return;
    setChatBusy(true);
    setError("");
    try {
      const res = await api.sendChatMessage(activeCaseId, message, mode);
      setBundle((prev) => (prev ? { ...prev, chat_history: res.history } : prev));
    } catch (err) {
      setError(err.message);
    } finally {
      setChatBusy(false);
    }
  };

  const handleClearChat = async () => {
    if (!activeCaseId) return;
    await api.clearChat(activeCaseId);
    setBundle((prev) => (prev ? { ...prev, chat_history: [] } : prev));
  };

  const renderWorkspaceView = (pathKey) => {
    if (pathKey === "/overview") return <AnalysisOverview bundle={bundle} />;
    if (pathKey === "/timeline") return <TimelinePanel timeline={bundle?.fusion?.timeline || []} />;
    if (pathKey === "/images") return <VisualAudioPanel bundle={bundle} mode="images" />;
    if (pathKey === "/video") return <VisualAudioPanel bundle={bundle} mode="video" />;
    if (pathKey === "/audio") return <VisualAudioPanel bundle={bundle} mode="audio" />;
    return (
      <Suspense fallback={<div className="card muted">Loading Three.js 3D Reconstruction engine...</div>}>
        <Scene3DViewer scene3d={bundle?.fusion?.scene_3d} />
      </Suspense>
    );
  };

  const renderWorkspace = (routeMeta) => {
    if (!authChecked) {
      return (
        <main className="page-container">
          <div className="card muted">Verifying session...</div>
        </main>
      );
    }
    if (!authUser) {
      return (
        <main className="page-container">
          <SeoHead
            title="Sign In — CrimeVision AI"
            description={routeMeta.description}
            path={routeMeta.path === "/overview" && window.location.pathname === "/" ? "/" : routeMeta.path}
          />
          <h1 className="page-h1" style={{ justifyContent: "center", marginTop: "1rem" }}>
            CrimeVision AI — Multimodal Forensic Workspace
          </h1>
          <AuthPanel onAuthenticated={handleAuthenticated} />
        </main>
      );
    }
    return (
      <WorkspaceShell
        cases={cases}
        activeCaseId={activeCaseId}
        bundle={bundle}
        busy={busy}
        chatBusy={chatBusy}
        onSelectCase={handleSelectCase}
        onCreateCase={handleCreateCase}
        onDeleteCase={handleDeleteCase}
        onCreateDemo={handleCreateDemo}
        onUploadFiles={handleUploadFiles}
        onRunAnalysis={handleRunAnalysis}
        onSendChat={handleSendChat}
        onClearChat={handleClearChat}
        routeMeta={routeMeta}
      >
        {renderWorkspaceView(routeMeta.path)}
      </WorkspaceShell>
    );
  };

  return (
    <div className="app-shell">
      <header className="topbar">
        <Link to="/" className="brand" style={{ textDecoration: "none", color: "inherit" }}>
          <div className="brand-badge">
            <Shield size={20} />
          </div>
          <div>
            <span className="brand-title">CrimeVision AI</span>
            <span className="brand-subtitle">Intelligent Multimodal Forensic Analysis Platform</span>
          </div>
        </Link>
        <div className="topbar-actions">
          <Link to="/contact" className="btn">
            <Mail size={14} /> Contact
          </Link>
          <Link to="/privacy" className="btn">
            <ShieldCheck size={14} /> Privacy
          </Link>
          {authUser && activeCaseId && (
            <a
              className="btn btn-primary"
              href={api.getPdfReportUrl(activeCaseId)}
              target="_blank"
              rel="noreferrer"
            >
              <FileDown size={15} /> Export PDF Report
            </a>
          )}
          {authUser && (
            <button type="button" className="btn" onClick={handleLogout} title={`Signed in as ${authUser.email}`}>
              <LogOut size={14} /> Sign Out
            </button>
          )}
        </div>
      </header>

      {error && (
        <div style={{ background: "rgba(239,68,68,0.16)", borderBottom: "1px solid rgba(239,68,68,0.4)", padding: "0.55rem 1.5rem", color: "#fecaca", fontSize: "0.84rem" }}>
          {error}
        </div>
      )}

      <Routes>
        <Route path="/" element={renderWorkspace(WORKSPACE_ROUTES[0])} />
        {WORKSPACE_ROUTES.map((r) => (
          <Route key={r.path} path={r.path} element={renderWorkspace(r)} />
        ))}
        <Route path="/privacy" element={<main className="page-container"><PrivacyPolicyPage /></main>} />
        <Route path="/contact" element={<main className="page-container"><ContactPage /></main>} />
        <Route path="*" element={<main className="page-container"><NotFoundPage /></main>} />
      </Routes>

      <footer className="site-footer">
        <div>CrimeVision AI — Multimodal Forensic Analysis Platform</div>
        <nav aria-label="Footer Navigation" className="footer-links">
          <Link to="/overview">Overview</Link>
          <Link to="/timeline">Timeline</Link>
          <Link to="/images">Images</Link>
          <Link to="/video">Video</Link>
          <Link to="/audio">Audio</Link>
          <Link to="/scene3d">3D Scene</Link>
          <Link to="/privacy">Privacy Policy</Link>
          <Link to="/contact">Contact</Link>
          <a href="/sitemap.xml">Sitemap</a>
        </nav>
      </footer>
    </div>
  );
}
