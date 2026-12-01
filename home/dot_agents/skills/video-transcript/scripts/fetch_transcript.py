# /// script
# requires-python = ">=3.10"
# dependencies = ["youtube-transcript-api==1.2.5"]
# ///
"""Retrieve YouTube captions and preserve their provenance and timestamps."""
import argparse
import json
import re
from datetime import datetime, timezone
from pathlib import Path
from urllib.parse import parse_qs, urlparse
from youtube_transcript_api import YouTubeTranscriptApi


def video_id(value):
    if re.fullmatch(r"[A-Za-z0-9_-]{11}", value):
        return value
    u = urlparse(value)
    host = (u.hostname or "").lower()
    if u.scheme not in ("https", "http"):
        raise ValueError("Expected a YouTube URL or 11-character video ID")
    if host in ("youtu.be", "www.youtu.be"):
        candidate = u.path.strip("/")
    elif host in ("youtube.com", "www.youtube.com", "m.youtube.com", "music.youtube.com"):
        parts = u.path.strip("/").split("/")
        candidate = (parse_qs(u.query).get("v", [""])[0] if u.path == "/watch"
                     else parts[1] if len(parts) == 2 and parts[0] in ("shorts", "embed", "live") else "")
    else:
        raise ValueError("Unsupported host; use the fallback workflow for other video sites")
    if not re.fullmatch(r"[A-Za-z0-9_-]{11}", candidate):
        raise ValueError("Could not identify a single YouTube video")
    return candidate


def stamp(seconds):
    seconds = int(seconds)
    h, rem = divmod(seconds, 3600)
    m, s = divmod(rem, 60)
    return f"{h}:{m:02}:{s:02}" if h else f"{m:02}:{s:02}"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("url")
    parser.add_argument("--output-dir", type=Path, required=True)
    parser.add_argument("--languages", nargs="+", default=["en"])
    parser.add_argument("--title", default=None)
    parser.add_argument("--channel", default="Not retrieved")
    args = parser.parse_args()
    vid = video_id(args.url)
    # find_transcript prefers human captions over auto captions in the requested languages.
    selected = YouTubeTranscriptApi().list(vid).find_transcript(args.languages)
    fetched = selected.fetch()
    segments = fetched.to_raw_data()
    if not segments or not any(s["text"].strip() for s in segments):
        raise ValueError("Caption track is empty; no transcript saved")
    source = f"https://www.youtube.com/watch?v={vid}"
    metadata = {
        "video_id": vid, "source_url": source, "title": args.title or f"YouTube video {vid}",
        "channel": args.channel, "language": fetched.language, "language_code": fetched.language_code,
        "is_generated": fetched.is_generated, "method": "youtube-transcript-api (YouTube captions)",
        "retrieved_at": datetime.now(timezone.utc).isoformat(), "segments": segments,
    }
    args.output_dir.mkdir(parents=True, exist_ok=True)
    base = args.output_dir / vid
    base.with_suffix(".json").write_text(json.dumps(metadata, ensure_ascii=False, indent=2) + "\n")
    base.with_suffix(".txt").write_text("\n".join(s["text"] for s in segments) + "\n")
    kind = "Auto-generated captions; may contain transcription errors" if fetched.is_generated else "Human-provided captions"
    header = (f"# {metadata['title']}\n\nSource: {source}\n\nChannel: {args.channel}\n\n"
              f"Language: {fetched.language}\n\nTranscript: {kind}. Retrieved {metadata['retrieved_at']}. "
              "Claims in the video have not been independently verified. Caption wording is preserved.\n\n")
    lines = [f"[{stamp(s['start'])}]({source}&t={int(s['start'])}s) {s['text']}" for s in segments]
    base.with_suffix(".md").write_text(header + "\n\n".join(lines) + "\n")
    print(json.dumps({"video_id": vid, "segments": len(segments), "is_generated": fetched.is_generated,
                      "last_caption_end_seconds": max(s['start'] + s['duration'] for s in segments),
                      "files": [str(base.with_suffix(ext)) for ext in (".md", ".txt", ".json")]}))


if __name__ == "__main__":
    try:
        main()
    except Exception as exc:
        raise SystemExit(f"Transcript retrieval failed ({type(exc).__name__}): {exc}")
