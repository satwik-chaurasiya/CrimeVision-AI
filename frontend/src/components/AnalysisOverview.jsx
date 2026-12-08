import React from "react";
import { ShieldAlert, BrainCircuit, Layers } from "lucide-react";

export default function AnalysisOverview({ bundle }) {
  const fusion = bundle?.fusion || {};
  const cls = fusion.classification || {};
  const consistency = fusion.consistency || {};
  const distribution = cls.distribution || [];
  const hypotheses = fusion.hypotheses || [];
  const signals = cls.supporting_signals || {};

  if (!fusion.executive_summary) {
    return (
      <div className="card">
        <div style={{ fontWeight: 600, marginBottom: "0.3rem" }}>Awaiting Multimodal Analysis</div>
        <div className="muted">
          Upload images, video, or audio evidence (or load the Demo Case) and click{" "}
          <strong>Run Forensic Reconstruction</strong> to generate crime classification, unified timeline,
          and scenario hypotheses.
        </div>
      </div>
    );
  }

  const severityClass = `badge badge-${(cls.severity || "low").toLowerCase()}`;

  return (
    <div style={{ display: "flex", flexDirection: "column", gap: "0.9rem" }}>
      <div className="stat-grid">
        <div className="stat-card">
          <div className="stat-label">Primary Classification</div>
          <div className="stat-value" style={{ fontSize: "1.05rem" }}>{cls.primary_classification}</div>
          <div className="muted">{Math.round((cls.confidence || 0) * 100)}% confidence</div>
        </div>
        <div className="stat-card">
          <div className="stat-label">Threat Severity</div>
          <div style={{ marginTop: "0.35rem" }}>
            <span className={severityClass}>{cls.severity || "Unknown"}</span>
          </div>
        </div>
        <div className="stat-card">
          <div className="stat-label">Subjects Detected</div>
          <div className="stat-value">{signals.max_subjects_in_scene ?? 0}</div>
          <div className="muted">Max concurrent</div>
        </div>
        <div className="stat-card">
          <div className="stat-label">Weapon Indicators</div>
          <div className="stat-value" style={{ color: signals.visual_weapons_detected ? "#f87171" : "inherit" }}>
            {signals.visual_weapons_detected ?? 0}
          </div>
          <div className="muted">Audio mentions: {(signals.audio_weapon_mentions || []).length}</div>
        </div>
        <div className="stat-card">
          <div className="stat-label">Cross-Modal Consistency</div>
          <div className="stat-value">{Math.round((consistency.overall_score ?? 0.5) * 100)}%</div>
          <div className="muted">
            {(consistency.matches || []).length} match(es) · {(consistency.conflicts || []).length} conflict(s)
          </div>
        </div>
      </div>

      <div className="card">
        <div style={{ fontWeight: 600, marginBottom: "0.35rem", display: "flex", alignItems: "center", gap: "0.45rem" }}>
          <Layers size={15} color="#38bdf8" /> Executive Forensic Intelligence
        </div>
        <p style={{ fontSize: "0.86rem", color: "#cbd5e1" }}>{fusion.executive_summary}</p>
      </div>

      <div className="card">
        <div style={{ fontWeight: 600, marginBottom: "0.65rem", display: "flex", alignItems: "center", gap: "0.45rem" }}>
          <ShieldAlert size={15} color="#f59e0b" /> Crime Classification Probabilities
        </div>
        <div style={{ display: "flex", flexDirection: "column", gap: "0.55rem" }}>
          {distribution.map((item) => {
            const pct = Math.round(item.probability * 100);
            return (
              <div key={item.category}>
                <div style={{ display: "flex", justifyContent: "space-between", fontSize: "0.82rem" }}>
                  <span>{item.category}</span>
                  <span className="muted">{pct}%</span>
                </div>
                <div className="prob-bar-track">
                  <div className="prob-bar-fill" style={{ width: `${pct}%` }} />
                </div>
              </div>
            );
          })}
        </div>
      </div>

      <div className="card">
        <div style={{ fontWeight: 600, marginBottom: "0.65rem", display: "flex", alignItems: "center", gap: "0.45rem" }}>
          <BrainCircuit size={15} color="#a78bfa" /> Scenario Reconstruction Hypotheses
        </div>
        <div style={{ display: "flex", flexDirection: "column", gap: "0.65rem" }}>
          {hypotheses.map((h, idx) => (
            <div key={idx} style={{ padding: "0.65rem", background: "#0f172a", borderRadius: "8px", border: "1px solid var(--border)" }}>
              <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center", marginBottom: "0.3rem" }}>
                <strong style={{ fontSize: "0.85rem" }}>{h.title}</strong>
                <span className={`badge badge-${(h.likelihood || "low").toLowerCase()}`}>
                  {h.likelihood} Likelihood
                </span>
              </div>
              <p style={{ fontSize: "0.82rem", color: "#cbd5e1" }}>{h.narrative}</p>
            </div>
          ))}
        </div>
      </div>
    </div>
  );
}
