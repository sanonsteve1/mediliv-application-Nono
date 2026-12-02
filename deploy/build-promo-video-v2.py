#!/usr/bin/env python3
"""Build Mediliv+ presentation v2: ~60s 16:9 + 9:16 vertical, with music."""
from __future__ import annotations

import subprocess
from pathlib import Path

ASSETS = Path(r"C:\Users\steve\.cursor\projects\h-Mediliv\assets")
BUILD = ASSETS / "video-build"
OUT16 = ASSETS / "Mediliv-presentation-60s.mp4"
OUT916 = ASSETS / "Mediliv-presentation-reels.mp4"
PROJECT = Path(r"h:\Mediliv\frontend\public\videos")
FONT = r"C\:/Windows/Fonts/segoeui.ttf"
FPS = 25


def run(cmd: list[str], cwd: Path | None = None) -> None:
	print("+", " ".join(str(c) for c in cmd[:10]), "...")
	subprocess.run(cmd, check=True, cwd=cwd)


def ken_burns(image: Path, out: Path, seconds: float, w: int, h: int, zoom_end: float = 1.12) -> None:
	frames = int(seconds * FPS)
	vf = (
		f"scale={w}:{h}:force_original_aspect_ratio=increase,"
		f"crop={w}:{h},"
		f"zoompan=z='min(1+0.0015*on\\,{zoom_end})':x='iw/2-(iw/zoom/2)':y='ih/2-(ih/zoom/2)'"
		f":d={frames}:s={w}x{h}:fps={FPS},format=yuv420p"
	)
	run(
		[
			"ffmpeg", "-y", "-loop", "1", "-i", str(image),
			"-vf", vf, "-t", f"{seconds:.2f}", "-r", str(FPS),
			"-c:v", "libx264", "-preset", "medium", "-crf", "18", "-an", str(out),
		]
	)


def normalize_clip(src: Path, out: Path, w: int, h: int) -> None:
	run(
		[
			"ffmpeg", "-y", "-i", str(src),
			"-vf", f"scale={w}:{h}:force_original_aspect_ratio=increase,crop={w}:{h},fps={FPS},format=yuv420p",
			"-c:v", "libx264", "-preset", "medium", "-crf", "18", "-an", str(out),
		]
	)


def concat(parts: list[Path], out: Path) -> None:
	list_file = BUILD / "concat-v2.txt"
	list_file.write_text("".join(f"file '{p.name}'\n" for p in parts), encoding="utf-8")
	run(
		[
			"ffmpeg", "-y", "-f", "concat", "-safe", "0", "-i", "concat-v2.txt",
			"-c:v", "libx264", "-preset", "medium", "-crf", "18",
			"-pix_fmt", "yuv420p", "-r", str(FPS), "-an", str(out),
		],
		cwd=BUILD,
	)


def captions(w: int) -> str:
	fs = 42 if w >= 1080 else 36
	fs_cta = 48 if w >= 1080 else 40
	y = "h-140" if w >= 1080 else "h-180"
	return (
		f"drawtext=fontfile='{FONT}':text='La santé livrée\\, rapidement'"
		f":fontsize={fs}:fontcolor=white:borderw=2:bordercolor=0x006b52@0.75"
		f":x=(w-text_w)/2:y={y}:enable='between(t\\,0.5\\,5)',"
		f"drawtext=fontfile='{FONT}':text='Votre parapharmacie en ligne'"
		f":fontsize={fs}:fontcolor=white:borderw=2:bordercolor=0x006b52@0.75"
		f":x=(w-text_w)/2:y={y}:enable='between(t\\,6\\,12)',"
		f"drawtext=fontfile='{FONT}':text='Commandez en quelques clics'"
		f":fontsize={fs}:fontcolor=white:borderw=2:bordercolor=0x006b52@0.75"
		f":x=(w-text_w)/2:y={y}:enable='between(t\\,13\\,20)',"
		f"drawtext=fontfile='{FONT}':text='Livraison rapide à Ouagadougou'"
		f":fontsize={fs}:fontcolor=white:borderw=2:bordercolor=0x006b52@0.75"
		f":x=(w-text_w)/2:y={y}:enable='between(t\\,22\\,32)',"
		f"drawtext=fontfile='{FONT}':text='Produits authentiques · Assistance 7j/7'"
		f":fontsize={fs - 2}:fontcolor=white:borderw=2:bordercolor=0x006b52@0.75"
		f":x=(w-text_w)/2:y={y}:enable='between(t\\,34\\,44)',"
		f"drawtext=fontfile='{FONT}':text='Commandez maintenant'"
		f":fontsize={fs_cta}:fontcolor=white:borderw=2:bordercolor=0x006b52@0.85"
		f":x=(w-text_w)/2:y={y}:enable='gte(t\\,48)'"
	)


