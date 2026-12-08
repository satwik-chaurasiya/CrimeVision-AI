import React, { useRef, useState } from "react";
import { FolderPlus, UploadCloud, Play, Trash2, Sparkles, FileImage, FileVideo, FileAudio } from "lucide-react";

export default function EvidenceUploadPanel({
  cases,
  activeCaseId,
  evidenceList,
  busy,
  onSelectCase,
  onCreateCase,
  onDeleteCase,
  onCreateDemo,
  onUploadFiles,
  onRunAnalysis,
}) {
  const [title, setTitle] = useState("");
  const [witnessNote, setWitnessNote] = useState("");
  const fileInputRef = useRef(null);

  const handleCreate = (e) => {
    e.preventDefault();
    if (!title.trim()) return;
    onCreateCase(title.trim(), "");
    setTitle("");
  };

  const handleFileChange = (e) => {
    const selected = Array.from(e.target.files || []);
    if (selected.length > 0) {
      onUploadFiles(selected);
      e.target.value = "";
    }
  };

  const iconForType = (type) => {
    if (type === "image") return <FileImage size={14} />;
    if (type === "video") return <FileVideo size={14} />;
    return <FileAudio size={14} />;
  };

  return (
    <aside className="panel">
      <div className="panel-header">
        <div className="panel-title">
          <FolderPlus size={17} /> Case & Evidence Intake
        </div>
        <button className="btn btn-cyan" onClick={onCreateDemo} disabled={busy} title="Create synthetic multimodal demo case">
          <Sparkles size={14} /> Demo Case
        </button>
      </div>

      <form onSubmit={handleCreate} style={{ display: "flex", gap: "0.4rem" }}>
        <input
          className="input"
          placeholder="New case title..."
          value={title}
          onChange={(e) => setTitle(e.target.value)}
        />
        <button className="btn btn-primary" type="submit" disabled={busy || !title.trim()}>
          Add
        </button>
      </form>

      <div>
        <div className="muted" style={{ marginBottom: "0.35rem" }}>Active Investigation Cases ({cases.length})</div>
        <div className="case-list">
          {cases.length === 0 && <div className="muted">No cases yet. Create one or load Demo Case.</div>}
          {cases.map((c) => (
            <div key={c.case_id} className={`case-item ${c.case_id === activeCaseId ? "active" : ""}`}>
              <button
                type="button"
                onClick={() => onSelectCase(c.case_id)}
                style={{ background: "none", border: "none", color: "inherit", textAlign: "left", flex: 1, cursor: "pointer" }}
              >
                <div style={{ fontSize: "0.82rem", fontWeight: 600 }}>{c.title}</div>
                <div className="muted" style={{ fontSize: "0.72rem" }}>
                  {c.case_id} · {c.evidence_count ?? 0} file(s) · {c.status}
                </div>
              </button>
              <button
                type="button"
                className="btn btn-danger"
                style={{ padding: "0.25rem 0.4rem" }}
                onClick={() => onDeleteCase(c.case_id)}
                title="Delete case"
              >
                <Trash2 size={13} />
              </button>
            </div>
          ))}
        </div>
      </div>

      {activeCaseId && (
        <>
          <div className="dropzone" onClick={() => fileInputRef.current?.click()}>
            <UploadCloud size={22} style={{ marginBottom: "0.3rem", color: "#38bdf8" }} />
            <div style={{ fontSize: "0.82rem", fontWeight: 600 }}>Upload Multimodal Evidence</div>
            <div className="muted" style={{ fontSize: "0.73rem" }}>
              Images (.jpg/.png), Video (.mp4/.avi), Audio (.wav/.mp3)
            </div>
            <input
              ref={fileInputRef}
              type="file"
              multiple
              accept="image/*,video/*,audio/*"
              style={{ display: "none" }}
              onChange={handleFileChange}
            />
          </div>

          <div>
            <div className="muted" style={{ marginBottom: "0.35rem" }}>
              Uploaded Evidence ({evidenceList.length})
            </div>
            <div className="case-list" style={{ maxHeight: "150px" }}>
              {evidenceList.map((ev) => (
                <div key={ev.evidence_id} className="case-item" style={{ cursor: "default" }}>
                  <div style={{ display: "flex", alignItems: "center", gap: "0.45rem", fontSize: "0.8rem" }}>
                    {iconForType(ev.media_type)}
                    <span>{ev.original_filename}</span>
                  </div>
                  <span className="badge badge-modality">{ev.analysis ? "Analyzed" : "Pending"}</span>
                </div>
              ))}
            </div>
          </div>

          <div>
            <label className="muted" style={{ display: "block", marginBottom: "0.3rem" }}>
              Optional Witness Statement / 911 Note
            </label>
            <textarea
              className="textarea"
              rows={3}
              placeholder="e.g. Witness heard shouting and saw a suspect carrying a knife near the counter..."
              value={witnessNote}
              onChange={(e) => setWitnessNote(e.target.value)}
            />
          </div>

          <button
            className="btn btn-primary"
            style={{ width: "100%", padding: "0.65rem" }}
            disabled={busy}
            onClick={() => onRunAnalysis(witnessNote)}
          >
            <Play size={15} /> {busy ? "Running Multimodal Pipeline..." : "Run Forensic Reconstruction"}
          </button>
        </>
      )}
    </aside>
  );
}
