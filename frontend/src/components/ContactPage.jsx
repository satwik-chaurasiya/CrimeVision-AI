import React, { useState } from "react";
import { Mail, Send, CheckCircle2 } from "lucide-react";
import { Link } from "react-router-dom";
import { api } from "../api";
import SeoHead from "./SeoHead";
import Breadcrumbs from "./Breadcrumbs";

export default function ContactPage() {
  const [form, setForm] = useState({ name: "", email: "", subject: "General Inquiry", message: "", website: "" });
  const [submitting, setSubmitting] = useState(false);
  const [error, setError] = useState("");
  const [successMsg, setSuccessMsg] = useState("");

  const crumbs = [
    { label: "Home", to: "/" },
    { label: "Contact", to: "/contact" },
  ];

  const handleSubmit = async (e) => {
    e.preventDefault();
    setError("");
    setSuccessMsg("");
    setSubmitting(true);
    try {
      const res = await api.submitContact(form);
      setSuccessMsg(res.message || "Your message has been received.");
      setForm({ name: "", email: "", subject: "General Inquiry", message: "", website: "" });
    } catch (err) {
      setError(err.message);
    } finally {
      setSubmitting(false);
    }
  };

  return (
    <section className="panel legal-page">
      <SeoHead
        title="Contact Us — CrimeVision AI"
        description="Contact the CrimeVision AI engineering and forensic support team for inquiries, enterprise deployments, or feedback."
        path="/contact"
        breadcrumbs={crumbs}
      />
      <Breadcrumbs items={crumbs} />
      <h1 className="page-h1">
        <Mail size={22} color="#38bdf8" /> Contact CrimeVision AI
      </h1>
      <p className="muted">
        Have questions about deployment, forensic pipelines, or privacy? Send us a message below or review our{" "}
        <Link to="/privacy">Privacy Policy</Link>.
      </p>

      <form onSubmit={handleSubmit} className="card" style={{ display: "flex", flexDirection: "column", gap: "0.75rem", maxWidth: "620px" }}>
        {error && <div style={{ color: "#fca5a5", fontSize: "0.83rem" }}>{error}</div>}
        {successMsg && (
          <div style={{ color: "#6ee7b7", fontSize: "0.85rem", display: "flex", alignItems: "center", gap: "0.4rem" }}>
            <CheckCircle2 size={16} /> {successMsg}
          </div>
        )}

        <div>
          <label htmlFor="contact-name" className="muted">Full Name</label>
          <input
            id="contact-name"
            className="input"
            required
            minLength={2}
            placeholder="Dr. Priya Sharma"
            value={form.name}
            onChange={(e) => setForm({ ...form, name: e.target.value })}
          />
        </div>

        <div>
          <label htmlFor="contact-email" className="muted">Email Address</label>
          <input
            id="contact-email"
            type="email"
            className="input"
            required
            placeholder="investigator@agency.gov"
            value={form.email}
            onChange={(e) => setForm({ ...form, email: e.target.value })}
          />
        </div>

        <div>
          <label htmlFor="contact-subject" className="muted">Subject</label>
          <input
            id="contact-subject"
            className="input"
            value={form.subject}
            onChange={(e) => setForm({ ...form, subject: e.target.value })}
          />
        </div>

        {/* Honeypot anti-spam field */}
        <div style={{ display: "none" }} aria-hidden="true">
          <input
            tabIndex={-1}
            autoComplete="off"
            value={form.website}
            onChange={(e) => setForm({ ...form, website: e.target.value })}
          />
        </div>

        <div>
          <label htmlFor="contact-message" className="muted">Message</label>
          <textarea
            id="contact-message"
            className="textarea"
            rows={4}
            required
            minLength={10}
            placeholder="Tell us about your forensic analysis or deployment needs..."
            value={form.message}
            onChange={(e) => setForm({ ...form, message: e.target.value })}
          />
        </div>

        <button className="btn btn-primary" type="submit" disabled={submitting} style={{ alignSelf: "flex-start" }}>
          <Send size={14} /> {submitting ? "Sending..." : "Send Inquiry"}
        </button>
      </form>
    </section>
  );
}