def mix_audio(video: Path, out: Path, vo_end: float = 55.0) -> None:
	# Voice + soft music bed
	run(
		[
			"ffmpeg", "-y",
			"-i", str(video),
			"-i", str(BUILD / "voix60.mp3"),
			"-stream_loop", "-1", "-i", str(BUILD / "music.mp3"),
			"-filter_complex",
			(
				f"[1:a]afade=t=in:st=0:d=0.35,afade=t=out:st={vo_end - 0.8}:d=0.8,volume=1.15[vo];"
				f"[2:a]volume=0.12,afade=t=in:st=0:d=1.2,afade=t=out:st={vo_end - 1.2}:d=1.2[bg];"
				f"[vo][bg]amix=inputs=2:duration=first:dropout_transition=2[a]"
			),
			"-map", "0:v", "-map", "[a]",
			"-c:v", "copy", "-c:a", "aac", "-b:a", "192k",
			"-shortest", "-movflags", "+faststart", str(out),
		]
	)


def build(aspect: str) -> Path:
	if aspect == "16:9":
		w, h = 1920, 1080
		prefix = "w16"
		final = OUT16
	else:
		w, h = 1080, 1920
		prefix = "w91"
		final = OUT916

	# Scene timing ~58s to match VO
	ken_burns(ASSETS / "video-intro.jpg", BUILD / f"{prefix}-01.mp4", 5.5, w, h, 1.08)
	normalize_clip(ASSETS / "mediliv-hero.mp4", BUILD / f"{prefix}-02.mp4", w, h)
	ken_burns(ASSETS / "app-screen-fr.jpg", BUILD / f"{prefix}-03.mp4", 8.0, w, h, 1.2)
	ken_burns(ASSETS / "video-delivery.jpg", BUILD / f"{prefix}-04.mp4", 9.0, w, h, 1.14)
	ken_burns(ASSETS / "video-receive.jpg", BUILD / f"{prefix}-05.mp4", 8.5, w, h, 1.1)
	ken_burns(ASSETS / "landing-icons.png", BUILD / f"{prefix}-06.mp4", 8.0, w, h, 1.06)
	ken_burns(ASSETS / "video-outro.jpg", BUILD / f"{prefix}-07.mp4", 8.5, w, h, 1.08)

	parts = [BUILD / f"{prefix}-{i:02d}.mp4" for i in range(1, 8)]
	# hero may be ~10s; total may exceed — that's fine with -shortest on audio
	silent = BUILD / f"{prefix}-silent.mp4"
	concat(parts, silent)

	captioned = BUILD / f"{prefix}-captioned.mp4"
	run(
		[
			"ffmpeg", "-y", "-i", str(silent),
			"-vf", captions(w),
			"-c:v", "libx264", "-preset", "medium", "-crf", "18",
			"-pix_fmt", "yuv420p", "-an", str(captioned),
		]
	)

	mix_audio(captioned, final)
	return final


def main() -> None:
	BUILD.mkdir(parents=True, exist_ok=True)
	PROJECT.mkdir(parents=True, exist_ok=True)

	out16 = build("16:9")
	out916 = build("9:16")

	(PROJECT / "mediliv-presentation-60s.mp4").write_bytes(out16.read_bytes())
	(PROJECT / "mediliv-presentation-reels.mp4").write_bytes(out916.read_bytes())

	for p in (out16, out916):
		info = subprocess.check_output(
			["ffprobe", "-v", "error", "-show_entries", "format=duration,size", "-of", "default=noprint_wrappers=1", str(p)],
			text=True,
		)
		print("DONE", p)
		print(info)


if __name__ == "__main__":
	main()
