"""One-off helper used to generate the article's illustrative hero images via
Gemini 2.5 Flash Image on Vertex AI. Not part of the deployment pipeline --
this is a documentation/authoring tool, kept here for reproducibility.

Usage:
    python3 scripts/generate_hero_images.py
"""

import base64
import json
import os
import subprocess

import requests

PROJECT_ID = os.environ.get("PROJECT_ID", "carljohantireus-sbx-a884")
REGION = os.environ.get("REGION", "europe-west1")
MODEL = "gemini-2.5-flash-image"
OUT_DIR = os.path.join(os.path.dirname(__file__), "..", "images")

PROMPTS = {
    "hero-banner": (
        "A minimalist flat-vector illustration of a small friendly robot "
        "character stepping between three clean geometric cloud platforms, "
        "Google Material color palette of blue red yellow and green, lots "
        "of white negative space, modern tech blog hero banner style, no "
        "text, no words, no letters"
    ),
    "concierge-illustration": (
        "A minimalist flat-vector illustration of a small friendly robot "
        "concierge character at a hotel-style desk, holding a bright sun "
        "icon in one hand and a clock icon in the other, Google Material "
        "color palette of blue red yellow and green, lots of white "
        "negative space, clean modern tech illustration style, no text, "
        "no words, no letters"
    ),
    "sandbox-illustration": (
        "A minimalist flat-vector illustration of several small identical "
        "robot characters each standing inside their own separate glass "
        "capsule or bubble on a grid of platforms, conveying isolation and "
        "containment, Google Material color palette of blue red yellow and "
        "green, lots of white negative space, clean modern tech "
        "illustration style, no text, no words, no letters"
    ),
}


def access_token() -> str:
    return subprocess.check_output(
        ["gcloud", "auth", "print-access-token"], text=True
    ).strip()


def generate(name: str, prompt: str) -> None:
    url = (
        f"https://{REGION}-aiplatform.googleapis.com/v1/projects/"
        f"{PROJECT_ID}/locations/{REGION}/publishers/google/models/{MODEL}:generateContent"
    )
    body = {
        "contents": {"role": "USER", "parts": [{"text": prompt}]},
        "generationConfig": {
            "responseModalities": ["TEXT", "IMAGE"],
            "imageConfig": {"aspectRatio": "16:9"},
        },
    }
    resp = requests.post(
        url,
        headers={
            "Authorization": f"Bearer {access_token()}",
            "Content-Type": "application/json",
        },
        data=json.dumps(body),
        timeout=120,
    )
    resp.raise_for_status()
    data = resp.json()
    for part in data["candidates"][0]["content"]["parts"]:
        if "inlineData" in part:
            out_path = os.path.join(OUT_DIR, f"{name}.png")
            with open(out_path, "wb") as f:
                f.write(base64.b64decode(part["inlineData"]["data"]))
            print(f"Saved {out_path}")
            return
    raise RuntimeError(f"No image returned for prompt '{name}'")


if __name__ == "__main__":
    os.makedirs(OUT_DIR, exist_ok=True)
    for name, prompt in PROMPTS.items():
        generate(name, prompt)
