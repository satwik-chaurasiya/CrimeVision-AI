import { useEffect } from "react";

function upsertMeta(attrName, attrVal, content) {
  let el = document.querySelector(`meta[${attrName}="${attrVal}"]`);
  if (!el) {
    el = document.createElement("meta");
    el.setAttribute(attrName, attrVal);
    document.head.appendChild(el);
  }
  el.setAttribute("content", content);
}

export default function SeoHead({ title, description, path = "/", noindex = false, breadcrumbs = [] }) {
  useEffect(() => {
    document.title = title;
    const origin = window.location.origin;
    const canonicalUrl = `${origin}${path}`;

    upsertMeta("name", "description", description);
    upsertMeta("name", "robots", noindex ? "noindex, nofollow" : "index, follow");
    upsertMeta("property", "og:title", title);
    upsertMeta("property", "og:description", description);
    upsertMeta("property", "og:url", canonicalUrl);
    upsertMeta("property", "og:image", `${origin}/og-cover.png`);

    let canonical = document.querySelector('link[rel="canonical"]');
    if (!canonical) {
      canonical = document.createElement("link");
      canonical.setAttribute("rel", "canonical");
      document.head.appendChild(canonical);
    }
    canonical.setAttribute("href", canonicalUrl);

    if (breadcrumbs.length > 0) {
      let ld = document.getElementById("dynamic-breadcrumb-ld");
      if (!ld) {
        ld = document.createElement("script");
        ld.id = "dynamic-breadcrumb-ld";
        ld.type = "application/ld+json";
        document.head.appendChild(ld);
      }
      ld.textContent = JSON.stringify({
        "@context": "https://schema.org",
        "@type": "BreadcrumbList",
        itemListElement: breadcrumbs.map((b, idx) => ({
          "@type": "ListItem",
          position: idx + 1,
          name: b.label,
          item: `${origin}${b.to}`,
        })),
      });
    }

    if (typeof window.gtag === "function") {
      window.gtag("event", "page_view", { page_path: path, page_title: title });
    }
  }, [title, description, path, noindex, breadcrumbs]);

  return null;
}
