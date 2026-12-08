"""
SQLAlchemy persistence layer for CrimeVision AI cases, evidence, analyses, and chat history.
"""
import json
import uuid
from datetime import datetime, timezone
from typing import Dict, Any, List, Optional

from sqlalchemy import create_engine, Column, String, Text, Integer, DateTime, ForeignKey
from sqlalchemy.orm import declarative_base, sessionmaker, scoped_session

from config import DATABASE_URL
from utils.logger import setup_logger

logger = setup_logger("database")

Base = declarative_base()
engine = create_engine(DATABASE_URL, connect_args={"check_same_thread": False} if DATABASE_URL.startswith("sqlite") else {})
SessionFactory = scoped_session(sessionmaker(bind=engine, autoflush=False, autocommit=False))


def _utcnow() -> datetime:
    return datetime.now(timezone.utc)


class CaseRecord(Base):
    __tablename__ = "cases"

    case_id = Column(String(64), primary_key=True)
    title = Column(String(255), nullable=False)
    description = Column(Text, default="")
    status = Column(String(50), default="created")
    fusion_json = Column(Text, default="{}")
    created_at = Column(DateTime, default=_utcnow)
    updated_at = Column(DateTime, default=_utcnow, onupdate=_utcnow)


class EvidenceRecord(Base):
    __tablename__ = "evidence_items"

    evidence_id = Column(String(64), primary_key=True)
    case_id = Column(String(64), ForeignKey("cases.case_id", ondelete="CASCADE"), nullable=False, index=True)
    original_filename = Column(String(255), nullable=False)
    stored_filename = Column(String(255), nullable=False)
    media_type = Column(String(32), nullable=False)
    file_path = Column(Text, nullable=False)
    size_bytes = Column(Integer, default=0)
    analysis_json = Column(Text, default="")
    created_at = Column(DateTime, default=_utcnow)


class ChatMessageRecord(Base):
    __tablename__ = "chat_messages"

    id = Column(Integer, primary_key=True, autoincrement=True)
    case_id = Column(String(64), ForeignKey("cases.case_id", ondelete="CASCADE"), nullable=False, index=True)
    role = Column(String(32), nullable=False)
    content = Column(Text, nullable=False)
    citations_json = Column(Text, default="[]")
    created_at = Column(DateTime, default=_utcnow)


def init_db() -> None:
    """Create all database tables if they do not exist."""
    Base.metadata.create_all(bind=engine)
    logger.info("Database initialized at %s", DATABASE_URL)


def _case_to_dict(case: CaseRecord) -> Dict[str, Any]:
    return {
        "case_id": case.case_id,
        "title": case.title,
        "description": case.description or "",
        "status": case.status,
        "fusion": json.loads(case.fusion_json) if case.fusion_json else {},
        "created_at": case.created_at.isoformat() if case.created_at else None,
        "updated_at": case.updated_at.isoformat() if case.updated_at else None,
    }


def _evidence_to_dict(ev: EvidenceRecord) -> Dict[str, Any]:
    return {
        "evidence_id": ev.evidence_id,
        "case_id": ev.case_id,
        "original_filename": ev.original_filename,
        "stored_filename": ev.stored_filename,
        "media_type": ev.media_type,
        "file_path": ev.file_path,
        "size_bytes": ev.size_bytes,
        "analysis": json.loads(ev.analysis_json) if ev.analysis_json else None,
        "created_at": ev.created_at.isoformat() if ev.created_at else None,
    }


def create_case(title: str, description: str = "", case_id: Optional[str] = None) -> Dict[str, Any]:
    """Create a new forensic investigation case."""
    session = SessionFactory()
    try:
        cid = case_id or f"CASE-{uuid.uuid4().hex[:8].upper()}"
        record = CaseRecord(case_id=cid, title=title, description=description, status="created")
        session.add(record)
        session.commit()
        session.refresh(record)
        return _case_to_dict(record)
    finally:
        session.close()


def list_cases() -> List[Dict[str, Any]]:
    """Return all cases ordered by most recently updated."""
    session = SessionFactory()
    try:
        rows = session.query(CaseRecord).order_by(CaseRecord.updated_at.desc()).all()
        result = []
        for row in rows:
            d = _case_to_dict(row)
            ev_count = session.query(EvidenceRecord).filter_by(case_id=row.case_id).count()
            d["evidence_count"] = ev_count
            result.append(d)
        return result
    finally:
        session.close()


def get_case(case_id: str) -> Optional[Dict[str, Any]]:
    """Fetch a single case by ID."""
    session = SessionFactory()
    try:
        row = session.query(CaseRecord).filter_by(case_id=case_id).first()
        return _case_to_dict(row) if row else None
    finally:
        session.close()


def update_case_status(case_id: str, status: str) -> None:
    session = SessionFactory()
    try:
        row = session.query(CaseRecord).filter_by(case_id=case_id).first()
        if row:
            row.status = status
            row.updated_at = _utcnow()
            session.commit()
    finally:
        session.close()


def delete_case(case_id: str) -> bool:
    session = SessionFactory()
    try:
        row = session.query(CaseRecord).filter_by(case_id=case_id).first()
        if not row:
            return False
        session.query(ChatMessageRecord).filter_by(case_id=case_id).delete()
        session.query(EvidenceRecord).filter_by(case_id=case_id).delete()
        session.delete(row)
        session.commit()
        return True
    finally:
        session.close()


