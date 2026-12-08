import React, { useEffect, useState } from "react";
import { Shield, FileDown, Activity, Clock, Eye, Film, Volume2, Box } from "lucide-react";
import { api } from "./api";
import EvidenceUploadPanel from "./components/EvidenceUploadPanel";
import AnalysisOverview from "./components/AnalysisOverview";
import TimelinePanel from "./components/TimelinePanel";
import VisualAudioPanel from "./components/VisualAudioPanel";
import ForensicChatPanel from "./components/ForensicChatPanel";
import Scene3DViewer from "./components/Scene3DViewer";

export default function App() {
  const [cases, setCases] = useState([]);
  const [activeCaseId, setActiveCaseId] = useState(null);
  const [bundle, setBundle] = useState(null);
  const [activeTab, setActiveTab] = useState("overview");
  const [busy, setBusy] = useState(false);
  const [chatBusy, setChatBusy] = useState(false);
  const [error, setError] = useState("");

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
      setError(err.message);
    }
  };

  useEffect(() => {
    refreshCases();
  }, []);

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
      setActiveTab("overview");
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

  return (
    <div className="app-shell">
      <header className="topbar">
        <div className="brand">
          <div className="brand-badge">
            <Shield size={20} />
          </div>
          <div>
            <h1>CrimeVision AI</h1>
            <span>Intelligent Multimodal Forensic Analysis Platform</span>
          </div>
        </div>
        <div className="topbar-actions">
          {activeCaseId && (
            <a
              className="btn btn-primary"
              href={api.getPdfReportUrl(activeCaseId)}
              target="_blank"
              rel="noreferrer"
            >
              <FileDown size={15} /> Export PDF Report
            </a>
          )}
        </div>
      </header>

      {error && (
        <div style={{ background: "rgba(239,68,68,0.16)", borderBottom: "1px solid rgba(239,68,68,0.4)", padding: "0.55rem 1.5rem", color: "#fecaca", fontSize: "0.84rem" }}>
          {error}
        </div>
      )}

      <main className="layout-grid">
        <EvidenceUploadPanel
          cases={cases}
          activeCaseId={activeCaseId}
          evidenceList={bundle?.evidence || []}
          busy={busy}
          onSelectCase={handleSelectCase}
          onCreateCase={handleCreateCase}
          onDeleteCase={handleDeleteCase}
          onCreateDemo={handleCreateDemo}
          onUploadFiles={handleUploadFiles}
          onRunAnalysis={handleRunAnalysis}
        />

        <section className="panel">
          <div className="panel-header">
            <div className="tabs">
              <button className={`tab-btn ${activeTab === "overview" ? "active" : ""}`} onClick={() => setActiveTab("overview")}>
                <Activity size={14} /> Intelligence Overview
              </button>
              <button className={`tab-btn ${activeTab === "timeline" ? "active" : ""}`} onClick={() => setActiveTab("timeline")}>
                <Clock size={14} /> Unified Timeline
              </button>
              <button className={`tab-btn ${activeTab === "images" ? "active" : ""}`} onClick={() => setActiveTab("images")}>
                <Eye size={14} /> Image Forensics
              </button>
              <button className={`tab-btn ${activeTab === "video" ? "active" : ""}`} onClick={() => setActiveTab("video")}>
                <Film size={14} /> Video Events
              </button>
              <button className={`tab-btn ${activeTab === "audio" ? "active" : ""}`} onClick={() => setActiveTab("audio")}>
                <Volume2 size={14} /> Audio & Witness
              </button>
              <button className={`tab-btn ${activeTab === "scene3d" ? "active" : ""}`} onClick={() => setActiveTab("scene3d")}>
                <Box size={14} /> 3D Reconstruction
              </button>
            </div>
          </div>

          {activeTab === "overview" && <AnalysisOverview bundle={bundle} />}
          {activeTab === "timeline" && <TimelinePanel timeline={bundle?.fusion?.timeline || []} />}
          {activeTab === "images" && <VisualAudioPanel bundle={bundle} mode="images" />}
          {activeTab === "video" && <VisualAudioPanel bundle={bundle} mode="video" />}
          {activeTab === "audio" && <VisualAudioPanel bundle={bundle} mode="audio" />}
          {activeTab === "scene3d" && <Scene3DViewer scene3d={bundle?.fusion?.scene_3d} />}
        </section>

        <ForensicChatPanel
          caseId={activeCaseId}
          history={bundle?.chat_history || []}
          busy={chatBusy}
          onSendMessage={handleSendChat}
          onClearChat={handleClearChat}
        />
      </main>
    </div>
  );
}
