"""
Model loader for RT-DETR, CLIP, BLIP-2, SAM, and Whisper.
Supports local GPU/CPU PyTorch transformer models with fast deterministic fallback
when offline, in lightweight mode, or when heavy weights are not cached locally.
"""
from typing import Dict, Any
from config import MODEL_CONFIG
from utils.logger import setup_logger

try:
    import torch
except ImportError:
    torch = None

logger = setup_logger("model_loader")

_MODEL_CACHE: Dict[str, Any] = {}


def _get_device() -> str:
    if torch is not None and torch.cuda.is_available():
        return "cuda"
    return "cpu"


def _allow_remote_hf_downloads() -> bool:
    mode = MODEL_CONFIG.get("mode", "auto")
    if mode == "lightweight":
        return False
    if mode == "full":
        return True
    # In 'auto' mode, only load HuggingFace weights if explicitly preloaded or already cached locally
    return False


def load_rt_detr_model() -> Dict[str, Any]:
    """Load RT-DETR object detection model or lightweight OpenCV/Torch fallback."""
    if "rt_detr" in _MODEL_CACHE:
        return _MODEL_CACHE["rt_detr"]

    device = _get_device()
    if _allow_remote_hf_downloads() or MODEL_CONFIG.get("mode") == "full":
        try:
            from transformers import RTDetrForObjectDetection, RTDetrImageProcessor
            model_id = MODEL_CONFIG["rt_detr"]["model_id"]
            processor = RTDetrImageProcessor.from_pretrained(model_id)
            model = RTDetrForObjectDetection.from_pretrained(model_id).to(device)
            model.eval()
            bundle = {"mode": "transformers", "processor": processor, "model": model, "device": device}
            _MODEL_CACHE["rt_detr"] = bundle
            logger.info("Loaded RT-DETR model (%s) on %s", model_id, device)
            return bundle
        except Exception as exc:
            logger.warning("RT-DETR HF load failed (%s); falling back to local CV detector.", exc)

    bundle = {"mode": "heuristic_cv", "device": device}
    _MODEL_CACHE["rt_detr"] = bundle
    logger.info("Initialized RT-DETR local CV detector on %s", device)
    return bundle


def load_clip_model() -> Dict[str, Any]:
    """Load CLIP scene classification model or lightweight visual descriptor fallback."""
    if "clip" in _MODEL_CACHE:
        return _MODEL_CACHE["clip"]

    device = _get_device()
    if _allow_remote_hf_downloads() or MODEL_CONFIG.get("mode") == "full":
        try:
            from transformers import CLIPModel, CLIPProcessor
            model_id = MODEL_CONFIG["clip"]["model_id"]
            processor = CLIPProcessor.from_pretrained(model_id)
            model = CLIPModel.from_pretrained(model_id).to(device)
            model.eval()
            bundle = {"mode": "transformers", "processor": processor, "model": model, "device": device}
            _MODEL_CACHE["clip"] = bundle
            logger.info("Loaded CLIP model (%s) on %s", model_id, device)
            return bundle
        except Exception as exc:
            logger.warning("CLIP HF load failed (%s); falling back to local scene classifier.", exc)

    bundle = {"mode": "heuristic_cv", "device": device}
    _MODEL_CACHE["clip"] = bundle
    logger.info("Initialized CLIP local scene classifier on %s", device)
    return bundle


