#!/usr/bin/env python3
"""
ung-ung (웅웅) sound generator
Produces: kick.wav, hihat.wav, clap.wav, synth.wav
Output: ../assets/sounds/

Requirements: pip install numpy scipy soundfile
Run from project root: python3 scripts/generate_sounds.py
"""

import numpy as np
import soundfile as sf
import scipy.signal as sig
from pathlib import Path
import sys

SR = 44100
OUTPUT_DIR = Path(__file__).parent.parent / "assets" / "sounds"


def save(name: str, signal: np.ndarray):
    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)
    path = OUTPUT_DIR / name
    # Normalize to 90% of max to avoid clipping
    peak = np.max(np.abs(signal))
    if peak > 0:
        signal = signal / peak * 0.90
    sf.write(str(path), signal.astype(np.float32), SR)
    duration_ms = len(signal) / SR * 1000
    print(f"  {name:<14} {duration_ms:>6.0f}ms  peak={np.max(np.abs(signal)):.3f}")


# ─────────────────────────────────────────────────────────────────────────────
# KICK DRUM — 808-style
# Sine with exponential frequency sweep + noise transient
# ─────────────────────────────────────────────────────────────────────────────
def make_kick():
    dur = 0.75
    n = int(SR * dur)
    t = np.linspace(0, dur, n, endpoint=False)

    # Pitch envelope: 180 Hz → 35 Hz with exponential decay
    start_f, end_f = 180.0, 35.0
    freq = start_f * np.exp(np.log(end_f / start_f) * np.clip(t / 0.18, 0, 1) * 5)
    freq = np.clip(freq, end_f, start_f)

    # Accumulate phase to avoid phase discontinuities
    phase = 2 * np.pi * np.cumsum(freq) / SR
    body = np.sin(phase)

    # Amplitude envelope: sharp attack (1.5ms), long exponential decay
    amp = np.exp(-6.5 * t)
    amp[:int(0.0015 * SR)] = np.linspace(0, 1, int(0.0015 * SR))

    # Noise click transient (first 6ms) for punch
    click_n = int(0.006 * SR)
    noise = np.random.randn(n)
    # High-pass click at 2kHz for crispness
    b, a = sig.butter(2, 2000 / (SR / 2), btype='high')
    noise_hp = sig.lfilter(b, a, noise)
    click_env = np.exp(-t / 0.006) * (t < 0.006)
    click = noise_hp * click_env * 0.4

    # Sub body: additional sine at 2× frequency for body definition
    sub = np.sin(phase * 0.5) * np.exp(-t * 4) * 0.15

    kick = body * amp + click + sub
    return kick


# ─────────────────────────────────────────────────────────────────────────────
# HI-HAT — closed metallic
# Bandpass filtered white noise, very short decay
# ─────────────────────────────────────────────────────────────────────────────
def make_hihat():
    dur = 0.10
    n = int(SR * dur)
    t = np.linspace(0, dur, n, endpoint=False)

    noise = np.random.randn(n)

    # Multi-band filter for metallic character
    # High metallic band: 8kHz–14kHz
    b1, a1 = sig.butter(4, [8000 / (SR / 2), 14000 / (SR / 2)], btype='band')
    metal = sig.lfilter(b1, a1, noise)

    # Body band: 3kHz–6kHz
    b2, a2 = sig.butter(2, [3000 / (SR / 2), 6000 / (SR / 2)], btype='band')
    body = sig.lfilter(b2, a2, noise) * 0.25

    combined = metal + body

    # Very short decay (closed hat)
    amp = np.exp(-60.0 * t)

    return combined * amp * 0.8


# ─────────────────────────────────────────────────────────────────────────────
# CLAP — electronic
# Multiple overlapping noise bursts for snap + decay
# ─────────────────────────────────────────────────────────────────────────────
def make_clap():
    dur = 0.28
    n = int(SR * dur)
    t = np.linspace(0, dur, n, endpoint=False)

    noise = np.random.randn(n)
    # Bandpass: clap body range 700Hz–6kHz
    b, a = sig.butter(3, [700 / (SR / 2), 6000 / (SR / 2)], btype='band')
    noise_bp = sig.lfilter(b, a, noise)

    clap = np.zeros(n)

    # Three overlapping noise bursts (emulates palm/finger layering)
    for offset_ms, decay, amp in [(0, 90, 0.55), (9, 110, 0.65), (19, 70, 1.0)]:
        o = int(offset_ms * SR / 1000)
        rem = n - o
        env = np.exp(-decay * t[:rem])
        clap[o:] += noise_bp[:rem] * env * amp

    # Resonant snap tone at ~1.1kHz
    snap = np.sin(2 * np.pi * 1100 * t) * np.exp(-40 * t) * 0.12
    clap = (clap + snap) * np.exp(-14 * t)

    return clap


# ─────────────────────────────────────────────────────────────────────────────
# SYNTH — TB-303-style acid bass
# Sawtooth + resonant LP filter + ADSR
# The in-app XY pad further modulates frequency/resonance in real time
# ─────────────────────────────────────────────────────────────────────────────
def make_synth():
    dur = 0.45
    n = int(SR * dur)
    t = np.linspace(0, dur, n, endpoint=False)

    fund = 55.0  # A1 — deep acid bass

    # Sawtooth (rich harmonics, perfect for filter sweeping)
    saw = sig.sawtooth(2 * np.pi * fund * t)
    # Slight detune for width
    saw2 = sig.sawtooth(2 * np.pi * fund * 2.008 * t) * 0.25
    raw = saw + saw2

    # Static LP filter pre-bake (in-app XY opens it further)
    cutoff_hz = 900.0
    b, a = sig.butter(2, cutoff_hz / (SR / 2), btype='low')
    filtered = sig.lfilter(b, a, raw)

    # ADSR
    atk = int(0.006 * SR)
    dec = int(0.070 * SR)
    sus_lvl = 0.60
    rel = int(0.200 * SR)
    sus = max(0, n - atk - dec - rel)

    env = np.zeros(n)
    env[:atk] = np.linspace(0, 1, atk)
    env[atk:atk+dec] = np.linspace(1, sus_lvl, dec)
    env[atk+dec:atk+dec+sus] = sus_lvl
    rel_start = atk + dec + sus
    if rel_start < n:
        env[rel_start:] = sus_lvl * np.exp(-9 * np.linspace(0, 1, n - rel_start))

    return filtered * env * 0.9


# ─────────────────────────────────────────────────────────────────────────────
# MAIN
# ─────────────────────────────────────────────────────────────────────────────
if __name__ == "__main__":
    print("\n웅웅 ung-ung — sound asset generator")
    print("─" * 40)
    np.random.seed(42)

    save("kick.wav",  make_kick())
    save("hihat.wav", make_hihat())
    save("clap.wav",  make_clap())
    save("synth.wav", make_synth())

    print("─" * 40)
    print(f"Output: {OUTPUT_DIR.resolve()}")
    print("\nNext: flutter pub get && flutter run -d macos")
