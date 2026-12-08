import React from "react";
import { Eye, Film, Volume2 } from "lucide-react";
import { api } from "../api";

export default function VisualAudioPanel({ bundle, mode }) {
  const images = bundle?.image_analyses || [];
  const videos = bundle?.video_analyses || [];
  const audios = bundle?.audio_analyses || [];

  if (mode === "images") {
    return (
      <div style={{ display: "flex", flexDirection: "column", gap: "0.8rem" }}>
        {images.length === 0 && <div className="card muted">No analyzed images for this case.</div>}
        {images.map((img, idx) => (
          <div key={idx} className="card">
            <div style={{ display: "flex", justifyContent: "space-between", marginBottom: "0.5rem" }}>
              <strong style={{ fontSize: "0.88rem", display: "flex", alignItems: "center", gap: "0.4rem" }}>
                <Eye size={15} color="#38bdf8" /> {img.filename}
              </strong>
              <span className="badge badge-modality">
                {img.scene_classification?.primary_scene || "Scene"}
              </span>
            </div>
            {img.annotated_image_url && (
              <img
                className="media-preview"
                src={api.resolveMediaUrl(img.annotated_image_url)}
                alt={img.filename}
                style={{ marginBottom: "0.6rem" }}
              />
            )}
            <div style={{ fontSize: "0.82rem", whiteSpace: "pre-line", color: "#e2e8f0", marginBottom: "0.5rem" }}>
              {img.refined_summary || img.raw_caption}
            </div>
            <div className="muted" style={{ marginBottom: img.hypotheses?.length ? "0.55rem" : 0 }}>
              People: <strong>{img.people_count}</strong> · Weapons: <strong>{img.weapon_count}</strong> · Total Detections: <strong>{img.total_detections}</strong>
            </div>
            {img.hypotheses && img.hypotheses.length > 0 && (
              <div style={{ borderTop: "1px solid var(--border)", paddingTop: "0.5rem", display: "flex", flexDirection: "column", gap: "0.35rem" }}>
                <div className="muted" style={{ fontWeight: 600 }}>Image Scenario Hypotheses</div>
                {img.hypotheses.map((h, hIdx) => (
                  <div key={hIdx} style={{ fontSize: "0.78rem", background: "#0f172a", padding: "0.4rem 0.55rem", borderRadius: "6px" }}>
                    <strong>{h.title}</strong> ({h.likelihood}): {h.narrative}
                  </div>
                ))}
              </div>
            )}
          </div>
        ))}
      </div>
    );
  }

  if (mode === "video") {
    return (
      <div style={{ display: "flex", flexDirection: "column", gap: "0.8rem" }}>
        {videos.length === 0 && <div className="card muted">No analyzed videos for this case.</div>}
        {videos.map((vid, idx) => (
          <div key={idx} className="card">
            <div style={{ display: "flex", justifyContent: "space-between", marginBottom: "0.5rem", flexWrap: "wrap", gap: "0.4rem" }}>
              <strong style={{ fontSize: "0.88rem", display: "flex", alignItems: "center", gap: "0.4rem" }}>
                <Film size={15} color="#a78bfa" /> {vid.filename}
              </strong>
              <div style={{ display: "flex", gap: "0.4rem", flexWrap: "wrap" }}>
                {vid.crime_classification && (
                  <span className="badge badge-medium">
                    {vid.crime_classification.crime_type} ({Math.round(vid.crime_classification.confidence * 100)}%)
                  </span>
                )}
                <span className="badge badge-modality">{vid.duration_sec}s · {vid.dominant_scene}</span>
              </div>
            </div>
            <div style={{ display: "grid", gridTemplateColumns: "repeat(auto-fill, minmax(210px, 1fr))", gap: "0.65rem" }}>
              {(vid.events || []).map((ev, eIdx) => (
                <div key={eIdx} style={{ background: "#0f172a", border: "1px solid var(--border)", borderRadius: "8px", padding: "0.55rem" }}>
                  {ev.keyframe_url && (
                    <img
                      src={api.resolveMediaUrl(ev.keyframe_url)}
                      alt={ev.action_label}
                      style={{ width: "100%", height: "110px", objectFit: "cover", borderRadius: "6px", marginBottom: "0.4rem" }}
                    />
                  )}
                  <div style={{ fontSize: "0.75rem", color: "#38bdf8", fontWeight: 600 }}>{ev.timestamp_formatted}</div>
                  <div style={{ fontSize: "0.8rem", fontWeight: 600 }}>{ev.action_label}</div>
                  <div className="muted" style={{ fontSize: "0.73rem" }}>
                    People: {ev.people_count} · Weapons: {ev.weapon_count} · Motion: {ev.motion_intensity}
                  </div>
                </div>
              ))}
            </div>
          </div>
        ))}
      </div>
    );
  }

  return (
    <div style={{ display: "flex", flexDirection: "column", gap: "0.8rem" }}>
      {audios.length === 0 && <div className="card muted">No analyzed audio or witness transcripts for this case.</div>}
      {audios.map((aud, idx) => {
        const envelope = aud.acoustic_profile?.energy_envelope || [];
        const maxEnv = Math.max(...envelope, 0.01);
        return (
          <div key={idx} className="card">
            <div style={{ display: "flex", justifyContent: "space-between", marginBottom: "0.45rem" }}>
              <strong style={{ fontSize: "0.88rem", display: "flex", alignItems: "center", gap: "0.4rem" }}>
                <Volume2 size={15} color="#10b981" /> {aud.filename}
              </strong>
              <span className="badge badge-modality">
                Urgency: {Math.round((aud.forensic_entities?.urgency_score || 0) * 100)}%
              </span>
            </div>
            {envelope.length > 0 && (
              <div className="waveform-bars" style={{ marginBottom: "0.6rem" }}>
                {envelope.map((v, bIdx) => (
                  <div
                    key={bIdx}
                    className="waveform-bar"
                    style={{ height: `${Math.max(8, Math.round((v / maxEnv) * 100))}%` }}
                  />
                ))}
              </div>
            )}
            <div style={{ fontSize: "0.84rem", color: "#e2e8f0", marginBottom: "0.4rem" }}>
              "{aud.transcript}"
            </div>
            <div className="muted" style={{ marginBottom: aud.timeline?.length ? "0.55rem" : 0 }}>{aud.summary}</div>
            {aud.timeline && aud.timeline.length > 0 && (
              <div style={{ borderTop: "1px solid var(--border)", paddingTop: "0.45rem", display: "flex", flexDirection: "column", gap: "0.3rem" }}>
                <div className="muted" style={{ fontWeight: 600 }}>Structured Audio Key Events ({aud.timeline.length})</div>
                {aud.timeline.slice(0, 6).map((ev, eIdx) => (
                  <div key={eIdx} style={{ fontSize: "0.77rem", background: "#0f172a", padding: "0.35rem 0.55rem", borderRadius: "6px" }}>
                    <span style={{ fontFamily: "monospace", color: "#38bdf8" }}>{ev.timestamp_formatted}</span> ·{" "}
                    <strong>{ev.event_type}</strong>: {ev.description}
                  </div>
                ))}
              </div>
            )}
          </div>
        );
      })}
    </div>
  );
}
