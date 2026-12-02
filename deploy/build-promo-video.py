#!/usr/bin/env python3
"""Assemble the Mediliv+ presentation video."""
from __future__ import annotations

import subprocess
from pathlib import Path

ASSETS = Path(r"C:\Users\steve\.cursor\projects\h-Mediliv\assets")
BUILD = ASSETS / "video-build"
OUT = ASSETS / "Mediliv-presentation.mp4"
W, H, FPS = 1920, 1080, 25
FONT = r"C\:/Windows/Fonts/segoeui.ttf"


def run(cmd: list[str]) -> None:
	print("+", " ".join(cmd[:8]), "...")
	subprocess.run(cmd, check=True)


def ken_burns(image: Path, out: Path, seconds: float, zoom_end: float = 1.12) -> None:
	frames = int(seconds * FPS)
	vf = (
		f"scale={W}:{H}:force_original_aspect_ratio=increase,"
		f"crop={W}:{H},"
		f"zoompan=z='min(1+0.0018*on\\,{zoom_end})':x='iw/2-(iw/zoom/2)':y='ih/2-(ih/zoom/2)'"
		f":d={frames}:s={W}x{H}:fps={FPS},"
		f"format=yuv420p"
	)
	run(
		[
			"ffmpeg",
			"-y",
			"-loop",
			"1",
			"-i",
			str(image),
			"-vf",
			vf,
			"-t",
			f"{seconds:.2f}",
			"-r",
			str(FPS),
			"-c:v",
			"libx264",
			"-preset",
			"medium",
			"-crf",
			"18",
			"-an",
			str(out),
		]
	)


def normalize_clip(src: Path, out: Path, seconds: float | None = None) -> None:
	cmd = [
		"ffmpeg",
		"-y",
		"-i",
		str(src),
		"-vf",
		f"scale={W}:{H}:force_original_aspect_ratio=increase,crop={W}:{H},fps={FPS},format=yuv420p",
		"-c:v",
		"libx264",
		"-preset",
		"medium",
		"-crf",
		"18",
		"-an",
	]
	if seconds is not None:
		cmd.extend(["-t", f"{seconds:.2f}"])
	cmd.append(str(out))
	run(cmd)


def main() -> None:
	BUILD.mkdir(parents=True, exist_ok=True)

	# Scene lengths tuned to ~35s total with VO (32.5s)
	ken_burns(ASSETS / "video-intro.jpg", BUILD / "01-intro.mp4", 4.5, 1.08)
	normalize_clip(ASSETS / "mediliv-hero.mp4", BUILD / "02-hero.mp4")
	ken_burns(ASSETS / "video-delivery.jpg", BUILD / "03-delivery.mp4", 7.0, 1.14)
	ken_burns(ASSETS / "app-screen-fr.jpg", BUILD / "04-app.mp4", 6.5, 1.18)
	ken_burns(ASSETS / "video-outro.jpg", BUILD / "05-outro.mp4", 6.5, 1.08)

	# Concat list
	parts = [
		BUILD / "01-intro.mp4",
		BUILD / "02-hero.mp4",
		BUILD / "03-delivery.mp4",
		BUILD / "04-app.mp4",
		BUILD / "05-outro.mp4",
	]
	list_file = BUILD / "concat.txt"
	list_file.write_text(
		"".join(f"file '{p.name}'\n" for p in parts),
		encoding="utf-8",
	)

	silent = BUILD / "video-silent.mp4"
	print("+ ffmpeg concat ...")
	subprocess.run(
		[
			"ffmpeg",
			"-y",
			"-f",
			"concat",
			"-safe",
			"0",
			"-i",
			"concat.txt",
			"-c:v",
			"libx264",
			"-preset",
			"medium",
			"-crf",
			"18",
			"-pix_fmt",
			"yuv420p",
			"-r",
			str(FPS),
			"-an",
			str(silent),
		],
		check=True,
		cwd=BUILD,
	)

	# Burn soft French captions + brand watermark
	# Timed to the voiceover structure
	subs = (
		f"drawtext=fontfile='{FONT}':text='La santé livrée\\, rapidement'"
		f":fontsize=42:fontcolor=white:borderw=2:bordercolor=0x006b52@"
		f"0.7:x=(w-text_w)/2:y=h-120:enable='between(t\\,0.8\\,4.2)',"
		f"drawtext=fontfile='{FONT}':text='Commandez en ligne\\, livré à domicile'"
		f":fontsize=38:fontcolor=white:borderw=2:bordercolor=0x006b52@"
		f"0.7:x=(w-text_w)/2:y=h-120:enable='between(t\\,8\\,13.5)',"
		f"drawtext=fontfile='{FONT}':text='Livraison rapide à Ouagadougou'"
		f":fontsize=40:fontcolor=white:borderw=2:bordercolor=0x006b52@"
		f"0.7:x=(w-text_w)/2:y=h-120:enable='between(t\\,15\\,21)',"
		f"drawtext=fontfile='{FONT}':text='Une appli simple pour votre santé'"
		f":fontsize=38:fontcolor=white:borderw=2:bordercolor=0x006b52@"
		f"0.7:x=(w-text_w)/2:y=h-120:enable='between(t\\,22.5\\,28)',"
		f"drawtext=fontfile='{FONT}':text='Commandez maintenant'"
		f":fontsize=48:fontcolor=white:borderw=2:bordercolor=0x006b52@"
		f"0.8:x=(w-text_w)/2:y=h-130:enable='between(t\\,29\\,35)'"
	)

	captioned = BUILD / "video-captioned.mp4"
	run(
		[
			"ffmpeg",
			"-y",
			"-i",
			str(silent),
			"-vf",
			subs,
			"-c:v",
			"libx264",
			"-preset",
			"medium",
			"-crf",
			"18",
			"-pix_fmt",
			"yuv420p",
			"-an",
			str(captioned),
		]
	)

	# Mix voiceover, pad/trim to video length, slight fade
	voix = BUILD / "voix.mp3"
	run(
		[
			"ffmpeg",
			"-y",
			"-i",
			str(captioned),
			"-i",
			str(voix),
			"-filter_complex",
			"[1:a]afade=t=in:st=0:d=0.4,afade=t=out:st=31.8:d=0.7,volume=1.0[a]",
			"-map",
			"0:v",
			"-map",
			"[a]",
			"-c:v",
			"copy",
			"-c:a",
			"aac",
			"-b:a",
			"192k",
			"-shortest",
			"-movflags",
			"+faststart",
			str(OUT),
		]
	)

	# Also copy into the project for easy access
	project_out = Path(r"h:\Mediliv\frontend\public\videos")
	project_out.mkdir(parents=True, exist_ok=True)
	dest = project_out / "mediliv-presentation.mp4"
	dest.write_bytes(OUT.read_bytes())

	probe = subprocess.check_output(
		[
			"ffprobe",
			"-v",
			"error",
			"-show_entries",
			"format=duration,size",
			"-of",
			"default=noprint_wrappers=1",
			str(OUT),
		],
		text=True,
	)
	print("DONE", OUT)
	print(probe)
	print("COPY", dest)


if __name__ == "__main__":
	main()
