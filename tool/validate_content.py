#!/usr/bin/env python3
"""Validate the offline Persian encyclopedia JSON and its cross references."""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
source = ROOT / "assets/content/encyclopedia_fa.json"
data = json.loads(source.read_text(encoding="utf-8"))
assert data.get("version") == 2, "Unsupported content version"
categories = data.get("categories")
assert isinstance(categories, list) and len(categories) == 8, "Expected exactly 8 categories"
category_ids = set()
question_ids = set()
questions = []
for category in categories:
    cid = category["id"]
    assert cid not in category_ids, f"Duplicate category id: {cid}"
    category_ids.add(cid)
    assert category.get("title", "").strip(), f"Missing category title: {cid}"
    entries = category.get("questions")
    assert isinstance(entries, list) and len(entries) == 15, f"{cid} must contain 15 questions"
    for item in entries:
        qid = item["id"]
        assert qid not in question_ids, f"Duplicate question id: {qid}"
        question_ids.add(qid)
        assert item.get("question", "").strip(), f"Empty question: {qid}"
        assert item.get("answer", "").strip(), f"Empty answer: {qid}"
        assert isinstance(item.get("related", []), list), f"Invalid related list: {qid}"
        quiz = item.get("quiz")
        assert isinstance(quiz, dict), f"Missing quiz block: {qid}"
        assert quiz.get("prompt", "").strip(), f"Empty quiz prompt: {qid}"
        options = [quiz.get("correct", "")] + list(quiz.get("wrong", []))
        assert len(options) == 4 and all(o.strip() for o in options), f"{qid} needs 1 correct + 3 wrong options"
        assert len(set(options)) == 4, f"{qid} has duplicate options"
        questions.append(item)
assert len(question_ids) == 120, f"Expected 120 questions, got {len(question_ids)}"
for item in questions:
    for related_id in item.get("related", []):
        assert related_id in question_ids, f"{item['id']} references unknown question {related_id}"
print(f"Validated {len(category_ids)} categories and {len(question_ids)} questions.")
