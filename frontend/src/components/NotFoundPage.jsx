import React from "react";
import { AlertTriangle, Home } from "lucide-react";
import { Link } from "react-router-dom";
import SeoHead from "./SeoHead";
import Breadcrumbs from "./Breadcrumbs";

export default function NotFoundPage() {
  const crumbs = [
    { label: "Home", to: "/" },
    { label: "404 Not Found", to: "/404" },
  ];

  return (
    <section className="panel legal-page" style={{ alignItems: "flex-start" }}>
      <SeoHead
        title="404 Page Not Found — CrimeVision AI"
        description="The requested CrimeVision AI page could not be found."
        path="/404"
        noindex={true}
        breadcrumbs={crumbs}
      />
      <Breadcrumbs items={crumbs} />
      <h1 className="page-h1">
        <AlertTriangle size={24} color="#f59e0b" /> 404 — Page Not Found
      </h1>
      <p className="muted">
        The URL you requested does not exist or has moved. Use the links below to return to the forensic workspace.
      </p>
      <div style={{ display: "flex", gap: "0.6rem", flexWrap: "wrap" }}>
        <Link to="/" className="btn btn-primary">
          <Home size={14} /> Return to Dashboard
        </Link>
        <Link to="/contact" className="btn">Contact Support</Link>
        <Link to="/privacy" className="btn">Privacy Policy</Link>
      </div>
    </section>
  );
}
