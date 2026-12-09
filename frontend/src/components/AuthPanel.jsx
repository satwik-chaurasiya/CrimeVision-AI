import React, { useState } from "react";
import { Lock, UserPlus, LogIn } from "lucide-react";
import { api } from "../api";

export default function AuthPanel({ onAuthenticated }) {
  const [mode, setMode] = useState("login");
  const [name, setName] = useState("");
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState("");

  const handleSubmit = async (e) => {
    e.preventDefault();
    setError("");
    setBusy(true);
    try {
      const res =
        mode === "register"
          ? await api.register(name.trim(), email.trim(), password)
          : await api.login(email.trim(), password);
      onAuthenticated(res.user);
    } catch (err) {
      setError(err.message);
    } finally {
      setBusy(false);
    }
  };

  return (
    <div className="panel" style={{ maxWidth: "460px", margin: "2rem auto" }}>
      <div className="panel-header">
        <div className="panel-title">
          <Lock size={17} color="#38bdf8" /> Investigator Authentication
        </div>
        <div className="tabs">
          <button
            type="button"
            className={`tab-btn ${mode === "login" ? "active" : ""}`}
            onClick={() => { setMode("login"); setError(""); }}
          >
            Sign In
          </button>
          <button
            type="button"
            className={`tab-btn ${mode === "register" ? "active" : ""}`}
            onClick={() => { setMode("register"); setError(""); }}
          >
            Register
          </button>
        </div>
      </div>

      <p className="muted">
        Sign in or create an investigator account to access case evidence, multimodal timelines, forensic chat, and PDF dossiers.
      </p>

      {error && (
        <div style={{ background: "rgba(239,68,68,0.16)", border: "1px solid rgba(239,68,68,0.4)", padding: "0.5rem 0.7rem", borderRadius: "8px", color: "#fecaca", fontSize: "0.82rem" }}>
          {error}
        </div>
      )}

      <form onSubmit={handleSubmit} style={{ display: "flex", flexDirection: "column", gap: "0.7rem" }}>
        {mode === "register" && (
          <div>
            <label htmlFor="auth-name" className="muted">Full Name</label>
            <input
              id="auth-name"
              className="input"
              required
              minLength={2}
              placeholder="Detective Alex Rivera"
              value={name}
              onChange={(e) => setName(e.target.value)}
            />
          </div>
        )}
        <div>
          <label htmlFor="auth-email" className="muted">Email</label>
          <input
            id="auth-email"
            type="email"
            className="input"
            required
            placeholder="investigator@agency.org"
            value={email}
            onChange={(e) => setEmail(e.target.value)}
          />
        </div>
        <div>
          <label htmlFor="auth-password" className="muted">Password {mode === "register" ? "(min 8 characters)" : ""}</label>
          <input
            id="auth-password"
            type="password"
            className="input"
            required
            minLength={mode === "register" ? 8 : 1}
            placeholder="••••••••"
            value={password}
            onChange={(e) => setPassword(e.target.value)}
          />
        </div>
        <button className="btn btn-primary" type="submit" disabled={busy}>
          {mode === "register" ? <UserPlus size={15} /> : <LogIn size={15} />}
          {busy ? "Please wait..." : mode === "register" ? "Create Investigator Account" : "Sign In"}
        </button>
      </form>
    </div>
  );
}
