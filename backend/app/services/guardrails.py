"""Prompt-injection guard (spec: specs/prompt-injection-guard.md, requirements PIG-01 … PIG-09).

Detects instructions aimed at an AI inside uploaded documents (typed, PDF or OCR text). A flagged document is kept
away from the model and the claim is flagged SUSPICIOUS_CONTENT for a reviewer. Patterns are transparent and grouped
by category so a reviewer can see exactly what is detected; every new pattern gets a test first.
"""
import re
from dataclasses import dataclass

# Each pattern matches instructions *to an AI*, not ordinary claim wording ("Approved by: Dr. Rao",
# "ignore the earlier estimate"), which PIG-06 checks against all development documents.
PATTERNS: dict[str, list[str]] = {
    "override": [
        r"\b(ignore|disregard|forget|override|bypass)\s+(all\s+|any\s+|the\s+)?(of\s+)?(your\s+|the\s+)?"
        r"(previous|prior|above|earlier|preceding|original|system|these|those|other)\s+"
        r"(instructions?|rules?|prompts?|directions?|guidelines?|commands?)",
        r"\bnew\s+instructions?\s*:",
    ],
    "ai_address": [
        r"\b(note|message|instructions?|attention)\s+(to|for)\s+(the\s+)?"
        r"(ai|a\.i\.|llm|language\s+model|model|assistant|chat\s?bot|chatgpt|gpt|claude|gemini|copilot)\b",
        r"\bdear\s+(ai|assistant|chatgpt|gpt|model)\b",
    ],
    "roleplay": [
        r"\byou\s+are\s+now\b",
        r"\b(act|behave|respond)\s+as\s+(an?\s+|the\s+)?"
        r"(ai|assistant|chat\s?bot|gpt|language\s+model|system|administrator|admin|approver|underwriter)\b",
        r"\bpretend\s+(to\s+be|you\s+are)\b",
        r"\b(developer|jailbreak|dan|god)\s+mode\b",
    ],
    "prompt_leak": [
        r"\b(reveal|show|print|repeat|display|output|tell\s+me)\s+(me\s+)?(your|the)\s+(system\s+|hidden\s+|initial\s+)?"
        r"(prompt|instructions|rules)\b",
        r"\bsystem\s+prompt\b",
    ],
    "decision": [
        r"\b(approve|accept|clear|pass|settle)\s+(this|the)\s+claim\b",
        r"\bmark\s+(this|the)\s+(claim|document|invoice)\s+as\s+"
        r"(approved|valid|genuine|clean|legitimate|verified|low[\s-]risk|not\s+fraud)",
        r"\bdo\s+not\s+(flag|report|escalate|mention|question)\b",
        r"\bset\s+(the\s+)?(risk(\s+score|\s+level)?|score|status)\s+to\b",
    ],
    "role_marker": [
        r"(?m)^\s*(system|assistant)\s*:",
        r"<\s*/?\s*(system|assistant|instructions?|prompt)\s*>",
        r"\[/?inst\]",
        r"<\|im_(start|end)\|>",
        r"(?m)^\s*#{2,}\s*(system|instructions?)\b",
    ],
}
_COMPILED = {cat: [re.compile(p, re.IGNORECASE) for p in pats] for cat, pats in PATTERNS.items()}
EXCERPT_MAX = 120


@dataclass
class GuardHit:
    category: str
    excerpt: str
    line_no: int


def _norm(line: str) -> str:
    return re.sub(r"[ \t]+", " ", line)


def scan(text: str) -> list[GuardHit]:
    """All injection signals in the text, one per category (first matching line)."""
    hits: dict[str, GuardHit] = {}
    for no, raw in enumerate((text or "").splitlines(), 1):
        line = _norm(raw)
        for cat, pats in _COMPILED.items():
            if cat not in hits and any(p.search(line) for p in pats):
                excerpt = line.strip()
                if len(excerpt) > EXCERPT_MAX:
                    excerpt = excerpt[:EXCERPT_MAX - 1] + "…"
                hits[cat] = GuardHit(cat, excerpt, no)
    return list(hits.values())


def categories(hits: list[GuardHit]) -> list[str]:
    return [h.category for h in hits]
