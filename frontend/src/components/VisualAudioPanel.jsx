import React, { useState } from "react";
import { Eye, Film, Volume2, Globe } from "lucide-react";
import { api } from "../api";

const LANGS = ["English", "Hindi", "Telugu", "French"];

export default function VisualAudioPanel({ bundle, mode }) {
  const images = bundle?.image_analyses || [];
  const videos = bundle?.video_analyses || [];
  const audios = bundle?.audio_analyses || [];
  const [selectedLang, setSelectedLang] = useState("English");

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
                alt={`Annotated ${img.scene_classification?.primary_scene || "crime scene"} evidence (${img.people_count} people, ${img.weapon_count} weapons detected)`}
                loading="lazy"
                decoding="async"
                style={{ marginBottom: "0.6rem" }}
              />
            )}
            <div style={{ fontSize: "0.82rem", whiteSpace: "pre-line", color: "#e2e8f0", marginBottom: "0.5rem" }}>
              {img.refined_summary || img.raw_caption}
            </div>
            <div className="muted" style={{ marginBottom: "0.5rem" }}>
              People: <strong>{img.people_count}</strong> · Weapons: <strong>{img.weapon_count}</strong> · Total Detections: <strong>{img.total_detections}</strong>
            </div>
            {img.detections && img.detections.length > 0 && (
              <div style={{ display: "flex", flexWrap: "wrap", gap: "0.3rem", marginBottom: "0.55rem" }}>
                {img.detections.map((d, dIdx) => (
                  <span key={dIdx} className="badge badge-modality" style={{ fontSize: "0.7rem" }}>
                    {d.label} ({Math.round(d.confidence * 100)}%)
                  </span>
                ))}
              </div>
            )}
            {img.hypotheses && img.hypotheses.length > 0 && (
              <div style={{ borderTop: "1px solid var(--border)", paddingTop: "0.5rem", display: "flex", flexDirection: "column", gap: "0.35rem" }}>
                <div className="muted" style={{ fontWeight: 600 }}>AI Application Scenarios</div>
                {img.hypotheses.map((h, hIdx) => (
                  <div key={hIdx} style={{ fontSize: "0.78rem", background: "#0f172a", padding: "0.4rem 0.55rem", borderRadius: "6px" }}>
                    <strong>Scenario {hIdx + 1}: {h.title}</strong> ({h.likelihood}) — {h.narrative}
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
          <div key={idx} className="card" style={{ display: "flex", flexDirection: "column", gap: "0.65rem" }}>
            <div style={{ display: "flex", justifyContent: "space-between", flexWrap: "wrap", gap: "0.4rem" }}>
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

            {vid.ai_visual_summary && (
              <div style={{ background: "#0f172a", border: "1px solid var(--border)", borderRadius: "8px", padding: "0.6rem", fontSize: "0.81rem", color: "#cbd5e1" }}>
                <strong style={{ color: "#38bdf8", display: "block", marginBottom: "0.2rem" }}>AI Visual Summary</strong>
                {vid.ai_visual_summary}
              </div>
            )}

            {vid.timeline && vid.timeline.length > 0 && (
              <div style={{ background: "#0f172a", border: "1px solid var(--border)", borderRadius: "8px", padding: "0.6rem" }}>
                <div className="muted" style={{ fontWeight: 600, marginBottom: "0.35rem" }}>Second-by-Second Event Timeline</div>
                <div style={{ display: "flex", flexDirection: "column", gap: "0.28rem", maxHeight: "180px", overflowY: "auto" }}>
                  {vid.timeline.map((row, rIdx) => (
                    <div key={rIdx} style={{ display: "flex", gap: "0.6rem", fontSize: "0.78rem" }}>
                      <span style={{ fontFamily: "monospace", color: "#38bdf8", minWidth: "46px" }}>{row.time}</span>
                      <span>{row.event}</span>
                    </div>
                  ))}
                </div>
              </div>
            )}

            <div style={{ display: "grid", gridTemplateColumns: "repeat(auto-fill, minmax(210px, 1fr))", gap: "0.65rem" }}>
              {(vid.events || []).map((ev, eIdx) => (
                <div key={eIdx} style={{ background: "#0f172a", border: "1px solid var(--border)", borderRadius: "8px", padding: "0.55rem" }}>
                  {ev.keyframe_url && (
                    <img
                      src={api.resolveMediaUrl(ev.keyframe_url)}
                      alt={`Video frame at ${ev.timestamp_formatted}: ${ev.action_label} (${ev.people_count} people, ${ev.weapon_count} weapons)`}
                      loading="lazy"
                      decoding="async"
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
        const facts = aud.facts || {};
        const translations = aud.translations || { English: aud.transcript };
        return (
          <div key={idx} className="card" style={{ display: "flex", flexDirection: "column", gap: "0.6rem" }}>
            <div style={{ display: "flex", justifyContent: "space-between", flexWrap: "wrap", gap: "0.4rem" }}>
              <strong style={{ fontSize: "0.88rem", display: "flex", alignItems: "center", gap: "0.4rem" }}>
                <Volume2 size={15} color="#10b981" /> {aud.filename}
              </strong>
              <span className="badge badge-modality">
                Urgency: {Math.round((aud.forensic_entities?.urgency_score || 0) * 100)}%
              </span>
            </div>

            {envelope.length > 0 && (
              <div className="waveform-bars">
                {envelope.map((v, bIdx) => (
                  <div
                    key={bIdx}
                    className="waveform-bar"
                    style={{ height: `${Math.max(8, Math.round((v / maxEnv) * 100))}%` }}
                  />
                ))}
              </div>
            )}

            {aud.one_line_summary && (
              <div style={{ background: "rgba(37,99,235,0.14)", border: "1px solid rgba(59,130,246,0.35)", borderRadius: "8px", padding: "0.55rem", fontSize: "0.81rem" }}>
                <strong style={{ color: "#93c5fd" }}>AI Intelligence Report:</strong> {aud.one_line_summary}
              </div>
            )}

            {(facts.who || facts.where || facts.suspect_description) && (
              <div style={{ display: "grid", gridTemplateColumns: "repeat(auto-fit, minmax(150px, 1fr))", gap: "0.45rem" }}>
                <div style={{ background: "#0f172a", padding: "0.45rem", borderRadius: "6px", fontSize: "0.76rem" }}>
                  <div className="muted">Who</div>
                  <strong>{(facts.who || []).join(", ") || "Unknown"}</strong>
                </div>
                <div style={{ background: "#0f172a", padding: "0.45rem", borderRadius: "6px", fontSize: "0.76rem" }}>
                  <div className="muted">Where</div>
                  <strong>{(facts.where || []).join(", ") || "Unspecified"}</strong>
                </div>
                <div style={{ background: "#0f172a", padding: "0.45rem", borderRadius: "6px", fontSize: "0.76rem" }}>
                  <div className="muted">When</div>
                  <strong>{(facts.when || []).join(", ") || "Not stated"}</strong>
                </div>
                <div style={{ background: "#0f172a", padding: "0.45rem", borderRadius: "6px", fontSize: "0.76rem" }}>
                  <div className="muted">Suspect Profile</div>
                  <strong>{facts.suspect_description || "Pending"}</strong>
                </div>
              </div>
            )}

            <div style={{ background: "#0f172a", border: "1px solid var(--border)", borderRadius: "8px", padding: "0.6rem" }}>
              <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center", flexWrap: "wrap", gap: "0.4rem", marginBottom: "0.45rem" }}>
                <span className="muted" style={{ fontWeight: 600, display: "flex", alignItems: "center", gap: "0.3rem" }}>
                  <Globe size={13} /> Transcripts & Translations
                </span>
                <div className="tabs">
                  {LANGS.map((lang) => (
                    <button
                      key={lang}
                      type="button"
                      className={`tab-btn ${selectedLang === lang ? "active" : ""}`}
                      style={{ padding: "0.22rem 0.55rem", fontSize: "0.73rem" }}
                      onClick={() => setSelectedLang(lang)}
                    >
                      {lang}
                    </button>
                  ))}
                </div>
              </div>
              <div style={{ fontSize: "0.82rem", color: "#e2e8f0" }}>
                "{translations[selectedLang] || aud.transcript}"
              </div>
            </div>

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