def add_evidence_record(case_id: str, metadata: Dict[str, Any]) -> Dict[str, Any]:
    """Persist uploaded evidence metadata for a case."""
    session = SessionFactory()
    try:
        ev = EvidenceRecord(
            evidence_id=metadata["evidence_id"],
            case_id=case_id,
            original_filename=metadata["original_filename"],
            stored_filename=metadata["stored_filename"],
            media_type=metadata["media_type"],
            file_path=metadata["file_path"],
            size_bytes=metadata.get("size_bytes", 0),
        )
        session.add(ev)
        case = session.query(CaseRecord).filter_by(case_id=case_id).first()
        if case:
            case.updated_at = _utcnow()
        session.commit()
        session.refresh(ev)
        return _evidence_to_dict(ev)
    finally:
        session.close()


def get_evidence_item(case_id: str, evidence_id: str) -> Optional[Dict[str, Any]]:
    session = SessionFactory()
    try:
        ev = session.query(EvidenceRecord).filter_by(case_id=case_id, evidence_id=evidence_id).first()
        return _evidence_to_dict(ev) if ev else None
    finally:
        session.close()


def list_evidence(case_id: str) -> List[Dict[str, Any]]:
    session = SessionFactory()
    try:
        rows = session.query(EvidenceRecord).filter_by(case_id=case_id).order_by(EvidenceRecord.created_at.asc()).all()
        return [_evidence_to_dict(r) for r in rows]
    finally:
        session.close()


def _save_evidence_analysis(case_id: str, media_type: str, result: Dict[str, Any]) -> None:
    session = SessionFactory()
    try:
        ev_id = result.get("evidence_id")
        ev = None
        if ev_id:
            ev = session.query(EvidenceRecord).filter_by(case_id=case_id, evidence_id=ev_id).first()

        if ev:
            ev.analysis_json = json.dumps(result)
        else:
            # Create synthetic evidence record for direct transcript / API submissions
            new_id = ev_id or uuid.uuid4().hex[:12]
            result["evidence_id"] = new_id
            ev = EvidenceRecord(
                evidence_id=new_id,
                case_id=case_id,
                original_filename=result.get("filename", f"{media_type}_evidence"),
                stored_filename=result.get("filename", f"{media_type}_evidence"),
                media_type=media_type,
                file_path="",
                size_bytes=len(json.dumps(result)),
                analysis_json=json.dumps(result),
            )
            session.add(ev)

        case = session.query(CaseRecord).filter_by(case_id=case_id).first()
        if case:
            case.updated_at = _utcnow()
        session.commit()
    finally:
        session.close()


def save_image_analysis(case_id: str, result: Dict[str, Any]) -> None:
    _save_evidence_analysis(case_id, "image", result)


def save_audio_analysis(case_id: str, result: Dict[str, Any]) -> None:
    _save_evidence_analysis(case_id, "audio", result)


def save_video_analysis(case_id: str, result: Dict[str, Any]) -> None:
    _save_evidence_analysis(case_id, "video", result)


def save_fusion_result(case_id: str, fusion_data: Dict[str, Any]) -> None:
    session = SessionFactory()
    try:
        case = session.query(CaseRecord).filter_by(case_id=case_id).first()
        if case:
            case.fusion_json = json.dumps(fusion_data)
            case.status = "analyzed"
            case.updated_at = _utcnow()
            session.commit()
    finally:
        session.close()


def add_chat_message(case_id: str, role: str, content: str, citations: Optional[List[str]] = None) -> Dict[str, Any]:
    session = SessionFactory()
    try:
        msg = ChatMessageRecord(
            case_id=case_id,
            role=role,
            content=content,
            citations_json=json.dumps(citations or []),
        )
        session.add(msg)
        session.commit()
        session.refresh(msg)
        return {
            "id": msg.id,
            "case_id": msg.case_id,
            "role": msg.role,
            "content": msg.content,
            "citations": json.loads(msg.citations_json or "[]"),
            "created_at": msg.created_at.isoformat() if msg.created_at else None,
        }
    finally:
        session.close()


def get_chat_history(case_id: str) -> List[Dict[str, Any]]:
    session = SessionFactory()
    try:
        rows = session.query(ChatMessageRecord).filter_by(case_id=case_id).order_by(ChatMessageRecord.id.asc()).all()
        return [
            {
                "id": r.id,
                "case_id": r.case_id,
                "role": r.role,
                "content": r.content,
                "citations": json.loads(r.citations_json or "[]"),
                "created_at": r.created_at.isoformat() if r.created_at else None,
            }
            for r in rows
        ]
    finally:
        session.close()


def clear_chat_history(case_id: str) -> None:
    session = SessionFactory()
    try:
        session.query(ChatMessageRecord).filter_by(case_id=case_id).delete()
        session.commit()
    finally:
        session.close()


def get_case_bundle(case_id: str) -> Optional[Dict[str, Any]]:
    """Aggregate case metadata, evidence analyses, fusion intelligence, and chat history."""
    case = get_case(case_id)
    if not case:
        return None

    evidence = list_evidence(case_id)
    image_analyses = [e["analysis"] for e in evidence if e["media_type"] == "image" and e.get("analysis")]
    video_analyses = [e["analysis"] for e in evidence if e["media_type"] == "video" and e.get("analysis")]
    audio_analyses = [e["analysis"] for e in evidence if e["media_type"] == "audio" and e.get("analysis")]

    return {
        "case": case,
        "evidence": evidence,
        "image_analyses": image_analyses,
        "video_analyses": video_analyses,
        "audio_analyses": audio_analyses,
        "fusion": case.get("fusion", {}),
        "chat_history": get_chat_history(case_id),
    }
