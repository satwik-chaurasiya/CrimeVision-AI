"""
Forensic PDF Report Generation Service using ReportLab and Matplotlib.
Generates downloadable executive forensic intelligence dossiers with analytics charts
and embedded annotated crime scene evidence imagery.
"""
from pathlib import Path
from typing import Dict, Any
from datetime import datetime, timezone

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

from reportlab.lib import colors
from reportlab.lib.pagesizes import letter
from reportlab.lib.styles import getSampleStyleSheet, ParagraphStyle
from reportlab.lib.units import inch
from reportlab.platypus import (
    SimpleDocTemplate,
    Paragraph,
    Spacer,
    Table,
    TableStyle,
    Image as RLImage,
)

from config import REPORTS_DIR, OUTPUT_DIR
from utils.logger import setup_logger

logger = setup_logger("report_service")


class ReportService:
    """Builds forensic PDF reports with analytics charts and annotated evidence."""

    def _generate_classification_chart(self, distribution: list, out_path: Path) -> Path:
        categories = [d["category"] for d in distribution]
        probs = [round(d["probability"] * 100, 1) for d in distribution]

        fig, ax = plt.subplots(figsize=(6.5, 3.0), dpi=150)
        bars = ax.barh(categories[::-1], probs[::-1], color="#2563eb")
        ax.set_xlabel("Confidence (%)")
        ax.set_title("Multimodal Crime Classification Distribution")
        ax.set_xlim(0, max(100, max(probs or [10]) + 10))
        ax.grid(axis="x", linestyle="--", alpha=0.4)
        for bar, val in zip(bars, probs[::-1]):
            ax.text(val + 1.2, bar.get_y() + bar.get_height() / 2, f"{val}%", va="center", fontsize=8)
        plt.tight_layout()
        fig.savefig(out_path)
        plt.close(fig)
        return out_path

    def generate_pdf_report(self, case_bundle: Dict[str, Any]) -> Path:
        """Render a complete forensic intelligence PDF report for a case."""
        case = case_bundle["case"]
        case_id = case["case_id"]
        fusion = case_bundle.get("fusion") or {}
        classification = fusion.get("classification") or {}
        timeline = fusion.get("timeline") or []
        hypotheses = fusion.get("hypotheses") or []
        images = case_bundle.get("image_analyses") or []
        videos = case_bundle.get("video_analyses") or []
        audios = case_bundle.get("audio_analyses") or []

        case_report_dir = REPORTS_DIR / case_id
        case_report_dir.mkdir(parents=True, exist_ok=True)
        pdf_path = case_report_dir / f"CrimeVision_Report_{case_id}.pdf"

        styles = getSampleStyleSheet()
        title_style = ParagraphStyle(
            "ForensicTitle",
            parent=styles["Heading1"],
            fontSize=18,
            textColor=colors.HexColor("#0f172a"),
            spaceAfter=6,
        )
        section_style = ParagraphStyle(
            "ForensicSection",
            parent=styles["Heading2"],
            fontSize=13,
            textColor=colors.HexColor("#1e3a8a"),
            spaceBefore=12,
            spaceAfter=6,
        )
        body_style = styles["BodyText"]

        story = []
        story.append(Paragraph("CrimeVision AI — Forensic Intelligence Report", title_style))
        story.append(Paragraph(
            f"<b>Case ID:</b> {case_id} &nbsp;&nbsp;|&nbsp;&nbsp; "
            f"<b>Title:</b> {case.get('title', 'Untitled Case')} &nbsp;&nbsp;|&nbsp;&nbsp; "
            f"<b>Generated:</b> {datetime.now(timezone.utc).strftime('%Y-%m-%d %H:%M UTC')}",
            body_style,
        ))
        story.append(Spacer(1, 0.15 * inch))

        # Executive Summary
        story.append(Paragraph("1. Executive Forensic Summary", section_style))
        story.append(Paragraph(
            fusion.get("executive_summary", "Multimodal analysis summary pending."),
            body_style,
        ))
        story.append(Spacer(1, 0.1 * inch))

        # Crime Classification Table & Chart
        story.append(Paragraph("2. Crime Classification & Threat Assessment", section_style))
        primary_cls = classification.get("primary_classification", "Unclassified")
        severity = classification.get("severity", "Unknown")
        conf = classification.get("confidence", 0.0)
        story.append(Paragraph(
            f"<b>Primary Classification:</b> {primary_cls} ({conf:.0%}) &nbsp;&nbsp;|&nbsp;&nbsp; "
            f"<b>Severity Level:</b> {severity}",
            body_style,
        ))

        dist = classification.get("distribution", [])
        if dist:
            chart_path = case_report_dir / "classification_chart.png"
            self._generate_classification_chart(dist, chart_path)
            story.append(Spacer(1, 0.1 * inch))
            story.append(RLImage(str(chart_path), width=6.0 * inch, height=2.6 * inch))

        # Visual Evidence
        if images:
            story.append(Paragraph("3. Visual Scene Forensics", section_style))
            for img in images[:4]:
                scene = img.get("scene_classification", {}).get("primary_scene", "Unknown")
                story.append(Paragraph(
                    f"<b>File:</b> {img.get('filename')} | <b>Scene:</b> {scene} | "
                    f"<b>People:</b> {img.get('people_count', 0)} | <b>Weapons:</b> {img.get('weapon_count', 0)}",
                    body_style,
                ))
                story.append(Paragraph(img.get("refined_summary", "").replace("\n", "<br/>"), body_style))

                annotated_name = f"{Path(img.get('filename', '')).stem}_annotated.jpg"
                annotated_path = OUTPUT_DIR / case_id / "annotated" / annotated_name
                if annotated_path.exists():
                    story.append(Spacer(1, 0.05 * inch))
                    story.append(RLImage(str(annotated_path), width=4.2 * inch, height=2.5 * inch))
                story.append(Spacer(1, 0.08 * inch))

        # Audio / Witness Transcripts
        if audios:
            story.append(Paragraph("4. Audio & Witness Statement Analysis", section_style))
            for aud in audios:
                story.append(Paragraph(
                    f"<b>Source:</b> {aud.get('filename')} (Duration: {aud.get('duration_sec', 0)}s)",
                    body_style,
                ))
                story.append(Paragraph(f"<b>Transcript:</b> {aud.get('transcript', '')}", body_style))
                story.append(Paragraph(f"<b>Forensic Summary:</b> {aud.get('summary', '')}", body_style))
                story.append(Spacer(1, 0.06 * inch))

        # Video Summary
        if videos:
            story.append(Paragraph("5. Video Event & Action Analysis", section_style))
            for vid in videos:
                story.append(Paragraph(
                    f"<b>Video:</b> {vid.get('filename')} | <b>Duration:</b> {vid.get('duration_sec')}s | "
                    f"<b>Dominant Scene:</b> {vid.get('dominant_scene')} | "
                    f"<b>Peak Motion:</b> {vid.get('peak_motion_intensity')}",
                    body_style,
                ))

        # Unified Timeline
        story.append(Paragraph("6. Unified Chronological Forensic Timeline", section_style))
        if timeline:
            table_data = [["Time", "Modality", "Event", "Details"]]
            for ev in timeline[:20]:
                table_data.append([
                    ev.get("timestamp_formatted", "00:00.00"),
                    ev.get("modality", "").upper(),
                    Paragraph(str(ev.get("event_title", ""))[:60], body_style),
                    Paragraph(str(ev.get("details", "")).replace("\n", " ")[:180], body_style),
                ])
            tbl = Table(table_data, colWidths=[0.8 * inch, 0.8 * inch, 1.8 * inch, 3.2 * inch])
            tbl.setStyle(TableStyle([
                ("BACKGROUND", (0, 0), (-1, 0), colors.HexColor("#1e293b")),
                ("TEXTCOLOR", (0, 0), (-1, 0), colors.white),
                ("FONTNAME", (0, 0), (-1, 0), "Helvetica-Bold"),
                ("FONTSIZE", (0, 0), (-1, -1), 8),
                ("GRID", (0, 0), (-1, -1), 0.4, colors.HexColor("#cbd5e1")),
                ("VALIGN", (0, 0), (-1, -1), "TOP"),
                ("ROWBACKGROUNDS", (0, 1), (-1, -1), [colors.white, colors.HexColor("#f8fafc")]),
            ]))
            story.append(tbl)
        else:
            story.append(Paragraph("No timeline events recorded.", body_style))

        # Scenario Hypotheses
        if hypotheses:
            story.append(Paragraph("7. Scenario Reconstruction Hypotheses", section_style))
            for idx, hyp in enumerate(hypotheses, start=1):
                story.append(Paragraph(
                    f"<b>Hypothesis {idx}: {hyp.get('title')}</b> [Likelihood: {hyp.get('likelihood')}]",
                    body_style,
                ))
                story.append(Paragraph(hyp.get("narrative", ""), body_style))
                story.append(Spacer(1, 0.05 * inch))

        doc = SimpleDocTemplate(str(pdf_path), pagesize=letter, topMargin=0.6 * inch, bottomMargin=0.6 * inch)
        doc.build(story)
        logger.info("Generated forensic PDF report at %s", pdf_path)
        return pdf_path
