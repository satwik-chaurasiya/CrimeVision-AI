import React from "react";
import { ShieldCheck } from "lucide-react";
import { Link } from "react-router-dom";
import SeoHead from "./SeoHead";
import Breadcrumbs from "./Breadcrumbs";

export default function PrivacyPolicyPage() {
  const crumbs = [
    { label: "Home", to: "/" },
    { label: "Privacy Policy", to: "/privacy" },
  ];

  return (
    <article className="panel legal-page">
      <SeoHead
        title="Privacy Policy — CrimeVision AI"
        description="Learn how CrimeVision AI processes, stores, and protects uploaded forensic media, case records, and LLM chat queries."
        path="/privacy"
        breadcrumbs={crumbs}
      />
      <Breadcrumbs items={crumbs} />
      <h1 className="page-h1">
        <ShieldCheck size={22} color="#38bdf8" /> Privacy Policy
      </h1>
      <p className="muted">Effective Date: December 9, 2026</p>

      <section className="card">
        <h2>1. Data &amp; Evidence We Process</h2>
        <p>
          CrimeVision AI processes case titles, uploaded evidence media (images, CCTV video clips, and witness audio),
          generated forensic timelines, investigator chat messages, and inquiries submitted through our{" "}
          <Link to="/contact">Contact Form</Link>.
        </p>
      </section>

      <section className="card">
        <h2>2. AI &amp; Third-Party Processing</h2>
        <p>
          Visual, audio, and video processing runs locally via OpenCV and configured pipelines. When a{" "}
          <code>GROQ_API_KEY</code> is configured on the server, extracted captions, transcripts, and chat prompts may
          be transmitted to Groq's API solely to generate forensic summaries and responses.
        </p>
      </section>

      <section className="card">
        <h2>3. Retention, Analytics &amp; Deletion Rights</h2>
        <p>
          Case evidence is stored in the application SQLite database and media directories. You can delete any case and
          its associated records at any time from the workspace sidebar or via <code>DELETE /api/upload/cases/&lt;case_id&gt;</code>.
          When Google Analytics 4 is enabled, only aggregate traffic telemetry is collected.
        </p>
      </section>

      <section className="card">
        <h2>4. Contact &amp; Data Requests</h2>
        <p>
          For privacy questions or data removal requests, reach our team via the{" "}
          <Link to="/contact">Contact page</Link>.
        </p>
      </section>
    </article>
  );
}
