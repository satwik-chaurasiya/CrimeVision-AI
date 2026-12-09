import React from "react";
import { Link } from "react-router-dom";
import { ChevronRight } from "lucide-react";

export default function Breadcrumbs({ items = [] }) {
  if (!items.length) return null;
  return (
    <nav aria-label="Breadcrumb" className="breadcrumbs">
      {items.map((item, idx) => {
        const isLast = idx === items.length - 1;
        return (
          <span key={item.to} className="breadcrumb-item">
            {idx > 0 && <ChevronRight size={13} aria-hidden="true" />}
            {isLast ? (
              <span aria-current="page" className="breadcrumb-current">{item.label}</span>
            ) : (
              <Link to={item.to} className="breadcrumb-link">{item.label}</Link>
            )}
          </span>
        );
      })}
    </nav>
  );
}