def load_blip2_model() -> Dict[str, Any]:
    """Load Image Captioning model (BLIP-2, BLIP, GIT, or Florence) or structured fallback."""
    if "blip2" in _MODEL_CACHE:
        return _MODEL_CACHE["blip2"]

    device = _get_device()
    backend_choice = MODEL_CONFIG["blip2"].get("backend", "blip2")
    if _allow_remote_hf_downloads() or MODEL_CONFIG.get("mode") == "full":
        try:
            if backend_choice == "git":
                from transformers import AutoProcessor, AutoModelForCausalLM
                model_id = MODEL_CONFIG["blip2"]["git_model_id"]
                processor = AutoProcessor.from_pretrained(model_id)
                model = AutoModelForCausalLM.from_pretrained(model_id).to(device)
            elif backend_choice == "blip":
                from transformers import BlipProcessor, BlipForConditionalGeneration
                model_id = MODEL_CONFIG["blip2"]["blip_model_id"]
                processor = BlipProcessor.from_pretrained(model_id)
                model = BlipForConditionalGeneration.from_pretrained(model_id).to(device)
            elif backend_choice == "florence":
                from transformers import AutoProcessor, AutoModelForCausalLM
                model_id = MODEL_CONFIG["blip2"]["florence_model_id"]
                processor = AutoProcessor.from_pretrained(model_id, trust_remote_code=True)
                model = AutoModelForCausalLM.from_pretrained(model_id, trust_remote_code=True).to(device)
            else:
                from transformers import Blip2Processor, Blip2ForConditionalGeneration
                model_id = MODEL_CONFIG["blip2"]["model_id"]
                processor = Blip2Processor.from_pretrained(model_id)
                model = Blip2ForConditionalGeneration.from_pretrained(model_id).to(device)

            model.eval()
            bundle = {"mode": "transformers", "backend": backend_choice, "processor": processor, "model": model, "device": device}
            _MODEL_CACHE["blip2"] = bundle
            logger.info("Loaded captioning model %s (%s) on %s", backend_choice, model_id, device)
            return bundle
        except Exception as exc:
            logger.warning("Captioning model HF load failed (%s); falling back to structured captioner.", exc)

    bundle = {"mode": "heuristic_cv", "backend": "structured_cv", "device": device}
    _MODEL_CACHE["blip2"] = bundle
    logger.info("Initialized structured scene captioner on %s", device)
    return bundle


def load_sam_model() -> Dict[str, Any]:
    """Load Segment-Anything (SAM) model or contour/GrabCut mask fallback."""
    if "sam" in _MODEL_CACHE:
        return _MODEL_CACHE["sam"]

    device = _get_device()
    if _allow_remote_hf_downloads() or MODEL_CONFIG.get("mode") == "full":
        try:
            from transformers import SamModel, SamProcessor
            model_id = MODEL_CONFIG["sam"]["model_id"]
            processor = SamProcessor.from_pretrained(model_id)
            model = SamModel.from_pretrained(model_id).to(device)
            model.eval()
            bundle = {"mode": "transformers", "processor": processor, "model": model, "device": device}
            _MODEL_CACHE["sam"] = bundle
            logger.info("Loaded SAM model (%s) on %s", model_id, device)
            return bundle
        except Exception as exc:
            logger.warning("SAM HF load failed (%s); falling back to OpenCV segmentation.", exc)

    bundle = {"mode": "heuristic_cv", "device": device}
    _MODEL_CACHE["sam"] = bundle
    logger.info("Initialized SAM OpenCV segmentation fallback on %s", device)
    return bundle


def load_whisper_model() -> Dict[str, Any]:
    """Load OpenAI Whisper model or acoustic/metadata fallback."""
    if "whisper" in _MODEL_CACHE:
        return _MODEL_CACHE["whisper"]

    device = _get_device()
    if _allow_remote_hf_downloads() or MODEL_CONFIG.get("mode") == "full":
        try:
            import whisper
            size = MODEL_CONFIG["whisper"]["model_size"]
            model = whisper.load_model(size, device=device)
            bundle = {"mode": "whisper", "model": model, "device": device}
            _MODEL_CACHE["whisper"] = bundle
            logger.info("Loaded Whisper (%s) on %s", size, device)
            return bundle
        except Exception as exc:
            logger.warning("Whisper load failed (%s); falling back to acoustic/DSP analyzer.", exc)

    bundle = {"mode": "heuristic_audio", "device": device}
    _MODEL_CACHE["whisper"] = bundle
    logger.info("Initialized Whisper acoustic fallback on %s", device)
    return bundle


def preload_models() -> Dict[str, str]:
    """Preload all configured AI models and return their active backend modes."""
    status = {
        "rt_detr": load_rt_detr_model()["mode"],
        "clip": load_clip_model()["mode"],
        "blip2": load_blip2_model()["mode"],
        "sam": load_sam_model()["mode"],
        "whisper": load_whisper_model()["mode"],
    }
    logger.info("Model preload complete: %s", status)
    return status
