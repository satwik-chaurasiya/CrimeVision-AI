import React, { useState } from "react";
import { MessageSquare, Send, RotateCcw } from "lucide-react";

const SUGGESTED_PROMPTS = [
  "Were any weapons detected?",
  "What happened at 00:01?",
  "Summarize the chronological timeline",
  "What did the witness statement report?",
];

export default function ForensicChatPanel({ caseId, history, busy, onSendMessage, onClearChat }) {
  const [input, setInput] = useState("");
  const [chatMode, setChatMode] = useState("all");

  const handleSubmit = (e) => {
    e.preventDefault();
    if (!input.trim() || !caseId) return;
    onSendMessage(input.trim(), chatMode);
    setInput("");
  };

  return (
    <aside className="panel chat-column">
      <div className="panel-header">
        <div className="panel-title">
          <MessageSquare size={17} color="#06b6d4" /> Persistent Forensic Chat
        </div>
        {caseId && history.length > 0 && (
          <button className="btn" onClick={onClearChat} title="Clear chat history" style={{ padding: "0.3rem 0.55rem" }}>
            <RotateCcw size={13} />
          </button>
        )}
      </div>

      {!caseId ? (
        <div className="muted">Select or create a case to query multimodal evidence in natural language.</div>
      ) : (
        <>
          <div style={{ display: "flex", gap: "0.35rem", alignItems: "center" }}>
            <span className="muted" style={{ fontSize: "0.73rem" }}>Focus:</span>
            {["all", "video", "image", "audio"].map((m) => (
              <button
                key={m}
                type="button"
                className={`tab-btn ${chatMode === m ? "active" : ""}`}
                style={{ fontSize: "0.7rem", padding: "0.2rem 0.5rem" }}
                onClick={() => setChatMode(m)}
              >
                {m.toUpperCase()}
              </button>
            ))}
          </div>

          <div style={{ display: "flex", flexWrap: "wrap", gap: "0.35rem" }}>
            {SUGGESTED_PROMPTS.map((p) => (
              <button
                key={p}
                type="button"
                className="btn"
                style={{ fontSize: "0.72rem", padding: "0.28rem 0.55rem" }}
                disabled={busy}
                onClick={() => onSendMessage(p, chatMode)}
              >
                {p}
              </button>
            ))}
          </div>

          <div className="chat-messages">
            {history.length === 0 && (
              <div className="muted">
                Ask questions about detected weapons, subjects, witness audio, or event chronology. Messages persist per case.
              </div>
            )}
            {history.map((msg) => (
              <div key={msg.id || `${msg.role}-${msg.created_at}`} className={`chat-bubble ${msg.role}`}>
                <div style={{ fontSize: "0.7rem", color: "#94a3b8", marginBottom: "0.2rem" }}>
                  {msg.role === "user" ? "Investigator" : "CrimeVision AI"}
                </div>
                <div style={{ whiteSpace: "pre-line" }}>{msg.content}</div>
                {msg.citations && msg.citations.length > 0 && (
                  <div style={{ display: "flex", flexWrap: "wrap", gap: "0.25rem", marginTop: "0.4rem" }}>
                    {msg.citations.map((c, idx) => (
                      <span key={idx} className="badge badge-modality" style={{ fontSize: "0.66rem" }}>
                        {c}
                      </span>
                    ))}
                  </div>
                )}
              </div>
            ))}
          </div>

          <form onSubmit={handleSubmit} style={{ display: "flex", gap: "0.4rem" }}>
            <input
              className="input"
              placeholder="Ask about evidence, weapons, timeline..."
              value={input}
              onChange={(e) => setInput(e.target.value)}
              disabled={busy}
            />
            <button className="btn btn-primary" type="submit" disabled={busy || !input.trim()}>
              <Send size={14} />
            </button>
          </form>
        </>
      )}
    </aside>
  );
}
