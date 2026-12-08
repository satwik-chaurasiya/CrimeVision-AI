import React, { useState } from "react";
import { Clock } from "lucide-react";

export default function TimelinePanel({ timeline }) {
  const [filter, setFilter] = useState("all");
  const items = (timeline || []).filter((e) => filter === "all" || e.modality === filter);

  return (
    <div style={{ display: "flex", flexDirection: "column", gap: "0.75rem" }}>
      <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center", flexWrap: "wrap", gap: "0.5rem" }}>
        <div style={{ fontWeight: 600, display: "flex", alignItems: "center", gap: "0.4rem" }}>
          <Clock size={16} color="#38bdf8" /> Unified Chronological Forensic Timeline ({items.length})
        </div>
        <div className="tabs">
          {["all", "image", "video", "audio"].map((m) => (
            <button
              key={m}
              className={`tab-btn ${filter === m ? "active" : ""}`}
              onClick={() => setFilter(m)}
            >
              {m.toUpperCase()}
            </button>
          ))}
        </div>
      </div>

      {items.length === 0 ? (
        <div className="card muted">No timeline events available for the selected filter.</div>
      ) : (
        <div className="timeline-list">
          {items.map((ev, idx) => (
            <div key={idx} className="timeline-item">
              <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center", marginBottom: "0.25rem" }}>
                <div style={{ display: "flex", alignItems: "center", gap: "0.5rem" }}>
                  <span style={{ fontFamily: "monospace", color: "#38bdf8", fontWeight: 700 }}>
                    {ev.timestamp_formatted}
                  </span>
                  <span className="badge badge-modality">{ev.modality.toUpperCase()}</span>
                  <strong style={{ fontSize: "0.84rem" }}>{ev.event_title}</strong>
                </div>
                <div style={{ display: "flex", gap: "0.3rem" }}>
                  {ev.certainty && (
                    <span className="badge badge-modality" style={{ fontSize: "0.68rem" }}>
                      certainty: {ev.certainty}
                    </span>
                  )}
                  <span className={`badge badge-${ev.severity || "low"}`}>{ev.severity || "low"}</span>
                </div>
              </div>
              <div style={{ fontSize: "0.82rem", color: "#cbd5e1", whiteSpace: "pre-line" }}>{ev.details}</div>
              <div className="muted" style={{ fontSize: "0.73rem", marginTop: "0.25rem" }}>Source: {ev.source}</div>
            </div>
          ))}
        </div>
      )}
    </div>
  );
}
