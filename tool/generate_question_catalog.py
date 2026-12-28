#!/usr/bin/env python3
"""Generate native question catalogs from the canonical Flutter JSON asset."""
from __future__ import annotations

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CATALOG = ROOT / "assets/data/life_coach_questions.json"
questions = json.loads(CATALOG.read_text(encoding="utf-8"))
if len(questions) != 62:
    raise SystemExit(f"Expected exactly 62 questions, found {len(questions)}")
ids = [item["id"] for item in questions]
if len(set(ids)) != len(ids):
    raise SystemExit("Question IDs must be unique")

def swift_string(value: str) -> str:
    return json.dumps(value, ensure_ascii=False)

swift_rows = []
for q in questions:
    context = q.get("context", {})
    swift_rows.append(
        "        CoachQuestion(id: %s, category: %s, en: %s, uk: %s, contextEn: %s, contextUk: %s)"
        % (swift_string(q["id"]), swift_string(q["category"]), swift_string(q["en"]),
           swift_string(q["uk"]), swift_string(context.get("en", "")),
           swift_string(context.get("uk", "")))
    )
swift = """// GENERATED from assets/data/life_coach_questions.json. Do not edit by hand.
import Foundation

struct CoachQuestion: Identifiable {
    let id: String
    let category: String
    let en: String
    let uk: String
    let contextEn: String
    let contextUk: String

    func text(language: String) -> String { language == "uk" ? uk : en }
    func context(language: String) -> String? {
        let value = language == "uk" ? contextUk : contextEn
        return value.isEmpty ? nil : value
    }
}

enum QuestionCatalog {
    static let all: [CoachQuestion] = [
""" + ",\n".join(swift_rows) + """
    ]
    static func question(id: String) -> CoachQuestion? {
        all.first { $0.id == id }
    }
}
"""
kt_rows = []
for q in questions:
    context = q.get("context", {})
    kt_rows.append(
        "        CoachQuestion(%s, %s, %s, %s, %s, %s)"
        % (swift_string(q["id"]), swift_string(q["category"]), swift_string(q["en"]),
           swift_string(q["uk"]), swift_string(context.get("en", "")),
           swift_string(context.get("uk", "")))
    )
kotlin = """// GENERATED from assets/data/life_coach_questions.json. Do not edit by hand.
package com.turskyi.lifecoach

data class CoachQuestion(
    val id: String,
    val category: String,
    val en: String,
    val uk: String,
    val contextEn: String,
    val contextUk: String,
) {
    fun text(language: String): String = if (language == "uk") uk else en
    fun context(language: String): String? =
        (if (language == "uk") contextUk else contextEn).takeIf { it.isNotEmpty() }
}

object QuestionCatalog {
    val all: List<CoachQuestion> = listOf(
""" + ",\n".join(kt_rows) + """
    )
    fun question(id: String): CoachQuestion? = all.firstOrNull { it.id == id }
}
"""
outputs = {
    ROOT / "ios/QuestionWidget/QuestionCatalog.swift": swift,
    ROOT / "macos/QuestionWidget/QuestionCatalog.swift": swift,
    ROOT / "android/app/src/main/kotlin/com/turskyi/lifecoach/QuestionCatalog.kt": kotlin,
}
for path, content in outputs.items():
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(content, encoding="utf-8")
print(f"Generated {len(questions)} questions into {len(outputs)} native catalogs.")
